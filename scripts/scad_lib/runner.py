#!/usr/bin/env python3
"""OpenSCAD CLI runner (local host or OCI container) and compilation + DFM validation entrypoint."""

from __future__ import annotations

import atexit
import os
import platform
import re
import shlex
import shutil
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Sequence

from .mesh_analysis import analyze_mesh, evaluate_dfm, parse_stl
from .models import DEFAULT_CONTAINER_IMAGE, ValidationResult


class OpenSCADRunner:
    """Executes OpenSCAD CLI either directly on the host or inside an OCI container."""

    def __init__(
        self,
        openscad_bin: str | None = None,
        use_container: bool = False,
        container_image: str = DEFAULT_CONTAINER_IMAGE,
        container_engine: str | None = None,
        workspace_root: Path | None = None,
    ) -> None:
        self.use_container = use_container
        self.container_image = container_image
        self.workspace_root = (workspace_root or Path.cwd()).resolve()
        self.container_engine = container_engine or os.environ.get("CONTAINER_ENGINE") or self._detect_engine()
        self.openscad_bin = openscad_bin or os.environ.get("OPENSCAD_BIN") or self._detect_openscad()
        self._caps_checked = False
        self.supports_summary = False
        self.supports_binstl = False
        self.version_str = "unknown"
        self._worker_container: str | None = None
        self._host_tmp = Path(tempfile.gettempdir()).resolve()

    def _ensure_worker_container(self) -> str | None:
        if self._worker_container is not None:
            return self._worker_container
        name = f"scad_worker_{os.getpid()}_{int(time.time() * 1000) % 100000}"
        uid_gid = f"{os.getuid()}:{os.getgid()}" if hasattr(os, "getuid") else None
        cmd = [self.container_engine, "run", "-d", "--rm", "--name", name]
        if uid_gid and self.container_engine == "docker":
            cmd.extend(["-u", uid_gid])
        cmd.extend(
            [
                "-e",
                "HOME=/tmp",
                "-e",
                "XDG_RUNTIME_DIR=/tmp",
                "-e",
                "DISPLAY=:99",
                "-e",
                "OPENSCADPATH=/workspace/lib",
                "-v",
                f"{self.workspace_root}:/workspace",
                "-v",
                f"{self._host_tmp}:/mnt/host_tmp",
                "-w",
                "/workspace",
                "--entrypoint",
                "sh",
                self.container_image,
                "-c",
                "if command -v Xvfb >/dev/null 2>&1; then Xvfb :99 -screen 0 1280x1024x24 >/dev/null 2>&1 & sleep 0.2; fi; exec sleep 7200",
            ]
        )
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=60, check=False)
        if res.returncode == 0:
            self._worker_container = name
            atexit.register(self.close)
            return name
        return None

    def close(self) -> None:
        if self._worker_container:
            name = self._worker_container
            self._worker_container = None
            subprocess.run(
                [self.container_engine, "rm", "-f", name],
                capture_output=True,
                text=True,
                timeout=15,
                check=False,
            )

    @staticmethod
    def _detect_engine() -> str:
        for candidate in ("docker", "podman"):
            if shutil.which(candidate):
                return candidate
        return "docker"

    @staticmethod
    def _detect_openscad() -> str:
        found = shutil.which("openscad")
        if found:
            return found
        for fallback in (
            "/opt/homebrew/bin/openscad",
            "/usr/local/bin/openscad",
            "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD",
        ):
            if os.path.exists(fallback):
                return fallback
        return "openscad"

    def ensure_capabilities(self) -> None:
        if self._caps_checked:
            return
        self._caps_checked = True
        res = self.run(["--version"])
        combined = (res.stdout + "\n" + res.stderr).strip()
        m = re.search(r"OpenSCAD version\s+([0-9]{4}\.[0-9]{2}(?:\.[0-9]{2})?)", combined)
        if m:
            self.version_str = m.group(1)
            year = int(self.version_str[:4])
            self.supports_summary = year >= 2024
            self.supports_binstl = year >= 2024
        else:
            self.version_str = combined.splitlines()[0] if combined else "unknown"

    def run(
        self,
        args: Sequence[str],
        extra_mounts: Sequence[Path] = (),
        needs_display: bool = False,
        timeout: int = 300,
    ) -> subprocess.CompletedProcess[str]:
        if not self.use_container:
            cmd = [self.openscad_bin, *args]
            if (
                needs_display
                and platform.system() == "Linux"
                and not os.environ.get("DISPLAY")
                and shutil.which("xvfb-run")
            ):
                cmd = ["xvfb-run", "-a", *cmd]
            env = os.environ.copy()
            lib_dir = str(self.workspace_root / "lib")
            existing_path = env.get("OPENSCADPATH", "")
            env["OPENSCADPATH"] = f"{lib_dir}{os.pathsep}{existing_path}" if existing_path else lib_dir
            return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)

        if not shutil.which(self.container_engine):
            raise RuntimeError(
                f"Container engine '{self.container_engine}' not found in PATH, cannot run {self.container_image}"
            )

        base_mounts: list[tuple[Path, str]] = [
            (self.workspace_root, "/workspace"),
            (self._host_tmp, "/mnt/host_tmp"),
        ]
        can_use_worker = all(
            any(self._is_subpath(d.resolve(), root) for root, _ in base_mounts)
            for d in extra_mounts
        )
        if can_use_worker:
            worker = self._ensure_worker_container()
            if worker:
                mapped_args = [self._map_arg(a, base_mounts) for a in args]
                exec_cmd = [
                    self.container_engine,
                    "exec",
                    "-e",
                    "DISPLAY=:99",
                    "-e",
                    "HOME=/tmp",
                    "-e",
                    "XDG_RUNTIME_DIR=/tmp",
                    "-e",
                    "OPENSCADPATH=/workspace/lib",
                    "-w",
                    "/workspace",
                    worker,
                    "openscad",
                    *mapped_args,
                ]
                return subprocess.run(exec_cmd, capture_output=True, text=True, timeout=timeout)

        mounts: list[tuple[Path, str]] = [(self.workspace_root, "/workspace")]
        seen_roots = [self.workspace_root]
        for idx, host_dir in enumerate(extra_mounts):
            resolved = host_dir.resolve()
            if not any(self._is_subpath(resolved, r) for r in seen_roots):
                seen_roots.append(resolved)
                mounts.append((resolved, f"/mnt/io_{idx}"))

        mapped_args = [self._map_arg(a, mounts) for a in args]
        uid_gid = f"{os.getuid()}:{os.getgid()}" if hasattr(os, "getuid") else None

        docker_cmd = [self.container_engine, "run", "--rm"]
        if uid_gid and self.container_engine == "docker":
            docker_cmd.extend(["-u", uid_gid])
        docker_cmd.extend(
            [
                "-e",
                "HOME=/tmp",
                "-e",
                "XDG_RUNTIME_DIR=/tmp",
                "-e",
                "OPENSCADPATH=/workspace/lib",
            ]
        )
        for host_p, cont_p in mounts:
            docker_cmd.extend(["-v", f"{host_p}:{cont_p}"])
        docker_cmd.extend(["-w", "/workspace", "--entrypoint", "sh", self.container_image, "-c"])

        quoted = " ".join(shlex.quote(x) for x in mapped_args)
        if needs_display:
            inner = (
                f"if command -v xvfb-run >/dev/null 2>&1 && [ -z \"$DISPLAY\" ]; then "
                f"xvfb-run -a -s '-screen 0 1280x1024x24' openscad {quoted}; "
                f"else openscad {quoted}; fi"
            )
        else:
            inner = f"openscad {quoted}"
        docker_cmd.append(inner)
        return subprocess.run(docker_cmd, capture_output=True, text=True, timeout=timeout)

    @staticmethod
    def _is_subpath(path: Path, parent: Path) -> bool:
        try:
            path.relative_to(parent)
            return True
        except ValueError:
            return False

    def _map_arg(self, arg: str, mounts: Sequence[tuple[Path, str]]) -> str:
        p = Path(arg)
        if p.is_absolute():
            rp = p.resolve() if p.exists() else p.parent.resolve() / p.name
            for host_root, cont_root in mounts:
                if self._is_subpath(rp, host_root):
                    rel = rp.relative_to(host_root).as_posix()
                    return f"{cont_root}/{rel}" if rel != "." else cont_root
        return arg


def export_and_validate_scad(
    runner: OpenSCADRunner,
    scad_path: Path,
    stl_out: Path,
    variant: str,
    defines: Sequence[str],
    bed_xyz: tuple[float, float, float],
    z_tol: float = 0.05,
    min_bed_area: float = 15.0,
    allow_multi_shell: bool = False,
    overhang_deg: float = 50.0,
    compile_only: bool = False,
) -> ValidationResult:
    runner.ensure_capabilities()
    stl_out.parent.mkdir(parents=True, exist_ok=True)
    stl_out.unlink(missing_ok=True)

    cmd: list[str] = []
    if runner.supports_summary:
        cmd.append("--summary=all")
    if runner.supports_binstl:
        cmd.append("--export-format=binstl")
    for d in defines:
        cmd.extend(["-D", d])
    cmd.extend(["-o", str(stl_out), str(scad_path)])

    t0 = time.perf_counter()
    res = runner.run(cmd, extra_mounts=[scad_path.parent, stl_out.parent])
    dt = round(time.perf_counter() - t0, 3)

    log_lines = (res.stderr + "\n" + res.stdout).splitlines()
    warnings = [ln.strip() for ln in log_lines if "WARNING:" in ln or "DEPRECATED:" in ln]
    errors = [ln.strip() for ln in log_lines if "ERROR:" in ln]

    if runner.supports_summary:
        for ln in log_lines:
            if ln.strip().startswith("Status:") and "NoError" not in ln:
                errors.append(f"Manifold kernel status: {ln.strip()}")

    target_id = f"{scad_path.name}:{variant}" if variant != "default" else scad_path.name
    if res.returncode != 0 or errors or not stl_out.exists():
        if res.returncode != 0 and not errors:
            errors.append(f"OpenSCAD exited with status {res.returncode}")
        return ValidationResult(
            target_id=target_id,
            source_file=str(scad_path),
            variant=variant,
            defines=list(defines),
            stl_path=None,
            compile_ok=False,
            dfm_ok=False,
            passed=False,
            elapsed_sec=dt,
            warnings=warnings,
            errors=errors,
        )

    compile_ok = len(warnings) == 0
    tris = parse_stl(stl_out)
    metrics = analyze_mesh(tris, overhang_deg=overhang_deg)
    dfm_ok, dfm_issues, supports_hint = evaluate_dfm(
        metrics,
        bed_xyz=bed_xyz,
        z_tol=z_tol,
        min_bed_area=min_bed_area,
        allow_multi_shell=allow_multi_shell,
        overhang_deg=overhang_deg,
    )

    passed = compile_ok and (True if compile_only else dfm_ok)
    return ValidationResult(
        target_id=target_id,
        source_file=str(scad_path),
        variant=variant,
        defines=list(defines),
        stl_path=str(stl_out),
        compile_ok=compile_ok,
        dfm_ok=dfm_ok,
        passed=passed,
        elapsed_sec=dt,
        warnings=warnings,
        errors=errors,
        dfm_issues=dfm_issues,
        supports_hint=supports_hint,
        metrics=metrics,
    )

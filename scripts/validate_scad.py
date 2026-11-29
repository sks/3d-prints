#!/usr/bin/env python3
"""Validate OpenSCAD (.scad) and STL (.stl) files for syntax, 2-manifold watertightness, and 3D printability."""

from __future__ import annotations

import argparse
import json
import os
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    DEFAULT_CONTAINER_IMAGE,
    PRINTER_BEDS,
    OpenSCADRunner,
    ValidationResult,
    analyze_mesh,
    discover_printable_variants,
    discover_scad_files,
    evaluate_dfm,
    export_and_validate_scad,
    lint_scad_source,
    parse_3mf,
    parse_stl,
    resolve_bed_size,
)


def validate_stl_file(
    stl_path: Path,
    bed_xyz: tuple[float, float, float],
    z_tol: float,
    min_bed_area: float,
    allow_multi_shell: bool,
    overhang_deg: float,
    compile_only: bool,
) -> ValidationResult:
    t0 = time.perf_counter()
    ext = stl_path.suffix.lower()
    tris = parse_3mf(stl_path) if ext == ".3mf" else parse_stl(stl_path)
    metrics = analyze_mesh(tris, overhang_deg=overhang_deg)
    dt = round(time.perf_counter() - t0, 3)

    dfm_ok, dfm_issues, supports_hint = evaluate_dfm(
        metrics,
        bed_xyz=bed_xyz,
        z_tol=z_tol,
        min_bed_area=min_bed_area,
        allow_multi_shell=allow_multi_shell,
        overhang_deg=overhang_deg,
    )
    compile_ok = metrics.tris > 0 and metrics.is_watertight
    errors = [] if compile_ok else [f"{ext.upper().lstrip('.')} mesh is empty or non-watertight"]
    passed = compile_ok and (True if compile_only else dfm_ok)

    return ValidationResult(
        target_id=stl_path.name,
        source_file=str(stl_path),
        variant=ext.lstrip(".") or "stl",
        defines=[],
        stl_path=str(stl_path),
        compile_ok=compile_ok,
        dfm_ok=dfm_ok,
        passed=passed,
        elapsed_sec=dt,
        warnings=[],
        errors=errors,
        dfm_issues=dfm_issues,
        supports_hint=supports_hint,
        metrics=metrics,
    )


def format_markdown_report(
    results: list[ValidationResult],
    bed_xyz: tuple[float, float, float],
    openscad_version: str,
    compile_only: bool,
) -> str:
    passed_cnt = sum(1 for r in results if r.passed)
    total_cnt = len(results)
    mode_label = "Compile & Manifold Gate (DFM advisory)" if compile_only else "Strict Printability Gate (Compile + DFM)"

    lines = [
        "# OpenSCAD Validation Report",
        "",
        f"- **Validation Mode**: {mode_label}",
        f"- **OpenSCAD Runtime**: `{openscad_version}`",
        f"- **Target Build Volume**: `{bed_xyz[0]:.0f} x {bed_xyz[1]:.0f} x {bed_xyz[2]:.0f} mm`",
        f"- **Summary**: **{passed_cnt} / {total_cnt} targets passed**",
        "",
        "| Status | Target | Time | Triangles | Shells | Watertight | Size (X x Y x Z mm) | Min Z | Bed Area | Volume | Notes |",
        "| :--- | :--- | ---: | ---: | ---: | :---: | :---: | ---: | ---: | ---: | :--- |",
    ]

    for r in results:
        m = r.metrics
        if r.passed and r.dfm_ok:
            badge = "PASS"
        elif r.passed and not r.dfm_ok:
            badge = "WARN"
        else:
            badge = "FAIL"

        sx, sy, sz = m.size_mm
        wt = "Yes" if m.is_watertight else "No"
        notes_list = [*r.errors, *r.warnings, *r.dfm_issues]
        notes = "; ".join(notes_list) if notes_list else r.supports_hint
        lines.append(
            f"| **{badge}** | `{r.target_id}` | {r.elapsed_sec:.2f}s | {m.tris:,} | {m.shells} | "
            f"{wt} | {sx:.1f} x {sy:.1f} x {sz:.1f} | {m.bbox_min[2]:+.2f} mm | "
            f"{m.bed_area_mm2:.0f} mm² | {m.volume_cm3:.2f} cm³ | {notes} |"
        )

    lines.append("")
    return "\n".join(lines)


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  python3 scripts/validate_scad.py models/ambigram/ambigram.scad --discover-modes\n"
            "  python3 scripts/validate_scad.py --use-container --json-report build/validation.json\n"
            "  python3 scripts/validate_scad.py output/stl/golden_snitch/golden_snitch_body.stl --printer bambu-p1s\n"
        ),
    )
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        help="Paths to .scad files, .stl files, or directories (default: all .scad files in workspace)",
    )
    p.add_argument("--parts", help="Comma-separated part names to validate (overrides Customizer discovery)")
    p.add_argument(
        "--discover-modes",
        action="store_true",
        help="Automatically validate all Customizer '*_mode' enum variants (e.g. ambigram_mode)",
    )
    p.add_argument(
        "-D",
        "--define",
        action="append",
        default=[],
        metavar="EXPR",
        help="Extra OpenSCAD -D override expression (repeatable, e.g. -D 'text_1=\"HELLO\"')",
    )
    p.add_argument("--bed", help="Target printer build volume X,Y,Z in mm (default: 256,256,256)")
    p.add_argument(
        "--printer",
        choices=sorted(PRINTER_BEDS),
        help="Named printer build-volume preset",
    )
    p.add_argument("--z-tol", type=float, default=0.05, help="Allowed |min_z| deviation from Z=0 in mm (default: 0.05)")
    p.add_argument(
        "--min-bed-area",
        type=float,
        default=15.0,
        help="Minimum first-layer bed contact area in mm^2 (default: 15.0)",
    )
    p.add_argument(
        "--overhang-deg",
        type=float,
        default=50.0,
        help="Overhang angle from vertical above which support hints trigger (default: 50)",
    )
    p.add_argument(
        "--allow-multi-shell",
        action="store_true",
        help="Allow >1 connected mesh shells (for intentional print-in-place assemblies)",
    )
    p.add_argument(
        "--compile-only",
        action="store_true",
        help="Gate exit status on clean compilation & manifold output only (report DFM issues as warnings)",
    )
    p.add_argument(
        "--lint-only",
        action="store_true",
        help="Run fast static source-code linter on .scad files without rendering geometry",
    )
    p.add_argument("--export-dir", type=Path, help="Keep intermediate exported STLs in this directory")
    p.add_argument("--openscad-bin", help="Path to local openscad binary")
    p.add_argument(
        "--use-container",
        action="store_true",
        help="Run OpenSCAD CLI inside Docker/Podman container instead of local install",
    )
    p.add_argument(
        "--container-image",
        default=DEFAULT_CONTAINER_IMAGE,
        help=f"Container image to use with --use-container (default: {DEFAULT_CONTAINER_IMAGE})",
    )
    p.add_argument(
        "-j",
        "--jobs",
        type=int,
        default=max(1, os.cpu_count() or 4),
        help="Number of parallel validation workers (default: CPU count)",
    )
    p.add_argument("--json-report", type=Path, help="Write structured JSON validation report to path")
    p.add_argument("--markdown-report", type=Path, help="Write Markdown summary table to path")
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    bed_xyz = resolve_bed_size(args.bed, args.printer)
    repo_root = Path.cwd().resolve()

    stl_inputs: list[Path] = []
    scad_search_inputs: list[Path] = []
    for p in args.paths:
        if p.suffix.lower() in {".stl", ".3mf"}:
            if not p.exists():
                print(f"Error: Mesh file not found: {p}", file=sys.stderr)
                return 2
            stl_inputs.append(p.resolve())
        else:
            scad_search_inputs.append(p)

    scad_files = discover_scad_files(scad_search_inputs, repo_root) if (scad_search_inputs or not stl_inputs) else []
    if not scad_files and not stl_inputs:
        print("No .scad, .stl, or .3mf files found to validate.", file=sys.stderr)
        return 2

    if args.lint_only:
        lint_failures = 0
        for scad_path in scad_files:
            rel = scad_path.relative_to(repo_root) if scad_path.is_relative_to(repo_root) else scad_path
            issues = lint_scad_source(scad_path)
            if issues:
                lint_failures += 1
                print(f"[FAIL] {rel}")
                for issue in issues:
                    print(f"       - {issue}")
            else:
                print(f"[PASS] {rel}")
        print(f"\nStatic SCAD Lint Summary: {len(scad_files) - lint_failures}/{len(scad_files)} files passed.")
        return 1 if lint_failures else 0

    runner = OpenSCADRunner(
        openscad_bin=args.openscad_bin,
        use_container=args.use_container,
        container_image=args.container_image,
        workspace_root=repo_root,
    )
    if scad_files:
        runner.ensure_capabilities()

    explicit_parts = [x.strip() for x in args.parts.split(",") if x.strip()] if args.parts else None
    results: list[ValidationResult] = []

    print(
        f"Validating {len(scad_files)} .scad file(s) and {len(stl_inputs)} .stl file(s) "
        f"[bed={bed_xyz[0]:.0f}x{bed_xyz[1]:.0f}x{bed_xyz[2]:.0f} mm, "
        f"runtime={'container:' + args.container_image if args.use_container else runner.openscad_bin}]"
    )

    temp_ctx = tempfile.TemporaryDirectory(prefix="scad_validate_") if not args.export_dir else None
    try:
        out_dir = args.export_dir.resolve() if args.export_dir else Path(temp_ctx.name).resolve()  # type: ignore[union-attr]
        out_dir.mkdir(parents=True, exist_ok=True)

        def _validate_single_scad(scad_path: Path) -> list[ValidationResult]:
            file_results: list[ValidationResult] = []
            variants = discover_printable_variants(
                scad_path,
                explicit_parts=explicit_parts,
                discover_modes=args.discover_modes,
            )
            for variant_name, variant_defs in variants:
                combined_defs = [*variant_defs, *args.define]
                suffix = f"_{variant_name}" if variant_name != "default" else ""
                stl_out = out_dir / f"{scad_path.stem}{suffix}.stl"

                res = export_and_validate_scad(
                    runner=runner,
                    scad_path=scad_path,
                    stl_out=stl_out,
                    variant=variant_name,
                    defines=combined_defs,
                    bed_xyz=bed_xyz,
                    z_tol=args.z_tol,
                    min_bed_area=args.min_bed_area,
                    allow_multi_shell=args.allow_multi_shell,
                    overhang_deg=args.overhang_deg,
                    compile_only=args.compile_only,
                )
                file_results.append(res)
                _print_result_line(res)
            return file_results

        max_workers = max(1, min(args.jobs, len(scad_files))) if scad_files else 1
        if max_workers == 1:
            for scad_path in scad_files:
                results.extend(_validate_single_scad(scad_path))
        else:
            with ThreadPoolExecutor(max_workers=max_workers) as pool:
                futures = {pool.submit(_validate_single_scad, p): idx for idx, p in enumerate(scad_files)}
                ordered: list[list[ValidationResult] | None] = [None] * len(scad_files)
                for fut in as_completed(futures):
                    ordered[futures[fut]] = fut.result()
                for item in ordered:
                    if item is not None:
                        results.extend(item)

        for stl_path in stl_inputs:
            res = validate_stl_file(
                stl_path=stl_path,
                bed_xyz=bed_xyz,
                z_tol=args.z_tol,
                min_bed_area=args.min_bed_area,
                allow_multi_shell=args.allow_multi_shell,
                overhang_deg=args.overhang_deg,
                compile_only=args.compile_only,
            )
            results.append(res)
            _print_result_line(res)
    finally:
        if temp_ctx is not None:
            temp_ctx.cleanup()

    runtime_desc = f"{runner.version_str} ({args.container_image})" if args.use_container else runner.version_str
    if args.json_report:
        args.json_report.parent.mkdir(parents=True, exist_ok=True)
        payload = {
            "openscad_version": runtime_desc,
            "bed_mm": list(bed_xyz),
            "compile_only": args.compile_only,
            "passed": all(r.passed for r in results),
            "passed_count": sum(1 for r in results if r.passed),
            "total_count": len(results),
            "results": [r.to_dict() for r in results],
        }
        args.json_report.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        print(f"Wrote JSON report: {args.json_report}")

    if args.markdown_report:
        args.markdown_report.parent.mkdir(parents=True, exist_ok=True)
        md = format_markdown_report(results, bed_xyz, runtime_desc, args.compile_only)
        args.markdown_report.write_text(md, encoding="utf-8")
        print(f"Wrote Markdown report: {args.markdown_report}")

    failed = [r for r in results if not r.passed]
    print(f"\nSummary: {len(results) - len(failed)}/{len(results)} target(s) passed.")
    return 1 if failed else 0


def _print_result_line(res: ValidationResult) -> None:
    m = res.metrics
    if res.passed and res.dfm_ok:
        tag = "PASS"
    elif res.passed and not res.dfm_ok:
        tag = "WARN"
    else:
        tag = "FAIL"

    sx, sy, sz = m.size_mm
    print(
        f"  [{tag}] {res.target_id:<28} | {res.elapsed_sec:>5.2f}s | {m.tris:>7,} tris | "
        f"shells={m.shells} | watertight={'Y' if m.is_watertight else 'N'} | "
        f"size={sx:.1f}x{sy:.1f}x{sz:.1f} mm | min_z={m.bbox_min[2]:+.2f} mm | "
        f"bed={m.bed_area_mm2:.0f} mm^2 | vol={m.volume_cm3:.2f} cm^3"
    )
    for err in res.errors:
        print(f"         [ERROR]   {err}")
    for warn in res.warnings:
        print(f"         [WARNING] {warn}")
    for issue in res.dfm_issues:
        prefix = "[ADVISORY]" if res.passed else "[DFM]     "
        print(f"         {prefix} {issue}")


if __name__ == "__main__":
    sys.exit(main())

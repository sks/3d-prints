#!/usr/bin/env python3
"""Shared OpenSCAD execution, container wrapping, Customizer discovery, and STL mesh analysis."""

from __future__ import annotations

import atexit
import collections
import math
import os
import platform
import re
import shlex
import shutil
import struct
import subprocess
import tempfile
import time
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Sequence

DEFAULT_CONTAINER_IMAGE = os.environ.get("OPENSCAD_IMAGE", "openscad/openscad:dev")

PRINTER_BEDS: dict[str, tuple[float, float, float]] = {
    "bambu-p1s": (256.0, 256.0, 256.0),
    "bambu-p1p": (256.0, 256.0, 256.0),
    "bambu-x1c": (256.0, 256.0, 256.0),
    "bambu-a1": (256.0, 256.0, 256.0),
    "bambu-a1-mini": (180.0, 180.0, 180.0),
    "prusa-mk4": (250.0, 210.0, 220.0),
    "ender3": (220.0, 220.0, 250.0),
}

Vertex = tuple[float, float, float]
Triangle = tuple[Vertex, Vertex, Vertex]


@dataclass
class MeshMetrics:
    tris: int = 0
    vertices: int = 0
    shells: int = 0
    open_edges: int = 0
    non_manifold_edges: int = 0
    degenerate_tris: int = 0
    is_watertight: bool = False
    volume_mm3: float = 0.0
    volume_cm3: float = 0.0
    total_area_mm2: float = 0.0
    bed_area_mm2: float = 0.0
    steep_overhang_mm2: float = 0.0
    min_cavity_roof_mm: float | None = None
    bbox_min: tuple[float, float, float] = (0.0, 0.0, 0.0)
    bbox_max: tuple[float, float, float] = (0.0, 0.0, 0.0)
    size_mm: tuple[float, float, float] = (0.0, 0.0, 0.0)

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class ValidationResult:
    target_id: str
    source_file: str
    variant: str
    defines: list[str] = field(default_factory=list)
    stl_path: str | None = None
    compile_ok: bool = False
    dfm_ok: bool = False
    passed: bool = False
    elapsed_sec: float = 0.0
    warnings: list[str] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)
    dfm_issues: list[str] = field(default_factory=list)
    supports_hint: str = "Unknown"
    metrics: MeshMetrics = field(default_factory=MeshMetrics)

    def to_dict(self) -> dict:
        d = asdict(self)
        d["metrics"] = self.metrics.to_dict()
        return d


def resolve_bed_size(bed_str: str | None, printer: str | None) -> tuple[float, float, float]:
    if bed_str:
        parts = [float(x.strip()) for x in bed_str.split(",")]
        if len(parts) != 3 or any(v <= 0 for v in parts):
            raise ValueError(f"Invalid --bed '{bed_str}'; expected positive X,Y,Z in mm (e.g. 256,256,256)")
        return (parts[0], parts[1], parts[2])
    if printer:
        key = printer.strip().lower()
        if key not in PRINTER_BEDS:
            valid = ", ".join(sorted(PRINTER_BEDS))
            raise ValueError(f"Unknown printer preset '{printer}'. Valid presets: {valid}")
        return PRINTER_BEDS[key]
    return PRINTER_BEDS["bambu-p1s"]


EXCLUDED_DISCOVERY_DIRS = {"build", "output", "node_modules", "__pycache__", "lib", "site"}


def discover_scad_files(inputs: Sequence[Path], root_dir: Path) -> list[Path]:
    if not inputs:
        return sorted(
            p.resolve()
            for p in root_dir.rglob("*.scad")
            if not any(
                part.startswith(".") or part in EXCLUDED_DISCOVERY_DIRS
                for part in p.relative_to(root_dir).parts
            )
        )

    found: list[Path] = []
    for item in inputs:
        p = item.resolve()
        if p.is_dir():
            found.extend(
                sorted(
                    sub.resolve()
                    for sub in p.rglob("*.scad")
                    if not any(
                        part.startswith(".") or part in EXCLUDED_DISCOVERY_DIRS
                        for part in sub.relative_to(p).parts
                    )
                )
            )
        elif p.exists():
            found.append(p)
        else:
            raise FileNotFoundError(f"Input path does not exist: {item}")
    return list(dict.fromkeys(found))


_UPPER_ACRONYMS = {"3D", "2D", "PLA", "PETG", "ABS", "ASA", "TPU", "FDM", "DFM", "STL", "3MF", "CAD", "MM"}


def _smart_title(raw: str) -> str:
    if raw != raw.upper():
        return raw
    words = raw.title().split()
    out: list[str] = []
    for w in words:
        clean = w.strip("()[]{}.,:-")
        if clean.upper() in _UPPER_ACRONYMS:
            out.append(w.replace(clean, clean.upper()))
        else:
            out.append(w)
    return " ".join(out)


def parse_scad_header(scad_path: Path) -> tuple[str, str]:
    """Extract (title, summary) from the leading // banner comment block of a .scad file."""
    lines = scad_path.read_text(encoding="utf-8", errors="replace").splitlines()
    header_lines: list[str] = []
    for line in lines:
        stripped = line.strip()
        if not stripped:
            if header_lines:
                break
            continue
        if not stripped.startswith("//"):
            break
        body = stripped[2:].strip()
        if not body or set(body) <= {"=", "-", "*", "#"}:
            continue
        header_lines.append(body)

    fallback = _smart_title(scad_path.stem.replace("_", " ").upper())
    if not header_lines:
        return fallback, ""
    title = _smart_title(header_lines[0])
    description = " ".join(header_lines[1:])
    return title, description


def discover_customizer_params(scad_path: Path) -> list[dict]:
    """Extract OpenSCAD Customizer parameters grouped by /* [Section] */ before geometry code."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    section_re = re.compile(r"^\s*/\*\s*\[([^\]]+)\]\s*\*/")
    assign_re = re.compile(
        r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]+);\s*(?://\s*(.*))?$"
    )
    stop_re = re.compile(
        r"^\s*(?:module|function|if|for|difference|union|intersection|translate|rotate|"
        r"up|down|left|right|fwd|back|xrot|yrot|zrot|zrot_copies|xcopies|ycopies|zcopies|"
        r"cyl|cuboid|prismoid|rect|hexagon|octagon|teardrop2d)\b"
    )

    current_group = "Parameters"
    pending_comments: list[str] = []
    params: list[dict] = []

    for raw_line in text.splitlines():
        stripped = raw_line.strip()
        if not stripped:
            pending_comments.clear()
            continue
        if stop_re.match(stripped):
            break
        sec_m = section_re.match(stripped)
        if sec_m:
            current_group = sec_m.group(1).strip()
            pending_comments.clear()
            continue
        if stripped.startswith("//"):
            body = stripped[2:].strip()
            if body and not (set(body) <= {"=", "-", "*", "#"}):
                pending_comments.append(body)
            continue

        asg_m = assign_re.match(raw_line)
        if asg_m:
            if current_group.lower() == "hidden":
                pending_comments.clear()
                continue
            name = asg_m.group(1)
            default_expr = asg_m.group(2).strip()
            trailing = (asg_m.group(3) or "").strip()
            if name.startswith("$") or name in {"eps", "render_color"}:
                pending_comments.clear()
                continue
            options: str | None = None
            inline_note = trailing
            if trailing.startswith("[") and "]" in trailing:
                end_idx = trailing.index("]") + 1
                options = trailing[:end_idx]
                inline_note = trailing[end_idx:].strip(" -—")
            description = " ".join(pending_comments) if pending_comments else inline_note
            params.append(
                {
                    "group": current_group,
                    "name": name,
                    "default": default_expr,
                    "options": options,
                    "description": description,
                }
            )
            pending_comments.clear()

    return params


def discover_customizer_enums(scad_path: Path) -> dict[str, tuple[str, list[str]]]:
    """Return {param_name: (default_val, [enum_options])} from OpenSCAD Customizer comments."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    pattern = re.compile(
        r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*"([^"]*)"\s*;\s*//\s*\[([^\]]+)\]',
        re.MULTILINE,
    )
    enums: dict[str, tuple[str, list[str]]] = {}
    for m in pattern.finditer(text):
        name, default_val, raw_opts = m.group(1), m.group(2), m.group(3)
        opts: list[str] = []
        for tok in raw_opts.split(","):
            val = tok.strip().split(":")[0].strip().strip('"').strip("'")
            if val:
                opts.append(val)
        if opts:
            enums[name] = (default_val, opts)
    return enums


def discover_printable_variants(
    scad_path: Path,
    explicit_parts: Sequence[str] | None = None,
    discover_modes: bool = False,
) -> list[tuple[str, list[str]]]:
    """Return [(variant_name, [define_exprs])] for printable targets of a .scad file."""
    if explicit_parts:
        return [(p, [f'part="{p}"']) for p in explicit_parts]

    enums = discover_customizer_enums(scad_path)
    if "part" in enums:
        _, opts = enums["part"]
        printable = [o for o in opts if o != "assembly"]
        if printable:
            return [(p, [f'part="{p}"']) for p in printable]

    if discover_modes:
        for param_name, (_, opts) in enums.items():
            if param_name.endswith("_mode") or param_name == "mode":
                return [(opt, [f'{param_name}="{opt}"']) for opt in opts]

    return [("default", [])]


KNOWN_SCAD_COLORS: dict[str, tuple[str, str, str]] = {
    "ST_HULL_DARK": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "ST_HULL_GREY": ("hull_grey", "Starfleet Grey", "#64748b"),
    "ST_STAR_SILVER": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "ST_LCARS_GOLD": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "ST_LCARS_AMBER": ("lcars_amber", "Operations Amber", "#f97316"),
    "ST_CMD_RED": ("cmd_red", "Command Red", "#ef4444"),
    "ST_SCI_BLUE": ("sci_blue", "Sciences Blue", "#0284c7"),
    "ST_WARP_CYAN": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "ST_LCARS_VIOLET": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "ST_BORG_GREEN": ("borg_green", "Borg Emerald", "#10b981"),
    "ST_BAJOR_COPPER": ("bajor_copper", "Bajoran Copper", "#d97706"),
    "ER_EXPANSE_SLATE": ("expanse_slate", "Rocinante Slate", "#334155"),
    "ER_NOSTROMO_OLIVE": ("nostromo_olive", "Nostromo Olive", "#4d7c0f"),
    "ER_TRON_CYAN": ("tron_cyan", "Tron Legacy Cyan", "#06b6d4"),
    "ER_N7_CRIMSON": ("n7_crimson", "Alliance N7 Crimson", "#dc2626"),
    "ER_DIFFUSER_WHITE": ("diffuser_white", "Opal Diffuser White", "#f8fafc"),
    "AMB_BASE_COLOR": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "AMB_TEXT_COLOR": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "#1e293b": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "#334155": ("slate_frame", "Slate Frame", "#334155"),
    "#64748b": ("hull_grey", "Starfleet Grey", "#64748b"),
    "#e2e8f0": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "#e3e6ea": ("silver_wings", "Filigree Silver", "#E3E6EA"),
    "#f8fafc": ("ivory_white", "Ivory White", "#f8fafc"),
    "#f59e0b": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "#eab308": ("sun_gold", "Sun Gold", "#eab308"),
    "#d4af37": ("metallic_gold", "Metallic Gold", "#D4AF37"),
    "#daa520": ("antique_gold", "Antique Gold", "#DAA520"),
    "#f97316": ("lcars_amber", "Operations Amber", "#f97316"),
    "#d97706": ("bajor_copper", "Bajoran Copper", "#d97706"),
    "#ef4444": ("cmd_red", "Command Red", "#ef4444"),
    "#dc2626": ("n7_crimson", "Alliance N7 Crimson", "#dc2626"),
    "#f43f5e": ("planet_crimson", "Planet Crimson", "#f43f5e"),
    "#0284c7": ("sci_blue", "Sciences Blue", "#0284c7"),
    "#0d9488": ("carrier_teal", "Carrier Teal", "#0d9488"),
    "#06b6d4": ("tron_cyan", "Tron Legacy Cyan", "#06b6d4"),
    "#22d3ee": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "#a855f7": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "#10b981": ("borg_green", "Borg Emerald", "#10b981"),
    "#4d7c0f": ("nostromo_olive", "Nostromo Olive", "#4d7c0f"),
}


def discover_scad_colors(scad_path: Path) -> list[dict[str, str]]:
    """Return ordered list of [{'slug': ..., 'label': ..., 'hex': ...}] for multi-color .scad models."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    if "st_color(" not in text and "color(" not in text:
        return []
    token_re = re.compile(r'\b(?:ST|ER|AMB)_[A-Z0-9_]+\b|"#[0-9a-fA-F]{6}"')
    seen_slugs: set[str] = set()
    colors: list[dict[str, str]] = []
    for m in token_re.finditer(text):
        tok = m.group(0).strip('"')
        key = tok.lower() if tok.startswith("#") else tok
        info = KNOWN_SCAD_COLORS.get(key)
        if not info and tok.startswith("#"):
            slug = f"color_{tok[1:].lower()}"
            info = (slug, tok.upper(), tok)
        if info:
            slug, label, hex_val = info
            if slug not in seen_slugs:
                seen_slugs.add(slug)
                colors.append({"slug": slug, "label": label, "hex": hex_val})
    return colors


_STD_TESSELLATION_INCLUDES = (
    "fdm_std.scad",
    "startrek_lcars.scad",
    "engineering_decor_lib.scad",
    "BOSL2/std.scad",
)


def lint_scad_source(scad_path: Path) -> list[str]:
    """Static source-code linter checking OpenSCAD coding, Customizer, and DFM standards."""
    issues: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()

    # 1. Header banner title & description
    title, description = parse_scad_header(scad_path)
    if not title or not description:
        issues.append("Missing leading // header banner with title and summary description")

    # 2. Preview-aware tessellation ($fa/$fs or standard library include)
    has_std_include = any(inc in text for inc in _STD_TESSELLATION_INCLUDES)
    has_preview_fa_fs = ("$fa" in text and "$fs" in text and "$preview" in text)
    if not (has_std_include or has_preview_fa_fs):
        issues.append(
            "Missing preview-aware tessellation ($fa/$fs gated on $preview or include <fdm_std.scad>)"
        )

    # 3. Line-by-line checks: unconditional high global $fn, leftover debug modifiers, Customizer leaks & slider ranges
    section_re = re.compile(r"^\s*/\*\s*\[([^\]]+)\]\s*\*/")
    assign_re = re.compile(r"^\s*([A-Za-z_$][A-Za-z0-9_]*)\s*=\s*([^;]+);")
    stop_re = re.compile(
        r"^\s*(?:module|function|if|for|difference|union|intersection|translate|rotate|"
        r"up|down|left|right|fwd|back|xrot|yrot|zrot|zrot_copies|xcopies|ycopies|zcopies|"
        r"cyl|cuboid|prismoid|rect|hexagon|octagon|teardrop2d)\b"
    )
    debug_mod_re = re.compile(
        r"(?:^|[\s){};])([#!%])\s*(?:translate|rotate|scale|mirror|multmatrix|color|st_color|offset|"
        r"up|down|left|right|fwd|back|xrot|yrot|zrot|zrot_copies|xcopies|ycopies|zcopies|"
        r"linear_extrude|rotate_extrude|union|difference|intersection|hull|minkowski|"
        r"cube|sphere|cylinder|cyl|cuboid|prismoid|polyhedron|circle|square|rect|hexagon|octagon|teardrop2d|"
        r"polygon|text|[A-Za-z_][A-Za-z0-9_]*\s*\()"
    )
    st_color_call_re = re.compile(r"\bst_color\s*\(\s*([^)]+?)\s*\)")

    in_customizer = True
    current_group = "Parameters"
    in_block_comment = False

    for lineno, raw_line in enumerate(lines, start=1):
        stripped = raw_line.strip()
        if not stripped:
            continue

        if in_block_comment:
            if "*/" in stripped:
                in_block_comment = False
            continue

        sec_m = section_re.match(stripped)
        if sec_m:
            current_group = sec_m.group(1).strip()
            continue

        if stripped.startswith("/*"):
            if "*/" not in stripped:
                in_block_comment = True
            continue

        if stripped.startswith("//"):
            continue

        # Strip trailing inline comment for code inspection
        code_part = stripped.split("//", 1)[0].strip()
        if not code_part:
            continue

        if stop_re.match(code_part) or "{" in code_part:
            in_customizer = False

        # Check leftover debug modifiers (#, !, %) outside string literals
        code_no_strs = re.sub(r'"[^"]*"', '""', code_part)
        dbg_m = debug_mod_re.search(code_no_strs)
        if dbg_m:
            issues.append(f"Line {lineno}: Leftover debug modifier '{dbg_m.group(1)}' on geometry statement")

        asg_m = assign_re.match(code_part)
        if asg_m:
            var_name, var_expr = asg_m.group(1), asg_m.group(2).strip()
            # Check unconditional high global $fn
            if var_name == "$fn" and "$preview" not in var_expr:
                try:
                    if float(var_expr) > 32:
                        issues.append(
                            f"Line {lineno}: Unconditional global '$fn = {var_expr};' (>32) slows renders; "
                            f"gate on $preview or use $fa/$fs"
                        )
                except ValueError:
                    pass

            # Check internal constants leaked into visible Customizer tabs & missing slider ranges
            if in_customizer and current_group.lower() != "hidden":
                if var_name in {"eps", "render_color", "sphere_fn"} or (
                    var_name.isupper() and "_" in var_name
                ):
                    issues.append(
                        f"Line {lineno}: Internal constant '{var_name}' exposed in Customizer tab "
                        f"[{current_group}]; move after /* [Hidden] */"
                    )
                elif not var_name.startswith("$"):
                    trailing_comment = stripped.split("//", 1)[1].strip() if "//" in stripped else ""
                    try:
                        float(var_expr)
                        is_numeric_param = True
                    except ValueError:
                        is_numeric_param = False
                    if is_numeric_param and not (trailing_comment.startswith("[") and "]" in trailing_comment):
                        issues.append(
                            f"Line {lineno}: Numeric Customizer parameter '{var_name} = {var_expr};' "
                            f"is missing a '// [min:step:max]' range annotation"
                        )

        # Check st_color(...) tokens are registered in KNOWN_SCAD_COLORS or valid #RRGGBB hex
        for cm in st_color_call_re.finditer(code_part):
            arg = cm.group(1).strip()
            for str_lit in re.findall(r'"([^"]*)"', arg):
                if str_lit.lower() not in KNOWN_SCAD_COLORS and not re.fullmatch(r"#[0-9a-fA-F]{6}", str_lit):
                    issues.append(
                        f"Line {lineno}: Invalid color literal \"{str_lit}\" in st_color(); use #RRGGBB or palette constant"
                    )
            arg_no_strs = re.sub(r'"[^"]*"', "", arg)
            for const_tok in re.findall(r"\b[A-Z][A-Z0-9_]+\b", arg_no_strs):
                if const_tok not in KNOWN_SCAD_COLORS:
                    issues.append(
                        f"Line {lineno}: Unknown color constant '{const_tok}' in st_color() not in KNOWN_SCAD_COLORS"
                    )

    # 4. Functional mechanism & usability checks (prevent fused rotary dials & erased detent nubs)
    uncommented_lines: list[str] = []
    for raw_line in lines:
        s = raw_line.strip()
        if not s or s.startswith("//"):
            continue
        uncommented_lines.append(s.split("//", 1)[0])
    active_code = "\n".join(uncommented_lines)

    has_pawl = "st_click_pawl_2d(" in active_code
    has_ratchet = ("st_internal_ratchet_2d(" in active_code) or ("st_ratchet_wheel_2d(" in active_code)
    has_part_sep = (
        ("st_breakaway_sprue(" in active_code)
        or ("st_rotary_axle_post(" in active_code)
        or ('part = "' in active_code)
        or ('part="' in active_code)
    )
    if has_pawl and has_ratchet and not has_part_sep and "module st_click_pawl_2d" not in active_code:
        issues.append(
            "Rotary ratchet + click pawl mechanism detected without part separation "
            "(st_breakaway_sprue / st_rotary_axle_post / part selector) — rotor will print fused to stator"
        )

    if "st_rotary_ratchet_nubs(" in active_code and "st_rotary_ratchet_socket(" in active_code:
        if active_code.find("st_rotary_ratchet_nubs(") < active_code.find("st_rotary_ratchet_socket("):
            issues.append(
                "st_rotary_ratchet_nubs() called before st_rotary_ratchet_socket(); "
                "add detent nubs outside difference() after subtracting the socket so they are not erased"
            )

    # 5. Elevated shelf pivot posts (base_z >= 3.0 mm) must set flange_h = 0 so mating doors/lids seat flush
    for m_post in re.finditer(r"\bst_rotary_axle_post\s*\(\s*([^)]+)\)", active_code):
        args_str = m_post.group(1)
        first_arg = args_str.split(",")[0].strip()
        try:
            base_z_val = float(first_arg)
        except ValueError:
            base_z_val = 0.0
        if base_z_val >= 3.0 and "flange_h" not in args_str:
            issues.append(
                f"st_rotary_axle_post(base_z={base_z_val}, ...) on elevated shelf is missing 'flange_h = 0', "
                "which adds a raised bottom flange that prevents the mating part from seating flush"
            )

    return issues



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

        # Fast path: reuse persistent worker container with warm Xvfb :99 display when all mounts lie in workspace or /tmp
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
        # Handle plain path arguments cleanly
        p = Path(arg)
        if p.is_absolute():
            rp = p.resolve() if p.exists() else p.parent.resolve() / p.name
            for host_root, cont_root in mounts:
                if self._is_subpath(rp, host_root):
                    rel = rp.relative_to(host_root).as_posix()
                    return f"{cont_root}/{rel}" if rel != "." else cont_root
        return arg


def parse_stl(stl_path: Path) -> list[Triangle]:
    """Parse binary or ASCII STL file into rounded 3D triangles."""
    data = stl_path.read_bytes()
    if len(data) >= 84 and not data[:5].lower().startswith(b"solid"):
        count = struct.unpack("<I", data[80:84])[0]
        if 84 + count * 50 == len(data):
            return _parse_binary_stl(data, count)

    # Some binary STLs begin with "solid" in their 80-byte header; check exact byte length first
    if len(data) >= 84:
        count = struct.unpack("<I", data[80:84])[0]
        if count > 0 and 84 + count * 50 == len(data) and b"facet normal" not in data[:512]:
            return _parse_binary_stl(data, count)

    tris: list[Triangle] = []
    cur: list[Vertex] = []
    for line in data.decode("utf-8", errors="ignore").splitlines():
        s = line.strip()
        if s.startswith("vertex "):
            parts = s.split()
            if len(parts) >= 4:
                cur.append((round(float(parts[1]), 4), round(float(parts[2]), 4), round(float(parts[3]), 4)))
                if len(cur) == 3:
                    tris.append((cur[0], cur[1], cur[2]))
                    cur = []
    return tris


def _parse_binary_stl(data: bytes, count: int) -> list[Triangle]:
    tris: list[Triangle] = []
    offset = 84
    for _ in range(count):
        vals = struct.unpack("<12fH", data[offset : offset + 50])
        v1 = (round(vals[3], 4), round(vals[4], 4), round(vals[5], 4))
        v2 = (round(vals[6], 4), round(vals[7], 4), round(vals[8], 4))
        v3 = (round(vals[9], 4), round(vals[10], 4), round(vals[11], 4))
        tris.append((v1, v2, v3))
        offset += 50
    return tris


def _point_in_tri_2d(px: float, py: float, v1: Vertex, v2: Vertex, v3: Vertex) -> bool:
    d1 = (px - v2[0]) * (v1[1] - v2[1]) - (v1[0] - v2[0]) * (py - v2[1])
    d2 = (px - v3[0]) * (v2[1] - v3[1]) - (v2[0] - v3[0]) * (py - v3[1])
    d3 = (px - v1[0]) * (v3[1] - v1[1]) - (v3[0] - v1[0]) * (py - v1[1])
    has_neg = (d1 < -1e-6) or (d2 < -1e-6) or (d3 < -1e-6)
    has_pos = (d1 > 1e-6) or (d2 > 1e-6) or (d3 > 1e-6)
    return not (has_neg and has_pos)


def analyze_mesh(tris: Sequence[Triangle], overhang_deg: float = 50.0) -> MeshMetrics:
    """Compute topology (shells, watertightness) and DFM metrics (volume, bed area, overhangs, septum thickness)."""
    if not tris:
        return MeshMetrics()

    parent: dict[Vertex, Vertex] = {}

    def find(x: Vertex) -> Vertex:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: Vertex, b: Vertex) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    undirected_edges: collections.Counter[tuple[Vertex, Vertex]] = collections.Counter()
    directed_edges: collections.Counter[tuple[Vertex, Vertex]] = collections.Counter()

    all_zs = [v[2] for t in tris for v in t]
    xs = [v[0] for t in tris for v in t]
    ys = [v[1] for t in tris for v in t]
    min_z, max_z = min(all_zs), max(all_zs)
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)

    nz_thresh = -math.sin(math.radians(90.0 - overhang_deg))
    total_area = 0.0
    bed_area = 0.0
    steep_overhang_area = 0.0
    signed_vol6 = 0.0
    degenerate_tris = 0
    cavity_caps: list[tuple[float, float, float]] = []
    upward_tris: list[Triangle] = []

    for v1, v2, v3 in tris:
        for v in (v1, v2, v3):
            parent.setdefault(v, v)

        if v1 == v2 or v2 == v3 or v3 == v1:
            degenerate_tris += 1
            continue

        union(v1, v2)
        union(v2, v3)

        for a, b in ((v1, v2), (v2, v3), (v3, v1)):
            undirected_edges[(a, b) if a < b else (b, a)] += 1
            directed_edges[(a, b)] += 1

        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            degenerate_tris += 1
            continue

        area = 0.5 * norm
        nz = cz / norm
        total_area += area

        # Divergence theorem signed 6x tetrahedron volume
        signed_vol6 += (
            v1[0] * (v2[1] * v3[2] - v2[2] * v3[1])
            - v1[1] * (v2[0] * v3[2] - v2[2] * v3[0])
            + v1[2] * (v2[0] * v3[1] - v2[1] * v3[0])
        )

        tri_max_z = max(v1[2], v2[2], v3[2])
        tri_min_z = min(v1[2], v2[2], v3[2])
        if abs(tri_max_z - min_z) < 0.05 and nz < -0.95:
            bed_area += area
        elif tri_min_z > min_z + 0.6 and nz < nz_thresh:
            steep_overhang_area += area

        zc = (v1[2] + v2[2] + v3[2]) / 3.0
        rel_z = zc - min_z
        if nz < -0.95 and area < 2.5 and ((3.50 <= rel_z <= 3.68) or (5.00 <= rel_z <= 5.15)):
            cavity_caps.append(((v1[0] + v2[0] + v3[0]) / 3.0, (v1[1] + v2[1] + v3[1]) / 3.0, zc))
        elif nz > 0.15:
            upward_tris.append((v1, v2, v3))

    min_cavity_roof_mm: float | None = None
    if cavity_caps:
        best_septum = 999.0
        for qx, qy, qz in cavity_caps:
            above_deltas = [
                ((u1[2] + u2[2] + u3[2]) / 3.0) - qz
                for u1, u2, u3 in upward_tris
                if max(u1[2], u2[2], u3[2]) > qz + 0.05
                and ((u1[2] + u2[2] + u3[2]) / 3.0) > qz + 0.05
                and _point_in_tri_2d(qx, qy, u1, u2, u3)
            ]
            if above_deltas:
                best_septum = min(best_septum, min(above_deltas))
        if best_septum < 999.0:
            min_cavity_roof_mm = round(best_septum, 3)

    shells = len({find(v) for v in parent})
    open_edges = sum(1 for c in undirected_edges.values() if c == 1)
    non_manifold_edges = sum(1 for c in undirected_edges.values() if c > 2)
    # Consistently oriented 2-manifold requires every undirected edge to appear once in each direction
    winding_mismatch = sum(
        1
        for (a, b), c in undirected_edges.items()
        if c == 2 and (directed_edges[(a, b)] != 1 or directed_edges[(b, a)] != 1)
    )
    non_manifold_edges += winding_mismatch

    vol_mm3 = signed_vol6 / 6.0
    is_watertight = (
        len(tris) > 0
        and open_edges == 0
        and non_manifold_edges == 0
        and vol_mm3 > 0.0
    )

    return MeshMetrics(
        tris=len(tris),
        vertices=len(parent),
        shells=shells,
        open_edges=open_edges,
        non_manifold_edges=non_manifold_edges,
        degenerate_tris=degenerate_tris,
        is_watertight=is_watertight,
        volume_mm3=round(vol_mm3, 2),
        volume_cm3=round(vol_mm3 / 1000.0, 3),
        total_area_mm2=round(total_area, 1),
        bed_area_mm2=round(bed_area, 1),
        steep_overhang_mm2=round(steep_overhang_area, 1),
        min_cavity_roof_mm=min_cavity_roof_mm,
        bbox_min=(round(min_x, 3), round(min_y, 3), round(min_z, 3)),
        bbox_max=(round(max_x, 3), round(max_y, 3), round(max_z, 3)),
        size_mm=(round(max_x - min_x, 3), round(max_y - min_y, 3), round(max_z - min_z, 3)),
    )


def split_mesh_shells(tris: Sequence[Triangle]) -> list[list[Triangle]]:
    """Partition a triangle mesh into its connected component shells (largest first)."""
    if not tris:
        return []
    parent: dict[Vertex, Vertex] = {}

    def find(x: Vertex) -> Vertex:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: Vertex, b: Vertex) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for v1, v2, v3 in tris:
        for v in (v1, v2, v3):
            parent.setdefault(v, v)
        union(v1, v2)
        union(v2, v3)

    by_root: dict[Vertex, list[Triangle]] = collections.defaultdict(list)
    for t in tris:
        by_root[find(t[0])].append(t)
    return sorted(by_root.values(), key=len, reverse=True)


def verify_keyhole_lip_mesh(tris: Sequence[Triangle]) -> tuple[bool, float, float, str]:
    """Verify 3D keyhole retaining-lip shelves at z=1.3..1.7 mm have an intact Z=0 bed floor underneath."""
    if not tris:
        return False, 0.0, 0.0, "Empty keyhole mesh"

    min_z = min(v[2] for t in tris for v in t)
    lip_top_tris: list[tuple[Vertex, Vertex, Vertex, float, float]] = []
    bed_tris: list[Triangle] = []
    down_tris: list[tuple[Vertex, Vertex, Vertex, float]] = []

    for v1, v2, v3 in tris:
        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            continue
        nz = cz / norm
        area = 0.5 * norm
        zc = (v1[2] + v2[2] + v3[2]) / 3.0 - min_z
        if nz > 0.95 and 1.30 <= zc <= 1.75:
            lip_top_tris.append((v1, v2, v3, area, zc))
        elif nz < -0.95 and zc <= 0.05:
            bed_tris.append((v1, v2, v3))
        elif nz < -0.55 and 1.0 <= zc <= 9.5:
            down_tris.append((v1, v2, v3, zc))

    valid_lip_area = 0.0
    eroded_lip_area = 0.0
    for v1, v2, v3, area, zc in lip_top_tris:
        qx = (v1[0] + v2[0] + v3[0]) / 3.0
        qy = (v1[1] + v2[1] + v3[1]) / 3.0
        has_roof = any(
            dz > zc + 1.5 and _point_in_tri_2d(qx, qy, d1, d2, d3)
            for d1, d2, d3, dz in down_tris
        )
        if not has_roof:
            continue
        has_bed = any(_point_in_tri_2d(qx, qy, b1, b2, b3) for b1, b2, b3 in bed_tris)
        if has_bed:
            valid_lip_area += area
        else:
            eroded_lip_area += area

    valid_lip_area = round(valid_lip_area, 2)
    eroded_lip_area = round(eroded_lip_area, 2)
    if valid_lip_area < 12.0:
        return (
            False,
            valid_lip_area,
            eroded_lip_area,
            f"Keyhole retaining lip missing or erased by overlapping underside cutout "
            f"(valid_lip_area={valid_lip_area:.1f} mm^2 < 12.0 mm^2)",
        )
    if eroded_lip_area > 0.5:
        return (
            False,
            valid_lip_area,
            eroded_lip_area,
            f"Keyhole retaining lip partially undercut at Z=0 by overlapping Command-strip/WLED recess or flange edge "
            f"(eroded_lip_area={eroded_lip_area:.1f} mm^2)",
        )
    return True, valid_lip_area, eroded_lip_area, f"keyhole lip intact ({valid_lip_area:.1f} mm^2)"


def evaluate_dfm(
    metrics: MeshMetrics,
    bed_xyz: tuple[float, float, float],
    z_tol: float = 0.05,
    min_bed_area: float = 15.0,
    allow_multi_shell: bool = False,
    overhang_deg: float = 50.0,
    min_septum_mm: float = 0.60,
) -> tuple[bool, list[str], str]:
    """Evaluate 3D-printability rules against computed mesh metrics."""
    issues: list[str] = []
    bed_x, bed_y, bed_z = bed_xyz
    sx, sy, sz = metrics.size_mm
    min_z = metrics.bbox_min[2]

    if metrics.tris == 0:
        issues.append("Empty mesh (0 triangles)")
        return False, issues, "N/A"

    if not metrics.is_watertight:
        issues.append(
            f"Non-watertight/non-manifold mesh (open_edges={metrics.open_edges}, "
            f"non_manifold_edges={metrics.non_manifold_edges}, volume={metrics.volume_mm3:.1f} mm^3)"
        )

    if not allow_multi_shell and metrics.shells != 1:
        issues.append(f"Expected 1 connected shell, found {metrics.shells} (floating/detached parts)")

    if abs(min_z) > z_tol:
        issues.append(f"Model does not rest on Z=0 plane (min_z={min_z:+.3f} mm, tolerance=+/-{z_tol} mm)")

    if metrics.bed_area_mm2 < min_bed_area:
        issues.append(
            f"Insufficient first-layer bed contact area ({metrics.bed_area_mm2:.1f} mm^2 < {min_bed_area:.1f} mm^2)"
        )

    if metrics.min_cavity_roof_mm is not None and metrics.min_cavity_roof_mm < min_septum_mm:
        issues.append(
            f"Underside magnet/cavity roof septum too thin ({metrics.min_cavity_roof_mm:.2f} mm < "
            f"{min_septum_mm:.2f} mm; increase base_h or raise top bowl/socket floor Z)"
        )

    fits_xy = (sx <= bed_x and sy <= bed_y) or (sy <= bed_x and sx <= bed_y)
    if not (fits_xy and sz <= bed_z):
        issues.append(
            f"Bounding box {sx:.1f}x{sy:.1f}x{sz:.1f} mm exceeds printer build volume "
            f"{bed_x:.0f}x{bed_y:.0f}x{bed_z:.0f} mm"
        )

    supports_hint = (
        "None needed"
        if metrics.steep_overhang_mm2 < 25.0
        else f"Tree(auto) recommended (~{metrics.steep_overhang_mm2:.0f} mm^2 >{overhang_deg:.0f} deg overhang)"
    )

    return len(issues) == 0, issues, supports_hint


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

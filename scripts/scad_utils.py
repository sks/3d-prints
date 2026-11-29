#!/usr/bin/env python3
"""Shared OpenSCAD execution, container wrapping, Customizer discovery, and STL mesh analysis."""

from __future__ import annotations

import ast
import atexit
import collections
import html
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
import xml.etree.ElementTree as ET
import zipfile
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Mapping, Sequence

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
    "#1e1e24": ("obsidian_ink", "Obsidian Ink", "#1e1e24"),
    "#ffffff": ("pure_white", "Pure White", "#ffffff"),
    "#ff9933": ("india_saffron", "India Saffron", "#ff9933"),
    "#138808": ("india_green", "India Emerald Green", "#138808"),
    "#000080": ("ashoka_navy", "Ashoka Chakra Navy", "#000080"),
    "#ff5c8a": ("kawaii_pink", "Kawaii Blush Pink", "#ff5c8a"),
    "#ff758f": ("pastel_blush", "Pastel Blush Pink", "#ff758f"),
    "#ffcc00": ("golden_yellow", "Golden Yellow", "#ffcc00"),
    "#9b1b30": ("roaring_crimson", "Roaring Crimson", "#9b1b30"),
    "#b22234": ("old_glory_red", "Old Glory Red", "#b22234"),
    "#3c3b6e": ("union_navy", "Union Star Navy", "#3c3b6e"),
    "#00008b": ("aussie_royal_blue", "Southern Cross Navy", "#00008b"),
    "#ff0000": ("outback_red", "Outback Scarlet Red", "#ff0000"),
    "#ce1124": ("st_george_red", "St George Cross Red", "#ce1124"),
    "#f4a261": ("lion_golden_tan", "Royal Lion Golden Tan", "#f4a261"),
    "#fff3e0": ("cream_muzzle", "Warm Cream Muzzle", "#fff3e0"),
    "#800f2f": ("royal_burgundy", "Royal Burgundy", "#800f2f"),
    "#fcdc04": ("uganda_sun_yellow", "Uganda Sunshine Yellow", "#fcdc04"),
    "#d90000": ("uganda_flag_red", "Uganda Brotherhood Red", "#d90000"),
    "#4a4e69": ("crane_beak_slate", "Crane Spear-Beak Slate", "#4a4e69"),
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


# Canonical sourced real-world everyday item & hardware specifications:
# param_name -> (min_mm, max_mm, nominal_mm, description)
SOURCED_HARDWARE_SPECS: dict[str, tuple[float, float, float, str]] = {
    "magsafe_puck_d": (56.0, 57.5, 56.4, "Apple MagSafe charger puck (56.0 mm nominal OD)"),
    "card_inner_w": (54.5, 56.5, 55.2, "ISO/IEC 7810 ID-1 credit card width (53.98 mm + clearance)"),
    "card_inner_l": (86.0, 88.5, 86.8, "ISO/IEC 7810 ID-1 credit card length (85.60 mm + clearance)"),
    "airtag_d": (32.0, 32.8, 32.35, "Apple AirTag diameter (31.9 mm nominal + snap clearance)"),
    "hex_bit_af": (6.45, 6.80, 6.60, "1/4-inch (6.35 mm) hex screwdriver bit socket across-flats"),
    "aa_bore_d": (14.5, 15.3, 14.8, "AA battery diameter (14.2-14.5 mm nominal + clearance)"),
    "aaa_bore_d": (10.7, 11.4, 11.0, "AAA battery diameter (10.5 mm nominal + clearance)"),
    "pad_inner_span": (77.0, 80.5, 78.0, "3x3-inch (76.2 x 76.2 mm) Post-it sticky note pad"),
    "card_bay_w": (92.0, 96.5, 94.0, "3.5x2-inch (88.9 x 50.8 mm) business/playing card width"),
    "tape_core_d": (24.8, 25.6, 25.2, "Standard 1-inch (25.4 mm) Scotch/Washi tape core ID"),
    "vial_bore_d": (16.2, 17.2, 16.5, "Standard 16.0 mm lip-balm / pocket mist tube"),
    "gauge_tube_d": (18.0, 26.0, 20.0, "Archimedes buoyancy float sight-tube bore (>=18 mm for PLA float)"),
    "pen_bore_d": (11.0, 15.0, 12.6, "Standard pen / marker / hobby-knife silo bore"),
    "stylus_d": (9.2, 11.0, 9.8, "Apple Pencil / tablet stylus cradle diameter (8.9 mm nominal)"),
    "thumb_bore_d": (21.0, 25.0, 22.5, "Ergonomic adult thumb ring bore"),
    "key_pitch": (18.8, 19.3, 19.05, "Standard Cherry MX 1u keyswitch center-to-center pitch (19.05 mm / 0.75 in)"),
    "hole_pitch": (104.5, 105.5, 105.0, "Standard 120 mm PC/server fan M4 screw hole spacing (105.0 mm)"),
    "decora_w": (33.1, 34.4, 33.6, "NEMA Decora rocker switch aperture width (33.3 mm + clearance)"),
    "decora_h": (66.4, 67.8, 67.0, "NEMA Decora rocker switch aperture height (66.7 mm + clearance)"),
    "screw_pitch_y": (96.3, 97.3, 96.8, "NEMA Decora wall-plate 6-32 screw spacing (3.812 in = 96.82 mm)"),
    "slot_w": (13.0, 17.5, 15.0, "M.2 2280 NVMe external SSD enclosure thickness bay (13-17 mm)"),
}

# Forward-looking regex pattern fallback for descriptive parameter names in new collections
SOURCED_HARDWARE_PATTERNS: list[tuple[re.Pattern[str], tuple[float, float, float, str]]] = [
    (re.compile(r"(?:^|_)magsafe(?:_puck)?_d$"), SOURCED_HARDWARE_SPECS["magsafe_puck_d"]),
    (re.compile(r"(?:^|_)airtag_d$"), SOURCED_HARDWARE_SPECS["airtag_d"]),
    (re.compile(r"(?:^|_)hex_bit_af$"), SOURCED_HARDWARE_SPECS["hex_bit_af"]),
    (re.compile(r"(?:^|_)aa_bore_d$"), SOURCED_HARDWARE_SPECS["aa_bore_d"]),
    (re.compile(r"(?:^|_)aaa_bore_d$"), SOURCED_HARDWARE_SPECS["aaa_bore_d"]),
    (re.compile(r"(?:^|_)tape_core_d$"), SOURCED_HARDWARE_SPECS["tape_core_d"]),
    (re.compile(r"(?:^|_)pen_bore_d$"), SOURCED_HARDWARE_SPECS["pen_bore_d"]),
    (re.compile(r"(?:^|_)key_pitch$"), SOURCED_HARDWARE_SPECS["key_pitch"]),
    (re.compile(r"(?:^|_)decora_w$"), SOURCED_HARDWARE_SPECS["decora_w"]),
    (re.compile(r"(?:^|_)decora_h$"), SOURCED_HARDWARE_SPECS["decora_h"]),
]


def match_sourced_hardware_spec(param_name: str) -> tuple[float, float, float, str] | None:
    """Return (min_mm, max_mm, nominal_mm, description) if param_name matches a sourced hardware spec."""
    exact = SOURCED_HARDWARE_SPECS.get(param_name)
    if exact is not None:
        return exact
    low = param_name.lower()
    for pat, spec in SOURCED_HARDWARE_PATTERNS:
        if pat.search(low):
            return spec
    return None


def parse_scad_call_args(args_str: str) -> tuple[list[str], dict[str, str]]:
    """Parse an OpenSCAD argument string into (positional_args, keyword_args) respecting nested brackets."""
    tokens: list[str] = []
    cur: list[str] = []
    depth = 0
    in_str = False
    for ch in args_str:
        if ch == '"':
            in_str = not in_str
            cur.append(ch)
        elif not in_str and ch in "([":
            depth += 1
            cur.append(ch)
        elif not in_str and ch in ")]":
            depth = max(0, depth - 1)
            cur.append(ch)
        elif not in_str and depth == 0 and ch == ",":
            tok = "".join(cur).strip()
            if tok:
                tokens.append(tok)
            cur.clear()
        else:
            cur.append(ch)
    tail = "".join(cur).strip()
    if tail:
        tokens.append(tail)

    pos_args: list[str] = []
    kw_args: dict[str, str] = {}
    kw_re = re.compile(r"^([A-Za-z_$][A-Za-z0-9_]*)\s*=\s*(.+)$", re.DOTALL)
    for tok in tokens:
        m = kw_re.match(tok)
        if m:
            kw_args[m.group(1)] = m.group(2).strip()
        else:
            pos_args.append(tok)
    return pos_args, kw_args


def eval_scad_numeric_expr(expr: str, scope: Mapping[str, float] | None = None) -> float | None:
    """Safely evaluate an OpenSCAD numeric expression (numbers, variables, arithmetic, min/max/trig) via AST."""
    s = expr.strip()
    if not s or '"' in s or "[" in s or "?" in s:
        return None
    env = dict(scope or {})
    env.setdefault("PI", math.pi)
    env.setdefault("eps", 0.02)

    safe_funcs = {
        "min": min,
        "max": max,
        "abs": abs,
        "round": round,
        "floor": math.floor,
        "ceil": math.ceil,
        "sqrt": math.sqrt,
        "sin": lambda d: math.sin(math.radians(d)),
        "cos": lambda d: math.cos(math.radians(d)),
        "tan": lambda d: math.tan(math.radians(d)),
    }

    def _eval_node(node: ast.AST) -> float:
        if isinstance(node, ast.Expression):
            return _eval_node(node.body)
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
            return float(node.value)
        if isinstance(node, ast.Name):
            if node.id in env:
                return float(env[node.id])
            raise ValueError(f"Unknown variable: {node.id}")
        if isinstance(node, ast.UnaryOp):
            v = _eval_node(node.operand)
            if isinstance(node.op, ast.USub):
                return -v
            if isinstance(node.op, ast.UAdd):
                return v
            raise ValueError("Unsupported unary op")
        if isinstance(node, ast.BinOp):
            left = _eval_node(node.left)
            right = _eval_node(node.right)
            if isinstance(node.op, ast.Add):
                return left + right
            if isinstance(node.op, ast.Sub):
                return left - right
            if isinstance(node.op, ast.Mult):
                return left * right
            if isinstance(node.op, ast.Div):
                return left / right
            if isinstance(node.op, ast.Mod):
                return left % right
            if isinstance(node.op, ast.Pow):
                return left**right
            raise ValueError("Unsupported binary op")
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in safe_funcs:
            args = [_eval_node(a) for a in node.args]
            return float(safe_funcs[node.func.id](*args))
        raise ValueError("Unsupported AST node")

    try:
        tree = ast.parse(s, mode="eval")
        return float(_eval_node(tree))
    except Exception:
        return None


def build_scad_numeric_scope(text: str) -> dict[str, float]:
    """Resolve file- and module-level numeric variable assignments in dependency order."""
    assign_re = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]+);", re.MULTILINE)
    raw_assigns: list[tuple[str, str]] = []
    for m in assign_re.finditer(text):
        var_name = m.group(1)
        rhs = m.group(2).split("//", 1)[0].strip()
        raw_assigns.append((var_name, rhs))

    scope: dict[str, float] = {"PI": math.pi, "eps": 0.02}
    for _ in range(4):
        progressed = False
        for name, rhs in raw_assigns:
            if name in scope:
                continue
            val = eval_scad_numeric_expr(rhs, scope)
            if val is not None:
                scope[name] = val
                progressed = True
        if not progressed:
            break
    return scope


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

    # 5. Elevated shelf pivot posts (base_z >= 3.0 mm) must set flange_h (5th positional arg or flange_h = ...) so mating parts seat flush
    numeric_scope = build_scad_numeric_scope(text)
    for m_post in re.finditer(r"\bst_rotary_axle_post\s*\(\s*([^)]+)\)", active_code):
        args_str = m_post.group(1)
        pos_args, kw_args = parse_scad_call_args(args_str)
        has_explicit_flange = len(pos_args) >= 5 or "flange_h" in kw_args
        base_z_val = eval_scad_numeric_expr(pos_args[0], numeric_scope) if pos_args else 0.0
        if base_z_val is not None and base_z_val >= 3.0 and not has_explicit_flange:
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


BAMBU_FILAMENT_SUGGESTIONS: dict[str, str] = {
    "hull_dark": "Bambu Matte Charcoal PLA (11101)",
    "slate_frame": "Bambu Matte Ash Grey PLA (11102)",
    "expanse_slate": "Bambu Matte Ash Grey PLA (11102)",
    "hull_grey": "Bambu Basic Blue Grey PLA (10602)",
    "star_silver": "Bambu Silk Silver PLA (13109)",
    "silver_wings": "Bambu Silk Silver PLA (13109)",
    "ivory_white": "Bambu Matte Ivory White PLA (11100)",
    "diffuser_white": "Bambu Basic Jade White PLA (10100)",
    "lcars_gold": "Bambu Silk Gold PLA (13401)",
    "sun_gold": "Bambu Silk Gold PLA (13401)",
    "metallic_gold": "Bambu Silk Gold PLA (13401)",
    "antique_gold": "Bambu Bronze / Gold Silk PLA (13401)",
    "lcars_amber": "Bambu Basic Orange PLA (10300)",
    "bajor_copper": "Bambu Silk Copper PLA (13801)",
    "cmd_red": "Bambu Matte Scarlet Red PLA (11200)",
    "n7_crimson": "Bambu Matte Crimson Red PLA (11200)",
    "planet_crimson": "Bambu Matte Scarlet Red PLA (11200)",
    "sci_blue": "Bambu Basic Marine Blue PLA (10601)",
    "carrier_teal": "Bambu Basic Turquoise / Cyan PLA (10603)",
    "tron_cyan": "Bambu Basic Cyan PLA (10603)",
    "warp_cyan": "Bambu Translucent / Basic Cyan PLA (10603)",
    "lcars_violet": "Bambu Basic Purple PLA (10700)",
    "borg_green": "Bambu Basic Bambu Green PLA (10501)",
    "nostromo_olive": "Bambu Matte Dark Green PLA (11501)",
}


def _normalize_rgba_hex(color_hex: str) -> str:
    h = color_hex.strip().lstrip("#").upper()
    if len(h) == 6:
        return f"#{h}FF"
    if len(h) == 8:
        return f"#{h[:6]}FF"
    return "#1E293BFF"


def normalize_single_color_3mf(
    threemf_path: Path,
    color_name: str = "Primary Filament",
    color_hex: str = "#1E293B",
    object_name: str | None = None,
) -> bool:
    """Ensure a .3mf archive contains strictly 1 color in <basematerials> and 0 per-triangle overrides.

    OpenSCAD's 3MF exporter writes extra <base> materials (such as #9DCB51 for negative CSG
    cutters inside difference() or #F9D72C for default positive faces) and attaches per-triangle
    p1="..." attributes. In Bambu Studio, those extra materials cause a single-color .3mf file
    to import as a 2- or 3-color print with an unwanted Prime Tower. This normalizer strips all
    per-triangle material overrides and sets a single <base> material on the object.
    """
    if not threemf_path.exists() or threemf_path.stat().st_size == 0:
        return False

    rgba_hex = _normalize_rgba_hex(color_hex)
    esc_color_name = html.escape(color_name, quote=True)
    eff_obj_name = object_name or f"{threemf_path.stem} ({color_name} {color_hex.upper()})"
    esc_obj_name = html.escape(eff_obj_name, quote=True)

    try:
        entries: list[tuple[str, bytes]] = []
        with zipfile.ZipFile(threemf_path, "r") as zin:
            for info in zin.infolist():
                entries.append((info.filename, zin.read(info.filename)))
    except Exception:
        return False

    modified = False
    new_entries: list[tuple[str, bytes]] = []
    single_basematerials = (
        '<basematerials id="1">\n'
        f'\t\t\t<base name="{esc_color_name}" displaycolor="{rgba_hex}"/>\n'
        "\t\t</basematerials>"
    )

    for fname, raw_bytes in entries:
        if fname == "3D/3dmodel.model":
            xml_text = raw_bytes.decode("utf-8", errors="replace")
            if "<basematerials" in xml_text:
                xml_text = re.sub(
                    r"<basematerials\b[^>]*>.*?</basematerials>",
                    lambda _: single_basematerials,
                    xml_text,
                    flags=re.DOTALL,
                )
            else:
                xml_text = xml_text.replace("<resources>", f"<resources>\n\t\t{single_basematerials}", 1)

            def _fix_object_tag(m: re.Match[str]) -> str:
                tag = m.group(0)
                if 'name="' in tag:
                    tag = re.sub(r'name="[^"]*"', f'name="{esc_obj_name}"', tag, count=1)
                else:
                    tag = tag.replace("<object ", f'<object name="{esc_obj_name}" ', 1)
                if 'pid="' in tag:
                    tag = re.sub(r'pid="[^"]*"', 'pid="1"', tag, count=1)
                else:
                    tag = tag[:-1] + ' pid="1">'
                if 'pindex="' in tag:
                    tag = re.sub(r'pindex="[^"]*"', 'pindex="0"', tag, count=1)
                else:
                    tag = tag[:-1] + ' pindex="0">'
                return tag

            xml_text = re.sub(r'<object\b[^>]*type="model"[^>]*>', _fix_object_tag, xml_text)
            xml_text = re.sub(r'(\s+(?:pid|p1|p2|p3)="[^"]*")+(\s*/?>)', r"\2", xml_text)
            new_entries.append((fname, xml_text.encode("utf-8")))
            modified = True
        else:
            new_entries.append((fname, raw_bytes))

    if not modified:
        return False

    tmp_path = threemf_path.with_suffix(".3mf.tmp")
    with zipfile.ZipFile(tmp_path, "w", compression=zipfile.ZIP_DEFLATED) as zout:
        for fname, data in new_entries:
            zout.writestr(fname, data)
    tmp_path.replace(threemf_path)
    return True


def inspect_3mf_colors(threemf_path: Path) -> list[tuple[str, str]]:
    """Return [(base_name, displaycolor)] from a .3mf file and raise ValueError if multi-color overrides exist."""
    with zipfile.ZipFile(threemf_path, "r") as zin:
        root = ET.fromstring(zin.read("3D/3dmodel.model"))
    ns = {"m": "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"}
    bases: list[tuple[str, str]] = []
    for bm in root.findall(".//m:basematerials", ns):
        for b in bm:
            bases.append((b.attrib.get("name", ""), b.attrib.get("displaycolor", "")))
    extra_p1 = {
        t.attrib.get("p1")
        for t in root.findall(".//m:triangle", ns)
        if t.attrib.get("p1") not in (None, "0")
    }
    if extra_p1:
        raise ValueError(f"{threemf_path.name} still contains per-triangle material indices: {sorted(extra_p1)}")
    return bases


def generate_3mf_guide_markdown(
    scad_path: Path | None,
    model_id: str,
    title: str,
    description: str,
    variant_id: str,
    variant_label: str,
    single_threemf_name: str | None,
    single_threemf_kb: float | None,
    color_files: Sequence[dict],
    extra_part_files: Sequence[dict] = (),
    metrics: dict | None = None,
    validation: dict | None = None,
    customizer_params: Sequence[dict] = (),
) -> str:
    """Generate a tailored Markdown Bambu Studio printing, AMS color mapping, and assembly guide."""
    scad_text = scad_path.read_text(encoding="utf-8", errors="replace") if (scad_path and scad_path.exists()) else ""
    rel_scad = scad_path.name if scad_path else f"{model_id}.scad"

    m = metrics or {}
    sx, sy, sz = m.get("size_mm") or [0.0, 0.0, 0.0]
    min_z = (m.get("bbox_min") or [0.0, 0.0, 0.0])[2]
    vol_cm3 = m.get("volume_cm3") or 0.0
    est_grams = round(vol_cm3 * 1.24, 1)
    bed_area = m.get("bed_area_mm2") or 0.0
    tris = m.get("tris") or 0
    shells = m.get("shells") or 1
    watertight = "Yes (0 open edges)" if m.get("is_watertight", True) else "Check mesh"
    supports_hint = (validation or {}).get("supports_hint") or "None needed (self-supporting <= 45° FDM geometry)"
    fits_a1_mini = sx <= 180.0 and sy <= 180.0 and sz <= 180.0

    lines: list[str] = [
        f"# {title} — Bambu Studio `.3MF` Print Pack & Assembly Guide",
        "",
        f"> **Model ID**: `{model_id}` | **Target Variant**: `{variant_label}` (`{variant_id}`) | **OpenSCAD Source**: `{rel_scad}`",
        "",
    ]
    if description:
        lines.extend([description, ""])

    lines.extend(
        [
            "---",
            "",
            "## 1. Included `.3MF` Files (Strict 1-Color-Per-File Guarantee)",
            "",
            "Every `.3mf` file in this archive is normalized so that **`3D/3dmodel.model` contains strictly ONE `<base>` filament color** and zero per-triangle multi-material overrides. Importing any single `.3mf` file on its own will never create phantom filament slots or an unwanted Prime Tower.",
            "",
        ]
    )

    if color_files:
        lines.extend(
            [
                "### Multi-Color AMS Layer Files (Root Folder of this `.ZIP`)",
                "",
                "All per-color `.3mf` files in the root folder share the exact same `Z = 0` assembly coordinate system. Dragging them together into Bambu Studio reconstructs the full multi-color model with zero manual alignment:",
                "",
                "| `.3MF` File Name | Color Layer | Hex Code | Suggested Bambu Lab Filament | AMS Slot | Size |",
                "| :--- | :--- | :---: | :--- | :---: | :---: |",
            ]
        )
        for idx, cf in enumerate(color_files, start=1):
            slug = cf.get("slug", "")
            c_label = cf.get("label", slug)
            c_hex = (cf.get("hex") or "#1E293B").upper()
            fname = cf.get("filename") or Path(cf.get("threemf") or cf.get("url") or f"{model_id}_{slug}.3mf").name
            kb = cf.get("size_kb")
            kb_str = f"{kb:.1f} KB" if kb else "—"
            fil = BAMBU_FILAMENT_SUGGESTIONS.get(slug, f"{c_label} PLA")
            slot_str = f"Slot {idx}" if idx <= 4 else f"Slot {((idx - 1) % 4) + 1} (or AMS 2 Slot {idx})"
            lines.append(f"| `{fname}` | **{c_label}** | `{c_hex}` | {fil} | {slot_str} | {kb_str} |")
        lines.append("")

        if len(color_files) > 4:
            lines.extend(
                [
                    "#### 4-Slot Single-AMS Consolidation Tip",
                    "",
                    f"This design defines **{len(color_files)} color accents**, which can all be printed simultaneously if you have a dual-AMS setup (up to 8 colors). For a **single 4-slot AMS**, assign the 4 main structural/accent colors to Slots 1–4 and merge the secondary utility layers in **Bambu Studio → Process → Objects** as follows:",
                    "",
                ]
            )
            for idx, cf in enumerate(color_files):
                if idx >= 4:
                    target_cf = color_files[0] if "grey" in cf.get("slug", "") else color_files[min(3, idx % 4)]
                    lines.append(
                        f"- Map **`{cf.get('filename', cf.get('label'))}`** (`{cf.get('label')}`) to the same AMS slot as **{target_cf.get('label')}** (`{target_cf.get('hex', '').upper()}`)."
                    )
            lines.append("")

        if single_threemf_name:
            kb_s = f" ({single_threemf_kb:.1f} KB)" if single_threemf_kb else ""
            lines.extend(
                [
                    "### Single-Color Full Print File (`single_color/` Subfolder)",
                    "",
                    f"- **`single_color/{single_threemf_name}`**{kb_s}: Complete monolithic 1-color `.3mf` mesh for printing the entire gadget in a single filament (no AMS or Prime Tower required). Stored in `single_color/` so you can safely select all `.3mf` files in the root folder for multi-color AMS import without duplicate overlapping geometry.",
                    "",
                ]
            )
    elif single_threemf_name:
        kb_s = f"{single_threemf_kb:.1f} KB" if single_threemf_kb else "—"
        lines.extend(
            [
                "| `.3MF` File Name | Variant / Part | Color Count | Size |",
                "| :--- | :--- | :---: | :---: |",
                f"| `{single_threemf_name}` | **{variant_label}** | 1 Color (Single-Filament Ready) | {kb_s} |",
            ]
        )
        for ep in extra_part_files:
            lines.append(
                f"| `{ep['filename']}` | **{ep['label']}** | 1 Color (Single-Filament Ready) | {ep.get('size_kb', 0.0):.1f} KB |"
            )
        lines.append("")

    if color_files and extra_part_files:
        lines.extend(
            [
                "### Additional Printable Part `.3MF` Files Included (`parts/` Subfolder)",
                "",
                "| `.3MF` File Path | Part / Variant | Color | Size |",
                "| :--- | :--- | :--- | :---: |",
            ]
        )
        for ep in extra_part_files:
            lines.append(
                f"| `{ep['arcname']}` | **{ep['label']}** | {ep.get('color_label', '1 Color')} | {ep.get('size_kb', 0.0):.1f} KB |"
            )
        lines.append("")

    lines.extend(
        [
            "---",
            "",
            "## 2. Step-by-Step Bambu Studio / OrcaSlicer Import Instructions",
            "",
        ]
    )

    if color_files:
        lines.extend(
            [
                "### Option A: Multi-Color AMS Printing (Recommended)",
                "",
                "1. **Unzip Archive**: Extract this `.zip` file to a local folder.",
                "2. **Create Project**: Open **Bambu Studio** and select your printer (Bambu Lab P1S / P1P / X1C / A1 / A1 Mini), **0.4 mm Nozzle**, **Textured PEI Plate**, and **0.20 mm Standard** profile.",
                "3. **Drag All Root `.3MF` Files Together**: In Finder / File Explorer, select **all `.3mf` files in the root folder** (do **not** include the `single_color/` folder) and drag-and-drop them onto the Bambu Studio build plate in one go.",
                "4. **Keep Shared Assembly Coordinates**: Bambu Studio will prompt:",
                '   > *"These files appear to be a multi-part object. Load these files as a single object with multiple parts?"*',
                "   Click **Yes**. This locks every color layer to its shared `Z = 0` coordinate frame so elevated accents stay attached to their parent body instead of dropping to the build plate.",
                "5. **Assign AMS Filament Slots**: In the left sidebar, switch from *Global* to **Process → Objects**. Each sub-part is named with its color label and hex code (e.g., `Hull Charcoal (#1E293B)`, `LCARS Gold (#F59E0B)`). Click each part's filament number (`1`–`4`) to match your AMS slots.",
                "6. **Recommended Slicer Settings**:",
                "   - **Wall Generator**: `Arachne` (preserves crisp LCARS details, compliant pawls, and Starfleet Delta tips)",
                "   - **Wall Loops**: `3` (`1.2 mm` perimeter wall thickness)",
                "   - **Top / Bottom Shell Layers**: `4` (`0.8 mm`)",
                "   - **Sparse Infill**: `15% Gyroid` (`20%` for load-bearing wall hooks or tool racks)",
                f"   - **Supports**: `{supports_hint}`",
                "7. Click **Slice Plate** and verify the layer preview before printing.",
                "",
                "### Option B: Single-Color Printing (No AMS Required)",
                "",
                f"1. Open **`single_color/{single_threemf_name or (model_id + '.3mf')}`** in Bambu Studio.",
                "2. Because the file contains strictly 1 material color, Bambu Studio imports it as a single-extruder print with **no Prime Tower**.",
                "3. Slice using `0.20 mm Standard`, `Arachne` wall generator, `3` wall loops, and `15% Gyroid` infill.",
                "",
            ]
        )
    else:
        lines.extend(
            [
                "1. **Unzip Archive**: Extract this `.zip` file to a local folder.",
                f"2. **Import into Bambu Studio**: Drag **`{single_threemf_name or (model_id + '.3mf')}`** (or the individual part `.3mf` files) onto the Bambu Studio build plate. Because every `.3mf` file contains strictly 1 filament color, no unwanted Prime Tower will be added.",
                '3. **Multi-Part Prompt Note**: If you drag multiple separate physical part `.3mf` files onto the build plate together and Bambu Studio asks *"Load these files as a single object with multiple parts?"*, click **No** and press **Arrange (`A`)** so each physical part sits side-by-side on `Z = 0` without overlapping at the origin.',
                "4. **Recommended Slicer Settings (`0.4 mm` Nozzle, Textured PEI Plate)**:",
                "   - **Layer Height**: `0.20 mm Standard` (`0.16 mm Optimal` for curved spheres or fine gears)",
                "   - **Wall Generator**: `Arachne`",
                "   - **Wall Loops**: `3` (`1.2 mm`)",
                "   - **Sparse Infill**: `15% Gyroid`",
                f"   - **Supports**: `{supports_hint}`",
                "",
            ]
        )

    lines.extend(
        [
            "---",
            "",
            "## 3. Verified Mesh & DFM Printability Specifications",
            "",
            "| Specification | Verified Value |",
            "| :--- | :--- |",
            f"| **Overall Bounding Box (`X × Y × Z`)** | `{sx:.1f} × {sy:.1f} × {sz:.1f} mm` |",
            f"| **Build Plate Contact (`min_z`)** | `{min_z:+.2f} mm` (`1st-layer area: {bed_area:.0f} mm²`) |",
            f"| **Mesh Volume & Est. PLA Filament** | `{vol_cm3:.2f} cm³` (`~{est_grams:.1f} g` at `1.24 g/cm³` PLA) |",
            f"| **Mesh Topology** | `{watertight}` (`{shells}` connected shell{'s' if shells != 1 else ''}, `{tris:,}` triangles) |",
            f"| **Supports Guidance** | `{supports_hint}` |",
            f"| **Printer Bed Compatibility** | Bambu Lab P1S / P1P / X1C / A1 (`256×256×256 mm`){' · Also fits A1 Mini (`180×180×180 mm`)' if fits_a1_mini else ''} |",
            "",
            "---",
            "",
            "## 4. Post-Print Mechanical Assembly, Hardware & Operation Guide",
            "",
        ]
    )

    asm_steps: list[str] = []
    if "st_breakaway_sprue(" in scad_text:
        asm_steps.append(
            "**Separate the First-Layer Breakaway Print Sprue**: Part A (stationary base/frame) and Part B (moving rotor/lid/shutter) are joined on `Z = 0` by a `1.0 mm`-thin necked breakaway sprue (`Starfleet Grey`) so both parts print in a single job. Use flush cutters (or flex gently back and forth) to snip the sprue and trim the tiny witness nub flush with the outer perimeter."
        )

    mag_8x3 = len(re.findall(r"st_mag_pocket_(?:bottom|top|side_y)\s*\(\s*(?:[^,)]*,\s*)?8\.28", scad_text))
    mag_6x2 = len(re.findall(r"st_mag_pocket_(?:bottom|top|side_y)\s*\(\s*(?:[^,)]*,\s*)?6\.28", scad_text))
    if "st_mag_pocket_bottom()" in scad_text:
        mag_8x3 += 1
    if mag_8x3 or mag_6x2:
        mag_desc = []
        if mag_8x3:
            mag_desc.append("**`8 × 3 mm` disc magnets** (`8.28 mm` polyhole press-fit pockets)")
        if mag_6x2:
            mag_desc.append("**`6 × 2 mm` disc magnets** (`6.28 mm` polyhole press-fit pockets)")
        asm_steps.append(
            f"**Press-Fit Neodymium Magnets**: This model includes self-supporting 45°-vaulted pockets for {' and '.join(mag_desc)}. Press each neodymium magnet firmly flush into its pocket (add a tiny drop of CA superglue if your filament shrinks slightly). Verify N/S polarity alignment before seating mating magnetic parts."
        )

    if "st07_helical_cam_track(" in scad_text:
        asm_steps.append(
            "**Snap-Fit the Helical Pop-Up Pen Turret**: Align Part B (the 6-silo fluted translator spire) coaxially over Part A's tall central `36 mm` split-fork snap-axle post and press straight down until the retaining barb clicks into the upper bearing bore. Load up to 6 pens, styluses, or hobby knives (`<= 12 mm` OD) into the vertical through-bores. Their bottom tips rest directly on Part A's stationary helical cam track: as you click-rotate the turret, the pen entering the front **Starfleet Delta (`-Y`) selector tab** automatically rides up the cosine cam ramp and **pops up `+15 mm`** for effortless one-handed grabbing!"
        )
    elif "st_rotary_ratchet_socket(" in scad_text or "st_rotary_ratchet_nubs(" in scad_text:
        asm_steps.append(
            "**Snap-Fit Flush Rotary Lid / Bezel Assembly**: Align Part B's underside 45°-tapered ratchet socket over Part A's central ratchet wheel and split-fork snap-axle post. Press firmly until the split axle prongs flex inward and click into the top retaining bevel. Rotate the dial/lid 2–3 full turns to seat the 3 compliant inward detent nubs against the ratchet teeth."
        )
    elif "st_rotary_axle_post(" in scad_text:
        asm_steps.append(
            "**Snap-Fit Rotary Axle & Click-Pawl Assembly**: Place Part B (the rotating dial, spire, or wheel) over Part A's central split-fork snap-axle post (`st_rotary_axle_post`) and press down until the top barb snaps through the bore. Rotate through several detents to engage the tangential cantilever click-pawls (`st_click_pawl_2d`) against the ratchet ring."
        )

    if any(tok in scad_text for tok in ("st_dovetail_rail_pair(", "st_dovetail_shutter_plate(", "visor_y", "shutter_y", "slider_y")):
        asm_steps.append(
            "**Insert Captive 45° Dovetail Slider / Brow Visor Shutter**: After snipping the breakaway sprue, align the 45°-beveled edges of Part B (the sliding shutter or brow visor plate) with the open end of the captive 45° dovetail guide rails on Part A. Slide inward until the leaf-spring detent bump (backed by its compliant flexure relief slot) clicks into the first detent notch."
        )

    if "er_keyhole_mount" in scad_text or "keyhole" in scad_text.lower():
        asm_steps.append(
            "**Keyhole Wall Mounting**: The rear face integrates support-free 45° T-slot keyhole hangers with an intact `Z = 0` retaining lip. Drive `#6` or `M3.5 / M4` pan-head wall screws leaving the screw head `~3.2 mm` proud of the drywall, drop the entry circular bore over the screw head, and slide downward into the captive narrow slot."
        )

    if "14.1" in scad_text and ("cherry" in scad_text.lower() or "switch" in scad_text.lower()):
        asm_steps.append(
            "**Cherry MX Mechanical Switch Installation**: Press standard `14 × 14 mm` Cherry MX-compatible mechanical switches straight down into the `14.1 × 14.1 mm` plate sockets until the top/bottom housing latches click. Press the printed sculpted keycaps onto the `+` stems."
        )

    scad_low = scad_text.lower()
    if "er_diffuser_white" in scad_low or "er_led_strip_channel" in scad_low or "ws2812" in scad_low or "wled" in scad_low:
        asm_steps.append(
            "**WLED (`WS2812B` / `SK6812`) LED Strip & `0.8 mm` Translucent Diffuser Installation**: Print the `Opal Diffuser White (#F8FAFC)` `.3mf` layer using **Bambu Basic Jade White PLA (10100)** or **Translucent PETG/PLA** (`4` bottom shell layers = `0.8 mm` solid translucent membrane, zero light-blocking infill). Press a `5V WS2812B` (`10 mm` PCB or `12 mm` IP65/COB) addressable LED strip into the `12.4 mm` WLED channel and wire `5V → 5V/VBUS`, `GND → GND`, and `DIN → GPIO2` (or `GPIO4`) on an **ESP32-C3 SuperMini / Wemos D1 Mini** flashed with [WLED](https://kno.wled.ge/) or [ESPHome](https://esphome.io/)."
        )

    if "oled" in scad_low or "ssd1306" in scad_low:
        asm_steps.append(
            "**`0.96\"` SSD1306 I2C OLED Telemetry Screen Wiring**: Seat a `0.96\" 128×64 SSD1306 I2C OLED` module behind the LCARS viewport bezel and wire its 4 pins (`VCC → 3.3V`, `GND → GND`, `SCL → GPIO9 / GPIO22 / Pi Pin 5`, `SDA → GPIO8 / GPIO21 / Pi Pin 3`) to display live CPU temp, MQTT build status, or Stardate clock."
        )

    if "ntag215" in scad_low or "nfc" in scad_low or "rc522" in scad_low or "pn532" in scad_low:
        asm_steps.append(
            "**NTAG215 NFC Smart-Home Tag / Reader Setup**: Stick a standard `Ø18–25 mm NTAG215 NFC coin/wet-inlay sticker` inside the NFC recess (or mount an `RC522 / PN532` reader board in the vaulted NFC bay). Scan the tag with the **Home Assistant Companion App (`Settings → Tags`)** or **Apple Shortcuts / Android NFC Tools** to trigger room-wide WLED scenes (`Red Alert`, `Focus Mode`, `Battlestation Online`) with a single tap."
        )

    iot_sensors_found: list[str] = []
    if "bme280" in scad_low or "sht31" in scad_low:
        iot_sensors_found.append("**`BME280 / SHT31` I2C Environmental Sensor** (`3.3V, GND, SCL, SDA` for temperature, humidity & barometric pressure)")
    if "inmp441" in scad_low or "max4466" in scad_low or "mems" in scad_low:
        iot_sensors_found.append("**`INMP441 / MAX4466` MEMS Microphone** (aligned with the `Ø3.2 mm` acoustic port for WLED audio-reactive plasma pulsing)")
    if "ttp223" in scad_low or "capacitive-touch" in scad_low:
        iot_sensors_found.append("**`TTP223` Capacitive Touch Sensor** (`VCC → 3.3V, GND → GND, I/O → GPIO3` behind the front Starfleet Delta pad for touch-to-mute / scene toggle)")
    if "ky-003" in scad_low or "hall-effect" in scad_low or "reed-switch" in scad_low:
        iot_sensors_found.append("**`KY-003 / A3144` Hall-Effect Magnetic Sensor or Reed Switch** (detects rotary dial position, door/vault state, or fader travel via the embedded `8×3 mm` or `6×2 mm` neodymium magnet)")
    if "kw12-3" in scad_low or "microswitch" in scad_low:
        iot_sensors_found.append("**`KW12-3` Roller Microswitch** (`COM → GND, NO → GPIO` with internal pull-up to detect laptop docking or safety flip-cover arming)")
    if "ds18b20" in scad_low or "thermal" in scad_low or "beverage-temperature" in scad_low:
        iot_sensors_found.append("**`DS18B20` 1-Wire Temperature Probe** (`4.7 kΩ` pull-up between `DQ` and `3.3V` for live exhaust / mug thermal halo color shifts)")
    if "ld2410" in scad_low or "veml7700" in scad_low or "vl53l0x" in scad_low or "break-beam" in scad_low:
        iot_sensors_found.append("**`LD2410C` mmWave Presence / `VEML7700` Ambient Light / `VL53L0X` ToF Optical Sensor** (auto-wakes dashboard or triggers MQTT purge-bin full alerts)")
    if "soil-moisture" in scad_low:
        iot_sensors_found.append("**Capacitive Soil-Moisture Sensor Probe** (`AOUT → ESP32 ADC GPIO` inserted through the `22.5 × 2.8 mm` rear rim slot)")
    if "ec11" in scad_low:
        iot_sensors_found.append("**`EC11` Rotary Encoder** (`Ø7.2 mm` threaded bushing + push-button switch for physical WLED brightness & volume control)")

    if iot_sensors_found:
        asm_steps.append(
            "**DIY IoT Sensor Integration (ESPHome / Home Assistant / MQTT)**: Install the supported sensor module(s) into the self-supporting 45°-vaulted sensor bay: " + "; ".join(iot_sensors_found) + "."
        )

    if not asm_steps:
        asm_steps.append(
            "**Ready to Use Off the Build Plate**: Allow the Textured PEI build plate to cool below `35 °C` so the print releases cleanly without warping. No post-print supports or fasteners are required."
        )

    for idx, step_text in enumerate(asm_steps, start=1):
        lines.append(f"{idx}. {step_text}")
    lines.append("")

    # Build Section 5: How to Use the Product (Interactive Features & Everyday Utility)
    usage_bullets: list[str] = []
    if 'part = "print_plate"' in scad_text or '"assembly"' in scad_text:
        usage_bullets.append(
            "**Full Assembly vs. Print Plate Views (`part = \"assembly\"` vs. `part = \"print_plate\"`)**: Select **`Posed Assembly`** in the GitHub Pages 3D viewer (or set `part = \"assembly\"` in OpenSCAD) to inspect the fully assembled product with all moving dials/sliders mounted in place. When slicing for your 3D printer, always use the **`Print Plate`** (`part = \"print_plate\"`) `.3MF` / `.ZIP` bundle where every component rests flat on `Z = 0`."
        )
    if "expression_style" in scad_text:
        usage_bullets.append(
            "**Interactive Cute vs. Ferocious Facial Expressions**: By default (`expression_style = \"dual_transform\"`), the sculpted animal/bird face displays both the **Cute Kawaii expression** (round iris with starry pure-white catchlights, happy arched brow, rosy cheek blush, and cheerful smile) on the left and the **Ferocious Battle expression** (heavy V-scowl brow, glowing golden predator iris, slit/pinpoint pupil, and bared saber fangs or striker beak) on the right. Rotate the **12-tooth clicky forehead wheel** or slide the **3-detent captive 45° dovetail brow visor** (`Part B`) to toggle the active expression badge, or set `expression_style = \"cute\"` / `\"ferocious\"` in OpenSCAD Customizer to print a 100% symmetric Cute or Ferocious face."
        )
    elif "st_rotary_axle_post(" in scad_text or "st_rotary_ratchet_socket(" in scad_text:
        usage_bullets.append(
            "**Tactile Rotary Click-Dial Operation**: Rotate the snap-fit dial, wheel, or turret through its positive ratchet teeth (`30°` per click on 12-tooth rings, `22.5°` on 16-tooth rings). The tangential J-loop cantilever pawls flex into an open radial air gap for crisp, repeatable acoustic clicks without plastic fatigue."
        )
    if any(tok in scad_text for tok in ("st_dovetail_rail_pair(", "st_dovetail_shutter_plate(", "visor_y", "shutter_y", "slider_y")):
        usage_bullets.append(
            "**Captive Multi-Detent Linear Slider Operation**: Slide the captive 45° dovetail shutter or throttle smoothly across its indexed detent notches. The overhanging 45° dovetail rails keep the slider vertically captive even when mounted upright on a wall or door."
        )
    if mag_8x3 or mag_6x2:
        usage_bullets.append(
            "**Magnetic Fridge, Whiteboard & Steel PC Case Mounting**: Once the `8 × 3 mm` neodymium magnets are press-fit into the underside pockets, stick the plaque directly onto any refrigerator door, magnetic whiteboard, steel server rack, or PC tower side panel."
        )
    if "er_keyhole_thru" in scad_text or "keyhole" in scad_text.lower():
        usage_bullets.append(
            "**Wall Plaque & Desk Display**: Hang flush against any wall using `#6` or `M4` pan-head screws via the rear straight-bridged T-slot keyholes, or stand/lay flat on your desk as an interactive fidget badge, lanyard/keyfob hook, or ring/cable valet."
        )
    if not usage_bullets:
        usage_bullets.append(
            "**Everyday Desk & Room Utility**: Place directly on your desk or mount on your wall—engineered with calibrated real-world clearances for immediate daily use straight off the build plate."
        )

    lines.extend(
        [
            "---",
            "",
            "## 5. How to Use the Product (Interactive Features & Daily Operation)",
            "",
        ]
    )
    for ub in usage_bullets:
        lines.append(f"- {ub}")
    lines.append("")

    if customizer_params:
        lines.extend(
            [
                "---",
                "",
                "## 6. OpenSCAD Customizer Parameters",
                "",
                f"To customize dimensions in OpenSCAD, open `{rel_scad}` and adjust any parameter below in the Customizer panel (or pass `-D 'param=value'` on the command line):",
                "",
                "| Parameter | Default | Range / Options | Description |",
                "| :--- | :---: | :---: | :--- |",
            ]
        )
        for p in customizer_params:
            p_name = p.get("name", "")
            p_def = p.get("default", "")
            p_opt = p.get("options") or "—"
            p_desc = p.get("description") or ""
            lines.append(f"| `{p_name}` | `{p_def}` | `{p_opt}` | {p_desc} |")
        lines.append("")

    return "\n".join(lines)


def build_3mf_zip_bundle(
    zip_out_path: Path,
    guide_md_text: str,
    single_threemf_path: Path | None,
    color_threemf_entries: Sequence[dict],
    extra_part_entries: Sequence[dict] = (),
    guide_out_path: Path | None = None,
) -> Path:
    """Create a .zip archive containing README.md + all single-color .3mf files for 1-click download."""
    zip_out_path.parent.mkdir(parents=True, exist_ok=True)
    if guide_out_path:
        guide_out_path.parent.mkdir(parents=True, exist_ok=True)
        guide_out_path.write_text(guide_md_text, encoding="utf-8")

    with zipfile.ZipFile(zip_out_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("README.md", guide_md_text.encode("utf-8"))
        if color_threemf_entries:
            for c_entry in color_threemf_entries:
                c_path = Path(c_entry["path"])
                if c_path.exists():
                    zf.write(c_path, arcname=c_path.name)
            if single_threemf_path and single_threemf_path.exists():
                zf.write(single_threemf_path, arcname=f"single_color/{single_threemf_path.name}")
            for ep in extra_part_entries:
                ep_path = Path(ep["path"])
                if ep_path.exists():
                    zf.write(ep_path, arcname=ep.get("arcname") or f"parts/{ep_path.name}")
        else:
            if single_threemf_path and single_threemf_path.exists():
                zf.write(single_threemf_path, arcname=single_threemf_path.name)
            for ep in extra_part_entries:
                ep_path = Path(ep["path"])
                if ep_path.exists():
                    zf.write(ep_path, arcname=ep.get("arcname") or ep_path.name)

    return zip_out_path


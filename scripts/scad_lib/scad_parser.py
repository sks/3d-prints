#!/usr/bin/env python3
"""OpenSCAD file discovery, header & Customizer parsing, AST numeric evaluation, and static source linting."""

from __future__ import annotations

import ast
import math
import re
from pathlib import Path
from typing import Mapping, Sequence

from .models import EXCLUDED_DISCOVERY_DIRS, KNOWN_SCAD_COLORS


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


_REAL_LIFE_HEADER_PREFIXES = (
    "Real-Life Hook:",
    "Problem Solved:",
    "How to Use at Home:",
    "What Fits:",
    "Best Spot at Home:",
)


def parse_scad_header(scad_path: Path) -> tuple[str, str]:
    """Extract (title, summary) from the leading // banner comment block of a .scad file."""
    lines = scad_path.read_text(encoding="utf-8", errors="replace").splitlines()
    header_lines: list[str] = []
    hook_fallback = ""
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
        if body.startswith(_REAL_LIFE_HEADER_PREFIXES):
            if body.startswith("Real-Life Hook:"):
                hook_fallback = body.split(":", 1)[1].strip()
            continue
        header_lines.append(body)

    fallback = _smart_title(scad_path.stem.replace("_", " ").upper())
    if not header_lines:
        return fallback, hook_fallback
    title = _smart_title(header_lines[0])
    description = " ".join(header_lines[1:]) or hook_fallback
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
            if name.startswith("$") or name in {"eps", "render_color", "disable_sprues"}:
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


DOM_THEME_PALETTES: dict[str, dict[str, str]] = {
    "neutral": {
        "surface": "#1e293b",
        "surface_alt": "#64748b",
        "accent_primary": "#f59e0b",
        "accent_secondary": "#22d3ee",
        "highlight": "#e2e8f0",
        "danger": "#ef4444",
        "diffuser": "#f8fafc",
    },
    "startrek": {
        "surface": "#1e293b",
        "surface_alt": "#64748b",
        "accent_primary": "#f59e0b",
        "accent_secondary": "#0284c7",
        "highlight": "#f97316",
        "danger": "#ef4444",
        "diffuser": "#f8fafc",
    },
    "scifi": {
        "surface": "#334155",
        "surface_alt": "#4d7c0f",
        "accent_primary": "#06b6d4",
        "accent_secondary": "#f97316",
        "highlight": "#e2e8f0",
        "danger": "#dc2626",
        "diffuser": "#f8fafc",
    },
    "vice": {
        "surface": "#1e293b",
        "surface_alt": "#334155",
        "accent_primary": "#22d3ee",
        "accent_secondary": "#ff5c8a",
        "highlight": "#f59e0b",
        "danger": "#ef4444",
        "diffuser": "#f8fafc",
    },
    "retro": {
        "surface": "#1e293b",
        "surface_alt": "#64748b",
        "accent_primary": "#10b981",
        "accent_secondary": "#a855f7",
        "highlight": "#e2e8f0",
        "danger": "#ef4444",
        "diffuser": "#f8fafc",
    },
    "biophilic": {
        "surface": "#1e293b",
        "surface_alt": "#4d7c0f",
        "accent_primary": "#10b981",
        "accent_secondary": "#22d3ee",
        "highlight": "#f59e0b",
        "danger": "#f97316",
        "diffuser": "#f8fafc",
    },
}

_VALID_SEMANTIC_ROLES = frozenset(DOM_THEME_PALETTES["neutral"].keys())


def discover_scad_colors(scad_path: Path) -> list[dict[str, str]]:
    """Return ordered list of [{'slug': ..., 'label': ..., 'hex': ...}] for multi-color .scad models."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    has_theme_usage = any(
        tok in text
        for tok in (
            "dom_theme_color(",
            "dom_enclosure_tray_shell(",
            "with_theme(",
        )
    )
    if (
        "st_color(" not in text
        and "fdm_color(" not in text
        and "color(" not in text
        and not has_theme_usage
    ):
        return []
    token_re = re.compile(r'\b(?:ST|ER|AMB|CLR|VICE|RETRO)_[A-Z0-9_]+\b|"#[0-9a-fA-F]{6}"')
    seen_slugs: set[str] = set()
    colors: list[dict[str, str]] = []

    def _add_hex_or_token(tok_str: str) -> None:
        key = tok_str.lower() if tok_str.startswith("#") else tok_str
        info = KNOWN_SCAD_COLORS.get(key)
        if not info and tok_str.startswith("#"):
            slug = f"color_{tok_str[1:].lower()}"
            info = (slug, tok_str.upper(), tok_str)
        if info:
            slug, label, hex_val = info
            if slug not in seen_slugs:
                seen_slugs.add(slug)
                colors.append({"slug": slug, "label": label, "hex": hex_val})

    theme_m = re.search(r'\bwith_theme\s*\(\s*(?:theme_or_id\s*=\s*)?"([A-Za-z0-9_]+)"', text)
    theme_id = theme_m.group(1) if theme_m else "neutral"
    palette = DOM_THEME_PALETTES.get(theme_id, DOM_THEME_PALETTES["neutral"])
    if "dom_enclosure_tray_shell(" in text:
        _add_hex_or_token(palette["surface"])
        if not re.search(r"accent_rim\s*=\s*false", text):
            _add_hex_or_token(palette["accent_primary"])
    if theme_m and any(
        w in text
        for w in (
            "mech_rotary_click_dial_pair(",
            "mech_captive_slider_pair(",
            "mech_superformula_dial_pair(",
            "mech_wave_cam_rack_bar(",
            "mech_rotary_wave_pinion_knob(",
            "mech_circular_wave_track_3d(",
        )
    ):
        _add_hex_or_token(palette["surface"])
        _add_hex_or_token(palette["accent_primary"])
    for role_m in re.finditer(r'\bdom_theme_color\s*\(\s*(?:role\s*=\s*)?"([A-Za-z0-9_]+)"', text):
        role = role_m.group(1)
        if role in palette:
            _add_hex_or_token(palette[role])

    if ("mech_wave_cam_rack_bar(" in text) or ("st_wave_cam_rack_bar(" in text):
        if "with_theme(" in text:
            _add_hex_or_token(palette["surface"])
            _add_hex_or_token(palette["accent_primary"])
            _add_hex_or_token(palette["danger"])
            _add_hex_or_token(palette["accent_secondary"])
        else:
            _add_hex_or_token("ST_HULL_DARK")
            _add_hex_or_token("ST_LCARS_GOLD")
            _add_hex_or_token("ST_CMD_RED")
            _add_hex_or_token("ST_LCARS_AMBER")
    if ("mech_rotary_wave_pinion_knob(" in text) or ("st_rotary_wave_pinion_knob(" in text):
        if "with_theme(" in text:
            _add_hex_or_token(palette["highlight"])
            _add_hex_or_token(palette["danger"])
            _add_hex_or_token(palette["accent_secondary"])
        else:
            _add_hex_or_token("ST_STAR_SILVER")
            _add_hex_or_token("ST_CMD_RED")
            _add_hex_or_token("ST_LCARS_AMBER")
    if ("mech_circular_wave_track_3d(" in text) or ("st_circular_wave_track_3d(" in text):
        if "with_theme(" in text:
            _add_hex_or_token(palette["accent_secondary"])
        else:
            _add_hex_or_token("ST_LCARS_AMBER")

    for m in token_re.finditer(text):
        _add_hex_or_token(m.group(0).strip('"'))
    return colors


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
    env.setdefault("DOM_BORDER_WALL", 2.00)
    env.setdefault("DOM_BORDER_SLIM", 1.85)
    env.setdefault("DOM_PAD_INSET", 2.00)
    env.setdefault("DOM_PAD_RIM", 1.50)
    env.setdefault("DOM_PAD_SPRUE_OVERLAP", 1.50)
    env.setdefault("DOM_MARGIN_PART_GAP", 8.00)
    env.setdefault("DOM_MARGIN_FEATURE_GAP", 2.20)
    env.setdefault("DOM_MARGIN_SWEPT_CLEAR", 1.20)
    env.setdefault("DOM_PAD_AXLE_CLEAR", 0.25)
    env.setdefault("DOM_PAD_FLANGE_CLEAR", 0.35)
    env.setdefault("DOM_PAD_SNAP_CATCH", 0.70)
    env.setdefault("DOM_PAD_PAWL_FLEX_GAP", 0.45)
    env.setdefault("DOM_PAD_PAWL_DRUM_INSET", 0.10)
    env.setdefault("DOM_PAD_RATCHET_WALL", 3.40)
    env.setdefault("DOM_PAD_SLIDER_BOT", 0.30)
    env.setdefault("DOM_PAD_SLIDER_TOP", 0.30)
    env.setdefault("DOM_DOVETAIL_OVERHANG", 0.90)
    env.setdefault("DOM_PAD_TSLOT_CLEAR", 0.40)
    env.setdefault("DOM_PAD_TSLOT_BARB", 0.80)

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
        "dom_content_span": lambda outer_span, border=2.0, pad=0.0: outer_span - 2.0 * (border + pad),
        "dom_edge_inset": lambda outer_span, feature_span=0.0, pad=2.0, border=0.0: outer_span * 0.5 - border - pad - feature_span * 0.5,
        "dom_adjacent_center": lambda parent_span, child_radius, margin=8.0: parent_span * 0.5 + margin + child_radius,
        "dom_sprue_anchor": lambda half_span, overlap=1.5: half_span - overlap,
        "dom_sprue_target": lambda child_center, child_radius, dir_sign=1.0, overlap=1.5: child_center - dir_sign * (child_radius - overlap),
        "dom_ir_outer_r": lambda r_inner, wall_pad=3.4: r_inner + wall_pad,
        "dom_pawl_arm_len": lambda r_inner, tooth_h=0.95, tip_r=0.95: r_inner - tooth_h * 0.58 - tip_r,
        "dom_pawl_hub_r": lambda arm_len, arm_w=1.45, flex_gap=0.45: arm_len - 1.30 - max(1.15, min(1.45, arm_w * 0.82)) * 0.5 - flex_gap,
        "dom_pawl_drum_r": lambda r_hub, inset=0.10: r_hub - inset,
        "dom_dovetail_rail_y_off": lambda shutter_bot_d, rail_w=3.4, pad_bot=0.30: shutter_bot_d * 0.5 + pad_bot + rail_w * 0.5,
        "dom_dovetail_rail_top_shift": lambda overhang=0.90: overhang * 0.5,
        "dom_dovetail_rail_top_w": lambda rail_w=3.4, overhang=0.90: rail_w + overhang,
        "dom_dovetail_shutter_top_d": lambda shutter_bot_d, overhang=0.90, pad_bot=0.30, pad_top=0.30: (shutter_bot_d + 2.0 * pad_bot) - 2.0 * overhang - 2.0 * pad_top,
        "dom_dovetail_detent_rail_y": lambda shutter_bot_d, pad_bot=0.30: shutter_bot_d * 0.5 + pad_bot - 0.15,
        "dom_dovetail_detent_bump_y": lambda shutter_bot_d: shutter_bot_d * 0.5 - 0.25,
        "dom_dovetail_relief_y": lambda shutter_bot_d: max(1.8, shutter_bot_d * 0.5 - 2.3),
        "dom_socket_r": lambda r_pitch, tooth_h=0.85: r_pitch + tooth_h * 0.55 + 0.65,
        "dom_socket_min_total_h": lambda r_pitch, tooth_h=0.85, h_ratchet=2.8, axle_r=4.6, axle_clear=0.25: h_ratchet + ((r_pitch + tooth_h * 0.55 + 0.65) - (axle_r + axle_clear)) + 1.50,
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
    "std_domains.scad",
    "vitamins_specs.scad",
    "design_tokens.scad",
    "shapes_2d.scad",
    "mechanisms.scad",
    "electronics_io.scad",
    "mounting_ergonomics.scad",
    "layouts_shells.scad",
    "organic_curves.scad",
    "startrek_motifs.scad",
    "scifi_bulkhead_motifs.scad",
    "seasonal_essence_dioramas.scad",
    "vice_and_retro_palettes.scad",
    "startrek_lcars.scad",
    "engineering_decor_lib.scad",
    "BOSL2/std.scad",
)

_DYNAMIC_SCOPE_LIBS = (
    "BOSL2/",
    "fdm_std.scad",
    "domains/",
    "themes/",
    "startrek_lcars.scad",
    "engineering_decor_lib.scad",
)


def lint_scad_source(scad_path: Path) -> list[str]:
    """Static source-code linter checking OpenSCAD coding, Customizer, and DFM standards."""
    issues: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()

    title, description = parse_scad_header(scad_path)
    if not title or not description:
        issues.append("Missing leading // header banner with title and summary description")

    has_std_include = any(inc in text for inc in _STD_TESSELLATION_INCLUDES)
    has_preview_fa_fs = ("$fa" in text and "$fs" in text and "$preview" in text)
    if not (has_std_include or has_preview_fa_fs):
        issues.append(
            "Missing preview-aware tessellation ($fa/$fs gated on $preview or include <fdm_std.scad>)"
        )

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
    st_color_call_re = re.compile(r"\b(?:st_color|fdm_color)\s*\(\s*([^)]+?)\s*\)")
    theme_call_re = re.compile(r'\bwith_theme\s*\(\s*(?:theme_or_id\s*=\s*)?"([^"]*)"')
    theme_color_re = re.compile(r'\bdom_theme_color\s*\(\s*(?:role\s*=\s*)?"([^"]*)"')
    use_stmt_re = re.compile(r"^\s*use\s*<\s*([^>]+?)\s*>")
    inc_stmt_re = re.compile(r"^\s*include\s*<\s*([^>]+?)\s*>")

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

        code_part = stripped.split("//", 1)[0].strip()
        if not code_part:
            continue

        use_m = use_stmt_re.match(code_part)
        if use_m:
            used_path = use_m.group(1).strip()
            if any(lib_tok in used_path for lib_tok in _DYNAMIC_SCOPE_LIBS):
                issues.append(
                    f"Line {lineno}: 'use <{used_path}>' drops BOSL2 $parent_geom/$tag attachments and "
                    f"dynamic render_color state; use 'include <{used_path}>' instead"
                )

        inc_m = inc_stmt_re.match(code_part)
        if inc_m:
            inc_path = inc_m.group(1).strip()
            if not (scad_path.parent / inc_path).exists():
                for rel_prefix in ("../../lib", "../lib"):
                    if (scad_path.parent / rel_prefix / inc_path).exists():
                        issues.append(
                            f"Line {lineno}: 'include <{inc_path}>' does not resolve relative to "
                            f"'{scad_path.parent.name}/' (renders a blank screen in OpenSCAD GUI when "
                            f"OPENSCADPATH is unset); use 'include <{rel_prefix}/{inc_path}>' instead"
                        )
                        break

        if stop_re.match(code_part) or "{" in code_part:
            in_customizer = False

        code_no_strs = re.sub(r'"[^"]*"', '""', code_part)
        dbg_m = debug_mod_re.search(code_no_strs)
        if dbg_m:
            issues.append(f"Line {lineno}: Leftover debug modifier '{dbg_m.group(1)}' on geometry statement")

        asg_m = assign_re.match(code_part)
        if asg_m:
            var_name, var_expr = asg_m.group(1), asg_m.group(2).strip()
            if var_name == "$fn" and "$preview" not in var_expr:
                try:
                    if float(var_expr) > 32:
                        issues.append(
                            f"Line {lineno}: Unconditional global '$fn = {var_expr};' (>32) slows renders; "
                            f"gate on $preview or use $fa/$fs"
                        )
                except ValueError:
                    pass

            if in_customizer and current_group.lower() != "hidden":
                if var_name in {"eps", "render_color", "disable_sprues", "sphere_fn"} or (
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

        for tm in theme_call_re.finditer(code_part):
            t_id = tm.group(1).strip()
            if t_id not in DOM_THEME_PALETTES:
                issues.append(
                    f"Line {lineno}: Unknown theme '{t_id}' in with_theme(); valid themes: {sorted(DOM_THEME_PALETTES)}"
                )

        for rm in theme_color_re.finditer(code_part):
            role_id = rm.group(1).strip()
            if role_id not in _VALID_SEMANTIC_ROLES:
                issues.append(
                    f"Line {lineno}: Unknown semantic color role '{role_id}' in dom_theme_color(); "
                    f"valid roles: {sorted(_VALID_SEMANTIC_ROLES)}"
                )

    uncommented_lines: list[str] = []
    for raw_line in lines:
        s = raw_line.strip()
        if not s or s.startswith("//"):
            continue
        uncommented_lines.append(s.split("//", 1)[0])
    active_code = "\n".join(uncommented_lines)

    has_pawl = ("st_click_pawl_2d(" in active_code) or ("mech_click_pawl_2d(" in active_code)
    has_ratchet = (
        ("st_internal_ratchet_2d(" in active_code)
        or ("st_ratchet_wheel_2d(" in active_code)
        or ("mech_internal_ratchet_2d(" in active_code)
        or ("mech_ratchet_wheel_2d(" in active_code)
    )
    has_part_sep = (
        ("st_breakaway_sprue(" in active_code)
        or ("mech_breakaway_sprue(" in active_code)
        or ("st_rotary_axle_post(" in active_code)
        or ("mech_rotary_axle_post(" in active_code)
        or ("mech_rotary_click_dial_pair(" in active_code)
        or ("mech_superformula_dial_pair(" in active_code)
        or ('part = "' in active_code)
        or ('part="' in active_code)
    )
    if (
        has_pawl
        and has_ratchet
        and not has_part_sep
        and "module st_click_pawl_2d" not in active_code
        and "module mech_click_pawl_2d" not in active_code
    ):
        issues.append(
            "Rotary ratchet + click pawl mechanism detected without part separation "
            "(st_breakaway_sprue / mech_breakaway_sprue / st_rotary_axle_post / part selector) — rotor will print fused to stator"
        )

    for nub_fn, sock_fn in (
        ("st_rotary_ratchet_nubs(", "st_rotary_ratchet_socket("),
        ("mech_rotary_ratchet_nubs(", "mech_rotary_ratchet_socket("),
    ):
        if nub_fn in active_code and sock_fn in active_code:
            if active_code.find(nub_fn) < active_code.find(sock_fn):
                issues.append(
                    f"{nub_fn[:-1]}() called before {sock_fn[:-1]}(); "
                    "add detent nubs outside difference() after subtracting the socket so they are not erased"
                )

    numeric_scope = build_scad_numeric_scope(text)
    for m_post in re.finditer(r"\b(st_rotary_axle_post|mech_rotary_axle_post)\s*\(\s*([^)]+)\)", active_code):
        fn_name = m_post.group(1)
        args_str = m_post.group(2)
        pos_args, kw_args = parse_scad_call_args(args_str)
        has_explicit_flange = len(pos_args) >= 5 or "flange_h" in kw_args
        base_z_expr = kw_args.get("base_z") if "base_z" in kw_args else (pos_args[0] if pos_args else None)
        base_z_val = eval_scad_numeric_expr(base_z_expr, numeric_scope) if base_z_expr else 0.0
        if base_z_val is not None and base_z_val >= 3.0 and not has_explicit_flange:
            issues.append(
                f"{fn_name}(base_z={base_z_val}, ...) on elevated shelf is missing 'flange_h = 0', "
                "which adds a raised bottom flange that prevents the mating part from seating flush"
            )

    if re.search(r"\bunion\s*\(\s*\)\s*(\{\s*\}|;)", active_code):
        issues.append(
            "Empty 'union();' or 'union() {}' detected; omit dummy union children or use 1-child attachable() "
            "so .csg exports do not create null-shape OpenSCADPlaceholder nodes in FreeCAD"
        )

    for_le_patterns = (
        re.compile(
            r"\bfor\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*=[^)\n]+\)\s*\n"
            r"\s*translate\s*\(\s*\[\s*[^,\n]+,\s*[^,\n]+,\s*([^\]\n]+)\]\s*\)\s*\n"
            r"\s*linear_extrude\s*\(([^)\n]+)\)"
        ),
        re.compile(
            r"\bfor\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*=[^)\n]+\)\s*\n"
            r"\s*rotate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,[^\]\n]+\]\s*\)\s*\n"
            r"\s*translate\s*\(\s*\[\s*[^,\n]+,\s*[^,\n]+,\s*([^\]\n]+)\]\s*\)\s*\n"
            r"\s*linear_extrude\s*\(([^)\n]+)\)"
        ),
        re.compile(
            r"\bfor\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*=[^)\n]+\)\s*\n"
            r"\s*translate\s*\(\s*\[\s*[^,\n]+,\s*[^,\n]+,\s*([^\]\n]+)\]\s*\)\s*\n"
            r"\s*rotate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,[^\]\n]+\]\s*\)\s*\n"
            r"\s*linear_extrude\s*\(([^)\n]+)\)"
        ),
    )
    for pat in for_le_patterns:
        for m_fl in pat.finditer(active_code):
            loop_var, z_expr, le_args = m_fl.group(1), m_fl.group(2), m_fl.group(3)
            var_re = re.compile(r"\b" + re.escape(loop_var) + r"\b")
            if (
                not var_re.search(z_expr)
                and not var_re.search(le_args)
                and not re.search(r"\b(scale|twist|v)\s*=", le_args)
            ):
                issues.append(
                    f"Loop-invariant Z-axis linear_extrude() inside 'for ({loop_var} = ...)' violates 2D-First Booleans "
                    "and triggers FreeCAD importCSG Null input shape errors; hoist 'translate([0, 0, z]) linear_extrude(...)' "
                    "outside the 2D for loop"
                )
                break

    # Anti-Spaghetti Rule 1: Customizer 'part' must never default to "assembly" (which exports floating mid-air parts)
    enums = discover_customizer_enums(scad_path)
    if "part" in enums:
        part_default, part_opts = enums["part"]
        if part_default == "assembly" and any(o != "assembly" for o in part_opts):
            issues.append(
                'Customizer \'part\' defaults to "assembly" (exports floating mid-air parts that cause spaghetti prints '
                'when sliced directly); default \'part\' to "print_plate" or a Z=0 printable part'
            )

    # Anti-Spaghetti Rule 2: Never apply an extra 45-deg axial roll to horizontal cylinder(..., $fn = 4) diamond cutters.
    # In OpenSCAD, cylinder(..., $fn = 4) already places vertices at 0/90/180/270 deg (a 45-deg pointed diamond);
    # rotating by 45 deg around the cylinder axis turns the 45-deg diamond back into a flat-roofed square (0-deg roof overhang!).
    flat_fn4_patterns = (
        re.compile(
            r"rotate\s*\(\s*\[\s*-?90(?:\.0)?\s*,\s*-?45(?:\.0)?\s*,\s*0(?:\.0)?\s*\]\s*\)\s*"
            r"(?:scale\s*\([^)]+\)\s*)?cylinder\s*\([^;]*\$fn\s*=\s*4\b",
            re.DOTALL,
        ),
        re.compile(
            r"rotate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*-?90(?:\.0)?\s*,\s*-?45(?:\.0)?\s*\]\s*\)\s*"
            r"(?:scale\s*\([^)]+\)\s*)?cylinder\s*\([^;]*\$fn\s*=\s*4\b",
            re.DOTALL,
        ),
        re.compile(
            r"rotate\s*\(\s*\[\s*(?:0(?:\.0)?\s*,\s*-?90|-?90(?:\.0)?\s*,\s*0)(?:\.0)?\s*,\s*0(?:\.0)?\s*\]\s*\)\s*"
            r"rotate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,\s*-?45(?:\.0)?\s*\]\s*\)\s*"
            r"(?:scale\s*\([^)]+\)\s*)?cylinder\s*\([^;]*\$fn\s*=\s*4\b",
            re.DOTALL,
        ),
    )
    for fn4_pat in flat_fn4_patterns:
        if fn4_pat.search(active_code):
            issues.append(
                "45-deg axial rotation on horizontal 'cylinder(..., $fn = 4)' rotates OpenSCAD's 0/90/180/270-deg "
                "diamond vertices into a flat-roofed horizontal square (0-deg overhang / spaghetti ceiling); "
                "remove the 45-deg roll so the diamond apex points along +Z"
            )
            break

    # Anti-Spaghetti Rule 3: Never wrap a non-convex 2-square '+' cross inside a single hull() (convex-hulls into an octagon)
    cross_hull_re = re.compile(
        r"\bhull\s*\(\s*\)\s*\{\s*translate\s*\([^)]+\)\s*linear_extrude\s*\([^)]+\)\s*\{\s*"
        r"square\s*\([^;]+;\s*square\s*\([^;]+;\s*\}",
        re.DOTALL,
    )
    if cross_hull_re.search(active_code):
        issues.append(
            "Single 'hull()' wrapping two perpendicular 'square(...)' cross bars convex-hulls the '+' cross into "
            "an octagon (eroding Z=0 stem walls); use two separate X-arm and Y-arm 'hull()' blocks"
        )

    return issues

#!/usr/bin/env python3
"""Automated post-print mechanical failure auditor and auto-fixer (--fix) for OpenSCAD libraries and models."""

from __future__ import annotations

import argparse
import re
import sys
import tempfile
import time
from pathlib import Path

for _cand in (Path(__file__).resolve().parent, Path.cwd().resolve() / "scripts"):
    if (_cand / "scad_utils.py").exists():
        sys.path.insert(0, str(_cand))
        break
from scad_utils import (  # noqa: E402
    OpenSCADRunner,
    analyze_mesh,
    discover_customizer_params,
    discover_scad_files,
    evaluate_dfm,
    export_and_validate_scad,
    lint_scad_source,
    parse_stl,
    resolve_bed_size,
    split_mesh_shells,
    verify_keyhole_lip_mesh,
)

# Sourced real-world hardware & everyday object dimensions:
# param_name -> (min_mm, max_mm, nominal_mm, item_description)
SOURCED_HARDWARE_SPECS: dict[str, tuple[float, float, float, str]] = {
    # Everyday Gadgets (st01..st50)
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
    # Engineering Room Decor Hardware (er01..er35)
    "key_pitch": (18.8, 19.3, 19.05, "Standard Cherry MX 1u keyswitch center-to-center pitch (19.05 mm / 0.75 in)"),
    "hole_pitch": (104.5, 105.5, 105.0, "Standard 120 mm PC/server fan M4 screw hole spacing (105.0 mm)"),
    "decora_w": (33.1, 34.4, 33.6, "NEMA Decora rocker switch aperture width (33.3 mm + clearance)"),
    "decora_h": (66.4, 67.8, 67.0, "NEMA Decora rocker switch aperture height (66.7 mm + clearance)"),
    "screw_pitch_y": (96.3, 97.3, 96.8, "NEMA Decora wall-plate 6-32 screw spacing (3.812 in = 96.82 mm)"),
    "slot_w": (13.0, 17.5, 15.0, "M.2 2280 NVMe external SSD enclosure thickness bay (13-17 mm)"),
}

# Canonical compliant library module implementations used by --fix if a shared library regresses
CANONICAL_ST_CLICK_PAWL_2D = """module st_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    bw     = max(1.2, min(1.6, arm_w * 0.88));
    x_beam = max(2.4, arm_len - 0.75);
    x_root = max(1.2, arm_len - 3.2);
    y_top  = max(3.8, min(5.4, arm_len * 0.56));
    y_tip  = -sign(tip_drop) * min(0.8, abs(tip_drop) * 0.35);
    union() {
        // 1. Inner anchor root connecting [1.2, 0] (for x=0 wall mounts) to [x_root, y_top] (for rotor hub discs)
        hull() {
            translate([1.2, 0])
                circle(d = bw + 0.4, $fn = 16);
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.4, $fn = 16);
        }
        hull() {
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.4, $fn = 16);
            translate([x_root + 0.6, y_top])
                circle(d = bw + 0.2, $fn = 16);
        }
        // 2. Outer shoulder stepping outside the solid rotor hub perimeter at y = y_top
        hull() {
            translate([x_root + 0.6, y_top])
                circle(d = bw + 0.2, $fn = 16);
            translate([x_beam, y_top - 0.3])
                circle(d = bw, $fn = 16);
        }
        // 3. Tangential cantilever flexure beam (runs outside the rotor hub with open radial air gap behind it!)
        hull() {
            translate([x_beam, y_top - 0.3])
                circle(d = bw, $fn = 16);
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
        }
        // 4. Radial detent tooth nub at the free end of the tangential beam
        hull() {
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
            translate([arm_len, y_tip])
                circle(r = tip_r, $fn = 20);
        }
    }
}"""

CANONICAL_ST_BREAKAWAY_SPRUE = """module st_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
    w_neck = max(1.0, w * 0.56);
    p_mid1 = p1 * 0.75 + p2 * 0.25;
    p_mid2 = p1 * 0.25 + p2 * 0.75;
    linear_extrude(height = h, convexity = 4)
        union() {
            hull() {
                translate(p1) circle(d = w_neck, $fn = 16);
                translate(p_mid1) circle(d = w, $fn = 16);
            }
            hull() {
                translate(p_mid1) circle(d = w, $fn = 16);
                translate(p_mid2) circle(d = w, $fn = 16);
            }
            hull() {
                translate(p_mid2) circle(d = w, $fn = 16);
                translate(p2) circle(d = w_neck, $fn = 16);
            }
        }
}"""

CANONICAL_ST_ROTARY_AXLE_POST = """module st_rotary_axle_post(base_z = 0, post_r = 4.8, post_h = 8.0, flange_r = 7.2, flange_h = 2.4) {
    total_post_h = flange_h + post_h;
    slot_depth   = min(total_post_h - 0.8, max(2.4, post_h * 0.70));
    slot_w       = max(1.1, min(1.5, post_r * 0.28));
    up(base_z)
        difference() {
            union() {
                if (flange_h > 0)
                    cylinder(h = flange_h, r = flange_r, $fn = 36);
                cylinder(h = total_post_h - 1.0, r = post_r, $fn = 36);
                // Calibrated snap-fit retaining barb (+0.34 mm radial lip) + 45-deg top lead-in bevel
                up(total_post_h - 1.5) {
                    cylinder(h = 0.5, r1 = post_r, r2 = post_r + 0.34, $fn = 36);
                    up(0.5)
                        cylinder(h = 1.0, r1 = post_r + 0.34, r2 = post_r - 0.55, $fn = 36);
                }
            }
            // Compliant split-fork slot with 45-deg self-supporting V-root so prongs flex inward on snap-assembly
            up(total_post_h - slot_depth)
                rotate([90, 0, 0])
                    linear_extrude(height = (post_r + 1.5) * 2, center = true, convexity = 4)
                        polygon([
                            [-slot_w * 0.5, slot_depth + 1.0],
                            [-slot_w * 0.5, slot_w * 0.5],
                            [ 0.0,          0.0],
                            [ slot_w * 0.5, slot_w * 0.5],
                            [ slot_w * 0.5, slot_depth + 1.0]
                        ]);
        }
}"""

CANONICAL_ST_ROTARY_RATCHET_SOCKET = """module st_rotary_ratchet_socket(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.4,
    axle_clear = 0.25,
    total_h = 8.0,
    angles = [0, 120, 240]
) {
    r_sock = r_pitch + tooth_h * 0.55 + 0.65;
    r_bore = axle_r + axle_clear;
    cone_h = max(0.4, r_sock - r_bore);
    snap_z = max(h_ratchet + cone_h + 0.4, total_h - 1.5);
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.3, r = r_sock, $fn = 48);
    translate([0, 0, h_ratchet + 0.05])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 48);
    translate([0, 0, -0.5])
        cylinder(h = total_h + 1.0, r = r_bore, $fn = 36);
    // Top 45-deg snap-barb catch shoulder so st_rotary_axle_post locks in place!
    if (total_h > h_ratchet + cone_h + 0.8) {
        translate([0, 0, snap_z])
            cylinder(h = total_h - snap_z + 0.5, r1 = r_bore, r2 = r_bore + 0.65, $fn = 36);
    }
    // Compliant flexure relief slits 1.45 mm behind each detent nub (with 45-deg self-supporting roof!)
    for (a = angles)
        rotate([0, 0, a])
            translate([r_sock + 1.45, 0, -0.2])
                hull() {
                    linear_extrude(height = h_ratchet + 0.2)
                        st_lcars_pill_2d(1.3, 8.2);
                    translate([0, 0, h_ratchet + 0.9])
                        linear_extrude(height = 0.1)
                            st_lcars_pill_2d(0.4, 6.4);
                }
}"""

CANONICAL_ER_KEYHOLE_THRU = """module er_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0) {
    h_eff      = (total_h != undef) ? total_h : plate_h;
    lip_h      = 1.4;
    undercut_h = min(3.6, max(2.4, h_eff - 2.0));
    apex_h     = min(5.6, max(3.3, h_eff - 1.0));
    uc_w       = head_d + 0.4;
    union() {
        // 1. Lower circular screw-head entry pocket (at y = 0) with 45-deg self-supporting conical roof
        down(eps)
            cylinder(h = undercut_h + eps, d = head_d, $fn = 28);
        up(undercut_h - eps)
            cylinder(h = (apex_h - undercut_h) + eps, d1 = head_d, d2 = 2.4, $fn = 28);

        // 2. Narrow rear shaft slot through the Z=0..lip_h retaining wall (y = 0 .. +slot_len)
        down(eps)
            hull() {
                cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
                back(slot_len)
                    cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
            }

        // 3. Straight-bridged rectangular screw-head undercut track (z = lip_h .. undercut_h)
        // + 45-deg gabled ceiling (eliminates curved mid-air perimeters so slicers bridge straight across X!)
        translate([0, slot_len * 0.5 + shaft_d * 0.15, lip_h])
            rotate([90, 0, 180])
                linear_extrude(height = slot_len + shaft_d * 0.5, center = true, convexity = 4)
                    polygon([
                        [-uc_w * 0.5, 0.0],
                        [-uc_w * 0.5, undercut_h - lip_h],
                        [ -1.2,       apex_h - lip_h],
                        [  1.2,       apex_h - lip_h],
                        [ uc_w * 0.5, undercut_h - lip_h],
                        [ uc_w * 0.5, 0.0]
                    ]);
    }
}"""


def _replace_scad_module(text: str, module_name: str, replacement: str) -> tuple[str, bool]:
    """Replace an entire `module <module_name>(...) { ... }` block with balanced braces."""
    m = re.search(rf"\bmodule\s+{re.escape(module_name)}\s*\([^)]*\)\s*\{{", text)
    if not m:
        return text, False
    start_idx = m.start()
    brace_start = m.end() - 1
    depth = 0
    end_idx = -1
    for i in range(brace_start, len(text)):
        ch = text[i]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                end_idx = i + 1
                break
    if end_idx == -1:
        return text, False
    new_text = text[:start_idx] + replacement + text[end_idx:]
    return new_text, new_text != text


def audit_and_fix_shared_libraries(repo_root: Path, apply_fix: bool = False) -> tuple[list[str], list[str]]:
    """Audit shared libraries (lib/startrek_lcars.scad, lib/engineering_decor_lib.scad) and auto-fix regressions."""
    issues: list[str] = []
    fixes: list[str] = []

    lcars_path = repo_root / "lib" / "startrek_lcars.scad"
    if lcars_path.exists():
        text = lcars_path.read_text(encoding="utf-8")
        orig_text = text

        # 1. st_click_pawl_2d must use J-loop tangential compliant flexure arm (x_beam / y_top)
        if "x_beam" not in text or "y_top" not in text:
            if apply_fix:
                text, changed = _replace_scad_module(text, "st_click_pawl_2d", CANONICAL_ST_CLICK_PAWL_2D)
                if changed:
                    fixes.append("lib/startrek_lcars.scad: upgraded st_click_pawl_2d to tangential J-loop flexure arm")
            else:
                issues.append(
                    "lib/startrek_lcars.scad: st_click_pawl_2d is missing tangential J-loop flexure geometry (x_beam/y_top)"
                )

        # 2. st_breakaway_sprue must have necked-down score joints (w_neck)
        if "w_neck" not in text:
            if apply_fix:
                text, changed = _replace_scad_module(text, "st_breakaway_sprue", CANONICAL_ST_BREAKAWAY_SPRUE)
                if changed:
                    fixes.append("lib/startrek_lcars.scad: added necked-down breakaway score joints to st_breakaway_sprue")
            else:
                issues.append("lib/startrek_lcars.scad: st_breakaway_sprue is missing necked-down score joints (w_neck)")

        # 3. st_rotary_axle_post must have split-fork compression slot (slot_w) and +0.34mm snap barb
        if "slot_w" not in text or "post_r + 0.34" not in text:
            if apply_fix:
                text, changed = _replace_scad_module(text, "st_rotary_axle_post", CANONICAL_ST_ROTARY_AXLE_POST)
                if changed:
                    fixes.append(
                        "lib/startrek_lcars.scad: upgraded st_rotary_axle_post with split-fork slot and +0.34mm snap barb"
                    )
            else:
                issues.append(
                    "lib/startrek_lcars.scad: st_rotary_axle_post is missing split-fork compression slot or +0.34mm snap barb"
                )

        # 4. st_rotary_ratchet_socket must have compliant flexure relief slits (r_sock + 1.45) and top 45-deg snap-catch
        if "r_sock + 1.45" not in text or "r_bore + 0.65" not in text:
            if apply_fix:
                text, changed = _replace_scad_module(
                    text, "st_rotary_ratchet_socket", CANONICAL_ST_ROTARY_RATCHET_SOCKET
                )
                if changed:
                    fixes.append(
                        "lib/startrek_lcars.scad: upgraded st_rotary_ratchet_socket with flexure relief slits and snap-catch bevel"
                    )
            else:
                issues.append(
                    "lib/startrek_lcars.scad: st_rotary_ratchet_socket is missing compliant flexure relief slits or top snap-catch"
                )

        if apply_fix and text != orig_text:
            lcars_path.write_text(text, encoding="utf-8")

    decor_path = repo_root / "lib" / "engineering_decor_lib.scad"
    if decor_path.exists():
        text = decor_path.read_text(encoding="utf-8")
        orig_text = text

        # 5. er_keyhole_thru must use straight-bridged rectangular T-slot pocket (uc_w, apex_h)
        if "uc_w" not in text or "apex_h - lip_h" not in text:
            if apply_fix:
                text, changed = _replace_scad_module(text, "er_keyhole_thru", CANONICAL_ER_KEYHOLE_THRU)
                if changed:
                    fixes.append(
                        "lib/engineering_decor_lib.scad: upgraded er_keyhole_thru to straight-bridged rectangular T-slot"
                    )
            else:
                issues.append(
                    "lib/engineering_decor_lib.scad: er_keyhole_thru uses curved mid-air overhang instead of straight-bridged T-slot"
                )

        # 6. er_cherry_mx_keycap must use d = 5.5 mm stem boss and '+' first-layer chamfer
        if "d = 5.5" not in text or "square([4.65, 1.80]" not in text:
            if apply_fix and "d = 6.2" in text:
                new_text = text.replace("d = 6.2", "d = 5.5")
                if new_text != text:
                    text = new_text
                    fixes.append("lib/engineering_decor_lib.scad: calibrated Cherry MX keycap stem boss OD to 5.5 mm")
            else:
                issues.append(
                    "lib/engineering_decor_lib.scad: er_cherry_mx_keycap stem boss OD is not calibrated to 5.5 mm or missing '+' chamfer"
                )

        if apply_fix and text != orig_text:
            decor_path.write_text(text, encoding="utf-8")

    return issues, fixes


def audit_and_fix_model_source(scad_path: Path, apply_fix: bool = False) -> tuple[list[str], list[str]]:
    """Audit and optionally auto-fix mechanical and hardware-fit issues in a single .scad file."""
    issues: list[str] = []
    fixes: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    orig_text = text

    # 1. Check and auto-fix sourced real-world hardware & everyday object dimensions
    for p in discover_customizer_params(scad_path):
        name = p["name"]
        if name not in SOURCED_HARDWARE_SPECS:
            continue
        lo, hi, nominal, desc = SOURCED_HARDWARE_SPECS[name]
        try:
            val = float(p["default"])
        except ValueError:
            continue
        if not (lo <= val <= hi):
            if apply_fix:
                pattern = re.compile(
                    rf"^(\s*{re.escape(name)}\s*=\s*){re.escape(p['default'])}(\s*;.*)$",
                    re.MULTILINE,
                )
                new_text, count = pattern.subn(rf"\g<1>{nominal}\g<2>", text, count=1)
                if count > 0:
                    text = new_text
                    fixes.append(
                        f"{scad_path.name}: calibrated '{name}' from {val} mm to sourced nominal {nominal} mm ({desc})"
                    )
                    continue
            issues.append(
                f"Dimensional accuracy: '{name} = {val} mm' outside sourced range [{lo}, {hi}] mm for {desc}"
            )

    # 2. Check and auto-fix elevated st_rotary_axle_post(base_z >= 3.0) missing flange_h = 0
    for m_post in list(re.finditer(r"\bst_rotary_axle_post\s*\(\s*([^)]+)\)", text)):
        args_str = m_post.group(1)
        first_arg = args_str.split(",")[0].strip()
        try:
            base_z_val = float(first_arg)
        except ValueError:
            base_z_val = 0.0
        if base_z_val >= 3.0 and "flange_h" not in args_str:
            if apply_fix:
                old_call = m_post.group(0)
                new_call = f"st_rotary_axle_post({args_str}, flange_h = 0)"
                text = text.replace(old_call, new_call, 1)
                fixes.append(
                    f"{scad_path.name}: added 'flange_h = 0' to elevated st_rotary_axle_post(base_z={base_z_val}) for flush seating"
                )
            else:
                issues.append(
                    f"Elevated st_rotary_axle_post(base_z={base_z_val}) missing 'flange_h = 0' (blocks flush seating)"
                )

    # 3. Check and auto-fix unconditional high global $fn > 32
    fn_re = re.compile(r"^\s*\$fn\s*=\s*([0-9]+)\s*;\s*$", re.MULTILINE)
    for m_fn in list(fn_re.finditer(text)):
        if int(m_fn.group(1)) > 32:
            if apply_fix:
                text = text.replace(
                    m_fn.group(0),
                    "$fa = $preview ? 8 : 3;\n$fs = $preview ? 1.0 : 0.35;",
                    1,
                )
                fixes.append(f"{scad_path.name}: replaced unconditional '$fn = {m_fn.group(1)};' with preview-aware $fa/$fs")

    # 4. Check and auto-fix missing Customizer numeric slider ranges // [min:step:max]
    if apply_fix:
        lines = text.splitlines()
        in_customizer = True
        current_group = "Parameters"
        stop_re = re.compile(
            r"^\s*(?:module|function|if|for|difference|union|intersection|translate|rotate|"
            r"up|down|left|right|fwd|back|xrot|yrot|zrot|zrot_copies|xcopies|ycopies|zcopies|"
            r"cyl|cuboid|prismoid|rect|hexagon|octagon|teardrop2d)\b"
        )
        section_re = re.compile(r"^\s*/\*\s*\[([^\]]+)\]\s*\*/")
        assign_re = re.compile(r"^(\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([0-9]+(?:\.[0-9]+)?)\s*;)\s*(?://\s*(.*))?$")
        for idx, raw_line in enumerate(lines):
            s = raw_line.strip()
            if not s or s.startswith("//"):
                continue
            sec_m = section_re.match(s)
            if sec_m:
                current_group = sec_m.group(1).strip()
                continue
            code_part = s.split("//", 1)[0].strip()
            if stop_re.match(code_part) or "{" in code_part:
                in_customizer = False
            if not in_customizer or current_group.lower() == "hidden":
                continue
            asg_m = assign_re.match(raw_line)
            if asg_m:
                stmt, var_name, val_str, trailing = (
                    asg_m.group(1),
                    asg_m.group(2),
                    asg_m.group(3),
                    (asg_m.group(4) or "").strip(),
                )
                if var_name in {"eps", "render_color", "sphere_fn"} or (var_name.isupper() and "_" in var_name):
                    continue
                if not (trailing.startswith("[") and "]" in trailing):
                    val = float(val_str)
                    is_int = "." not in val_str
                    if is_int:
                        lo_b = max(1, int(round(val * 0.5)))
                        hi_b = max(lo_b + 2, int(round(val * 2.0)))
                        rng = f"[{lo_b}:1:{hi_b}]"
                    else:
                        lo_b = round(max(0.5, val * 0.7), 1)
                        hi_b = round(max(lo_b + 2.0, val * 1.4), 1)
                        step_b = 0.5 if val < 25 else 2.0
                        rng = f"[{lo_b}:{step_b}:{hi_b}]"
                    note = f" {trailing}" if trailing else ""
                    lines[idx] = f"{stmt} // {rng}{note}"
                    fixes.append(f"{scad_path.name}: added Customizer range '// {rng}' to '{var_name}'")
        text = "\n".join(lines) + ("\n" if orig_text.endswith("\n") else "")

    if apply_fix and text != orig_text:
        scad_path.write_text(text, encoding="utf-8")

    # Re-run static code linter and mechanism checks on current text
    issues.extend(lint_scad_source(scad_path))

    active_lines = [
        ln.strip().split("//", 1)[0]
        for ln in text.splitlines()
        if ln.strip() and not ln.strip().startswith("//")
    ]
    code = "\n".join(active_lines)

    # 5. Linear slider / shutter must have difference() compliant flexure relief slot or T-slot undercut
    has_linear_slider = any(tok in code for tok in ("shutter_y", "slider_y", "dam_y", "knob_y"))
    if has_linear_slider and "difference()" not in code:
        issues.append("Linear slider/shutter detected without difference() compliant flexure relief slot")

    # 6. MagSafe stand recess must be rotated onto the angled phone backrest slope
    if "magsafe_puck_d" in code and "rotate(" not in code:
        issues.append("magsafe_puck_d recess is not rotated onto the angled phone backrest slope")

    # 7. Custom 3-nub/4-nub inward detent loops must have matching compliant flexure relief slits in difference()
    has_custom_inward_nubs = (
        re.search(r"for\s*\(\s*a\s*=\s*\[\s*0\s*:\s*(?:90|120)\s*:\s*(?:240|270)\s*\]\s*\)", code) is not None
        and "st_ratchet_wheel_2d(" in code
        and "st_rotary_ratchet_socket(" not in code
    )
    if has_custom_inward_nubs and "st_rounded_rect_2d(1.3" not in code:
        issues.append(
            "Inward rotary detent nubs detected without compliant flexure relief slits (1.3 mm arched slits) behind each nub"
        )

    return issues, fixes


def verify_virtual_sprue_snip_per_part(
    runner: OpenSCADRunner,
    scad_path: Path,
    out_dir: Path,
) -> tuple[bool, int, str]:
    """Neutralize st_breakaway_sprue and verify every individual separated part is watertight and rests flat on Z=0."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    if "st_breakaway_sprue(" not in text:
        return True, 1, "1-part"

    no_sprue_text = re.sub(
        r"\bst_breakaway_sprue\s*\(",
        "if (false) st_breakaway_sprue(",
        text,
    )
    tmp_scad = scad_path.parent / f"._tmp_mech_sprue_{scad_path.name}"
    stl_out = out_dir / f"{scad_path.stem}_nosprue.stl"
    try:
        tmp_scad.write_text(no_sprue_text, encoding="utf-8")
        cmd = ["-o", str(stl_out), str(tmp_scad)]
        if runner.supports_binstl:
            cmd = ["--export-format=binstl", *cmd]
        res = runner.run(cmd, extra_mounts=[scad_path.parent, out_dir])
        if res.returncode != 0 or not stl_out.exists():
            return False, 0, "Failed to compile virtual sprue-snip mesh"

        tris = parse_stl(stl_out)
        part_shells = split_mesh_shells(tris)
        if len(part_shells) < 2:
            return (
                False,
                len(part_shells),
                f"Expected >= 2 separated moving parts after snipping sprue, found {len(part_shells)} (parts are fused!)",
            )

        for idx, shell_tris in enumerate(part_shells, start=1):
            pm = analyze_mesh(shell_tris)
            if not pm.is_watertight:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} after sprue-snip is non-watertight (open_edges={pm.open_edges})",
                )
            if abs(pm.bbox_min[2]) > 0.05:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} floats above build plate after sprue-snip (min_z={pm.bbox_min[2]:+.2f} mm != 0.00 mm)",
                )
            if pm.bed_area_mm2 < 8.0:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} has insufficient Z=0 bed contact after sprue-snip ({pm.bed_area_mm2:.1f} mm^2 < 8.0 mm^2)",
                )

        return True, len(part_shells), f"sprue->{len(part_shells)} parts"
    finally:
        tmp_scad.unlink(missing_ok=True)


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        default=[Path("models/startrek_gadgets"), Path("models/engineering_room_decor")],
        help="Paths to .scad files or directories (default: models/startrek_gadgets models/engineering_room_decor)",
    )
    p.add_argument(
        "--fix",
        action="store_true",
        help="Automatically repair shared-library mechanical regressions and out-of-spec model parameters",
    )
    p.add_argument("--bed", help="Target printer build volume X,Y,Z in mm (default: 256,256,256)")
    p.add_argument("--printer", help="Named printer build-volume preset (default: bambu-p1s)")
    p.add_argument(
        "--min-septum-mm",
        type=float,
        default=0.60,
        help="Minimum solid floor thickness above underside magnet/cavity caps in mm (default: 0.60)",
    )
    p.add_argument(
        "--skip-compile",
        action="store_true",
        help="Run fast static & library checks (and --fix) without invoking OpenSCAD 3D mesh compilation",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()
    bed_xyz = resolve_bed_size(args.bed, args.printer)

    lib_issues, lib_fixes = audit_and_fix_shared_libraries(repo_root, apply_fix=args.fix)
    for fx in lib_fixes:
        print(f"  [FIXED] {fx}")
    for iss in lib_issues:
        print(f"  [LIB-ISSUE] {iss}")

    scad_files = discover_scad_files(args.paths, repo_root)
    if not scad_files:
        print("No .scad files found to audit.", file=sys.stderr)
        return 2

    runner = OpenSCADRunner(workspace_root=repo_root)
    if not args.skip_compile:
        runner.ensure_capabilities()

    print(
        f"Auditing {len(scad_files)} model(s) + shared libraries "
        f"[fix={args.fix}, compile={not args.skip_compile}, bed={bed_xyz[0]:.0f}x{bed_xyz[1]:.0f}x{bed_xyz[2]:.0f} mm]"
    )

    failures = 0 if not lib_issues else len(lib_issues)
    total_fixes = len(lib_fixes)

    with tempfile.TemporaryDirectory(prefix="mech_audit_") as td:
        out_dir = Path(td).resolve()
        for scad_path in scad_files:
            t0 = time.perf_counter()
            issues, model_fixes = audit_and_fix_model_source(scad_path, apply_fix=args.fix)
            total_fixes += len(model_fixes)
            for fx in model_fixes:
                print(f"  [FIXED] {fx}")

            if args.skip_compile:
                passed = len(issues) == 0
                if not passed:
                    failures += 1
                    print(f"  [FAIL] {scad_path.name}")
                    for issue in dict.fromkeys(issues):
                        print(f"         [ISSUE] {issue}")
                continue

            stl_out = out_dir / f"{scad_path.stem}.stl"
            res = export_and_validate_scad(
                runner=runner,
                scad_path=scad_path,
                stl_out=stl_out,
                variant="default",
                defines=[],
                bed_xyz=bed_xyz,
                allow_multi_shell=False,
            )
            dfm_ok, dfm_issues, _ = evaluate_dfm(
                res.metrics,
                bed_xyz=bed_xyz,
                min_septum_mm=args.min_septum_mm,
            )
            issues.extend(res.errors)
            issues.extend(res.warnings)
            issues.extend(dfm_issues)

            scad_text = scad_path.read_text(encoding="utf-8")
            sprue_note = "1-part"
            if "st_breakaway_sprue(" in scad_text:
                snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip_per_part(runner, scad_path, out_dir)
                sprue_note = snip_msg if snip_ok else f"sprue->{snip_shells} FAIL"
                if not snip_ok:
                    issues.append(snip_msg)

            keyhole_note = ""
            if "er_keyhole_thru(" in scad_text and stl_out.exists():
                kh_ok, kh_valid, kh_eroded, kh_msg = verify_keyhole_lip_mesh(parse_stl(stl_out))
                keyhole_note = f" | kh_lip={kh_valid:.0f}mm2"
                if not kh_ok:
                    issues.append(kh_msg)

            dt = time.perf_counter() - t0
            m = res.metrics
            septum_str = f"{m.min_cavity_roof_mm:.2f}mm" if m.min_cavity_roof_mm is not None else "solid"
            passed = res.compile_ok and dfm_ok and len(issues) == 0
            if not passed:
                failures += 1
            tag = "PASS" if passed else "FAIL"
            print(
                f"  [{tag}] {scad_path.name:<48} | {dt:>4.2f}s | "
                f"shells={m.shells} ({sprue_note:<14}) | "
                f"septum={septum_str:<6}{keyhole_note} | "
                f"size={m.size_mm[0]:.1f}x{m.size_mm[1]:.1f}x{m.size_mm[2]:.1f} mm"
            )
            for issue in dict.fromkeys(issues):
                print(f"         [ISSUE] {issue}")

    print(
        f"\nMechanical & Hardware-Fit Audit Summary: "
        f"{len(scad_files) - (failures if not lib_issues else max(0, failures - len(lib_issues)))}/{len(scad_files)} model(s) passed, "
        f"{total_fixes} auto-fix(es) applied."
    )
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

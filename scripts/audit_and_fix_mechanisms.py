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
    KNOWN_SCAD_COLORS,
    SOURCED_HARDWARE_SPECS,
    OpenSCADRunner,
    analyze_mesh,
    build_3mf_zip_bundle,
    build_scad_numeric_scope,
    discover_customizer_params,
    discover_printable_variants,
    discover_scad_files,
    eval_scad_numeric_expr,
    evaluate_dfm,
    export_and_validate_scad,
    generate_3mf_guide_markdown,
    inspect_3mf_colors,
    lint_scad_source,
    match_sourced_hardware_spec,
    normalize_single_color_3mf,
    parse_scad_call_args,
    parse_scad_header,
    parse_stl,
    resolve_bed_size,
    split_mesh_shells,
    verify_keyhole_lip_mesh,
)

# Canonical compliant library module implementations used by --fix if a shared library regresses
CANONICAL_ST_CLICK_PAWL_2D = """module st_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    bw     = max(1.15, min(1.45, arm_w * 0.82));
    x_beam = max(2.4, arm_len - 1.30);
    x_top  = max(2.0, arm_len - 1.85);
    x_root = max(1.2, arm_len - 3.20);
    y_top  = max(3.3, min(4.1, arm_len * 0.36));
    y_tip  = -sign(tip_drop) * min(0.6, abs(tip_drop) * 0.30);
    union() {
        // 1. Inner anchor root connecting [1.2, 0] (for x=0 wall mounts) to [x_root, y_top] (for rotor hub discs)
        hull() {
            translate([1.2, 0])
                circle(d = bw + 0.35, $fn = 16);
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.30, $fn = 16);
        }
        hull() {
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.30, $fn = 16);
            translate([x_root + 0.3, y_top])
                circle(d = bw + 0.15, $fn = 16);
        }
        // 2. Outer shoulder stepping outside the solid rotor hub perimeter at y = y_top (strictly < r_tooth_peak)
        hull() {
            translate([x_root + 0.3, y_top])
                circle(d = bw + 0.15, $fn = 16);
            translate([x_top, y_top - 0.2])
                circle(d = bw, $fn = 16);
        }
        // 3. Tangential cantilever flexure beam (runs outside the rotor hub with open radial air gap behind it!)
        hull() {
            translate([x_top, y_top - 0.2])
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
                    cylinder(h = flange_h, r1 = flange_r, r2 = post_r, $fn = 36);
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
    cone_h = min(max(0.4, r_sock - r_bore), max(1.4, total_h - h_ratchet - 1.7));
    snap_z = max(h_ratchet + cone_h + 0.4, total_h - 1.3);
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.3, r = r_sock, $fn = 48);
    translate([0, 0, h_ratchet + 0.05])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 48);
    translate([0, 0, -0.5])
        cylinder(h = total_h + 1.0, r = r_bore, $fn = 36);
    // Top 45-deg snap-barb catch shoulder so st_rotary_axle_post locks in place!
    if (total_h > h_ratchet + cone_h + 0.6) {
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

    domains_dir = repo_root / "lib" / "domains"
    domains_text = (
        "\n".join(p.read_text(encoding="utf-8") for p in sorted(domains_dir.glob("*.scad")))
        if domains_dir.exists()
        else ""
    )

    lcars_path = repo_root / "lib" / "startrek_lcars.scad"
    if lcars_path.exists():
        text = lcars_path.read_text(encoding="utf-8")
        orig_text = text
        eff_lcars = text + "\n" + domains_text

        # 1. st_click_pawl_2d must use J-loop tangential compliant flexure arm (x_beam / y_top)
        if "x_beam" not in eff_lcars or "y_top" not in eff_lcars:
            if apply_fix:
                text, changed = _replace_scad_module(text, "st_click_pawl_2d", CANONICAL_ST_CLICK_PAWL_2D)
                if changed:
                    fixes.append("lib/startrek_lcars.scad: upgraded st_click_pawl_2d to tangential J-loop flexure arm")
            else:
                issues.append(
                    "lib/startrek_lcars.scad: st_click_pawl_2d is missing tangential J-loop flexure geometry (x_beam/y_top)"
                )

        # 2. st_breakaway_sprue must have necked-down score joints (w_neck)
        if "w_neck" not in eff_lcars:
            if apply_fix:
                text, changed = _replace_scad_module(text, "st_breakaway_sprue", CANONICAL_ST_BREAKAWAY_SPRUE)
                if changed:
                    fixes.append("lib/startrek_lcars.scad: added necked-down breakaway score joints to st_breakaway_sprue")
            else:
                issues.append("lib/startrek_lcars.scad: st_breakaway_sprue is missing necked-down score joints (w_neck)")

        # 3. st_rotary_axle_post must have split-fork compression slot (slot_w) and +0.34mm snap barb
        if "slot_w" not in eff_lcars or "post_r + 0.34" not in eff_lcars:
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
        if "r_sock + 1.45" not in eff_lcars or "r_bore + 0.65" not in eff_lcars:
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
        eff_decor = text + "\n" + domains_text

        # 5. er_keyhole_thru must use straight-bridged rectangular T-slot pocket (uc_w, apex_h)
        if "uc_w" not in eff_decor or "apex_h - lip_h" not in eff_decor:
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
        if "d = 5.5" not in eff_decor or "square([4.65, 1.80]" not in eff_decor:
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

    fdm_path = repo_root / "lib" / "fdm_std.scad"
    if fdm_path.exists():
        fdm_text = fdm_path.read_text(encoding="utf-8")
        if "module fdm_structural_core_cutter" not in fdm_text or '"isogrid"' not in fdm_text:
            issues.append(
                "lib/fdm_std.scad: missing multi-mode fdm_structural_core_cutter engine (honeycomb/isogrid/ortho_rib/diamond_truss/radial_web)"
            )
        if "function fdm_shape_wall_t" not in fdm_text or "function fdm_shape_rib_t" not in fdm_text:
            issues.append(
                "lib/fdm_std.scad: missing shape-adaptive wall/rib thickness helpers (fdm_shape_wall_t / fdm_shape_rib_t / fdm_shape_rim_w)"
            )
        if "scale_xy" not in fdm_text:
            issues.append(
                "lib/fdm_std.scad: fdm_structural_core_cutter is missing scale_xy Customizer scaling support"
            )

    tokens_path = repo_root / "lib" / "domains" / "design_tokens.scad"
    if tokens_path.exists():
        tok_text = tokens_path.read_text(encoding="utf-8")
        for req_sym in (
            "DOM_BORDER_WALL",
            "DOM_PAD_INSET",
            "DOM_MARGIN_PART_GAP",
            "dom_content_span",
            "dom_edge_inset",
            "dom_adjacent_center",
            "dom_pawl_arm_len",
            "dom_dovetail_rail_y_off",
            "dom_assert_in_bounds",
        ):
            if req_sym not in tok_text:
                issues.append(f"lib/domains/design_tokens.scad: missing CSS box-model token/function '{req_sym}'")

    mech_path = repo_root / "lib" / "domains" / "mechanisms.scad"
    if mech_path.exists():
        mech_text = mech_path.read_text(encoding="utf-8")
        for req_mod in (
            "mech_click_pawl_rotor_3d",
            "mech_internal_ratchet_click_pair",
            "mech_turret_pedestal_ratchet_mount",
            "mech_tslot_throttle_slot_cutter",
            "mech_tslot_throttle_detents",
            "mech_tslot_tuning_fork_knob_3d",
            "mech_assert_dovetail_fit",
            "mech_assert_pawl_ratchet_fit",
            "mech_assert_turret_well_fit",
        ):
            if req_mod not in mech_text:
                issues.append(f"lib/domains/mechanisms.scad: missing self-coupled mechanism module/guard '{req_mod}'")

    return issues, fixes


def audit_and_fix_ring_bore_vs_center_cap(
    text: str,
    scope: dict[str, float],
    scad_path: Path,
    apply_fix: bool = False,
) -> tuple[str, list[str], list[str]]:
    """General geometric check: ensure polar rings of vertical through-bores do not graze coaxial top caps/crowns.

    When an uncolored ring of vertical bore cutters inside difference() nicks the base radius r1 of a
    colored coaxial cap/crown cylinder, OpenSCAD exports the grazed cut triangles with its default
    negative-CSG green color (#9DCB51), polluting the cap's single-color .3MF layer.
    """
    issues: list[str] = []
    fixes: list[str] = []

    ring_bore_re = re.compile(
        r"zrot_copies\s*\([^)]*\)\s*translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*0(?:\.0)?\s*,\s*([^\]]+)\]\s*\)\s*cylinder\s*\(([^)]+)\)",
        re.DOTALL,
    )
    bore_rings: list[tuple[float, float, float, float]] = []
    for m_ring in ring_bore_re.finditer(text):
        r_ring = eval_scad_numeric_expr(m_ring.group(1), scope)
        z_bore = eval_scad_numeric_expr(m_ring.group(2), scope)
        pos_a, kw_a = parse_scad_call_args(m_ring.group(3))
        h_expr = kw_a.get("h") or (pos_a[0] if pos_a else "")
        h_bore = eval_scad_numeric_expr(h_expr, scope)
        bore_r: float | None = None
        if "d" in kw_a:
            d_val = eval_scad_numeric_expr(kw_a["d"], scope)
            if d_val is not None:
                bore_r = d_val * 0.5
        elif "r" in kw_a:
            bore_r = eval_scad_numeric_expr(kw_a["r"], scope)
        if r_ring is not None and z_bore is not None and h_bore is not None and bore_r is not None:
            r_inner_clear = r_ring - bore_r
            if r_inner_clear > 1.0:
                bore_rings.append((r_inner_clear, z_bore, z_bore + h_bore, r_ring))

    if not bore_rings:
        return text, issues, fixes

    cap_re = re.compile(
        r"(?:up\s*\(\s*([^)]+)\s*\)|translate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,\s*([^\]]+)\]\s*\))\s*cylinder\s*\(([^)]+)\)"
    )
    for m_cap in list(cap_re.finditer(text)):
        z_cap_expr = m_cap.group(1) if m_cap.group(1) is not None else m_cap.group(2)
        z_cap = eval_scad_numeric_expr(z_cap_expr, scope)
        pos_c, kw_c = parse_scad_call_args(m_cap.group(3))
        h_cap_expr = kw_c.get("h") or (pos_c[0] if pos_c else "")
        h_cap = eval_scad_numeric_expr(h_cap_expr, scope)
        r1_expr = kw_c.get("r1") or kw_c.get("r")
        r2_expr = kw_c.get("r2")
        if z_cap is None or h_cap is None or not r1_expr:
            continue
        r1_val = eval_scad_numeric_expr(r1_expr, scope)
        r2_val = eval_scad_numeric_expr(r2_expr, scope) if r2_expr else r1_val
        if r1_val is None or z_cap <= 10.0:
            continue

        for r_inner_clear, z_b0, z_b1, r_ring in bore_rings:
            # Check if the coaxial cap sits near the top of the bore ring and its r1 grazes past r_inner_clear
            if (z_b1 - 12.0 <= z_cap < z_b1) and (r_inner_clear - 0.05 < r1_val <= r_inner_clear + 2.5):
                safe_r1 = round(r_inner_clear - 0.3, 1)
                if apply_fix:
                    old_seg = m_cap.group(0)
                    new_seg = re.sub(r"\br1\s*=\s*[0-9.]+", f"r1 = {safe_r1}", old_seg)
                    if r2_val is not None and r2_val >= safe_r1:
                        safe_r2 = round(max(1.0, safe_r1 - 2.0), 1)
                        new_seg = re.sub(r"\br2\s*=\s*[0-9.]+", f"r2 = {safe_r2}", new_seg)
                    if new_seg != old_seg:
                        text = text.replace(old_seg, new_seg, 1)
                        fixes.append(
                            f"{scad_path.name}: narrowed coaxial top cap r1 from {r1_val} to {safe_r1} mm to clear polar bore ring (r_inner={r_inner_clear:.2f} mm)"
                        )
                else:
                    issues.append(
                        f"Coaxial cap at z={z_cap} mm has base radius r1={r1_val} mm exceeding polar bore ring inner clearance "
                        f"r_inner={r_inner_clear:.2f} mm (r_ring={r_ring:.1f} mm) — bore cutters graze cap and leak 2nd color in .3MF"
                    )
    return text, issues, fixes


def audit_cam_lift_follower_mechanism(
    code: str,
    text: str,
    scope: dict[str, float],
) -> list[str]:
    """General mechanical audit for any rotary/linear cam-lift pop-up follower mechanism."""
    issues: list[str] = []
    cam_mod_defs = re.findall(r"\bmodule\s+([A-Za-z0-9_]*cam_track[A-Za-z0-9_]*)\s*\(", code)
    has_lift_param = any(k in scope for k in ("pop_up_lift", "cam_lift", "follower_lift"))
    if not cam_mod_defs and not has_lift_param:
        return issues

    has_cam_call = any(
        len(re.findall(rf"\b{re.escape(m_name)}\s*\(", code)) >= 2 for m_name in cam_mod_defs
    ) or bool(re.search(r"\b[A-Za-z0-9_]*(?:cam_track|wave_track|wave_cam_rack_bar)[A-Za-z0-9_]*\s*\(", code))
    if not has_cam_call:
        issues.append(
            "Cam-lift mechanism defines a lift parameter or cam_track module without instantiating the cam track in the stationary base"
        )

    lift_val = scope.get("pop_up_lift") or scope.get("cam_lift") or scope.get("follower_lift")
    cam_clear_val = scope.get("cam_clear_h")
    if lift_val is not None and cam_clear_val is not None and cam_clear_val < lift_val + 1.0:
        issues.append(
            f"Underside cam-clearance chamber height (cam_clear_h={cam_clear_val:.1f} mm) is insufficient for "
            f"cam lift height ({lift_val:.1f} mm; require >= {lift_val + 1.0:.1f} mm)"
        )
    return issues


def audit_and_fix_model_source(scad_path: Path, apply_fix: bool = False) -> tuple[list[str], list[str]]:
    """Audit and optionally auto-fix mechanical and hardware-fit issues in a single .scad file."""
    issues: list[str] = []
    fixes: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    orig_text = text

    # 1. Check and auto-fix sourced real-world hardware & everyday object dimensions (exact + pattern match)
    for p in discover_customizer_params(scad_path):
        name = p["name"]
        spec = match_sourced_hardware_spec(name)
        if spec is None:
            continue
        lo, hi, nominal, desc = spec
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

    scope = build_scad_numeric_scope(text)

    # 2. Check and auto-fix elevated st_rotary_axle_post(base_z >= 3.0) missing explicit flange_h
    for m_post in list(re.finditer(r"\bst_rotary_axle_post\s*\(\s*([^)]+)\)", text)):
        args_str = m_post.group(1)
        pos_args, kw_args = parse_scad_call_args(args_str)
        has_explicit_flange = len(pos_args) >= 5 or "flange_h" in kw_args
        base_z_val = eval_scad_numeric_expr(pos_args[0], scope) if pos_args else 0.0
        if base_z_val is not None and base_z_val >= 3.0 and not has_explicit_flange:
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

    # 5. General polar bore-ring vs. coaxial cap grazing interference check & auto-fix
    text, ring_issues, ring_fixes = audit_and_fix_ring_bore_vs_center_cap(
        text=text,
        scope=scope,
        scad_path=scad_path,
        apply_fix=apply_fix,
    )
    issues.extend(ring_issues)
    fixes.extend(ring_fixes)

    # 5b. Auto-fix 45-deg axial roll on horizontal cylinder(..., $fn = 4) diamond cutters
    if apply_fix:
        chained_fn4_re = re.compile(
            r"(rotate\s*\(\s*\[\s*(?:0(?:\.0)?\s*,\s*-?90|-?90(?:\.0)?\s*,\s*0)(?:\.0)?\s*,\s*0(?:\.0)?\s*\]\s*\)\s*)"
            r"rotate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,\s*-?45(?:\.0)?\s*\]\s*\)\s*"
            r"((?:scale\s*\([^)]+\)\s*)?cylinder\s*\([^;]*\$fn\s*=\s*4\b)",
            re.DOTALL,
        )
        new_text, cnt1 = chained_fn4_re.subn(r"\1\2", text)
        inline_fn4_re = re.compile(
            r"rotate\s*\(\s*\[\s*(-?90(?:\.0)?)\s*,\s*-?45(?:\.0)?\s*,\s*0(?:\.0)?\s*\]\s*\)"
            r"(\s*(?:scale\s*\([^)]+\)\s*)?cylinder\s*\([^;]*\$fn\s*=\s*4\b)",
            re.DOTALL,
        )
        new_text, cnt2 = inline_fn4_re.subn(r"rotate([\1, 0, 0])\2", new_text)
        if cnt1 + cnt2 > 0:
            text = new_text
            fixes.append(
                f"{scad_path.name}: removed {cnt1 + cnt2} 45-deg axial rotation(s) on horizontal cylinder(..., $fn=4) diamond cutter(s)"
            )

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

    # 6. Linear slider / shutter must have difference() compliant flexure relief slot or T-slot undercut
    has_linear_slider = any(tok in code for tok in ("shutter_y", "slider_y", "dam_y", "knob_y"))
    if has_linear_slider and "difference()" not in code:
        issues.append("Linear slider/shutter detected without difference() compliant flexure relief slot")

    # 7. MagSafe stand recess must be rotated onto the angled phone backrest slope
    if "magsafe_puck_d" in code and "rotate(" not in code:
        issues.append("magsafe_puck_d recess is not rotated onto the angled phone backrest slope")

    # 8. Custom 3-nub/4-nub inward detent loops must have matching compliant flexure relief slits in difference()
    has_custom_inward_nubs = (
        re.search(r"for\s*\(\s*a\s*=\s*\[\s*0\s*:\s*(?:90|120)\s*:\s*(?:240|270)\s*\]\s*\)", code) is not None
        and "st_ratchet_wheel_2d(" in code
        and "st_rotary_ratchet_socket(" not in code
    )
    if has_custom_inward_nubs and "st_rounded_rect_2d(1.3" not in code:
        issues.append(
            "Inward rotary detent nubs detected without compliant flexure relief slits (1.3 mm arched slits) behind each nub"
        )

    # 9. General cam-lift / pop-up follower mechanism verification
    issues.extend(audit_cam_lift_follower_mechanism(code=code, text=text, scope=scope))

    # 10. Physical assembly & mating-fit verification (dovetail rail channel vs slider, rotor well vs rotor radius)
    issues.extend(audit_physical_mating_fit(code=code, text=text, scope=scope))

    return issues, fixes


def audit_physical_mating_fit(code: str, text: str, scope: dict[str, float]) -> list[str]:
    """Verify physical assembly compatibility between mating Part A and Part B/C features."""
    issues: list[str] = []

    # A. Inline dovetail rail pair vs. inline dovetail shutter cross-section fit
    rail_re = re.compile(
        r"translate\s*\(\s*\[\s*[^,\]]+\s*,\s*[^,\]]+\+\s*sy\s*\*\s*([^,\]]+)\s*,[^\]]+\]\s*\)\s*"
        r"hull\s*\(\s*\)\s*\{\s*linear_extrude\s*\([^)]+\)\s*(?:st_lcars_pill_2d|dom_pill_2d)\s*\(\s*[^,]+\s*,\s*([^)]+)\)\s*;\s*"
        r"translate\s*\(\s*\[\s*0(?:\.0)?\s*,\s*-sy\s*\*\s*([^,\]]+)\s*,[^\]]+\]\s*\)\s*"
        r"linear_extrude\s*\([^)]+\)\s*(?:st_lcars_pill_2d|dom_pill_2d)\s*\(\s*[^,]+\s*,\s*([^)]+)\)\s*;",
        re.DOTALL,
    )
    shutter_re = re.compile(
        r"hull\s*\(\s*\)\s*\{\s*(?:(?:up|translate)\s*\([^)]+\)\s*)?linear_extrude\s*\([^)]+\)\s*(?:st_rounded_rect_2d|dom_rounded_rect_2d)\s*\(\s*[^,]+\s*,\s*([^,)]+)\s*,[^)]+\)\s*;\s*"
        r"(?:up|translate)\s*\([^)]+\)\s*linear_extrude\s*\([^)]+\)\s*(?:st_rounded_rect_2d|dom_rounded_rect_2d)\s*\(\s*[^,]+\s*,\s*([^,)]+)\s*,[^)]+\)\s*;",
        re.DOTALL,
    )
    m_rail = rail_re.search(code)
    if m_rail:
        ry_off = eval_scad_numeric_expr(m_rail.group(1), scope)
        rw_bot = eval_scad_numeric_expr(m_rail.group(2), scope)
        shift = eval_scad_numeric_expr(m_rail.group(3), scope)
        rw_top = eval_scad_numeric_expr(m_rail.group(4), scope)
        sh_bot = None
        sh_top = None
        for cand_shut in shutter_re.finditer(code[m_rail.end() :]):
            cb = eval_scad_numeric_expr(cand_shut.group(1), scope)
            ct = eval_scad_numeric_expr(cand_shut.group(2), scope)
            if cb is not None and ct is not None and float(cb) >= float(ct):
                sh_bot, sh_top = cb, ct
                break
        if all(v is not None for v in (ry_off, rw_bot, shift, rw_top, sh_bot, sh_top)):
            ch_bot = 2.0 * (float(ry_off) - float(rw_bot) * 0.5)  # type: ignore[arg-type]
            ch_top = 2.0 * (float(ry_off) - float(shift) - float(rw_top) * 0.5)  # type: ignore[arg-type]
            if float(sh_bot) > ch_bot - 0.20:  # type: ignore[arg-type]
                issues.append(
                    f"Dovetail slider bottom width ({float(sh_bot):.2f} mm) exceeds rail bottom channel ({ch_bot:.2f} mm)"  # type: ignore[arg-type]
                )
            if float(sh_top) > ch_top - 0.20:  # type: ignore[arg-type]
                issues.append(
                    f"Dovetail slider top width ({float(sh_top):.2f} mm) exceeds rail top opening ({ch_top:.2f} mm)"  # type: ignore[arg-type]
                )
            if float(sh_bot) < ch_top + 0.30:  # type: ignore[arg-type]
                issues.append(
                    f"Dovetail slider bottom width ({float(sh_bot):.2f} mm) is not wide enough to stay captive under rail top opening ({ch_top:.2f} mm)"  # type: ignore[arg-type]
                )

    # B. External ratchet socket rotor vs. recessed turret well on Part A
    if "rotary_ratchet_socket(" in code:
        ap_m = re.search(r"(?:st|mech)_rotary_axle_post\s*\(([^)]+)\)", code)
        if ap_m:
            ap_pos, ap_kw = parse_scad_call_args(ap_m.group(1))
            base_z_expr = ap_kw.get("base_z") or (ap_pos[0] if ap_pos else "")
            base_z_val = eval_scad_numeric_expr(base_z_expr, scope)
            base_h_val = scope.get("base_h")
            r_rotor_val = (
                scope.get("r_star")
                or scope.get("r_blade")
                or scope.get("r_lid")
                or scope.get("r_coin")
                or scope.get("bezel_r")
            )
            if (
                base_z_val is not None
                and base_h_val is not None
                and r_rotor_val is not None
                and abs(base_z_val - base_h_val) <= 0.4
            ):
                # Check if Part A extrudes a tall annular wall (> 6 mm) at (0,0) with an inner cutout smaller than r_rotor
                for m_well in re.finditer(
                    r"up\s*\(\s*base_h\s*-\s*0\.2\s*\)\s*linear_extrude\s*\(\s*height\s*=\s*([^,)]+)[^)]*\)\s*difference\s*\(\s*\)\s*\{[^}]*circle\s*\(\s*r\s*=\s*([^,)]+)",
                    code,
                    re.DOTALL,
                ):
                    well_h = eval_scad_numeric_expr(m_well.group(1), scope)
                    well_r = eval_scad_numeric_expr(m_well.group(2), scope)
                    if well_h is not None and well_r is not None and well_h > 6.0 and r_rotor_val > well_r - 0.5:
                        issues.append(
                            f"Rotor radius ({r_rotor_val:.1f} mm) cannot fit inside Part A's recessed turret well (inner r={well_r:.1f} mm, h={well_h:.1f} mm) to reach axle at z={base_z_val:.1f} mm"
                        )

    return issues


def audit_and_fix_3mf_artifacts(repo_root: Path, apply_fix: bool = False) -> tuple[list[str], list[str]]:
    """Audit rendered .3mf files to guarantee 1 color per .3mf file and verify _all_3mf.zip bundles."""
    import zipfile

    issues: list[str] = []
    fixes: list[str] = []

    slug_to_color: dict[str, tuple[str, str]] = {}
    for slug, label, hex_val in KNOWN_SCAD_COLORS.values():
        slug_to_color.setdefault(slug, (label, hex_val))

    for rel_dir in ("output/3mf", "build/site/assets/3mf"):
        root_3mf = repo_root / rel_dir
        if not root_3mf.exists():
            continue
        for tmf_path in sorted(root_3mf.rglob("*.3mf")):
            needs_norm = False
            try:
                bases = inspect_3mf_colors(tmf_path)
                if len(bases) != 1:
                    needs_norm = True
            except Exception:
                needs_norm = True

            if needs_norm:
                matched_label = "Primary Filament"
                matched_hex = "#1E293B"
                for slug, (c_lbl, c_hex) in slug_to_color.items():
                    if tmf_path.stem.endswith(f"_{slug}"):
                        matched_label = c_lbl
                        matched_hex = c_hex
                        break
                if apply_fix:
                    if normalize_single_color_3mf(
                        tmf_path,
                        color_name=matched_label,
                        color_hex=matched_hex,
                        object_name=f"{tmf_path.stem} ({matched_label} {matched_hex.upper()})",
                    ):
                        fixes.append(
                            f"{tmf_path.relative_to(repo_root)}: normalized .3mf to strictly 1 color ({matched_label} {matched_hex.upper()})"
                        )
                    else:
                        issues.append(
                            f"{tmf_path.relative_to(repo_root)}: failed to normalize multi-color .3mf file"
                        )
                else:
                    issues.append(
                        f"{tmf_path.relative_to(repo_root)}: .3mf contains multiple colors or per-triangle material overrides (causes unwanted Prime Tower in Bambu Studio)"
                    )

        if rel_dir == "build/site/assets/3mf":
            for model_dir in sorted(p for p in root_3mf.iterdir() if p.is_dir()):
                tmfs = sorted(model_dir.glob("*.3mf"))
                if not tmfs:
                    continue
                zips = sorted(model_dir.glob("*_all_3mf.zip"))
                needs_bundle_rebuild = not zips
                for zp in zips:
                    try:
                        with zipfile.ZipFile(zp, "r") as zf:
                            names = set(zf.namelist())
                            if "README.md" not in names:
                                needs_bundle_rebuild = True
                            else:
                                readme_txt = zf.read("README.md").decode("utf-8", errors="replace")
                                if "Load these files as a single object with multiple parts?" not in readme_txt and len(tmfs) > 1:
                                    needs_bundle_rebuild = True
                    except Exception:
                        needs_bundle_rebuild = True

                if needs_bundle_rebuild:
                    if apply_fix:
                        m_id = model_dir.name
                        scad_matches = list((repo_root / "models").rglob(f"{m_id}.scad"))
                        scad_p = scad_matches[0] if scad_matches else None
                        title, desc = parse_scad_header(scad_p) if scad_p else (m_id.replace("_", " ").title(), "")
                        params = discover_customizer_params(scad_p) if scad_p else []
                        full_tmf = model_dir / f"{m_id}.3mf"
                        single_p = full_tmf if full_tmf.exists() else tmfs[0]
                        color_entries: list[dict] = []
                        for tp in tmfs:
                            for slug, (c_lbl, c_hex) in slug_to_color.items():
                                if tp.stem == f"{m_id}_{slug}":
                                    color_entries.append(
                                        {
                                            "slug": slug,
                                            "label": c_lbl,
                                            "hex": c_hex,
                                            "filename": tp.name,
                                            "size_kb": round(tp.stat().st_size / 1024.0, 1),
                                            "path": tp,
                                        }
                                    )
                                    break
                        guide_md = generate_3mf_guide_markdown(
                            scad_path=scad_p,
                            model_id=m_id,
                            title=title,
                            description=desc,
                            variant_id="default",
                            variant_label="Default",
                            single_threemf_name=single_p.name if single_p else None,
                            single_threemf_kb=round(single_p.stat().st_size / 1024.0, 1) if single_p else None,
                            color_files=color_entries,
                            customizer_params=params,
                        )
                        zip_out = model_dir / f"{m_id}_all_3mf.zip"
                        guide_out = model_dir / f"{m_id}_3mf_guide.md"
                        build_3mf_zip_bundle(
                            zip_out_path=zip_out,
                            guide_md_text=guide_md,
                            single_threemf_path=single_p,
                            color_threemf_entries=color_entries,
                            guide_out_path=guide_out,
                        )
                        fixes.append(f"{zip_out.relative_to(repo_root)}: rebuilt All-.3MF + README.md .zip bundle")
                    else:
                        issues.append(
                            f"{model_dir.relative_to(repo_root)}: missing or incomplete *_all_3mf.zip bundle with README.md Bambu Studio multi-part import instructions"
                        )

    return issues, fixes


def _has_breakaway_sprue_call(text: str) -> bool:
    return any(
        tok in text
        for tok in (
            "st_breakaway_sprue(",
            "mech_breakaway_sprue(",
            "mech_rotary_click_dial_pair(",
            "mech_superformula_dial_pair(",
            "mech_captive_slider_pair(",
            "dom_print_plate_sprue_row(",
            "sprue_from_x",
        )
    )


def verify_virtual_sprue_snip_per_part(
    runner: OpenSCADRunner,
    scad_path: Path,
    out_dir: Path,
) -> tuple[bool, int, str]:
    """Neutralize breakaway sprues and verify every individual separated part is watertight and rests flat on Z=0."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    if not _has_breakaway_sprue_call(text):
        return True, 1, "1-part"

    no_sprue_text = re.sub(
        r"\b(st_breakaway_sprue|mech_breakaway_sprue)\s*\(",
        r"if (false) \1(",
        text,
    )
    tmp_scad = scad_path.parent / f"._tmp_mech_sprue_{scad_path.name}"
    stl_out = out_dir / f"{scad_path.stem}_nosprue.stl"
    try:
        tmp_scad.write_text(no_sprue_text, encoding="utf-8")
        cmd = ["-D", "disable_sprues=true", "-o", str(stl_out), str(tmp_scad)]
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
            if pm.mid_air_islands > 0:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} after sprue-snip has {pm.mid_air_islands} unanchored mid-air spaghetti island(s)",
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
        default=[],
        help="Paths to .scad files or directories (default: all .scad models across workspace collections)",
    )
    p.add_argument(
        "--fix",
        action="store_true",
        help="Automatically repair shared-library mechanical regressions, .3MF single-color purity, and out-of-spec model parameters",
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
    tmf_issues, tmf_fixes = audit_and_fix_3mf_artifacts(repo_root, apply_fix=args.fix)
    lib_issues.extend(tmf_issues)
    lib_fixes.extend(tmf_fixes)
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

            variants = discover_printable_variants(scad_path)
            v_name, v_defs = variants[0]
            stl_out = out_dir / f"{scad_path.stem}_{v_name}.stl"
            res = export_and_validate_scad(
                runner=runner,
                scad_path=scad_path,
                stl_out=stl_out,
                variant=v_name,
                defines=v_defs,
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
            if _has_breakaway_sprue_call(scad_text):
                snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip_per_part(runner, scad_path, out_dir)
                sprue_note = snip_msg if snip_ok else f"sprue->{snip_shells} FAIL"
                if not snip_ok:
                    issues.append(snip_msg)

            keyhole_note = ""
            if ("er_keyhole_thru(" in scad_text or "mnt_keyhole_thru(" in scad_text) and stl_out.exists():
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

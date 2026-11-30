#!/usr/bin/env python3
"""Deep mechanical usability, dimensional accuracy, magnet-septum ray-cast, and virtual sprue-snip auditor for OpenSCAD (.scad) functional gadgets."""

from __future__ import annotations

import argparse
import math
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
    SOURCED_HARDWARE_SPECS,
    OpenSCADRunner,
    analyze_mesh,
    build_scad_numeric_scope,
    discover_customizer_params,
    discover_printable_variants,
    discover_scad_files,
    evaluate_dfm,
    export_and_validate_scad,
    inspect_3mf_colors,
    lint_scad_source,
    match_sourced_hardware_spec,
    parse_stl,
    resolve_bed_size,
    split_mesh_shells,
    verify_keyhole_lip_mesh,
)
from audit_and_fix_mechanisms import (  # noqa: E402
    audit_and_fix_ring_bore_vs_center_cap,
    audit_cam_lift_follower_mechanism,
)

# Backwards-compatible alias for callers importing SOURCED_DIMENSION_SPECS
SOURCED_DIMENSION_SPECS: dict[str, tuple[float, float, str]] = {
    k: (lo, hi, desc) for k, (lo, hi, _, desc) in SOURCED_HARDWARE_SPECS.items()
}


def audit_sourced_dimensions(scad_path: Path) -> list[str]:
    """Verify Customizer parameter defaults against sourced real-world everyday item tolerances (exact + pattern match)."""
    issues: list[str] = []
    for p in discover_customizer_params(scad_path):
        name = p["name"]
        spec = match_sourced_hardware_spec(name)
        if spec is None:
            continue
        lo, hi, _, desc = spec
        try:
            val = float(p["default"])
        except ValueError:
            continue
        if not (lo <= val <= hi):
            issues.append(
                f"Dimensional accuracy: '{name} = {val} mm' outside sourced range "
                f"[{lo}, {hi}] mm for {desc}"
            )
    return issues


def audit_mechanism_patterns(scad_path: Path) -> list[str]:
    """Static checks for functional mechanism pitfalls (sliders, shutters, MagSafe tilt, cam-lift, polar bore grazing)."""
    issues: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    active_lines = [
        ln.strip().split("//", 1)[0]
        for ln in text.splitlines()
        if ln.strip() and not ln.strip().startswith("//")
    ]
    code = "\n".join(active_lines)
    scope = build_scad_numeric_scope(text)

    # 1. Linear sliding shutter/dam/cursor must have a difference() flexure relief slot
    has_linear_slider = any(tok in code for tok in ("shutter_y", "slider_y", "dam_y", "knob_y"))
    has_relief_impl = any(
        tok in code
        for tok in (
            "difference()",
            "st_dovetail_shutter_plate(",
            "mech_dovetail_shutter_plate(",
            "mech_captive_slider_pair(",
        )
    )
    if has_linear_slider and not has_relief_impl:
        issues.append(
            "Linear slider/shutter detected without difference() compliant flexure relief slot"
        )

    # 2. MagSafe stand recess must be tilted to match the angled phone backrest
    if "magsafe_puck_d" in code and not any(tok in code for tok in ("rotate(", "xrot(", "attach(")):
        issues.append(
            "magsafe_puck_d recess is not rotated onto the angled phone backrest slope"
        )

    # 3. General polar bore-ring vs. coaxial cap grazing interference check
    _, ring_issues, _ = audit_and_fix_ring_bore_vs_center_cap(
        text=text,
        scope=scope,
        scad_path=scad_path,
        apply_fix=False,
    )
    issues.extend(ring_issues)

    # 4. General cam-lift / pop-up follower mechanism verification
    issues.extend(audit_cam_lift_follower_mechanism(code=code, text=text, scope=scope))

    return issues


def _has_sprue_call(text: str) -> bool:
    if "face_complete_assembly(" in text and '"articulated"' in text and 'mechanism_mode = "static"' not in text:
        return True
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


def verify_virtual_sprue_snip(
    runner: OpenSCADRunner,
    scad_path: Path,
    out_dir: Path,
) -> tuple[bool, int, str]:
    """Compile model with breakaway sprues neutralized and verify moving parts separate cleanly (shells >= 2)."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    if not _has_sprue_call(text):
        return True, 1, "single-piece"

    no_sprue_text = re.sub(
        r"\b(st_breakaway_sprue|mech_breakaway_sprue)\s*\(",
        r"if (false) \1(",
        text,
    )
    tmp_scad = scad_path.parent / f"._tmp_sprue_audit_{scad_path.name}"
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
                return False, len(part_shells), f"Separated part #{idx} after sprue-snip is non-watertight"
            if abs(pm.bbox_min[2]) > 0.05:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} floats above Z=0 after sprue-snip (min_z={pm.bbox_min[2]:+.2f} mm)",
                )
            if pm.bed_area_mm2 < 8.0:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} has insufficient Z=0 bed contact ({pm.bed_area_mm2:.1f} mm^2 < 8.0 mm^2)",
                )
            if pm.mid_air_islands > 0:
                return (
                    False,
                    len(part_shells),
                    f"Separated part #{idx} after sprue-snip has {pm.mid_air_islands} unanchored mid-air spaghetti island(s)",
                )
        swept_issues = verify_assembled_mechanism_clearance(scad_path, part_shells)
        if swept_issues:
            return False, len(part_shells), "; ".join(swept_issues)
        return True, len(part_shells), f"separates into {len(part_shells)} watertight parts"
    finally:
        tmp_scad.unlink(missing_ok=True)


def _sample_tri_in_z_slab(
    tri: tuple[tuple[float, float, float], tuple[float, float, float], tuple[float, float, float]],
    z_lo: float,
    z_hi: float,
) -> list[tuple[float, float, float]]:
    """Return vertices and Z-slice edge-interpolated points on `tri` inside `[z_lo, z_hi]`."""
    zs = (tri[0][2], tri[1][2], tri[2][2])
    if max(zs) < z_lo or min(zs) > z_hi:
        return []
    pts = [v for v in tri if z_lo <= v[2] <= z_hi]
    edges = ((tri[0], tri[1]), (tri[1], tri[2]), (tri[2], tri[0]))
    for z_t in (z_lo, 0.5 * (z_lo + z_hi), z_hi):
        for a, b in edges:
            if (a[2] - z_t) * (b[2] - z_t) <= 0.0 and abs(b[2] - a[2]) > 1e-6:
                u = (z_t - a[2]) / (b[2] - a[2])
                if 0.0 <= u <= 1.0:
                    pts.append((a[0] + u * (b[0] - a[0]), a[1] + u * (b[1] - a[1]), z_t))
    return pts


def verify_assembled_mechanism_clearance(
    scad_path: Path,
    part_shells: list,
) -> list[str]:
    """Verify stationary Part A has zero obstructing geometry inside Part B/C's assembled rotary or slider swept path."""
    if len(part_shells) < 2 or not scad_path.exists():
        return []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    clean = re.sub(r"//[^\n]*", "", text)
    scope = build_scad_numeric_scope(text)

    arrays: dict[str, list[float]] = {}
    for m in re.finditer(r"\b([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\[\s*([-+0-9.,\s]+)\s*\]\s*;", clean):
        nums = [float(x.strip()) for x in m.group(2).split(",") if x.strip()]
        if nums:
            arrays[m.group(1)] = nums

    vec2s: dict[str, tuple[str, str]] = {}
    for m in re.finditer(r"\b([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]\s*;", clean):
        vec2s[m.group(1)] = (m.group(2).strip(), m.group(3).strip())

    def eval_expr(expr: str | None, fallback: float | None = 0.0) -> float | None:
        if expr is None:
            return fallback
        s = str(expr).strip()
        if not s:
            return fallback
        for vk, (vx, vy) in vec2s.items():
            s = re.sub(rf"\b{re.escape(vk)}\s*\[\s*0\s*\]", f"({vx})", s)
            s = re.sub(rf"\b{re.escape(vk)}\s*\[\s*1\s*\]", f"({vy})", s)
        for k, v in sorted(scope.items(), key=lambda kv: -len(kv[0])):
            s = re.sub(rf"\b{re.escape(k)}\b", f"({v})", s)
        if not re.match(r"^[-+*/()\d.\s]+$", s):
            return fallback
        try:
            return float(eval(s, {"__builtins__": {}}, {}))
        except Exception:
            return fallback

    r_pitch_max = 6.8
    for m in re.finditer(r"(?:st|mech)_ratchet_wheel_2d\s*\(\s*(?:r_pitch\s*=\s*)?([^,)]+)", clean):
        rp = eval_expr(m.group(1), 6.8)
        if rp is not None and rp > r_pitch_max:
            r_pitch_max = rp
    for m in re.finditer(r"(?:st|mech)_rotary_ratchet_socket\s*\(([\s\S]*?)\)", clean):
        body = m.group(1)
        rpm = re.search(r"r_pitch\s*=\s*([^,)\s]+)", body)
        rp = eval_expr(rpm.group(1), 6.8) if rpm else eval_expr(body.split(",")[0], 6.8)
        if rp is not None and rp > r_pitch_max:
            r_pitch_max = rp

    targets: list[dict] = []
    print_origins: list[tuple[float, float]] = []

    for m in re.finditer(r"translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*(?:0|0\.0)\s*\]\s*\)\s*\{", clean):
        ox = eval_expr(m.group(1), None)
        oy = eval_expr(m.group(2), None)
        if ox is not None and oy is not None and math.hypot(ox, oy) > 12.0:
            print_origins.append((ox, oy))

    if "dial_xs" in arrays and ("st_rotary_axle_post(" in clean or "mech_rotary_axle_post(" in clean):
        cy_m = re.search(r"\bcy\s*=\s*([^;]+);", clean)
        cy_val = eval_expr(cy_m.group(1), -4.5) if cy_m else -4.5
        base_z = scope.get("base_h", 5.8)
        if cy_val is not None:
            for dx in arrays["dial_xs"]:
                targets.append({"kind": "rotary", "x": dx, "y": cy_val, "z": base_z})
                if "rotor_y" in scope:
                    print_origins.append((dx, scope["rotor_y"]))
    else:
        axle_re = r"(?:translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]\s*\)\s*)?(?:st|mech)_rotary_axle_post\s*\(\s*([^,)]+)"
        for m in re.finditer(axle_re, clean):
            tx = eval_expr(m.group(1), 0.0) if m.group(1) is not None else 0.0
            ty = eval_expr(m.group(2), 0.0) if m.group(2) is not None else 0.0
            tz = eval_expr(m.group(3), 0.0) if m.group(3) is not None else 0.0
            bz_arg = re.sub(r"^base_z\s*=\s*", "", m.group(4).strip())
            bz = eval_expr(bz_arg, None)
            if tx is not None and ty is not None and tz is not None and bz is not None:
                targets.append({"kind": "rotary", "x": tx, "y": ty, "z": tz + bz})

    for m in re.finditer(r"mech_(?:rotary_click|superformula)_dial_pair\s*\(([\s\S]*?)\)\s*;", clean):
        body = m.group(1)
        dp = re.search(r"dial_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]", body)
        rp = re.search(r"rotor_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]", body)
        bz = re.search(r"base_z\s*=\s*([^,)\s]+)", body)
        dx = eval_expr(dp.group(1), 0.0) if dp else 0.0
        dy = eval_expr(dp.group(2), 0.0) if dp else 0.0
        base_z = eval_expr(bz.group(1), scope.get("base_h", 6.2)) if bz else scope.get("base_h", 6.2)
        if rp:
            rx = eval_expr(rp.group(1), None)
            ry = eval_expr(rp.group(2), None)
            if rx is not None and ry is not None:
                print_origins.append((rx, ry))
        if dx is not None and dy is not None and base_z is not None:
            targets.append({"kind": "rotary", "x": dx, "y": dy, "z": base_z})

    rail_re = r"(?:translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]\s*\)\s*)?(?:st|mech)_dovetail_rail_pair\s*\(([\s\S]*?)\)"
    for m in re.finditer(rail_re, clean):
        tx = eval_expr(m.group(1), 0.0) if m.group(1) is not None else 0.0
        ty = eval_expr(m.group(2), 0.0) if m.group(2) is not None else 0.0
        tz = eval_expr(m.group(3), 0.0) if m.group(3) is not None else 0.0
        body = m.group(4)
        bz = re.search(r"base_z\s*=\s*([^,)\s]+)", body)
        ln = re.search(r"len\s*=\s*([^,)\s]+)", body)
        ry = re.search(r"rail_y\s*=\s*([^,)\s]+)", body)
        rw = re.search(r"rail_w\s*=\s*([^,)\s]+)", body)
        rh = re.search(r"rail_h\s*=\s*([^,)\s]+)", body)
        base_z = eval_expr(bz.group(1), scope.get("base_h", 5.8)) if bz else scope.get("base_h", 5.8)
        rail_len = eval_expr(ln.group(1), 60.0) if ln else 60.0
        rail_y = eval_expr(ry.group(1), 10.0) if ry else 10.0
        rail_w = eval_expr(rw.group(1), 4.0) if rw else 4.0
        rail_h = eval_expr(rh.group(1), 2.4) if rh else 2.4
        if None not in (tx, ty, tz, base_z, rail_len, rail_y, rail_w, rail_h):
            targets.append({
                "kind": "slider", "x": tx, "y": ty, "z": tz + base_z,
                "rail_len": rail_len, "rail_y": rail_y, "rail_w": rail_w, "rail_h": rail_h,
                "travel": min(20.0, max(8.0, rail_len * 0.22)),
            })

    if "gauge_tube_d" in scope or "gauge_tube_d" in clean:
        r_out = scope.get("r_out", scope.get("pod_d", 88.0) * 0.5)
        targets.append({"kind": "float", "x": r_out, "y": 0.0, "z": 6.0})
    if "bucket_l" in scope or "bucket_cy" in clean:
        targets.append({"kind": "rocker", "x": 14.0, "y": 0.0, "z": scope.get("base_h", 5.8) + 2.5})

    if not targets:
        return []

    shell_infos = []
    for sh in part_shells:
        xs = [v[0] for tri in sh for v in tri]
        ys = [v[1] for tri in sh for v in tri]
        zs = [v[2] for tri in sh for v in tri]
        min_x, max_x = min(xs), max(xs)
        min_y, max_y = min(ys), max(ys)
        min_z, max_z = min(zs), max(zs)
        cx, cy = 0.5 * (min_x + max_x), 0.5 * (min_y + max_y)
        vol = (max_x - min_x) * (max_y - min_y) * max(1.0, max_z - min_z)
        dist = math.hypot(cx, cy)
        shell_infos.append({
            "tris": sh, "min_x": min_x, "max_x": max_x, "min_y": min_y, "max_y": max_y,
            "min_z": min_z, "max_z": max_z, "cx": cx, "cy": cy,
            "span_xy": max(max_x - min_x, max_y - min_y), "height_z": max_z - min_z,
            "score": vol / (1.0 + dist * 0.15),
        })
    shell_infos.sort(key=lambda s: -s["score"])
    stator = shell_infos[0]
    moving = shell_infos[1:]

    used = set()
    issues: list[str] = []
    for idx, sh in enumerate(moving):
        aspect = (sh["max_x"] - sh["min_x"]) / max(1.0, sh["max_y"] - sh["min_y"])
        is_float = sh["height_z"] > 32.0 and sh["span_xy"] < 24.0
        is_slider = (aspect > 1.7 or aspect < 0.58) and sh["height_z"] < 28.0
        best_t = None
        best_p = 1e9
        for ti, cand in enumerate(targets):
            if ti in used:
                continue
            p = math.hypot(sh["cx"] - cand["x"], sh["cy"] - cand["y"])
            if is_float and cand["kind"] != "float":
                p += 500
            if not is_float and cand["kind"] == "float":
                p += 500
            if is_slider and cand["kind"] == "slider":
                p -= 80
            if not is_slider and cand["kind"] == "rotary":
                p -= 40
            if p < best_p:
                best_p = p
                best_t = (ti, cand)
        if not best_t:
            continue
        ti, targ = best_t
        used.add(ti)

        pivot_x, pivot_y = sh["cx"], sh["cy"]
        best_od = 12.5
        for ox, oy in print_origins:
            if sh["min_x"] <= ox <= sh["max_x"] and sh["min_y"] <= oy <= sh["max_y"]:
                d = math.hypot(ox - sh["cx"], oy - sh["cy"])
                if d < best_od:
                    best_od = d
                    pivot_x, pivot_y = ox, oy

        tx, ty, tz = targ["x"], targ["y"], targ["z"]
        if targ["kind"] == "rotary":
            if is_slider or math.hypot(pivot_x - sh["cx"], pivot_y - sh["cy"]) > 6.5:
                continue
            has_center_solid = any(
                v[2] <= 2.5 and math.hypot(v[0] - pivot_x, v[1] - pivot_y) < 3.2
                for tri in sh["tris"] for v in tri
            )
            has_bore_wall = any(
                0.4 <= v[2] <= 3.0 and 3.8 <= math.hypot(v[0] - pivot_x, v[1] - pivot_y) <= 7.8
                for tri in sh["tris"] for v in tri
            )
            if has_center_solid or not has_bore_wall:
                continue

            has_axle = any(
                tz + 1.5 <= v[2] <= tz + 8.5 and math.hypot(v[0] - tx, v[1] - ty) <= 6.5
                for tri in stator["tris"] for v in tri
            )
            if not has_axle:
                continue

            local_rs = [
                math.hypot(v[0] - pivot_x, v[1] - pivot_y)
                for tri in sh["tris"] for v in tri
                if 0.2 <= v[2] <= min(2.6, sh["max_z"])
            ]
            r_max = max(local_rs) if local_rs else sh["span_xy"] * 0.5
            r_inner_clear = max(9.6, r_pitch_max + 3.6)
            r_outer_core = r_max - 4.8
            if r_outer_core <= r_inner_clear + 1.5:
                continue

            z_lo = tz + 0.55
            z_hi = tz + min(2.4, sh["height_z"] - 0.2)
            bad_core = 0
            for tri in stator["tris"]:
                pts = _sample_tri_in_z_slab(tri, z_lo, z_hi)
                for px, py, _ in pts:
                    rv = math.hypot(px - tx, py - ty)
                    if r_inner_clear <= rv <= r_outer_core:
                        bad_core += 1
                        break
            if bad_core > 0:
                issues.append(
                    f"Assembled rotary collision: Part #{idx+2} at ({tx:.1f}, {ty:.1f}, z={tz:.1f} mm) "
                    f"collides with {bad_core} stationary Part A triangle(s) inside swept annulus r=[{r_inner_clear:.1f}..{r_outer_core:.1f} mm]"
                )

        elif targ["kind"] == "slider":
            needs_rot90 = (sh["max_y"] - sh["min_y"]) > (sh["max_x"] - sh["min_x"]) * 1.45
            sh_w = (sh["max_y"] - sh["min_y"]) if needs_rot90 else (sh["max_x"] - sh["min_x"])
            sh_d = (sh["max_x"] - sh["min_x"]) if needs_rot90 else (sh["max_y"] - sh["min_y"])
            travel = targ["travel"]
            rail_h = targ["rail_h"]
            x_lo = tx - travel - min(22.0, sh_w * 0.38)
            x_hi = tx + travel + min(22.0, sh_w * 0.38)
            y_lo = ty - sh_d * 0.40
            y_hi = ty + sh_d * 0.40
            z_lo = tz + rail_h + 0.55
            z_hi = tz + max(sh["height_z"], rail_h + 3.5)
            bad_slider = 0
            for tri in stator["tris"]:
                pts = _sample_tri_in_z_slab(tri, z_lo, z_hi)
                for px, py, _ in pts:
                    if x_lo <= px <= x_hi and y_lo <= py <= y_hi:
                        bad_slider += 1
                        break
            if bad_slider > 0:
                issues.append(
                    f"Assembled slider collision: Part #{idx+2} at ({tx:.1f}, {ty:.1f}, z={tz:.1f} mm) "
                    f"collides with {bad_slider} stationary Part A triangle(s) in slider path x=[{x_lo:.1f}..{x_hi:.1f}], y=[{y_lo:.1f}..{y_hi:.1f}]"
                )

    return issues


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        default=[],
        help="Paths to .scad files or directories (default: all .scad models across workspace collections)",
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
        "--skip-sprue-snip",
        action="store_true",
        help="Skip virtual sprue-snip multi-part separation compile check",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()
    bed_xyz = resolve_bed_size(args.bed, args.printer)
    scad_files = discover_scad_files(args.paths, repo_root)
    if not scad_files:
        print("No .scad files found to audit.", file=sys.stderr)
        return 2

    runner = OpenSCADRunner(workspace_root=repo_root)
    runner.ensure_capabilities()

    print(
        f"Auditing {len(scad_files)} functional gadget(s) "
        f"[bed={bed_xyz[0]:.0f}x{bed_xyz[1]:.0f}x{bed_xyz[2]:.0f} mm, "
        f"min_septum={args.min_septum_mm:.2f} mm, sprue_snip={not args.skip_sprue_snip}]"
    )

    failures = 0
    with tempfile.TemporaryDirectory(prefix="gadget_audit_") as td:
        out_dir = Path(td).resolve()
        for scad_path in scad_files:
            t0 = time.perf_counter()
            issues: list[str] = []
            issues.extend(lint_scad_source(scad_path))
            issues.extend(audit_sourced_dimensions(scad_path))
            issues.extend(audit_mechanism_patterns(scad_path))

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

            # For multi-part models with individual part variants, verify every printable part variant for mid-air islands & DFM
            for sub_name, sub_defs in variants[1:]:
                sub_stl = out_dir / f"{scad_path.stem}_{sub_name}.stl"
                sub_res = export_and_validate_scad(
                    runner=runner,
                    scad_path=scad_path,
                    stl_out=sub_stl,
                    variant=sub_name,
                    defines=sub_defs,
                    bed_xyz=bed_xyz,
                    allow_multi_shell=False,
                )
                sub_dfm_ok, sub_dfm_issues, _ = evaluate_dfm(
                    sub_res.metrics,
                    bed_xyz=bed_xyz,
                    min_septum_mm=args.min_septum_mm,
                )
                if not sub_res.compile_ok or not sub_dfm_ok:
                    dfm_ok = False
                for e in [*sub_res.errors, *sub_res.warnings, *sub_dfm_issues]:
                    issues.append(f"[{sub_name}] {e}")

            sprue_note = "1-part"
            scad_text = scad_path.read_text(encoding="utf-8")
            if not args.skip_sprue_snip and _has_sprue_call(scad_text):
                snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip(runner, scad_path, out_dir)
                sprue_note = f"sprue->{snip_shells} parts"
                if not snip_ok:
                    issues.append(snip_msg)

            if ("er_keyhole_thru(" in scad_text or "mnt_keyhole_thru(" in scad_text) and stl_out.exists():
                kh_ok, _, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(stl_out))
                if not kh_ok:
                    issues.append(kh_msg)

            # Verify any pre-rendered .3mf files for this model contain strictly 1 color per .3mf file
            model_3mf_dir = repo_root / "output" / "3mf" / scad_path.stem
            if model_3mf_dir.exists():
                for tmf_file in sorted(model_3mf_dir.glob("*.3mf")):
                    try:
                        bases = inspect_3mf_colors(tmf_file)
                        if len(bases) != 1:
                            issues.append(
                                f"{tmf_file.name}: expected 1 color in <basematerials>, found {len(bases)}"
                            )
                    except Exception as exc:
                        issues.append(f"{tmf_file.name}: 3MF single-color check failed ({exc})")

            dt = time.perf_counter() - t0
            m = res.metrics
            septum_str = f"{m.min_cavity_roof_mm:.2f}mm" if m.min_cavity_roof_mm is not None else "solid"
            passed = res.compile_ok and dfm_ok and len(issues) == 0
            if not passed:
                failures += 1
            tag = "PASS" if passed else "FAIL"
            print(
                f"  [{tag}] {scad_path.name:<44} | {dt:>4.2f}s | "
                f"shells={m.shells} ({sprue_note:<14}) | "
                f"septum={septum_str:<6} | size={m.size_mm[0]:.1f}x{m.size_mm[1]:.1f}x{m.size_mm[2]:.1f} mm"
            )
            for issue in dict.fromkeys(issues):
                print(f"         [ISSUE] {issue}")

    print(f"\nUsability & Accuracy Audit Summary: {len(scad_files) - failures}/{len(scad_files)} gadget(s) passed.")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

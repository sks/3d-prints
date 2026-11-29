#!/usr/bin/env python3
"""Deep mechanical usability, dimensional accuracy, magnet-septum ray-cast, and virtual sprue-snip auditor for OpenSCAD (.scad) functional gadgets."""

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
        return True, len(part_shells), f"separates into {len(part_shells)} watertight parts"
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

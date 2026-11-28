#!/usr/bin/env python3
"""Deep mechanical usability, dimensional accuracy, magnet-septum ray-cast, and virtual sprue-snip auditor for OpenSCAD (.scad) functional gadgets."""

from __future__ import annotations

import argparse
import re
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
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
)

# Sourced real-world everyday item dimensional bounds: param_name -> (min_mm, max_mm, item_description)
SOURCED_DIMENSION_SPECS: dict[str, tuple[float, float, str]] = {
    "magsafe_puck_d": (56.0, 57.5, "Apple MagSafe charger puck (56.0 mm nominal OD)"),
    "card_inner_w": (54.5, 56.5, "ISO/IEC 7810 ID-1 credit card width (53.98 mm + clearance)"),
    "card_inner_l": (86.0, 88.5, "ISO/IEC 7810 ID-1 credit card length (85.60 mm + clearance)"),
    "airtag_d": (32.0, 32.8, "Apple AirTag diameter (31.9 mm nominal + snap clearance)"),
    "hex_bit_af": (6.45, 6.80, "1/4-inch (6.35 mm) hex screwdriver bit socket across-flats"),
    "aa_bore_d": (14.5, 15.3, "AA battery diameter (14.2-14.5 mm nominal + clearance)"),
    "aaa_bore_d": (10.7, 11.4, "AAA battery diameter (10.5 mm nominal + clearance)"),
    "pad_inner_span": (77.0, 80.5, "3x3-inch (76.2 x 76.2 mm) Post-it sticky note pad"),
    "card_bay_w": (92.0, 96.5, "3.5x2-inch (88.9 x 50.8 mm) business/playing card width"),
    "tape_core_d": (24.8, 25.6, "Standard 1-inch (25.4 mm) Scotch/Washi tape core ID"),
    "vial_bore_d": (16.2, 17.2, "Standard 16.0 mm lip-balm / pocket mist tube"),
    "gauge_tube_d": (18.0, 26.0, "Archimedes buoyancy float sight-tube bore (>=18 mm for PLA float)"),
    "pen_bore_d": (11.0, 15.0, "Standard pen / marker / hobby-knife silo bore"),
    "stylus_d": (9.2, 11.0, "Apple Pencil / tablet stylus cradle diameter (8.9 mm nominal)"),
    "thumb_bore_d": (21.0, 25.0, "Ergonomic adult thumb ring bore"),
}


def audit_sourced_dimensions(scad_path: Path) -> list[str]:
    """Verify Customizer parameter defaults against sourced real-world everyday item tolerances."""
    issues: list[str] = []
    for p in discover_customizer_params(scad_path):
        name = p["name"]
        if name not in SOURCED_DIMENSION_SPECS:
            continue
        lo, hi, desc = SOURCED_DIMENSION_SPECS[name]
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
    """Static checks for functional mechanism pitfalls (sliders, shutters, MagSafe tilt, closed clips)."""
    issues: list[str] = []
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    active_lines = [
        ln.strip().split("//", 1)[0]
        for ln in text.splitlines()
        if ln.strip() and not ln.strip().startswith("//")
    ]
    code = "\n".join(active_lines)

    # 1. Linear sliding shutter/dam/cursor must have a difference() flexure relief slot
    has_linear_slider = any(tok in code for tok in ("shutter_y", "slider_y", "dam_y", "knob_y"))
    if has_linear_slider and "difference()" not in code:
        issues.append(
            "Linear slider/shutter detected without difference() compliant flexure relief slot"
        )

    # 2. MagSafe stand recess must be tilted to match the angled phone backrest
    if "magsafe_puck_d" in code and "rotate(" not in code:
        issues.append(
            "magsafe_puck_d recess is not rotated onto the angled phone backrest slope"
        )

    return issues


def verify_virtual_sprue_snip(
    runner: OpenSCADRunner,
    scad_path: Path,
    out_dir: Path,
) -> tuple[bool, int, str]:
    """Compile model with st_breakaway_sprue neutralized and verify moving parts separate cleanly (shells >= 2)."""
    text = scad_path.read_text(encoding="utf-8", errors="replace")
    if "st_breakaway_sprue(" not in text:
        return True, 1, "single-piece"

    no_sprue_text = re.sub(
        r"\bst_breakaway_sprue\s*\(",
        "if (false) st_breakaway_sprue(",
        text,
    )
    tmp_scad = scad_path.parent / f"._tmp_sprue_audit_{scad_path.name}"
    stl_out = out_dir / f"{scad_path.stem}_nosprue.stl"
    try:
        tmp_scad.write_text(no_sprue_text, encoding="utf-8")
        cmd = ["-o", str(stl_out), str(tmp_scad)]
        if runner.supports_binstl:
            cmd = ["--export-format=binstl", *cmd]
        res = runner.run(cmd, extra_mounts=[scad_path.parent, out_dir])
        if res.returncode != 0 or not stl_out.exists():
            return False, 0, "Failed to compile virtual sprue-snip mesh"
        metrics = analyze_mesh(parse_stl(stl_out))
        if not metrics.is_watertight:
            return False, metrics.shells, "Virtual sprue-snip mesh is non-watertight"
        if metrics.shells < 2:
            return (
                False,
                metrics.shells,
                f"Expected >= 2 separated moving parts after snipping sprue, found {metrics.shells} (parts are fused!)",
            )
        return True, metrics.shells, f"separates into {metrics.shells} watertight parts"
    finally:
        tmp_scad.unlink(missing_ok=True)


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        default=[Path("models/startrek_gadgets")],
        help="Paths to .scad files or directories (default: models/startrek_gadgets)",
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

            sprue_note = "1-part"
            if not args.skip_sprue_snip and "st_breakaway_sprue(" in scad_path.read_text(encoding="utf-8"):
                snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip(runner, scad_path, out_dir)
                sprue_note = f"sprue->{snip_shells} parts"
                if not snip_ok:
                    issues.append(snip_msg)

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

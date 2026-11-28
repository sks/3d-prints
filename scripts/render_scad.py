#!/usr/bin/env python3
"""Batch-render OpenSCAD (.scad) files into STL, 3MF, and multi-angle PNG previews locally or via container CLI."""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    DEFAULT_CONTAINER_IMAGE,
    OpenSCADRunner,
    analyze_mesh,
    discover_customizer_enums,
    discover_printable_variants,
    discover_scad_colors,
    discover_scad_files,
    normalize_single_color_3mf,
    parse_stl,
)


STANDARD_ALL_ANGLES: list[tuple[str, list[str]]] = [
    ("front", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,90,0,0,0"]),
    ("back", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,90,0,180,0"]),
    ("left", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,90,0,-90,0"]),
    ("right", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,90,0,90,0"]),
    ("top", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,0,0,0,0"]),
    ("bottom", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,180,0,0,0"]),
    ("iso_front_left", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,-45,0"]),
    ("iso_front_right", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,45,0"]),
    ("iso_back_left", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,-135,0"]),
    ("iso_back_right", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,135,0"]),
]


def camera_views_for_target(
    enums: dict[str, tuple[str, list[str]]],
    variant_name: str,
    angle_preset: str = "all",
) -> list[tuple[str, list[str]]]:
    """Return camera angle definitions for a model/variant ('all' or 'compact')."""
    ambigram_special: list[tuple[str, list[str]]] = []
    if "ambigram_mode" in enums:
        eff_mode = enums["ambigram_mode"][0] if variant_name == "default" else variant_name
        if eff_mode == "dual_view_3d":
            ambigram_special = [
                ("ambigram_left_45", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,82,0,-45,0"]),
                ("ambigram_right_45", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,82,0,45,0"]),
            ]
        elif eff_mode == "calligraphic_180":
            ambigram_special = [
                ("ambigram_top_0", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,0,0,0,0"]),
                ("ambigram_top_180", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,0,0,180,0"]),
            ]
        elif eff_mode in ("rotational_180", "lenticular_180"):
            ambigram_special = [
                ("ambigram_spin_0", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,45,0,0,0"]),
                ("ambigram_spin_180", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,45,0,180,0"]),
            ]

    if angle_preset == "all":
        return [*STANDARD_ALL_ANGLES, *ambigram_special]

    if ambigram_special:
        return [
            ("iso", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,25,0"]),
            *ambigram_special,
        ]

    return [
        ("iso", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,60,0,35,0"]),
        ("front", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,75,0,0,0"]),
        ("back_right", ["--projection=o", "--viewall", "--autocenter", "--camera=0,0,0,70,0,135,0"]),
    ]


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  python3 scripts/render_scad.py --output-dir build/ci --discover-modes\n"
            "  python3 scripts/render_scad.py models/ambigram/ambigram.scad --use-container --formats stl,3mf,png\n"
        ),
    )
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        help="Paths to .scad files or directories (default: all .scad files in workspace)",
    )
    p.add_argument(
        "--output-dir",
        type=Path,
        default=Path("output"),
        help="Output root directory for png/, stl/, 3mf/, and reports/ (default: output)",
    )
    p.add_argument(
        "--formats",
        default="stl,3mf,png",
        help="Comma-separated output formats from: stl, 3mf, png (default: stl,3mf,png)",
    )
    p.add_argument(
        "--angles",
        choices=["all", "compact"],
        default="all",
        help="Camera angle set for PNG renders: 'all' (10 standard + optical angles) or 'compact' (3 key views)",
    )
    p.add_argument(
        "--discover-modes",
        action="store_true",
        help="Render all Customizer '*_mode' enum variants (e.g. dual_view_3d, rotational_180, lenticular_180)",
    )
    p.add_argument(
        "--imgsize",
        default="1000,650",
        help="PNG preview resolution WIDTH,HEIGHT in pixels (default: 1000,650)",
    )
    p.add_argument(
        "--colorscheme",
        default="Tomorrow Night",
        help="OpenSCAD colorscheme for PNG previews (default: 'Tomorrow Night')",
    )
    p.add_argument(
        "-D",
        "--define",
        action="append",
        default=[],
        metavar="EXPR",
        help="Extra OpenSCAD -D override expression (repeatable)",
    )
    p.add_argument("--openscad-bin", help="Path to local openscad binary")
    p.add_argument(
        "--use-container",
        action="store_true",
        help="Render using containerized OpenSCAD CLI (Docker/Podman)",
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
        help="Number of parallel render workers (default: CPU count)",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    formats = {f.strip().lower() for f in args.formats.split(",") if f.strip()}
    unknown_fmt = formats - {"stl", "3mf", "png"}
    if unknown_fmt:
        print(f"Error: unsupported format(s): {', '.join(sorted(unknown_fmt))}", file=sys.stderr)
        return 2

    repo_root = Path.cwd().resolve()
    scad_files = discover_scad_files(args.paths, repo_root)
    if not scad_files:
        print("No .scad files found to render.", file=sys.stderr)
        return 2

    out_root = args.output_dir.resolve()
    stl_dir = out_root / "stl"
    threemf_dir = out_root / "3mf"
    png_root = out_root / "png"
    report_dir = out_root / "reports"
    for d, enabled in ((stl_dir, "stl" in formats), (threemf_dir, "3mf" in formats), (png_root, "png" in formats)):
        if enabled:
            d.mkdir(parents=True, exist_ok=True)
    report_dir.mkdir(parents=True, exist_ok=True)

    runner = OpenSCADRunner(
        openscad_bin=args.openscad_bin,
        use_container=args.use_container,
        container_image=args.container_image,
        workspace_root=repo_root,
    )
    runner.ensure_capabilities()

    print(
        f"Rendering {len(scad_files)} .scad file(s) -> {out_root} "
        f"[formats={','.join(sorted(formats))}, angles={args.angles}, jobs={max(1, args.jobs)}, "
        f"runtime={'container:' + args.container_image if args.use_container else runner.openscad_bin} ({runner.version_str})]"
    )

    def _render_single_scad(scad_path: Path) -> tuple[list[dict], int]:
        file_entries: list[dict] = []
        file_failures = 0
        enums = discover_customizer_enums(scad_path)
        variants = discover_printable_variants(scad_path, discover_modes=args.discover_modes)
        model_colors = discover_scad_colors(scad_path)
        model_name = scad_path.stem
        try:
            rel_source = scad_path.relative_to(repo_root).as_posix()
        except ValueError:
            rel_source = scad_path.name

        for variant_name, variant_defs in variants:
            defs = [*variant_defs, *args.define]
            stem = f"{model_name}_{variant_name}" if variant_name != "default" else model_name
            entry: dict = {
                "source": scad_path.name,
                "source_path": rel_source,
                "model": model_name,
                "variant": variant_name,
                "is_assembly": False,
                "defines": defs,
                "stl": None,
                "threemf": None,
                "color_threemfs": [],
                "previews": [],
                "metrics": None,
                "ok": True,
                "errors": [],
            }

            # 1. STL export -> output/stl/<model>/<stem>.stl
            if "stl" in formats:
                model_stl_dir = stl_dir / model_name
                model_stl_dir.mkdir(parents=True, exist_ok=True)
                stl_out = model_stl_dir / f"{stem}.stl"
                cmd = []
                if runner.supports_binstl:
                    cmd.append("--export-format=binstl")
                for d in defs:
                    cmd.extend(["-D", d])
                cmd.extend(["-o", str(stl_out), str(scad_path)])

                t0 = time.perf_counter()
                res = runner.run(cmd, extra_mounts=[scad_path.parent, out_root])
                dt = time.perf_counter() - t0
                if res.returncode != 0 or not stl_out.exists():
                    entry["ok"] = False
                    entry["errors"].append(f"STL export failed (rc={res.returncode}): {res.stderr.strip()[:240]}")
                    file_failures += 1
                else:
                    metrics = analyze_mesh(parse_stl(stl_out))
                    entry["stl"] = str(stl_out.relative_to(out_root))
                    entry["metrics"] = metrics.to_dict()
                    print(
                        f"  [STL] {entry['stl']:<42} | {dt:>5.2f}s | {metrics.tris:>7,} tris | "
                        f"{stl_out.stat().st_size / 1024:>6.1f} KB"
                    )

            # 2. 3MF export -> output/3mf/<model>/<stem>.3mf
            if "3mf" in formats and entry["ok"]:
                model_tmf_dir = threemf_dir / model_name
                model_tmf_dir.mkdir(parents=True, exist_ok=True)
                tmf_out = model_tmf_dir / f"{stem}.3mf"
                cmd = []
                for d in defs:
                    cmd.extend(["-D", d])
                cmd.extend(["-o", str(tmf_out), str(scad_path)])

                t0 = time.perf_counter()
                res = runner.run(cmd, extra_mounts=[scad_path.parent, out_root])
                dt = time.perf_counter() - t0
                if res.returncode != 0 or not tmf_out.exists():
                    entry["ok"] = False
                    entry["errors"].append(f"3MF export failed (rc={res.returncode}): {res.stderr.strip()[:240]}")
                    file_failures += 1
                else:
                    primary_c = model_colors[0] if model_colors else {"label": "Primary Filament", "hex": "#1e293b"}
                    normalize_single_color_3mf(
                        tmf_out,
                        color_name=primary_c["label"],
                        color_hex=primary_c["hex"],
                        object_name=f"{stem} ({primary_c['label']})",
                    )
                    entry["threemf"] = str(tmf_out.relative_to(out_root))
                    print(f"  [3MF] {entry['threemf']:<42} | {dt:>5.2f}s | {tmf_out.stat().st_size / 1024:>6.1f} KB")

                    # Per-color 3MF exports -> output/3mf/<model>/<stem>_<color_slug>.3mf
                    if len(model_colors) >= 2:
                        produced_colors: list[tuple[dict, Path, float]] = []
                        for c_info in model_colors:
                            c_slug = c_info["slug"]
                            c_hex = c_info["hex"]
                            c_tmf_out = model_tmf_dir / f"{stem}_{c_slug}.3mf"
                            c_cmd = []
                            for d in defs:
                                c_cmd.extend(["-D", d])
                            c_cmd.extend(["-D", f'render_color="{c_hex}"', "-o", str(c_tmf_out), str(scad_path)])
                            t_c0 = time.perf_counter()
                            c_res = runner.run(c_cmd, extra_mounts=[scad_path.parent, out_root])
                            dt_c = time.perf_counter() - t_c0
                            if c_res.returncode == 0 and c_tmf_out.exists() and c_tmf_out.stat().st_size > 0:
                                normalize_single_color_3mf(
                                    c_tmf_out,
                                    color_name=c_info["label"],
                                    color_hex=c_hex,
                                    object_name=f"{stem} - {c_info['label']} ({c_hex.upper()})",
                                )
                                produced_colors.append((c_info, c_tmf_out, dt_c))
                            elif c_tmf_out.exists():
                                c_tmf_out.unlink(missing_ok=True)
                        if len(produced_colors) >= 2:
                            for c_info, c_tmf_out, dt_c in produced_colors:
                                c_slug = c_info["slug"]
                                rel_c_tmf = str(c_tmf_out.relative_to(out_root))
                                entry["color_threemfs"].append(
                                    {
                                        "slug": c_slug,
                                        "label": c_info["label"],
                                        "hex": c_info["hex"],
                                        "threemf": rel_c_tmf,
                                    }
                                )
                                print(
                                    f"  [3MF:{c_slug:<14}] {rel_c_tmf:<37} | {dt_c:>5.2f}s | "
                                    f"{c_tmf_out.stat().st_size / 1024:>6.1f} KB"
                                )
                        else:
                            for _, c_tmf_out, _ in produced_colors:
                                c_tmf_out.unlink(missing_ok=True)

            # 3. Multi-angle PNG previews -> output/png/<model>/<variant>/<angle>.png
            if "png" in formats and entry["ok"]:
                variant_png_dir = (png_root / model_name / variant_name) if variant_name != "default" else (png_root / model_name)
                variant_png_dir.mkdir(parents=True, exist_ok=True)

                for view_name, cam_flags in camera_views_for_target(enums, variant_name, angle_preset=args.angles):
                    png_out = variant_png_dir / f"{view_name}.png"
                    cmd = [
                        "--render",
                        f"--imgsize={args.imgsize}",
                        f"--colorscheme={args.colorscheme}",
                        *cam_flags,
                    ]
                    for d in defs:
                        cmd.extend(["-D", d])
                    cmd.extend(["-o", str(png_out), str(scad_path)])

                    t0 = time.perf_counter()
                    res = runner.run(cmd, extra_mounts=[scad_path.parent, out_root], needs_display=True)
                    dt = time.perf_counter() - t0
                    if res.returncode != 0 or not png_out.exists():
                        entry["ok"] = False
                        entry["errors"].append(
                            f"PNG '{view_name}' failed (rc={res.returncode}): {res.stderr.strip()[:240]}"
                        )
                        file_failures += 1
                    else:
                        rel_png = str(png_out.relative_to(out_root))
                        entry["previews"].append(rel_png)
                        print(f"  [PNG] {rel_png:<42} | {dt:>5.2f}s | {png_out.stat().st_size / 1024:>6.1f} KB")

            file_entries.append(entry)

        # Also render posed assembly STL + 3MF + previews for visual 3D inspection & gallery
        if ("png" in formats or "stl" in formats or "3mf" in formats) and "part" in enums and "assembly" in enums["part"][1]:
            asm_entry: dict = {
                "source": scad_path.name,
                "source_path": rel_source,
                "model": model_name,
                "variant": "assembly",
                "is_assembly": True,
                "defines": ['part="assembly"', *args.define],
                "stl": None,
                "threemf": None,
                "color_threemfs": [],
                "previews": [],
                "metrics": None,
                "ok": True,
                "errors": [],
            }
            if "stl" in formats:
                model_stl_dir = stl_dir / model_name
                model_stl_dir.mkdir(parents=True, exist_ok=True)
                asm_stl_out = model_stl_dir / f"{model_name}_assembly.stl"
                asm_stl_cmd = []
                if runner.supports_binstl:
                    asm_stl_cmd.append("--export-format=binstl")
                asm_stl_cmd.extend(["-D", 'part="assembly"'])
                for d in args.define:
                    asm_stl_cmd.extend(["-D", d])
                asm_stl_cmd.extend(["-o", str(asm_stl_out), str(scad_path)])

                t0 = time.perf_counter()
                res = runner.run(asm_stl_cmd, extra_mounts=[scad_path.parent, out_root])
                dt = time.perf_counter() - t0
                if res.returncode == 0 and asm_stl_out.exists():
                    asm_metrics = analyze_mesh(parse_stl(asm_stl_out))
                    asm_entry["stl"] = str(asm_stl_out.relative_to(out_root))
                    asm_entry["metrics"] = asm_metrics.to_dict()
                    print(
                        f"  [STL] {asm_entry['stl']:<42} | {dt:>5.2f}s | {asm_metrics.tris:>7,} tris | "
                        f"{asm_stl_out.stat().st_size / 1024:>6.1f} KB"
                    )
                else:
                    asm_entry["ok"] = False
                    asm_entry["errors"].append(
                        f"Assembly STL failed (rc={res.returncode}): {res.stderr.strip()[:240]}"
                    )
                    file_failures += 1

            if "3mf" in formats and asm_entry["ok"]:
                model_tmf_dir = threemf_dir / model_name
                model_tmf_dir.mkdir(parents=True, exist_ok=True)
                asm_tmf_out = model_tmf_dir / f"{model_name}_assembly.3mf"
                asm_tmf_cmd = ["-D", 'part="assembly"']
                for d in args.define:
                    asm_tmf_cmd.extend(["-D", d])
                asm_tmf_cmd.extend(["-o", str(asm_tmf_out), str(scad_path)])
                t0 = time.perf_counter()
                res = runner.run(asm_tmf_cmd, extra_mounts=[scad_path.parent, out_root])
                dt = time.perf_counter() - t0
                if res.returncode == 0 and asm_tmf_out.exists():
                    primary_c = model_colors[0] if model_colors else {"label": "Primary Filament", "hex": "#1e293b"}
                    normalize_single_color_3mf(
                        asm_tmf_out,
                        color_name=primary_c["label"],
                        color_hex=primary_c["hex"],
                        object_name=f"{model_name}_assembly ({primary_c['label']})",
                    )
                    asm_entry["threemf"] = str(asm_tmf_out.relative_to(out_root))
                    print(
                        f"  [3MF] {asm_entry['threemf']:<42} | {dt:>5.2f}s | "
                        f"{asm_tmf_out.stat().st_size / 1024:>6.1f} KB"
                    )
                    if len(model_colors) >= 2:
                        for c_info in model_colors:
                            c_slug = c_info["slug"]
                            c_hex = c_info["hex"]
                            c_tmf_out = model_tmf_dir / f"{model_name}_assembly_{c_slug}.3mf"
                            c_cmd = ["-D", 'part="assembly"']
                            for d in args.define:
                                c_cmd.extend(["-D", d])
                            c_cmd.extend(["-D", f'render_color="{c_hex}"', "-o", str(c_tmf_out), str(scad_path)])
                            t_c0 = time.perf_counter()
                            c_res = runner.run(c_cmd, extra_mounts=[scad_path.parent, out_root])
                            dt_c = time.perf_counter() - t_c0
                            if c_res.returncode == 0 and c_tmf_out.exists() and c_tmf_out.stat().st_size > 0:
                                normalize_single_color_3mf(
                                    c_tmf_out,
                                    color_name=c_info["label"],
                                    color_hex=c_hex,
                                    object_name=f"{model_name}_assembly - {c_info['label']} ({c_hex.upper()})",
                                )
                                rel_c_tmf = str(c_tmf_out.relative_to(out_root))
                                asm_entry["color_threemfs"].append(
                                    {
                                        "slug": c_slug,
                                        "label": c_info["label"],
                                        "hex": c_hex,
                                        "threemf": rel_c_tmf,
                                    }
                                )
                                print(
                                    f"  [3MF:{c_slug:<14}] {rel_c_tmf:<37} | {dt_c:>5.2f}s | "
                                    f"{c_tmf_out.stat().st_size / 1024:>6.1f} KB"
                                )
                            elif c_tmf_out.exists():
                                c_tmf_out.unlink(missing_ok=True)

            if "png" in formats and asm_entry["ok"]:
                asm_png_dir = png_root / model_name / "assembly"
                asm_png_dir.mkdir(parents=True, exist_ok=True)
                asm_views = (
                    STANDARD_ALL_ANGLES
                    if args.angles == "all"
                    else [
                        ("iso_front_right", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,62,0,28,0"]),
                        ("iso_back_right", ["--projection=p", "--viewall", "--autocenter", "--camera=0,0,0,65,0,135,0"]),
                    ]
                )
                for view_name, cam_flags in asm_views:
                    png_out = asm_png_dir / f"{view_name}.png"
                    cmd = [
                        "--render",
                        f"--imgsize={args.imgsize}",
                        f"--colorscheme={args.colorscheme}",
                        *cam_flags,
                        "-D",
                        'part="assembly"',
                        *sum((["-D", d] for d in args.define), []),
                        "-o",
                        str(png_out),
                        str(scad_path),
                    ]
                    t0 = time.perf_counter()
                    res = runner.run(cmd, extra_mounts=[scad_path.parent, out_root], needs_display=True)
                    dt = time.perf_counter() - t0
                    if res.returncode == 0 and png_out.exists():
                        rel_png = str(png_out.relative_to(out_root))
                        asm_entry["previews"].append(rel_png)
                        print(f"  [PNG] {rel_png:<42} | {dt:>5.2f}s | {png_out.stat().st_size / 1024:>6.1f} KB")
                    else:
                        asm_entry["ok"] = False
                        asm_entry["errors"].append(
                            f"Assembly PNG '{view_name}' failed (rc={res.returncode}): {res.stderr.strip()[:240]}"
                        )
                        file_failures += 1

                # For kinetic mechanisms exposing `turn_angle`, also render 0-deg and 180-deg word states
                scad_src = scad_path.read_text(encoding="utf-8", errors="replace")
                if "turn_angle" in scad_src:
                    for state_name, ang_val in (("kinetic_state_0", 0), ("kinetic_state_180", 180)):
                        png_out = asm_png_dir / f"{state_name}.png"
                        cmd = [
                            "--render",
                            f"--imgsize={args.imgsize}",
                            f"--colorscheme={args.colorscheme}",
                            "--projection=p",
                            "--viewall",
                            "--autocenter",
                            "--camera=0,0,0,84,0,0,0",
                            "-D",
                            'part="assembly"',
                            "-D",
                            f"turn_angle={ang_val}",
                            *sum((["-D", d] for d in args.define), []),
                            "-o",
                            str(png_out),
                            str(scad_path),
                        ]
                        t0 = time.perf_counter()
                        res = runner.run(cmd, extra_mounts=[scad_path.parent, out_root], needs_display=True)
                        dt = time.perf_counter() - t0
                        if res.returncode == 0 and png_out.exists():
                            rel_png = str(png_out.relative_to(out_root))
                            asm_entry["previews"].append(rel_png)
                            print(f"  [PNG] {rel_png:<42} | {dt:>5.2f}s | {png_out.stat().st_size / 1024:>6.1f} KB")
                        else:
                            asm_entry["ok"] = False
                            asm_entry["errors"].append(
                                f"Kinematic PNG '{state_name}' failed (rc={res.returncode}): {res.stderr.strip()[:240]}"
                            )
                            file_failures += 1
            file_entries.append(asm_entry)
        return file_entries, file_failures

    manifest_items: list[dict] = []
    failures = 0
    max_workers = max(1, min(args.jobs, len(scad_files)))
    if max_workers == 1:
        for scad_path in scad_files:
            entries, f_count = _render_single_scad(scad_path)
            manifest_items.extend(entries)
            failures += f_count
    else:
        with ThreadPoolExecutor(max_workers=max_workers) as pool:
            futures = {pool.submit(_render_single_scad, p): idx for idx, p in enumerate(scad_files)}
            ordered: list[tuple[list[dict], int] | None] = [None] * len(scad_files)
            for fut in as_completed(futures):
                idx = futures[fut]
                ordered[idx] = fut.result()
            for item in ordered:
                if item is not None:
                    entries, f_count = item
                    manifest_items.extend(entries)
                    failures += f_count

    manifest_path = report_dir / "render_manifest.json"
    final_items = manifest_items
    if args.paths and manifest_path.exists():
        try:
            existing_manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            updated_models = {it["model"] for it in manifest_items}
            preserved = [
                it for it in existing_manifest.get("items", []) if it.get("model") not in updated_models
            ]
            if preserved:
                final_items = [*preserved, *manifest_items]
        except Exception:
            final_items = manifest_items

    manifest_payload = {
        "openscad_version": runner.version_str,
        "used_container": args.use_container,
        "container_image": args.container_image if args.use_container else None,
        "angles": args.angles,
        "total_targets": len(final_items),
        "failures": sum(1 for it in final_items if not it.get("ok", True)),
        "items": final_items,
    }
    manifest_path.write_text(json.dumps(manifest_payload, indent=2) + "\n", encoding="utf-8")

    summary_md_path = report_dir / "RENDER_SUMMARY.md"
    summary_md_path.write_text(_format_render_summary(manifest_payload), encoding="utf-8")

    if "png" in formats:
        gallery_path = png_root / "GALLERY.md"
        gallery_path.write_text(_format_png_gallery(manifest_payload), encoding="utf-8")
        print(f"Wrote gallery:  {gallery_path}")

    print(f"Wrote manifest: {manifest_path}")
    print(f"Wrote summary:  {summary_md_path}")
    return 1 if failures else 0


def _format_render_summary(manifest: dict) -> str:
    lines = [
        "# OpenSCAD Render Artifacts Summary",
        "",
        f"- **OpenSCAD Version**: `{manifest['openscad_version']}`",
        f"- **Container Image**: `{manifest['container_image'] or 'local host binary'}`",
        f"- **Targets Rendered**: **{manifest['total_targets'] - manifest['failures']} / {manifest['total_targets']}**",
        "",
        "| Status | Source | Variant | STL | 3MF | Triangles | Dimensions (mm) | Previews |",
        "| :---: | :--- | :--- | :--- | :--- | ---: | :---: | ---: |",
    ]
    for item in manifest["items"]:
        status = "OK" if item["ok"] else "FAIL"
        m = item["metrics"] or {}
        sz = m.get("size_mm", [0, 0, 0])
        dim_str = f"{sz[0]:.1f} x {sz[1]:.1f} x {sz[2]:.1f}" if item["metrics"] else "—"
        tris_str = f"{m.get('tris', 0):,}" if item["metrics"] else "—"
        stl_str = f"`{item['stl']}`" if item["stl"] else "—"
        tmf_str = f"`{item['threemf']}`" if item["threemf"] else "—"
        lines.append(
            f"| **{status}** | `{item['source']}` | `{item['variant']}` | "
            f"{stl_str} | {tmf_str} | {tris_str} | {dim_str} | {len(item['previews'])} PNG(s) |"
        )
    lines.append("")
    return "\n".join(lines)


def _format_png_gallery(manifest: dict) -> str:
    lines = [
        "# Rendered PNG Multi-Angle Gallery",
        "",
        f"- **OpenSCAD Version**: `{manifest['openscad_version']}`",
        f"- **Angle Preset**: `{manifest.get('angles', 'all')}`",
        "",
    ]
    for item in manifest["items"]:
        if not item["previews"]:
            continue
        lines.append(f"## `{item['source']}` — `{item['variant']}`")
        lines.append("")
        for rel_from_out in item["previews"]:
            # rel_from_out starts with "png/..."; gallery lives at output/png/GALLERY.md
            rel_from_png = rel_from_out[4:] if rel_from_out.startswith("png/") else rel_from_out
            angle_label = Path(rel_from_png).stem
            lines.append(f"- **{angle_label}**: [`{rel_from_png}`](./{rel_from_png})")
        lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    sys.exit(main())

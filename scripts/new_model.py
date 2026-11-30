#!/usr/bin/env python3
"""DDD Scaffolding CLI for generating print-ready OpenSCAD models and themed collections.

Examples:
  python3 scripts/new_model.py model \\
    --section engineering_command_bay \\
    --id ecb13_modular_sensor_hub \\
    --title "ECB13: Modular Desk Sensor & Rotary Telemetry Hub" \\
    --archetype rotary_dial \\
    --theme startrek

  python3 scripts/new_model.py section \\
    --id desk_ergonomics \\
    --title "Standing Desk Ergonomics & Cable Hardware"
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

THEMES: dict[str, tuple[str, str, str]] = {
    "neutral": ("include <../../lib/domains/std_domains.scad>", "CLR_HULL_DARK", "CLR_ACCENT_GOLD"),
    "startrek": ("include <../../lib/themes/startrek_motifs.scad>", "ST_HULL_DARK", "ST_LCARS_GOLD"),
    "scifi": ("include <../../lib/themes/scifi_bulkhead_motifs.scad>", "ER_EXPANSE_SLATE", "ER_TRON_CYAN"),
    "vice": ("include <../../lib/themes/vice_and_retro_palettes.scad>", "VICE_ARMOR_DARK", "VICE_OCEAN_CYAN"),
    "retro": ("include <../../lib/themes/vice_and_retro_palettes.scad>", "RETRO_SHELL_DARK", "RETRO_LCD_GREEN"),
    "biophilic": ("include <../../lib/domains/std_domains.scad>", "CLR_HULL_DARK", "CLR_EMERALD"),
}

ARCHETYPE_CORE_MODES: dict[str, str] = {
    "tray": "honeycomb",
    "app_shell": "honeycomb",
    "rotary_dial": "radial_web",
    "superformula_dial": "radial_web",
    "slider": "ortho_rib",
    "cherry_mx_pad": "diamond_truss",
    "wall_plaque": "isogrid",
}


def _sanitize_ident(raw: str) -> str:
    clean = re.sub(r"[^a-zA-Z0-9_]+", "_", raw.strip().removesuffix(".scad")).strip("_").lower()
    if not clean:
        raise ValueError("Identifier cannot be empty")
    if clean[0].isdigit():
        clean = f"m_{clean}"
    return clean


def render_model_scad(
    model_id: str,
    title: str,
    summary: str,
    archetype: str = "tray",
    theme: str = "neutral",
) -> str:
    if archetype not in ARCHETYPE_CORE_MODES:
        raise ValueError(f"Unsupported archetype '{archetype}'. Choose from: {sorted(ARCHETYPE_CORE_MODES)}")
    if theme not in THEMES:
        raise ValueError(f"Unsupported theme '{theme}'. Choose from: {sorted(THEMES)}")

    mod_name = _sanitize_ident(model_id)
    theme_inc, prim_col, acc_col = THEMES[theme]
    core_mode = ARCHETYPE_CORE_MODES[archetype]

    if archetype == "tray":
        tpl_path = REPO_ROOT / "lib" / "templates" / "starter_gadget_template.scad"
        tpl = tpl_path.read_text(encoding="utf-8")
        return (
            tpl.replace("__MODEL_TITLE__", title)
            .replace("__MODEL_SUMMARY__", summary)
            .replace("__THEME_INCLUDE__", theme_inc)
            .replace("__CORE_PATTERN__", core_mode)
            .replace("__MODULE_NAME__", mod_name)
            .replace("__PRIMARY_COLOR__", prim_col)
            .replace("__ACCENT_COLOR__", acc_col)
        )

    if archetype == "app_shell":
        return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [App-Shell Dimensions] */
// Enclosure width in mm
shell_w = 104.0; // [68.0:2.0:180.0]
// Enclosure depth in mm
shell_d = 68.0; // [48.0:2.0:130.0]
// Enclosure height in mm
shell_h = 22.0; // [14.0:1.0:56.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
module {mod_name}() {{
    with_theme("{theme}") {{
        dom_enclosure_tray_shell(
            w = shell_w,
            d = shell_d,
            h = shell_h,
            core_mode = core_pattern,
            magnets = 2,
            keyholes = true
        ) {{
            // Slot 0: Positive interior divider rib using $shell_* container-query context
            dom_theme_color("surface")
                up($shell_deck_z - 0.2)
                    linear_extrude(height = ($shell_h - $shell_deck_z) * 0.65, convexity = 4)
                        dom_rounded_rect_2d($shell_wall_t, $shell_inner_d + 0.8, 0.8);

            // Slot 1: Negative rear USB-C cable pass-through port
            translate([0.0, shell_d * 0.5, $shell_deck_z + 4.5])
                io_usbc_port_mask(port_w = 14.0, port_h = 5.5, depth = 12.0);
        }}
    }}
}}

{mod_name}();
"""

    if archetype == "rotary_dial":
        return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

{theme_inc}

/* [Rotary Dial Parameters] */
// Stationary base diameter in mm
base_d = 76.0; // [56.0:2.0:120.0]
// Slim base deck height in mm (exact 5.8 mm septum above 8x3 mm magnets)
base_h = 5.8; // [5.8:0.2:10.0]
// Clicky rotor wheel radius in mm
wheel_r = 14.0; // [12.0:0.5:24.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
rotor_x = dom_adjacent_center(base_d, wheel_r, DOM_MARGIN_PART_GAP);

module {mod_name}() {{
    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            difference() {{
                fdm_color({prim_col})
                    cylinder(h = base_h, d = base_d, $fn = 64);
                for (sx = [-1, 1])
                    translate([sx * (base_d * 0.26), 0, 0])
                        mnt_mag_pocket_bottom(
                            d = vit_val("mag_8x3", "recommended"),
                            h = vit_val("mag_8x3", "pocket_h"),
                            floor_z = base_h
                        );
            }}
            mech_rotary_click_dial_pair(
                dial_pos = [0.0, 0.0],
                rotor_pos = [rotor_x, 0.0],
                sprue_p1 = [dom_sprue_anchor(base_d * 0.5), 0.0],
                base_z = base_h,
                wheel_r = wheel_r,
                body_color = {prim_col},
                accent_color = {acc_col}
            );
        }}
        fdm_structural_core_cutter(
            w = base_d,
            d = base_d,
            h = 3.6,
            mode = core_pattern,
            shape = "circle",
            keepout_r = 10.0,
            keepouts = [
                [-base_d * 0.26, 0.0, 6.2],
                [ base_d * 0.26, 0.0, 6.2]
            ],
            target_color = {prim_col}
        );
    }} // [STRUCTURAL_WRAP_END]
}}

{mod_name}();
"""

    if archetype == "superformula_dial":
        return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

{theme_inc}

/* [Gielis Superformula Dial Parameters] */
// Stationary base diameter in mm
base_d = 80.0; // [60.0:2.0:124.0]
// Slim base deck height in mm (exact 5.8 mm septum above 8x3 mm magnets)
base_h = 5.8; // [5.8:0.2:10.0]
// Gielis superformula rotor wheel outer radius in mm
wheel_r = 16.5; // [14.0:0.5:26.0]
// Gielis superformula rotational symmetry lobes (m)
gielis_m = 6; // [3:1:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
rotor_x = dom_adjacent_center(base_d, wheel_r, DOM_MARGIN_PART_GAP);

module {mod_name}() {{
    with_theme("{theme}") {{
        difference() {{ // [STRUCTURAL_WRAP_START]
            union() {{
                difference() {{
                    dom_theme_color("surface")
                        linear_extrude(height = base_h, convexity = 8)
                            union() {{
                                circle(r = base_d * 0.42, $fn = 64);
                                dom_superformula_2d(r = base_d * 0.5, m = gielis_m, n1 = 1.6, n2 = 1.5, n3 = 1.8);
                            }}
                    for (sx = [-1, 1])
                        translate([sx * (base_d * 0.24), 0, 0])
                            mnt_mag_pocket_bottom(
                                d = vit_val("mag_8x3", "recommended"),
                                h = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }}
                mech_superformula_dial_pair(
                    dial_pos = [0.0, 0.0],
                    rotor_pos = [rotor_x, 0.0],
                    sprue_p1 = [dom_sprue_anchor(base_d * 0.42), 0.0],
                    base_z = base_h,
                    wheel_r = wheel_r,
                    preset = "lotus",
                    m = gielis_m,
                    phyl_pips = 12
                );
            }}
            fdm_structural_core_cutter(
                w = base_d,
                d = base_d,
                h = 3.2,
                mode = core_pattern,
                shape = "circle",
                keepout_r = 10.0,
                keepouts = [
                    [-base_d * 0.24, 0.0, 6.2],
                    [ base_d * 0.24, 0.0, 6.2]
                ],
                target_color = {prim_col}
            );
        }} // [STRUCTURAL_WRAP_END]
    }}
}}

{mod_name}();
"""

    if archetype == "slider":
        return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

{theme_inc}

/* [Captive Slider Parameters] */
// Sign / slider frame width in mm
frame_w = 96.0; // [72.0:2.0:160.0]
// Sign / slider frame depth in mm
frame_d = 46.0; // [38.0:2.0:72.0]
// Slim frame deck thickness in mm
frame_h = 4.6; // [4.4:0.2:8.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
shutter_y = dom_adjacent_center(frame_d, 12.0, DOM_MARGIN_PART_GAP);

module {mod_name}() {{
    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            difference() {{
                fdm_color({prim_col})
                    linear_extrude(height = frame_h, convexity = 6)
                        dom_rounded_rect_2d(frame_w, frame_d, 6.0);
                for (sx = [-1, 1])
                    translate([sx * (frame_w * 0.34), 0, 0])
                        mnt_command_strip_recess(w = 16.0, l = 34.0, depth = 1.0);
            }}
            mech_captive_slider_pair(
                track_pos = [0.0, 0.0],
                shutter_pos = [0.0, shutter_y],
                sprue_p1 = [0.0, dom_sprue_anchor(frame_d * 0.5)],
                base_z = frame_h,
                rail_len = dom_content_span(frame_w, 8.0),
                rail_y = 14.5,
                shutter_w = dom_content_span(frame_w, 11.0) * 0.52,
                body_color = {prim_col},
                accent_color = {acc_col}
            );
        }}
        fdm_structural_core_cutter(
            w = frame_w,
            d = frame_d,
            h = 2.8,
            mode = core_pattern,
            keepout_boxes = [
                [-frame_w * 0.34, 0.0, 20.0, 38.0],
                [ frame_w * 0.34, 0.0, 20.0, 38.0]
            ],
            target_color = {prim_col}
        );
    }} // [STRUCTURAL_WRAP_END]
}}

{mod_name}();
"""

    if archetype == "cherry_mx_pad":
        return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

{theme_inc}

/* [Macro Pad Parameters] */
// Macro console outer width in mm
pad_w = 78.0; // [62.0:2.0:130.0]
// Macro console outer depth in mm
pad_d = 58.0; // [46.0:2.0:110.0]
// Standard Cherry MX 1u switch center-to-center pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
base_h   = 4.6;
plate_z  = 15.2;
cap_x    = dom_adjacent_center(pad_w, 8.7, 6.3);

module {mod_name}() {{
    vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");

    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            difference() {{
                union() {{
                    fdm_color({prim_col}) {{
                        linear_extrude(height = base_h, convexity = 6)
                            dom_rounded_rect_2d(pad_w, pad_d, 7.0);
                        io_cherry_mx_cluster_mount(
                            rows = 1,
                            cols = 2,
                            pitch = key_pitch,
                            z_base = base_h,
                            z_top = plate_z
                        );
                    }}
                    fdm_color({acc_col})
                        up(base_h - 0.2)
                            linear_extrude(height = 1.0, convexity = 6)
                                difference() {{
                                    dom_rounded_rect_2d(dom_content_span(pad_w, DOM_BORDER_WALL), dom_content_span(pad_d, DOM_BORDER_WALL), 5.5);
                                    dom_rounded_rect_2d(dom_content_span(pad_w, DOM_BORDER_WALL, 3.0), dom_content_span(pad_d, DOM_BORDER_WALL, 3.0), 4.0);
                                }}
                }}
                io_cherry_mx_cluster_mask(
                    rows = 1,
                    cols = 2,
                    pitch = key_pitch,
                    z_start = base_h + 0.1,
                    z_top = plate_z,
                    wire_tunnels = true
                );
                translate([0.0, pad_d * 0.5, 9.5])
                    io_usbc_port_mask(port_w = 14.0, port_h = 5.5, depth = 12.0);
            }}
            io_cherry_mx_keycap_bank_z0(
                count = 2,
                cap_x = cap_x,
                start_y = 10.5,
                pitch_y = 21.0,
                sprue_from_x = dom_sprue_anchor(pad_w * 0.5),
                cap_colors = [{acc_col}],
                sprue_color = {prim_col}
            );
        }}
        fdm_structural_core_cutter(
            w = pad_w,
            d = pad_d,
            h = 2.8,
            mode = core_pattern,
            corner_r = 7.0,
            target_color = {prim_col}
        );
    }} // [STRUCTURAL_WRAP_END]
}}

{mod_name}();
"""

    # wall_plaque
    return f"""// ============================================================================
// {title}
// ============================================================================
// {summary}
// ============================================================================

{theme_inc}

/* [Wall Plaque Parameters] */
// Plaque width in mm
plaque_w = 120.0; // [84.0:2.0:200.0]
// Plaque height in mm
plaque_d = 76.0; // [56.0:2.0:150.0]
// Slim structural plaque thickness in mm
plaque_h = 6.2; // [5.8:0.2:12.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "{core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
kh_x = plaque_w * 0.30;
kh_y = plaque_d * 0.20;

module {mod_name}() {{
    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            difference() {{
                union() {{
                    fdm_color({prim_col})
                        linear_extrude(height = plaque_h, convexity = 6)
                            dom_chamfer_rect_2d(plaque_w, plaque_d, 8.0);
                    fdm_color({acc_col})
                        up(plaque_h - 0.2)
                            linear_extrude(height = 1.2, convexity = 6)
                                difference() {{
                                    dom_chamfer_rect_2d(plaque_w - 8.0, plaque_d - 8.0, 6.0);
                                    dom_chamfer_rect_2d(plaque_w - 16.0, plaque_d - 16.0, 4.0);
                                }}
                }}
                for (sx = [-1, 1])
                    translate([sx * kh_x, kh_y, 0.0])
                        mnt_keyhole_thru(plate_h = plaque_h);
                for (sx = [-1, 1])
                    translate([sx * kh_x, -plaque_d * 0.16, 0.0])
                        mnt_command_strip_recess(w = 17.0, l = 42.0, depth = 1.0);
            }}
        }}
        fdm_structural_core_cutter(
            w = plaque_w,
            d = plaque_d,
            h = 3.6,
            mode = core_pattern,
            keepout_boxes = [
                [-kh_x, kh_y + 4.0, 14.0, 20.0],
                [ kh_x, kh_y + 4.0, 14.0, 20.0],
                [-kh_x, -plaque_d * 0.16, 21.0, 46.0],
                [ kh_x, -plaque_d * 0.16, 21.0, 46.0]
            ],
            target_color = {prim_col}
        );
    }} // [STRUCTURAL_WRAP_END]
}}

{mod_name}();
"""


def cmd_model(args: argparse.Namespace) -> int:
    models_root = Path(args.models_root).resolve()
    sec_dir = models_root / args.section
    sec_dir.mkdir(parents=True, exist_ok=True)
    mod_id = _sanitize_ident(args.id)
    out_path = sec_dir / f"{mod_id}.scad"
    if out_path.exists() and not args.force:
        print(f"ERROR: {out_path} already exists (pass --force to overwrite)", file=sys.stderr)
        return 1

    summary = (
        args.summary
        or f"Parametric {args.archetype.replace('_', ' ')} built on lib/domains/std_domains.scad, oriented flat on Z=0 for support-free Bambu Lab FDM printing."
    )
    scad_code = render_model_scad(
        model_id=mod_id,
        title=args.title,
        summary=summary,
        archetype=args.archetype,
        theme=args.theme,
    )
    out_path.write_text(scad_code, encoding="utf-8")
    print(f"Scaffolded DDD model: {out_path}")
    print(f"Next: python3 scripts/validate_scad.py {out_path} --discover-modes")
    return 0


def cmd_section(args: argparse.Namespace) -> int:
    models_root = Path(args.models_root).resolve()
    sec_id = _sanitize_ident(args.id)
    sec_dir = models_root / sec_id
    sec_dir.mkdir(parents=True, exist_ok=True)
    readme_path = sec_dir / "README.md"
    if not readme_path.exists() or args.force:
        readme_path.write_text(
            f"# {args.title}\n\n"
            f"Parametric 3D-printable models in the `{sec_id}` collection, built with "
            f"`lib/domains/std_domains.scad` for support-free Bambu Lab FDM printing.\n",
            encoding="utf-8",
        )
    print(f"Scaffolded collection section: {sec_dir}")
    print(f"Created section README: {readme_path}")
    print(f"When models are ready, render & merge into showcase: make site-section SCAD_FILES=models/{sec_id}")
    return 0


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="Scaffold DDD OpenSCAD models and sections.")
    sub = p.add_subparsers(dest="subcommand", required=True)

    p_m = sub.add_parser("model", help="Create a new .scad model using lib/domains/ widgets")
    p_m.add_argument("--section", required=True, help="Target directory name under models/")
    p_m.add_argument("--id", required=True, help="Model filename stem (e.g. ecb13_sensor_dock)")
    p_m.add_argument("--title", required=True, help="Human-readable header banner title")
    p_m.add_argument("--summary", default="", help="Optional 1-2 sentence header summary")
    p_m.add_argument(
        "--archetype",
        choices=sorted(ARCHETYPE_CORE_MODES),
        default="tray",
        help="Reusable DDD widget archetype (default: tray)",
    )
    p_m.add_argument(
        "--theme",
        choices=sorted(THEMES),
        default="neutral",
        help="Color palette / motif theme layer (default: neutral)",
    )
    p_m.add_argument("--models-root", default=str(REPO_ROOT / "models"), help="Root models directory")
    p_m.add_argument("--force", action="store_true", help="Overwrite target .scad if it exists")

    p_s = sub.add_parser("section", help="Create a new models/<section>/ folder with README.md")
    p_s.add_argument("--id", required=True, help="Collection folder slug under models/")
    p_s.add_argument("--title", required=True, help="Human-readable collection heading")
    p_s.add_argument("--models-root", default=str(REPO_ROOT / "models"), help="Root models directory")
    p_s.add_argument("--force", action="store_true", help="Overwrite README.md if it exists")
    return p


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if args.subcommand == "model":
        return cmd_model(args)
    return cmd_section(args)


if __name__ == "__main__":
    raise SystemExit(main())

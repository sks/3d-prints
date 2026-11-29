#!/usr/bin/env python3
"""National Animal Faces OpenSCAD generator leveraging the generic scripts/svg_to_scad.py utility.

Compiles the 10 Cute & Ferocious Kawaii National Animal SVG files (India, America,
Australia, England, Uganda) into multi-color 3D-printable OpenSCAD (.scad) models
with contoured 5-tier 3D Z-axis relief, heraldic country ribbon banners, flush-seated
rotary mood selector medallions (Part B), rear T-slot keyholes, underside 8x3 mm
magnet pockets, and 45-degree vaulted structural lightweighting.

Usage:
  python3 scripts/generate_national_animal_faces.py
  python3 scripts/generate_national_animal_faces.py --downloads-dir ~/Downloads
"""

from __future__ import annotations

import argparse
import sys
from dataclasses import dataclass
from pathlib import Path

for _cand in (Path(__file__).resolve().parent, Path.cwd().resolve() / "scripts"):
    if (_cand / "svg_to_scad.py").exists():
        sys.path.insert(0, str(_cand))
        break

from svg_to_scad import (  # noqa: E402
    SvgZProfile,
    compile_svg_to_scad_modules,
    parse_svg_file,
)


@dataclass
class AnimalModelSpec:
    """Configuration for a Cute + Ferocious National Animal Face .scad plaque."""

    model_id: str
    country_label: str
    animal_title: str
    scientific_name: str
    cute_svg: str
    ferocious_svg: str
    downloads_cute_svg: str
    downloads_ferocious_svg: str
    flag_description: str
    dial_primary_color: str
    dial_accent_color: str
    sparkle_color: str
    core_pattern: str = "honeycomb"


ANIMAL_SPECS: list[AnimalModelSpec] = [
    AnimalModelSpec(
        model_id="na01_india_bengal_tiger_tricolor_face",
        country_label="INDIA",
        animal_title="India Royal Bengal Tiger — Cute & Ferocious Kawaii Tiranga Face Plaque",
        scientific_name="Panthera tigris tigris",
        cute_svg="na01_india_cute.svg",
        ferocious_svg="na01_india_ferocious.svg",
        downloads_cute_svg="gemini-svg.svg",
        downloads_ferocious_svg="gemini-svg (1).svg",
        flag_description=(
            "India's Tiranga flag colors: India Saffron (#ff9933), Pure White (#f8fafc), "
            "India Emerald Green (#138808), Ashoka Chakra Navy (#000080), Kawaii Blush Pink (#ff5c8a), "
            "Predator Eye Gold (#ffcc00), Roaring Crimson (#9b1b30), and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#000080"',
        dial_accent_color='"#ff9933"',
        sparkle_color='"#ff9933"',
        core_pattern="honeycomb",
    ),
    AnimalModelSpec(
        model_id="na02_america_bald_eagle_stars_stripes_face",
        country_label="AMERICA",
        animal_title="America Bald Eagle — Cute & Ferocious Kawaii Stars & Stripes Face Plaque",
        scientific_name="Haliaeetus leucocephalus",
        cute_svg="na02_america_cute.svg",
        ferocious_svg="na02_america_ferocious.svg",
        downloads_cute_svg="gemini-svg (2).svg",
        downloads_ferocious_svg="gemini-svg (3).svg",
        flag_description=(
            "USA Stars & Stripes flag colors: Union Star Navy (#3c3b6e), Old Glory Red (#b22234), "
            "Pure White (#f8fafc), Liberty Golden Beak (#ffcc00), Kawaii Blush Pink (#ff5c8a), "
            "and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#3c3b6e"',
        dial_accent_color='"#b22234"',
        sparkle_color='"#3c3b6e"',
        core_pattern="ortho_rib",
    ),
    AnimalModelSpec(
        model_id="na03_australia_red_kangaroo_southern_cross_face",
        country_label="AUSTRALIA",
        animal_title="Australia Kangaroo — Cute & Ferocious Kawaii Southern Cross Face Plaque",
        scientific_name="Osphranter rufus",
        cute_svg="na03_australia_cute.svg",
        ferocious_svg="na03_australia_ferocious.svg",
        downloads_cute_svg="gemini-svg (4).svg",
        downloads_ferocious_svg="gemini-svg (5).svg",
        flag_description=(
            "Australian Southern Cross flag colors: Southern Cross Royal Navy (#00008b), "
            "Outback Scarlet Red (#ff0000), Pure Starlight White (#f8fafc), Golden Yellow (#ffcc00), "
            "Kawaii Blush Pink (#ff5c8a), and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#00008b"',
        dial_accent_color='"#ffcc00"',
        sparkle_color='"#ff0000"',
        core_pattern="isogrid",
    ),
    AnimalModelSpec(
        model_id="na04_england_royal_lion_st_george_face",
        country_label="ENGLAND",
        animal_title="England Royal Lion — Cute & Ferocious Kawaii St George's Cross Face Plaque",
        scientific_name="Panthera leo",
        cute_svg="na04_england_cute.svg",
        ferocious_svg="na04_england_ferocious.svg",
        downloads_cute_svg="gemini-svg (6).svg",
        downloads_ferocious_svg="gemini-svg (7).svg",
        flag_description=(
            "England St George's Cross & Royal Lion colors: Pure White (#f8fafc), "
            "St George Cross Red (#ce1124), Royal Lion Golden Tan (#f4a261), Warm Cream Muzzle (#fff3e0), "
            "Kawaii Nose Pink (#ff5c8a), Predator Eye Gold (#ffcc00), Royal Burgundy (#800f2f), "
            "and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#ce1124"',
        dial_accent_color='"#f4a261"',
        sparkle_color='"#f4a261"',
        core_pattern="radial_web",
    ),
    AnimalModelSpec(
        model_id="na05_uganda_crowned_crane_flag_crest_face",
        country_label="UGANDA",
        animal_title="Uganda Grey Crowned Crane — Cute & Ferocious Kawaii Flag Crest Face Plaque",
        scientific_name="Balearica regulorum",
        cute_svg="na05_uganda_cute.svg",
        ferocious_svg="na05_uganda_ferocious.svg",
        downloads_cute_svg="gemini-svg (8).svg",
        downloads_ferocious_svg="gemini-svg (9).svg",
        flag_description=(
            "Uganda National Flag & Grey Crowned Crane colors: Obsidian Black (#1e293b), "
            "Uganda Sunshine Yellow (#fcdc04), Uganda Brotherhood Red (#d90000), "
            "Pure White Cheek Patch (#f8fafc), and Spear-Beak Slate (#4a4e69)."
        ),
        dial_primary_color='"#fcdc04"',
        dial_accent_color='"#d90000"',
        sparkle_color='"#fcdc04"',
        core_pattern="diamond_truss",
    ),
]


def generate_animal_face_scad(
    spec: AnimalModelSpec,
    cute_svg_path: Path,
    ferocious_svg_path: Path,
    z_profile: SvgZProfile | None = None,
) -> str:
    """Generate a complete Cute + Ferocious National Animal Face .scad model using generic svg_to_scad modules."""
    profile = z_profile or SvgZProfile(
        scale=0.44,
        min_relief_mm=1.60,
        max_relief_mm=7.60,
        dome_main_body=True,
        dome_step_mm=0.70,
        protrude_hero_features=True,
        hero_boost_mm=0.90,
        cloisonne_stroke_boost_mm=0.35,
    )

    prefix = spec.model_id.split("_")[0]
    cute_ops = parse_svg_file(cute_svg_path, profile=profile)
    fero_ops = parse_svg_file(ferocious_svg_path, profile=profile)

    cute_modules_scad = compile_svg_to_scad_modules(
        cute_ops,
        module_prefix=f"{prefix}_cute",
        base_z_expr="base_h",
        rim_offset_mm=2.4,
    )
    fero_modules_scad = compile_svg_to_scad_modules(
        fero_ops,
        module_prefix=f"{prefix}_ferocious",
        base_z_expr="base_h",
        rim_offset_mm=2.4,
    )

    text_len = len(spec.country_label)
    banner_w = max(56.0, round(text_len * 7.2 + 16.0, 1))
    font_sz = 6.2 if text_len <= 7 else 5.4

    return f"""// ============================================================================
// {spec.model_id.upper()}: {spec.animal_title}
// ============================================================================
// Generated by scripts/generate_national_animal_faces.py using the generic
// scripts/svg_to_scad.py 2D-SVG-to-3D-OpenSCAD relief compiler from:
//   - Cute Kawaii SVG : models/national_animal_faces/svg/{spec.cute_svg} ({spec.downloads_cute_svg})
//   - Ferocious SVG   : models/national_animal_faces/svg/{spec.ferocious_svg} ({spec.downloads_ferocious_svg})
//
// Species: {spec.scientific_name} ({spec.country_label})
// Colors : {spec.flag_description}
//
// Z-Axis 3D Relief Architecture (Total Z = 15.0 mm):
//   - Tier 0 (z = 0.0..7.2 mm)  : Contoured die-cut sticker base with stepped outer bezel
//   - Tier 1 (z = 7.2..9.4 mm)  : Background ears, mane & crown feather plumes
//   - Tier 2 (z = 7.2..11.2 mm) : 3D domed main cranium & raised cloisonne comic outline
//   - Tier 3 (z = 7.2..12.4 mm) : Forehead caps, cheek masks, flag stripes & stars
//   - Tier 4 (z = 7.2..13.6 mm) : 3D pillowed muzzle puffs, roaring mouths, eye irises & blush
//   - Tier 5 (z = 7.2..15.0 mm) : Protruding 3D tapered beaks/noses, fangs, brows & catchlights
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Export & Assembly View] */
// Select "print_plate" for the flat Z=0 support-free print plate (with breakaway sprue), or "assembly" for the posed 3D full-assembly product view
part = "print_plate"; // ["assembly", "print_plate"]

/* [National Animal Face Plaque Parameters] */
// Overall twin-face plaque width in mm
face_width = 166.0; // [130:2:200]
// Overall plaque height from ribbon banner to ear/crest tips in mm
face_height = 104.0; // [86:2:136]
// Structural base plate thickness in mm (slim 4.6 mm slab; 3D relief above magnets adds +3.5..7.6 mm septum)
base_h = 4.6; // [4.2:0.2:8.0]
// Vertical Z-relief scale multiplier for the 3D sculpted facial tiers
relief_scale = 1.0; // [0.6:0.1:1.6]
// Display mode: Both Cute & Ferocious SVG Faces (Twin Mascot Duo), Cute Kawaii Face Only, or Ferocious Face Only
expression_style = "both"; // ["both", "cute", "ferocious"]

/* [Structural Lightweighting] */
// 45-degree vaulted underside structural lightweighting core pattern
core_pattern = "{spec.core_pattern}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module {prefix}_kawaii_sparkle_2d(r_long = 4.2, r_short = 1.4) {{
    union() {{
        hull() {{
            translate([-r_long, 0]) circle(r = 0.35, $fn = 12);
            circle(r = r_short, $fn = 16);
            translate([r_long, 0]) circle(r = 0.35, $fn = 12);
        }}
        hull() {{
            translate([0, -r_long]) circle(r = 0.35, $fn = 12);
            circle(r = r_short, $fn = 16);
            translate([0, r_long]) circle(r = 0.35, $fn = 12);
        }}
    }}
}}

{cute_modules_scad}

{fero_modules_scad}

module {prefix}_heraldic_ribbon_silhouette_2d(bw = {banner_w:.1f}) {{
    union() {{
        // Center raised scroll banner plate
        st_rounded_rect_2d(bw, 14.5, 3.2);
        // Left & right folded swallowtail ribbon wings
        for (sx = [-1, 1])
            translate([sx * (bw * 0.5 + 5.5), -2.0])
                polygon(points = [
                    [-sx * 7.5,  5.8],
                    [ sx * 6.5,  5.8],
                    [ sx * 3.0,  0.0],
                    [ sx * 6.5, -5.8],
                    [-sx * 7.5, -5.8]
                ]);
    }}
}}

module {prefix}_plaque_base_2d(show_cute = true, show_fero = true) {{
    cute_cx = (show_cute && show_fero) ? -42.0 : 0.0;
    fero_cx = (show_cute && show_fero) ?  42.0 : 0.0;
    face_cy = 9.0;
    union() {{
        if (show_cute)
            translate([cute_cx, face_cy])
                {prefix}_cute_silhouette_2d();
        if (show_fero)
            translate([fero_cx, face_cy])
                {prefix}_ferocious_silhouette_2d();
        // Smooth structural bridge uniting the faces with the lower heraldic country ribbon banner
        if (show_cute && show_fero) {{
            hull() {{
                translate([-28.0, 4.0]) circle(r = 16.0, $fn = 36);
                translate([ 28.0, 4.0]) circle(r = 16.0, $fn = 36);
                translate([  0.0, -28.0]) st_rounded_rect_2d({banner_w + 12.0:.1f}, 16.0, 5.0);
            }}
        }} else {{
            hull() {{
                translate([0.0, 0.0]) circle(r = 22.0, $fn = 36);
                translate([0.0, -28.0]) st_rounded_rect_2d({banner_w + 10.0:.1f}, 16.0, 5.0);
            }}
        }}
        translate([0.0, -35.0])
            offset(r = 2.0, $fn = 24)
                {prefix}_heraldic_ribbon_silhouette_2d({banner_w:.1f});
    }}
}}

module {prefix}_heraldic_ribbon_banner_3d(bw = {banner_w:.1f}) {{
    translate([0.0, -35.0, 0.0]) {{
        // 1. Dark Obsidian Swallowtail Ribbon Pedestal (z = base_h..base_h+2.2)
        st_color(ST_HULL_DARK)
            up(base_h - 0.2)
                linear_extrude(height = 2.4 * relief_scale, convexity = 6)
                    {prefix}_heraldic_ribbon_silhouette_2d(bw);

        // 2. Warm Cream Scroll Ribbon Fill (#fff3e0, z = base_h..base_h+3.4)
        st_color("#fff3e0")
            up(base_h - 0.2)
                linear_extrude(height = 3.6 * relief_scale, convexity = 6)
                    union() {{
                        st_rounded_rect_2d(bw - 3.2, 11.4, 2.2);
                        for (sx = [-1, 1])
                            translate([sx * (bw * 0.5 + 5.0), -2.0])
                                polygon(points = [
                                    [-sx * 5.2,  4.0],
                                    [ sx * 4.2,  4.0],
                                    [ sx * 1.6,  0.0],
                                    [ sx * 4.2, -4.0],
                                    [-sx * 5.2, -4.0]
                                ]);
                    }}

        // 3. Raised 3D Country Name Lettering ("{spec.country_label}", z = base_h..base_h+4.8)
        st_color(ST_HULL_DARK)
            up(base_h - 0.2)
                linear_extrude(height = 5.0 * relief_scale, convexity = 8)
                    union() {{
                        text("{spec.country_label}", size = {font_sz:.1f}, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
                        for (sx = [-1, 1])
                            translate([sx * (bw * 0.5 - 0.8), -1.0])
                                square([1.8, 11.5], center = true);
                    }}
    }}
}}

module {spec.model_id}() {{
    show_cute = (expression_style != "ferocious");
    show_fero = (expression_style != "cute");
    cute_cx = (show_cute && show_fero) ? -42.0 : 0.0;
    fero_cx = (show_cute && show_fero) ?  42.0 : 0.0;
    face_cy = 9.0;

    dial_pos = [0.0, -16.5];
    rotor_pos = [0.0, -61.0];

    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            // ================================================================
            // PART A: 3D Sculpted Kawaii & Ferocious SVG Face Plaque + "{spec.country_label}" Ribbon
            // ================================================================
            difference() {{
                union() {{
                    // 1. TIER 0 (z = 0..base_h): Stepped Bezel Die-Cut Sticker Base Plate
                    st_color(ST_HULL_DARK) {{
                        linear_extrude(height = base_h - 1.4, convexity = 8)
                            offset(r = 1.6, $fn = 24)
                                {prefix}_plaque_base_2d(show_cute, show_fero);
                        linear_extrude(height = base_h, convexity = 8)
                            {prefix}_plaque_base_2d(show_cute, show_fero);
                    }}

                    // 2. CUTE KAWAII SVG FACE (5-Tier Sculpted & Domed Z-Relief)
                    if (show_cute)
                        translate([cute_cx, face_cy, 0.0])
                            {prefix}_cute_svg_layers_3d(relief_scale);

                    // 3. FEROCIOUS BATTLE SVG FACE (5-Tier Sculpted & Domed Z-Relief)
                    if (show_fero)
                        translate([fero_cx, face_cy, 0.0])
                            {prefix}_ferocious_svg_layers_3d(relief_scale);

                    // 4. HERALDIC COUNTRY NAME RIBBON BANNER ("{spec.country_label}")
                    {prefix}_heraldic_ribbon_banner_3d({banner_w:.1f});

                    // 5. KAWAII 4-POINTED SPARKLE STARS ON CENTRAL BRIDGE
                    st_color({spec.sparkle_color})
                        up(base_h - 0.2)
                            linear_extrude(height = 3.2 * relief_scale, convexity = 6)
                                union() {{
                                    if (show_cute && show_fero) {{
                                        translate([0.0, 2.0])
                                            {prefix}_kawaii_sparkle_2d(4.4, 1.4);
                                        translate([-21.0, -23.5])
                                            {prefix}_kawaii_sparkle_2d(3.4, 1.1);
                                        translate([ 21.0, -23.5])
                                            {prefix}_kawaii_sparkle_2d(3.4, 1.1);
                                    }}
                                }}

                    // 6. CENTRAL ROTARY MOOD DIAL AXLE POST & 12-TOOTH EXTERNAL RATCHET GEAR
                    st_color({spec.dial_primary_color}) {{
                        translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                            linear_extrude(height = 2.8, convexity = 8)
                                st_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
                        translate([dial_pos[0], dial_pos[1], 0.0])
                            st_rotary_axle_post(base_h, 4.4, 6.2, 5.6, flange_h = 0);
                    }}
                }}

                // 2x Rear Straight-Bridged Wall-Screw Keyholes (strictly disjoint from magnets)
                if (show_cute && show_fero) {{
                    for (kx = [-42.0, 42.0])
                        translate([kx, 20.0, 0.0])
                            er_keyhole_thru(plate_h = base_h, total_h = base_h);
                }} else {{
                    translate([0.0, 22.0, 0.0])
                        er_keyhole_thru(plate_h = base_h, total_h = base_h);
                }}

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (7.2 mm base > 5.08 mm cone -> 2.12 mm solid floor!)
                if (show_cute && show_fero) {{
                    for (mx = [-42.0, 42.0])
                        translate([mx, -4.0, 0.0])
                            st_mag_pocket_bottom(8.28, 3.2);
                }} else {{
                    for (mx = [-18.0, 18.0])
                        translate([mx, -4.0, 0.0])
                            st_mag_pocket_bottom(8.28, 3.2);
                }}
            }}

            // ================================================================
            // PART B: Flush-Seated Clicky 12-Position Mood Selector Flag Medallion
            // (Hidden underside ratchet socket & compliant nubs -> zero exposed gear teeth!)
            // ================================================================
            part_b_pos = (part == "assembly")
                ? [dial_pos[0], dial_pos[1], base_h + 0.15]
                : [rotor_pos[0], rotor_pos[1], 0.0];

            translate(part_b_pos) {{
                difference() {{
                    union() {{
                        // Contoured medallion body & raised center boss roofing over the underside flexure slits
                        st_color({spec.dial_primary_color}) {{
                            cylinder(h = 4.6, r = 11.4, $fn = 48);
                            up(4.4)
                                cylinder(h = 2.2, r1 = 9.8, r2 = 7.2, $fn = 48);
                        }}
                        // Flag accent ring & Cute-vs-Ferocious mood pointer chevron on top face
                        st_color({spec.dial_accent_color})
                            up(4.4)
                                linear_extrude(height = 1.4, convexity = 6)
                                    difference() {{
                                        circle(r = 10.6, $fn = 48);
                                        circle(r = 8.4, $fn = 48);
                                    }}
                        st_color(ER_DIFFUSER_WHITE)
                            up(5.6)
                                linear_extrude(height = 1.4, convexity = 6)
                                    difference() {{
                                        union() {{
                                            translate([-6.2, 0.0])
                                                rotate([0, 0, 90])
                                                    st_delta_2d(4.4, 4.8, 0.4);
                                            translate([6.2, 0.0])
                                                rotate([0, 0, -90])
                                                    st_delta_2d(4.4, 4.8, 0.4);
                                        }}
                                        circle(r = 5.4, $fn = 36);
                                    }}
                    }}

                    // Underside 45-deg tapered ratchet socket + snap-catch shoulder + 3 flexure relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 6.6
                    );
                }}

                // Inward compliant click-detent nubs added OUTSIDE difference() so never erased!
                st_color({spec.dial_primary_color})
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }}

            // First-Layer Z=0 Breakaway Print Sprue linking Ribbon Banner bottom to Mood Medallion (print_plate only)
            if (part != "assembly")
                st_color(ST_HULL_DARK)
                    st_breakaway_sprue([0.0, -43.5], [0.0, rotor_pos[1] + 10.8], 2.4, 1.0);
        }} // [STRUCTURAL_WRAP_BODY_END]

        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 152.0,
            d = 92.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [
                [-42.0, 9.0, 26.0, 14.0],
                [ 42.0, 9.0, 26.0, 14.0],
                [  0.0, -35.0, 44.0, 9.0]
            ]
        );
        // [STRUCTURAL_CORE_END]
    }} // [STRUCTURAL_WRAP_END]
}}

{spec.model_id}();
"""


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "--svg-dir",
        type=Path,
        default=Path("models/national_animal_faces/svg"),
        help="Directory containing canonical SVG files (default: models/national_animal_faces/svg)",
    )
    p.add_argument(
        "--downloads-dir",
        type=Path,
        default=None,
        help="Optional Downloads directory with gemini-svg*.svg files to sync from first",
    )
    p.add_argument(
        "--out-dir",
        type=Path,
        default=Path("models/national_animal_faces"),
        help="Output directory for generated .scad files (default: models/national_animal_faces)",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()
    svg_dir = (repo_root / args.svg_dir).resolve()
    out_dir = (repo_root / args.out_dir).resolve()
    svg_dir.mkdir(parents=True, exist_ok=True)
    out_dir.mkdir(parents=True, exist_ok=True)

    for spec in ANIMAL_SPECS:
        cute_path = svg_dir / spec.cute_svg
        fero_path = svg_dir / spec.ferocious_svg
        if args.downloads_dir is not None:
            dl_cute = args.downloads_dir / spec.downloads_cute_svg
            dl_fero = args.downloads_dir / spec.downloads_ferocious_svg
            if dl_cute.exists():
                cute_path.write_bytes(dl_cute.read_bytes())
            if dl_fero.exists():
                fero_path.write_bytes(dl_fero.read_bytes())

        if not cute_path.exists() or not fero_path.exists():
            print(f"[ERROR] Missing SVG input(s) for {spec.model_id}: {cute_path}, {fero_path}", file=sys.stderr)
            return 1

        scad_code = generate_animal_face_scad(spec, cute_path, fero_path)
        scad_out = out_dir / f"{spec.model_id}.scad"
        scad_out.write_text(scad_code, encoding="utf-8")
        print(f"[GENERATED] {scad_out.relative_to(repo_root)} (using generic svg_to_scad)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

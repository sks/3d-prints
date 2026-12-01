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

    tpl_path = Path(__file__).resolve().parent.parent / "lib" / "templates" / "national_animal_face_template.scad"
    tpl = tpl_path.read_text(encoding="utf-8")
    return (
        tpl.replace("__MODEL_ID_UPPER__", spec.model_id.upper())
        .replace("__ANIMAL_TITLE__", spec.animal_title)
        .replace("__CUTE_SVG__", spec.cute_svg)
        .replace("__DOWNLOADS_CUTE_SVG__", spec.downloads_cute_svg)
        .replace("__FEROCIOUS_SVG__", spec.ferocious_svg)
        .replace("__DOWNLOADS_FEROCIOUS_SVG__", spec.downloads_ferocious_svg)
        .replace("__SCIENTIFIC_NAME__", spec.scientific_name)
        .replace("__COUNTRY_LABEL__", spec.country_label)
        .replace("__FLAG_DESCRIPTION__", spec.flag_description)
        .replace("__CORE_PATTERN__", spec.core_pattern)
        .replace("__PREFIX__", prefix)
        .replace("__CUTE_MODULES_SCAD__", cute_modules_scad)
        .replace("__FERO_MODULES_SCAD__", fero_modules_scad)
        .replace("__BANNER_W_PLUS_12__", f"{banner_w + 12.0:.1f}")
        .replace("__BANNER_W_PLUS_10__", f"{banner_w + 10.0:.1f}")
        .replace("__BANNER_W__", f"{banner_w:.1f}")
        .replace("__FONT_SZ__", f"{font_sz:.1f}")
        .replace("__MODEL_ID__", spec.model_id)
        .replace("__SPARKLE_COLOR__", spec.sparkle_color)
        .replace("__DIAL_PRIMARY_COLOR__", spec.dial_primary_color)
        .replace("__DIAL_ACCENT_COLOR__", spec.dial_accent_color)
    )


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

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


ARCHETYPE_TEMPLATES: dict[str, str] = {
    "tray": "starter_gadget_template.scad",
    "app_shell": "app_shell_template.scad",
    "rotary_dial": "rotary_dial_template.scad",
    "superformula_dial": "superformula_dial_template.scad",
    "slider": "slider_template.scad",
    "cherry_mx_pad": "cherry_mx_pad_template.scad",
    "wall_plaque": "wall_plaque_template.scad",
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
    tpl_path = REPO_ROOT / "lib" / "templates" / ARCHETYPE_TEMPLATES[archetype]
    tpl = tpl_path.read_text(encoding="utf-8")
    return (
        tpl.replace("__MODEL_TITLE__", title)
        .replace("__MODEL_SUMMARY__", summary)
        .replace("__THEME_INCLUDE__", theme_inc)
        .replace("__THEME__", theme)
        .replace("__CORE_PATTERN__", core_mode)
        .replace("__MODULE_NAME__", mod_name)
        .replace("__PRIMARY_COLOR__", prim_col)
        .replace("__ACCENT_COLOR__", acc_col)
    )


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

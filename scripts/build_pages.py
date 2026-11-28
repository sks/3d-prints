#!/usr/bin/env python3
"""Build the static GitHub Pages 3D showcase site from rendered OpenSCAD artifacts and .scad sources."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    discover_customizer_enums,
    discover_customizer_params,
    parse_scad_header,
)


def _detect_repo_url(repo_root: Path, explicit_url: str | None) -> str | None:
    if explicit_url:
        return explicit_url.rstrip("/")
    gh_repo = os.environ.get("GITHUB_REPOSITORY")
    if gh_repo:
        server = os.environ.get("GITHUB_SERVER_URL", "https://github.com").rstrip("/")
        return f"{server}/{gh_repo}"
    try:
        res = subprocess.run(
            ["git", "-C", str(repo_root), "remote", "get-url", "origin"],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
        raw = res.stdout.strip()
        if raw.startswith("git@github.com:"):
            slug = raw[len("git@github.com:") :]
            if slug.endswith(".git"):
                slug = slug[:-4]
            return f"https://github.com/{slug}"
        if raw.startswith("https://") or raw.startswith("http://"):
            return raw[:-4] if raw.endswith(".git") else raw
    except Exception:
        pass
    return None


def _file_git_or_mtime_meta(scad_path: Path, repo_root: Path) -> dict:
    """Return last_updated ISO timestamp and optional git commit metadata for sorting latest models first."""
    try:
        res = subprocess.run(
            ["git", "-C", str(repo_root), "log", "-1", "--format=%ct|%cI|%h|%s", "--", str(scad_path)],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
        out = res.stdout.strip()
        if res.returncode == 0 and out and "|" in out:
            ts_str, iso_str, short_sha, subject = out.split("|", 3)
            return {
                "timestamp": float(ts_str),
                "updated_iso": iso_str,
                "commit_sha": short_sha,
                "commit_subject": subject,
            }
    except Exception:
        pass

    stat = scad_path.stat()
    iso_str = dt.datetime.fromtimestamp(stat.st_mtime, tz=dt.timezone.utc).isoformat()
    return {
        "timestamp": float(stat.st_mtime),
        "updated_iso": iso_str,
        "commit_sha": None,
        "commit_subject": None,
    }


def _suggested_material(model_name: str, variant_name: str) -> str:
    m = model_name.lower()
    v = variant_name.lower()
    if any(
        k in m
        for k in (
            "combadge",
            "communicator",
            "scotty",
            "stardate",
            "latinum",
            "bajoran",
            "kobayashi",
            "msd",
            "sce_",
            "macro_console",
            "doorframe_header",
            "light_switch",
            "nfc_",
            "cochrane",
        )
    ):
        return "gold"
    if any(
        k in m
        for k in (
            "saucer",
            "shuttle",
            "hypospray",
            "bathleth",
            "delta_magnetic",
            "delta_flyer",
            "fan_deflector",
            "mass_effect",
        )
    ):
        return "silver"
    if any(
        k in m
        for k in (
            "red_alert",
            "uhura",
            "trefoil",
            "ds9",
            "deflector",
            "phoenix",
            "earl_grey",
            "bussard",
            "ejection",
            "eps_plasma",
        )
    ):
        return "terracotta"
    if any(
        k in m
        for k in (
            "borg",
            "holodeck",
            "phaser",
            "starbase",
            "padd",
            "captains_log",
            "nostromo",
            "expanse",
            "jefferies",
            "secret_hatch",
        )
    ):
        return "charcoal"
    if "wing" in v or "silver" in m or v.startswith("letter_") or v.startswith("tile_"):
        return "silver"
    if "snitch" in m or "gold" in m or "sun" in v:
        return "gold"
    if "planet" in v:
        return "terracotta"
    if "lenticular" in v or "base_frame" in v:
        return "charcoal"
    if "ambigram" in m or "kinetic" in m:
        return "teal"
    return "teal"


def _hero_preview(previews: list[str]) -> str | None:
    if not previews:
        return None
    preferred_stems = (
        "kinetic_state_0",
        "iso_front_right",
        "ambigram_top_0",
        "ambigram_left_45",
        "ambigram_spin_0",
        "iso",
        "front",
    )
    for stem in preferred_stems:
        for p in previews:
            if Path(p).stem == stem:
                return p
    return previews[0]


def _optical_presets(enums: dict[str, tuple[str, list[str]]], variant_name: str) -> list[dict]:
    if "ambigram_mode" not in enums:
        return []
    eff_mode = enums["ambigram_mode"][0] if variant_name == "default" else variant_name
    if eff_mode == "calligraphic_180":
        return [
            {
                "id": "calligraphic_0",
                "label": "Read Upright (0°)",
                "azimuth_deg": 0,
                "elevation_deg": 88,
                "orthographic": True,
            },
            {
                "id": "calligraphic_180",
                "label": "Spin 180°",
                "azimuth_deg": 180,
                "elevation_deg": 88,
                "orthographic": True,
            },
        ]
    if eff_mode == "dual_view_3d":
        return [
            {
                "id": "ambigram_left_45",
                "label": "Read View A (-45°)",
                "azimuth_deg": -45,
                "elevation_deg": 8,
                "orthographic": True,
            },
            {
                "id": "ambigram_right_45",
                "label": "Read View B (+45°)",
                "azimuth_deg": 45,
                "elevation_deg": 8,
                "orthographic": True,
            },
        ]
    if eff_mode in ("rotational_180", "lenticular_180"):
        return [
            {
                "id": "spin_0",
                "label": "Desk View (0°)",
                "azimuth_deg": 0,
                "elevation_deg": 45,
                "orthographic": False,
            },
            {
                "id": "spin_180",
                "label": "Spin 180°",
                "azimuth_deg": 180,
                "elevation_deg": 45,
                "orthographic": False,
            },
        ]
    return []


def _copy_artifact(src_root: Path, rel_path: str | None, dest_assets_root: Path) -> str | None:
    if not rel_path:
        return None
    src = src_root / rel_path
    if not src.exists():
        return None
    dst = dest_assets_root / rel_path
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)
    return f"assets/{Path(rel_path).as_posix()}"


def build_site_catalog(
    repo_root: Path,
    render_dir: Path,
    site_template_dir: Path,
    out_dir: Path,
    repo_url: str | None = None,
) -> dict:
    manifest_path = render_dir / "reports" / "render_manifest.json"
    if not manifest_path.exists():
        raise FileNotFoundError(
            f"Render manifest not found at {manifest_path}. Run `scripts/render_scad.py` first."
        )

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    validation_path = render_dir / "reports" / "validation.json"
    validation_map: dict[tuple[str, str], dict] = {}
    validation_meta: dict = {}
    if validation_path.exists():
        val_data = json.loads(validation_path.read_text(encoding="utf-8"))
        validation_meta = {
            "bed_mm": val_data.get("bed_mm", [256, 256, 256]),
            "passed": val_data.get("passed", 0),
            "total": val_data.get("total", 0),
        }
        for res in val_data.get("results", []):
            src_name = Path(res.get("source_file", "")).name
            var_name = res.get("variant", "default")
            validation_map[(src_name, var_name)] = res

    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    assets_dir = out_dir / "assets"
    data_dir = out_dir / "data"
    assets_dir.mkdir(parents=True, exist_ok=True)
    data_dir.mkdir(parents=True, exist_ok=True)

    # Copy static frontend template files and subdirectories (e.g. site/js/)
    shutil.copytree(site_template_dir, out_dir, dirs_exist_ok=True)
    (out_dir / ".nojekyll").write_text("", encoding="utf-8")

    # Group manifest items by model
    grouped: dict[str, list[dict]] = {}
    for entry in manifest.get("items", []):
        grouped.setdefault(entry["model"], []).append(entry)

    models_catalog: list[dict] = []
    resolved_repo_url = _detect_repo_url(repo_root, repo_url)

    for model_id, items in grouped.items():
        first = items[0]
        rel_scad_str = first.get("source_path") or first["source"]
        scad_path = (repo_root / rel_scad_str).resolve()
        if not scad_path.exists():
            # Fallback search under repo_root
            matches = list(repo_root.rglob(first["source"]))
            if matches:
                scad_path = matches[0].resolve()
                rel_scad_str = scad_path.relative_to(repo_root).as_posix()

        title, description = (
            parse_scad_header(scad_path)
            if scad_path.exists()
            else (model_id.replace("_", " ").title(), "")
        )
        enums = discover_customizer_enums(scad_path) if scad_path.exists() else {}
        params = discover_customizer_params(scad_path) if scad_path.exists() else []
        scad_code = scad_path.read_text(encoding="utf-8", errors="replace") if scad_path.exists() else ""
        git_meta = (
            _file_git_or_mtime_meta(scad_path, repo_root)
            if scad_path.exists()
            else {"timestamp": 0.0, "updated_iso": None, "commit_sha": None, "commit_subject": None}
        )

        # Copy .scad file into assets/scad/<model>/<filename>.scad for direct download
        scad_download_url = None
        if scad_path.exists():
            scad_dst = assets_dir / "scad" / model_id / scad_path.name
            scad_dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(scad_path, scad_dst)
            scad_download_url = f"assets/scad/{model_id}/{scad_path.name}"

        # Sort variants so "assembly" leads visually when present, followed by printable parts in order
        ordered_items = sorted(items, key=lambda x: (0 if x.get("variant") == "assembly" else 1))

        variants_out: list[dict] = []
        for entry in ordered_items:
            v_name = entry["variant"]
            is_asm = bool(entry.get("is_assembly") or v_name == "assembly")
            stl_url = _copy_artifact(render_dir, entry.get("stl"), assets_dir)
            tmf_url = _copy_artifact(render_dir, entry.get("threemf"), assets_dir)
            copied_color_tmfs: list[dict] = []
            for c_item in entry.get("color_threemfs", []):
                c_url = _copy_artifact(render_dir, c_item.get("threemf"), assets_dir)
                if c_url:
                    copied_color_tmfs.append(
                        {
                            "slug": c_item.get("slug", ""),
                            "label": c_item.get("label", ""),
                            "hex": c_item.get("hex", "#94a3b8"),
                            "url": c_url,
                        }
                    )

            copied_previews: list[dict] = []
            for rel_png in entry.get("previews", []):
                url = _copy_artifact(render_dir, rel_png, assets_dir)
                if url:
                    angle_id = Path(rel_png).stem
                    if angle_id == "kinetic_state_0":
                        label = "State 0° (Word 1)"
                    elif angle_id == "kinetic_state_180":
                        label = "State 180° (Word 2)"
                    else:
                        label = re.sub(r"_+", " ", angle_id).title()
                    copied_previews.append({"angle": angle_id, "label": label, "url": url})

            hero_rel = _hero_preview(entry.get("previews", []))
            hero_url = f"assets/{Path(hero_rel).as_posix()}" if hero_rel else None

            val_entry = validation_map.get((first["source"], v_name))
            dfm_summary = None
            if val_entry:
                dfm_summary = {
                    "compile_ok": val_entry.get("compile_ok", True),
                    "dfm_ok": val_entry.get("dfm_ok", True),
                    "passed": val_entry.get("passed", True),
                    "supports_hint": val_entry.get("supports_hint", "Unknown"),
                    "dfm_issues": val_entry.get("dfm_issues", []),
                    "warnings": val_entry.get("warnings", []),
                }

            metrics = entry.get("metrics") or (val_entry.get("metrics") if val_entry else None)
            stl_size_kb = None
            if entry.get("stl") and (render_dir / entry["stl"]).exists():
                stl_size_kb = round((render_dir / entry["stl"]).stat().st_size / 1024.0, 1)

            variants_out.append(
                {
                    "id": v_name,
                    "label": "Posed Assembly" if is_asm else v_name.replace("_", " ").title(),
                    "is_assembly": is_asm,
                    "defines": entry.get("defines", []),
                    "stl_url": stl_url,
                    "stl_size_kb": stl_size_kb,
                    "threemf_url": tmf_url,
                    "color_threemfs": copied_color_tmfs,
                    "hero_png": hero_url,
                    "previews": copied_previews,
                    "metrics": metrics,
                    "validation": dfm_summary,
                    "material": _suggested_material(model_id, v_name),
                    "optical_presets": _optical_presets(enums, v_name),
                }
            )

        printable_variants = [v for v in variants_out if not v["is_assembly"]]
        all_dfm_ok = all(
            (v["validation"]["dfm_ok"] if v["validation"] else True)
            for v in printable_variants
        )
        model_hero = next((v["hero_png"] for v in variants_out if v["hero_png"]), None)

        models_catalog.append(
            {
                "id": model_id,
                "title": title,
                "description": description,
                "source_file": first["source"],
                "source_path": rel_scad_str,
                "scad_url": scad_download_url,
                "scad_code": scad_code,
                "hero_png": model_hero,
                "updated_timestamp": git_meta["timestamp"],
                "updated_iso": git_meta["updated_iso"],
                "commit_sha": git_meta["commit_sha"],
                "commit_subject": git_meta["commit_subject"],
                "dfm_ready": all_dfm_ok,
                "printable_count": len(printable_variants),
                "has_assembly": any(v["is_assembly"] for v in variants_out),
                "customizer_params": params,
                "variants": variants_out,
            }
        )

    # Sort models newest-first so latest .scad designs lead the showcase
    models_catalog.sort(key=lambda m: (-m["updated_timestamp"], m["id"]))

    catalog = {
        "generated_at": dt.datetime.now(tz=dt.timezone.utc).isoformat(),
        "openscad_version": manifest.get("openscad_version", "unknown"),
        "repo_url": resolved_repo_url,
        "printer_bed_mm": validation_meta.get("bed_mm", [256, 256, 256]),
        "total_models": len(models_catalog),
        "total_variants": sum(len(m["variants"]) for m in models_catalog),
        "models": models_catalog,
    }

    catalog_path = data_dir / "catalog.json"
    catalog_path.write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8")
    return catalog


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "--render-dir",
        type=Path,
        default=Path("output"),
        help="Directory containing rendered png/, stl/, 3mf/, and reports/ (default: output)",
    )
    p.add_argument(
        "--site-template-dir",
        type=Path,
        default=Path("site"),
        help="Static frontend template directory (default: site)",
    )
    p.add_argument(
        "--out-dir",
        type=Path,
        default=Path("build/site"),
        help="Output static site directory for GitHub Pages (default: build/site)",
    )
    p.add_argument(
        "--repo-url",
        help="Optional GitHub repository URL for header/source links (auto-detected if omitted)",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()
    catalog = build_site_catalog(
        repo_root=repo_root,
        render_dir=args.render_dir.resolve(),
        site_template_dir=args.site_template_dir.resolve(),
        out_dir=args.out_dir.resolve(),
        repo_url=args.repo_url,
    )
    print(
        f"Built GitHub Pages showcase -> {args.out_dir.resolve()} "
        f"({catalog['total_models']} models, {catalog['total_variants']} variants)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

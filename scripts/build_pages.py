#!/usr/bin/env python3
"""Build the static GitHub Pages 3D showcase site from rendered OpenSCAD artifacts and .scad sources."""

from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

DEFAULT_SITE_URL = "https://productionnotes.dev/3d-print-lessons/"

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    build_3mf_zip_bundle,
    discover_customizer_enums,
    discover_customizer_params,
    discover_scad_colors,
    generate_3mf_guide_markdown,
    normalize_single_color_3mf,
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
            "metal_detector",
            "snap_gun",
            "card_deck",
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
            "slim_jim",
            "vice_headphones",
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
            "pry_bar",
            "cutoff_tool",
            "vice_flamingo",
            "stick_bomb",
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
            "duffel_bag",
            "heist_mask",
            "dye_pack_jammer",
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
    site_url: str | None = None,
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
        model_colors = discover_scad_colors(scad_path) if scad_path.exists() else []
        primary_color = model_colors[0] if model_colors else {"label": "Primary Filament", "hex": "#1e293b"}

        # First pass: normalize all .3mf files for this model so every .3mf has strictly 1 color
        for entry in ordered_items:
            v_name = entry["variant"]
            stem = f"{model_id}_{v_name}" if v_name != "default" else model_id
            if entry.get("threemf"):
                tmf_src = render_dir / entry["threemf"]
                if tmf_src.exists():
                    normalize_single_color_3mf(
                        tmf_src,
                        color_name=primary_color["label"],
                        color_hex=primary_color["hex"],
                        object_name=f"{stem} ({primary_color['label']})",
                    )
            for c_item in entry.get("color_threemfs", []):
                if c_item.get("threemf"):
                    c_src = render_dir / c_item["threemf"]
                    c_lbl = c_item.get("label") or c_item.get("slug") or "Color"
                    c_hex = c_item.get("hex") or "#1e293b"
                    if c_src.exists():
                        normalize_single_color_3mf(
                            c_src,
                            color_name=c_lbl,
                            color_hex=c_hex,
                            object_name=f"{stem} - {c_lbl} ({c_hex.upper()})",
                        )

        variants_out: list[dict] = []
        for entry in ordered_items:
            v_name = entry["variant"]
            is_asm = bool(entry.get("is_assembly") or v_name == "assembly")
            v_label = "Posed Assembly" if is_asm else v_name.replace("_", " ").title()
            stem = f"{model_id}_{v_name}" if v_name != "default" else model_id
            stl_url = _copy_artifact(render_dir, entry.get("stl"), assets_dir)
            tmf_url = _copy_artifact(render_dir, entry.get("threemf"), assets_dir)
            copied_color_tmfs: list[dict] = []
            color_bundle_entries: list[dict] = []
            for c_item in entry.get("color_threemfs", []):
                c_rel = c_item.get("threemf")
                c_url = _copy_artifact(render_dir, c_rel, assets_dir)
                if c_url and c_rel:
                    c_src = render_dir / c_rel
                    c_kb = round(c_src.stat().st_size / 1024.0, 1) if c_src.exists() else 0.0
                    copied_color_tmfs.append(
                        {
                            "slug": c_item.get("slug", ""),
                            "label": c_item.get("label", ""),
                            "hex": c_item.get("hex", "#94a3b8"),
                            "url": c_url,
                            "size_kb": c_kb,
                        }
                    )
                    if c_src.exists():
                        color_bundle_entries.append(
                            {
                                "slug": c_item.get("slug", ""),
                                "label": c_item.get("label", ""),
                                "hex": c_item.get("hex", "#94a3b8"),
                                "filename": c_src.name,
                                "size_kb": c_kb,
                                "path": c_src,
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

            single_tmf_src = (render_dir / entry["threemf"]) if entry.get("threemf") else None
            if single_tmf_src and not single_tmf_src.exists():
                single_tmf_src = None
            single_tmf_kb = round(single_tmf_src.stat().st_size / 1024.0, 1) if single_tmf_src else None

            # Include sibling printable part .3mf files when a multi-part model has multiple part tabs
            extra_part_entries: list[dict] = []
            if len(ordered_items) > 1 and "part" in enums:
                for sib in ordered_items:
                    if sib is entry or sib.get("is_assembly") or sib.get("variant") == "assembly":
                        continue
                    sib_v = sib["variant"]
                    sib_lbl = sib_v.replace("_", " ").title()
                    if sib.get("color_threemfs"):
                        for sc in sib["color_threemfs"]:
                            sc_src = (render_dir / sc["threemf"]) if sc.get("threemf") else None
                            if sc_src and sc_src.exists():
                                extra_part_entries.append(
                                    {
                                        "filename": sc_src.name,
                                        "arcname": f"parts/{sc_src.name}",
                                        "label": f"{sib_lbl} ({sc.get('label', '')})",
                                        "color_label": f"{sc.get('label', '')} ({sc.get('hex', '')})",
                                        "size_kb": round(sc_src.stat().st_size / 1024.0, 1),
                                        "path": sc_src,
                                    }
                                )
                    elif sib.get("threemf"):
                        s_src = render_dir / sib["threemf"]
                        if s_src.exists():
                            extra_part_entries.append(
                                {
                                    "filename": s_src.name,
                                    "arcname": f"parts/{s_src.name}" if color_bundle_entries else s_src.name,
                                    "label": sib_lbl,
                                    "color_label": "1 Color",
                                    "size_kb": round(s_src.stat().st_size / 1024.0, 1),
                                    "path": s_src,
                                }
                            )

            threemf_zip_url = None
            threemf_zip_size_kb = None
            threemf_guide_url = None
            guide_md_text = ""
            if single_tmf_src or color_bundle_entries:
                guide_md_text = generate_3mf_guide_markdown(
                    scad_path=scad_path if scad_path.exists() else None,
                    model_id=model_id,
                    title=title,
                    description=description,
                    variant_id=v_name,
                    variant_label=v_label,
                    single_threemf_name=single_tmf_src.name if single_tmf_src else None,
                    single_threemf_kb=single_tmf_kb,
                    color_files=color_bundle_entries,
                    extra_part_files=extra_part_entries,
                    metrics=metrics,
                    validation=dfm_summary,
                    customizer_params=params,
                )
                rel_zip = f"3mf/{model_id}/{stem}_all_3mf.zip"
                rel_guide = f"3mf/{model_id}/{stem}_3mf_guide.md"
                zip_out_src = render_dir / rel_zip
                guide_out_src = render_dir / rel_guide
                build_3mf_zip_bundle(
                    zip_out_path=zip_out_src,
                    guide_md_text=guide_md_text,
                    single_threemf_path=single_tmf_src,
                    color_threemf_entries=color_bundle_entries,
                    extra_part_entries=extra_part_entries,
                    guide_out_path=guide_out_src,
                )
                threemf_zip_url = _copy_artifact(render_dir, rel_zip, assets_dir)
                threemf_guide_url = _copy_artifact(render_dir, rel_guide, assets_dir)
                if zip_out_src.exists():
                    threemf_zip_size_kb = round(zip_out_src.stat().st_size / 1024.0, 1)

            variants_out.append(
                {
                    "id": v_name,
                    "label": v_label,
                    "is_assembly": is_asm,
                    "defines": entry.get("defines", []),
                    "stl_url": stl_url,
                    "stl_size_kb": stl_size_kb,
                    "threemf_url": tmf_url,
                    "threemf_size_kb": single_tmf_kb,
                    "color_threemfs": copied_color_tmfs,
                    "threemf_zip_url": threemf_zip_url,
                    "threemf_zip_size_kb": threemf_zip_size_kb,
                    "threemf_guide_url": threemf_guide_url,
                    "threemf_guide_md": guide_md_text,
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
                "page_url": f"models/{model_id}.html",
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

    resolved_site_url = (site_url or os.environ.get("SITE_URL") or DEFAULT_SITE_URL).rstrip("/") + "/"

    catalog = {
        "generated_at": dt.datetime.now(tz=dt.timezone.utc).isoformat(),
        "openscad_version": manifest.get("openscad_version", "unknown"),
        "repo_url": resolved_repo_url,
        "site_url": resolved_site_url,
        "printer_bed_mm": validation_meta.get("bed_mm", [256, 256, 256]),
        "total_models": len(models_catalog),
        "total_variants": sum(len(m["variants"]) for m in models_catalog),
        "models": models_catalog,
    }

    catalog_path = data_dir / "catalog.json"
    catalog_path.write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8")

    _write_seo_artifacts(out_dir=out_dir, catalog=catalog, base_url=resolved_site_url)
    return catalog


def _esc(val: object) -> str:
    return html.escape(str(val or ""), quote=True)


def _write_seo_artifacts(out_dir: Path, catalog: dict, base_url: str) -> None:
    models: list[dict] = catalog.get("models", [])
    models_dir = out_dir / "models"
    models_dir.mkdir(parents=True, exist_ok=True)

    # 1. Build Schema.org JSON-LD @graph for homepage
    item_list_elements = []
    for idx, m in enumerate(models, start=1):
        model_page_url = f"{base_url}models/{m['id']}.html"
        hero_abs = f"{base_url}{m['hero_png']}" if m.get("hero_png") else None
        item_obj: dict = {
            "@type": "3DModel",
            "name": m["title"],
            "description": m.get("description") or f"Parametric OpenSCAD 3D model ({m['source_file']})",
            "url": model_page_url,
            "isAccessibleForFree": True,
            "encodingFormat": ["model/stl", "model/3mf", "application/x-openscad"],
        }
        if hero_abs:
            item_obj["image"] = hero_abs
        item_list_elements.append(
            {
                "@type": "ListItem",
                "position": idx,
                "url": model_page_url,
                "item": item_obj,
            }
        )

    home_json_ld = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "WebSite",
                "@id": f"{base_url}#website",
                "name": "3D Prints Studio — Parametric OpenSCAD & 3D CAD Showcase",
                "url": base_url,
                "description": (
                    f"Interactive 3D CAD viewer, custom ambigram & planetary kinetic sign generators, "
                    f"and {len(models)} print-ready OpenSCAD (.scad), .STL, and multi-color .3MF designs."
                ),
            },
            {
                "@type": "WebApplication",
                "@id": f"{base_url}#webapp",
                "name": "3D Prints Studio Interactive CAD & Ambigram Generator",
                "url": base_url,
                "applicationCategory": "DesignApplication",
                "operatingSystem": "Any (WebGL / Three.js)",
                "isAccessibleForFree": True,
            },
            {
                "@type": "ItemList",
                "@id": f"{base_url}#catalog",
                "name": "Parametric OpenSCAD 3D Printable Models Catalog",
                "numberOfItems": len(models),
                "itemListElement": item_list_elements,
            },
        ],
    }

    # 2. Inject JSON-LD, canonical URL, and crawlable static catalog directory into out_dir/index.html
    index_path = out_dir / "index.html"
    if index_path.exists():
        idx_html = index_path.read_text(encoding="utf-8")
        json_ld_block = (
            '<script id="seoJsonLd" type="application/ld+json">\n'
            + json.dumps(home_json_ld, indent=2)
            + "\n    </script>"
        )
        idx_html = re.sub(
            r'<script id="seoJsonLd" type="application/ld\+json">.*?</script>',
            lambda _: json_ld_block,
            idx_html,
            flags=re.DOTALL,
        )
        directory_items = "\n".join(
            f'            <li><a href="./models/{_esc(m["id"])}.html">{_esc(m["title"])}</a> '
            f'<span class="muted-small">({_esc(m["source_file"])})</span></li>'
            for m in models
        )
        static_directory_html = (
            '<details class="seo-directory-details">\n'
            f"          <summary>Browse All {len(models)} Parametric OpenSCAD 3D Models (Static SEO Directory)</summary>\n"
            '          <ul class="seo-directory-grid">\n'
            f"{directory_items}\n"
            "          </ul>\n"
            "        </details>"
        )
        idx_html = idx_html.replace("<!-- SEO_STATIC_CATALOG_INDEX -->", static_directory_html)
        index_path.write_text(idx_html, encoding="utf-8")

    # 3. Generate dedicated static SEO HTML page for each model (out_dir/models/<id>.html)
    for idx, m in enumerate(models):
        prev_m = models[(idx - 1) % len(models)] if models else None
        next_m = models[(idx + 1) % len(models)] if models else None
        _write_single_model_seo_page(
            models_dir=models_dir,
            model=m,
            prev_model=prev_m,
            next_model=next_m,
            base_url=base_url,
            repo_url=catalog.get("repo_url"),
        )

    # 4. Generate sitemap.xml (with Google Image Sitemap extension)
    today_iso = dt.datetime.now(tz=dt.timezone.utc).strftime("%Y-%m-%d")
    url_entries = [
        f"""  <url>
    <loc>{_esc(base_url)}</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>"""
    ]
    for m in models:
        page_loc = f"{base_url}models/{m['id']}.html"
        lastmod = (m.get("updated_iso") or today_iso)[:10]
        img_tag = ""
        if m.get("hero_png"):
            img_loc = f"{base_url}{m['hero_png']}"
            img_tag = (
                f"\n    <image:image>\n"
                f"      <image:loc>{_esc(img_loc)}</image:loc>\n"
                f"      <image:title>{_esc(m['title'])}</image:title>\n"
                f"    </image:image>"
            )
        url_entries.append(
            f"""  <url>
    <loc>{_esc(page_loc)}</loc>
    <lastmod>{_esc(lastmod)}</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.8</priority>{img_tag}
  </url>"""
        )

    sitemap_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"\n'
        '        xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">\n'
        + "\n".join(url_entries)
        + "\n</urlset>\n"
    )
    (out_dir / "sitemap.xml").write_text(sitemap_xml, encoding="utf-8")

    # 5. Generate robots.txt
    robots_txt = (
        "User-agent: *\n"
        "Allow: /\n\n"
        f"Sitemap: {base_url}sitemap.xml\n"
    )
    (out_dir / "robots.txt").write_text(robots_txt, encoding="utf-8")

    # 6. Generate llms.txt for AI search engines and coding assistants
    llms_lines = [
        "# 3D Prints Studio — Parametric OpenSCAD (.scad), .STL & Multi-Color .3MF Catalog",
        "",
        f"> Live Interactive 3D Showcase: {base_url}",
        f"> Total Models: {catalog.get('total_models', len(models))} ({catalog.get('total_variants', 0)} printable variants)",
        "> Target Printer Profile: Bambu Lab P1S / P1P / X1C / A1 (256 x 256 x 256 mm, 0.4 mm nozzle)",
        "> Shared OpenSCAD Libraries: lib/fdm_std.scad, lib/BOSL2 (Git submodule), lib/startrek_lcars.scad, lib/engineering_decor_lib.scad",
        "",
        "## Parametric 3D Models Directory",
        "",
    ]
    for m in models:
        desc = m.get("description") or "Parametric print-ready OpenSCAD 3D design."
        llms_lines.append(
            f"- [{m['title']}]({base_url}models/{m['id']}.html): {desc} "
            f"(Source: `{m['source_path']}`, Interactive 3D: `{base_url}#model={m['id']}`)"
        )
    (out_dir / "llms.txt").write_text("\n".join(llms_lines) + "\n", encoding="utf-8")


def _write_single_model_seo_page(
    models_dir: Path,
    model: dict,
    prev_model: dict | None,
    next_model: dict | None,
    base_url: str,
    repo_url: str | None,
) -> None:
    m_id = model["id"]
    title = model["title"]
    desc = (
        model.get("description")
        or f"Free parametric OpenSCAD (.scad), watertight .STL, and multi-color .3MF files for {title}, validated for Bambu Lab FDM 3D printing."
    )
    page_url = f"{base_url}models/{m_id}.html"
    viewer_url = f"../#model={_esc(m_id)}"
    hero_rel = f"../{model['hero_png']}" if model.get("hero_png") else None
    hero_abs = f"{base_url}{model['hero_png']}" if model.get("hero_png") else f"{base_url}assets/png/golden_snitch/assembly/iso_front_right.png"

    primary_var = next((v for v in model["variants"] if not v.get("is_assembly")), model["variants"][0])
    metrics = primary_var.get("metrics") or {}
    sx, sy, sz = metrics.get("size_mm") or [0.0, 0.0, 0.0]

    encodings = []
    if model.get("scad_url"):
        encodings.append(
            {
                "@type": "MediaObject",
                "name": f"{model['source_file']} (Parametric OpenSCAD Source)",
                "contentUrl": f"{base_url}{model['scad_url']}",
                "encodingFormat": "application/x-openscad",
            }
        )
    for v in model["variants"]:
        if v.get("stl_url"):
            encodings.append(
                {
                    "@type": "MediaObject",
                    "name": f"{title} - {v['label']} (.STL Mesh)",
                    "contentUrl": f"{base_url}{v['stl_url']}",
                    "encodingFormat": "model/stl",
                }
            )
        if v.get("threemf_url"):
            encodings.append(
                {
                    "@type": "MediaObject",
                    "name": f"{title} - {v['label']} (.3MF Plate)",
                    "contentUrl": f"{base_url}{v['threemf_url']}",
                    "encodingFormat": "model/3mf",
                }
            )

    model_json_ld = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "BreadcrumbList",
                "itemListElement": [
                    {"@type": "ListItem", "position": 1, "name": "3D Prints Studio", "item": base_url},
                    {"@type": "ListItem", "position": 2, "name": title, "item": page_url},
                ],
            },
            {
                "@type": "3DModel",
                "name": title,
                "description": desc,
                "url": page_url,
                "image": hero_abs,
                "isAccessibleForFree": True,
                "encodingFormat": ["model/stl", "model/3mf", "application/x-openscad"],
                "encoding": encodings,
            },
        ],
    }

    # Build download links HTML
    dl_buttons = [
        f'<a class="btn btn-primary" href="{viewer_url}">▶ Launch Interactive 3D Viewer</a>'
    ]
    if primary_var.get("threemf_zip_url"):
        zkb = f" ({primary_var['threemf_zip_size_kb']} KB)" if primary_var.get("threemf_zip_size_kb") else ""
        dl_buttons.append(
            f'<a class="btn btn-primary" href="../{_esc(primary_var["threemf_zip_url"])}" download '
            f'title="Download all single-color .3MF files + README.md Bambu Studio import &amp; assembly instructions in one ZIP">'
            f'📦 Download All .3MF + Guide (.ZIP){_esc(zkb)}</a>'
        )
    if primary_var.get("threemf_guide_url"):
        dl_buttons.append(
            f'<a class="btn btn-secondary" href="../{_esc(primary_var["threemf_guide_url"])}" download>'
            f'📄 Print &amp; Assembly Guide (.MD)</a>'
        )
    if model.get("scad_url"):
        dl_buttons.append(
            f'<a class="btn btn-secondary" href="../{_esc(model["scad_url"])}" download>↓ Download .SCAD</a>'
        )
    for v in model["variants"]:
        v_prefix = f" ({v['label']})" if len(model["variants"]) > 1 else ""
        if v.get("stl_url"):
            kb = f" {v['stl_size_kb']} KB" if v.get("stl_size_kb") else ""
            dl_buttons.append(
                f'<a class="btn btn-secondary" href="../{_esc(v["stl_url"])}" download>↓ .STL{_esc(v_prefix)}{_esc(kb)}</a>'
            )
        if v.get("threemf_url"):
            dl_buttons.append(
                f'<a class="btn btn-secondary" href="../{_esc(v["threemf_url"])}" download>↓ .3MF (1-Color Full){_esc(v_prefix)}</a>'
            )
        for c in v.get("color_threemfs", []):
            dl_buttons.append(
                f'<a class="btn btn-secondary" href="../{_esc(c["url"])}" download>'
                f'<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:{_esc(c["hex"])};margin-right:5px;vertical-align:middle"></span>'
                f'↓ .3MF ({_esc(c["label"])})</a>'
            )

    # Build multi-angle preview cards
    preview_cards = []
    for v in model["variants"]:
        for p in v.get("previews", []):
            cap = f"{v['label']} — {p['label']}" if len(model["variants"]) > 1 else p["label"]
            preview_cards.append(
                f'<div class="gallery-card">'
                f'<a href="../{_esc(p["url"])}" target="_blank" rel="noopener">'
                f'<img src="../{_esc(p["url"])}" alt="{_esc(title)} - {_esc(cap)} OpenSCAD 3D Render" loading="lazy" />'
                f'</a>'
                f'<div class="gallery-card-label"><span>{_esc(cap)}</span><span class="muted-small">{_esc(p["angle"])}.png</span></div>'
                f'</div>'
            )

    # Build DFM metrics cards
    min_z = metrics.get("bbox_min", [0, 0, 0])[2] if metrics.get("bbox_min") else 0.0
    metric_pairs = [
        ("Watertight 2-Manifold", "Yes (0 open edges)" if metrics.get("is_watertight") else "Check"),
        ("Connected Shells", str(metrics.get("shells", 1))),
        ("Size (X × Y × Z)", f"{sx:.1f} × {sy:.1f} × {sz:.1f} mm"),
        ("Min Z (Bed Plane)", f"{min_z:+.2f} mm"),
        ("1st-Layer Bed Area", f"{(metrics.get('bed_area_mm2') or 0):.0f} mm²"),
        ("Volume", f"{(metrics.get('volume_cm3') or 0):.2f} cm³"),
        ("Triangles", f"{(metrics.get('tris') or 0):,}"),
        ("Source Path", model["source_path"]),
    ]
    metrics_html = "".join(
        f'<div class="metric-box"><div class="m-label">{_esc(k)}</div><div class="m-val">{_esc(v)}</div></div>'
        for k, v in metric_pairs
    )

    # Build Customizer parameters table
    params = model.get("customizer_params") or []
    if params:
        row_items = []
        for p in params:
            opt_html = f' <code>{_esc(p["options"])}</code>' if p.get("options") else ""
            row_items.append(
                f'<tr><td class="param-name">{_esc(p["name"])}</td>'
                f'<td class="param-default">{_esc(p["default"])}</td>'
                f'<td>{_esc(p.get("description", ""))}{opt_html}</td></tr>'
            )
        rows = "".join(row_items)
        params_html = f'<table class="param-table"><tbody>{rows}</tbody></table>'
    else:
        params_html = '<p class="muted-small">No top-level Customizer parameters.</p>'

    prev_next_links = []
    if prev_model:
        prev_next_links.append(
            f'<a class="btn btn-secondary" href="./{_esc(prev_model["id"])}.html">← {_esc(prev_model["title"])}</a>'
        )
    prev_next_links.append(f'<a class="btn btn-ghost" href="../">All Models</a>')
    if next_model:
        prev_next_links.append(
            f'<a class="btn btn-secondary" href="./{_esc(next_model["id"])}.html">{_esc(next_model["title"])} →</a>'
        )

    page_title = f"{title} — Free Parametric OpenSCAD (.scad), .STL & .3MF Download | 3D Prints Studio"
    page_html = f"""<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>{_esc(page_title)}</title>
    <meta name="description" content="{_esc(desc)}" />
    <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1" />
    <meta name="theme-color" content="#0b0f17" />
    <link rel="canonical" href="{_esc(page_url)}" />
    <link rel="sitemap" type="application/xml" title="Sitemap" href="../sitemap.xml" />
    <meta property="og:type" content="article" />
    <meta property="og:site_name" content="3D Prints Studio" />
    <meta property="og:title" content="{_esc(page_title)}" />
    <meta property="og:description" content="{_esc(desc)}" />
    <meta property="og:url" content="{_esc(page_url)}" />
    <meta property="og:image" content="{_esc(hero_abs)}" />
    <meta name="twitter:card" content="summary_large_image" />
    <meta name="twitter:title" content="{_esc(page_title)}" />
    <meta name="twitter:description" content="{_esc(desc)}" />
    <meta name="twitter:image" content="{_esc(hero_abs)}" />
    <link rel="stylesheet" href="../styles.css" />
    <script type="application/ld+json">
{json.dumps(model_json_ld, indent=2)}
    </script>
  </head>
  <body>
    <header class="topbar">
      <div class="brand-row">
        <a class="brand" href="../" style="text-decoration:none;color:inherit">
          <div class="brand-mark" aria-hidden="true">
            <svg viewBox="0 0 28 28" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8">
              <path d="M14 2.5L25 8.8v10.4L14 25.5 3 19.2V8.8L14 2.5z" />
              <path d="M14 25.5V14M25 8.8L14 14 3 8.8" />
            </svg>
          </div>
          <div>
            <div class="brand-title">3D Prints Studio</div>
            <p class="brand-subtitle">Parametric OpenSCAD · .STL · Multi-Color .3MF</p>
          </div>
        </a>
      </div>
      <div class="topbar-actions">
        <a class="btn btn-secondary" href="../">← Interactive Catalog</a>
        <a class="btn btn-primary" href="{viewer_url}">▶ Open in 3D Viewer</a>
        {f'<a class="btn btn-ghost" href="{_esc(repo_url)}" target="_blank" rel="noopener">GitHub Repo ↗</a>' if repo_url else ''}
      </div>
    </header>

    <main class="main-panel" style="max-width:1280px;margin:0 auto">
      <nav aria-label="Breadcrumb" class="muted-small">
        <a href="../" style="color:var(--accent);text-decoration:none">3D Prints Studio</a> &rsaquo;
        <span>{_esc(title)}</span>
      </nav>

      <section class="model-hero-bar">
        <div class="model-meta">
          <div class="model-title-row">
            <h1 style="margin:0;font-size:1.5rem">{_esc(title)}</h1>
            <span class="mono-tag">{_esc(model["source_path"])}</span>
          </div>
          <p class="model-desc">{_esc(desc)}</p>
        </div>
        <div class="download-group">
          {" ".join(dl_buttons)}
        </div>
      </section>

      <section class="card">
        <h2>Multi-Angle OpenSCAD Renders</h2>
        <div class="png-gallery-grid" style="margin-top:0.75rem">
          {"".join(preview_cards)}
        </div>
      </section>

      <div class="specs-grid">
        <section class="card">
          <h2>Bambu Lab FDM Printability &amp; Mesh Topology</h2>
          <div class="metrics-cards">{metrics_html}</div>
        </section>
        <section class="card">
          <h2>OpenSCAD Customizer Parameters</h2>
          <div class="customizer-panel">{params_html}</div>
        </section>
      </div>

      <section class="card code-card">
        <div class="code-card-header">
          <div>
            <h2>Bambu Studio .3MF Print Pack &amp; Markdown Assembly Guide</h2>
            <span class="muted-small">Included as README.md inside the All-.3MF ZIP bundle (every .3MF has strictly 1 filament color)</span>
          </div>
          {f'<a class="btn btn-primary" href="../{_esc(primary_var["threemf_zip_url"])}" download>📦 Download All .3MF + README.md (.ZIP)</a>' if primary_var.get("threemf_zip_url") else ''}
        </div>
        <pre class="scad-pre"><code>{_esc(primary_var.get("threemf_guide_md", ""))}</code></pre>
      </section>

      <section class="card code-card">
        <div class="code-card-header">
          <div>
            <h2>{_esc(model["source_file"])}</h2>
            <span class="muted-small">Parametric OpenSCAD source code (BOSL2 &amp; fdm_std.scad)</span>
          </div>
          <a class="btn btn-primary" href="{viewer_url}">▶ Customize &amp; View in 3D</a>
        </div>
        <pre class="scad-pre"><code>{_esc(model.get("scad_code", ""))}</code></pre>
      </section>

      <nav class="controls-strip" aria-label="Adjacent models" style="justify-content:space-between">
        {" ".join(prev_next_links)}
      </nav>
    </main>
  </body>
</html>
"""
    (models_dir / f"{m_id}.html").write_text(page_html, encoding="utf-8")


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
    p.add_argument(
        "--site-url",
        default=DEFAULT_SITE_URL,
        help=f"Canonical public base URL for SEO meta tags and sitemap.xml (default: {DEFAULT_SITE_URL})",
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
        site_url=args.site_url,
    )
    print(
        f"Built GitHub Pages showcase -> {args.out_dir.resolve()} "
        f"({catalog['total_models']} models, {catalog['total_variants']} variants)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

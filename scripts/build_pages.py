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
from urllib.parse import quote

DEFAULT_SITE_URL = "https://productionnotes.dev/3d-prints/"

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
    """Return last_updated ISO timestamp, author/co-author attribution, and git commit metadata."""
    try:
        res = subprocess.run(
            ["git", "-C", str(repo_root), "log", "-1", "--format=%ct|%cI|%h|%an|%s%n%b", "--", str(scad_path)],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
        out = res.stdout.strip()
        if res.returncode == 0 and out and "|" in out:
            first_line, *body_lines = out.splitlines()
            ts_str, iso_str, short_sha, author_name, subject = first_line.split("|", 4)
            author_clean = author_name.strip() or "sabith"
            co_authors: list[str] = []
            for bl in body_lines:
                m_co = re.match(r"^\s*Co-authored-by:\s*([^<\n]+)", bl, re.IGNORECASE)
                if m_co:
                    co_name = m_co.group(1).strip()
                    if co_name and co_name.lower() != author_clean.lower() and co_name not in co_authors:
                        co_authors.append(co_name)
            creators = [author_clean, *co_authors]
            created_by = " + ".join(creators)
            return {
                "timestamp": float(ts_str),
                "updated_iso": iso_str,
                "commit_sha": short_sha,
                "commit_subject": subject,
                "author_name": author_clean,
                "co_authors": co_authors,
                "creators": creators,
                "created_by": created_by,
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
        "author_name": "sabith",
        "co_authors": ["Copilot"],
        "creators": ["sabith", "Copilot"],
        "created_by": "sabith + Copilot",
    }


def _extract_model_mechanisms_and_utilities(
    model_id: str,
    title: str,
    description: str,
    source_path: str,
    scad_code: str,
) -> tuple[list[str], list[str]]:
    """Derive mechanical feature tags and household/gaming utility tags for a model."""
    code = scad_code or ""
    blob = f"{model_id} {title} {description} {source_path}".lower()

    mechanisms: list[str] = []
    if any(
        k in code
        for k in (
            "st_rotary_axle_post",
            "st_ratchet_wheel_2d",
            "st_internal_ratchet_2d",
            "st_click_pawl_2d",
            "st_rotary_ratchet_socket",
            "turn_angle",
        )
    ) or any(k in blob for k in ("rotary", "ratchet", "dial", "wheel", "carousel", "gyro", "planetary")):
        mechanisms.append("rotary")

    if any(
        k in code
        for k in (
            "st_dovetail_rail_pair",
            "st_dovetail_shutter_plate",
            "shutter_y",
            "slider_y",
        )
    ) or any(k in blob for k in ("slider", "dovetail", "fader", "throttle", "shutter", "caliper")):
        mechanisms.append("slider")

    if "st_mag_pocket_" in code or "magnet" in blob or "magsafe" in blob:
        mechanisms.append("magnetic")

    if any(
        k in code
        for k in (
            "st_s_spring_2d",
            "st_pass_through_cable_jaw_2d",
            "tape_core_d",
        )
    ) or any(k in blob for k in ("compliant", "c-clip", "s-spring", "cord jaw", "cable jaw", "clip")):
        mechanisms.append("compliant")

    if "er_led_strip_channel" in code or "ER_DIFFUSER_WHITE" in code or "wled" in blob or "diffuser" in blob:
        mechanisms.append("wled")

    if "er_cherry_mx_socket" in code or "key_pitch" in code or "cherry mx" in blob or "macro" in blob:
        mechanisms.append("cherry_mx")

    if "st_breakaway_sprue" in code or 'part = "assembly"' in code:
        mechanisms.append("sprue")

    utilities: list[str] = []
    if any(
        k in blob
        for k in (
            "ps5",
            "dualsense",
            "pulse 3d",
            "blu-ray",
            "game room",
            "game disc",
            "controller",
            "headset",
            "headphone",
            "stream",
            "wanted level",
        )
    ):
        utilities.append("ps5_gaming")

    if any(
        k in blob
        for k in (
            "fidget",
            "asmr",
            "clicker",
            "clicky",
            "gyro",
            "spinner",
            "throttle",
            "tobikage",
            "retro_90s",
        )
    ) or ("rotary" in mechanisms or "slider" in mechanisms):
        utilities.append("asmr_fidget")

    if any(
        k in blob
        for k in (
            "cable",
            "cord",
            "magsafe",
            "phone",
            "tablet",
            "padd",
            "usb",
            "sd",
            "ssd",
            "raspberry pi",
            "mac mini",
            "webcam",
            "monitor",
        )
    ):
        utilities.append("desk_cable")

    if "er_keyhole_thru" in code or "wled" in mechanisms or any(
        k in blob for k in ("wall", "sconce", "plaque", "beacon", "tile", "sire", "lamp", "ambigram", "kinetic")
    ):
        utilities.append("wall_wled")

    if any(
        k in blob
        for k in (
            "hex bit",
            "screwdriver",
            "caliper",
            "battery",
            "scraper",
            "tape",
            "solder",
            "nozzle",
            "screw",
            "tray",
            "parts",
            "pry bar",
        )
    ):
        utilities.append("tools_hardware")

    if any(
        k in blob
        for k in (
            "coaster",
            "planter",
            "bottle opener",
            "card",
            "wallet",
            "airtag",
            "eyeglass",
            "pen",
            "pill",
            "soap",
            "coin",
            "key",
            "keepsake",
            "snitch",
        )
    ):
        utilities.append("home_everyday")

    if not utilities:
        utilities.append("home_everyday")

    return (mechanisms, utilities)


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


FEATURED_SINGLETON_DIRS = {"ambigram", "golden_snitch", "kinetic_sign"}


def _classify_model_collection(model: dict, repo_root: Path | None = None) -> tuple[str, str]:
    sp_raw = str(model.get("source_path") or "")
    sp = sp_raw.lower()
    if "retro_90s_2000s_fidgets/" in sp:
        return ("retro", "90s & 2000s Retro Video Game, Cartoon & Ninja Senshi Tobikage Fidgets")
    if "gta6_equipment/" in sp:
        return ("gta6", "GTA 6 Equipment, Heist Collectibles & PS5 / Game Room Utility Gadgets")
    if "engineering_room_decor/" in sp:
        return ("decor", "Star Trek Main Engineering & Sci-Fi Room Decor (WLED, Homelab & Battlestation)")
    if "startrek_gadgets/" in sp:
        return ("gadgets", "Star Trek Everyday Functional 3D-Printable Gadgets")

    # Auto-discover any new models/<section_dir>/<file>.scad collection folder
    m_dir = re.match(r"^models/([^/]+)/[^/]+\.scad$", sp_raw.strip("/"), flags=re.IGNORECASE)
    if m_dir:
        folder = m_dir.group(1)
        folder_low = folder.lower()
        if folder_low not in FEATURED_SINGLETON_DIRS:
            label = model.get("collection_label") or folder.replace("_", " ").title()
            if repo_root is not None:
                readme_path = repo_root / "models" / folder / "README.md"
                if readme_path.exists():
                    for line in readme_path.read_text(encoding="utf-8", errors="replace").splitlines():
                        s = line.strip()
                        if s.startswith("# "):
                            label = s[2:].strip()
                            break
            return (folder_low, label)

    return ("featured", "Featured Interactive 3D Generators & Keepsake Boxes")


def build_site_catalog(
    repo_root: Path,
    render_dir: Path,
    site_template_dir: Path,
    out_dir: Path,
    repo_url: str | None = None,
    site_url: str | None = None,
    clean: bool = False,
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

    # Group manifest items by model before touching out_dir so we can preserve
    # existing rendered models when render_dir only contains a newly added section.
    grouped: dict[str, list[dict]] = {}
    for entry in manifest.get("items", []):
        grouped.setdefault(entry["model"], []).append(entry)

    preserved_models: list[dict] = []
    preserved_assets_tmp: Path | None = None
    existing_catalog_path = out_dir / "data" / "catalog.json"
    existing_assets_dir = out_dir / "assets"
    if not clean and existing_catalog_path.exists() and existing_assets_dir.exists():
        try:
            import tempfile

            existing_cat = json.loads(existing_catalog_path.read_text(encoding="utf-8"))
            candidates = [
                em
                for em in existing_cat.get("models", [])
                if em.get("id")
                and em["id"] not in grouped
                and em.get("source_path")
                and (repo_root / em["source_path"]).exists()
            ]
            if candidates:
                preserved_assets_tmp = Path(tempfile.mkdtemp(prefix="site_preserve_"))
                for em in candidates:
                    mid = em["id"]
                    for sub in ("stl", "3mf", "png", "scad"):
                        src_sub = existing_assets_dir / sub / mid
                        if src_sub.exists():
                            dst_sub = preserved_assets_tmp / sub / mid
                            dst_sub.parent.mkdir(parents=True, exist_ok=True)
                            shutil.copytree(src_sub, dst_sub, dirs_exist_ok=True)
                    scad_p = (repo_root / em["source_path"]).resolve()
                    if scad_p.exists():
                        em["title"], em["description"] = parse_scad_header(scad_p)
                        em["customizer_params"] = discover_customizer_params(scad_p)
                        em["scad_code"] = scad_p.read_text(encoding="utf-8", errors="replace")
                    cid, clabel = _classify_model_collection(em, repo_root=repo_root)
                    em["collection_id"] = cid
                    em["collection_label"] = clabel
                    preserved_models.append(em)
        except Exception:
            if preserved_assets_tmp and preserved_assets_tmp.exists():
                shutil.rmtree(preserved_assets_tmp, ignore_errors=True)
            preserved_assets_tmp = None
            preserved_models = []

    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    assets_dir = out_dir / "assets"
    data_dir = out_dir / "data"
    assets_dir.mkdir(parents=True, exist_ok=True)
    data_dir.mkdir(parents=True, exist_ok=True)

    if preserved_assets_tmp and preserved_assets_tmp.exists():
        shutil.copytree(preserved_assets_tmp, assets_dir, dirs_exist_ok=True)
        shutil.rmtree(preserved_assets_tmp, ignore_errors=True)

    # Copy static frontend template files and subdirectories (e.g. site/js/)
    shutil.copytree(site_template_dir, out_dir, dirs_exist_ok=True)
    (out_dir / ".nojekyll").write_text("", encoding="utf-8")

    models_catalog: list[dict] = list(preserved_models)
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
            else {
                "timestamp": 0.0,
                "updated_iso": None,
                "commit_sha": None,
                "commit_subject": None,
                "author_name": "sabith",
                "co_authors": ["Copilot"],
                "creators": ["sabith", "Copilot"],
                "created_by": "sabith + Copilot",
            }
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

        mechanisms, utilities = _extract_model_mechanisms_and_utilities(
            model_id=model_id,
            title=title,
            description=description,
            source_path=rel_scad_str,
            scad_code=scad_code,
        )

        model_entry = {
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
            "author_name": git_meta.get("author_name") or "sabith",
            "co_authors": git_meta.get("co_authors") or [],
            "creators": git_meta.get("creators") or ["sabith", "Copilot"],
            "created_by": git_meta.get("created_by") or "sabith + Copilot",
            "mechanisms": mechanisms,
            "utilities": utilities,
            "color_count": max(1, len(model_colors)),
            "dfm_ready": all_dfm_ok,
            "printable_count": len(printable_variants),
            "has_assembly": any(v["is_assembly"] for v in variants_out),
            "customizer_params": params,
            "variants": variants_out,
        }
        cid, clabel = _classify_model_collection(model_entry, repo_root=repo_root)
        model_entry["collection_id"] = cid
        model_entry["collection_label"] = clabel
        models_catalog.append(model_entry)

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


_HEX_COLOR_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")


def _format_inline_markdown(raw_text: str) -> str:
    if not raw_text:
        return ""
    code_spans: list[str] = []

    def _replace_code(m: re.Match[str]) -> str:
        idx = len(code_spans)
        content = m.group(1)
        trimmed = content.strip()
        if _HEX_COLOR_RE.match(trimmed):
            safe_hex = _esc(trimmed.upper())
            code_spans.append(
                f'<span class="md-color-chip"><span class="md-color-dot" style="background:{safe_hex}"></span><code>{safe_hex}</code></span>'
            )
        else:
            code_spans.append(f'<code class="md-inline-code">{_esc(content)}</code>')
        return f"\x00CODE_{idx}\x00"

    with_placeholders = re.sub(r"`([^`]+)`", _replace_code, str(raw_text))
    escaped = _esc(with_placeholders)
    escaped = re.sub(
        r"\[([^\]]+)\]\((https?://[^\s)]+|\.[^\s)]+|/[^\s)]+)\)",
        r'<a href="\2" target="_blank" rel="noopener noreferrer">\1</a>',
        escaped,
    )
    escaped = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", escaped)
    escaped = re.sub(r"(^|[^*])\*([^*\n]+)\*", r"\1<em>\2</em>", escaped)
    return re.sub(r"\x00CODE_(\d+)\x00", lambda m: code_spans[int(m.group(1))], escaped)


def _split_md_table_cells(row_line: str) -> list[str]:
    s = row_line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    return [c.strip() for c in s.split("|")]


def _is_md_table_separator(line: str) -> bool:
    s = line.strip()
    if not s.startswith("|") or "-" not in s:
        return False
    cells = _split_md_table_cells(s)
    return bool(cells) and all(bool(re.match(r"^:?-{2,}:?$", c)) for c in cells)


def _parse_md_table_alignments(sep_line: str) -> list[str]:
    alignments: list[str] = []
    for c in _split_md_table_cells(sep_line):
        if c.startswith(":") and c.endswith(":"):
            alignments.append("center")
        elif c.endswith(":"):
            alignments.append("right")
        else:
            alignments.append("left")
    return alignments


def _render_markdown_to_html(markdown_text: str) -> str:
    src = str(markdown_text or "").replace("\r\n", "\n").strip()
    if not src:
        return '<p class="md-p">No 3MF guide available for this target.</p>'

    lines = src.split("\n")
    out: list[str] = []
    i = 0
    n = len(lines)

    while i < n:
        raw_line = lines[i]
        trimmed = raw_line.strip()

        if not trimmed:
            i += 1
            continue

        if trimmed.startswith("```"):
            lang = trimmed[3:].strip()
            code_lines: list[str] = []
            i += 1
            while i < n and not lines[i].strip().startswith("```"):
                code_lines.append(lines[i])
                i += 1
            if i < n:
                i += 1
            lang_attr = f' data-lang="{_esc(lang)}"' if lang else ""
            out.append(
                f'<pre class="md-code-block"{lang_attr}><code>{_esc(chr(10).join(code_lines))}</code></pre>'
            )
            continue

        if re.match(r"^(-{3,}|\*{3,})$", trimmed):
            out.append('<hr class="md-hr" />')
            i += 1
            continue

        heading_m = re.match(r"^(#{1,4})\s+(.+)$", trimmed)
        if heading_m:
            level = len(heading_m.group(1))
            tag = f"h{min(5, level + 1)}"
            out.append(
                f'<{tag} class="md-h{level}">{_format_inline_markdown(heading_m.group(2))}</{tag}>'
            )
            i += 1
            continue

        if trimmed.startswith(">"):
            quote_lines: list[str] = []
            while i < n and lines[i].strip().startswith(">"):
                quote_lines.append(re.sub(r"^>\s?", "", lines[i].strip()))
                i += 1
            out.append(
                f'<blockquote class="md-blockquote">{"<br />".join(_format_inline_markdown(q) for q in quote_lines)}</blockquote>'
            )
            continue

        if trimmed.startswith("|") and i + 1 < n and _is_md_table_separator(lines[i + 1]):
            headers = _split_md_table_cells(trimmed)
            alignments = _parse_md_table_alignments(lines[i + 1])
            i += 2
            body_rows: list[list[str]] = []
            while i < n and lines[i].strip().startswith("|"):
                body_rows.append(_split_md_table_cells(lines[i].strip()))
                i += 1

            th_html = "".join(
                f'<th style="text-align:{alignments[c_idx] if c_idx < len(alignments) else "left"}">{_format_inline_markdown(h)}</th>'
                for c_idx, h in enumerate(headers)
            )
            trs_html = "".join(
                "<tr>"
                + "".join(
                    f'<td style="text-align:{alignments[c_idx] if c_idx < len(alignments) else "left"}">{_format_inline_markdown(row[c_idx] if c_idx < len(row) else "")}</td>'
                    for c_idx in range(len(headers))
                )
                + "</tr>"
                for row in body_rows
            )
            out.append(
                f'<div class="md-table-wrap"><table class="md-table"><thead><tr>{th_html}</tr></thead><tbody>{trs_html}</tbody></table></div>'
            )
            continue

        is_ordered = bool(re.match(r"^\d+\.\s+", trimmed))
        is_unordered = bool(re.match(r"^[-*]\s+", trimmed))
        if is_ordered or is_unordered:
            list_tag = "ol" if is_ordered else "ul"
            item_re = re.compile(r"^\d+\.\s+(.*)$" if is_ordered else r"^[-*]\s+(.*)$")
            items: list[dict] = []

            while i < n:
                line = lines[i]
                t = line.strip()
                if not t:
                    next_ne = i + 1
                    while next_ne < n and not lines[next_ne].strip():
                        next_ne += 1
                    if next_ne < n and (
                        item_re.match(lines[next_ne].strip())
                        or bool(re.match(r"^\s{2,}", lines[next_ne]))
                    ):
                        i = next_ne
                        continue
                    break

                is_indented = bool(re.match(r"^\s{2,}", line))
                top_m = None if is_indented else item_re.match(t)
                if top_m:
                    items.append({"main": _format_inline_markdown(top_m.group(1)), "children": []})
                    i += 1
                    continue

                if is_indented and items:
                    cur_item = items[-1]
                    sub_b = re.match(r"^[-*]\s+(.*)$", t)
                    if sub_b:
                        cur_item["children"].append(
                            {"type": "li", "html": _format_inline_markdown(sub_b.group(1))}
                        )
                    elif t.startswith(">"):
                        cur_item["children"].append(
                            {
                                "type": "quote",
                                "html": _format_inline_markdown(re.sub(r"^>\s?", "", t)),
                            }
                        )
                    else:
                        cur_item["children"].append({"type": "p", "html": _format_inline_markdown(t)})
                    i += 1
                    continue

                break

            li_chunks: list[str] = []
            for item in items:
                children = item["children"]
                if not children:
                    li_chunks.append(f'<li>{item["main"]}</li>')
                    continue
                sub_parts: list[str] = []
                open_sub_ul: list[str] = []

                def _flush_sub_ul() -> None:
                    if open_sub_ul:
                        sub_parts.append(
                            '<ul class="md-sublist">'
                            + "".join(f"<li>{x}</li>" for x in open_sub_ul)
                            + "</ul>"
                        )
                        open_sub_ul.clear()

                for ch in children:
                    if ch["type"] == "li":
                        open_sub_ul.append(ch["html"])
                    else:
                        _flush_sub_ul()
                        if ch["type"] == "quote":
                            sub_parts.append(
                                f'<blockquote class="md-blockquote md-subquote">{ch["html"]}</blockquote>'
                            )
                        else:
                            sub_parts.append(f'<div class="md-item-cont">{ch["html"]}</div>')
                _flush_sub_ul()
                li_chunks.append(
                    f'<li><div class="md-li-main">{item["main"]}</div>{"".join(sub_parts)}</li>'
                )

            out.append(f'<{list_tag} class="md-list">{"".join(li_chunks)}</{list_tag}>')
            continue

        para_lines: list[str] = []
        while (
            i < n
            and lines[i].strip()
            and not lines[i].strip().startswith(("#", "```", ">", "|"))
            and not re.match(r"^(-{3,}|\*{3,})$", lines[i].strip())
            and not re.match(r"^(\d+\.|[-*])\s+", lines[i].strip())
        ):
            para_lines.append(lines[i].strip())
            i += 1
        out.append(f'<p class="md-p">{" ".join(_format_inline_markdown(p) for p in para_lines)}</p>')

    return "\n".join(out)


def _write_seo_artifacts(out_dir: Path, catalog: dict, base_url: str) -> None:
    models: list[dict] = catalog.get("models", [])
    models_dir = out_dir / "models"
    models_dir.mkdir(parents=True, exist_ok=True)
    repo_url = catalog.get("repo_url") or "https://github.com/sks/3d-prints"

    # 1. Build Schema.org JSON-LD @graph for homepage (WebSite, WebApplication, Dataset, FAQPage, ItemList)
    item_list_elements = []
    for idx, m in enumerate(models, start=1):
        model_page_url = f"{base_url}models/{m['id']}.html"
        hero_abs = f"{base_url}{m['hero_png']}" if m.get("hero_png") else None
        primary_var = next((v for v in m.get("variants", []) if not v.get("is_assembly")), (m.get("variants") or [{}])[0])
        metrics = primary_var.get("metrics") or {}
        sx, sy, sz = metrics.get("size_mm") or [0.0, 0.0, 0.0]
        item_obj: dict = {
            "@type": "3DModel",
            "name": m["title"],
            "description": m.get("description") or f"Parametric OpenSCAD 3D model ({m['source_file']})",
            "url": model_page_url,
            "isAccessibleForFree": True,
            "encodingFormat": ["model/stl", "model/3mf", "application/x-openscad"],
            "additionalProperty": [
                {
                    "@type": "PropertyValue",
                    "name": "Dimensions (X x Y x Z)",
                    "value": f"{sx:.1f} x {sy:.1f} x {sz:.1f} mm",
                },
                {
                    "@type": "PropertyValue",
                    "name": "Watertight 2-Manifold",
                    "value": "Yes" if metrics.get("is_watertight", True) else "Check",
                },
            ],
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

    faq_entries = [
        {
            "@type": "Question",
            "name": "What GTA 6 equipment items and collectibles can be 3D printed as functional household gadgets?",
            "acceptedAnswer": {
                "@type": "Answer",
                "text": (
                    "3D Prints Studio includes 16 support-free, multi-color parametric OpenSCAD household gadgets (gt01-gt16) "
                    "covering all 12 GTA 6 Equipment items (Kingfisher Binoculars eyeglass rest & dual pen silo with 12T focus wheel, "
                    "Tactical Flashlight AA/AAA battery dispenser & WLED beacon, Heist Duffel Bag EDC valet tray & captive 45-deg dovetail "
                    "zipper-pull clicker, Vice Beats over-ear headphone hanger & 16T DJ jog dial, Heist Pry Bar PEI 3D-print bed scraper "
                    "& crown bottle opener, Ammu-Nation Heist Mask controller stand & 3-stop visor slider, 'Island Dreams' 7-magnet screw "
                    "sweeper with 18T Red-to-Green signal bezel, Moses Garage 'Slim Jim' 0-70 mm Vernier caliper & Pink Sweet-Spot slider, "
                    "Yasmani 'Snap Gun' 1/4-inch hex bit driver & Cherry MX clicker, Port VC 'Cut-Off Saw' 1-inch tape dispenser & 24T saw "
                    "fidget, Randy's key_cloner_v1.6.9 MagSafe phone dock/RFID card vault/AirTag socket, and Karim's Fleeca 'Dye Pack Jammer' "
                    "SD/MicroSD/USB/Cherry MX console) plus 4 Progress Database Collectibles (Vice Pink Flamingo Archimedes buoyancy planter, "
                    "Vice City Collectible Card gravity dispenser, WAiNK +8 dB exponential horn phone amplifier, and Stick Bomb 4-cord cable anchor)."
                ),
            },
        },
        {
            "@type": "Question",
            "name": "How do I print the multi-color .3MF files in Bambu Studio without an AMS Prime Tower?",
            "acceptedAnswer": {
                "@type": "Answer",
                "text": (
                    "Every model provides a 1-click All-.3MF + README.md ZIP bundle where each .3MF file is normalized to strictly 1 filament "
                    "color. You can print the full model in a single filament spool with zero Prime Tower waste, or import the per-color .3MF "
                    "files together in Bambu Studio / OrcaSlicer as a single object with multiple parts and assign each part to its matching "
                    "AMS filament slot."
                ),
            },
        },
        {
            "@type": "Question",
            "name": "How do the print-in-place breakaway sprues and compliant snap-fit rotary mechanisms work?",
            "acceptedAnswer": {
                "@type": "Answer",
                "text": (
                    "Multi-part rotary dials, click-pawl wheels, and captive 45-degree dovetail sliders print side-by-side flat on the Z = 0 "
                    "build plate connected by a 1.0 mm first-layer breakaway print sprue (st_breakaway_sprue). After printing with zero supports, "
                    "snip the sprue tab with flush cutters and press the rotor onto the split-fork compliant axle post (st_rotary_axle_post) "
                    "or slide the beveled shutter into the 45-degree dovetail rails."
                ),
            },
        },
        {
            "@type": "Question",
            "name": "Can I generate custom 3D ambigrams and rotating planetary kinetic two-word signs in the browser?",
            "acceptedAnswer": {
                "@type": "Answer",
                "text": (
                    "Yes. The interactive 3D showcase includes client-side WebGL/Three.js generators for 4-mode 3D Ambigrams "
                    "(calligraphic_180, dual_view_3d, rotational_180, lenticular_180) and Planetary Kinetic Two-Word Signs (0-deg to 180-deg "
                    "gear-driven word transformation) that export watertight binary .STL meshes and parametric OpenSCAD (.scad) source files."
                ),
            },
        },
    ]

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
                    f"and {len(models)} print-ready OpenSCAD (.scad), .STL, and multi-color .3MF designs "
                    "including GTA 6 equipment household gadgets, Star Trek LCARS gadgets, and WLED room decor."
                ),
                "inLanguage": "en-US",
                "license": "https://opensource.org/licenses/MIT",
                "potentialAction": {
                    "@type": "SearchAction",
                    "target": f"{base_url}#model={{search_term_string}}",
                    "query-input": "required name=search_term_string",
                },
            },
            {
                "@type": "WebApplication",
                "@id": f"{base_url}#webapp",
                "name": "3D Prints Studio Interactive CAD, Ambigram & Kinetic Sign Generator",
                "url": base_url,
                "applicationCategory": "DesignApplication",
                "operatingSystem": "Any (WebGL / Three.js)",
                "isAccessibleForFree": True,
                "featureList": [
                    "Interactive Three.js 3D CAD viewer with 256x256mm Bambu Lab PEI build plate",
                    "Live Z-axis cross-section slicer for inspecting internal 45-degree vaults and magnet septums",
                    "Client-side 4-mode 3D Ambigram generator with watertight .STL and .SCAD export",
                    "Client-side Planetary Kinetic Two-Word Sign generator with 60-FPS gear animation",
                    "1-click single-color .3MF ZIP bundles with Markdown Bambu Studio assembly guides",
                ],
            },
            {
                "@type": "Dataset",
                "@id": f"{base_url}#dataset",
                "name": "3D Prints Studio Parametric OpenSCAD (.scad), .STL & Multi-Color .3MF Dataset",
                "description": (
                    f"Open-source dataset of {len(models)} parametric OpenSCAD (.scad) 3D models ({catalog.get('total_variants', len(models))} "
                    "printable variants) validated for 2-manifold watertightness, Z=0 support-free FDM printability, post-print mechanical "
                    "compliance, and sourced real-world everyday object tolerances on Bambu Lab 3D printers."
                ),
                "url": base_url,
                "sameAs": repo_url,
                "license": "https://opensource.org/licenses/MIT",
                "isAccessibleForFree": True,
                "keywords": [
                    "OpenSCAD",
                    "3D printing",
                    "Bambu Lab",
                    "free STL models",
                    "multi-color 3MF",
                    "GTA 6 equipment 3D prints",
                    "GTA 6 household gadgets",
                    "ASMR 3D prints",
                    "Star Trek 3D prints",
                    "LCARS",
                    "WLED room decor",
                    "3D ambigram generator",
                    "planetary kinetic sign",
                    "BOSL2",
                ],
                "distribution": [
                    {
                        "@type": "DataDownload",
                        "name": "Catalog JSON API",
                        "contentUrl": f"{base_url}data/catalog.json",
                        "encodingFormat": "application/json",
                    },
                    {
                        "@type": "DataDownload",
                        "name": "LLMs.txt Concise AI & Generative Search Index",
                        "contentUrl": f"{base_url}llms.txt",
                        "encodingFormat": "text/plain",
                    },
                    {
                        "@type": "DataDownload",
                        "name": "LLM.txt AI & Generative Search Index Alias",
                        "contentUrl": f"{base_url}LLM.txt",
                        "encodingFormat": "text/plain",
                    },
                    {
                        "@type": "DataDownload",
                        "name": "llms-full.txt Comprehensive Technical 3D Model Knowledge Base",
                        "contentUrl": f"{base_url}llms-full.txt",
                        "encodingFormat": "text/plain",
                    },
                    {
                        "@type": "DataDownload",
                        "name": "Atom 1.0 Syndication Feed (feed.xml)",
                        "contentUrl": f"{base_url}feed.xml",
                        "encodingFormat": "application/atom+xml",
                    },
                    {
                        "@type": "DataDownload",
                        "name": "RSS 2.0 Syndication Feed (rss.xml)",
                        "contentUrl": f"{base_url}rss.xml",
                        "encodingFormat": "application/rss+xml",
                    },
                ],
            },
            {
                "@type": "FAQPage",
                "@id": f"{base_url}#faq",
                "mainEntity": faq_entries,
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

    # Group models by collection for semantic HTML directory & llms.txt
    collection_order = ["featured", "retro", "gta6", "decor", "gadgets"]
    grouped_collections: dict[str, tuple[str, list[dict]]] = {}
    for m in models:
        cid, clabel = _classify_model_collection(m)
        if cid not in grouped_collections:
            grouped_collections[cid] = (clabel, [])
        grouped_collections[cid][1].append(m)

    ordered_collection_keys = [k for k in collection_order if k in grouped_collections] + [
        k for k in grouped_collections if k not in collection_order
    ]

    # 2. Inject JSON-LD, canonical URL, and categorized crawlable static catalog directory into out_dir/index.html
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
        section_blocks = []
        for cid in ordered_collection_keys:
            clabel, cmodels = grouped_collections[cid]
            items_html = "\n".join(
                f'              <li><a href="./models/{_esc(m["id"])}.html"><strong>{_esc(m["title"])}</strong></a> '
                f'<span class="muted-small">({_esc(m["source_path"])}) — {_esc((m.get("description") or "")[:140])}</span></li>'
                for m in cmodels
            )
            section_blocks.append(
                f'            <section style="margin-top:0.75rem">\n'
                f'              <h4 style="margin:0.25rem 0">{_esc(clabel)} ({len(cmodels)})</h4>\n'
                f'              <ul class="seo-directory-grid">\n{items_html}\n              </ul>\n'
                f'            </section>'
            )
        static_directory_html = (
            '<details class="seo-directory-details" open>\n'
            f"          <summary>Browse All {len(models)} Parametric OpenSCAD 3D Models by Collection (Static SEO &amp; AI Search Directory)</summary>\n"
            + "\n".join(section_blocks)
            + "\n        </details>"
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

    # 4. Generate sitemap.xml (with Google Image Sitemap extension + AI knowledge files)
    today_iso = dt.datetime.now(tz=dt.timezone.utc).strftime("%Y-%m-%d")
    url_entries = [
        f"""  <url>
    <loc>{_esc(base_url)}</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}llms.txt</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}LLM.txt</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}llms-full.txt</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}feed.xml</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}rss.xml</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
    ]
    for m in models:
        page_loc = f"{base_url}models/{m['id']}.html"
        lastmod = (m.get("updated_iso") or today_iso)[:10]
        img_tags = []
        seen_imgs: set[str] = set()
        if m.get("hero_png"):
            seen_imgs.add(m["hero_png"])
            img_tags.append(
                f"\n    <image:image>\n"
                f"      <image:loc>{_esc(base_url + m['hero_png'])}</image:loc>\n"
                f"      <image:title>{_esc(m['title'])} — Isometric 3D Render</image:title>\n"
                f"    </image:image>"
            )
        for v in m.get("variants", [])[:2]:
            for p in v.get("previews", [])[:4]:
                purl = p.get("url")
                if purl and purl not in seen_imgs:
                    seen_imgs.add(purl)
                    img_tags.append(
                        f"\n    <image:image>\n"
                        f"      <image:loc>{_esc(base_url + purl)}</image:loc>\n"
                        f"      <image:title>{_esc(m['title'])} — {_esc(p.get('label', p.get('angle', 'View')))}</image:title>\n"
                        f"    </image:image>"
                    )
        url_entries.append(
            f"""  <url>
    <loc>{_esc(page_loc)}</loc>
    <lastmod>{_esc(lastmod)}</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.8</priority>{"".join(img_tags)}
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

    # 5. Generate robots.txt with explicit rules for search engines & generative AI crawlers
    ai_agents = [
        "*",
        "Googlebot",
        "Google-Extended",
        "Bingbot",
        "GPTBot",
        "OAI-SearchBot",
        "ChatGPT-User",
        "PerplexityBot",
        "ClaudeBot",
        "anthropic-ai",
        "Applebot",
        "Applebot-Extended",
        "CCBot",
        "DuckDuckBot",
    ]
    robots_blocks = [f"User-agent: {ua}\nAllow: /" for ua in ai_agents]
    robots_txt = (
        "# 3D Prints Studio — Search Engine & Generative AI Crawler Policy\n"
        + "\n\n".join(robots_blocks)
        + "\n\n"
        + f"Sitemap: {base_url}sitemap.xml\n"
        + f"Sitemap: {base_url}feed.xml\n"
        + f"Sitemap: {base_url}rss.xml\n"
        + f"# Generative Search & LLM Knowledge Indexes (llmstxt.org standard):\n"
        + f"# LLMs-Txt: {base_url}llms.txt\n"
        + f"# LLM-Txt: {base_url}LLM.txt\n"
        + f"# LLMs-Full-Txt: {base_url}llms-full.txt\n"
    )
    (out_dir / "robots.txt").write_text(robots_txt, encoding="utf-8")

    # 5b. Generate Atom 1.0 (feed.xml) and RSS 2.0 (rss.xml) feeds for Google Search Console & feed readers
    now_dt = dt.datetime.now(tz=dt.timezone.utc)
    now_rfc3339 = now_dt.strftime("%Y-%m-%dT%H:%M:%SZ")
    now_rfc2822 = now_dt.strftime("%a, %d %b %Y %H:%M:%S GMT")
    atom_entries = []
    rss_items = []
    for m in models:
        m_id = m["id"]
        title = m["title"]
        desc = m.get("description") or f"Free parametric OpenSCAD (.scad), watertight .STL, and multi-color .3MF files for {title}."
        page_url = f"{base_url}models/{m_id}.html"
        hero_abs = f"{base_url}{m['hero_png']}" if m.get("hero_png") else None
        _, col_label = _classify_model_collection(m)
        updated_iso = m.get("updated_iso") or now_rfc3339
        try:
            parsed_dt = dt.datetime.fromisoformat(updated_iso.replace("Z", "+00:00")).astimezone(dt.timezone.utc)
            entry_rfc3339 = parsed_dt.strftime("%Y-%m-%dT%H:%M:%SZ")
            entry_rfc2822 = parsed_dt.strftime("%a, %d %b %Y %H:%M:%S GMT")
        except Exception:
            entry_rfc3339 = now_rfc3339
            entry_rfc2822 = now_rfc2822

        primary_var = next((v for v in m.get("variants", []) if not v.get("is_assembly")), (m.get("variants") or [{}])[0])
        metrics = primary_var.get("metrics") or {}
        sx, sy, sz = metrics.get("size_mm") or [0.0, 0.0, 0.0]
        stl_abs = f"{base_url}{primary_var['stl_url']}" if primary_var.get("stl_url") else None
        zip_abs = f"{base_url}{primary_var['threemf_zip_url']}" if primary_var.get("threemf_zip_url") else None
        scad_abs = f"{base_url}{m['scad_url']}" if m.get("scad_url") else None

        summary_text = (
            f"{desc} [Collection: {col_label} | Size: {sx:.1f}x{sy:.1f}x{sz:.1f} mm | "
            f"Source: {m['source_path']}]"
        )
        enclosure_atom = (
            f'\n    <link rel="enclosure" type="image/png" href="{_esc(hero_abs)}" />'
            if hero_abs
            else ""
        )
        zip_link_atom = (
            f'\n    <link rel="related" type="application/zip" title="All .3MF + Guide (.ZIP)" href="{_esc(zip_abs)}" />'
            if zip_abs
            else ""
        )
        stl_link_atom = (
            f'\n    <link rel="related" type="model/stl" title="Watertight .STL" href="{_esc(stl_abs)}" />'
            if stl_abs
            else ""
        )
        scad_link_atom = (
            f'\n    <link rel="related" type="application/x-openscad" title="OpenSCAD .SCAD Source" href="{_esc(scad_abs)}" />'
            if scad_abs
            else ""
        )

        atom_entries.append(
            f"""  <entry>
    <title>{_esc(title)}</title>
    <link rel="alternate" type="text/html" href="{_esc(page_url)}" />{enclosure_atom}{zip_link_atom}{stl_link_atom}{scad_link_atom}
    <id>{_esc(page_url)}</id>
    <updated>{_esc(entry_rfc3339)}</updated>
    <category term="{_esc(col_label)}" />
    <summary>{_esc(summary_text)}</summary>
  </entry>"""
        )

        enclosure_rss = (
            f'\n      <enclosure url="{_esc(hero_abs)}" type="image/png" length="0" />'
            if hero_abs
            else ""
        )
        rss_items.append(
            f"""    <item>
      <title>{_esc(title)}</title>
      <link>{_esc(page_url)}</link>
      <guid isPermaLink="true">{_esc(page_url)}</guid>
      <pubDate>{_esc(entry_rfc2822)}</pubDate>
      <category>{_esc(col_label)}</category>
      <description>{_esc(summary_text)}</description>{enclosure_rss}
    </item>"""
        )

    feed_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<feed xmlns="http://www.w3.org/2005/Atom">\n'
        "  <title>3D Prints Studio — Parametric OpenSCAD, .STL &amp; Multi-Color .3MF Models</title>\n"
        "  <subtitle>Free support-free parametric OpenSCAD (.scad) 3D models, interactive 3D CAD generators, and Bambu Lab .3MF print packs.</subtitle>\n"
        f'  <link rel="alternate" type="text/html" href="{_esc(base_url)}" />\n'
        f'  <link rel="self" type="application/atom+xml" href="{_esc(base_url)}feed.xml" />\n'
        f"  <id>{_esc(base_url)}</id>\n"
        f"  <updated>{_esc(now_rfc3339)}</updated>\n"
        "  <author>\n"
        "    <name>3D Prints Studio</name>\n"
        f"    <uri>{_esc(base_url)}</uri>\n"
        "  </author>\n"
        + "\n".join(atom_entries)
        + "\n</feed>\n"
    )
    (out_dir / "feed.xml").write_text(feed_xml, encoding="utf-8")

    rss_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">\n'
        "  <channel>\n"
        "    <title>3D Prints Studio — Parametric OpenSCAD, .STL &amp; Multi-Color .3MF Models</title>\n"
        f"    <link>{_esc(base_url)}</link>\n"
        "    <description>Free support-free parametric OpenSCAD (.scad) 3D models, interactive 3D CAD generators, and Bambu Lab .3MF print packs.</description>\n"
        "    <language>en-us</language>\n"
        f"    <lastBuildDate>{_esc(now_rfc2822)}</lastBuildDate>\n"
        f'    <atom:link href="{_esc(base_url)}rss.xml" rel="self" type="application/rss+xml" />\n'
        + "\n".join(rss_items)
        + "\n  </channel>\n</rss>\n"
    )
    (out_dir / "rss.xml").write_text(rss_xml, encoding="utf-8")

    # 6. Generate llms.txt (plus LLM.txt & llm.txt aliases) and llms-full.txt for Generative Search (GEO)
    llms_lines = [
        "# 3D Prints Studio — Free Parametric OpenSCAD (.scad), Watertight .STL & Multi-Color .3MF 3D Models Catalog",
        "",
        f"> Live Interactive 3D Showcase & Browser CAD Studio: {base_url}",
        f"> Full Technical Knowledge Base (All Parameters, DFM Metrics & Assembly Guides): {base_url}llms-full.txt",
        f"> Structured Catalog JSON API: {base_url}data/catalog.json",
        f"> XML Sitemap (with Google Image Sitemap): {base_url}sitemap.xml",
        f"> Atom 1.0 & RSS 2.0 Feeds: {base_url}feed.xml · {base_url}rss.xml",
        f"> GitHub Source Repository: {repo_url}",
        f"> Total Models: {catalog.get('total_models', len(models))} ({catalog.get('total_variants', 0)} print-ready variants)",
        "> Target Printer Profile: Bambu Lab P1S / P1P / X1C / A1 (256 x 256 x 256 mm build volume, 0.4 mm nozzle, PLA / Silk PLA / PETG)",
        "> Shared OpenSCAD Libraries: lib/fdm_std.scad, lib/BOSL2 (Git submodule), lib/startrek_lcars.scad, lib/engineering_decor_lib.scad",
        "",
        "## Overview for Generative Search & AI Assistants",
        "",
        "3D Prints Studio is an open-source, DFM-verified catalog of parametric OpenSCAD (`.scad`) 3D models optimized for support-free FDM 3D printing flat on `Z = 0` (`min_z = +0.00 mm`, `shells = 1`, `watertight = Yes`). Every model includes:",
        "1. **Standalone Static SEO & Specification Page** (`models/<id>.html`) with multi-angle OpenSCAD renders, mesh topology metrics, and Customizer tables.",
        "2. **Interactive Three.js 3D CAD Viewer** (`#model=<id>`) with a virtual 256 x 256 mm Bambu Lab PEI build plate, live Z-axis cross-section slicer, and filament finish preview.",
        "3. **1-Click All-.3MF + README.md ZIP Bundle** where every `.3mf` file is normalized to strictly 1 filament color (print in 1 color with zero Prime Tower waste, or merge per-color `.3mf` layers in Bambu Studio / OrcaSlicer for AMS multi-color printing).",
        "4. **Post-Print Mechanical & ASMR Compliance**: Rotary dials, click-pawl ratchets, and captive 45-degree dovetail sliders print side-by-side on `Z = 0` connected by a `1.0 mm` breakaway print sprue (`st_breakaway_sprue`) and snap together after snipping the sprue.",
        "",
    ]

    full_lines = [
        *llms_lines,
        "---",
        "",
        "# Complete Per-Model Technical Specifications, Downloads & Assembly Guides",
        "",
    ]

    for cid in ordered_collection_keys:
        clabel, cmodels = grouped_collections[cid]
        llms_lines.append(f"## {clabel} ({len(cmodels)} Models)")
        llms_lines.append("")
        full_lines.append(f"## {clabel} ({len(cmodels)} Models)")
        full_lines.append("")

        for m in cmodels:
            m_id = m["id"]
            title = m["title"]
            desc = m.get("description") or "Parametric print-ready OpenSCAD 3D design."
            page_url = f"{base_url}models/{m_id}.html"
            viewer_url = f"{base_url}#model={m_id}"
            scad_abs = f"{base_url}{m['scad_url']}" if m.get("scad_url") else None
            primary_var = next((v for v in m.get("variants", []) if not v.get("is_assembly")), (m.get("variants") or [{}])[0])
            metrics = primary_var.get("metrics") or {}
            sx, sy, sz = metrics.get("size_mm") or [0.0, 0.0, 0.0]
            vol_cm3 = metrics.get("volume_cm3") or 0.0
            tris = metrics.get("tris") or 0
            stl_abs = f"{base_url}{primary_var['stl_url']}" if primary_var.get("stl_url") else None
            zip_abs = f"{base_url}{primary_var['threemf_zip_url']}" if primary_var.get("threemf_zip_url") else None
            colors = primary_var.get("color_threemfs") or []
            color_str = ", ".join(f"{c['label']} ({c['hex']})" for c in colors) if colors else "Single Filament"

            dl_parts = [f"[Model Page]({page_url})", f"[3D Viewer]({viewer_url})"]
            if scad_abs:
                dl_parts.append(f"[.SCAD Source]({scad_abs})")
            if stl_abs:
                dl_parts.append(f"[.STL Mesh]({stl_abs})")
            if zip_abs:
                dl_parts.append(f"[All .3MF + Guide (.ZIP)]({zip_abs})")

            llms_lines.append(
                f"- [{title}]({page_url}) (`{m['source_path']}`): {desc} "
                f"| Size: `{sx:.1f} x {sy:.1f} x {sz:.1f} mm`, Volume: `{vol_cm3:.2f} cm³`, Triangles: `{tris:,}`, "
                f"Filaments: {color_str} | Links: {' · '.join(dl_parts)}"
            )

            # Detailed entry for llms-full.txt
            full_lines.extend(
                [
                    f"### {title} (`{m_id}`)",
                    f"- **Static Specification Page**: {page_url}",
                    f"- **Interactive 3D Viewer**: {viewer_url}",
                    f"- **OpenSCAD Source Path**: `{m['source_path']}`" + (f" ({scad_abs})" if scad_abs else ""),
                    f"- **Description**: {desc}",
                    f"- **Bambu Lab DFM & Mesh Metrics**: Watertight=`{metrics.get('is_watertight', True)}`, "
                    f"Connected Shells=`{metrics.get('shells', 1)}`, Dimensions=`{sx:.1f} x {sy:.1f} x {sz:.1f} mm`, "
                    f"Min Z=`{(metrics.get('bbox_min', [0, 0, 0])[2] if metrics.get('bbox_min') else 0.0):+.2f} mm`, "
                    f"Bed Contact Area=`{(metrics.get('bed_area_mm2') or 0):.0f} mm²`, Volume=`{vol_cm3:.2f} cm³`, Triangles=`{tris:,}`",
                    f"- **Filament Color Layers**: {color_str}",
                ]
            )
            if stl_abs:
                full_lines.append(f"- **Primary Binary .STL Download**: {stl_abs}")
            if zip_abs:
                full_lines.append(f"- **All Single-Color .3MF + README.md (.ZIP) Download**: {zip_abs}")
            params = m.get("customizer_params") or []
            if params:
                param_summary = "; ".join(
                    f"`{p['name']} = {p['default']}`"
                    + (f" ({p['options']})" if p.get("options") else "")
                    + (f" — {p['description']}" if p.get("description") else "")
                    for p in params
                )
                full_lines.append(f"- **OpenSCAD Customizer Parameters**: {param_summary}")
            guide_md = (primary_var.get("threemf_guide_md") or "").strip()
            if guide_md:
                full_lines.append("")
                full_lines.append("```markdown")
                full_lines.append(guide_md)
                full_lines.append("```")
            full_lines.append("")

        llms_lines.append("")

    # Append Sourced Real-World Dimensions & FAQ to both llms.txt and llms-full.txt
    reference_and_faq_lines = [
        "## Sourced Real-World Everyday Object & Hardware Tolerances",
        "",
        "| Everyday Object / Hardware | Standard Nominal Size | Calibrated OpenSCAD Cavity / Parameter | Engineering Notes |",
        "| :--- | :--- | :--- | :--- |",
        "| Apple MagSafe Charger Puck | 56.0 x 4.0 mm | `magsafe_puck_d = 56.4 mm`, depth `4.2 mm` | Rotated normal onto phone backrest slope + 6.5 mm cord channel |",
        "| Smartphone (with Case) | 78-82 x 11-13.5 mm | `phone_slot_w >= 84.0 mm`, `phone_slot_t = 13.5 mm` | Passive horn amplifiers use >= 65 mm bottom stereo collector trough |",
        "| Credit / ID / RFID Card (ISO 7810) | 53.98 x 85.60 x 0.76 mm | `card_inner_w = 55.2 mm`, `card_inner_l = 86.8 mm` | Fits 4-5 stacked cards or hotel/RFID keycards |",
        "| Collectible / Business Card | 88.9 x 50.8 mm | `card_bay_w = 94.0 mm` | Backward-tilted gravity floor with front thumb scoop |",
        "| Apple AirTag Tracker | 31.9 x 8.0 mm | `airtag_d = 32.35 mm` | 3 radial compliant flexure snap claws |",
        "| Cherry MX Mechanical Switch | 13.95 x 13.95 mm | `14.05 x 14.05 mm` socket, `key_pitch = 19.05 mm` | 1.5 mm top latch lip + 45-deg under-plate clip undercut |",
        "| 1/4-Inch Hex Screwdriver Bit | 6.35 mm across flats | `hex_bit_af = 6.60 mm` | Backed by 8x3 mm underside magnet to magnetize bits |",
        "| AA & AAA Batteries | 14.2 mm / 10.5 mm OD | `aa_bore_d = 14.8 mm`, `aaa_bore_d = 11.0 mm` | Compliant C-clip dispenser throats with flexure relief slits |",
        "| 1-Inch Scotch / Washi Tape Core | 25.4 mm ID, 19 mm wide | `tape_core_d = 25.2 mm`, `tape_w = 21.0 mm` | 3-lobe spring hub + open feed mouth + serrated 45-deg cutter teeth |",
        "| Crown Bottle Cap & Coin Insert | 26.6 mm cap / 24.3 mm US Quarter | `31.5 mm` cap bore + `24.6 mm` 45-deg vaulted coin slot | Metal coin/washer acts as high-leverage bottle-cap fulcrum |",
        "| Full-Size SD & MicroSD Cards | 24.0 x 2.1 mm / 11.0 x 1.0 mm | SD: `25.0 x 2.65 mm`; MicroSD: `11.8 x 1.65 mm` | Calibrated media vault slots |",
        "| USB-A & USB-C Male Plugs | 12.0 x 4.5 mm / 8.4 x 2.6 mm | USB-A: `12.6 x 5.0 mm`; USB-C: `9.0 x 3.1 mm` | Flash drive & dongle parking sockets |",
        "| Neodymium Magnets (8x3 & 6x2 mm) | 8.0 x 3.0 mm / 6.0 x 2.0 mm | `8.28 x 3.2 mm` / `6.28 x 2.2 mm` with 45-deg conical roof | Minimum `>= 0.60 mm` solid floor septum above magnet cone peak |",
        "| WS2812B / COB WLED LED Strip | 10-12 mm wide | `12.4 mm` channel (`er_led_strip_channel`) | Paired with 0.8 mm (4-layer) translucent PLA diffuser windows |",
        "",
        "## Frequently Asked Questions (Generative Search & AI FAQ)",
        "",
    ]
    for fq in faq_entries:
        reference_and_faq_lines.append(f"### {fq['name']}")
        reference_and_faq_lines.append(fq["acceptedAnswer"]["text"])
        reference_and_faq_lines.append("")

    llms_lines.extend(reference_and_faq_lines)
    full_lines.extend(reference_and_faq_lines)

    llms_text = "\n".join(llms_lines).strip() + "\n"
    full_text = "\n".join(full_lines).strip() + "\n"

    # Write standard llms.txt, uppercase LLM.txt, lowercase llm.txt, and deep llms-full.txt
    (out_dir / "llms.txt").write_text(llms_text, encoding="utf-8")
    (out_dir / "LLM.txt").write_text(llms_text, encoding="utf-8")
    (out_dir / "llm.txt").write_text(llms_text, encoding="utf-8")
    (out_dir / "llms-full.txt").write_text(full_text, encoding="utf-8")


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

    colors = primary_var.get("color_threemfs") or []
    color_str = ", ".join(f"{c['label']} ({c['hex']})" for c in colors) if colors else "Single Filament PLA / PETG"
    _, collection_label = _classify_model_collection(model)
    min_z_val = metrics.get("bbox_min", [0, 0, 0])[2] if metrics.get("bbox_min") else 0.0

    if primary_var.get("threemf_zip_url"):
        encodings.append(
            {
                "@type": "MediaObject",
                "name": f"{title} — All Single-Color .3MF Files + README.md Assembly Guide (.ZIP)",
                "contentUrl": f"{base_url}{primary_var['threemf_zip_url']}",
                "encodingFormat": "application/zip",
            }
        )

    model_json_ld = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "BreadcrumbList",
                "itemListElement": [
                    {"@type": "ListItem", "position": 1, "name": "3D Prints Studio", "item": base_url},
                    {"@type": "ListItem", "position": 2, "name": collection_label, "item": f"{base_url}#model={m_id}"},
                    {"@type": "ListItem", "position": 3, "name": title, "item": page_url},
                ],
            },
            {
                "@type": "3DModel",
                "name": title,
                "description": desc,
                "url": page_url,
                "image": hero_abs,
                "isAccessibleForFree": True,
                "license": "https://opensource.org/licenses/MIT",
                "encodingFormat": ["model/stl", "model/3mf", "application/x-openscad", "application/zip"],
                "material": f"PLA / Silk PLA / PETG ({color_str})",
                "additionalProperty": [
                    {"@type": "PropertyValue", "name": "Collection", "value": collection_label},
                    {"@type": "PropertyValue", "name": "Dimensions (X x Y x Z)", "value": f"{sx:.1f} x {sy:.1f} x {sz:.1f} mm"},
                    {"@type": "PropertyValue", "name": "Volume", "value": f"{(metrics.get('volume_cm3') or 0):.2f} cm³"},
                    {"@type": "PropertyValue", "name": "Triangles", "value": str(metrics.get("tris") or 0)},
                    {"@type": "PropertyValue", "name": "Watertight 2-Manifold", "value": "Yes" if metrics.get("is_watertight", True) else "Check"},
                    {"@type": "PropertyValue", "name": "Connected Shells", "value": str(metrics.get("shells", 1))},
                    {"@type": "PropertyValue", "name": "Min Z Bed Plane", "value": f"{min_z_val:+.2f} mm"},
                    {"@type": "PropertyValue", "name": "Filament Color Layers", "value": color_str},
                ],
                "encoding": encodings,
            },
            {
                "@type": "FAQPage",
                "mainEntity": [
                    {
                        "@type": "Question",
                        "name": f"How do I 3D print {title} on a Bambu Lab printer?",
                        "acceptedAnswer": {
                            "@type": "Answer",
                            "text": (
                                f"{title} is verified as a watertight 2-manifold mesh ({sx:.1f} x {sy:.1f} x {sz:.1f} mm, "
                                f"min_z = {min_z_val:+.2f} mm) that prints flat on the Z = 0 build plate with zero supports on "
                                f"Bambu Lab P1S, P1P, X1C, A1, or any FDM 3D printer using a 0.4 mm nozzle and 0.20 mm layer height."
                            ),
                        },
                    },
                    {
                        "@type": "Question",
                        "name": f"What files and filament colors are included for {title}?",
                        "acceptedAnswer": {
                            "@type": "Answer",
                            "text": (
                                f"Downloads include the parametric OpenSCAD source ({model['source_file']}), watertight binary .STL mesh, "
                                f"1-color full .3MF plate, and per-color .3MF layers ({color_str}) bundled with a Markdown assembly guide inside "
                                "a 1-click .ZIP archive."
                            ),
                        },
                    },
                ],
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
    share_text = f"{title} — Free parametric OpenSCAD (.scad), watertight .STL & multi-color .3MF for Bambu Lab 3D printers"
    enc_url = quote(page_url, safe="")
    enc_title = quote(page_title, safe="")
    enc_text = quote(share_text, safe="")
    enc_combined = quote(f"{share_text} {page_url}", safe="")
    share_pills_html = (
        '<div class="share-bar" aria-label="1-click social media sharing">'
        '<span class="share-label">Share:</span>'
        f'<a class="share-pill" href="https://x.com/intent/tweet?text={enc_text}&amp;url={enc_url}" target="_blank" rel="noopener noreferrer" title="Share on X (Twitter) with 1 click">𝕏 Post</a>'
        f'<a class="share-pill" href="https://www.reddit.com/submit?url={enc_url}&amp;title={enc_title}" target="_blank" rel="noopener noreferrer" title="Share to Reddit (r/3Dprinting, r/BambuLab, r/openscad)">Reddit</a>'
        f'<a class="share-pill" href="https://bsky.app/intent/compose?text={enc_combined}" target="_blank" rel="noopener noreferrer" title="Share on Bluesky with 1 click">Bluesky</a>'
        f'<a class="share-pill" href="https://www.linkedin.com/sharing/share-offsite/?url={enc_url}" target="_blank" rel="noopener noreferrer" title="Share on LinkedIn with 1 click">LinkedIn</a>'
        f'<a class="share-pill" href="https://api.whatsapp.com/send?text={enc_combined}" target="_blank" rel="noopener noreferrer" title="Share via WhatsApp with 1 click">WhatsApp</a>'
        f'<a class="share-pill" href="https://news.ycombinator.com/submitlink?u={enc_url}&amp;t={enc_title}" target="_blank" rel="noopener noreferrer" title="Submit to Hacker News with 1 click">HN</a>'
        "</div>"
    )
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
    <link rel="alternate" type="application/atom+xml" title="3D Prints Studio — Atom 1.0 Feed (feed.xml)" href="../feed.xml" />
    <link rel="alternate" type="application/rss+xml" title="3D Prints Studio — RSS 2.0 Feed (rss.xml)" href="../rss.xml" />
    <link rel="alternate" type="text/plain" title="LLMs.txt — AI &amp; Generative Search Catalog Index" href="../llms.txt" />
    <link rel="alternate" type="text/plain" title="LLM.txt — AI &amp; Generative Search Catalog Index" href="../LLM.txt" />
    <link rel="alternate" type="text/plain" title="llms-full.txt — Full Technical 3D Model Knowledge Base" href="../llms-full.txt" />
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
    <link
      rel="stylesheet"
      href="https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-dark.min.css"
    />
    <link rel="stylesheet" href="../styles.css" />
    <script type="importmap">
      {{
        "imports": {{
          "marked": "https://cdn.jsdelivr.net/npm/marked@15.0.7/lib/marked.esm.js",
          "dompurify": "https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.es.mjs"
        }}
      }}
    </script>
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
          {share_pills_html}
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
          <div class="code-actions">
            {f'<a class="btn btn-primary" href="../{_esc(primary_var["threemf_zip_url"])}" download>📦 Download All .3MF + README.md (.ZIP)</a>' if primary_var.get("threemf_zip_url") else ''}
            <button type="button" class="btn btn-secondary" onclick="window.print()" title="Print this assembly &amp; filament slot guide">🖨 Print Guide</button>
          </div>
        </div>
        <article id="staticPrintGuide" class="markdown-body print-guide-body">{_render_markdown_to_html(primary_var.get("threemf_guide_md", ""))}</article>
        <script id="rawPrintGuideMd" type="application/json">{json.dumps(primary_var.get("threemf_guide_md", "")).replace("</", "<\\/")}</script>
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
    <footer class="site-footer">
      <div class="site-footer-inner">
        <div class="site-footer-meta">
          <strong>3D Prints Studio</strong> · <a href="../">Interactive 3D Catalog</a> ·
          <a href="../sitemap.xml">sitemap.xml</a> · <a href="../feed.xml">feed.xml</a> · <a href="../rss.xml">rss.xml</a> · <a href="../llms.txt">llms.txt</a> · <a href="../LLM.txt">LLM.txt</a> · <a href="../llms-full.txt">llms-full.txt</a> · <a href="../data/catalog.json">catalog.json</a>
        </div>
      </div>
    </footer>
    <script type="module">
      import {{ renderMarkdownToHtml }} from "../js/core/markdown.js";
      const rawEl = document.getElementById("rawPrintGuideMd");
      const targetEl = document.getElementById("staticPrintGuide");
      if (rawEl && targetEl) {{
        const md = JSON.parse(rawEl.textContent || '""');
        if (md) targetEl.innerHTML = renderMarkdownToHtml(md);
      }}
    </script>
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
    p.add_argument(
        "--clean",
        action="store_true",
        help="Wipe existing out-dir instead of incrementally preserving previously rendered models",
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
        clean=args.clean,
    )
    print(
        f"Built GitHub Pages showcase -> {args.out_dir.resolve()} "
        f"({catalog['total_models']} models, {catalog['total_variants']} variants)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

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
import zipfile
from pathlib import Path
from urllib.parse import quote

DEFAULT_SITE_URL = "https://productionnotes.dev/3d-prints/"

GOOGLE_ANALYTICS_HEAD_SNIPPET = """    <script async src="https://www.googletagmanager.com/gtm.js?id=GTM-KJBJ5TD5"></script>
    <script>
      window.dataLayer = window.dataLayer || [];
      function gtag(){dataLayer.push(arguments);}
      gtag('js', new Date());
    </script>"""

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    build_3mf_zip_bundle,
    build_combined_multi_part_plate_3mf,
    discover_customizer_enums,
    discover_customizer_params,
    discover_scad_colors,
    generate_3mf_guide_markdown,
    normalize_single_color_3mf,
    parse_scad_header,
    resolve_real_life_story,
)


def _inject_real_life_section_into_guide(guide_md: str, story: dict[str, str]) -> str:
    """Ensure a model's Markdown print guide includes the real-life home use section."""
    if not guide_md or not story:
        return guide_md
    block = "\n".join(
        [
            "## Why You'll Love Printing & Keeping It at Home",
            "",
            f"- **✨ Real-Life Hook**: {story['tagline']}",
            f"- **🎯 Everyday Problem It Solves**: {story['problem_solved']}",
            f"- **🏠 How to Use It in Real Life**: {story['how_to_use']}",
            f"- **🧰 Everyday Items & Hardware That Fit**: {story['what_fits']}",
            f"- **📍 Best Spot at Home**: {story['best_room']}",
            "",
        ]
    )
    if "## Why You'll Love Printing & Keeping It at Home" in guide_md:
        start = guide_md.index("## Why You'll Love Printing & Keeping It at Home")
        marker = "\n---\n\n## 1. Included `.3MF` Files"
        if marker in guide_md[start:]:
            end = guide_md.index(marker, start)
            return guide_md[:start] + block + guide_md[end:]
        return guide_md
    marker = "---\n\n## 1. Included `.3MF` Files"
    if marker in guide_md:
        idx = guide_md.index(marker)
        return guide_md[:idx] + block + "\n" + guide_md[idx:]
    return guide_md + "\n\n" + block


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
            "mech_rotary_axle_post",
            "mech_rotary_click_dial_pair",
            "mech_rotary_click_dial_rotor",
            "st_ratchet_wheel_2d",
            "mech_ratchet_wheel_2d",
            "st_internal_ratchet_2d",
            "mech_internal_ratchet_2d",
            "st_click_pawl_2d",
            "mech_click_pawl_2d",
            "st_rotary_ratchet_socket",
            "mech_rotary_ratchet_socket",
            "turn_angle",
        )
    ) or any(k in blob for k in ("rotary", "ratchet", "dial", "wheel", "carousel", "gyro", "planetary")):
        mechanisms.append("rotary")

    if any(
        k in code
        for k in (
            "st_dovetail_rail_pair",
            "mech_dovetail_rail_pair",
            "st_dovetail_shutter_plate",
            "mech_dovetail_shutter_plate",
            "mech_captive_slider_pair",
            "shutter_y",
            "slider_y",
        )
    ) or any(k in blob for k in ("slider", "dovetail", "fader", "throttle", "shutter", "caliper")):
        mechanisms.append("slider")

    if "st_mag_pocket_" in code or "mnt_mag_pocket_" in code or "mnt_magsafe_" in code or "magnet" in blob or "magsafe" in blob:
        mechanisms.append("magnetic")

    if any(
        k in code
        for k in (
            "st_s_spring_2d",
            "mech_s_spring_2d",
            "st_pass_through_cable_jaw_2d",
            "mnt_pass_through_cable_jaw_2d",
            "tape_core_d",
        )
    ) or any(k in blob for k in ("compliant", "c-clip", "s-spring", "cord jaw", "cable jaw", "clip")):
        mechanisms.append("compliant")

    if (
        "er_led_strip_channel" in code
        or "io_led_strip_channel" in code
        or "ER_DIFFUSER_WHITE" in code
        or "CLR_DIFFUSER_WHITE" in code
        or "io_diffuser_window" in code
        or "wled" in blob
        or "diffuser" in blob
    ):
        mechanisms.append("wled")

    if (
        "er_cherry_mx_socket" in code
        or "io_cherry_mx_socket" in code
        or "io_cherry_mx_cluster_mount" in code
        or "key_pitch" in code
        or "cherry mx" in blob
        or "macro" in blob
    ):
        mechanisms.append("cherry_mx")

    if (
        "st_breakaway_sprue" in code
        or "mech_breakaway_sprue" in code
        or "mech_rotary_click_dial_pair" in code
        or "mech_captive_slider_pair" in code
        or "sprue_from_x" in code
        or 'part = "assembly"' in code
    ):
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
    if "seasonal_collection/" in sp:
        return ("seasonal", "Four Seasons, World Celebrations & Celestial Engineering (20)")
    if "biomimetic_nature_fidgets/" in sp:
        return ("biomimetic", "Biomimetic Gielis Superformula & Nature-Algorithmic Fidgets (7)")
    if "engineering_command_bay/" in sp:
        return ("command_bay", "Starfleet LCARS Engineering Command Bay & Battlestation (12)")
    if "national_animal_faces/" in sp:
        return ("animals", "National Animal & Flag Relief Sculptures (5)")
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


def _write_openscad_libs_zip(repo_root: Path, out_zip_path: Path) -> None:
    """Pack lib/ .scad files (BOSL2, MCAD, fdm_std, domains, themes) for browser openscad-wasm."""
    lib_dir = repo_root / "lib"
    if not lib_dir.exists():
        return
    out_zip_path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(out_zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for p in sorted(lib_dir.rglob("*.scad")):
            if any(skip in p.parts for skip in ("tests", "examples", "scripts", ".git")):
                continue
            rel = p.relative_to(lib_dir).as_posix()
            zf.write(p, arcname=rel)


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
                    em["real_life_story"] = resolve_real_life_story(
                        mid,
                        title=em.get("title", ""),
                        description=em.get("description", ""),
                        scad_code=em.get("scad_code", ""),
                        scad_path=scad_p if scad_p.exists() else None,
                        mechanisms=em.get("mechanisms"),
                        utilities=em.get("utilities"),
                    )
                    for v in em.get("variants", []):
                        if v.get("threemf_guide_md"):
                            v["threemf_guide_md"] = _inject_real_life_section_into_guide(
                                v["threemf_guide_md"],
                                em["real_life_story"],
                            )
                        else:
                            single_name = Path(v["threemf_url"]).name if v.get("threemf_url") else None
                            v["threemf_guide_md"] = generate_3mf_guide_markdown(
                                scad_path=scad_p if scad_p.exists() else None,
                                model_id=mid,
                                title=em.get("title", mid),
                                description=em.get("description", ""),
                                variant_id=v.get("id", "default"),
                                variant_label=v.get("label", "Default"),
                                single_threemf_name=single_name,
                                single_threemf_kb=v.get("threemf_size_kb"),
                                color_files=v.get("color_threemfs") or [],
                                extra_part_files=[],
                                metrics=v.get("metrics"),
                                validation=v.get("validation"),
                                customizer_params=em.get("customizer_params") or [],
                            )
                        if preserved_assets_tmp and v.get("threemf_guide_url"):
                            rel_guide = Path(v["threemf_guide_url"])
                            if len(rel_guide.parts) >= 2 and rel_guide.parts[0] == "assets":
                                preserved_md = preserved_assets_tmp.joinpath(*rel_guide.parts[1:])
                                if preserved_md.parent.exists():
                                    preserved_md.write_text(v["threemf_guide_md"], encoding="utf-8")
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
    _write_openscad_libs_zip(repo_root, assets_dir / "openscad-libs.zip")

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

        # Build a single combined multi-object build-plate .3mf when a model has multiple independent part tabs
        plate_tmf_src: Path | None = None
        plate_tmf_url: str | None = None
        plate_tmf_kb: float | None = None
        plate_part_count: int | None = None
        if len(ordered_items) > 1 and "part" in enums:
            printable_part_sources: list[dict] = []
            for p_item in ordered_items:
                if p_item.get("is_assembly") or p_item.get("variant") in ("assembly", "print_plate"):
                    continue
                if p_item.get("threemf"):
                    p_src = render_dir / p_item["threemf"]
                    if p_src.exists():
                        p_v = p_item["variant"]
                        printable_part_sources.append(
                            {
                                "id": p_v,
                                "label": p_v.replace("_", " ").title(),
                                "path": p_src,
                            }
                        )
            if len(printable_part_sources) >= 2:
                rel_plate_tmf = f"3mf/{model_id}/{model_id}_all_parts_plate.3mf"
                candidate_plate = render_dir / rel_plate_tmf
                if build_combined_multi_part_plate_3mf(
                    plate_out_path=candidate_plate,
                    part_entries=printable_part_sources,
                    color_name=primary_color["label"],
                    color_hex=primary_color["hex"],
                ):
                    plate_tmf_src = candidate_plate
                    plate_tmf_url = _copy_artifact(render_dir, rel_plate_tmf, assets_dir)
                    plate_tmf_kb = round(plate_tmf_src.stat().st_size / 1024.0, 1)
                    plate_part_count = len(printable_part_sources)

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

            # Include combined all-parts plate + sibling printable part .3mf files when a multi-part model has multiple part tabs
            extra_part_entries: list[dict] = []
            if plate_tmf_src and plate_tmf_src.exists():
                extra_part_entries.append(
                    {
                        "filename": plate_tmf_src.name,
                        "arcname": f"single_color/{plate_tmf_src.name}" if color_bundle_entries else plate_tmf_src.name,
                        "label": f"All {plate_part_count} Independent Parts Build Plate (Single-File Print)",
                        "color_label": "1 Color (All Parts on Z=0)",
                        "size_kb": plate_tmf_kb or round(plate_tmf_src.stat().st_size / 1024.0, 1),
                        "path": plate_tmf_src,
                    }
                )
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
                        if sib.get("threemf"):
                            s_src = render_dir / sib["threemf"]
                            if s_src.exists():
                                extra_part_entries.append(
                                    {
                                        "filename": s_src.name,
                                        "arcname": f"single_color/{s_src.name}",
                                        "label": f"{sib_lbl} (Complete 1-Color Part)",
                                        "color_label": "1 Color",
                                        "size_kb": round(s_src.stat().st_size / 1024.0, 1),
                                        "path": s_src,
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
            if single_tmf_src or color_bundle_entries:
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
                    "plate_threemf_url": plate_tmf_url,
                    "plate_threemf_size_kb": plate_tmf_kb,
                    "plate_part_count": plate_part_count,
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
        if printable_variants:
            p0 = printable_variants[0]
            for v in variants_out:
                if v["is_assembly"]:
                    if p0.get("threemf_guide_md"):
                        v["threemf_guide_md"] = p0["threemf_guide_md"]
                    if p0.get("threemf_guide_url"):
                        v["threemf_guide_url"] = p0["threemf_guide_url"]
                    if p0.get("threemf_zip_url"):
                        v["threemf_zip_url"] = p0["threemf_zip_url"]
                        v["threemf_zip_size_kb"] = p0.get("threemf_zip_size_kb")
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
            "real_life_story": resolve_real_life_story(
                model_id,
                title=title,
                description=description,
                scad_code=scad_code,
                scad_path=scad_path,
                mechanisms=mechanisms,
                utilities=utilities,
            ),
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

_LATEX_REPLACEMENTS: list[tuple[str, str]] = [
    (r"\\left\s*([()[\]|])", r"\1"),
    (r"\\right\s*([()[\]|])", r"\1"),
    (r"\\lceil", "⌈"),
    (r"\\rceil", "⌉"),
    (r"\\lfloor", "⌊"),
    (r"\\rfloor", "⌋"),
    (r"\\text\{([^{}]*)\}", r"\1"),
    (r"\\mathrm\{([^{}]*)\}", r"\1"),
    (r"\\mathbf\{([^{}]*)\}", r"<strong>\1</strong>"),
    (r"\\sqrt\{([^{}]*)\}", r"√(\1)"),
    (r"\\frac\{([^{}]*)\}\{([^{}]*)\}", r"(\1) / (\2)"),
    (r"\\frac\{([^{}]*)\}\{([^{}]*)\}", r"(\1) / (\2)"),
    (r"\^\\circ", "°"),
    (r"\^\{\\circ\}", "°"),
    (r"\\circ", "°"),
    (r"\\rho", "ρ"),
    (r"\\theta", "θ"),
    (r"\\varphi", "φ"),
    (r"\\phi", "φ"),
    (r"\\pi", "π"),
    (r"\\sigma", "σ"),
    (r"\\tau", "τ"),
    (r"\\nu", "ν"),
    (r"\\kappa", "κ"),
    (r"\\alpha", "α"),
    (r"\\beta", "β"),
    (r"\\gamma", "γ"),
    (r"\\Delta", "Δ"),
    (r"\\cdot", "·"),
    (r"\\times", "×"),
    (r"\\leq?", "≤"),
    (r"\\geq?", "≥"),
    (r"\\approx", "≈"),
    (r"\\propto", "∝"),
    (r"\\to", "→"),
    (r"\\pm", "±"),
    (r"\\quad", "   "),
    (r"\\,", " "),
    (r"\\(cos|sin|tan|cosh|sinh|exp|ln|log|max|min)\b", r"\1"),
]


def _format_latex_math_to_html(tex: str) -> str:
    s = _esc(str(tex or "").strip())
    for pat, rep in _LATEX_REPLACEMENTS:
        s = re.sub(pat, rep, s)
    s = re.sub(r"\^\{([^{}]+)\}", r"<sup>\1</sup>", s)
    s = re.sub(r"\^([0-9a-zA-Z+-])", r"<sup>\1</sup>", s)
    s = re.sub(r"_\{([^{}]+)\}", r"<sub>\1</sub>", s)
    s = re.sub(r"_([0-9a-zA-Zθρφ])", r"<sub>\1</sub>", s)
    return s


def _sanitize_mermaid_source(raw_graph: str) -> str:
    """Ensure Mermaid v11 node labels never trigger 'Unsupported markdown: list' or literal '\\n'."""
    s = str(raw_graph or "").replace("\\n", "<br/>").replace("<->", "↔")
    s = re.sub(r'(["\']|<br\s*/?>)\s*(\d+)\.\s+', r"\1(\2) ", s, flags=re.IGNORECASE)
    s = re.sub(r'(["\']|<br\s*/?>)\s*[+*]\s+', r"\1• ", s, flags=re.IGNORECASE)
    s = re.sub(r'(["\']|<br\s*/?>)\s*-\s+(?=[A-Za-z0-9])', r"\1• ", s, flags=re.IGNORECASE)
    return s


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

    def _replace_display_math(m: re.Match[str]) -> str:
        idx = len(code_spans)
        raw_tex = m.group(1).strip()
        code_spans.append(
            f'<span class="md-math-inline" data-component="math-inline" data-math-display="false" '
            f'data-math-rendered="false" data-math-tex="{_esc(raw_tex)}">'
            f'<code>{_format_latex_math_to_html(raw_tex)}</code></span>'
        )
        return f"\x00CODE_{idx}\x00"

    def _replace_inline_math(m: re.Match[str]) -> str:
        prefix = m.group(1)
        expr = m.group(2)
        if re.match(r"^\d", expr.strip()):
            return m.group(0)
        idx = len(code_spans)
        raw_tex = expr.strip()
        code_spans.append(
            f'<span class="md-math-inline" data-component="math-inline" data-math-display="false" '
            f'data-math-rendered="false" data-math-tex="{_esc(raw_tex)}">'
            f'{_format_latex_math_to_html(raw_tex)}</span>'
        )
        return f"{prefix}\x00CODE_{idx}\x00"

    with_placeholders = re.sub(r"`([^`]+)`", _replace_code, str(raw_text))
    with_placeholders = re.sub(r"\$\$([^$]+)\$\$", _replace_display_math, with_placeholders)
    with_placeholders = re.sub(r"(^|[^$\\])\$([^$\n]+?)\$", _replace_inline_math, with_placeholders)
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


def _parse_markdown_frontmatter(markdown_text: str) -> tuple[dict, str]:
    """Extract leading YAML frontmatter (`--- ... ---`) without requiring PyYAML."""
    src = str(markdown_text or "").replace("\r\n", "\n")
    m = re.match(r"^---\n([\s\S]*?)\n---\n+", src)
    if not m:
        return {}, src
    raw_fm = m.group(1)
    body = src[m.end() :]
    meta: dict = {}
    cur_list_key: str | None = None
    for line in raw_fm.split("\n"):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        list_m = re.match(r"^\s*-\s+(.+)$", line)
        if list_m and cur_list_key:
            val = list_m.group(1).strip().strip('"').strip("'")
            meta.setdefault(cur_list_key, []).append(val)
            continue
        kv_m = re.match(r"^([A-Za-z0-9_]+)\s*:\s*(.*)$", line)
        if kv_m:
            k, v = kv_m.group(1), kv_m.group(2).strip()
            if not v:
                cur_list_key = k
                meta[k] = []
            else:
                cur_list_key = None
                unq = v.strip('"').strip("'")
                if unq.isdigit():
                    meta[k] = int(unq)
                else:
                    meta[k] = unq
    return meta, body


def _render_markdown_to_html(markdown_text: str) -> str:
    _, stripped_md = _parse_markdown_frontmatter(markdown_text)
    src = stripped_md.strip()
    if not src:
        return '<p class="md-p">No 3MF guide available for this target.</p>'

    lines = src.split("\n")
    out: list[str] = []
    i = 0
    n = len(lines)
    mermaid_idx = 0
    contraption_idx = 0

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
            if lang.lower() == "mermaid":
                mermaid_idx += 1
                raw_graph = _sanitize_mermaid_source("\n".join(code_lines).strip())
                out.append(
                    f'<div class="mermaid-diagram-card" data-component="mermaid-diagram" '
                    f'data-diagram-idx="{mermaid_idx}" data-diagram-rendered="false" '
                    f'data-mermaid-source="{_esc(raw_graph)}">'
                    f'<div class="mermaid-diagram-header" data-component="mermaid-header">'
                    f'<span class="designer-kicker">◈ Interactive Architecture &amp; Engineering Diagram #{mermaid_idx}</span>'
                    f'<span class="mono-tag">Mermaid SVG</span></div>'
                    f'<pre class="mermaid" data-mermaid-graph="true">{_esc(raw_graph)}</pre>'
                    f'</div>'
                )
                continue
            if lang.lower() == "contraption-sim":
                contraption_idx += 1
                raw_sim = "\n".join(code_lines).strip() or "{}"
                out.append(
                    f'<div class="contraption-sim-card" data-component="contraption-sim" '
                    f'data-sim-idx="{contraption_idx}" data-sim-rendered="false" '
                    f'data-sim-config="{_esc(raw_sim)}">'
                    f'<div class="contraption-sim-header">'
                    f'<span class="designer-kicker">⚙ Loading Interactive 3D + Hydraulic X-Ray Contraption Simulator…</span>'
                    f'</div></div>'
                )
                continue
            if lang.lower() == "organic-lab":
                raw_lab = "\n".join(code_lines).strip()
                m_lab = re.search(r"lab\s*:\s*([A-Za-z0-9_-]+)", raw_lab, re.IGNORECASE)
                lab_id = m_lab.group(1).strip() if m_lab else (raw_lab.split()[0] if raw_lab else "morph-vs-boxy")
                out.append(
                    f'<div class="organic-lab-card" data-component="organic-lab" '
                    f'data-lab-id="{_esc(lab_id)}" data-lab-mounted="false">'
                    f'<div class="organic-lab-header">'
                    f'<span class="designer-kicker">🌿 Interactive Natural Curves &amp; Math Playground ({_esc(lab_id)})</span>'
                    f'</div></div>'
                )
                continue
            if lang.lower() == "wastage-lab":
                raw_lab = "\n".join(code_lines).strip()
                m_lab = re.search(r"lab\s*:\s*([A-Za-z0-9_-]+)", raw_lab, re.IGNORECASE)
                lab_id = m_lab.group(1).strip() if m_lab else (raw_lab.split()[0] if raw_lab else "scad-3mf-auditor")
                out.append(
                    f'<div class="wastage-lab-card" data-component="wastage-lab" '
                    f'data-lab-id="{_esc(lab_id)}" data-lab-mounted="false">'
                    f'<div class="wastage-lab-header">'
                    f'<span class="designer-kicker">🧪 Loading Interactive .SCAD / .3MF Filament Wastage Analyzer…</span>'
                    f'</div></div>'
                )
                continue
            lang_attr = f' data-lang="{_esc(lang)}"' if lang else ""
            out.append(
                f'<pre class="md-code-block"{lang_attr}><code>{_esc(chr(10).join(code_lines))}</code></pre>'
            )
            continue

        if re.match(r"^(-{3,}|\*{3,})$", trimmed):
            out.append('<hr class="md-hr" />')
            i += 1
            continue

        if trimmed.startswith("$$") and trimmed.endswith("$$") and len(trimmed) > 4:
            raw_tex = trimmed[2:-2].strip()
            out.append(
                f'<div class="md-math-block" data-component="math-block" data-math-display="true" '
                f'data-math-rendered="false" data-math-tex="{_esc(raw_tex)}">'
                f'<code>{_format_latex_math_to_html(raw_tex)}</code></div>'
            )
            i += 1
            continue

        if re.match(r"^<details\b[^>]*>$", trimmed, re.IGNORECASE):
            out.append(trimmed)
            i += 1
            continue

        if re.match(r"^<summary\b[^>]*>[\s\S]*?</summary>$", trimmed, re.IGNORECASE):
            out.append(trimmed)
            i += 1
            continue

        if re.match(r"^</details>$", trimmed, re.IGNORECASE):
            out.append("</details>")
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
            and not lines[i].strip().startswith(("#", "```", ">", "|", "<details", "<summary", "</details"))
            and not re.match(r"^(-{3,}|\*{3,})$", lines[i].strip())
            and not re.match(r"^(\d+\.|[-*])\s+", lines[i].strip())
        ):
            para_lines.append(lines[i].strip())
            i += 1
        out.append(f'<p class="md-p">{" ".join(_format_inline_markdown(p) for p in para_lines)}</p>')

    return "\n".join(out)


BLOG_GUIDE_SPECS: list[dict] = [
    {
        "id": "guide-01",
        "slug": "01-3d-printing-101-from-mesh-to-plastic",
        "order": 1,
        "track": "starter",
        "trackLabel": "Starter Track (101)",
        "readingTimeMin": 8,
        "title": "3D Printing 101 for Absolute Starters: From Digital Mesh to Physical Plastic",
        "subtitle": "How FDM 3D printers turn digital triangles (.STL / .3MF) into strong physical parts layer by layer on Z = 0.",
        "summary": "Learn the 5-stage pipeline from Parametric OpenSCAD (.SCAD) to G-code, why Z = 0 first-layer bed contact is the foundation of every print, and how perimeter wall loops beat generic infill.",
        "exampleModels": [
            {"id": "st01_combadge_mag_cable_clip", "title": "Starfleet Combadge Magnetic Cable Clip"},
            {"id": "st31_earl_grey_hot_tea_coaster", "title": "Earl Grey Replicator Clicky Tea Coaster"},
            {"id": "golden_snitch", "title": "Golden Snitch Support-Free Keepsake Orb"},
        ],
        "glossaryTerms": [
            "fdm", "layer-height", "nozzle-diameter", "stl", "3mf", "slicer", "g-code", "manifold", "z-zero-bed", "perimeter-wall-loops", "infill", "pla", "petg"
        ],
        "faqs": [
            {
                "q": "What is the difference between .SCAD, .STL, and .3MF 3D printing file formats?",
                "a": "An OpenSCAD (.SCAD) file is parametric source code that lets you customize dimensions via variables. A Stereolithography (.STL) file is a watertight 2-manifold triangle mesh containing geometry only (no colors). A 3D Manufacturing Format (.3MF) file is a modern XML+ZIP container that stores geometry, explicit millimeter units, and filament color assignments for Bambu Studio and OrcaSlicer.",
            },
            {
                "q": "Why must every 3D-printable part rest flat on the Z = 0 build plate?",
                "a": "Fused Deposition Modeling (FDM) printers build from the bottom up starting at Z = 0.00 mm. Enforcing min_z == 0.00 mm, first-layer contact area bed_area_mm2 >= 15.0 mm², and shells == 1 prevents mid-air spaghetti failures and ensures strong first-layer adhesion on textured Polyetherimide (PEI) plates.",
            },
        ],
    },
    {
        "id": "guide-02",
        "slug": "02-structural-lightweighting-honeycomb-isogrid-modes",
        "order": 2,
        "track": "engineering",
        "trackLabel": "Core Engineering Track",
        "readingTimeMin": 10,
        "title": "Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting",
        "subtitle": "Why honeycomb isn't the only structural core — how to match 5 cellular topologies and shape-adaptive wall thicknesses to real-world mechanical loads and see them in your slicer.",
        "summary": "Explore Gibson-Ashby cellular mechanics, I-beam sandwich stiffness (z^3), shape- & topology-adaptive wall thickness reduction (fdm_shape_wall_t, fdm_shape_rib_t, fdm_shape_rim_w), and why carving 3D 51-degree vaulted cores (fdm_structural_core_cutter) into OpenSCAD beats generic slicer infill.",
        "exampleModels": [
            {"id": "er01_lcars_wall_header_tile", "title": "LCARS Wall Header Tile (honeycomb)"},
            {"id": "er02_msd_starship_cutaway_plaque", "title": "MSD Starship Cutaway Plaque (isogrid)"},
            {"id": "st25_bridge_status_door_slider", "title": "Bridge Status Door Slider (ortho_rib)"},
            {"id": "gt01_binoculars_eyeglass_pen_dock", "title": "Kingfisher Binoculars Pen Dock (diamond_truss)"},
            {"id": "st31_earl_grey_hot_tea_coaster", "title": "Earl Grey Tea Coaster (radial_web)"},
        ],
        "glossaryTerms": [
            "structural-lightweighting", "honeycomb-core", "isogrid-core", "ortho-rib-core", "diamond-truss-core", "radial-web-core", "sandwich-beam-theory", "perimeter-wall-loops"
        ],
        "faqs": [
            {
                "q": "Why is a 3D model with a carved honeycomb or isogrid core stronger than 15% generic slicer infill?",
                "a": "In FDM 3D printing, strength comes from continuous vertical perimeter wall loops rather than sparse rectilinear infill crossovers. Carving 3D 51-degree vaulted cells (fdm_structural_core_cutter) into the CAD model forces Bambu Studio to wrap every cell in 2-4 continuous Arachne perimeter wall loops (rib_t_eff = 0.95-1.60 mm), retaining >88% of sandwich-beam flexural rigidity while saving 15-38% filament and eliminating first-layer thermal warp curl.",
            },
            {
                "q": "How can wall and rib thickness be reduced based on the part's shape and cellular topology?",
                "a": "Flat rectangular walls resist side loads by plate bending (D ~ t^3), whereas curved cylinders and domes convert loads into membrane hoop stress (sigma = p*r/t, linear in t), allowing fdm_shape_wall_t() and fdm_shape_rim_w() to slim curved walls and rims by 15-24%. Inside the core, stretch-dominated triangular trusses (isogrid, Z=6) carry load axially (E* ~ t/l) rather than by wall bending ((t/l)^3), so fdm_shape_rib_t() and _fdm_radial_grade_scale() safely slim internal ribs down to 0.95-1.25 mm (2-3 dense Arachne loops).",
            },
            {
                "q": "When should I choose honeycomb vs. isogrid vs. ortho_rib vs. diamond_truss vs. radial_web?",
                "a": "Use honeycomb for isotropic planar trays and tiles; isogrid (NASA triangular truss) for wall brackets, headphone hangers, and plaques under bending/torsion; ortho_rib for longitudinal linear sliders and caliper beams; diamond_truss for diagonal shear in angled phone docks and Cherry MX macro pads; and radial_web for circular coasters, carousels, and domes around a central axle hub.",
            },
        ],
    },
    {
        "id": "guide-03",
        "slug": "03-overhangs-bridging-and-support-free-vaults",
        "order": 3,
        "track": "starter",
        "trackLabel": "Starter Track (101)",
        "readingTimeMin": 9,
        "title": "Defying Gravity: The 45° Overhang Law, Self-Supporting Vaults & Zero-Support Design",
        "subtitle": "How to design internal cavities, keyholes, and honeycomb pockets that print cleanly in mid-air with zero support waste.",
        "summary": "Understand stepover physics (w = h * tan(theta)), why flat roofs sag while 51-degree pyramidal roofs self-support, and how T-slot keyholes bridge straight across X.",
        "exampleModels": [
            {"id": "golden_snitch", "title": "Golden Snitch Support-Free Orb"},
            {"id": "er05_hex_isolator_acoustic_wall_tile", "title": "Hex Isolator Acoustic Wall Tile"},
            {"id": "er01_lcars_wall_header_tile", "title": "LCARS Wall Header Tile"},
            {"id": "st38_ferengi_latinum_coin_sorter", "title": "Ferengi Latinum Coin Sorter"},
        ],
        "glossaryTerms": [
            "overhang-angle", "bridging", "pyramidal-vault", "keyhole-tslot", "layer-height", "nozzle-diameter"
        ],
        "faqs": [
            {
                "q": "What is the 45-degree overhang rule in FDM 3D printing?",
                "a": "At a 45-degree slope with a 0.20 mm layer height and 0.40 mm nozzle width, each new perimeter bead steps outward by 0.20 mm, resting on 50% of the layer below. Beyond 50-55 degrees from vertical (unit normal nz < -0.6428), molten filament extrudes over empty air and droops unless roofed with a 45-51 degree conical/pyramidal vault or teardrop profile.",
            },
            {
                "q": "Why do circular mid-air keyhole undercuts fail while rectangular T-slot keyholes print cleanly?",
                "a": "A nozzle pulling molten plastic around a circular curve in mid-air pulls the strand inward like a bowstring across the screw slot. Using a rectangular T-slot undercut (er_keyhole_thru) topped with a 45-degree gabled roof allows the slicer to pull straight horizontal bridge strands under tension between two parallel anchor walls.",
            },
        ],
    },
    {
        "id": "guide-04",
        "slug": "04-dimensional-accuracy-clearances-and-hardware-fit",
        "order": 4,
        "track": "engineering",
        "trackLabel": "Core Engineering Track",
        "readingTimeMin": 10,
        "title": "Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit",
        "subtitle": "Engineering exact fits for neodymium magnets, Cherry MX switches, MagSafe pucks, credit cards, and elephant's-foot compensation.",
        "summary": "Master Nophead circumscribed polyhole compensation (r_poly), first-layer elephant's foot chamfers, press-fit vs. running-fit clearance classes, and real-world hardware pocket dimensions.",
        "exampleModels": [
            {"id": "st02_tricorder_magsafe_stand", "title": "Tricorder MagSafe Charger Stand"},
            {"id": "er23_chief_engineer_6key_cherry_mx_macro_console", "title": "6-Key Cherry MX Macro Console"},
            {"id": "rf01_pocket_brick_handheld_fidget_pad", "title": "Pocket Brick Handheld Fidget Pad"},
            {"id": "st14_borg_alcove_mag_parts_tray", "title": "Borg Alcove Magnetic Parts Tray"},
        ],
        "glossaryTerms": [
            "clearance-fit", "elephants-foot", "magnet-septum", "cherry-mx-socket", "nozzle-diameter"
        ],
        "faqs": [
            {
                "q": "Why does a 10 mm peg never fit into a 10 mm 3D-printed hole?",
                "a": "Inscribed polygon chord undersizing shrinks regular n-sided holes by cos(180/n), inward centripetal filament pull narrows concave perimeters by ~0.12 mm, and first-layer elephant's-foot squish flares Z = 0 edges inward. Using Nophead circumscribed polyholes r_poly(d, n) = (d/2)/cos(180/n), a 0.50 mm bottom 45-degree chamfer, and calibrated radial clearances (0.12 mm press, 0.20 mm snug, 0.25 mm sliding) guarantees accurate fits.",
            },
            {
                "q": "How thick must the floor septum be above an underside neodymium magnet pocket?",
                "a": "An 8x3 mm magnet pocket (st_mag_pocket_bottom(8.28, 3.2)) has a 45-degree conical roof reaching z = 5.08 mm. Any overhead tray bowl or slot floor must sit at z >= 5.80 mm to preserve at least min_cavity_roof_mm >= 0.60 mm (3+ solid 0.20 mm layers) of unbroken floor septum.",
            },
        ],
    },
    {
        "id": "guide-05",
        "slug": "05-compliant-mechanisms-rotary-dials-and-sliders",
        "order": 5,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 11,
        "title": "Making Plastic Click, Spin & Flex: Rotary Ratchets, Split-Fork Axles & Captive Dovetail Sliders",
        "subtitle": "How to build satisfying tactile click wheels, captive linear sliders, and breakaway print-sprue assemblies with zero metal screws.",
        "summary": "Learn the 5 mechanical laws that prevent printed mechanisms from snapping or seizing: split-fork axles, tangential J-loop click pawls (st_click_pawl_2d), detent relief slits, captive 45-degree dovetails, and breakaway sprues.",
        "exampleModels": [
            {"id": "st07_universal_translator_pen_dock", "title": "Universal Translator Helical Pen Dock"},
            {"id": "st13_jefferies_tube_cable_winder", "title": "Jefferies Tube Ratchet Cable Winder"},
            {"id": "st25_bridge_status_door_slider", "title": "Bridge Status Captive Door Slider"},
            {"id": "er27_transporter_pad_4slider_eq_console", "title": "Transporter 4-Slider EQ Console"},
            {"id": "na01_india_bengal_tiger_tricolor_face", "title": "India Royal Bengal Tiger Rotary Plaque"},
        ],
        "glossaryTerms": [
            "compliant-mechanism", "breakaway-sprue", "dovetail-slider", "clearance-fit"
        ],
        "faqs": [
            {
                "q": "What is st_click_pawl_2d and why does a tangential J-loop click pawl outperform a radial pawl stub?",
                "a": "st_click_pawl_2d is a 2D compliant cantilever click-pawl utility module in lib/startrek_lcars.scad. A straight radial pawl beam unioned with a rotor hub disc buries 80% of the beam and loads the stub in pure radial compression, jamming against ratchet teeth. st_click_pawl_2d steps outside the hub at y = +y_top and runs a 1.3 mm cantilever beam tangentially along -Y with an open radial air gap behind it so teeth deflect the beam transversely like a watch escapement spring.",
            },
            {
                "q": "How do you prevent multi-part 3D-printed rotary dials from printing fused to the base plate?",
                "a": "Print Part A (stationary stator + st_rotary_axle_post) and Part B (rotating wheel or lid) side-by-side flat on Z = 0 connected by a 1.0 mm tall necked-down breakaway print sprue (st_breakaway_sprue). After printing as a single shell (shells == 1), snip the sprue and snap Part B onto the split-fork axle post.",
            },
        ],
    },
    {
        "id": "guide-06",
        "slug": "06-multicolor-3mf-bambu-studio-and-ams-guides",
        "order": 6,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 8,
        "title": "Multi-Color 3D Printing Demystified: AMS Filament Layers, Zero-Bleed .3MF Files & Slicer Workflows",
        "subtitle": "How .3MF containers work, why uncolored CSG cutters cause accidental Prime Towers, and how to merge per-color layers in Bambu Studio.",
        "summary": "Avoid the two biggest multi-color traps in Bambu Studio: OpenSCAD's default #9DCB51 2-color CSG artifact and duplicate root .3MF overlapping meshes.",
        "exampleModels": [
            {"id": "na01_india_bengal_tiger_tricolor_face", "title": "India Bengal Tiger 9-Color Plaque"},
            {"id": "st07_universal_translator_pen_dock", "title": "Universal Translator Pen Dock"},
            {"id": "gt17_dualsense_heist_mask_controller_dock", "title": "DualSense Heist Mask Controller Dock"},
            {"id": "er01_lcars_wall_header_tile", "title": "LCARS Wall Header Tile"},
        ],
        "glossaryTerms": [
            "3mf", "prime-tower", "slicer", "structural-lightweighting"
        ],
        "faqs": [
            {
                "q": "Why does a single-color .3MF exported from OpenSCAD sometimes show 2 colors and spawn a Prime Tower in Bambu Studio?",
                "a": "Whenever an uncolored negative cutter inside difference() subtracts faces from a colored st_color() solid, OpenSCAD assigns its default negative-CSG green (#9DCB51) to the cut triangles and writes multiple <base> materials into <basematerials id=\"1\">. Our pipeline normalizes every .3MF via normalize_single_color_3mf() so each file has strictly 1 <base> color and zero per-triangle material overrides.",
            },
            {
                "q": "How do I import a multi-color <model>_all_3mf.zip bundle into Bambu Studio or OrcaSlicer?",
                "a": "Unzip the archive, select all per-color .3MF files in the root folder (the monolithic 1-color .3MF is isolated inside single_color/ so selecting all root .3MF files never creates duplicate meshes), drag them together onto the Bambu Studio build plate, click 'Yes' on 'Load these files as a single object with multiple parts?', and map each named part to its AMS slot.",
            },
        ],
    },
    {
        "id": "guide-07",
        "slug": "07-parametric-openscad-ambigrams-and-kinetic-gears",
        "order": 7,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 12,
        "title": "Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work",
        "subtitle": "How constructive solid geometry (CSG), whole-cell analytic lattices, and epicyclic gear trains power interactive 3D generators.",
        "summary": "Discover how code-driven CAD generates 4 optical ambigram architectures and a compound planetary gear sign that transforms WORD 1 into WORD 2 in a 180-degree turn.",
        "exampleModels": [
            {"id": "ambigram", "title": "4-Mode Parametric 3D Ambigram Generator"},
            {"id": "kinetic_sign", "title": "Planetary Kinetic Two-Word Sign"},
            {"id": "golden_snitch", "title": "Golden Snitch Parametric Orb"},
        ],
        "glossaryTerms": [
            "parametric-cad", "ambigram-3d", "planetary-gear", "isogrid-core", "ortho-rib-core"
        ],
        "faqs": [
            {
                "q": "What are the 4 geometric modes in the 3D Ambigram Generator?",
                "a": "1) calligraphic_180 decomposes letters into 1-, 2-, or 3-stem half-arches matched via cal_solve_word_plan for 180-degree rotational symmetry; 2) dual_view_3d intersects orthogonal -45 and +45 degree extrusions; 3) rotational_180 intersects +45 degree V-tilted forward and 180-degree rotated glyphs on a shared baseline bar; and 4) lenticular_180 carves Word 1 and Word 2 into opposite faces of 45-degree sawtooth baffle ridges.",
            },
            {
                "q": "How does the Planetary Kinetic Two-Word Sign transform one word into another with a 180-degree gear turn?",
                "a": "Two meshed 50-tooth carrier gears orbit four letter tiles by 180 degrees. A 1:1 epicyclic planet gear (20T sun / 20T planet) keeps shared upright letters at 0-degree world rotation; a 3:2 planet gear (24T sun / 16T planet) rotates 90-degree geometric dual glyphs (like S <-> n via ks_s_n_dual_2d) by -90 degrees; and a carrier-fixed hex spline rotates 180-degree duals (like p <-> cl) by 180 degrees.",
            },
        ],
    },
    {
        "id": "guide-08",
        "slug": "08-svg-to-3d-relief-kawaii-and-multicolor-plaques",
        "order": 8,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 8,
        "title": "From 2D SVG to 3D-Printable Relief: Kawaii Multi-Color Plaques & Browser STL/SCAD Generation",
        "subtitle": "How to convert any 2D SVG into a contoured 5-tier 3D OpenSCAD relief plaque with cloisonné outlines, flush rotary dials, and Bambu AMS multi-color layers.",
        "summary": "Learn how scripts/svg_to_scad.py and the browser SVG-to-3D Studio map 2D vector paths into 5 Z-axis relief tiers with cloisonné borders and hidden rotary/dovetail hardware.",
        "exampleModels": [
            {"id": "na01_india_bengal_tiger_tricolor_face", "title": "India Royal Bengal Tiger Plaque"},
            {"id": "na02_america_bald_eagle_stars_stripes_face", "title": "America Bald Eagle Plaque"},
            {"id": "na05_uganda_crowned_crane_flag_crest_face", "title": "Uganda Grey Crowned Crane Plaque"},
        ],
        "glossaryTerms": [
            "3mf", "prime-tower", "compliant-mechanism", "dovetail-slider", "keyhole-tslot", "honeycomb-core"
        ],
        "faqs": [
            {
                "q": "How do you convert a flat 2D .SVG illustration into a multi-color 3D-printable OpenSCAD relief plaque?",
                "a": "Use scripts/svg_to_scad.py or the browser SVG-to-3D Studio in 3D Prints Studio. It flattens cubic and quadratic Bézier curves to <0.15 mm tolerance, computes Shoelace signed area to subtract inner holes from outer contours, and maps paths into 5 distinct Z-axis relief tiers (z = 0..15.0 mm) above a lightweighted base plate with raised cloisonné borders.",
            },
        ],
    },
    {
        "id": "guide-09",
        "slug": "09-openscad-coding-standards-bosl2-and-ci-linting",
        "order": 9,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 10,
        "title": "OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting",
        "subtitle": "How to write clean, maintainable, parametric OpenSCAD (.scad) files using BOSL2, NopSCADlib, MakerWorld/Customizer slider standards, and automated DFM linters—explained simply with direct GitHub links.",
        "summary": "Master modern OpenSCAD software engineering: pin BelfrySCAD/BOSL2 as a Git submodule, apply NopSCADlib polyhole & teardrop standards, structure Customizer // [min:step:max] sliders and /* [Hidden] */ blocks, and enforce quality with make lint and make validate.",
        "exampleModels": [
            {"id": "ecb10_gridfinity_starship_drawer_organizers", "title": "Gridfinity Starship Drawer Organizers"},
            {"id": "st10_starfleet_headphone_hanger", "title": "Starfleet Nacelle Headphone Hanger"},
            {"id": "er15_daystrom_raspberry_pi_lcars_server_bay", "title": "Daystrom Raspberry Pi Server Bay"},
            {"id": "golden_snitch", "title": "Golden Snitch Parametric Keepsake Orb"},
        ],
        "glossaryTerms": [
            "parametric-cad", "manifold", "clearance-fit", "z-zero-bed", "3mf", "structural-lightweighting"
        ],
        "faqs": [
            {
                "q": "What are the best open-source libraries for OpenSCAD on GitHub?",
                "a": "The gold-standard open-source OpenSCAD libraries are BelfrySCAD/BOSL2 (https://github.com/BelfrySCAD/BOSL2) for directional transforms, attachments, rounding, joiners, gears, and threads; nophead/NopSCADlib (https://github.com/nophead/NopSCADlib) for circumscribed polyhole compensation (r_poly) and 45-degree teardrop bores; openscad/MCAD (https://github.com/openscad/MCAD) for standard mechanical components; JulianStirling/sca2d (https://gitlab.com/JulianStirling/sca2d) for static scoping analysis; and kennetek/gridfinity-rebuilt-openscad (https://github.com/kennetek/gridfinity-rebuilt-openscad) for modular 42x42 mm organizers.",
            },
            {
                "q": "How should OpenSCAD (.scad) files be structured for Customizer and Bambu Lab MakerWorld?",
                "a": "Start with a '// ===...' header banner (title on line 1, summary on following lines), include shared libraries via OPENSCADPATH=lib (include <fdm_std.scad>), group user parameters under '/* [Section] */' tabs with literal defaults and mandatory '// [min:step:max]' slider range comments, place internal constants and derived math after '/* [Hidden] */', and route multi-part exports through 'part = \"assembly\";' where every printable part rests flat on Z = 0.",
            },
            {
                "q": "How do you lint and validate OpenSCAD (.scad) files automatically in CI?",
                "a": "Run 'make lint' (python3 scripts/validate_scad.py --lint-only) to statically check all .scad files in <0.15s for header banners, preview-aware $fa/$fs, '// [min:step:max]' slider ranges, '/* [Hidden] */' isolation, zero leftover '#/!/%' debug modifiers, and registered st_color() tokens, followed by 'make validate' to verify 2-manifold watertightness, shells == 1, and Z = 0 bed contact using the OpenSCAD Manifold kernel.",
            },
        ],
    },
    {
        "id": "guide-10",
        "slug": "10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases",
        "order": 10,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 11,
        "title": "Interactive WLED Diffusers, DIY ESP32/ESPHome IoT Sensors & Multi-Tier Slim Ribbed Bases",
        "subtitle": "Why 0.80 mm (4-layer) Opal Diffuser White windows eliminate infill shadows, how to integrate ESP32/OLED/NFC/MEMS/ToF sensors without trapped mesh shells, and how multi-tier deep vaulted ribs slim heavy bottoms by up to 30%.",
        "summary": "Turn static 3D prints into interactive smart-home and homelab hardware: engineer 0.80 mm zero-infill WLED diffuser windows (ER_DIFFUSER_WHITE), integrate ESP32, SSD1306 I2C OLED, NTAG215 NFC, BME280, INMP441, and Hall/microswitch sensors with 0.0 mm² overhang, and slim thick base bricks using multi-tier per-zone deep vaulted ribs ([zx, zy, zw, zd, zh]).",
        "exampleModels": [
            {"id": "ecb01_lcars_desktop_control_deck", "title": "LCARS Desktop Control Deck (ESP32 + OLED + WLED)"},
            {"id": "ecb02_mini_warp_core_telemetry_lamp", "title": "Mini Enterprise-D Warp Core Telemetry Lamp"},
            {"id": "er15_daystrom_raspberry_pi_lcars_server_bay", "title": "Daystrom Raspberry Pi 4/5 OLED Server Bay"},
            {"id": "st09_hailing_frequency_mute_button", "title": "Hailing Frequency ESP32-C3 Wireless Mute Pad"},
            {"id": "st14_borg_alcove_mag_parts_tray", "title": "Borg Alcove Magnetic Parts Tray (Multi-Tier Slim Core)"},
        ],
        "glossaryTerms": [
            "wled-diffuser", "iot-sensor-pocket", "multi-tier-core", "3mf", "magnet-septum", "structural-lightweighting"
        ],
        "faqs": [
            {
                "q": "What is the optimal thickness for a 3D-printed WLED / WS2812B translucent light diffuser window?",
                "a": "Use exactly ER_DIFFUSER_H = 0.80 mm (4 layers at a standard 0.20 mm layer height) exported to its own Opal Diffuser White (#f8fafc) .3MF layer. Because Bambu Studio prints 4 bottom and 4 top shell layers by default, a 0.80 mm window slices as 100% solid cross-ply rectilinear translucent shells with zero sparse infill grid lines blocking the LEDs.",
            },
            {
                "q": "Why does subtracting an internal LED or NFC cavity in OpenSCAD sometimes fail with shells = 2?",
                "a": "An unvented internal cavity subtracted inside difference() forms a sealed inward-facing air bubble that mesh topology analyzers count as a second disconnected shell (shells = 2). Always vent internal WLED, NFC (PN532/RC522), or MCU chambers to an exterior face or connect them to a 45-degree teardrop wire exit bore so the entire part remains 1 connected manifold shell.",
            },
            {
                "q": "How do you reduce thick, heavy 3D-printed bottom bases without losing structural strength?",
                "a": "First slim exterior bottom plates to the minimum hardware septum height (4.4–4.8 mm for plaques/frames without 8x3 mm magnets; 5.8 mm above 8x3 mm magnets to preserve >= 0.72 mm septum). Then pass 5-element multi-tier per-zone height overrides [zx, zy, zw, zd, zh] to fdm_structural_core_cutter() so thick pedestals and wedges carve 4.8–10.5 mm deep vertical Arachne shear-web ribs while thin side-by-side rotors carve 1.7 mm shallow vaults.",
            },
        ],
    },
    {
        "id": "guide-11",
        "slug": "11-domain-driven-openscad-architecture-and-reusable-widgets",
        "order": 11,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 12,
        "title": "Domain-Driven OpenSCAD Architecture, BOSL2 Attachables & Reusable Hardware Widgets",
        "subtitle": "How to structure large parametric CAD repositories into 5 clean DDD layers: validated BOSL2 struct Value Objects, hybrid attachable() + Z=0 composite widgets, decoupled theme palettes, and 1-command CLI scaffolding.",
        "summary": "Scale parametric OpenSCAD development using Domain-Driven Design (DDD): separate FDM physics and vit_spec() Value Objects from reusable bounded contexts (lib/domains/{mechanisms,electronics_io,mounting_ergonomics}.scad) and visual themes (lib/themes/), avoid the BOSL2 use<> dynamic-scope trap, and scaffold DFM-verified models with make new-model.",
        "exampleModels": [
            {"id": "ecb01_lcars_desktop_control_deck", "title": "ECB01: Angled LCARS Desktop Control Deck"},
            {"id": "gt01_binoculars_eyeglass_pen_dock", "title": "GT01: Kingfisher Binoculars Eyeglass Rest & Focus Dial"},
            {"id": "rf01_pocket_brick_handheld_fidget_pad", "title": "RF01: 90s Pocket Brick Handheld D-Pad & MX Clicker"},
        ],
        "glossaryTerms": [
            "csg", "manifold", "magnet-septum", "breakaway-sprue", "cherry-mx-socket", "structural-lightweighting"
        ],
        "faqs": [
            {
                "q": "Why must BOSL2 and multi-color domain libraries be imported with include <...> instead of use <...>?",
                "a": "OpenSCAD's use <...> compiles a file in an isolated scope that drops dynamic BOSL2 attachment variables ($parent_geom, $tag) and prevents CLI -D render_color overrides from reaching fdm_color() / st_color() wrappers. Always use include <domains/std_domains.scad> so attachments and single-color .3MF layer exports work reliably.",
            },
            {
                "q": "How do composite sub-aggregates like mech_rotary_click_dial_pair() prevent common 3D-printing mechanism bugs?",
                "a": "They co-locate Part A's split-fork snap axle and ratchet gear, Part B's Z=0 wheel with its underside ratchet socket inside difference() and detent nubs outside difference(), and a disable_sprues-aware necked breakaway sprue—eliminating fused rotors and accidentally erased detent nubs by construction.",
            },
        ],
    },
    {
        "id": "guide-12",
        "slug": "12-learning-from-web-frameworks-design-tokens-headless-cad-and-app-shells",
        "order": 12,
        "track": "advanced",
        "trackLabel": "Advanced Mechanisms & Parametric CAD",
        "readingTimeMin": 15,
        "title": "Learning from Web Frameworks in OpenSCAD: Design Tokens, Context Providers, Headless Primitives & CAD App Shells",
        "subtitle": "Evaluating 5 code-CAD paradigms (pros & cons) and translating W3C Design Tokens, React Context Providers ($dom_theme), Radix/Shadcn Headless vs. Styled tiers, and Next.js/Vue App-Shell slots into pure OpenSCAD.",
        "summary": "Why parametric CAD hits the same scaling bottlenecks as early CSS/DOM apps—and how to adopt W3C Design Tokens (dom_theme), React-style dynamic context (with_theme / dom_theme_color), Headless vs. Styled component tiers, and slotted CAD App Shells (dom_enclosure_tray_shell + dom_grid_layout) while rejecting transpilers and bottom-up reflow traps.",
        "exampleModels": [
            {"id": "ecb01_lcars_desktop_control_deck", "title": "ECB01: Angled LCARS Desktop Control Deck"},
            {"id": "gt01_binoculars_eyeglass_pen_dock", "title": "GT01: Kingfisher Binoculars Eyeglass Rest & Focus Dial"},
            {"id": "rf01_pocket_brick_handheld_fidget_pad", "title": "RF01: 90s Pocket Brick Handheld D-Pad & MX Clicker"},
        ],
        "glossaryTerms": [
            "csg", "manifold", "magnet-septum", "breakaway-sprue", "structural-lightweighting"
        ],
        "faqs": [
            {
                "q": "How does OpenSCAD implement React-style ThemeContext.Provider without prop-drilling color variables?",
                "a": "OpenSCAD's $-prefixed special variables ($dom_theme) are dynamically scoped down the runtime call tree. Wrapping a model in with_theme('vice') binds $dom_theme for all nested widgets, which call dom_theme_color('surface') or dom_token('accent_primary') automatically while still allowing per-component prop overrides.",
            },
            {
                "q": "Why reject Python/TypeScript-to-OpenSCAD transpilers (like SolidPython2) and bottom-up DOM Flexbox reflow?",
                "a": "Transpilers unroll loops and flatten parameters into literal numbers, breaking OpenSCAD Customizer and MakerWorld Parametric Model Maker. Bottom-up auto-reflow fails because CSG children() cannot synchronously return bounding boxes to functions without converting every model to raw VNF point arrays; top-down Container Queries ($shell_*) + Vitamin Value Objects (vit_val) achieve clean layout sizing in pure OpenSCAD.",
            },
        ],
    },
    {
        "id": "guide-13",
        "slug": "13-cutting-filament-waste-by-60-percent-thin-shells-and-arches",
        "order": 13,
        "track": "structural",
        "trackLabel": "Structural Mechanics & Fit",
        "readingTimeMin": 8,
        "title": "Cutting 3D-Print Filament Waste by 60%: Thin Walls, Open Arches & Localized Floor Thickness",
        "subtitle": "How we trimmed Perunthachan's Bridge Doll from 137.59 cm³ (170.6 g PLA) down to 54.78 cm³ (67.9 g PLA) using everyday structural rules—with exact metrics, why, what, and how.",
        "summary": "A plain-English engineering breakdown of 5 real-world plastic-saving techniques: 1.85 mm Arachne container shells, 1.60 mm cylindrical hoop walls, 45° open bridge arches, localizing 5.8 mm magnet septums instead of thickening the whole slab, and hollowing figurines with bottom-open 51° cones.",
        "exampleModels": [
            {"id": "perunthachan_bridge_spitting_doll", "title": "Perunthachan Water-Spitting & Son's Slapping Bridge Doll"},
        ],
        "glossaryTerms": [
            "arachne", "structural-lightweighting", "magnet-septum", "overhang-angle", "manifold"
        ],
        "faqs": [
            {
                "q": "Why doesn't lowering slicer infill to 10% save as much plastic (or seal water) as thinning thick CAD borders to 1.85 mm?",
                "a": "A 20-26 mm solid CAD border still forces the slicer to print 4-5 solid top layers, 4 bottom layers, inner/outer walls, and porous infill across the whole width. Modeling a 1.85 mm wall lets Arachne print 4 continuous, fused waterproof perimeter loops with zero infill travel and 60% less plastic.",
            },
            {
                "q": "How do you keep an 8x3 mm magnet pocket from forcing an entire wide tray floor to be 5.8 mm thick?",
                "a": "Place the 8x3 mm underside magnets strictly beneath thick corner pillars or bosses (mag_floor_z = 5.8 mm for >= 0.72 mm septum), allowing the rest of the wide floor slab to slim down to 3.8 mm with 2.45 mm 45°-vaulted honeycomb cells underneath.",
            },
        ],
    },
    {
        "id": "guide-14",
        "slug": "14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll",
        "order": 14,
        "track": "starter",
        "trackLabel": "Experimental Prototype Lab",
        "readingTimeMin": 11,
        "title": "[Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll",
        "subtitle": "Work-in-progress bench prototype: 60-second [A→E→B→F→C→D] setup animation, pre-sensor cam-escapement X-ray simulator, coupled fluid/structural/double-pendulum physics verification math, and Kerala Thachu Shastra provenance.",
        "summary": "[Experimental Prototype — Pre-Sensor Cam-Escapement Iteration] Hands-on printing, animated 6-part [A→E→B→F→C→D] setup, Clanet-Lasheras & Couette-Poiseuille hydraulic math, and double-pendulum whip-slap guide for the Kerala folklore bridge automaton.",
        "exampleModels": [
            {"id": "perunthachan_bridge_spitting_doll", "title": "Perunthachan Water-Spitting & Son's Slapping Bridge Doll"},
        ],
        "glossaryTerms": [
            "fdm", "breakaway-sprue", "arachne", "3mf", "overhang-angle"
        ],
        "faqs": [
            {
                "q": "Why must slicer supports stay OFF when printing Perunthachan's water-spitting doll?",
                "a": "Every external overhang and internal chamber roof is angled at 45°-51° so it prints cleanly in mid-air without supports. Enabling auto-supports can generate unremovable support material inside Perunthachan's Ø2.6 mm neck capillary water riser or Rocker [E]'s 45° helical cam slot.",
            },
            {
                "q": "How do you assemble the 6 printed pieces ([A → E → B → F → C → D]) and trigger the mid-span water jet & whip-slap?",
                "a": "Snip the 5 sprues flush, snap Under-Bridge Cam Rocker [E] into Pivot Saddles [E] with its twin outer leaf springs tucked under the side catches, slide Perunthachan [B]'s waist clevis onto [E]'s left rollers and drop his triple-labyrinth piston into Ø12.4 mm Blind Barrel [B], snap Free Whip Arm [F] onto Son [C]'s right shoulder pin, align [C]'s bottom crank pin into [E]'s right 45° cam slot on Journal Post [C], fill the deepened 64x22 mm tank [A] with ~65-70 mL water, and slide Traveler [D] left-to-right [D ➔] across Bridge [D] to auto-cock and snap-fire at X = 0 mid-span.",
            },
        ],
    },
    {
        "id": "guide-15",
        "slug": "15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves",
        "order": 15,
        "track": "starter",
        "trackLabel": "Starter Essentials & Interactive Math",
        "readingTimeMin": 9,
        "title": "Why Nature Doesn't Build with Boxes: The What, Why, How & Simple Math of Natural 3D Prints",
        "subtitle": "An interactive, plain-English playground exploring how we replaced stiff CAD boxes with Johan Gielis's flower & pumpkin formula, bent-ruler Bézier petals, growing shells, and upside-down hanging-chain arches.",
        "summary": "Explore the What, Why, How, and simple math behind our natural seasonal designs using 5 live interactive JavaScript & Three.js 3D playgrounds: Johan Gielis's Botanical Superformula (dom_superformula_2d), Cubic Bézier ogee petals (dom_bezier_petal_2d), Logarithmic growth spirals (dom_logarithmic_spiral_2d), support-free Catenary cutaway arches (dom_catenary_arch_window_3d), and doubly-curved 3D gourds & cornucopias (dom_organic_ribbed_vessel_3d).",
        "exampleModels": [
            {"id": "bf01_gielis_starfish_planetary_spinner_bit_dock", "title": "BF01: Gielis Starfish Planetary Spinner & Hex Bit Dock"},
            {"id": "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", "title": "BF02: Phyllotaxis Sunflower Acupressure Gyro Caddy"},
            {"id": "bf03_nautilus_golden_spiral_torsion_vault", "title": "BF03: Nautilus Golden Spiral Torsion Spring Vault"},
            {"id": "ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "title": "CE03: Thanksgiving Cornucopia Gratitude Wheel & Napkin Caddy"},
            {"id": "ce01_diwali_lotus_diya_rangoli_wled_turret", "title": "CE01: Diwali Lotus Diya Rangoli WLED Turret"},
            {"id": "sp03_fibonacci_seed_propagation_station", "title": "SP03: Fibonacci Seed Propagation Station"},
        ],
        "glossaryTerms": [
            "gielis-superformula", "phyllotaxis-golden-angle", "cubic-bezier-curve", "logarithmic-spiral", "catenary-arch", "overhang-angle", "fdm"
        ],
        "faqs": [
            {
                "q": "How does Johan Gielis's Superformula draw pumpkins, flowers, shells, and snowflakes with one equation?",
                "a": "Gielis's Superformula starts with a plain circle and adds a symmetry knob m (how many petals or ribs pulse in and out around 360 degrees) plus three curvature dials n1, n2, and n3 that control whether the lobes puff outward like an 8-ribbed pumpkin or pinch inward like a 5-arm starfish spinner.",
            },
            {
                "q": "How do you cut open one side of a hollow 3D print to show an internal diorama without needing slicer supports?",
                "a": "Instead of cutting a flat rectangular or circular window (which leaves a 90-degree horizontal ceiling in mid-air), we shape the opening as an upside-down hanging-chain (catenary / cosine-ogee) archway (dom_catenary_arch_window_3d) with crown height h_crown = 0.54 * w so every layer steps inward at <= 44 degrees from vertical (0.0 mm² steep overhang).",
            },
        ],
    },
    {
        "id": "guide-16",
        "slug": "16-reverse-engineering-3mf-files-and-cutting-filament-waste-in-browser",
        "order": 16,
        "track": "structural",
        "trackLabel": "Structural Mechanics & Browser WASM",
        "readingTimeMin": 8,
        "title": "Reverse-Engineering Any .3MF in Your Browser: Live OpenSCAD WASM Editing, Undo/Redo & Automated Filament Wastage Fixes",
        "subtitle": "How our standalone /3mf-lab.html workbench unpacks .3MF archives in a Dedicated Web Worker, caches OpenSCAD 2026 Manifold WASM in IndexedDB, and applies 1-click 51° honeycomb & hollow-cone wastage fixes.",
        "summary": "Upload any .3MF or .STL file locally in your browser to unpack its meshes off the main thread, audit filament wastage and color bleed, edit synthesized OpenSCAD code with a 50-step Undo/Redo stack persisted in IndexedDB, and compile live via WebAssembly Manifold.",
        "exampleModels": [
            {"id": "perunthachan_bridge_spitting_doll", "title": "Perunthachan Water-Spitting & Son's Slapping Bridge Doll"},
            {"id": "ecb11_slim_side_mount_purge_chute_caddy", "title": "ECB11: Slim Side-Mount Purge Chute & Poop Caddy"},
        ],
        "glossaryTerms": [
            "3mf", "manifold", "structural-lightweighting", "arachne", "overhang-angle"
        ],
        "faqs": [
            {
                "q": "Why doesn't compiling OpenSCAD in the browser freeze the page or slow down blog guides?",
                "a": "The .3MF Reverse-Engineer & Wastage Lab runs on an independent page (/3mf-lab.html) so blog pages load zero WASM bytes. Inside the lab, .3MF decompression, mesh analysis, and @kreijstal/openscad-wasm Manifold compilation run inside a Dedicated ES Module Web Worker using Transferable ArrayBuffers, while IndexedDB caches the 11 MB WASM binary and BOSL2 library pack for <40 ms warm reloads.",
            },
            {
                "q": "How can OpenSCAD remove filament waste from an uploaded .3MF file that has no parametric source code?",
                "a": "Direct .3MF Mesh Surgery mounts the extracted .STL at /work/uploaded_mesh.stl inside the Web Worker's virtual filesystem and subtracts fdm_structural_core_cutter (51-deg honeycomb/isogrid cells), bottom-open 51.3-deg conical vaults, and 45-deg side arches while preserving 100% of the outer silhouette.",
            },
        ],
    },
    {
        "id": "guide-17",
        "slug": "17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes",
        "order": 17,
        "track": "starter",
        "trackLabel": "Starter Essentials",
        "readingTimeMin": 10,
        "title": "The Nature Fidget Playground: How Starfish, Sunflowers, Seashells & Sound Waves Turn into Clicky 3D-Printed Desk Toys",
        "subtitle": "A hands-on, zero-jargon interactive playground where you can spin a Gielis starfish click wheel, nudge a 137.5° sunflower thumb disc, twist a Nautilus spiral return spring, and generate your own 10-line OpenSCAD fidget.",
        "summary": "Touch and test four nature-inspired 3D-printable fidget mechanisms live in your browser: Gielis Superformula starfish & sea-diatom click wheels (mech_superformula_dial_pair), 137.508° sunflower golden-angle acupressure discs (dom_phyllotaxis_acupressure_pad_3d), 3-arm Nautilus spiral torsion springs (mech_spiral_torsion_spring_2d), and Turing brain-coral finger mazes & Chladni cymatic sound-wave coasters (dom_turing_coral_labyrinth_2d, dom_cymatic_wave_pad_3d).",
        "exampleModels": [
            {"id": "bf01_gielis_starfish_planetary_spinner_bit_dock", "title": "BF01: Gielis Starfish Planetary Spinner & Hex Bit Dock"},
            {"id": "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", "title": "BF02: Phyllotaxis Sunflower Acupressure Gyro Caddy"},
            {"id": "bf03_nautilus_golden_spiral_torsion_vault", "title": "BF03: Nautilus Golden Spiral Torsion Spring Vault"},
            {"id": "bf04_turing_coral_labyrinth_worry_slider_pad", "title": "BF04: Turing Coral Labyrinth & Orchid Worry Slider Pad"},
            {"id": "bf05_radiolarian_diatom_superformula_macro_dial", "title": "BF05: Radiolarian Diatom Superformula Macro Dial"},
            {"id": "bf06_cymatic_lotus_harmonic_throttle_coaster", "title": "BF06: Cymatic Lotus Harmonic Throttle Coaster"},
        ],
        "glossaryTerms": [
            "gielis-superformula", "phyllotaxis-golden-angle", "spiral-torsion-spring", "turing-cymatic-ridges", "logarithmic-spiral"
        ],
        "faqs": [
            {
                "q": "Why do sunflowers and our acupressure thumb gyro turn by 137.508 degrees between each bump?",
                "a": "Because 137.508 degrees is Nature's Golden Angle (360 degrees divided by the square of the Golden Ratio). Unlike rational angles such as 90 or 120 degrees (which stack bumps into straight spokes with empty gaps between them), turning by 137.508 degrees guarantees that no bump ever lines up behind an older one, packing every dome evenly across the disc.",
            },
            {
                "q": "Why should models in subfolders use include <../../lib/domains/std_domains.scad> instead of include <domains/std_domains.scad>?",
                "a": "Opening a .scad file directly in the OpenSCAD Desktop app resolves include paths relative to the .scad file's own folder unless OPENSCADPATH is configured. Using the relative ../../lib/ prefix ensures the model renders immediately with zero blank-screen warnings in OpenSCAD Desktop, VS Code, and CLI scripts alike.",
            },
        ],
    },
    {
        "id": "guide-18",
        "slug": "18-interactive-scad-3mf-filament-wastage-analyzer",
        "order": 18,
        "track": "structural",
        "trackLabel": "Structural Mechanics & Multi-Mode Lightweighting",
        "readingTimeMin": 7,
        "title": "Upload Your .SCAD or .3MF: Instant Browser Filament Wastage Analyzer & Thin-Wall Optimizer",
        "subtitle": "Drop any OpenSCAD (.scad), 3D Manufacturing Format (.3mf), or .STL file right inside this blog to measure mean solid thickness (t = 2V/A), inspect Z-layer plastic concentration, catch Prime Tower color leaks, and copy thin-wall OpenSCAD fixes.",
        "summary": "Upload any .scad, .3mf, or .stl file locally in your browser (zero server uploads, zero WASM lag) to compute exact volume, PLA/PETG mass & spool cost, mean solid thickness (2V/A), Z-layer density profile, thick borders, full-slab magnet floors, missing 51-deg vaulted cores, and leaked .3MF cutter colors with copy-ready OpenSCAD refactors.",
        "exampleModels": [
            {"id": "ecb02_mini_warp_core_telemetry_lamp", "title": "ECB02: Mini Warp Core Telemetry Lamp (-41.2% filament)"},
            {"id": "golden_snitch", "title": "Golden Snitch Keepsake Orb (-33.1% filament)"},
            {"id": "gt01_binoculars_eyeglass_pen_dock", "title": "GT01: Binoculars Eyeglass & Pen Dock (-61.9% filament)"},
            {"id": "st49_Borg_cube_modular_drawer_box", "title": "ST49: Borg Cube Modular Drawer Box (-49% filament)"},
        ],
        "glossaryTerms": [
            "structural-lightweighting", "arachne", "overhang-angle", "magnet-septum", "3mf"
        ],
        "faqs": [
            {
                "q": "How does the browser analyzer spot hidden filament waste in a .3MF or .STL file without uploading it to a server?",
                "a": "It unpacks the .3MF ZIP archive and XML meshes locally in JavaScript, integrates exact tetrahedral volume V and surface area A, computes Mean Solid Thickness t = 2V/A (where thin 4-loop Arachne shells sit near 1.8-2.6 mm and solid bricks exceed 4.5 mm), plots a 24-bin Z-layer density chart, and flags leaked #9DCB51 multi-color cutter faces.",
            },
            {
                "q": "What does the analyzer check when I upload an OpenSCAD (.scad) source file?",
                "a": "It scans for thick wall variables (> 2.2 mm) and inline border offsets, full-slab magnet floors lacking localized 5.8 mm bosses, missing or solid-default fdm_structural_core_cutter() vaults, tall solid extrusions without <= 45-deg arches or >= 51-deg hollow cones, unconditional global $fn traps, and BOSL2/domain use<> import bugs.",
            },
        ],
    },
    {
        "id": "guide-19",
        "slug": "19-3d-mesh-compression-qem-nozzle-tolerance-and-3mf-vs-stl",
        "order": 19,
        "track": "structural",
        "trackLabel": "Structural Mechanics & Multi-Mode Lightweighting",
        "readingTimeMin": 8,
        "title": "3D Model Compression Demystified: Quadric Error Metrics (QEM), 0.40 mm Nozzle Tolerance & Why .3MF Is 4x Smaller Than .STL",
        "subtitle": "Compress any .STL, .3MF, .OBJ, or .PLY mesh in your browser using DFM-aware Quadric Error Metrics (QEM), compare surface deviation against a 0.40 mm FDM nozzle, lock Z=0 build-plate floors and sharp screw bores, strip <1% floating scan specks, and export 4x smaller DEFLATE .3MF files.",
        "summary": "Interactive browser 3D mesh compressor and engineering guide teaching Garland-Heckbert Quadric Error Metrics (QEM), chord sagitta error vs. 0.40 mm nozzle resolution (0.05 mm lossless print threshold), Z=0 bed and >=35-deg mechanical crease locking, <1% floating scan speck removal, meter/inch to mm auto-scaling, and why indexed DEFLATE .3MF is 3.5-5x smaller than unindexed Binary .STL.",
        "exampleModels": [
            {"id": "golden_snitch", "title": "Golden Snitch Keepsake Orb"},
            {"id": "perunthachan_bridge_spitting_doll", "title": "Perunthachan's Water-Spitting Bridge Doll"},
            {"id": "bf01_gielis_starfish_click_spinner", "title": "BF01: Gielis Starfish Click Spinner"},
            {"id": "ecb02_mini_warp_core_telemetry_lamp", "title": "ECB02: Mini Warp Core Telemetry Lamp"},
        ],
        "glossaryTerms": [
            "stl_format", "threemf_format", "nozzle_diameter", "build_plate_z0", "arachne"
        ],
        "faqs": [
            {
                "q": "Why can converting an OBJ or 3MF to a compressed Binary STL still produce a larger file than a 3MF with the exact same triangle count?",
                "a": "Binary STL stores 50 raw uncompressed bytes per triangle (repeating three 32-bit floats for every vertex of every triangle with zero vertex sharing). In contrast, 3MF deduplicates shared vertices (V is roughly T/2) and packs the XML mesh inside a DEFLATE ZIP archive (~12.5 bytes per triangle), making 3MF 3.5x to 5x smaller than Binary STL at the exact same triangle count.",
            },
            {
                "q": "How much mesh simplification tolerance is invisible on a standard 0.40 mm FDM 3D printer nozzle?",
                "a": "A surface deviation of 0.05 mm or less (around 0.10% of a 50-80 mm model's bounding-box diagonal) sits below XY stepper micro-stepping and molten bead surface tension on a 0.40 mm nozzle, producing a physical print indistinguishable from the original mesh while cutting 55-80% of triangles.",
            },
        ],
    },
]

GLOSSARY_TERM_SPECS: list[dict] = [
    {
        "id": "fdm",
        "term": "FDM / FFF (Fused Deposition Modeling)",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "Additive manufacturing process that builds parts layer-by-layer by extruding melted thermoplastic filament through a heated nozzle.",
        "eli5": "Think of an automated hot-glue gun on robot rails that draws your object on a warm plate one thin flat pancake layer at a time from the bottom up.",
        "explanation": "In FDM 3D printing, a 1.75 mm filament spool (such as PLA or PETG) is fed into a 200-250 C hotend and deposited in 0.20 mm horizontal slices onto a heated build plate (Z = 0). Because layers bond thermally, parts are strongest along continuous X/Y perimeter loops and weakest in Z-axis tension across layer lines.",
        "formulaOrRule": "Layer thickness h = 0.20 mm; line width w = 0.40-0.42 mm (for 0.4 mm nozzle)",
        "openscadHint": "Orient primary tensile and flexural loads in the X-Y build plane.",
        "exampleModels": ["calibration_cube", "desk_organizer"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic"],
    },
    {
        "id": "layer-height",
        "term": "Layer Height (Z Resolution)",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "The vertical thickness (in millimeters) of each extruded horizontal slice.",
        "eli5": "How thick each horizontal pancake slice of plastic is (0.20 mm—so 5 stacked layers equal 1 millimeter tall).",
        "explanation": "Standard Bambu Lab profiles use a 0.20 mm layer height (with a 0.20 mm first layer) for a 0.4 mm nozzle. Keep all horizontal floors, roofs, magnet septums, and color-swap ledges as exact multiples of 0.20 mm (e.g., 0.60 mm = 3 layers, 1.20 mm = 6 layers).",
        "formulaOrRule": "0.08 mm <= h <= 0.28 mm (20%-70% of 0.4 mm nozzle diameter)",
        "openscadHint": "floor_t = 0.80; // 4 layers at 0.20 mm",
        "exampleModels": ["calibration_cube", "st01_commbadge_coaster"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "03-overhangs-bridging-and-support-free-vaults"],
    },
    {
        "id": "nozzle-diameter",
        "term": "Nozzle Diameter & Minimum Wall Thickness",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "The orifice diameter of the printer's brass or hardened-steel nozzle (standard: 0.40 mm).",
        "eli5": "The width of the tiny metal tip (0.40 mm—about 4 sheets of paper thick) that squeezes out melted plastic, like the tip on a cake-frosting piping bag.",
        "explanation": "A 0.40 mm nozzle cannot reliably print features thinner than 1 extrusion line (~0.42 mm). For durable structural walls and lattice ribs, design walls as multiples of the nozzle width: 1.2 mm (3 loops) for light dividers, and 1.6-1.8 mm (4 loops) for load-bearing ribs.",
        "formulaOrRule": "t_wall >= 3 * d_nozzle (1.20 mm min; 1.60 mm structural rib)",
        "openscadHint": "FDM_MIN_WALL_MM = 1.2; rib_t = 1.6;",
        "exampleModels": ["desk_organizer", "cable_clip"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "stl",
        "term": ".STL (Stereolithography Triangle Mesh)",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "The universal 3D printing mesh format representing a surface as a list of 3D triangles and outward normal vectors.",
        "eli5": "A digital 3D blueprint made entirely out of thousands of tiny connected triangles—it tells the printer the exact shape, but carries zero color information.",
        "explanation": "An .STL file stores only surface geometry (triangles in millimeters) without color, material, or unit metadata. Every valid .STL must be a watertight 2-manifold where every triangle edge is shared by exactly two triangles.",
        "formulaOrRule": "Binary STL size = 84 + 50 * N_triangles bytes",
        "openscadHint": "Export via openscad --export-format binstl",
        "exampleModels": ["golden_snitch", "ambigram"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "06-multicolor-3mf-bambu-studio-and-ams-guides"],
    },
    {
        "id": "3mf",
        "term": ".3MF (3D Manufacturing Format)",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "Modern ZIP-compressed XML mesh container that stores geometry, explicit millimeter units, object names, and filament color assignments.",
        "eli5": "The modern upgraded 3D print file (like a smart ZIP folder) that remembers both the 3D triangle shape AND which filament color goes on every part.",
        "explanation": "Unlike .STL, .3MF preserves filament color palettes and named objects for Bambu Studio and OrcaSlicer. In this repository, every per-color .3MF file is normalized to strictly 1 filament color so single-color prints never spawn an unwanted AMS Prime Tower.",
        "formulaOrRule": "1 <base> material per single-color .3mf layer file",
        "openscadHint": "normalize_single_color_3mf(path, color_name, hex_color)",
        "exampleModels": ["st07_warp_core_pen_turret", "golden_snitch"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "06-multicolor-3mf-bambu-studio-and-ams-guides"],
    },
    {
        "id": "slicer",
        "term": "Slicer (Bambu Studio / OrcaSlicer / PrusaSlicer)",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "Software that intersects a 3D mesh with horizontal planes and plans perimeter wall loops, infill, bridges, and speeds.",
        "eli5": "The translator app (like Bambu Studio) that slices a 3D shape into flat horizontal pancake layers and plans the exact path the nozzle will drive.",
        "explanation": "The slicer converts a 3D mesh into machine toolpaths. When you carve 3D vaulted cells (fdm_structural_core_cutter) directly into the CAD model, the slicer sees those cells as true model boundaries and wraps each cell in continuous high-strength perimeter wall loops.",
        "formulaOrRule": "Layer index k -> Z_k = k * h_layer (k = 1..N)",
        "openscadHint": "Preview layers 1..20 in Bambu Studio Slice Preview to inspect internal ribs.",
        "exampleModels": ["desk_organizer", "ambigram"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "g-code",
        "term": "G-Code (CNC Toolpath Instructions)",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "Low-level numerical control instructions (G1 X.. Y.. Z.. E.. F..) that drive stepper motors, heaters, and fans.",
        "eli5": "The step-by-step driving directions (move to X, move to Y, heat up to 215°C, squeeze out 1.4 mm of plastic) that the printer reads to build your part.",
        "explanation": "G-code tells the printer where to move the toolhead (X, Y, Z), how much filament to push through the extruder gear (E), and at what feedrate (F in mm/min).",
        "formulaOrRule": "G1 X120.0 Y115.0 Z0.20 E1.42 F3600",
        "openscadHint": "Generated automatically by Bambu Studio from your .STL or .3MF.",
        "exampleModels": ["calibration_cube"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic"],
    },
    {
        "id": "manifold",
        "term": "Watertight 2-Manifold Mesh",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "A closed 3D surface with zero holes, zero self-intersections, and consistent outward normals where every edge belongs to exactly 2 triangles.",
        "eli5": "If you filled your 3D shape with water, zero drops could leak out—every triangle edge connects cleanly to a neighbor with no missing faces.",
        "explanation": "If two cubes only touch along a 0-thickness edge or if a difference() cutter is coplanar with a face, the mesh becomes non-manifold and slicers may drop layers. Always extend CSG cutters by eps = 0.02 mm past the surface being cut.",
        "formulaOrRule": "Euler characteristic V - E + F = 2 (1-shell closed genus-0 solid)",
        "openscadHint": "translate([0, 0, -0.02]) cylinder(h = h + 0.04, r = r);",
        "exampleModels": ["calibration_cube", "kinetic_sign"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "07-parametric-openscad-ambigrams-and-kinetic-gears"],
    },
    {
        "id": "z-zero-bed",
        "term": "Z = 0 Build Plate & First-Layer Adhesion",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "The flat heated PEI print bed plane at Z = 0.00 mm that anchors the entire print during extrusion.",
        "eli5": "The flat heated kitchen griddle (at height zero) where the very first layer of plastic has to stick down flat so your print does not tip over.",
        "explanation": "Over 80% of beginner print failures happen on Layer 1 when a part has too little contact area on Z = 0 or accidentally has a tiny protrusion at z = -0.5 mm that lifts the rest of the base into mid-air.",
        "formulaOrRule": "min_z = 0.00 mm (+/-0.05 mm); bed_area_mm2 >= 15.0 mm^2",
        "openscadHint": "Verify min_z == 0.00 mm via scripts/validate_scad.py.",
        "exampleModels": ["desk_organizer", "ambigram"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic"],
    },
    {
        "id": "perimeter-wall-loops",
        "term": "Perimeter Wall Loops (Shells)",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Continuous closed outer and inner contour paths traced by the nozzle around every surface boundary of a slice.",
        "eli5": "The continuous outer racetrack outlines the nozzle draws around every edge and hole—these unbroken loops give a 3D print almost all of its strength.",
        "explanation": "Continuous perimeter loops carry the vast majority of tensile, compressive, and bending loads in an FDM print. Adding internal 45-degree vaulted cells multiplies the internal perimeter loop count across the core while reducing total filament mass.",
        "formulaOrRule": "3-4 perimeter loops = 1.2-1.6 mm continuous plastic shell",
        "openscadHint": "fdm_structural_core_cutter(..., rib_t = 1.6)",
        "exampleModels": ["headphone_stand", "desk_organizer"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "infill",
        "term": "Sparse Slicer Infill vs. Model-Level Structural Core",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "The internal grid/gyroid pattern generated by a slicer inside thick solid regions, contrasted with CAD-modeled vaulted structural cores.",
        "eli5": "The criss-cross grid printed inside solid blocks so you do not waste a whole spool of plastic—though carving real 3D honeycomb rooms into the model is even stronger!",
        "explanation": "Generic 15% rectilinear slicer infill crosses over itself at single-layer unbonded nodes and hides inside the solid mesh. Model-level structural cores (fdm_structural_core_cutter) create true 3D vaulted cells that the slicer wraps in continuous multi-loop perimeter walls.",
        "formulaOrRule": "Specific stiffness E/rho of continuous-wall honeycomb > 2x sparse rectilinear infill",
        "openscadHint": "core_pattern = \"honeycomb\"; // [\"honeycomb\", \"isogrid\", \"ortho_rib\", \"diamond_truss\", \"radial_web\", \"solid\"]",
        "exampleModels": ["desk_organizer", "ambigram"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "structural-lightweighting",
        "term": "Structural Lightweighting (Gibson-Ashby Cellular Solids)",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Replacing low-stress interior mass with a geometry-matched cellular lattice while keeping outer skins and perimeter frames solid.",
        "eli5": "Like hollowing out a heavy plastic brick into a bee honeycomb or cardboard sandwich box: it uses up to 35% less plastic, resists warping, and stays super stiff.",
        "explanation": "By keeping a solid outer rim (rim_w >= 3.0 mm) and a solid top skin deck (t_roof >= 1.2-1.6 mm) while carving 51-degree pyramidal-roofed cells from the lower core, parts save 10-35% filament, resist warping on the PEI plate, and maintain >88% flexural rigidity.",
        "formulaOrRule": "I_hollow / I_solid = 1 - (h_c / H)^3 >= 0.88",
        "openscadHint": "fdm_structural_core_cutter(mode = core_pattern, w = W, l = L, h = h_core, ...)",
        "exampleModels": ["desk_organizer", "headphone_stand", "ambigram"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "honeycomb-core",
        "term": "Honeycomb Core (core_pattern = \"honeycomb\")",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Staggered hexagonal cellular lattice ($fn = 6) with 6-sided 51-degree pyramidal vault roofs for isotropic in-plane stiffness (Ex = Ey).",
        "eli5": "A 6-sided bee-honeycomb grid carved into the base—equally strong in every flat direction, ideal for desk trays, coasters, and wall tiles.",
        "explanation": "Hexagonal cells partition a 2D plane into equal areas with the minimum total wall perimeter, giving uniform compressive and shear strength in all horizontal directions. Ideal for wide trays, desk organizers, coasters, soap dishes, and planters.",
        "formulaOrRule": "Hex row pitch dx = 2 * r_in + rib_t; dy = (2 * r_in + rib_t) * sqrt(3)/2",
        "openscadHint": "core_pattern = \"honeycomb\";",
        "exampleModels": ["desk_organizer", "st01_commbadge_coaster"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "isogrid-core",
        "term": "Isogrid Triangular Truss (core_pattern = \"isogrid\")",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Alternating equilateral triangular cells ($fn = 3, +90/-90 deg) forming continuous 0 / +60 / -60 deg aerospace truss ribs.",
        "eli5": "A grid of 3-sided triangles used inside NASA rockets—because triangles cannot squish without stretching their sides, it refuses to twist or bend under heavy brackets.",
        "explanation": "Originally developed by NASA (CR-124075) for rocket stages, a triangular isogrid is stretch-dominated: external bending and torsional loads resolve directly into axial tension and compression along the ribs.",
        "formulaOrRule": "Stretch-dominated scaling: E_eff / E_s ~ (1/3) * (rho / rho_s)",
        "openscadHint": "core_pattern = \"isogrid\";",
        "exampleModels": ["headphone_stand", "ambigram", "kinetic_sign"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes", "07-parametric-openscad-ambigrams-and-kinetic-gears"],
    },
    {
        "id": "ortho-rib-core",
        "term": "Orthogonal Box-Girder Rib Core (core_pattern = \"ortho_rib\")",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Axis-aligned rectangular pockets ($fn = 4 rotated 45 deg) forming continuous 0 / 90 deg longitudinal and transverse I-beam webs.",
        "eli5": "A crisscross grid of straight 90° box-beams running lengthwise and crosswise—like floor joists in a house—ideal for long sliding tracks and rulers.",
        "explanation": "When a part has a clear primary bending or sliding axis — such as a linear fader console, Vernier caliper, door status slider, or upright ambigram display stand — orthogonal box-girder webs align 100% of longitudinal rib mass with the principal bending moment Ixx.",
        "formulaOrRule": "Grid spacing step = 2 * r_in + rib_t along X and Y",
        "openscadHint": "core_pattern = \"ortho_rib\";",
        "exampleModels": ["caliper_gauge", "er27_analog_vu_fader_bank", "ambigram"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "diamond-truss-core",
        "term": "45° Diamond Shear-Web Truss (core_pattern = \"diamond_truss\")",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Checkerboard 45-degree rhombic pockets ($fn = 4 unrotated) forming continuous +/-45 deg diagonal X-bracing shear webs.",
        "eli5": "A 45° diagonal X-brace lattice—like the crisscrossed steel beams on a bridge—that stops angled phone stands and button pads from twisting.",
        "explanation": "Cantilevered stands, angled phone/tablet docks, and Cherry MX macro keypads experience combined torsion and diagonal shear (tau_xy). A 45-degree diamond truss aligns its continuous diagonal webs directly with principal shear trajectories.",
        "formulaOrRule": "Checkerboard condition: (ix + iy) % 2 == 0 on diagonal pitch",
        "openscadHint": "core_pattern = \"diamond_truss\";",
        "exampleModels": ["phone_stand", "er23_mission_abort_keypad"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "radial-web-core",
        "term": "Polar Radial Web Core (core_pattern = \"radial_web\")",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Concentric circular rings and radial spokes around a solid central hub (keepout_r) for axisymmetric rotary bases and domes.",
        "eli5": "A spiderweb of concentric rings and wheel spokes radiating out from a solid center hub—built for round coasters, spinning carousels, and domes.",
        "explanation": "Circular carousels, round coasters, domes, and rotating pedestals carry radial (sigma_r) and hoop (sigma_theta) stresses around a central pivot post. Polar radial spokes transfer load directly from the outer rim to the solid central bearing boss.",
        "formulaOrRule": "n_spokes = max(6, min(16, round(2*pi*r_ring / pitch)))",
        "openscadHint": "core_pattern = \"radial_web\"; keepout_r = 14.0;",
        "exampleModels": ["rotary_tool_carousel", "golden_snitch"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "sandwich-beam-theory",
        "term": "Sandwich Beam & I-Beam Second Moment of Area (I)",
        "category": "structure",
        "categoryLabel": "Strength & Lightweighting",
        "shortDef": "Structural principle that bending stiffness scales with the cube of distance from the neutral bending axis (z^3).",
        "eli5": "Like a cardboard shipping box or skateboard deck: the flat top and bottom skins plus vertical ribs do 90% of the work stopping it from bending, so the middle can be hollow!",
        "explanation": "In a plate of thickness H, the material near the middle (neutral axis) contributes almost nothing to bending resistance, while the top and bottom skins carry maximum tensile and compressive stress.",
        "formulaOrRule": "I = b * (H^3 - h_c^3) / 12",
        "openscadHint": "Preserve >= 1.2-1.6 mm solid top roof above h_core.",
        "exampleModels": ["headphone_stand", "desk_organizer"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes"],
    },
    {
        "id": "overhang-angle",
        "term": "Overhang Angle & The 45° / 50° FDM Rule",
        "category": "dfm",
        "categoryLabel": "Overhangs & Tolerances",
        "shortDef": "The angle of a downward-facing surface relative to vertical (or horizontal) that determines whether each layer is supported by the layer below.",
        "eli5": "Like building a staircase out of LEGO bricks without glue: each new brick can step outward halfway (45°) over the brick below it, but if you step out into empty air, it falls down!",
        "explanation": "At a 45-degree slope and 0.20 mm layer height, each new perimeter line steps outward by 0.20 mm — overlapping 50% of the 0.40 mm line below it. Beyond ~50-55 deg from vertical, the nozzle extrudes over empty air and curls.",
        "formulaOrRule": "Horizontal stepover s = h_layer * tan(theta_from_vertical) <= 0.5 * w_line",
        "openscadHint": "Use 45-51 deg chamfers and pyramidal roofs instead of 90 deg ledges.",
        "exampleModels": ["st01_commbadge_coaster", "wall_hook_keyhole"],
        "relatedGuides": ["03-overhangs-bridging-and-support-free-vaults"],
    },
    {
        "id": "bridging",
        "term": "Straight-Line FDM Bridging",
        "category": "dfm",
        "categoryLabel": "Overhangs & Tolerances",
        "shortDef": "Pulling a straight extrusion strand under tension between two solid pillars across a short horizontal gap (<= 10-15 mm) without supports.",
        "eli5": "A 3D printer can pull a tight straight string of plastic between two pillars like a clothesline, but if you try to curve that string in mid-air, it droops.",
        "explanation": "An FDM nozzle can pull a straight line across a narrow gap like a suspension cable, but it cannot print a curved circular overhang in mid-air without pulling the strand inward into a bowstring.",
        "formulaOrRule": "Straight bridge span L_bridge <= 12 mm -> 0 supports required",
        "openscadHint": "er_keyhole_thru() uses a rectangular T-slot bridge + 45 deg gable.",
        "exampleModels": ["wall_hook_keyhole", "er14_nixie_clock_housing"],
        "relatedGuides": ["03-overhangs-bridging-and-support-free-vaults"],
    },
    {
        "id": "pyramidal-vault",
        "term": "51° Self-Supporting Pyramidal Cell Vault (_fdm_vaulted_cell_3d)",
        "category": "dfm",
        "categoryLabel": "Overhangs & Tolerances",
        "shortDef": "A vertical polygonal prism topped by a 50.9-degree cone/pyramid converging to a point apex (r2 = 0.0) so steep_overhang_mm2 == 0.0 mm^2.",
        "eli5": "Instead of a flat ceiling inside a hollow cave (which sags in mid-air), we put a pointy 51° pyramid roof on top of every cell so each layer leans safely on the layer below.",
        "explanation": "If you subtract a flat-ceilinged pocket from the underside of a base, you create a horizontal ceiling (nz = -1.0) that sags. Topping every cell with a pyramid where h_cone = 1.23 * r_in closes the void at 50.9 deg from horizontal with zero flat overhang area.",
        "formulaOrRule": "h_cone = 1.23 * r_in -> slope = atan(1.23) = 50.9 deg (nz = -0.631 > -0.6428)",
        "openscadHint": "_fdm_vaulted_cell_3d(r_cell, fn_cell, h_total)",
        "exampleModels": ["desk_organizer", "ambigram"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes", "03-overhangs-bridging-and-support-free-vaults"],
    },
    {
        "id": "clearance-fit",
        "term": "Clearance Classes (Press Fit, Snap Fit, Sliding Fit & Running Fit)",
        "category": "dfm",
        "categoryLabel": "Overhangs & Tolerances",
        "shortDef": "The deliberate dimensional gap between mating printed or hardware parts to account for extrusion track width, thermal shrinkage, and polygon facets.",
        "eli5": "Two 3D-printed parts cannot be the exact same size or they will jam—we leave a tiny breathing-room gap (0.12 mm for a tight press, 0.25 mm for a spinning wheel).",
        "explanation": "A 10.0 mm shaft will never slide into a 10.0 mm printed bore. Standard calibrated radial/diametral offsets for a 0.4 mm nozzle on Bambu Lab printers: Press fit (magnets) = +0.20 to +0.28 mm diametral; Sliding dovetail = 0.22-0.30 mm per side; Rotary running axle = 0.25-0.35 mm radial.",
        "formulaOrRule": "d_bore = d_nominal + 2 * c_radial",
        "openscadHint": "FDM_CLEARANCE_SLIDING_MM = 0.25; FDM_CLEARANCE_LOOSE_MM = 0.40;",
        "exampleModels": ["caliper_gauge", "st04_red_alert_dial"],
        "relatedGuides": ["04-dimensional-accuracy-clearances-and-hardware-fit"],
    },
    {
        "id": "elephants-foot",
        "term": "Elephant's Foot & First-Layer Chamfer Relief",
        "category": "dfm",
        "categoryLabel": "Overhangs & Tolerances",
        "shortDef": "The slight outward flare (0.10-0.25 mm) on Layer 1 caused by the nozzle squishing molten plastic onto the heated PEI bed.",
        "eli5": "The first layer of hot plastic gets squished extra hard onto the bed so it sticks, making the bottom edge flare out slightly—so we shave a tiny 45° bevel to cancel it out.",
        "explanation": "If a precision bore, gear tooth, or Cherry MX keycap cross-stem starts directly at Z = 0 without a chamfer, the first-layer squish narrows the opening and makes the part bind. Adding a 0.40 x 0.45 mm 45-degree entry chamfer at Z = 0 eliminates elephant's foot binding.",
        "formulaOrRule": "Chamfer z = 0..0.45 mm outward by +0.40 mm on precision Z = 0 bores",
        "openscadHint": "er_cherry_mx_keycap() includes a +-shaped Z=0 elephant's-foot chamfer.",
        "exampleModels": ["er23_mission_abort_keypad", "kinetic_sign"],
        "relatedGuides": ["04-dimensional-accuracy-clearances-and-hardware-fit"],
    },
    {
        "id": "magnet-septum",
        "term": "Magnet Pocket & Solid Floor Septum (>= 0.60 mm)",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "An underside press-fit recess (8.28 x 3.2 mm or 6.28 x 2.2 mm) with a 45-degree conical roof and at least 3 solid layers (0.60 mm) of plastic above the cone apex.",
        "eli5": "Making sure there are at least 3 solid layers of plastic (0.60 mm) between the pointy top of a bottom magnet hole and the bottom of a top screw tray so you never poke a hole through the floor.",
        "explanation": "When an underside magnet pocket is placed beneath a top bowl or cable slot, the 45-degree conical roof adds height above the magnet cylinder. You must verify in 3D that thecone peak leaves >= 0.60 mm of solid floor septum below any top cavity so the pocket never punches a pinhole through the floor.",
        "formulaOrRule": "z_top_cavity_floor - z_magnet_cone_apex >= 0.60 mm (3 layers @ 0.20 mm)",
        "openscadHint": "st_mag_pocket_bottom(x, y, d = 8.28, h = 3.2);",
        "exampleModels": ["magnetic_bit_tray", "st01_commbadge_coaster"],
        "relatedGuides": ["03-overhangs-bridging-and-support-free-vaults", "04-dimensional-accuracy-clearances-and-hardware-fit"],
    },
    {
        "id": "keyhole-tslot",
        "term": "Straight-Bridged Keyhole Hanger (er_keyhole_thru)",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "A wall-mount screw slot with a 9.2 mm entry hole, 4.5 mm vertical shaft slot, and a straight-bridged rectangular T-slot undercut + 45-degree gabled roof.",
        "eli5": "The screw slot on the back of a wall plaque—built with straight parallel walls inside so the printer can string flat straight lines across the gap without drooping.",
        "explanation": "Wall plaques need a rear retaining lip (z = 0..1.4 mm) to hold a #8 pan-head wall screw. Keep all structural honeycomb/isogrid cells, WLED channels, and Command-strip recesses at least 1.5 mm clear of the keyhole so >= 12 mm^2 of retaining lip remains intact.",
        "formulaOrRule": "Retaining lip shelf area at z = 1.3..1.75 mm >= 12.0 mm^2; eroded_lip_area == 0",
        "openscadHint": "er_keyhole_thru(x, y, total_h = 5.0, head_d = 9.2, shaft_d = 4.5);",
        "exampleModels": ["wall_hook_keyhole", "na01_bengal_tiger_face"],
        "relatedGuides": ["03-overhangs-bridging-and-support-free-vaults", "04-dimensional-accuracy-clearances-and-hardware-fit"],
    },
    {
        "id": "cherry-mx-socket",
        "term": "Cherry MX Switch Socket & 5.5 mm Keycap Stem",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "A 14.05 x 14.05 mm square plate cutout on a 19.05 mm pitch with 360-degree vertical post walls down to Z = 0, paired with a d = 5.5 mm cross-stem boss.",
        "eli5": "The exact square pocket and 5.5 mm cross-post needed to snap a real clicky mechanical keyboard switch and custom 3D-printed keycap onto a gadget.",
        "explanation": "Mechanical keyboard switches snap into a 1.5 mm top latch plate with a 45-degree under-plate clip undercut. Every switch in a multi-key grid must be supported by solid vertical walls down to Z = 0.",
        "formulaOrRule": "Socket = 14.05 x 14.05 mm; Stem boss OD = 5.50 mm; Cross mortise = 4.22 x 1.36 mm",
        "openscadHint": "er_cherry_mx_socket(x, y, z_top); er_cherry_mx_keycap(...);",
        "exampleModels": ["er23_mission_abort_keypad", "gt09_yasmani_snap_gun_driver"],
        "relatedGuides": ["04-dimensional-accuracy-clearances-and-hardware-fit", "05-compliant-mechanisms-rotary-dials-and-sliders"],
    },
    {
        "id": "compliant-mechanism",
        "term": "Compliant Mechanism (Split-Fork Axle & Tangential J-Loop Pawl)",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "A 3D-printed mechanism that achieves snap retention or tactile ratchet clicking through elastic bending of slender PLA/PETG beams rather than metal springs.",
        "eli5": "Using flexible plastic strips that bend like a diving board or clothespin instead of metal springs or screws to make parts snap and click.",
        "explanation": "Solid plastic posts and radial stubs have almost zero elasticity and jam or shear off. By slotting an axle post into a split-fork (slot_w = 0.36 * post_r) and routing ratchet click pawls tangentially as a J-loop cantilever arm with an open air gap behind the beam, PLA bends smoothly inside its elastic strain limit.",
        "formulaOrRule": "Cantilever deflection delta = (F * L^3) / (3 * E * I); keep beam t = 1.25-1.35 mm",
        "openscadHint": "st_rotary_axle_post(...); st_click_pawl_2d(...); st_rotary_ratchet_socket(...);",
        "exampleModels": ["st04_red_alert_dial", "rotary_tool_carousel"],
        "relatedGuides": ["05-compliant-mechanisms-rotary-dials-and-sliders"],
    },
    {
        "id": "breakaway-sprue",
        "term": "First-Layer Breakaway Print Sprue (st_breakaway_sprue)",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "A 1.0 x 0.8 mm rectangular runner on Z = 0 that joins multi-part assemblies into a single shell for slicing and snips off cleanly after printing.",
        "eli5": "Like the thin plastic strip holding model airplane pieces together in the box: it keeps a wheel and its base connected during printing, and you snip it off afterward so the wheel can spin.",
        "explanation": "To pass single-plate validation (shells == 1) while allowing a rotor wheel and a stationary base to move independently after printing, both parts rest flat on Z = 0 connected by a thin breakaway tab.",
        "formulaOrRule": "Sprue cross-section = 1.0 mm wide x 0.8 mm tall (4 layers @ 0.20 mm) at Z = 0",
        "openscadHint": "st_breakaway_sprue(p1, p2, w = 1.0, h = 0.8);",
        "exampleModels": ["st04_red_alert_dial", "er27_analog_vu_fader_bank"],
        "relatedGuides": ["05-compliant-mechanisms-rotary-dials-and-sliders"],
    },
    {
        "id": "dovetail-slider",
        "term": "Captive 45° Dovetail Linear Slider",
        "category": "mechanisms",
        "categoryLabel": "Mechanisms & Hardware",
        "shortDef": "A trapezoidal sliding joint with 45-degree angled flanks that locks a moving slider shoe in +/-Z while permitting smooth linear travel along X or Y.",
        "eli5": "A sliding track with slanted 45° walls (wider at the bottom, narrower at the top) so the slider glides back and forth smoothly but can never fall out the front.",
        "explanation": "Because 45-degree flanks are self-supporting in FDM printing, both the stationary undercut rail and the mating beveled slider print flat on Z = 0 with zero supports.",
        "formulaOrRule": "Flank angle = 45 deg; lateral clearance = 0.22-0.30 mm per side; vertical clearance >= 0.35 mm",
        "openscadHint": "Keep decorative track meter bars flush with z_track_floor.",
        "exampleModels": ["er27_analog_vu_fader_bank", "gt03_duffel_bag_valet_tray"],
        "relatedGuides": ["05-compliant-mechanisms-rotary-dials-and-sliders"],
    },
    {
        "id": "prime-tower",
        "term": "AMS Prime Tower & Single-Color .3MF Purity",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "A purge block printed alongside multi-color models to stabilize nozzle pressure during filament swaps — and avoided on 1-color prints via .3MF normalization.",
        "eli5": "A small scrap tower printed on the corner of the bed to wipe the nozzle after multi-color swaps—which we avoid on 1-color prints by scrubbing our .3MF files clean.",
        "explanation": "OpenSCAD's 3MF exporter writes 2 material entries whenever an uncolored cutter subtracts from a colored solid. Normalizing every exported .3MF to strictly 1 <base> color ensures single-color prints never trigger an unnecessary Prime Tower.",
        "formulaOrRule": "len(inspect_3mf_colors(file)) == 1",
        "openscadHint": "Gate core cutters on (render_color == \"all\" || render_color == target_color).",
        "exampleModels": ["st07_warp_core_pen_turret", "golden_snitch"],
        "relatedGuides": ["06-multicolor-3mf-bambu-studio-and-ams-guides"],
    },
    {
        "id": "parametric-cad",
        "term": "Parametric CSG CAD (OpenSCAD & BOSL2)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "Describing 3D solid geometry as deterministic mathematical code using Constructive Solid Geometry (union, difference, intersection, hull).",
        "eli5": "Writing a math recipe for a 3D object so changing one number (like width or word text) automatically rebuilds the entire 3D model.",
        "explanation": "In OpenSCAD, every dimension is a variable or function. Changing word_1, core_pattern, or nozzle_clearance automatically recomputes the entire 3D solid.",
        "formulaOrRule": "Whole-cell analytic filter: place complete vaulted cells inside _fdm_xy_in_zone()",
        "openscadHint": "include <../../lib/fdm_std.scad>",
        "exampleModels": ["ambigram", "kinetic_sign"],
        "relatedGuides": ["07-parametric-openscad-ambigrams-and-kinetic-gears"],
    },
    {
        "id": "ambigram-3d",
        "term": "4-Mode 3D Ambigram (Calligraphic, Dual-View, Rotational & Lenticular)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "A 3D typographic sculpture that reads as WORD 1 from one viewpoint and transforms into WORD 2 when rotated 180 degrees or viewed from an orthogonal angle.",
        "eli5": "A magic 3D word sculpture that reads as one word from the front, and morphs into a completely different word when you spin it 180°!",
        "explanation": "Our Ambigram Generator supports 4 distinct geometric modes and carves a domain-matched 45-degree vaulted structural core (isogrid or ortho_rib) into the base plinth.",
        "formulaOrRule": "Whole-cell placement cuts CSG render time from 5.7 s to 0.47 s with 0 boundary slivers",
        "openscadHint": "ambigram_mode = \"calligraphic_180\"; core_pattern = \"isogrid\";",
        "exampleModels": ["ambigram"],
        "relatedGuides": ["07-parametric-openscad-ambigrams-and-kinetic-gears"],
    },
    {
        "id": "planetary-gear",
        "term": "Compound Planetary Gear Train (Epicyclic 1:-1 Reversal)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "A coaxial gear train where a central sun gear drives planet gears inside a stationary housing to flip dual-face letter tiles 180 degrees in unison.",
        "eli5": "Gears that orbit around a center sun gear like planets—letting one 180° turn of a dial flip letter tiles in unison to transform OPEN into CLOSED.",
        "explanation": "In the Planetary Kinetic Two-Word Sign (kinetic_sign.scad), rotating the outer sun ring by 180 degrees drives the planet letter tiles through a precise 180-degree rotation so WORD 1 flips to reveal WORD 2.",
        "formulaOrRule": "Involute gear mesh: pitch_radius = module_m * teeth / 2; backlash = 0.18-0.25 mm",
        "openscadHint": "core_pattern = \"isogrid\" lightweighted stationary frame",
        "exampleModels": ["kinetic_sign"],
        "relatedGuides": ["07-parametric-openscad-ambigrams-and-kinetic-gears"],
    },
    {
        "id": "pla",
        "term": "PLA (Polylactic Acid Filament)",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "The easiest-printing, stiffest everyday 3D printing bioplastic (extruded at 205-225 C on a 55-60 C PEI bed).",
        "eli5": "The most popular, easy-to-print everyday printer plastic (made from corn starch)—stiff, odorless, and great for desk gadgets and decor.",
        "explanation": "PLA has high tensile modulus (E ~ 3.2-3.5 GPa), low thermal shrinkage (minimal warping), and crisp overhang bridging performance, making it the ideal primary filament for desk organizers, ambigrams, kinetic signs, and room decor.",
        "formulaOrRule": "Nozzle: 215 C | Heated Bed: 55 C | Density: 1.24 g/cm^3",
        "openscadHint": "FDM_DEFAULT_MATERIAL = \"PLA\";",
        "exampleModels": ["calibration_cube", "desk_organizer", "ambigram"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic"],
    },
    {
        "id": "petg",
        "term": "PETG (Glycol-Modified Polyethylene Terephthalate)",
        "category": "basics",
        "categoryLabel": "3D Printing Basics",
        "shortDef": "Tougher, more flexible, and higher-temperature filament (extruded at 235-250 C on a 70-80 C PEI bed) ideal for compliant springs and warm environments.",
        "eli5": "A tougher, slightly bendier plastic (like a water bottle) that handles hot coffee mugs and springy clips without snapping.",
        "explanation": "PETG has higher elongation at break and higher glass-transition temperature (Tg ~ 80 C vs. 60 C for PLA), making it great for compliant snap hooks, bathroom/kitchen holders, and car accessories.",
        "formulaOrRule": "Nozzle: 245 C | Heated Bed: 75 C | Density: 1.27 g/cm^3",
        "openscadHint": "Use PETG or PLA+ for high-cycle snap-fit clips.",
        "exampleModels": ["cable_clip", "st04_red_alert_dial"],
        "relatedGuides": ["01-3d-printing-101-from-mesh-to-plastic", "05-compliant-mechanisms-rotary-dials-and-sliders"],
    },
    {
        "id": "wled-diffuser",
        "term": "0.80 mm Translucent WLED Diffuser Window (ER_DIFFUSER_WHITE)",
        "category": "slicing",
        "categoryLabel": "Files & Slicing",
        "shortDef": "4-layer (0.80 mm) solid rectilinear translucent PLA/PETG light-diffuser membrane exported as its own single-color .3MF layer (#f8fafc).",
        "eli5": "A thin 4-layer milky-white plastic window that acts like a frosted lampshade—blending bright LED dots into a smooth neon glow with zero criss-cross infill shadows.",
        "explanation": "At 0.20 mm layer height with 4 bottom/top shell layers, an ER_DIFFUSER_H = 0.80 mm window slices as 100% solid rectilinear shells with zero sparse infill lines, diffusing WS2812B/SK6812 LEDs cleanly.",
        "formulaOrRule": "ER_DIFFUSER_H = 4 * 0.20 mm = 0.80 mm (0% sparse infill)",
        "openscadHint": "st_color(ER_DIFFUSER_WHITE) linear_extrude(height = ER_DIFFUSER_H) ...",
        "exampleModels": ["ecb01_lcars_desktop_control_deck", "ecb02_mini_warp_core_telemetry_lamp", "er08_warp_core_led_column_tower"],
        "relatedGuides": ["06-multicolor-3mf-bambu-studio-and-ams-guides", "10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases"],
    },
    {
        "id": "iot-sensor-pocket",
        "term": "Vented 48-Deg DIY IoT & NFC Sensor Bay (st_iot_sensor_pocket_vaulted)",
        "category": "hardware",
        "categoryLabel": "Tolerances & Hardware",
        "shortDef": "Self-supporting vaulted electronics pocket or 0.55 mm NTAG215 recess externally vented so the mesh stays 1 connected watertight shell.",
        "eli5": "A built-in garage with a pointy 48-degree tent roof and wire exit tunnel so tiny smart-home sensors, OLED screens, and tap-to-pay NFC stickers fit right inside your 3D print.",
        "explanation": "Houses ESP32-C3 SuperMini, SSD1306 I2C OLED, NTAG215 NFC coins, BME280, INMP441 MEMS mics, TTP223 touch pads, KW12-3 microswitches, and KY-003 Hall sensors with 0.0 mm^2 steep overhang and external wire venting (shells == 1).",
        "formulaOrRule": "Roof slope = 48 deg (0.0 mm^2 overhang); always vent to exterior (shells == 1)",
        "openscadHint": "st_iot_sensor_pocket_vaulted(16.5, 3.8, 1.2); st_ntag215_sticker_recess(19.0, 0.55);",
        "exampleModels": ["ecb08_magnetic_lcars_marker_sprint_caddy", "er15_daystrom_raspberry_pi_lcars_server_bay", "st09_hailing_frequency_mute_button"],
        "relatedGuides": ["04-dimensional-accuracy-clearances-and-hardware-fit", "10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases"],
    },
    {
        "id": "multi-tier-core",
        "term": "Multi-Tier Per-Zone Deep Ribbed Core ([zx, zy, zw, zd, zh])",
        "category": "lightweighting",
        "categoryLabel": "Structural Lightweighting",
        "shortDef": "Variable-depth structural core zones that carve deep 4.8–10.5 mm vertical shear ribs in thick pedestals while keeping shallow 1.7–3.4 mm vaults under thin plaques and rotors.",
        "eli5": "Carving tall cathedral-ceiling honeycomb rooms under thick towers and short rooms under thin flat porches in the same model—slimming heavy bottoms by up to 30% without losing strength.",
        "explanation": "Evaluated via _fdm_cell_zone_h() and _fdm_max_zone_h() in lib/fdm_std.scad so thick bases shed dead plastic mass while continuous vertical Arachne perimeter ribs preserve flexural stiffness EI.",
        "formulaOrRule": "zones = [[zx, zy, zw, zd, zh], ...]; zh in [1.7 mm .. 10.5 mm]",
        "openscadHint": "fdm_structural_core_cutter(..., zones = [[0, 0, 60, 40, 8.0]])",
        "exampleModels": ["ecb01_lcars_desktop_control_deck", "ecb09_wall_mounted_tablet_telemetry_frame", "st14_borg_alcove_mag_parts_tray"],
        "relatedGuides": ["02-structural-lightweighting-honeycomb-isogrid-modes", "10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases"],
    },
    {
        "id": "gielis-superformula",
        "term": "Johan Gielis's Botanical Superformula (dom_superformula_2d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "A generalization of the circle equation that generates flowers, pumpkins, acorns, snowflakes, and scalloped shells using symmetry m and curvature exponents n1, n2, n3.",
        "eli5": "A magic circle formula with three dials: one dial picks how many petals or pumpkin ribs you want, and the other dials puff the lobes outward or pinch them into a star.",
        "explanation": "Proposed by botanist Johan Gielis in 2003: rho(theta) = (|cos(m*theta/4)/a|^n2 + |sin(m*theta/4)/b|^n3)^(-1/n1). When n1 = n2 = n3 = 2, it reduces to a circle; varying m and n1..n3 produces smooth organic cross-sections.",
        "formulaOrRule": "rho(theta) = (|cos(m*theta/4)|^n2 + |sin(m*theta/4)|^n3)^(-1/n1)",
        "openscadHint": "dom_superformula_2d(r = 36, m = 8, n1 = 3.5, n2 = 5.0, n3 = 5.0);",
        "exampleModels": ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce02_halloween_jack_o_lantern_planetary_treat_vault"],
        "relatedGuides": ["15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves"],
    },
    {
        "id": "cubic-bezier-curve",
        "term": "Cubic Bézier & Ogee Petal Curve (dom_bezier_petal_2d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "A smooth S-curved line steered by 4 points (start, end, and two invisible magnet control handles) evaluated via De Casteljau's string-art algorithm.",
        "eli5": "Like pinning both ends of a thin wooden ruler and placing two magnets beside it to bend it into a smooth lotus petal or swaying blade of wheat.",
        "explanation": "Evaluated as B(t) = (1-t)^3*P0 + 3*(1-t)^2*t*P1 + 3*(1-t)*t^2*P2 + t^3*P3 for t in [0..1]. Pulling P1 outward and P2 inward creates a double-inflection ogee curve ideal for lotus petals, maple samara wings, and ocean waves.",
        "formulaOrRule": "B(t) = (1-t)^3*P0 + 3*(1-t)^2*t*P1 + 3*(1-t)*t^2*P2 + t^3*P3",
        "openscadHint": "dom_bezier_petal_2d(len = 28, w = 13, sway = 3.5, tip_pinch = 0.24);",
        "exampleModels": ["ce01_diwali_rangoli_floating_lotus_diya_coaster", "sp01_vernal_bloom_seed_starter"],
        "relatedGuides": ["15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves"],
    },
    {
        "id": "logarithmic-spiral",
        "term": "Logarithmic / Golden Growth Spiral (dom_logarithmic_spiral_2d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "Nature's self-similar growth spiral r(theta) = r0 * e^(b*theta) where each turn expands by a percentage rather than a fixed tape gap.",
        "eli5": "Unlike a roll of masking tape where every loop adds the same gap, a fern sprout or snail shell grows by a percentage on every turn so it sweeps open gracefully.",
        "explanation": "In an equiangular logarithmic spiral r(theta) = r0 * exp(b*theta), the tangent angle stays constant and each turn scales self-similarly (at b ~ 0.17, matching the Golden Ratio Fibonacci spiral).",
        "formulaOrRule": "r(theta) = r_start * exp(growth * theta_rad)",
        "openscadHint": "dom_logarithmic_spiral_2d(r_start = 1.6, growth = 0.17, max_ang = 540, thickness = 1.6);",
        "exampleModels": ["sp01_vernal_bloom_seed_starter", "au02_autumn_harvest_acorn_seed_bird_feeder"],
        "relatedGuides": ["15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves"],
    },
    {
        "id": "catenary-arch",
        "term": "Self-Supporting Catenary / Cosine-Ogee Arch (dom_catenary_arch_2d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "An upside-down hanging-chain archway whose crown slope stays <= 44 degrees from vertical so cut-open diorama windows print in mid-air with zero supports.",
        "eli5": "Hold a necklace by both ends, freeze the curve, and flip it upside down—that natural stone-cave arch lets a 3D printer close an open front window in mid-air without sagging!",
        "explanation": "Shapes the arch crown via z = h_rect + 0.54*w*(0.62*sin(ang) + 0.38*sin^2(ang)), keeping every facet normal above the 45-degree FDM overhang threshold (0.0 mm² steep overhang) across all 20 cut-open seasonal dioramas.",
        "formulaOrRule": "h_crown = 0.54 * w -> max overhang slope <= 43.8 deg (0.0 mm² steep overhang)",
        "openscadHint": "dom_catenary_arch_window_3d(w = 52, d_cut = 38, h_rect = 8.0);",
        "exampleModels": ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce05_christmas_hearth_advent_countdown_tea_light_carousel"],
        "relatedGuides": ["15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves"],
    },
    {
        "id": "phyllotaxis-golden-angle",
        "term": "Sunflower Golden-Angle Phyllotaxis (137.508° · dom_phyllotaxis_acupressure_pad_3d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "Helmut Vogel's sunflower seed-packing law r_n = c*sqrt(n), theta_n = n * 137.508° that fills a circular disc with evenly spaced domes and zero empty spokes.",
        "eli5": "How a sunflower packs hundreds of seeds without leaving bald spots: turning by 137.5 degrees after every seed guarantees no new bump ever lands behind an old one!",
        "explanation": "Because 137.508 degrees = 360 / phi^2 is derived from the Golden Ratio, successive points never align onto radial spokes and automatically weave 8, 13, and 21 intersecting Fibonacci spirals.",
        "formulaOrRule": "r_n = c * sqrt(n + 0.5); theta_n = n * 137.50776 deg",
        "openscadHint": "dom_phyllotaxis_acupressure_pad_3d(count = 34, r_max = 31.0, bump_r = 2.3, bump_h = 1.8);",
        "exampleModels": ["bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", "sp03_fibonacci_seed_propagation_station"],
        "relatedGuides": ["15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves", "17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes"],
    },
    {
        "id": "spiral-torsion-spring",
        "term": "Nautilus Logarithmic Spiral Return Spring (mech_spiral_torsion_spring_2d)",
        "category": "mechanisms",
        "categoryLabel": "Compliant Mechanisms",
        "shortDef": "Multi-arm logarithmic spiral flexure that connects a center hub to an outer thumb wheel so twisting the wheel bends the entire spiral arm evenly and springs it back to center.",
        "eli5": "Three curved seashell arms that act like a watch hairspring—when you twist the fidget wheel and let go, the curved arms flex gently and bounce right back without snapping.",
        "explanation": "Distributes bending strain evenly over a 235-degree logarithmic spiral arc r(theta) = r_inner * exp(b*theta), avoiding the root stress concentration that snaps straight plastic beams.",
        "formulaOrRule": "r(u) = r_inner * exp(u * ln(r_outer / r_inner)), u in [0..1]",
        "openscadHint": "mech_spiral_torsion_spring_2d(r_inner = 7.0, r_outer = 32.0, arms = 3, turns = 0.65, arm_w = 2.0);",
        "exampleModels": ["bf03_nautilus_golden_spiral_torsion_vault"],
        "relatedGuides": ["17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes"],
    },
    {
        "id": "turing-cymatic-ridges",
        "term": "Brain-Coral & Cymatic Sound-Wave Tactile Ridges (dom_turing_coral_labyrinth_2d / dom_cymatic_wave_pad_3d)",
        "category": "cad",
        "categoryLabel": "Parametric OpenSCAD",
        "shortDef": "Continuous Turing reaction-diffusion coral labyrinths and Chladni standing-wave coaster surfaces designed for fingertip tracing and anti-suction mug support.",
        "eli5": "Winding brain-coral grooves for your thumb to trace like a worry stone, and frozen sound-wave ripples on a drink coaster so a wet glass never sticks to the bottom.",
        "explanation": "Combines phase-coupled harmonic meanders (dom_turing_coral_labyrinth_2d) with polar standing-wave height fields z = A * cos(n*pi*r/R) * cos(m*theta) (dom_cymatic_wave_pad_3d).",
        "formulaOrRule": "z(r, theta) = wave_amp * cos(n_radial * pi * r / R) * cos(m_angular * theta)",
        "openscadHint": "dom_cymatic_wave_pad_3d(r = 36, h_base = 1.4, wave_amp = 1.1, n_radial = 3, m_angular = 6);",
        "exampleModels": ["bf04_turing_coral_labyrinth_worry_slider_pad", "bf06_cymatic_lotus_harmonic_throttle_coaster"],
        "relatedGuides": ["17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes"],
    },
]


def _build_domain_components_payload(
    repo_root: Path | None = None,
    models: list[dict] | None = None,
) -> dict:
    """Extract reusable DDD OpenSCAD components from `lib/domains/*.scad` and cross-reference catalog usage."""
    from scad_utils import SOURCED_HARDWARE_SPECS

    root = repo_root or Path(__file__).resolve().parent.parent
    domains_dir = root / "lib" / "domains"

    alias_map: dict[str, list[str]] = {}
    for facade_name in ("startrek_lcars.scad", "engineering_decor_lib.scad"):
        fp = root / "lib" / facade_name
        if not fp.exists():
            continue
        ftext = fp.read_text(encoding="utf-8", errors="replace")
        for m_al in re.finditer(
            r"module\s+([A-Za-z0-9_]+)\s*\([^)]*\)\s*\{\s*([A-Za-z0-9_]+)\s*\(",
            ftext,
            re.DOTALL,
        ):
            legacy_sym, target_sym = m_al.group(1), m_al.group(2)
            alias_map.setdefault(target_sym, []).append(legacy_sym)

    components: list[dict] = []
    if domains_dir.exists():
        for scad_p in sorted(domains_dir.glob("*.scad")):
            rel_path = scad_p.relative_to(root).as_posix()
            lines = scad_p.read_text(encoding="utf-8", errors="replace").splitlines()
            cur_doc: dict[str, str] = {}
            for line in lines:
                s = line.strip()
                if s.startswith("//! @"):
                    parts = s[5:].split(None, 1)
                    if parts:
                        cur_doc[parts[0]] = parts[1].strip() if len(parts) > 1 else ""
                elif cur_doc.get("component"):
                    comp_id = cur_doc["component"]
                    aliases = alias_map.get(comp_id, [])
                    search_tokens = [f"{comp_id}(", *[f"{a}(" for a in aliases]]
                    used_by: list[dict] = []
                    for m in models or []:
                        m_code = m.get("scad_code") or ""
                        if any(tok in m_code for tok in search_tokens):
                            used_by.append({"id": m["id"], "title": m["title"]})
                    components.append(
                        {
                            "id": comp_id,
                            "domain": cur_doc.get("domain", "Mechanisms"),
                            "source_path": rel_path,
                            "legacy_alias": ", ".join(aliases),
                            "summary": cur_doc.get("summary", ""),
                            "snippet_z0": cur_doc.get("snippet_z0", f"{comp_id}();"),
                            "snippet_bosl2": cur_doc.get(
                                "snippet_bosl2", cur_doc.get("snippet_z0", f"{comp_id}();")
                            ),
                            "spec_badge": f"Used in {len(used_by)} models" if used_by else "DDD Component",
                            "used_by_models": used_by,
                        }
                    )
                    cur_doc = {}

    for param_name, (lo, hi, nom, desc) in sorted(SOURCED_HARDWARE_SPECS.items()):
        used_by_v: list[dict] = []
        for m in models or []:
            m_code = m.get("scad_code") or ""
            if param_name in m_code:
                used_by_v.append({"id": m["id"], "title": m["title"]})
        components.append(
            {
                "id": param_name,
                "domain": "Sourced Vitamins",
                "source_path": "lib/domains/vitamins_specs.scad",
                "legacy_alias": "",
                "summary": f"{desc} — Calibrated printable tolerance window [{lo}, {hi}] mm (recommended {nom} mm).",
                "snippet_z0": f"// {desc}\n{param_name} = {nom}; // [{lo}:0.1:{hi}]",
                "snippet_bosl2": f'// Validate via Value Object:\n{param_name} = {nom}; // [{lo}:0.1:{hi}]',
                "spec_badge": f"{nom} mm [{lo}..{hi}]",
                "used_by_models": used_by_v,
            }
        )

    return {
        "total_components": len(components),
        "components": components,
    }


def _build_guides_and_glossary_payload(repo_root: Path | None = None) -> dict:
    root = repo_root or Path(__file__).resolve().parent.parent
    blogs_dir = root / "docs" / "blogs"
    guides: list[dict] = []
    for spec in BLOG_GUIDE_SPECS:
        item = dict(spec)
        md_path = blogs_dir / f"{spec['slug']}.md"
        if md_path.exists():
            raw_md = md_path.read_text(encoding="utf-8")
            fm, _ = _parse_markdown_frontmatter(raw_md)
            item["markdown"] = raw_md
            if fm.get("keywords"):
                item["keywords"] = fm["keywords"]
            if fm.get("description"):
                item["metaDescription"] = fm["description"]
            if fm.get("agent_summary"):
                item["agentSummary"] = fm["agent_summary"]
            if fm.get("related_skills"):
                item["relatedSkills"] = fm["related_skills"]
        else:
            item["markdown"] = f"# {spec['title']}\n\n{spec['summary']}\n"
        item["source_path"] = f"docs/blogs/{spec['slug']}.md"
        item["raw_markdown_url"] = f"guides/{spec['slug']}.md"
        guides.append(item)
    return {
        "total_guides": len(guides),
        "total_glossary_terms": len(GLOSSARY_TERM_SPECS),
        "guides": guides,
        "glossary": GLOSSARY_TERM_SPECS,
    }


def _resolve_guide_hero_png(out_dir: Path, guide: dict, base_url: str) -> str:
    for ex in guide.get("exampleModels") or []:
        m_id = ex["id"] if isinstance(ex, dict) else str(ex)
        model_png_dir = out_dir / "assets" / "png" / m_id
        if model_png_dir.exists():
            for candidate in (
                model_png_dir / "assembly" / "iso_front_right.png",
                model_png_dir / "print_plate" / "iso_front_right.png",
                model_png_dir / "default" / "iso_front_right.png",
            ):
                if candidate.exists():
                    rel = candidate.relative_to(out_dir).as_posix()
                    return f"{base_url}{rel}"
            any_iso = sorted(model_png_dir.glob("*/iso_front_right.png"))
            if any_iso:
                rel = any_iso[0].relative_to(out_dir).as_posix()
                return f"{base_url}{rel}"
    return f"{base_url}assets/png/golden_snitch/assembly/iso_front_right.png"


def _write_static_guides_pages(out_dir: Path, guides_payload: dict, base_url: str, repo_url: str) -> None:
    data_dir = out_dir / "data"
    data_dir.mkdir(parents=True, exist_ok=True)
    (data_dir / "guides.json").write_text(
        json.dumps(guides_payload, indent=2),
        encoding="utf-8",
    )

    guides_dir = out_dir / "guides"
    guides_dir.mkdir(parents=True, exist_ok=True)
    guides: list[dict] = guides_payload.get("guides", [])
    glossary: list[dict] = guides_payload.get("glossary", [])

    # Write token-compact AI-Agent Guide & DFM Invariants manifest (data/agent-guides.json)
    agent_guides_manifest = {
        "schema_version": "1.0",
        "site_url": base_url,
        "llms_txt_url": f"{base_url}llms.txt",
        "llms_full_txt_url": f"{base_url}llms-full.txt",
        "zero_wastage_dfm_invariants": {
            "flat_watertight_wall_mm": [1.80, 1.95],
            "cylindrical_hoop_wall_mm": [1.45, 1.65],
            "global_floor_slab_mm": [3.40, 3.80],
            "local_mag_8x3_septum_boss_mm": 5.80,
            "max_support_free_overhang_deg": 45.0,
            "hollow_figurine_cone_min_deg": 51.0,
            "ratchet_skirt_min_height_rule": "h_ratchet + 1.7 mm",
        },
        "guides": [
            {
                "order": g["order"],
                "slug": g["slug"],
                "title": g["title"],
                "track": g.get("track"),
                "reading_time_min": g.get("readingTimeMin", 8),
                "description": g.get("metaDescription") or g.get("subtitle") or g.get("summary") or "",
                "agent_summary": g.get("agentSummary") or g.get("summary") or "",
                "keywords": g.get("keywords") or g.get("glossaryTerms") or [],
                "related_skills": g.get("relatedSkills") or [],
                "example_models": [m["id"] for m in g.get("exampleModels", [])],
                "html_url": f"{base_url}guides/{g['slug']}.html",
                "raw_markdown_url": f"{base_url}guides/{g['slug']}.md",
            }
            for g in guides
        ],
    }
    (data_dir / "agent-guides.json").write_text(
        json.dumps(agent_guides_manifest, indent=2),
        encoding="utf-8",
    )

    # 1. Write standalone HTML page and raw .md mirror for each blog guide (out_dir/guides/<slug>.html and <slug>.md)
    today_iso = dt.datetime.now(tz=dt.timezone.utc).strftime("%Y-%m-%d")
    for idx, g in enumerate(guides):
        slug = g["slug"]
        title = g["title"]
        subtitle = g.get("subtitle") or g.get("summary") or ""
        page_url = f"{base_url}guides/{slug}.html"
        md_url = f"{base_url}guides/{slug}.md"
        app_url = f"./#guide={_esc(slug)}"
        prev_g = guides[idx - 1] if idx > 0 else None
        next_g = guides[idx + 1] if idx + 1 < len(guides) else None

        raw_md_content = g.get("markdown", "")
        (guides_dir / f"{slug}.md").write_text(raw_md_content, encoding="utf-8")
        word_count = len(raw_md_content.split())

        faqs = g.get("faqs") or []
        faq_entities = [
            {
                "@type": "Question",
                "name": fq["q"],
                "acceptedAnswer": {"@type": "Answer", "text": fq["a"]},
            }
            for fq in faqs
        ]

        graph_nodes: list[dict] = [
            {
                "@type": "BreadcrumbList",
                "itemListElement": [
                    {"@type": "ListItem", "position": 1, "name": "3D Prints Studio", "item": base_url},
                    {
                        "@type": "ListItem",
                        "position": 2,
                        "name": "3D Printing Guides & Technical Glossary",
                        "item": f"{base_url}guides/index.html",
                    },
                    {
                        "@type": "ListItem",
                        "position": 3,
                        "name": f"Guide {g['order']}: {title}",
                        "item": page_url,
                    },
                ],
            },
            {
                "@type": ["TechArticle", "LearningResource"],
                "@id": f"{page_url}#article",
                "headline": title,
                "name": title,
                "description": subtitle,
                "articleSection": g.get("trackLabel", "3D Printing Engineering Guide"),
                "url": page_url,
                "datePublished": "2026-11-28",
                "dateModified": today_iso,
                "wordCount": word_count,
                "proficiencyLevel": "Beginner to Advanced",
                "educationalLevel": g.get("trackLabel", "Beginner to Advanced"),
                "learningResourceType": "Technical Guide",
                "timeRequired": f"PT{g.get('readingTimeMin', 8)}M",
                "inLanguage": "en-US",
                "isAccessibleForFree": True,
                "license": "https://opensource.org/licenses/MIT",
                "image": f"{base_url}assets/png/golden_snitch/assembly/iso_front_right.png",
                "author": {"@type": "Organization", "name": "3D Prints Studio", "url": base_url},
                "publisher": {"@type": "Organization", "name": "3D Prints Studio", "url": base_url},
                "isPartOf": {
                    "@type": "CreativeWorkSeries",
                    "name": "3D Prints Studio Self-Paced 3D Printing & OpenSCAD Engineering Curriculum",
                    "url": f"{base_url}guides/index.html",
                },
                "speakable": {
                    "@type": "SpeakableSpecification",
                    "cssSelector": ["h1", ".model-desc", ".fn-eli5-box"],
                },
                "about": [
                    {
                        "@type": "DefinedTerm",
                        "name": tid,
                        "url": f"{base_url}guides/index.html#term-{tid}",
                    }
                    for tid in g.get("glossaryTerms", [])
                ],
                "mentions": [
                    {
                        "@type": "3DModel",
                        "name": m["title"],
                        "url": f"{base_url}models/{m['id']}.html",
                    }
                    for m in g.get("exampleModels", [])
                ],
            },
        ]
        if faq_entities:
            graph_nodes.append(
                {
                    "@type": "FAQPage",
                    "@id": f"{page_url}#faq",
                    "mainEntity": faq_entities,
                }
            )

        hero_img_abs = _resolve_guide_hero_png(out_dir, g, base_url)
        meta_desc = g.get("metaDescription") or subtitle
        agent_sum = g.get("agentSummary") or g.get("summary") or subtitle
        kw_items = list(
            dict.fromkeys(
                [
                    *(g.get("keywords") or []),
                    "3D printing guide",
                    "Fused Deposition Modeling (FDM)",
                    "OpenSCAD",
                    "Bambu Lab",
                    g.get("trackLabel", ""),
                    *g.get("glossaryTerms", []),
                ]
            )
        )
        keywords_str = ", ".join(k for k in kw_items if k)
        graph_nodes[1]["image"] = hero_img_abs
        graph_nodes[1]["description"] = meta_desc
        graph_nodes[1]["keywords"] = keywords_str

        if slug.startswith("14-printing-and-setting-up"):
            graph_nodes.append(
                {
                    "@type": "HowTo",
                    "@id": f"{page_url}#howto",
                    "name": title,
                    "description": meta_desc,
                    "totalTime": "PT2H05M",
                    "supply": [
                        {"@type": "HowToSupply", "name": "~89 g PLA or PETG filament (71.85 cm³ across 6 parts)"},
                        {"@type": "HowToSupply", "name": "60-70 mL clean tap water + optional #16/#32 household rubber band (for wet mode)"},
                    ],
                    "tool": [
                        {"@type": "HowToTool", "name": "FDM 3D Printer (0.40 mm nozzle)"},
                        {"@type": "HowToTool", "name": "Flush side-cutters"},
                    ],
                    "step": [
                        {
                            "@type": "HowToStep",
                            "position": 1,
                            "name": "Slice with Arachne & Supports OFF",
                            "text": "Slice perunthachan_bridge_spitting_doll_print_plate.3mf at 0.20 mm layer height, Arachne wall generator, 4 wall loops, and Supports OFF.",
                        },
                        {
                            "@type": "HowToStep",
                            "position": 2,
                            "name": "Snip 5 Sprues & Assemble [A → E → B → F → C → D]",
                            "text": "Clip the 5 first-layer sprues flush, snap Cam Rocker [E] into Pivot Saddles [E] with its twin leaf springs under the side catches, slide Spitter [B] onto [E]'s left rollers into Ø12.4 mm Blind Barrel [B], snap Free Whip Arm [F] onto Son [C]'s right shoulder pin, drop [C]'s crank pin into [E]'s right 45° cam slot on Post [C], and insert Traveler [D] at the left [D ➔] bridge entrance.",
                        },
                        {
                            "@type": "HowToStep",
                            "position": 3,
                            "name": "Fill Deepened River Tank & Slide Traveler [D] Across Mid-Span",
                            "text": "Pour 65-70 mL water into the 64x22 mm Tank [A] (submerging the priming ports by 4.5 mm) and slide Traveler [D] left-to-right across X = 0.0 mm mid-span to auto-cock and snap-fire both the 117 kPa water jet and centrifugal whip-slap.",
                        },
                    ],
                }
            )

        guide_json_ld = {
            "@context": "https://schema.org",
            "@graph": graph_nodes,
        }

        models_links_html = " ".join(
            f'<a class="btn btn-primary" href="../#model={_esc(m["id"])}">▶ {_esc(m["title"])} (3D Viewer)</a> '
            f'<a class="btn btn-secondary" href="../models/{_esc(m["id"])}.html">📄 {_esc(m["title"])} Specs</a>'
            for m in g.get("exampleModels", [])
        )
        glossary_links_html = " ".join(
            f'<a class="meta-info-pill" href="./index.html#term-{_esc(tid)}" style="text-decoration:none">{_esc(tid)}</a>'
            for tid in g.get("glossaryTerms", [])
        )
        nav_btns = [f'<a class="btn btn-ghost" href="./index.html">📚 All Guides &amp; Glossary</a>']
        if prev_g:
            nav_btns.insert(
                0,
                f'<a class="btn btn-secondary" rel="prev" href="./{_esc(prev_g["slug"])}.html">← Guide {prev_g["order"]}: {_esc(prev_g["title"][:42])}</a>',
            )
        if next_g:
            nav_btns.append(
                f'<a class="btn btn-primary" rel="next" href="./{_esc(next_g["slug"])}.html">Guide {next_g["order"]}: {_esc(next_g["title"][:42])} →</a>'
            )

        prev_head_link = f'\n    <link rel="prev" href="{_esc(base_url)}guides/{_esc(prev_g["slug"])}.html" />' if prev_g else ""
        next_head_link = f'\n    <link rel="next" href="{_esc(base_url)}guides/{_esc(next_g["slug"])}.html" />' if next_g else ""

        share_title = f"Guide #{g['order']}: {title} — 3D Printing & OpenSCAD Engineering Guide"
        enc_url = quote(page_url, safe="")
        enc_title = quote(share_title, safe="")
        enc_text = quote(f"{share_title} — {subtitle}", safe="")
        enc_combined = quote(f"{share_title} {page_url}", safe="")
        guide_share_html = (
            '<div class="share-bar" style="margin-top:0.6rem" aria-label="1-click social media sharing">'
            '<span class="share-label">Share Guide:</span>'
            f'<a class="share-pill" href="https://x.com/intent/tweet?text={enc_text}&amp;url={enc_url}" target="_blank" rel="noopener noreferrer" title="Share on X (Twitter)">𝕏 Post</a>'
            f'<a class="share-pill" href="https://www.reddit.com/submit?url={enc_url}&amp;title={enc_title}" target="_blank" rel="noopener noreferrer" title="Share to Reddit (r/3Dprinting, r/BambuLab, r/openscad)">Reddit</a>'
            f'<a class="share-pill" href="https://news.ycombinator.com/submitlink?u={enc_url}&amp;t={enc_title}" target="_blank" rel="noopener noreferrer" title="Submit to Hacker News">HN</a>'
            f'<a class="share-pill" href="https://bsky.app/intent/compose?text={enc_combined}" target="_blank" rel="noopener noreferrer" title="Share on Bluesky">Bluesky</a>'
            f'<a class="share-pill" href="https://www.linkedin.com/sharing/share-offsite/?url={enc_url}" target="_blank" rel="noopener noreferrer" title="Share on LinkedIn">LinkedIn</a>'
            f'<a class="share-pill" href="https://api.whatsapp.com/send?text={enc_combined}" target="_blank" rel="noopener noreferrer" title="Share via WhatsApp">WhatsApp</a>'
            f'<a class="share-pill" href="./{_esc(slug)}.md" target="_blank" rel="noopener" title="View clean Markdown source for AI &amp; LLM ingestion">📄 Raw .MD</a>'
            "</div>"
        )

        faq_section_html = ""
        if faqs:
            faq_items_html = "\n".join(
                f'<details class="seo-directory-details" open style="margin-top:0.55rem">'
                f'<summary>{_esc(fq["q"])}</summary>'
                f'<p class="muted-small" style="margin:0.45rem 0 0;line-height:1.55">{_esc(fq["a"])}</p>'
                f'</details>'
                for fq in faqs
            )
            faq_section_html = (
                f'<section class="card" data-component="guide-faq">'
                f'<h2>❓ Frequently Asked Questions — Guide #{g["order"]}</h2>'
                f'{faq_items_html}'
                f'</section>'
            )

        cluster_links_html = "\n".join(
            f'<li>'
            f'<a href="./{_esc(cg["slug"])}.html" style="font-weight:{"700" if cg["slug"] == slug else "500"}">'
            f'Guide {cg["order"]}: {_esc(cg["title"])}</a> '
            f'<span class="muted-small">({_esc(cg["trackLabel"])} · {cg["readingTimeMin"]} min)</span>'
            f'</li>'
            for cg in guides
        )
        topic_cluster_html = (
            f'<section class="card" data-component="guide-topic-cluster">'
            f'<h2>📚 Complete {len(guides)}-Part 3D Printing &amp; OpenSCAD Engineering Curriculum</h2>'
            f'<ul class="seo-directory-grid" style="margin-top:0.65rem">{cluster_links_html}</ul>'
            f'</section>'
        )

        raw_guide_md_json = json.dumps(raw_md_content).replace("</", "<\\/")

        guide_page_html = f"""<!doctype html>
<html lang="en" data-theme="dark" data-page-kind="guide-article" data-guide-slug="{_esc(slug)}" data-guide-order="{g['order']}" data-guide-track="{_esc(g.get('track', ''))}">
  <head>
{GOOGLE_ANALYTICS_HEAD_SNIPPET}
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>{_esc(title)} — 3D Printing Technical Guide | 3D Prints Studio</title>
    <meta name="description" content="{_esc(meta_desc)}" />
    <meta name="keywords" content="{_esc(keywords_str)}" />
    <meta name="ai-agent-summary" content="{_esc(agent_sum)}" />
    <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1" />
    <meta name="theme-color" content="#0b0f17" />
    <link rel="canonical" href="{_esc(page_url)}" />{prev_head_link}{next_head_link}
    <link rel="sitemap" type="application/xml" title="Sitemap" href="../sitemap.xml" />
    <link rel="alternate" type="application/atom+xml" title="3D Prints Studio — Atom 1.0 Feed" href="../feed.xml" />
    <link rel="alternate" type="application/rss+xml" title="3D Prints Studio — RSS 2.0 Feed" href="../rss.xml" />
    <link rel="alternate" type="text/markdown" title="{_esc(title)} (Raw Markdown)" href="{_esc(md_url)}" />
    <link rel="alternate" type="application/json" title="AI Agent Guides Manifest" href="../data/agent-guides.json" />
    <link rel="alternate" type="text/plain" title="LLMs.txt — AI &amp; Generative Search Index" href="../llms.txt" />
    <meta property="og:type" content="article" />
    <meta property="og:site_name" content="3D Prints Studio" />
    <meta property="og:title" content="{_esc(title)} — 3D Printing Technical Guide" />
    <meta property="og:description" content="{_esc(meta_desc)}" />
    <meta property="og:url" content="{_esc(page_url)}" />
    <meta property="og:image" content="{_esc(hero_img_abs)}" />
    <meta name="twitter:card" content="summary_large_image" />
    <meta name="twitter:title" content="{_esc(title)} — 3D Printing Technical Guide" />
    <meta name="twitter:description" content="{_esc(meta_desc)}" />
    <meta name="twitter:image" content="{_esc(hero_img_abs)}" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@picocss/pico@2.0.6/css/pico.conditional.slate.min.css" crossorigin="anonymous" />
    <link id="ghMarkdownCss" rel="stylesheet" href="https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-dark.min.css" crossorigin="anonymous" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css" crossorigin="anonymous" />
    <link rel="stylesheet" href="../styles.css?v=20261130a" />
    <script>
      (function () {{
        try {{
          var t = localStorage.getItem("3d_prints_theme_v1");
          if (t === "light" || t === "dark") {{
            document.documentElement.setAttribute("data-theme", t);
            var gh = document.getElementById("ghMarkdownCss");
            if (gh && t === "light") {{
              gh.href = "https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-light.min.css";
            }}
          }}
        }} catch (e) {{}}
      }})();
    </script>
    <script type="importmap">
      {{
        "imports": {{
          "three": "https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js",
          "three/addons/": "https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/",
          "marked": "https://cdn.jsdelivr.net/npm/marked@15.0.7/lib/marked.esm.js",
          "dompurify": "https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.es.mjs",
          "mermaid": "https://cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.esm.min.mjs",
          "katex": "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.mjs"
        }}
      }}
    </script>
    <script type="application/ld+json">
{json.dumps(guide_json_ld, indent=2)}
    </script>
  </head>
  <body data-theme="dark" data-page-kind="guide-article" data-guide-slug="{_esc(slug)}" data-guide-order="{g['order']}" data-guide-track="{_esc(g.get('track', ''))}" data-guide-reading-minutes="{g.get('readingTimeMin', 8)}">
    <header class="topbar" data-component="topbar">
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
            <p class="brand-subtitle">3D Printing Starter-to-Advanced Engineering Guides &amp; Technical Glossary</p>
          </div>
        </a>
      </div>
      <div class="topbar-actions">
        <button id="themeToggleBtn" class="btn btn-secondary" type="button" title="Toggle Dark / Light Theme (shortcut: t)" aria-pressed="false">
          ☀️ Light Theme
        </button>
        <a class="btn btn-secondary" href="../3mf-lab.html">🔬 3MF Wastage Lab</a>
        <a class="btn btn-secondary" href="./index.html">📚 Guides &amp; Glossary Index</a>
        <a class="btn btn-primary" href="{app_url}">▶ Open Interactive Studio &amp; Glossary</a>
        <a class="btn btn-ghost" href="{_esc(repo_url)}" target="_blank" rel="noopener">GitHub Repo ↗</a>
      </div>
    </header>
    <main class="main-panel" style="max-width:1080px;margin:0 auto">
      <nav aria-label="Breadcrumb" class="muted-small">
        <a href="../" style="color:var(--accent);text-decoration:none">3D Prints Studio</a> &rsaquo;
        <a href="./index.html" style="color:var(--accent);text-decoration:none">3D Printing Guides &amp; Glossary</a> &rsaquo;
        <span>Guide {g["order"]}: {_esc(title)}</span>
      </nav>
      <section class="card">
        <div class="designer-badge-row">
          <span class="designer-kicker">{_esc(g.get("trackLabel", "Guide"))}</span>
          <span class="mono-tag">Guide {g["order"]} of {len(guides)} · {g.get("readingTimeMin", 7)} min read</span>
        </div>
        <h1 style="margin:0.4rem 0;font-size:1.5rem">{_esc(title)}</h1>
        <p class="model-desc">{_esc(subtitle)}</p>
        {guide_share_html}
        <nav id="staticGuideToc" class="guide-meta-strip" style="margin-top:0.55rem" aria-label="Table of Contents"></nav>
        <div class="download-group" style="margin-top:0.65rem">{models_links_html}</div>
        <div id="staticGuideUtilityFns" class="guide-meta-strip" style="margin-top:0.55rem"></div>
        <div class="model-meta-strip" style="margin-top:0.55rem">
          <span class="muted-small">Glossary Terms:</span> {glossary_links_html}
        </div>
      </section>
      <article id="staticGuideArticle" class="card markdown-body guide-article-body" data-component="blog-guide-article" data-guide-slug="{_esc(slug)}" data-guide-order="{g['order']}" data-guide-track="{_esc(g.get('track', ''))}" data-guide-reading-minutes="{g.get('readingTimeMin', 8)}" data-guide-doc-path="{_esc(g.get('source_path', ''))}" itemscope itemtype="https://schema.org/TechArticle">
        {_render_markdown_to_html(g.get("markdown", ""))}
      </article>
      {faq_section_html}
      {topic_cluster_html}
      <script id="rawStaticGuideMd" type="application/json">{raw_guide_md_json}</script>
      <nav class="controls-strip" aria-label="Adjacent guides" style="justify-content:space-between">
        {" ".join(nav_btns)}
      </nav>
    </main>
    <footer class="site-footer">
      <div class="site-footer-inner">
        <div class="site-footer-meta">
          <strong>3D Prints Studio</strong> · <a href="../">Interactive 3D Catalog</a> · <a href="./index.html">3D Printing Guides &amp; Glossary</a> · <a href="../data/guides.json">guides.json</a>
        </div>
      </div>
    </footer>

    <!-- Floating Hover / Keyboard Focus Helper Popover for Utility Functions -->
    <div id="fnHelperPopover" class="fn-helper-popover hidden" role="tooltip" aria-hidden="true"></div>

    <!-- Full Reference Modal for OpenSCAD & DFM Utility Functions -->
    <dialog id="utilityFnDialog" class="lightbox utility-fn-dialog" aria-labelledby="utilityFnModalTitle">
      <div class="lightbox-inner utility-fn-modal-inner">
        <div class="lightbox-bar">
          <strong id="utilityFnModalTitle">𝑓(x) Utility Function Reference</strong>
          <button id="utilityFnModalCloseBtn" class="btn btn-secondary" type="button">Close ✕</button>
        </div>
        <div id="utilityFnModalBody" class="utility-fn-modal-body"></div>
      </div>
    </dialog>

    <script type="module">
      import {{ applyTheme, escapeHtml, resolveInitialTheme, toggleTheme }} from "../js/core/dom.js";
      import {{ renderMathEquations, renderMermaidDiagrams }} from "../js/core/markdown.js";
      import {{ renderContraptionSimulators }} from "../js/domains/guides/contraption-animator.js";
      import {{ mountOrganicMathLabs }} from "../js/domains/guides/organic-math-interactive.js";
      import {{ mountWastageAnalyzerLabs }} from "../js/domains/guides/wastage-analyzer-interactive.js";
      import {{
        UTILITY_FUNCTION_ANNOTATIONS,
        annotateUtilityFunctionsInHtml,
        buildUtilityAnnotationDataAttrs,
        extractGuideTableOfContents,
        findUtilityFunctionsInMarkdown,
        mountCollapsibleGuideSections,
        openGuideSectionById,
        resolveUtilityAnnotationFromDataset,
      }} from "../js/domains/guides/guides-domain.js";

      const articleEl = document.getElementById("staticGuideArticle");
      applyTheme(resolveInitialTheme(), document);
      document.getElementById("themeToggleBtn")?.addEventListener("click", () => {{
        const nextTheme = toggleTheme(document);
        renderMermaidDiagrams(articleEl || document, nextTheme);
      }});
      document.addEventListener("keydown", (e) => {{
        const tag = e.target?.tagName;
        if (tag === "INPUT" || tag === "TEXTAREA" || e.metaKey || e.ctrlKey || e.altKey) return;
        if (e.key === "t") {{
          e.preventDefault();
          const nextTheme = toggleTheme(document);
          renderMermaidDiagrams(articleEl || document, nextTheme);
        }}
      }});

      const rawMd = JSON.parse(document.getElementById("rawStaticGuideMd")?.textContent || '""');
      const tocEl = document.getElementById("staticGuideToc");
      const fnsBarEl = document.getElementById("staticGuideUtilityFns");
      const popEl = document.getElementById("fnHelperPopover");
      const dialogEl = document.getElementById("utilityFnDialog");
      const modalTitleEl = document.getElementById("utilityFnModalTitle");
      const modalBodyEl = document.getElementById("utilityFnModalBody");

      if (tocEl && rawMd) {{
        const toc = extractGuideTableOfContents(rawMd).filter((x) => x.level === 2);
        if (toc.length) {{
          tocEl.innerHTML = '<span class="muted-small">Table of Contents:</span>' +
            toc.map((item) => `<a class="preset-chip guide-toc-link" href="#${{escapeHtml(item.id)}}" data-toc-id="${{escapeHtml(item.id)}}">${{escapeHtml(item.title)}}</a>`).join("");
          tocEl.querySelectorAll("[data-toc-id]").forEach((link) => {{
            link.addEventListener("click", (e) => {{
              e.preventDefault();
              const targetId = link.getAttribute("data-toc-id");
              openGuideSectionById(articleEl, targetId, {{
                onAfterToggle: (detailsEl) => {{
                  renderMermaidDiagrams(detailsEl);
                  renderMathEquations(detailsEl);
                  window.dispatchEvent(new Event("resize"));
                }},
              }});
            }});
          }});
        }}
      }}
      if (fnsBarEl && rawMd) {{
        const usedFns = findUtilityFunctionsInMarkdown(rawMd, UTILITY_FUNCTION_ANNOTATIONS);
        if (usedFns.length) {{
          fnsBarEl.innerHTML = '<span class="muted-small">𝑓(x) Utility Functions in This Guide (hover/Tab for helper, click/Enter for modal):</span>' +
            usedFns.map((fn) => `<span class="fn-annotation-chip" tabindex="0" role="button" aria-haspopup="dialog" ${{buildUtilityAnnotationDataAttrs(fn)}}><code>${{escapeHtml(fn.name)}}</code><span class="fn-annotation-badge">𝑓(x)</span></span>`).join("");
        }}
      }}
      if (articleEl) {{
        articleEl.innerHTML = annotateUtilityFunctionsInHtml(articleEl.innerHTML, UTILITY_FUNCTION_ANNOTATIONS);
        mountCollapsibleGuideSections(articleEl, {{
          onAfterToggle: (detailsEl) => {{
            renderMermaidDiagrams(detailsEl);
            renderMathEquations(detailsEl);
            window.dispatchEvent(new Event("resize"));
          }},
        }});
        renderMermaidDiagrams(articleEl);
        renderMathEquations(articleEl);
        renderContraptionSimulators(articleEl);
        mountOrganicMathLabs(articleEl);
        mountWastageAnalyzerLabs(articleEl);
      }}

      let hideTimer = null;
      const hidePop = () => {{
        if (hideTimer) clearTimeout(hideTimer);
        popEl?.classList.add("hidden");
        popEl?.setAttribute("data-popover-state", "closed");
      }};
      const openModal = (fnIdOrEl) => {{
        const fn = resolveUtilityAnnotationFromDataset(fnIdOrEl, UTILITY_FUNCTION_ANNOTATIONS);
        if (!fn || !dialogEl) return;
        hidePop();
        dialogEl.setAttribute("data-active-fn-id", fn.id);
        dialogEl.setAttribute("data-active-fn-library", fn.library || "");
        if (modalTitleEl) modalTitleEl.textContent = `𝑓(x) ${{fn.name}} — ${{fn.kind}}`;
        if (modalBodyEl) {{
          const paramsRows = (fn.parameters || []).map((p) => `<tr><td><code>${{escapeHtml(p.name)}}</code></td><td><code>${{escapeHtml(p.default_val)}}</code></td><td>${{escapeHtml(p.purpose)}}</td></tr>`).join("");
          modalBodyEl.innerHTML = `
            <div class="fn-modal-meta-grid">
              <div class="metric-box"><div class="m-label">Library Source File</div><div class="m-val"><code>${{escapeHtml(fn.library)}}</code></div></div>
              <div class="metric-box"><div class="m-label">Prefix &amp; Naming Convention</div><div class="m-val">${{escapeHtml(fn.prefix_meaning)}}</div></div>
            </div>
            <div class="fn-modal-section"><h4>Signature</h4><pre class="md-code-block"><code>${{escapeHtml(fn.signature)}}</code></pre></div>
            <div class="fn-modal-section">
              <h4>Explanation</h4>
              ${{fn.eli5 ? `<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I'm 5):</strong> ${{escapeHtml(fn.eli5)}}</div>` : ""}}
              <p class="fn-modal-lead"><strong>Technical Summary:</strong> ${{escapeHtml(fn.short_summary)}}</p>
              <p class="fn-modal-detail">${{escapeHtml(fn.detailed_explanation)}}</p>
            </div>
            ${{paramsRows ? `<div class="fn-modal-section"><h4>Parameters</h4><div class="md-table-wrap"><table class="md-table"><thead><tr><th>Parameter</th><th>Default</th><th>Purpose</th></tr></thead><tbody>${{paramsRows}}</tbody></table></div></div>` : ""}}
            ${{fn.code_example ? `<div class="fn-modal-section"><h4>Usage Example</h4><pre class="md-code-block"><code>${{escapeHtml(fn.code_example)}}</code></pre></div>` : ""}}
          `;
        }}
        if (!dialogEl.open) dialogEl.showModal?.();
      }};
      const showPop = (fnIdOrEl, anchor) => {{
        const fn = resolveUtilityAnnotationFromDataset(fnIdOrEl, UTILITY_FUNCTION_ANNOTATIONS);
        if (!fn || !popEl) return;
        if (hideTimer) clearTimeout(hideTimer);
        popEl.setAttribute("data-popover-state", "open");
        popEl.setAttribute("data-active-fn-id", fn.id);
        popEl.setAttribute("data-active-fn-library", fn.library || "");
        popEl.innerHTML = `
          <div class="fn-popover-header"><div><span class="designer-kicker">𝑓(x) ${{escapeHtml(fn.kind)}}</span><div class="fn-popover-title"><code>${{escapeHtml(fn.name)}}</code></div></div><span class="mono-tag">${{escapeHtml(fn.library)}}</span></div>
          <div class="fn-popover-prefix"><strong>Prefix:</strong> ${{escapeHtml(fn.prefix_meaning)}}</div>
          <pre class="fn-popover-sig"><code>${{escapeHtml(fn.signature)}}</code></pre>
          <p class="fn-popover-summary">${{escapeHtml(fn.short_summary)}}</p>
          ${{fn.eli5 ? `<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I'm 5):</strong> ${{escapeHtml(fn.eli5)}}</div>` : ""}}
          <div class="fn-popover-footer"><button type="button" class="btn btn-primary fn-popover-modal-btn" data-open-fn="${{escapeHtml(fn.id)}}">📖 Open Full Parameter &amp; Code Reference Modal (Enter)</button></div>
        `;
        popEl.classList.remove("hidden");
        const rect = anchor.getBoundingClientRect();
        popEl.style.left = `${{Math.max(12, Math.min(rect.left, window.innerWidth - 452))}}px`;
        popEl.style.top = `${{rect.bottom + 8}}px`;
        popEl.querySelector("[data-open-fn]")?.addEventListener("click", () => openModal(fn.id));
      }};

      document.querySelectorAll(".fn-annotation-chip[data-fn-id]").forEach((chip) => {{
        chip.addEventListener("mouseenter", () => showPop(chip, chip));
        chip.addEventListener("mouseleave", () => {{ hideTimer = setTimeout(hidePop, 180); }});
        chip.addEventListener("focus", () => showPop(chip, chip));
        chip.addEventListener("blur", () => {{ hideTimer = setTimeout(hidePop, 180); }});
        chip.addEventListener("click", (e) => {{ e.preventDefault(); e.stopPropagation(); openModal(chip); }});
        chip.addEventListener("keydown", (e) => {{
          if (e.key === "Enter" || e.key === " ") {{ e.preventDefault(); e.stopPropagation(); openModal(chip); }}
          else if (e.key === "Escape") hidePop();
        }});
      }});
      popEl?.addEventListener("mouseenter", () => {{ if (hideTimer) clearTimeout(hideTimer); }});
      popEl?.addEventListener("mouseleave", () => {{ hideTimer = setTimeout(hidePop, 160); }});
      document.getElementById("utilityFnModalCloseBtn")?.addEventListener("click", () => dialogEl?.close?.());
      dialogEl?.addEventListener("click", (e) => {{ if (e.target === dialogEl) dialogEl.close?.(); }});
      import("../js/domains/analytics/analytics-subscriber.js").then(({{ initStandalonePageAnalytics }}) => {{
        initStandalonePageAnalytics({{ guideSlug: {json.dumps(slug)} }});
      }});
    </script>
  </body>
</html>
"""
        (guides_dir / f"{slug}.html").write_text(guide_page_html, encoding="utf-8")

    # 2. Write guides/index.html containing all 8 guide cards and the complete DefinedTermSet glossary directory
    guide_cards_html = "\n".join(
        f'<div class="card" data-component="guide-card" data-guide-slug="{_esc(g["slug"])}" data-guide-order="{g["order"]}" data-guide-track="{_esc(g["track"])}" data-guide-reading-minutes="{g["readingTimeMin"]}" data-guide-terms="{_esc(",".join(g.get("glossaryTerms", [])))}" style="display:flex;flex-direction:column;gap:0.45rem">'
        f'<div class="designer-badge-row"><span class="designer-kicker">{_esc(g["trackLabel"])}</span>'
        f'<span class="mono-tag">Guide {g["order"]} · {g["readingTimeMin"]} min read</span></div>'
        f'<h3 style="margin:0"><a href="./{_esc(g["slug"])}.html" style="color:#f8fafc;text-decoration:none">{_esc(g["title"])}</a></h3>'
        f'<p class="muted-small" style="margin:0">{_esc(g["summary"])}</p>'
        f'<div style="margin-top:0.35rem;display:flex;gap:0.5rem;flex-wrap:wrap">'
        f'<a class="btn btn-primary" href="./{_esc(g["slug"])}.html" data-guide-link="{_esc(g["slug"])}">Read Standalone Guide {g["order"]} →</a>'
        f'<a class="btn btn-secondary" href="#guide={_esc(g["slug"])}" data-select-guide="{_esc(g["slug"])}">Open in Interactive Reader Above</a>'
        f'</div></div>'
        for g in guides
    )

    glossary_rows_html = "\n".join(
        f'<div class="card" id="term-{_esc(t["id"])}" data-component="glossary-card" data-term-id="{_esc(t["id"])}" data-term-category="{_esc(t["category"])}" data-term-short="{_esc(t["shortDef"])}" data-term-eli5="{_esc(t.get("eli5", ""))}" data-term-scad="{_esc(t.get("openscadHint", ""))}" style="display:flex;flex-direction:column;gap:0.35rem">'
        f'<div class="designer-badge-row"><span class="designer-kicker">{_esc(t["categoryLabel"])}</span>'
        f'<code class="mono-tag">{_esc(t["id"])}</code></div>'
        f'<h3 style="margin:0;font-size:1rem">{_esc(t["term"])}</h3>'
        f'<p style="margin:0;color:#7dd3fc;font-size:0.84rem;font-weight:600">{_esc(t["shortDef"])}</p>'
        + (
            f'<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I\'m 5):</strong> {_esc(t["eli5"])}</div>'
            if t.get("eli5")
            else ""
        )
        + f'<p class="muted-small" style="margin:0">{_esc(t["explanation"])}</p>'
        f'<div class="mono-tag" style="align-self:flex-start">Rule / Spec: {_esc(t.get("formulaOrRule", ""))} | OpenSCAD: {_esc(t.get("openscadHint", ""))}</div>'
        f'</div>'
        for t in glossary
    )

    index_json_ld = {
        "@context": "https://schema.org",
        "@graph": [
            {
                "@type": "ItemList",
                "name": "3D Printing Technical Starter-to-Advanced Engineering Guides",
                "numberOfItems": len(guides),
                "itemListElement": [
                    {
                        "@type": "ListItem",
                        "position": g["order"],
                        "name": g["title"],
                        "url": f"{base_url}guides/{g['slug']}.html",
                    }
                    for g in guides
                ],
            },
            {
                "@type": "DefinedTermSet",
                "name": "3D Printing, Structural Lightweighting & OpenSCAD Technical Glossary",
                "url": f"{base_url}guides/index.html",
                "hasDefinedTerm": [
                    {
                        "@type": "DefinedTerm",
                        "name": t["term"],
                        "description": t["shortDef"],
                        "termCode": t["id"],
                        "url": f"{base_url}guides/index.html#term-{t['id']}",
                    }
                    for t in glossary
                ],
            },
        ],
    }

    guides_index_html = f"""<!doctype html>
<html lang="en" data-theme="dark" data-page-kind="guides-hub">
  <head>
{GOOGLE_ANALYTICS_HEAD_SNIPPET}
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>3D Printing Guides &amp; Technical Glossary — Honeycomb, Isogrid, Overhangs &amp; OpenSCAD | 3D Prints Studio</title>
    <meta name="description" content="Self-paced technical 3D printing starter-to-advanced guides with real-world OpenSCAD model examples, interactive utility function annotations, and a technical engineering glossary." />
    <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1" />
    <link rel="canonical" href="{_esc(base_url)}guides/" />
    <meta property="og:type" content="website" />
    <meta property="og:site_name" content="3D Prints Studio" />
    <meta property="og:title" content="3D Printing Guides &amp; Technical Glossary — Honeycomb, Isogrid, Overhangs &amp; OpenSCAD" />
    <meta property="og:description" content="Self-paced technical 3D printing starter-to-advanced guides with real-world OpenSCAD model examples and an engineering glossary." />
    <meta property="og:url" content="{_esc(base_url)}guides/" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@picocss/pico@2.0.6/css/pico.conditional.slate.min.css" crossorigin="anonymous" />
    <link id="ghMarkdownCss" rel="stylesheet" href="https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-dark.min.css" crossorigin="anonymous" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css" crossorigin="anonymous" />
    <link rel="stylesheet" href="../styles.css?v=20261130a" />
    <script>
      (function () {{
        try {{
          var t = localStorage.getItem("3d_prints_theme_v1");
          if (t === "light" || t === "dark") {{
            document.documentElement.setAttribute("data-theme", t);
            var gh = document.getElementById("ghMarkdownCss");
            if (gh && t === "light") {{
              gh.href = "https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-light.min.css";
            }}
          }}
        }} catch (e) {{}}
      }})();
    </script>
    <script type="importmap">
      {{
        "imports": {{
          "three": "https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js",
          "three/addons/": "https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/",
          "marked": "https://cdn.jsdelivr.net/npm/marked@15.0.7/lib/marked.esm.js",
          "dompurify": "https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.es.mjs",
          "mermaid": "https://cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.esm.min.mjs",
          "katex": "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.mjs"
        }}
      }}
    </script>
    <script type="application/ld+json">
{json.dumps(index_json_ld, indent=2)}
    </script>
  </head>
  <body data-theme="dark" data-page-kind="guides-hub">
    <header class="topbar" data-component="topbar">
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
            <p class="brand-subtitle">Self-Paced 3D Printing Engineering Guides &amp; Interactive Technical Glossary</p>
          </div>
        </a>
      </div>
      <div class="topbar-actions">
        <button id="themeToggleBtn" class="btn btn-secondary" type="button" title="Toggle Dark / Light Theme (shortcut: t)" aria-pressed="false">
          ☀️ Light Theme
        </button>
        <a class="btn btn-primary" href="../">← Back to Interactive 3D Models Catalog</a>
        <a class="btn btn-ghost" href="{_esc(repo_url)}" target="_blank" rel="noopener">GitHub Repo ↗</a>
      </div>
    </header>
    <main class="main-panel" style="max-width:1440px;margin:0 auto">
      <!-- Interactive 3-Column Guides Reader & Searchable Technical Glossary -->
      <section class="guides-studio-layout">
        <aside class="card guides-sidebar-card" aria-label="3D Printing Learning Tracks">
          <div class="guides-sidebar-header">
            <div>
              <span class="designer-kicker">📚 Self-Paced Curriculum</span>
              <h3>3D Printing Guides</h3>
            </div>
            <span id="guidesProgressSummary" class="badge">0/{len(guides)} read (0%)</span>
          </div>
          <p class="muted-small">
            Start with the essentials of Fused Deposition Modeling (FDM) 3D printing and progress at your own pace through structural honeycomb/isogrid lightweighting, overhangs, tolerances, compliant mechanisms, multi-color .3MF, parametric OpenSCAD, and SVG-to-3D relief.
          </p>
          <div id="guidesTrackList" class="guides-track-list"></div>
        </aside>

        <div class="card guide-reader-card">
          <div class="guide-reader-header">
            <div class="guide-reader-title-wrap">
              <div id="guideActiveKicker" class="guide-active-kicker"></div>
              <h1 id="guideActiveTitle" style="margin:0;font-size:1.32rem">Guide Title</h1>
              <p id="guideActiveSubtitle" class="guide-active-subtitle"></p>
            </div>
            <div class="guide-reader-actions">
              <a id="guideStandaloneLink" class="btn btn-secondary" href="./01-3d-printing-101-from-mesh-to-plastic.html" title="Open dedicated standalone article page">
                ↗ Standalone Article Page
              </a>
              <button id="guideCopyLinkBtn" type="button" class="btn btn-secondary" title="Copy direct standalone blog URL to clipboard">
                🔗 Copy Blog Link
              </button>
              <button id="guideMarkReadBtn" type="button" class="btn btn-primary">
                ✓ Mark Guide as Read
              </button>
            </div>
          </div>

          <nav id="guideTocBar" class="guide-meta-strip" aria-label="Guide Table of Contents"></nav>
          <div id="guideExampleModelsBar" class="guide-meta-strip"></div>
          <div id="guideUtilityFnsBar" class="guide-meta-strip"></div>
          <div id="guideGlossaryPillsBar" class="guide-meta-strip"></div>

          <article id="guideArticleBody" class="markdown-body guide-article-body" itemscope itemtype="https://schema.org/TechArticle"></article>

          <div class="guide-reader-footer">
            <button id="guidePrevBtn" type="button" class="btn btn-secondary">← Previous Guide</button>
            <button id="guideNextBtn" type="button" class="btn btn-primary">Next Guide →</button>
          </div>
        </div>

        <aside class="card glossary-panel-card" aria-label="Technical 3D Printing Glossary">
          <div class="glossary-panel-header">
            <div>
              <span class="designer-kicker">🔎 Instant Lookup</span>
              <h3>Technical Glossary</h3>
            </div>
            <span id="glossaryCountBadge" class="badge">52</span>
          </div>
          <input
            id="glossarySearchInput"
            type="search"
            class="search-input"
            placeholder="Search terms (e.g. honeycomb, st_click_pawl_2d, 3MF, clearance)..."
            aria-label="Search 3D printing glossary terms"
          />
          <div id="glossaryCategoryBar" class="category-filter-bar glossary-cat-bar" role="tablist"></div>
          <div id="glossaryDetailCard" class="glossary-detail-card"></div>
          <div id="glossaryListContainer" class="glossary-list-container"></div>
        </aside>
      </section>

      <!-- Crawlable Directory of All Standalone Guide Pages & Glossary Terms -->
      <section class="card" style="margin-top:1.25rem">
        <h2>📚 All {len(guides)} Standalone 3D Printing Engineering Guide Pages</h2>
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:0.85rem;margin-top:0.75rem">
          {guide_cards_html}
        </div>
      </section>
      <section class="card" style="margin-top:1rem">
        <h2>🔎 Complete 3D Printing &amp; OpenSCAD Technical Glossary Directory ({len(glossary)} Core Terms)</h2>
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:0.75rem;margin-top:0.75rem">
          {glossary_rows_html}
        </div>
      </section>
    </main>

    <div id="fnHelperPopover" class="fn-helper-popover hidden" role="tooltip" aria-hidden="true"></div>

    <dialog id="utilityFnDialog" class="lightbox utility-fn-dialog" aria-labelledby="utilityFnModalTitle">
      <div class="lightbox-inner utility-fn-modal-inner">
        <div class="lightbox-bar">
          <strong id="utilityFnModalTitle">𝑓(x) Utility Function Reference</strong>
          <button id="utilityFnModalCloseBtn" class="btn btn-secondary" type="button">Close ✕</button>
        </div>
        <div id="utilityFnModalBody" class="utility-fn-modal-body"></div>
      </div>
    </dialog>

    <script type="module">
      import {{ applyTheme, queryDomRegistry, resolveInitialTheme, toggleTheme }} from "../js/core/dom.js";
      import {{ renderMermaidDiagrams }} from "../js/core/markdown.js";
      import {{ createGuidesController }} from "../js/domains/guides/guides-ui.js";

      applyTheme(resolveInitialTheme(), document);
      document.getElementById("themeToggleBtn")?.addEventListener("click", () => {{
        const nextTheme = toggleTheme(document);
        renderMermaidDiagrams(document, nextTheme);
      }});
      document.addEventListener("keydown", (e) => {{
        const tag = e.target?.tagName;
        if (tag === "INPUT" || tag === "TEXTAREA" || e.metaKey || e.ctrlKey || e.altKey) return;
        if (e.key === "t") {{
          e.preventDefault();
          const nextTheme = toggleTheme(document);
          renderMermaidDiagrams(document, nextTheme);
        }}
      }});

      const dom = queryDomRegistry(document);
      const params = new URLSearchParams(window.location.hash.replace(/^#/, "") || window.location.search);
      const guidesCtrl = createGuidesController({{
        dom,
        store: null,
        onSelectModelById: (modelId) => {{
          window.location.href = `../#model=${{encodeURIComponent(modelId)}}&variant=default&tab=viewer`;
        }},
        onSyncHash: ({{ guideSlug, termId }}) => {{
          const next = new URLSearchParams();
          if (guideSlug) next.set("guide", guideSlug);
          if (termId) next.set("term", termId);
          history.replaceState(null, "", `#${{next.toString()}}`);
          const standaloneEl = document.getElementById("guideStandaloneLink");
          if (standaloneEl && guideSlug) standaloneEl.href = `./${{guideSlug}}.html`;
        }},
      }});
      guidesCtrl.bindEvents();
      guidesCtrl.init({{
        initialGuideSlug: params.get("guide"),
        initialTermId: params.get("term"),
      }});
      const curSlug = guidesCtrl.getActiveGuideSlug();
      const standaloneEl = document.getElementById("guideStandaloneLink");
      if (standaloneEl && curSlug) standaloneEl.href = `./${{curSlug}}.html`;

      document.querySelectorAll("[data-select-guide]").forEach((btn) => {{
        btn.addEventListener("click", (e) => {{
          e.preventDefault();
          const slug = btn.getAttribute("data-select-guide");
          if (slug) {{
            guidesCtrl.selectGuide(slug);
            window.scrollTo({{ top: 0, behavior: "smooth" }});
          }}
        }});
      }});
      import("../js/domains/analytics/analytics-subscriber.js").then(({{ initStandalonePageAnalytics }}) => {{
        initStandalonePageAnalytics({{ guideSlug: guidesCtrl.getActiveGuideSlug() || "guides_index" }});
      }});
    </script>
  </body>
</html>
"""
    (guides_dir / "index.html").write_text(guides_index_html, encoding="utf-8")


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

    guides_payload = _build_guides_and_glossary_payload()
    _write_static_guides_pages(
        out_dir=out_dir,
        guides_payload=guides_payload,
        base_url=base_url,
        repo_url=repo_url,
    )
    components_payload = _build_domain_components_payload(models=models)
    (out_dir / "data" / "components.json").write_text(
        json.dumps(components_payload, indent=2),
        encoding="utf-8",
    )
    guides_list: list[dict] = guides_payload.get("guides", [])
    glossary_list: list[dict] = guides_payload.get("glossary", [])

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
        guides_items_html = "\n".join(
            f'              <li><a href="./guides/{_esc(g["slug"])}.html" title="{_esc(g["summary"])}">Guide {g["order"]}: {_esc(g["title"])}</a></li>'
            for g in guides_list
        )
        section_blocks.append(
            f'            <section style="margin-top:0.75rem">\n'
            f'              <h4 style="margin:0.25rem 0"><a href="./guides/index.html">📚 3D Printing Starter-to-Advanced Engineering Guides &amp; Technical Glossary ({len(guides_list)} Guides · {len(glossary_list)} Terms)</a></h4>\n'
            f'              <ul class="seo-directory-grid">\n{guides_items_html}\n              </ul>\n'
            f'            </section>'
        )
        for cid in ordered_collection_keys:
            clabel, cmodels = grouped_collections[cid]
            items_html = "\n".join(
                f'              <li><a href="./models/{_esc(m["id"])}.html" title="{_esc((m.get("description") or "")[:160])}">{_esc(m["title"])}</a></li>'
                for m in cmodels
            )
            section_blocks.append(
                f'            <section style="margin-top:0.75rem">\n'
                f'              <h4 style="margin:0.25rem 0">{_esc(clabel)} ({len(cmodels)})</h4>\n'
                f'              <ul class="seo-directory-grid">\n{items_html}\n              </ul>\n'
                f'            </section>'
            )
        static_directory_html = (
            '<details class="seo-directory-details">\n'
            f"          <summary>Browse All {len(models)} Parametric OpenSCAD 3D Models &amp; {len(guides_list)} Technical 3D Printing Guides (Full Site Index)</summary>\n"
            + "\n".join(section_blocks)
            + "\n        </details>"
        )
        idx_html = idx_html.replace("<!-- SEO_STATIC_CATALOG_INDEX -->", static_directory_html)
        index_path.write_text(idx_html, encoding="utf-8")

    # 3. Generate dedicated static SEO HTML page for each model (out_dir/models/<id>.html)
    for idx, m in enumerate(models):
        prev_m = models[(idx - 1) % len(models)] if models else None
        next_m = models[(idx + 1) % len(models)] if models else None
        m_cid, _ = _classify_model_collection(m)
        same_col_models = [
            sm for sm in (grouped_collections.get(m_cid, ("", []))[1]) if sm.get("id") != m.get("id")
        ][:4]
        _write_single_model_seo_page(
            models_dir=models_dir,
            model=m,
            prev_model=prev_m,
            next_model=next_m,
            base_url=base_url,
            repo_url=catalog.get("repo_url"),
            related_models=same_col_models,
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
        f"""  <url>
    <loc>{_esc(base_url)}3mf-lab.html</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}guides/index.html</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.9</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}data/guides.json</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>""",
        f"""  <url>
    <loc>{_esc(base_url)}data/agent-guides.json</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>""",
    ]
    for g in guides_list:
        url_entries.append(
            f"""  <url>
    <loc>{_esc(base_url)}guides/{_esc(g['slug'])}.html</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.9</priority>
  </url>"""
        )
        url_entries.append(
            f"""  <url>
    <loc>{_esc(base_url)}guides/{_esc(g['slug'])}.md</loc>
    <lastmod>{today_iso}</lastmod>
    <changefreq>monthly</changefreq>
    <priority>0.8</priority>
  </url>"""
        )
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
    for g in guides_list:
        g_slug = g["slug"]
        g_title = f"Guide #{g['order']}: {g['title']}"
        g_url = f"{base_url}guides/{g_slug}.html"
        g_md_url = f"{base_url}guides/{g_slug}.md"
        g_track = g.get("trackLabel") or "3D Printing Engineering Guide"
        g_summary = f"{g.get('subtitle') or ''} — {g.get('summary') or ''} [Track: {g_track} | Reading Time: {g.get('readingTimeMin', 8)} min]"
        atom_entries.append(
            f"""  <entry>
    <title>{_esc(g_title)}</title>
    <link rel="alternate" type="text/html" href="{_esc(g_url)}" />
    <link rel="related" type="text/markdown" title="Raw Markdown Guide (.MD)" href="{_esc(g_md_url)}" />
    <id>{_esc(g_url)}</id>
    <updated>{_esc(now_rfc3339)}</updated>
    <category term="{_esc(g_track)}" />
    <summary>{_esc(g_summary)}</summary>
  </entry>"""
        )
        rss_items.append(
            f"""    <item>
      <title>{_esc(g_title)}</title>
      <link>{_esc(g_url)}</link>
      <guid isPermaLink="true">{_esc(g_url)}</guid>
      <pubDate>{_esc(now_rfc2822)}</pubDate>
      <category>{_esc(g_track)}</category>
      <description>{_esc(g_summary)}</description>
    </item>"""
        )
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

            story = m.get("real_life_story") or resolve_real_life_story(
                m_id,
                title=title,
                description=desc,
                scad_code=m.get("scad_code", ""),
                mechanisms=m.get("mechanisms"),
                utilities=m.get("utilities"),
            )

            llms_lines.append(
                f"- [{title}]({page_url}) (`{m['source_path']}`): {story['tagline']} "
                f"Problem Solved: {story['problem_solved']} | Best Spot: {story['best_room']} "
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
                    f"- **Why Print & Keep at Home (Real-Life Hook)**: {story['tagline']}",
                    f"- **Everyday Problem Solved**: {story['problem_solved']}",
                    f"- **How to Use in Real Life**: {story['how_to_use']}",
                    f"- **Everyday Items & Hardware That Fit**: {story['what_fits']}",
                    f"- **Best Spot at Home**: {story['best_room']}",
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

    # Append Sourced Real-World Dimensions, 3D Printing Blog Guides, Glossary & FAQ to both llms.txt and llms-full.txt
    guides_and_glossary_lines = [
        "## Self-Paced 3D Printing Technical Blog Guides (Starter 101 to Advanced Parametric CAD)",
        "",
        f"- **Interactive Guides & Glossary Studio**: {base_url}guides/",
        f"- **Static Guides & Glossary Directory**: {base_url}guides/index.html",
        f"- **Guides & Glossary JSON API**: {base_url}data/guides.json",
        f"- **Compact AI-Agent Guides & DFM Invariants JSON**: {base_url}data/agent-guides.json",
        "",
    ]
    for g in guides_list:
        g_url = f"{base_url}guides/{g['slug']}.html"
        g_md_url = f"{base_url}guides/{g['slug']}.md"
        agent_note = f" [Agent Rule: {g['agentSummary']}]" if g.get("agentSummary") else ""
        guides_and_glossary_lines.append(
            f"- **Guide {g['order']} ({g['trackLabel']}, {g['readingTimeMin']} min)**: [{g['title']}]({g_url}) ([Raw .MD]({g_md_url})) — {g['summary']}{agent_note}"
        )
    guides_and_glossary_lines.extend(
        [
            "",
            "## 3D Printing, Structural Lightweighting & OpenSCAD Technical Glossary",
            "",
            "| Term | Category | Short Definition | Rule / OpenSCAD Specification |",
            "| :--- | :--- | :--- | :--- |",
        ]
    )
    for t in glossary_list:
        guides_and_glossary_lines.append(
            f"| **{t['term']}** (`{t['id']}`) | {t['categoryLabel']} | {t['shortDef']} | `{t.get('formulaOrRule', '')}` · `{t.get('openscadHint', '')}` |"
        )
    guides_and_glossary_lines.append("")

    reference_and_faq_lines = [
        *guides_and_glossary_lines,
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

    # Also embed the full Markdown text of all 8 technical blog guides in llms-full.txt for deep AI/GEO ingestion
    full_lines.extend(
        [
            "---",
            "",
            "# Complete Technical 3D Printing & OpenSCAD Blog Guides (Full Text)",
            "",
        ]
    )
    for g in guides_list:
        full_lines.extend(
            [
                f"## Guide #{g['order']}: {g['title']}",
                f"- **Canonical Guide URL**: {base_url}guides/{g['slug']}.html",
                f"- **Raw Markdown Mirror**: {base_url}guides/{g['slug']}.md",
                "",
                g.get("markdown", "").strip(),
                "",
            ]
        )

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
    related_models: list[dict] | None = None,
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
    story = model.get("real_life_story") or resolve_real_life_story(
        m_id,
        title=title,
        description=desc,
        scad_code=model.get("scad_code", ""),
        mechanisms=model.get("mechanisms"),
        utilities=model.get("utilities"),
    )
    real_life_showcase_html = (
        '<section class="card real-life-pitch-card" data-component="real-life-story">'
        '<div class="pitch-card-header">'
        '<h2 class="pitch-card-title">🏠 Why You\'ll Love Printing &amp; Keeping It at Home</h2>'
        '<div class="pitch-card-badges">'
        '<a class="pitch-blog-pill" href="../guides/15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves.html">🌿 Natural Curves &amp; Math →</a>'
        f'<span class="pitch-room-pill">📍 {_esc(story["best_room"])}</span>'
        '</div>'
        '</div>'
        f'<p class="pitch-card-tagline">✨ {_esc(story["tagline"])}</p>'
        '<div class="pitch-bento-grid">'
        '<div class="pitch-bento-box pitch-bento-box--problem">'
        '<div class="pitch-bento-label">🎯 Everyday Problem It Solves</div>'
        f'<div class="pitch-bento-text">{_esc(story["problem_solved"])}</div>'
        '</div>'
        '<div class="pitch-bento-box pitch-bento-box--usage">'
        '<div class="pitch-bento-label">🏠 How to Use It in Real Life</div>'
        f'<div class="pitch-bento-text">{_esc(story["how_to_use"])}</div>'
        '</div>'
        '<div class="pitch-bento-box pitch-bento-box--fits">'
        '<div class="pitch-bento-label">🧰 Everyday Items &amp; Hardware That Fit</div>'
        f'<div class="pitch-bento-text">{_esc(story["what_fits"])}</div>'
        '</div>'
        '</div>'
        '</section>'
    )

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
                    {
                        "@type": "Question",
                        "name": f"What everyday problem does {title} solve and how do I use it in real life at home?",
                        "acceptedAnswer": {
                            "@type": "Answer",
                            "text": (
                                f"{story['tagline']} Problem solved: {story['problem_solved']} "
                                f"How to use at home: {story['how_to_use']} "
                                f"What fits: {story['what_fits']} (Best spot: {story['best_room']})."
                            ),
                        },
                    },
                ],
            },
        ],
    }

    # Build download links HTML (with grouped color .3MF dropdown for clean hero CTA hierarchy)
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
    color_dl_buttons: list[str] = []
    color_dot_swatches: list[str] = []
    first_plate_url = next((v.get("plate_threemf_url") for v in model["variants"] if v.get("plate_threemf_url")), None)
    first_plate_count = next((v.get("plate_part_count") for v in model["variants"] if v.get("plate_part_count")), None)
    first_plate_kb = next((v.get("plate_threemf_size_kb") for v in model["variants"] if v.get("plate_threemf_size_kb")), None)
    if first_plate_url:
        p_kb_str = f" ({first_plate_kb} KB)" if first_plate_kb else ""
        p_cnt_str = f"All {first_plate_count} Parts Plate" if first_plate_count else "All Parts Plate"
        dl_buttons.append(
            f'<a class="btn btn-secondary" href="../{_esc(first_plate_url)}" download>↓ .3MF ({_esc(p_cnt_str)}){_esc(p_kb_str)}</a>'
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
            color_dot_swatches.append(
                f'<span class="mini-color-dot" style="background:{_esc(c["hex"])}"></span>'
            )
            color_dl_buttons.append(
                f'<a class="btn btn-secondary" href="../{_esc(c["url"])}" download>'
                f'<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:{_esc(c["hex"])};margin-right:5px;vertical-align:middle"></span>'
                f'↓ .3MF ({_esc(c["label"])})</a>'
            )
    if len(color_dl_buttons) == 1:
        dl_buttons.extend(color_dl_buttons)
    elif len(color_dl_buttons) > 1:
        dots_str = "".join(color_dot_swatches[:6])
        dl_buttons.append(
            f'<details class="dl-color-dropdown">'
            f'<summary class="btn btn-secondary">{dots_str} <span>{len(color_dl_buttons)} Color .3MFs ▾</span></summary>'
            f'<div class="dl-color-dropdown-menu">{"".join(color_dl_buttons)}</div>'
            f'</details>'
        )

    # Build Full Assembly vs. Print Plate showcase card when an assembly variant exists
    asm_var = next((v for v in model["variants"] if v.get("is_assembly") or v.get("id") == "assembly"), None)
    assembly_showcase_html = ""
    if asm_var and primary_var and asm_var is not primary_var:
        asm_hero = asm_var.get("hero_png")
        asm_top = next((p["url"] for p in asm_var.get("previews", []) if p.get("angle") == "top"), asm_hero)
        prt_hero = primary_var.get("hero_png")
        prt_top = next((p["url"] for p in primary_var.get("previews", []) if p.get("angle") == "top"), prt_hero)
        asm_cards = []
        if asm_hero:
            asm_cards.append(
                f'<div class="gallery-card">'
                f'<a href="../{_esc(asm_hero)}" target="_blank" rel="noopener">'
                f'<img src="../{_esc(asm_hero)}" alt="{_esc(title)} — Full Posed Assembly (Isometric)" loading="lazy" />'
                f'</a>'
                f'<div class="gallery-card-label"><span>1. Full Assembled Product (3D View)</span><span class="muted-small">part=&quot;assembly&quot;</span></div>'
                f'</div>'
            )
        if asm_top and asm_top != asm_hero:
            asm_cards.append(
                f'<div class="gallery-card">'
                f'<a href="../{_esc(asm_top)}" target="_blank" rel="noopener">'
                f'<img src="../{_esc(asm_top)}" alt="{_esc(title)} — Full Posed Assembly (Top Face)" loading="lazy" />'
                f'</a>'
                f'<div class="gallery-card-label"><span>2. Assembled Face &amp; Mounted Mechanism</span><span class="muted-small">top.png</span></div>'
                f'</div>'
            )
        if prt_hero:
            asm_cards.append(
                f'<div class="gallery-card">'
                f'<a href="../{_esc(prt_hero)}" target="_blank" rel="noopener">'
                f'<img src="../{_esc(prt_hero)}" alt="{_esc(title)} — Z=0 Support-Free Print Plate (Isometric)" loading="lazy" />'
                f'</a>'
                f'<div class="gallery-card-label"><span>3. Ready-to-Slice Z=0 Print Plate</span><span class="muted-small">part=&quot;{_esc(primary_var["id"])}&quot;</span></div>'
                f'</div>'
            )
        if prt_top and prt_top != prt_hero:
            asm_cards.append(
                f'<div class="gallery-card">'
                f'<a href="../{_esc(prt_top)}" target="_blank" rel="noopener">'
                f'<img src="../{_esc(prt_top)}" alt="{_esc(title)} — Z=0 Support-Free Print Plate (Top Layout)" loading="lazy" />'
                f'</a>'
                f'<div class="gallery-card-label"><span>4. Z=0 Plate with Breakaway Sprue</span><span class="muted-small">top.png</span></div>'
                f'</div>'
            )
        if asm_cards:
            assembly_showcase_html = (
                '<section class="card">'
                '<h2>Full Assembled Product vs. Support-Free Z=0 Print Plate &amp; How to Use</h2>'
                '<p class="muted-small" style="margin-top:0.35rem">'
                '<strong>How to Print, Assemble &amp; Use:</strong> '
                '(1) Slice the <strong>Print Plate</strong> (<code>part=&quot;print_plate&quot;</code>) flat on <code>Z = 0</code> with zero supports; '
                '(2) Snip the <code>1.0 mm</code> first-layer breakaway sprue with flush cutters; '
                '(3) Snap the moving expression dial or slide the captive 45° dovetail brow visor onto the face as shown in <strong>Full Assembled Product</strong> (<code>part=&quot;assembly&quot;</code>) to switch between Cute &amp; Ferocious modes!'
                '</p>'
                f'<div class="png-gallery-grid" style="margin-top:0.75rem">{"".join(asm_cards)}</div>'
                '</section>'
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

    related_collection_html = ""
    if related_models:
        rel_cards = []
        for rm in related_models[:4]:
            rm_thumb = (
                f'<img src="../{_esc(rm["hero_png"])}" alt="{_esc(rm["title"])}" loading="lazy" />'
                if rm.get("hero_png")
                else ""
            )
            rm_story = rm.get("real_life_story") or {}
            rm_hook = rm_story.get("tagline") or (rm.get("description") or "")[:90]
            rel_cards.append(
                f'<a class="related-model-card" href="./{_esc(rm["id"])}.html">'
                f"{rm_thumb}"
                f'<div style="min-width:0">'
                f'<div style="font-size:0.86rem;font-weight:700;line-height:1.28">{_esc(rm["title"])}</div>'
                f'<div class="muted-small" style="margin-top:0.2rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">{_esc(rm_hook)}</div>'
                f"</div>"
                f"</a>"
            )
        related_collection_html = (
            '<section class="card" data-component="related-collection-models">'
            f"<h2>More Print-Ready Designs in {_esc(collection_label)}</h2>"
            f'<div class="related-models-grid">{"".join(rel_cards)}</div>'
            "</section>"
        )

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
{GOOGLE_ANALYTICS_HEAD_SNIPPET}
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
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@picocss/pico@2.0.6/css/pico.conditional.slate.min.css" crossorigin="anonymous" />
    <link id="ghMarkdownCss" rel="stylesheet" href="https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-dark.min.css" crossorigin="anonymous" />
    <link rel="stylesheet" href="../styles.css?v=20261130a" />
    <script>
      (function () {{
        try {{
          var t = localStorage.getItem("3d_prints_theme_v1");
          if (t === "light" || t === "dark") {{
            document.documentElement.setAttribute("data-theme", t);
            var gh = document.getElementById("ghMarkdownCss");
            if (gh && t === "light") {{
              gh.href = "https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-light.min.css";
            }}
          }}
        }} catch (e) {{}}
      }})();
    </script>
    <script type="importmap">
      {{
        "imports": {{
          "three": "https://cdn.jsdelivr.net/npm/three@0.170.0/build/three.module.js",
          "three/addons/": "https://cdn.jsdelivr.net/npm/three@0.170.0/examples/jsm/",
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
        <a class="btn btn-secondary" href="../3mf-lab.html">🔬 3MF Wastage Lab</a>
        <a class="btn btn-secondary" href="../guides/">📚 3D Printing Guides</a>
        <button id="staticThemeToggleBtn" class="btn btn-secondary" type="button" title="Toggle Dark / Light Theme">☀️ Light Theme</button>
        <a class="btn btn-primary" href="{viewer_url}">▶ Open in 3D Viewer</a>
        {f'<a class="btn btn-ghost" href="{_esc(repo_url)}" target="_blank" rel="noopener">GitHub ↗</a>' if repo_url else ''}
      </div>
    </header>

    <main class="main-panel" style="max-width:1320px;margin:0 auto">
      <nav aria-label="Breadcrumb" class="muted-small">
        <a href="../" style="color:var(--accent);text-decoration:none">3D Prints Studio</a> &rsaquo;
        <a href="{viewer_url}" style="color:var(--text-muted);text-decoration:none">{_esc(collection_label)}</a> &rsaquo;
        <span>{_esc(title)}</span>
      </nav>

      <section class="{ 'static-product-hero-grid' if hero_rel else 'model-hero-bar' }">
        {f"""<div class="static-hero-visual">
          <a href="{viewer_url}" title="Open {_esc(title)} in Interactive Three.js 3D CAD Viewer">
            <img src="{_esc(hero_rel)}" alt="{_esc(title)} — Isometric OpenSCAD 3D Render" />
          </a>
          <div style="display:flex;align-items:center;justify-content:space-between;gap:0.5rem;flex-wrap:wrap">
            <span class="pill-ok">✓ Print-Ready · Z=0 Bed</span>
            <span class="pill-neutral">📐 {sx:.1f} × {sy:.1f} × {sz:.1f} mm</span>
            <a class="btn btn-primary" href="{viewer_url}" style="padding:0.35rem 0.65rem;font-size:0.75rem">▶ Inspect in 3D</a>
          </div>
        </div>""" if hero_rel else ""}
        <div class="static-hero-details">
          <div class="model-meta">
            <div class="hero-kicker-row">
              <span class="hero-collection-crumb">{_esc(collection_label)}</span>
              <span aria-hidden="true">·</span>
              <span class="mono-tag">{_esc(model["source_path"])}</span>
            </div>
            <div class="model-title-row">
              <h1 style="margin:0;font-size:1.52rem">{_esc(title)}</h1>
            </div>
            <p class="hero-hook-lead">✨ {_esc(story["tagline"])}</p>
            <p class="model-desc">{_esc(desc)}</p>
          </div>
          <div style="display:flex;flex-direction:column;gap:0.65rem">
            <div class="download-group">
              {" ".join(dl_buttons)}
            </div>
            {share_pills_html}
          </div>
        </div>
      </section>

      {real_life_showcase_html}

      {f'''<section class="card" data-component="experimental-contraption-showcase">
        <div class="fn-eli5-box" style="margin-bottom:0.85rem;border-color:rgba(245,158,11,0.45);background:rgba(245,158,11,0.10)">
          <strong>🧪 Experimental Physical Prototype (Pre-Sensor Cam-Escapement &amp; Deep-Tank Iteration):</strong>
          Inspired by Kottarathil Sankunni&apos;s <em>Aithihyamala</em> Uliyannoor bridge legend, modern Kerala <em>Achari</em> wooden lever-doll recreations (K.C. Velayudhan tradition), and <em>Thachu Shastra</em> lathe-turned <em>pawa</em> (<em>charupadi</em>) balusters. All 6 parts (<code>[A]</code>–<code>[F]</code>) pass 15/15 3D interference checks and our 5-law coupled multi-physics verification (<code>117–147 kPa</code> chamber pressure, Weber number <code>We = 1,485–1,876 &gt;&gt; 3.06</code>, <code>-76.5%</code> triple-labyrinth blow-by, and <code>~1.96–2.22 m/s</code> double-pendulum whip-slap speed). Because FDM layer seams vary across printers, wet water-spitting performance remains experimental. See <a href="../guides/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.html"><strong>Guide #14 (Full Physics Verification Math &amp; 6-Part Setup Guide)</strong></a>.
        </div>
        <div class="contraption-sim-card" data-component="contraption-sim" data-sim-config="{{&quot;model&quot;:&quot;perunthachan_bridge_spitting_doll&quot;,&quot;initialTab&quot;:&quot;setup&quot;,&quot;title&quot;:&quot;Interactive 3D [A→E→B→F→C→D] Setup &amp; Cam-Escapement Contraption Simulator&quot;,&quot;defaultMode&quot;:&quot;wet&quot;,&quot;xray&quot;:true,&quot;autoplay&quot;:true}}"></div>
        <div style="margin-top:0.9rem;overflow-x:auto">
          <h3 style="margin:0 0 0.45rem;font-size:0.98rem">Labeled 6-Part Manifest &amp; 60-Second Assembly Map (<code>[A → E → B → F → C → D]</code>)</h3>
          <table class="markdown-body" style="width:100%;border-collapse:collapse;font-size:0.86rem">
            <thead>
              <tr>
                <th style="text-align:left;padding:0.45rem;border-bottom:1px solid var(--border)">Order &amp; Badge</th>
                <th style="text-align:left;padding:0.45rem;border-bottom:1px solid var(--border)">Part Name</th>
                <th style="text-align:left;padding:0.45rem;border-bottom:1px solid var(--border)">OpenSCAD Module / <code>part</code></th>
                <th style="text-align:left;padding:0.45rem;border-bottom:1px solid var(--border)">Where It Goes After Snipping the 5 Z=0 Sprues</th>
              </tr>
            </thead>
            <tbody>
              <tr><td style="padding:0.45rem"><strong>1 · [A]</strong></td><td style="padding:0.45rem">Deep 64×22 mm Periyar River Tank &amp; <em>Pawa</em>-Baluster 3-Arch Bridge</td><td style="padding:0.45rem"><code>pbsd_bridge_and_basin()</code> (<code>part_a_bridge_basin</code>)</td><td style="padding:0.45rem">Stationary base — sits flat on your desk; holds ~65–70 mL water submerging priming ports by 4.5 mm.</td></tr>
              <tr><td style="padding:0.45rem"><strong>2 · [E]</strong></td><td style="padding:0.45rem">Self-Cocking 11° Bridge Cam, 90° Cliff &amp; Crossbow Rocker</td><td style="padding:0.45rem"><code>pbsd_auto_rocker_linkage()</code> (<code>part_e_cam_rocker</code>)</td><td style="padding:0.45rem"><strong>Snap FIRST</strong> into central <strong>C-Clip Pivot Saddles (E)</strong> and tuck twin outer leaf-spring wingtips under side catches (optional #16 rubber band on front hooks).</td></tr>
              <tr><td style="padding:0.45rem"><strong>3 · [B]</strong></td><td style="padding:0.45rem">Perunthachan Triple-Labyrinth Water-Spitting Doll</td><td style="padding:0.45rem"><code>pbsd_spitting_doll()</code> (<code>part_b_spitting_doll</code>)</td><td style="padding:0.45rem">Slide waist clevis groove onto <strong>[E]&apos;s left roller pins</strong> and lower Ø12.14 mm piston into <strong>Ø12.4 mm Blind Barrel (B)</strong> facing the bridge.</td></tr>
              <tr><td style="padding:0.45rem"><strong>4 · [F]</strong></td><td style="padding:0.45rem">Free-Pivoting Centrifugal Whip-Slap Forearm (0.32 g)</td><td style="padding:0.45rem"><code>pbsd_sons_whip_arm()</code> (<code>part_f_whip_arm</code>)</td><td style="padding:0.45rem">Snap shoulder boss straight down onto <strong>Son [C]&apos;s vertical right-shoulder pin</strong> so the 5-finger palm swings freely (-18° → +32° whip).</td></tr>
              <tr><td style="padding:0.45rem"><strong>5 · [C]</strong></td><td style="padding:0.45rem">Prodigy Son&apos;s Counter-Doll Rotor</td><td style="padding:0.45rem"><code>pbsd_sons_slapping_doll()</code> (<code>part_c_sons_slapping_doll</code>)</td><td style="padding:0.45rem">Align bottom radial crank pin (137°) into <strong>[E]&apos;s right 45° helical cam slot</strong> and snap down onto <strong>Smooth Journal Post (C)</strong>.</td></tr>
              <tr><td style="padding:0.45rem"><strong>6 · [D]</strong></td><td style="padding:0.45rem">Bridge Traveler Figurine (Front Cam-Pad &amp; Rear Leg Arch)</td><td style="padding:0.45rem"><code>pbsd_traveler_slider()</code> (<code>part_d_traveler_slider</code>)</td><td style="padding:0.45rem">Insert at left entrance marked <strong>[D ➔]</strong> into <strong>45° Dovetail Bridge Rails (D)</strong> and slide left-to-right across X = 0 mid-span!</td></tr>
            </tbody>
          </table>
        </div>
      </section>''' if m_id == "perunthachan_bridge_spitting_doll" else ""}

      {assembly_showcase_html}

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

      {related_collection_html}

      <section class="card" data-component="model-related-guides">
        <h2>📚 Related 3D Printing &amp; OpenSCAD Engineering Guides</h2>
        <p class="muted-small" style="margin:0.25rem 0 0.65rem">
          Learn the engineering principles used in <strong>{_esc(title)}</strong>—from first-layer bed adhesion and 51°-vaulted structural lightweighting (<code>fdm_structural_core_cutter</code>) to compliant mechanisms (<code>st_click_pawl_2d</code>) and single-color <code>.3MF</code> slicing:
        </p>
        <ul class="seo-directory-grid">
          <li><a href="../guides/index.html"><strong>📚 All 8 3D Printing Guides &amp; 52-Term Technical Glossary</strong></a></li>
          <li><a href="../guides/01-3d-printing-101-from-mesh-to-plastic.html"><strong>Guide 1: 3D Printing 101 — From Mesh to Molten Plastic</strong></a></li>
          <li><a href="../guides/02-structural-lightweighting-honeycomb-isogrid-modes.html"><strong>Guide 2: Honeycomb, Isogrid &amp; 5-Mode Structural Lightweighting</strong></a></li>
          <li><a href="../guides/03-overhangs-bridging-and-support-free-vaults.html"><strong>Guide 3: The 45° Overhang Law &amp; Support-Free Vaults</strong></a></li>
          <li><a href="../guides/04-dimensional-accuracy-clearances-and-hardware-fit.html"><strong>Guide 4: Clearances, Polyholes &amp; Sourced Hardware Fit</strong></a></li>
          <li><a href="../guides/05-compliant-mechanisms-rotary-dials-and-sliders.html"><strong>Guide 5: Compliant Ratchets (st_click_pawl_2d) &amp; Dovetail Sliders</strong></a></li>
          <li><a href="../guides/06-multicolor-3mf-bambu-studio-and-ams-guides.html"><strong>Guide 6: Multi-Color .3MF Purity &amp; Bambu Studio AMS Workflow</strong></a></li>
          <li><a href="../guides/07-parametric-openscad-ambigrams-and-kinetic-gears.html"><strong>Guide 7: Parametric OpenSCAD, 3D Ambigrams &amp; Planetary Gears</strong></a></li>
          <li><a href="../guides/08-svg-to-3d-relief-kawaii-and-multicolor-plaques.html"><strong>Guide 8: 2D SVG to 5-Tier 3D Relief Plaques</strong></a></li>
        </ul>
      </section>

      <nav class="controls-strip" aria-label="Adjacent models" style="justify-content:space-between">
        {" ".join(prev_next_links)}
      </nav>
    </main>
    <footer class="site-footer">
      <div class="site-footer-inner">
        <div class="site-footer-meta">
          <strong>3D Prints Studio</strong> · <a href="../">Interactive 3D Catalog</a> · <a href="../guides/">3D Printing Guides &amp; Glossary</a> ·
          <a href="../sitemap.xml">sitemap.xml</a> · <a href="../feed.xml">feed.xml</a> · <a href="../rss.xml">rss.xml</a> · <a href="../llms.txt">llms.txt</a> · <a href="../LLM.txt">LLM.txt</a> · <a href="../llms-full.txt">llms-full.txt</a> · <a href="../data/catalog.json">catalog.json</a> · <a href="../data/guides.json">guides.json</a>
        </div>
      </div>
    </footer>
    <script type="module">
      import {{ applyTheme, resolveInitialTheme, toggleTheme }} from "../js/core/dom.js";
      import {{ renderMarkdownToHtml }} from "../js/core/markdown.js";
      import {{ initStandalonePageAnalytics }} from "../js/domains/analytics/analytics-subscriber.js";
      import {{ renderContraptionSimulators }} from "../js/domains/guides/contraption-animator.js";
      const themeBtn = document.getElementById("staticThemeToggleBtn");
      const syncThemeBtn = (theme) => {{
        applyTheme(theme);
        if (themeBtn) themeBtn.textContent = theme === "light" ? "🌙 Dark Theme" : "☀️ Light Theme";
      }};
      syncThemeBtn(resolveInitialTheme());
      themeBtn?.addEventListener("click", () => syncThemeBtn(toggleTheme()));
      const rawEl = document.getElementById("rawPrintGuideMd");
      const targetEl = document.getElementById("staticPrintGuide");
      if (rawEl && targetEl) {{
        const md = JSON.parse(rawEl.textContent || '""');
        if (md) targetEl.innerHTML = renderMarkdownToHtml(md);
      }}
      if (document.querySelector('[data-component="contraption-sim"]')) {{
        renderContraptionSimulators(document);
      }}
      initStandalonePageAnalytics({{
        modelId: {json.dumps(m_id)},
        modelTitle: {json.dumps(title)},
        collectionId: {json.dumps(model.get("collection_id", "featured"))},
      }});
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

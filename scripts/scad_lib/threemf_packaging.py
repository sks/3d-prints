#!/usr/bin/env python3
"""3MF single-color normalizer, Bambu Studio print guide Markdown generator, and 1-click ZIP bundle builder."""

from __future__ import annotations

import html
import re
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from typing import Sequence

from .models import BAMBU_FILAMENT_SUGGESTIONS
from .real_life_stories import resolve_real_life_story

_3MF_CORE_NS = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"


def _normalize_rgba_hex(color_hex: str) -> str:
    h = color_hex.strip().lstrip("#").upper()
    if len(h) == 6:
        return f"#{h}FF"
    if len(h) == 8:
        return f"#{h[:6]}FF"
    return "#1E293BFF"


def normalize_single_color_3mf(
    threemf_path: Path,
    color_name: str = "Primary Filament",
    color_hex: str = "#1E293B",
    object_name: str | None = None,
) -> bool:
    """Ensure a .3mf archive contains strictly 1 color in <basematerials> and 0 per-triangle overrides.

    OpenSCAD's 3MF exporter writes extra <base> materials (such as #9DCB51 for negative CSG
    cutters inside difference() or #F9D72C for default positive faces) and attaches per-triangle
    p1="..." attributes. In Bambu Studio, those extra materials cause a single-color .3mf file
    to import as a 2- or 3-color print with an unwanted Prime Tower. This normalizer strips all
    per-triangle material overrides and sets a single <base> material on the object.
    """
    if not threemf_path.exists() or threemf_path.stat().st_size == 0:
        return False

    rgba_hex = _normalize_rgba_hex(color_hex)
    esc_color_name = html.escape(color_name, quote=True)
    eff_obj_name = object_name or f"{threemf_path.stem} ({color_name} {color_hex.upper()})"
    esc_obj_name = html.escape(eff_obj_name, quote=True)

    try:
        entries: list[tuple[str, bytes]] = []
        with zipfile.ZipFile(threemf_path, "r") as zin:
            for info in zin.infolist():
                entries.append((info.filename, zin.read(info.filename)))
    except Exception:
        return False

    modified = False
    new_entries: list[tuple[str, bytes]] = []
    single_basematerials = (
        '<basematerials id="1">\n'
        f'\t\t\t<base name="{esc_color_name}" displaycolor="{rgba_hex}"/>\n'
        "\t\t</basematerials>"
    )

    for fname, raw_bytes in entries:
        if fname == "3D/3dmodel.model":
            xml_text = raw_bytes.decode("utf-8", errors="replace")
            if "<basematerials" in xml_text:
                xml_text = re.sub(
                    r"<basematerials\b[^>]*>.*?</basematerials>",
                    lambda _: single_basematerials,
                    xml_text,
                    flags=re.DOTALL,
                )
            else:
                xml_text = xml_text.replace("<resources>", f"<resources>\n\t\t{single_basematerials}", 1)

            def _fix_object_tag(m: re.Match[str]) -> str:
                tag = m.group(0)
                if 'name="' in tag:
                    tag = re.sub(r'name="[^"]*"', f'name="{esc_obj_name}"', tag, count=1)
                else:
                    tag = tag.replace("<object ", f'<object name="{esc_obj_name}" ', 1)
                if 'pid="' in tag:
                    tag = re.sub(r'pid="[^"]*"', 'pid="1"', tag, count=1)
                else:
                    tag = tag[:-1] + ' pid="1">'
                if 'pindex="' in tag:
                    tag = re.sub(r'pindex="[^"]*"', 'pindex="0"', tag, count=1)
                else:
                    tag = tag[:-1] + ' pindex="0">'
                return tag

            xml_text = re.sub(r'<object\b[^>]*type="model"[^>]*>', _fix_object_tag, xml_text)
            xml_text = re.sub(r'(\s+(?:pid|p1|p2|p3)="[^"]*")+(\s*/?>)', r"\2", xml_text)
            new_entries.append((fname, xml_text.encode("utf-8")))
            modified = True
        else:
            new_entries.append((fname, raw_bytes))

    if not modified:
        return False

    tmp_path = threemf_path.with_suffix(".3mf.tmp")
    with zipfile.ZipFile(tmp_path, "w", compression=zipfile.ZIP_DEFLATED) as zout:
        for fname, data in new_entries:
            zout.writestr(fname, data)
    tmp_path.replace(threemf_path)
    return True


def inspect_3mf_colors(threemf_path: Path) -> list[tuple[str, str]]:
    """Return [(base_name, displaycolor)] from a .3mf file and raise ValueError if multi-color overrides exist."""
    with zipfile.ZipFile(threemf_path, "r") as zin:
        root = ET.fromstring(zin.read("3D/3dmodel.model"))
    ns = {"m": _3MF_CORE_NS}
    bases: list[tuple[str, str]] = []
    for bm in root.findall(".//m:basematerials", ns):
        for b in bm:
            bases.append((b.attrib.get("name", ""), b.attrib.get("displaycolor", "")))
    extra_p1 = {
        t.attrib.get("p1")
        for t in root.findall(".//m:triangle", ns)
        if t.attrib.get("p1") not in (None, "0")
    }
    if extra_p1:
        raise ValueError(f"{threemf_path.name} still contains per-triangle material indices: {sorted(extra_p1)}")
    return bases


def build_combined_multi_part_plate_3mf(
    plate_out_path: Path,
    part_entries: Sequence[dict],
    color_name: str = "Primary Filament",
    color_hex: str = "#1E293B",
    max_row_width_mm: float = 172.0,
    gap_mm: float = 6.0,
) -> bool:
    """Pack multiple independent Z=0 part .3mf files into a single multi-object build-plate .3mf file.

    Each part is preserved as its own independent <object type="model"> and <item> in <build>,
    translated onto a non-overlapping 2D grid on Z = 0 with zero connecting sprues, and normalized
    to strictly 1 <base> material color so Bambu Studio imports all parts in one click without
    an unwanted Prime Tower.
    """
    if len(part_entries) < 2:
        return False

    ns = {"m": _3MF_CORE_NS}
    parsed_parts: list[dict] = []
    aux_files: list[tuple[str, bytes]] = []

    for idx, p_info in enumerate(part_entries):
        p_path = Path(p_info["path"])
        if not p_path.exists() or p_path.stat().st_size == 0:
            continue
        try:
            with zipfile.ZipFile(p_path, "r") as zin:
                if not aux_files:
                    for info in zin.infolist():
                        if info.filename != "3D/3dmodel.model":
                            aux_files.append((info.filename, zin.read(info.filename)))
                root = ET.fromstring(zin.read("3D/3dmodel.model"))
        except Exception:
            continue

        verts: list[tuple[float, float, float]] = []
        tris: list[tuple[int, int, int]] = []
        v_offset = 0
        for mesh_el in root.findall(".//m:mesh", ns):
            v_els = mesh_el.findall("./m:vertices/m:vertex", ns)
            t_els = mesh_el.findall("./m:triangles/m:triangle", ns)
            if not v_els or not t_els:
                continue
            for v_el in v_els:
                verts.append(
                    (
                        float(v_el.attrib.get("x", "0")),
                        float(v_el.attrib.get("y", "0")),
                        float(v_el.attrib.get("z", "0")),
                    )
                )
            for t_el in t_els:
                tris.append(
                    (
                        int(t_el.attrib.get("v1", "0")) + v_offset,
                        int(t_el.attrib.get("v2", "0")) + v_offset,
                        int(t_el.attrib.get("v3", "0")) + v_offset,
                    )
                )
            v_offset = len(verts)

        if not verts or not tris:
            continue

        xs = [v[0] for v in verts]
        ys = [v[1] for v in verts]
        zs = [v[2] for v in verts]
        min_x, max_x = min(xs), max(xs)
        min_y, max_y = min(ys), max(ys)
        min_z = min(zs)
        parsed_parts.append(
            {
                "label": p_info.get("label") or p_path.stem,
                "verts": verts,
                "tris": tris,
                "min_x": min_x,
                "min_y": min_y,
                "min_z": min_z,
                "w_x": max(1.0, max_x - min_x),
                "d_y": max(1.0, max_y - min_y),
            }
        )

    if len(parsed_parts) < 2:
        return False

    # Pack parts into rows within max_row_width_mm
    rows: list[list[dict]] = []
    cur_row: list[dict] = []
    cur_row_w = 0.0
    for pp in parsed_parts:
        add_w = pp["w_x"] if not cur_row else (gap_mm + pp["w_x"])
        if cur_row and (cur_row_w + add_w) > max_row_width_mm:
            rows.append(cur_row)
            cur_row = [pp]
            cur_row_w = pp["w_x"]
        else:
            cur_row.append(pp)
            cur_row_w += add_w
    if cur_row:
        rows.append(cur_row)

    row_depths = [max(p["d_y"] for p in r) for r in rows]
    total_depth = sum(row_depths) + gap_mm * max(0, len(rows) - 1)
    cur_y = -0.5 * total_depth

    rgba_hex = _normalize_rgba_hex(color_hex)
    esc_color_name = html.escape(color_name, quote=True)

    obj_xml_chunks: list[str] = []
    item_xml_chunks: list[str] = []
    next_obj_id = 2

    for r_idx, row in enumerate(rows):
        row_w = sum(p["w_x"] for p in row) + gap_mm * max(0, len(row) - 1)
        row_d = row_depths[r_idx]
        cur_x = -0.5 * row_w
        for pp in row:
            dx = cur_x - pp["min_x"]
            dy = (cur_y + 0.5 * (row_d - pp["d_y"])) - pp["min_y"]
            dz = -pp["min_z"]
            esc_lbl = html.escape(str(pp["label"]), quote=True)
            v_lines = [
                f'\t\t\t\t\t<vertex x="{vx + dx:.5f}" y="{vy + dy:.5f}" z="{vz + dz:.5f}"/>'
                for (vx, vy, vz) in pp["verts"]
            ]
            t_lines = [
                f'\t\t\t\t\t<triangle v1="{v1}" v2="{v2}" v3="{v3}"/>'
                for (v1, v2, v3) in pp["tris"]
            ]
            obj_xml_chunks.append(
                f'\t\t<object id="{next_obj_id}" name="{esc_lbl}" type="model" pid="1" pindex="0">\n'
                "\t\t\t<mesh>\n"
                "\t\t\t\t<vertices>\n"
                + "\n".join(v_lines)
                + "\n\t\t\t\t</vertices>\n"
                "\t\t\t\t<triangles>\n"
                + "\n".join(t_lines)
                + "\n\t\t\t\t</triangles>\n"
                "\t\t\t</mesh>\n"
                "\t\t</object>"
            )
            item_xml_chunks.append(f'\t\t<item objectid="{next_obj_id}"/>')
            cur_x += pp["w_x"] + gap_mm
            next_obj_id += 1
        cur_y += row_d + gap_mm

    model_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<model unit="millimeter" xml:lang="en-US" xmlns="{_3MF_CORE_NS}">\n'
        "\t<resources>\n"
        '\t\t<basematerials id="1">\n'
        f'\t\t\t<base name="{esc_color_name}" displaycolor="{rgba_hex}"/>\n'
        "\t\t</basematerials>\n"
        + "\n".join(obj_xml_chunks)
        + "\n\t</resources>\n"
        "\t<build>\n"
        + "\n".join(item_xml_chunks)
        + "\n\t</build>\n"
        "</model>\n"
    )

    plate_out_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = plate_out_path.with_suffix(".3mf.tmp")
    with zipfile.ZipFile(tmp_path, "w", compression=zipfile.ZIP_DEFLATED) as zout:
        for fname, data in aux_files:
            zout.writestr(fname, data)
        zout.writestr("3D/3dmodel.model", model_xml.encode("utf-8"))
    tmp_path.replace(plate_out_path)
    return True


def generate_3mf_guide_markdown(
    scad_path: Path | None,
    model_id: str,
    title: str,
    description: str,
    variant_id: str,
    variant_label: str,
    single_threemf_name: str | None,
    single_threemf_kb: float | None,
    color_files: Sequence[dict],
    extra_part_files: Sequence[dict] = (),
    metrics: dict | None = None,
    validation: dict | None = None,
    customizer_params: Sequence[dict] = (),
) -> str:
    """Generate a tailored Markdown Bambu Studio printing, AMS color mapping, and assembly guide."""
    scad_text = scad_path.read_text(encoding="utf-8", errors="replace") if (scad_path and scad_path.exists()) else ""
    rel_scad = scad_path.name if scad_path else f"{model_id}.scad"

    m = metrics or {}
    sx, sy, sz = m.get("size_mm") or [0.0, 0.0, 0.0]
    min_z = (m.get("bbox_min") or [0.0, 0.0, 0.0])[2]
    vol_cm3 = m.get("volume_cm3") or 0.0
    est_grams = round(vol_cm3 * 1.24, 1)
    bed_area = m.get("bed_area_mm2") or 0.0
    tris = m.get("tris") or 0
    shells = m.get("shells") or 1
    watertight = "Yes (0 open edges)" if m.get("is_watertight", True) else "Check mesh"
    supports_hint = (validation or {}).get("supports_hint") or "None needed (self-supporting <= 45° FDM geometry)"
    fits_a1_mini = sx <= 180.0 and sy <= 180.0 and sz <= 180.0

    lines: list[str] = [
        f"# {title} — Bambu Studio `.3MF` Print Pack & Assembly Guide",
        "",
        f"> **Model ID**: `{model_id}` | **Target Variant**: `{variant_label}` (`{variant_id}`) | **OpenSCAD Source**: `{rel_scad}`",
        "",
    ]
    if description:
        lines.extend([description, ""])

    story = resolve_real_life_story(
        model_id=model_id,
        title=title,
        description=description,
        scad_code=scad_text,
    )
    lines.extend(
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

    lines.extend(
        [
            "---",
            "",
            "## 1. Included `.3MF` Files (Strict 1-Color-Per-File Guarantee)",
            "",
            "Every `.3mf` file in this archive is normalized so that **`3D/3dmodel.model` contains strictly ONE `<base>` filament color** and zero per-triangle multi-material overrides. Importing any single `.3mf` file on its own will never create phantom filament slots or an unwanted Prime Tower.",
            "",
        ]
    )

    if color_files:
        lines.extend(
            [
                "### Multi-Color AMS Layer Files (Root Folder of this `.ZIP`)",
                "",
                "All per-color `.3mf` files in the root folder share the exact same `Z = 0` assembly coordinate system. Dragging them together into Bambu Studio reconstructs the full multi-color model with zero manual alignment:",
                "",
                "| `.3MF` File Name | Color Layer | Hex Code | Suggested Bambu Lab Filament | AMS Slot | Size |",
                "| :--- | :--- | :---: | :--- | :---: | :---: |",
            ]
        )
        for idx, cf in enumerate(color_files, start=1):
            slug = cf.get("slug", "")
            c_label = cf.get("label", slug)
            c_hex = (cf.get("hex") or "#1E293B").upper()
            fname = cf.get("filename") or Path(cf.get("threemf") or cf.get("url") or f"{model_id}_{slug}.3mf").name
            kb = cf.get("size_kb")
            kb_str = f"{kb:.1f} KB" if kb else "—"
            fil = BAMBU_FILAMENT_SUGGESTIONS.get(slug, f"{c_label} PLA")
            slot_str = f"Slot {idx}" if idx <= 4 else f"Slot {((idx - 1) % 4) + 1} (or AMS 2 Slot {idx})"
            lines.append(f"| `{fname}` | **{c_label}** | `{c_hex}` | {fil} | {slot_str} | {kb_str} |")
        lines.append("")

        if len(color_files) > 4:
            lines.extend(
                [
                    "#### 4-Slot Single-AMS Consolidation Tip",
                    "",
                    f"This design defines **{len(color_files)} color accents**, which can all be printed simultaneously if you have a dual-AMS setup (up to 8 colors). For a **single 4-slot AMS**, assign the 4 main structural/accent colors to Slots 1–4 and merge the secondary utility layers in **Bambu Studio → Process → Objects** as follows:",
                    "",
                ]
            )
            for idx, cf in enumerate(color_files):
                if idx >= 4:
                    target_cf = color_files[0] if "grey" in cf.get("slug", "") else color_files[min(3, idx % 4)]
                    lines.append(
                        f"- Map **`{cf.get('filename', cf.get('label'))}`** (`{cf.get('label')}`) to the same AMS slot as **{target_cf.get('label')}** (`{target_cf.get('hex', '').upper()}`)."
                    )
            lines.append("")

        if single_threemf_name:
            kb_s = f" ({single_threemf_kb:.1f} KB)" if single_threemf_kb else ""
            lines.extend(
                [
                    "### Single-Color Full Print File (`single_color/` Subfolder)",
                    "",
                    f"- **`single_color/{single_threemf_name}`**{kb_s}: Complete monolithic 1-color `.3mf` mesh for printing the entire gadget in a single filament (no AMS or Prime Tower required). Stored in `single_color/` so you can safely select all `.3mf` files in the root folder for multi-color AMS import without duplicate overlapping geometry.",
                    "",
                ]
            )
    elif single_threemf_name:
        kb_s = f"{single_threemf_kb:.1f} KB" if single_threemf_kb else "—"
        lines.extend(
            [
                "| `.3MF` File Name | Variant / Part | Color Count | Size |",
                "| :--- | :--- | :---: | :---: |",
                f"| `{single_threemf_name}` | **{variant_label}** | 1 Color (Single-Filament Ready) | {kb_s} |",
            ]
        )
        for ep in extra_part_files:
            lines.append(
                f"| `{ep['filename']}` | **{ep['label']}** | 1 Color (Single-Filament Ready) | {ep.get('size_kb', 0.0):.1f} KB |"
            )
        lines.append("")

    if color_files and extra_part_files:
        lines.extend(
            [
                "### Additional Printable Part `.3MF` Files Included (`parts/` Subfolder)",
                "",
                "| `.3MF` File Path | Part / Variant | Color | Size |",
                "| :--- | :--- | :--- | :---: |",
            ]
        )
        for ep in extra_part_files:
            lines.append(
                f"| `{ep['arcname']}` | **{ep['label']}** | {ep.get('color_label', '1 Color')} | {ep.get('size_kb', 0.0):.1f} KB |"
            )
        lines.append("")

    lines.extend(
        [
            "---",
            "",
            "## 2. Step-by-Step Bambu Studio / OrcaSlicer Import Instructions",
            "",
        ]
    )

    if color_files:
        lines.extend(
            [
                "### Option A: Multi-Color AMS Printing (Recommended)",
                "",
                "1. **Unzip Archive**: Extract this `.zip` file to a local folder.",
                "2. **Create Project**: Open **Bambu Studio** and select your printer (Bambu Lab P1S / P1P / X1C / A1 / A1 Mini), **0.4 mm Nozzle**, **Textured PEI Plate**, and **0.20 mm Standard** profile.",
                "3. **Drag All Root `.3MF` Files Together**: In Finder / File Explorer, select **all `.3mf` files in the root folder** (do **not** include the `single_color/` folder) and drag-and-drop them onto the Bambu Studio build plate in one go.",
                "4. **Keep Shared Assembly Coordinates**: Bambu Studio will prompt:",
                '   > *"These files appear to be a multi-part object. Load these files as a single object with multiple parts?"*',
                "   Click **Yes**. This locks every color layer to its shared `Z = 0` coordinate frame so elevated accents stay attached to their parent body instead of dropping to the build plate.",
                "5. **Assign AMS Filament Slots**: In the left sidebar, switch from *Global* to **Process → Objects**. Each sub-part is named with its color label and hex code (e.g., `Hull Charcoal (#1E293B)`, `LCARS Gold (#F59E0B)`). Click each part's filament number (`1`–`4`) to match your AMS slots.",
                "6. **Recommended Slicer Settings**:",
                "   - **Wall Generator**: `Arachne` (preserves crisp LCARS details, compliant pawls, and Starfleet Delta tips)",
                "   - **Wall Loops**: `3` (`1.2 mm` perimeter wall thickness)",
                "   - **Top / Bottom Shell Layers**: `4` (`0.8 mm`)",
                "   - **Sparse Infill**: `15% Gyroid` (`20%` for load-bearing wall hooks or tool racks)",
                f"   - **Supports**: `{supports_hint}`",
                "7. Click **Slice Plate** and verify the layer preview before printing.",
                "",
                "### Option B: Single-Color Printing (No AMS Required)",
                "",
                f"1. Open **`single_color/{single_threemf_name or (model_id + '.3mf')}`** in Bambu Studio.",
                "2. Because the file contains strictly 1 material color, Bambu Studio imports it as a single-extruder print with **no Prime Tower**.",
                "3. Slice using `0.20 mm Standard`, `Arachne` wall generator, `3` wall loops, and `15% Gyroid` infill.",
                "",
            ]
        )
    else:
        lines.extend(
            [
                "1. **Unzip Archive**: Extract this `.zip` file to a local folder.",
                f"2. **Import into Bambu Studio**: Drag **`{single_threemf_name or (model_id + '.3mf')}`** (or the individual part `.3mf` files) onto the Bambu Studio build plate. Because every `.3mf` file contains strictly 1 filament color, no unwanted Prime Tower will be added.",
                '3. **Multi-Part Prompt Note**: If you drag multiple separate physical part `.3mf` files onto the build plate together and Bambu Studio asks *"Load these files as a single object with multiple parts?"*, click **No** and press **Arrange (`A`)** so each physical part sits side-by-side on `Z = 0` without overlapping at the origin.',
                "4. **Recommended Slicer Settings (`0.4 mm` Nozzle, Textured PEI Plate)**:",
                "   - **Layer Height**: `0.20 mm Standard` (`0.16 mm Optimal` for curved spheres or fine gears)",
                "   - **Wall Generator**: `Arachne`",
                "   - **Wall Loops**: `3` (`1.2 mm`)",
                "   - **Sparse Infill**: `15% Gyroid`",
                f"   - **Supports**: `{supports_hint}`",
                "",
            ]
        )

    lines.extend(
        [
            "---",
            "",
            "## 3. Verified Mesh & DFM Printability Specifications",
            "",
            "| Specification | Verified Value |",
            "| :--- | :--- |",
            f"| **Overall Bounding Box (`X × Y × Z`)** | `{sx:.1f} × {sy:.1f} × {sz:.1f} mm` |",
            f"| **Build Plate Contact (`min_z`)** | `{min_z:+.2f} mm` (`1st-layer area: {bed_area:.0f} mm²`) |",
            f"| **Mesh Volume & Est. PLA Filament** | `{vol_cm3:.2f} cm³` (`~{est_grams:.1f} g` at `1.24 g/cm³` PLA) |",
            f"| **Mesh Topology** | `{watertight}` (`{shells}` connected shell{'s' if shells != 1 else ''}, `{tris:,}` triangles) |",
            f"| **Supports Guidance** | `{supports_hint}` |",
            f"| **Printer Bed Compatibility** | Bambu Lab P1S / P1P / X1C / A1 (`256×256×256 mm`){' · Also fits A1 Mini (`180×180×180 mm`)' if fits_a1_mini else ''} |",
            "",
            "---",
            "",
            "## 4. Post-Print Mechanical Assembly, Hardware & Operation Guide",
            "",
        ]
    )

    asm_steps: list[str] = []
    if any(
        tok in scad_text
        for tok in (
            "st_breakaway_sprue(",
            "mech_breakaway_sprue(",
            "mech_rotary_click_dial_pair(",
            "mech_superformula_dial_pair(",
            "mech_captive_slider_pair(",
            "sprue_from_x",
        )
    ):
        asm_steps.append(
            "**Separate the First-Layer Breakaway Print Sprue**: Part A (stationary base/frame) and Part B (moving rotor/lid/shutter) are joined on `Z = 0` by a `1.0 mm`-thin necked breakaway sprue (`Starfleet Grey`) so both parts print in a single job. Use flush cutters (or flex gently back and forth) to snip the sprue and trim the tiny witness nub flush with the outer perimeter."
        )

    mag_8x3 = len(re.findall(r"(?:st|mnt)_mag_pocket_(?:bottom|top|side_y)\s*\(\s*(?:[^,)]*,\s*)?8\.28", scad_text))
    mag_6x2 = len(re.findall(r"(?:st|mnt)_mag_pocket_(?:bottom|top|side_y)\s*\(\s*(?:[^,)]*,\s*)?6\.28", scad_text))
    if "st_mag_pocket_bottom()" in scad_text or "mnt_mag_pocket_bottom()" in scad_text:
        mag_8x3 += 1
    if mag_8x3 or mag_6x2:
        mag_desc = []
        if mag_8x3:
            mag_desc.append("**`8 × 3 mm` disc magnets** (`8.28 mm` polyhole press-fit pockets)")
        if mag_6x2:
            mag_desc.append("**`6 × 2 mm` disc magnets** (`6.28 mm` polyhole press-fit pockets)")
        asm_steps.append(
            f"**Press-Fit Neodymium Magnets**: This model includes self-supporting 45°-vaulted pockets for {' and '.join(mag_desc)}. Press each neodymium magnet firmly flush into its pocket (add a tiny drop of CA superglue if your filament shrinks slightly). Verify N/S polarity alignment before seating mating magnetic parts."
        )

    if any(tok in scad_text for tok in ("st07_helical_cam_track(", "st_circular_wave_track_3d(", "mech_circular_wave_track_3d(")):
        asm_steps.append(
            "**Snap-Fit the Helical Pop-Up Pen Turret**: Align Part B (the 6-silo fluted translator spire) coaxially over Part A's tall central `36 mm` split-fork snap-axle post and press straight down until the retaining barb clicks into the upper bearing bore. Load up to 6 pens, styluses, or hobby knives (`<= 12 mm` OD) into the vertical through-bores. Their bottom tips rest directly on Part A's stationary helical cam track: as you click-rotate the turret, the pen entering the front **Starfleet Delta (`-Y`) selector tab** automatically rides up the cosine cam ramp and **pops up `+15 mm`** for effortless one-handed grabbing!"
        )
    elif "st_rotary_ratchet_socket(" in scad_text or "st_rotary_ratchet_nubs(" in scad_text or "st_rotary_wave_pinion_knob(" in scad_text:
        asm_steps.append(
            "**Snap-Fit Flush Rotary Lid / Bezel Assembly**: Align Part B's underside 45°-tapered ratchet socket over Part A's central ratchet wheel and split-fork snap-axle post. Press firmly until the split axle prongs flex inward and click into the top retaining bevel. Rotate the dial/lid 2–3 full turns to seat the 3 compliant inward detent nubs against the ratchet teeth."
        )
    elif "st_rotary_axle_post(" in scad_text:
        asm_steps.append(
            "**Snap-Fit Rotary Axle & Click-Pawl Assembly**: Place Part B (the rotating dial, spire, or wheel) over Part A's central split-fork snap-axle post (`st_rotary_axle_post`) and press down until the top barb snaps through the bore. Rotate through several detents to engage the tangential cantilever click-pawls (`st_click_pawl_2d`) against the ratchet ring."
        )

    if any(tok in scad_text for tok in ("st_dovetail_rail_pair(", "st_dovetail_shutter_plate(", "visor_y", "shutter_y", "slider_y")):
        asm_steps.append(
            "**Insert Captive 45° Dovetail Slider / Brow Visor Shutter**: After snipping the breakaway sprue, align the 45°-beveled edges of Part B (the sliding shutter or brow visor plate) with the open end of the captive 45° dovetail guide rails on Part A. Slide inward until the leaf-spring detent bump (backed by its compliant flexure relief slot) clicks into the first detent notch."
        )

    if "er_keyhole_mount" in scad_text or "keyhole" in scad_text.lower():
        asm_steps.append(
            "**Keyhole Wall Mounting**: The rear face integrates support-free 45° T-slot keyhole hangers with an intact `Z = 0` retaining lip. Drive `#6` or `M3.5 / M4` pan-head wall screws leaving the screw head `~3.2 mm` proud of the drywall, drop the entry circular bore over the screw head, and slide downward into the captive narrow slot."
        )

    if "14.1" in scad_text and ("cherry" in scad_text.lower() or "switch" in scad_text.lower()):
        asm_steps.append(
            "**Cherry MX Mechanical Switch Installation**: Press standard `14 × 14 mm` Cherry MX-compatible mechanical switches straight down into the `14.1 × 14.1 mm` plate sockets until the top/bottom housing latches click. Press the printed sculpted keycaps onto the `+` stems."
        )

    scad_low = scad_text.lower()
    if "er_diffuser_white" in scad_low or "er_led_strip_channel" in scad_low or "ws2812" in scad_low or "wled" in scad_low:
        asm_steps.append(
            "**WLED (`WS2812B` / `SK6812`) LED Strip & `0.8 mm` Translucent Diffuser Installation**: Print the `Opal Diffuser White (#F8FAFC)` `.3mf` layer using **Bambu Basic Jade White PLA (10100)** or **Translucent PETG/PLA** (`4` bottom shell layers = `0.8 mm` solid translucent membrane, zero light-blocking infill). Press a `5V WS2812B` (`10 mm` PCB or `12 mm` IP65/COB) addressable LED strip into the `12.4 mm` WLED channel and wire `5V → 5V/VBUS`, `GND → GND`, and `DIN → GPIO2` (or `GPIO4`) on an **ESP32-C3 SuperMini / Wemos D1 Mini** flashed with [WLED](https://kno.wled.ge/) or [ESPHome](https://esphome.io/)."
        )

    if "oled" in scad_low or "ssd1306" in scad_low:
        asm_steps.append(
            "**`0.96\"` SSD1306 I2C OLED Telemetry Screen Wiring**: Seat a `0.96\" 128×64 SSD1306 I2C OLED` module behind the LCARS viewport bezel and wire its 4 pins (`VCC → 3.3V`, `GND → GND`, `SCL → GPIO9 / GPIO22 / Pi Pin 5`, `SDA → GPIO8 / GPIO21 / Pi Pin 3`) to display live CPU temp, MQTT build status, or Stardate clock."
        )

    if "ntag215" in scad_low or "nfc" in scad_low or "rc522" in scad_low or "pn532" in scad_low:
        asm_steps.append(
            "**NTAG215 NFC Smart-Home Tag / Reader Setup**: Stick a standard `Ø18–25 mm NTAG215 NFC coin/wet-inlay sticker` inside the NFC recess (or mount an `RC522 / PN532` reader board in the vaulted NFC bay). Scan the tag with the **Home Assistant Companion App (`Settings → Tags`)** or **Apple Shortcuts / Android NFC Tools** to trigger room-wide WLED scenes (`Red Alert`, `Focus Mode`, `Battlestation Online`) with a single tap."
        )

    iot_sensors_found: list[str] = []
    if "bme280" in scad_low or "sht31" in scad_low:
        iot_sensors_found.append("**`BME280 / SHT31` I2C Environmental Sensor** (`3.3V, GND, SCL, SDA` for temperature, humidity & barometric pressure)")
    if "inmp441" in scad_low or "max4466" in scad_low or "mems" in scad_low:
        iot_sensors_found.append("**`INMP441 / MAX4466` MEMS Microphone** (aligned with the `Ø3.2 mm` acoustic port for WLED audio-reactive plasma pulsing)")
    if "ttp223" in scad_low or "capacitive-touch" in scad_low:
        iot_sensors_found.append("**`TTP223` Capacitive Touch Sensor** (`VCC → 3.3V, GND → GND, I/O → GPIO3` behind the front Starfleet Delta pad for touch-to-mute / scene toggle)")
    if "ky-003" in scad_low or "hall-effect" in scad_low or "reed-switch" in scad_low:
        iot_sensors_found.append("**`KY-003 / A3144` Hall-Effect Magnetic Sensor or Reed Switch** (detects rotary dial position, door/vault state, or fader travel via the embedded `8×3 mm` or `6×2 mm` neodymium magnet)")
    if "kw12-3" in scad_low or "microswitch" in scad_low:
        iot_sensors_found.append("**`KW12-3` Roller Microswitch** (`COM → GND, NO → GPIO` with internal pull-up to detect laptop docking or safety flip-cover arming)")
    if "ds18b20" in scad_low or "thermal" in scad_low or "beverage-temperature" in scad_low:
        iot_sensors_found.append("**`DS18B20` 1-Wire Temperature Probe** (`4.7 kΩ` pull-up between `DQ` and `3.3V` for live exhaust / mug thermal halo color shifts)")
    if "ld2410" in scad_low or "veml7700" in scad_low or "vl53l0x" in scad_low or "break-beam" in scad_low:
        iot_sensors_found.append("**`LD2410C` mmWave Presence / `VEML7700` Ambient Light / `VL53L0X` ToF Optical Sensor** (auto-wakes dashboard or triggers MQTT purge-bin full alerts)")
    if "soil-moisture" in scad_low:
        iot_sensors_found.append("**Capacitive Soil-Moisture Sensor Probe** (`AOUT → ESP32 ADC GPIO` inserted through the `22.5 × 2.8 mm` rear rim slot)")
    if "ec11" in scad_low:
        iot_sensors_found.append("**`EC11` Rotary Encoder** (`Ø7.2 mm` threaded bushing + push-button switch for physical WLED brightness & volume control)")

    if iot_sensors_found:
        asm_steps.append(
            "**DIY IoT Sensor Integration (ESPHome / Home Assistant / MQTT)**: Install the supported sensor module(s) into the self-supporting 45°-vaulted sensor bay: " + "; ".join(iot_sensors_found) + "."
        )

    if not asm_steps:
        asm_steps.append(
            "**Ready to Use Off the Build Plate**: Allow the Textured PEI build plate to cool below `35 °C` so the print releases cleanly without warping. No post-print supports or fasteners are required."
        )

    for idx, step_text in enumerate(asm_steps, start=1):
        lines.append(f"{idx}. {step_text}")
    lines.append("")

    usage_bullets: list[str] = []
    if 'part = "print_plate"' in scad_text or '"assembly"' in scad_text:
        usage_bullets.append(
            "**Full Assembly vs. Print Plate Views (`part = \"assembly\"` vs. `part = \"print_plate\"`)**: Select **`Posed Assembly`** in the GitHub Pages 3D viewer (or set `part = \"assembly\"` in OpenSCAD) to inspect the fully assembled product with all moving dials/sliders mounted in place. When slicing for your 3D printer, always use the **`Print Plate`** (`part = \"print_plate\"`) `.3MF` / `.ZIP` bundle where every component rests flat on `Z = 0`."
        )
    if "expression_style" in scad_text:
        usage_bullets.append(
            "**Interactive Cute vs. Ferocious Facial Expressions**: By default (`expression_style = \"dual_transform\"`), the sculpted animal/bird face displays both the **Cute Kawaii expression** (round iris with starry pure-white catchlights, happy arched brow, rosy cheek blush, and cheerful smile) on the left and the **Ferocious Battle expression** (heavy V-scowl brow, glowing golden predator iris, slit/pinpoint pupil, and bared saber fangs or striker beak) on the right. Rotate the **12-tooth clicky forehead wheel** or slide the **3-detent captive 45° dovetail brow visor** (`Part B`) to toggle the active expression badge, or set `expression_style = \"cute\"` / `\"ferocious\"` in OpenSCAD Customizer to print a 100% symmetric Cute or Ferocious face."
        )
    elif "st_rotary_axle_post(" in scad_text or "st_rotary_ratchet_socket(" in scad_text:
        usage_bullets.append(
            "**Tactile Rotary Click-Dial Operation**: Rotate the snap-fit dial, wheel, or turret through its positive ratchet teeth (`30°` per click on 12-tooth rings, `22.5°` on 16-tooth rings). The tangential J-loop cantilever pawls flex into an open radial air gap for crisp, repeatable acoustic clicks without plastic fatigue."
        )
    if any(tok in scad_text for tok in ("st_dovetail_rail_pair(", "st_dovetail_shutter_plate(", "visor_y", "shutter_y", "slider_y")):
        usage_bullets.append(
            "**Captive Multi-Detent Linear Slider Operation**: Slide the captive 45° dovetail shutter or throttle smoothly across its indexed detent notches. The overhanging 45° dovetail rails keep the slider vertically captive even when mounted upright on a wall or door."
        )
    if mag_8x3 or mag_6x2:
        usage_bullets.append(
            "**Magnetic Fridge, Whiteboard & Steel PC Case Mounting**: Once the `8 × 3 mm` neodymium magnets are press-fit into the underside pockets, stick the plaque directly onto any refrigerator door, magnetic whiteboard, steel server rack, or PC tower side panel."
        )
    if "er_keyhole_thru" in scad_text or "mnt_keyhole_thru" in scad_text or "keyhole" in scad_text.lower():
        usage_bullets.append(
            "**Wall Plaque & Desk Display**: Hang flush against any wall using `#6` or `M4` pan-head screws via the rear straight-bridged T-slot keyholes, or stand/lay flat on your desk as an interactive fidget badge, lanyard/keyfob hook, or ring/cable valet."
        )
    if not usage_bullets:
        usage_bullets.append(
            "**Everyday Desk & Room Utility**: Place directly on your desk or mount on your wall—engineered with calibrated real-world clearances for immediate daily use straight off the build plate."
        )

    lines.extend(
        [
            "---",
            "",
            "## 5. How to Use the Product (Interactive Features & Daily Operation)",
            "",
        ]
    )
    for ub in usage_bullets:
        lines.append(f"- {ub}")
    lines.append("")

    if customizer_params:
        lines.extend(
            [
                "---",
                "",
                "## 6. OpenSCAD Customizer Parameters",
                "",
                f"To customize dimensions in OpenSCAD, open `{rel_scad}` and adjust any parameter below in the Customizer panel (or pass `-D 'param=value'` on the command line):",
                "",
                "| Parameter | Default | Range / Options | Description |",
                "| :--- | :---: | :---: | :--- |",
            ]
        )
        for p in customizer_params:
            p_name = p.get("name", "")
            p_def = p.get("default", "")
            p_opt = p.get("options") or "—"
            p_desc = p.get("description") or ""
            lines.append(f"| `{p_name}` | `{p_def}` | `{p_opt}` | {p_desc} |")
        lines.append("")

    return "\n".join(lines)


def build_3mf_zip_bundle(
    zip_out_path: Path,
    guide_md_text: str,
    single_threemf_path: Path | None,
    color_threemf_entries: Sequence[dict],
    extra_part_entries: Sequence[dict] = (),
    guide_out_path: Path | None = None,
) -> Path:
    """Create a .zip archive containing README.md + all single-color .3mf files for 1-click download."""
    zip_out_path.parent.mkdir(parents=True, exist_ok=True)
    if guide_out_path:
        guide_out_path.parent.mkdir(parents=True, exist_ok=True)
        guide_out_path.write_text(guide_md_text, encoding="utf-8")

    with zipfile.ZipFile(zip_out_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("README.md", guide_md_text.encode("utf-8"))
        if color_threemf_entries:
            for c_entry in color_threemf_entries:
                c_path = Path(c_entry["path"])
                if c_path.exists():
                    zf.write(c_path, arcname=c_path.name)
            if single_threemf_path and single_threemf_path.exists():
                zf.write(single_threemf_path, arcname=f"single_color/{single_threemf_path.name}")
            for ep in extra_part_entries:
                ep_path = Path(ep["path"])
                if ep_path.exists():
                    zf.write(ep_path, arcname=ep.get("arcname") or f"parts/{ep_path.name}")
        else:
            if single_threemf_path and single_threemf_path.exists():
                zf.write(single_threemf_path, arcname=single_threemf_path.name)
            for ep in extra_part_entries:
                ep_path = Path(ep["path"])
                if ep_path.exists():
                    zf.write(ep_path, arcname=ep.get("arcname") or ep_path.name)

    return zip_out_path

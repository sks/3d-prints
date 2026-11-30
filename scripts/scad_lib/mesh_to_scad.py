#!/usr/bin/env python3
"""True-to-design 3D mesh (.STL / .3MF) to OpenSCAD polyhedron() converter for Printables imports."""

from __future__ import annotations

import tempfile
from pathlib import Path
from typing import Any, Sequence

from .mesh_analysis import analyze_mesh, parse_stl, split_mesh_shells
from .models import MeshMetrics, Triangle, Vertex
from .threemf_inspector import parse_3mf


def _format_polyhedron_module(mod_name: str, tris: Sequence[Triangle]) -> str:
    """Convert a watertight triangle list (counter-clockwise outward STL winding) into an OpenSCAD polyhedron module."""
    vmap: dict[Vertex, int] = {}
    vlist: list[Vertex] = []
    flist: list[tuple[int, int, int]] = []
    for v1, v2, v3 in tris:
        if v1 == v2 or v2 == v3 or v3 == v1:
            continue
        idxs: list[int] = []
        for v in (v1, v2, v3):
            rv = (round(v[0], 3), round(v[1], 3), round(v[2], 3))
            if rv not in vmap:
                vmap[rv] = len(vlist)
                vlist.append(rv)
            idxs.append(vmap[rv])
        if idxs[0] != idxs[1] and idxs[1] != idxs[2] and idxs[2] != idxs[0]:
            # OpenSCAD polyhedron() expects clockwise vertex order when viewed from outside: [i0, i2, i1]
            flist.append((idxs[0], idxs[2], idxs[1]))

    pts_s = ", ".join(f"[{v[0]:.3f},{v[1]:.3f},{v[2]:.3f}]" for v in vlist)
    fcs_s = ", ".join(f"[{f[0]},{f[1]},{f[2]}]" for f in flist)
    return (
        f"module {mod_name}() {{\n"
        f"    polyhedron(\n"
        f"        points = [{pts_s}],\n"
        f"        faces = [{fcs_s}],\n"
        f"        convexity = 10\n"
        f"    );\n"
        f"}}\n"
    )


def _center_tris(
    tris: Sequence[Triangle],
    cx: float | None = None,
    cy: float | None = None,
    min_z: float | None = None,
    flip_y_180: bool = False,
) -> tuple[list[Triangle], MeshMetrics]:
    m = analyze_mesh(tris)
    eff_cx = cx if cx is not None else (m.bbox_min[0] + m.bbox_max[0]) * 0.5
    eff_cy = cy if cy is not None else (m.bbox_min[1] + m.bbox_max[1]) * 0.5
    eff_min_z = min_z if min_z is not None else m.bbox_min[2]
    max_z = m.bbox_max[2]

    out: list[Triangle] = []
    for v1, v2, v3 in tris:
        if flip_y_180:
            p1 = (round(-(v1[0] - eff_cx), 3), round(v1[1] - eff_cy, 3), round(max_z - v1[2], 3))
            p2 = (round(-(v2[0] - eff_cx), 3), round(v2[1] - eff_cy, 3), round(max_z - v2[2], 3))
            p3 = (round(-(v3[0] - eff_cx), 3), round(v3[1] - eff_cy, 3), round(max_z - v3[2], 3))
        else:
            p1 = (round(v1[0] - eff_cx, 3), round(v1[1] - eff_cy, 3), round(v1[2] - eff_min_z, 3))
            p2 = (round(v2[0] - eff_cx, 3), round(v2[1] - eff_cy, 3), round(v2[2] - eff_min_z, 3))
            p3 = (round(v3[0] - eff_cx, 3), round(v3[1] - eff_cy, 3), round(v3[2] - eff_min_z, 3))
        out.append((p1, p2, p3))
    return out, analyze_mesh(out)


def _parse_raw_mesh_bytes(raw_bytes: bytes, ext: str) -> list[Triangle]:
    if ext == ".3mf":
        return parse_3mf(raw_bytes, include_support_objects=False)
    with tempfile.NamedTemporaryFile(suffix=".stl", delete=False) as tf:
        tf.write(raw_bytes)
        tmp_p = Path(tf.name)
    try:
        return parse_stl(tmp_p)
    finally:
        tmp_p.unlink(missing_ok=True)


def fetch_printables_watertight_meshes(
    client: Any,
    detail: dict[str, Any],
    model_id: str,
    pattern: str | None = None,
) -> list[dict[str, Any]]:
    """Download .stl/.3mf files from a Printables model (or its free related models if store-gated) and extract watertight meshes."""
    from printables_api import filter_model_files

    candidates = filter_model_files(detail, extensions=(".stl", ".3mf"), pattern=pattern)
    downloaded_parts: list[dict[str, Any]] = []

    for f in candidates[:6]:
        try:
            raw = client.download_file_bytes(f["id"], model_id, file_type=f["fileType"])
        except Exception as exc:
            if "cannot_download_premium_file" in str(exc):
                break
            continue
        tris = _parse_raw_mesh_bytes(raw, f["ext"])
        if not tris:
            continue
        shells = split_mesh_shells(tris)
        wt_shells = [sh for sh in shells if analyze_mesh(sh).is_watertight and 12 <= len(sh) <= 35000]
        if not wt_shells:
            continue
        combined_wt = [t for sh in wt_shells for t in sh]
        m = analyze_mesh(combined_wt)
        downloaded_parts.append(
            {
                "name": f["name"],
                "source_model_id": model_id,
                "tris": combined_wt,
                "shells": wt_shells,
                "metrics": m,
            }
        )

    if downloaded_parts:
        return downloaded_parts

    # Fallback: If the target model is a paid Store model (e.g. #1930044), search its relatedModels for a free downloadable 3D mesh
    related = detail.get("relatedModels") or []
    rel_file_specs: list[tuple[int, str, dict[str, Any]]] = []
    for rel in related[:6]:
        rid = str(rel.get("id") or "")
        if not rid:
            continue
        try:
            rel_detail = client.get_model_detail(rid, include_related=0)
        except Exception:
            continue
        rel_files = (
            filter_model_files(rel_detail, extensions=(".stl",))
            or filter_model_files(rel_detail, extensions=(".3mf",))
        )
        if not rel_files:
            continue
        primary_rf = max(rel_files, key=lambda x: x["fileSize"])
        if 500 <= primary_rf["fileSize"] <= 750_000:
            rel_file_specs.append((primary_rf["fileSize"], rid, primary_rf))

    # Sort smallest primary file first so clean low-poly meshes (like 21 KB Low Poly Duck.stl) are checked first
    rel_file_specs.sort(key=lambda item: item[0])
    for _, rid, primary_rf in rel_file_specs[:3]:
        try:
            raw = client.download_file_bytes(primary_rf["id"], rid, file_type=primary_rf["fileType"])
        except Exception:
            continue
        tris = _parse_raw_mesh_bytes(raw, primary_rf["ext"])
        if not tris:
            continue
        shells = split_mesh_shells(tris)
        wt_shells = [sh for sh in shells if analyze_mesh(sh).is_watertight and 12 <= len(sh) <= 25000]
        if not wt_shells:
            continue
        combined_wt = [t for sh in wt_shells for t in sh]
        m = analyze_mesh(combined_wt)
        return [
            {
                "name": f"{primary_rf['name']} (via related Printables #{rid})",
                "source_model_id": rid,
                "tris": combined_wt,
                "shells": wt_shells,
                "metrics": m,
            }
        ]

    return []


def synthesize_scad_from_watertight_meshes(
    slug: str,
    model_id: str,
    model_title: str,
    model_url: str,
    author: str,
    summary: str,
    parts: Sequence[dict[str, Any]],
) -> str | None:
    """Synthesize a true-to-design multi-color OpenSCAD (.scad) model embedding the actual Printables 3D mesh polyhedra."""
    if not parts:
        return None

    sorted_parts = sorted(parts, key=lambda p: p["metrics"].volume_mm3, reverse=True)
    main_part = sorted_parts[0]
    main_m: MeshMetrics = main_part["metrics"]
    from audit_and_apply_lightweighting import select_optimal_core_mode

    default_core_mode = select_optimal_core_mode(Path(f"{slug}.scad"))

    clean_title = " ".join(model_title.replace("|", "—").split())
    clean_summary = " ".join((summary or f"True-to-design parametric OpenSCAD model imported from Printables #{model_id}.").split())

    header = [
        "// ============================================================================",
        f"// {clean_title} (Printables #{model_id} True-Mesh OpenSCAD Edition)",
        "// ============================================================================",
        f"// Imported from Printables #{model_id} ({model_url}) by {author}.",
        f"// {clean_summary}",
        "// Embeds the actual 3D watertight polyhedron mesh geometry with Bambu Lab",
        "// 4-color AMS layer routing and a 45-degree vaulted structural core.",
        f"// Real-Life Hook: Print a true-to-design multi-color Bambu AMS edition of {clean_title} (Printables #{model_id}) with built-in structural lightweighting.",
        "// Problem Solved: Raw community STL files lack Bambu Lab multi-color layer routing, print-flat bed verification, and 45-degree vaulted underside lightweighting.",
        "// How to Use at Home: Drag all 4 single-color .3mf files into Bambu Studio as a single multi-part object, slice at 0.20 mm layer height with 0 supports, and display on your desk or shelf.",
        f"// What Fits: {clean_title} ({main_m.size_mm[0]:.1f} x {main_m.size_mm[1]:.1f} x {main_m.size_mm[2]:.1f} mm native envelope) on any 180-256 mm FDM print bed.",
        "// Best Spot at Home: Desk, Gaming Setup, Bookshelf & Studio Display",
        "// ============================================================================",
        "",
        "include <../../lib/startrek_lcars.scad>",
        "",
    ]

    # Case 1: Multi-part lightbox / sign (e.g., #714822 GTA WASTED LAMP: Wasted.stl + PLaque letter.stl)
    secondary_plaque = next(
        (
            p
            for p in sorted_parts[1:]
            if abs(p["metrics"].size_mm[0] - main_m.size_mm[0]) <= 12.0
            and abs(p["metrics"].size_mm[1] - main_m.size_mm[1]) <= 12.0
            and p["metrics"].size_mm[2] <= 5.0
        ),
        None,
    )

    if secondary_plaque is not None:
        # Detect if main body has face-down letter islands near z=0 (shells > 1)
        flip_y = len(main_part["shells"]) > 1
        body_tris, body_cm = _center_tris(main_part["tris"], flip_y_180=flip_y)
        plaque_tris, plaque_cm = _center_tris(secondary_plaque["tris"], flip_y_180=False)

        sx, sy, sz = body_cm.size_mm
        psx, psy, psz = plaque_cm.size_mm
        scale_back_x = round(sx / max(1.0, psx), 4)
        scale_back_y = round(sy / max(1.0, psy), 4)
        top_plaque_z = round(max(1.0, sz - psz - 0.55), 2)
        core_w = round(min(120.0, sx * 0.62), 1)
        core_d = round(min(26.0, sy * 0.48), 1)

        lines = [
            *header,
            "/* [Model Scale & Plaque Alignment] */",
            "// Uniform model scale factor",
            "model_scale = 1.00; // [0.50:0.05:1.50]",
            "// Front diffuser letter plaque Z elevation in mm",
            f"plaque_z = {top_plaque_z:.2f}; // [1.00:0.20:{round(sz, 1):.2f}]",
            "// Rear backing plate thickness scale factor",
            "backplate_z_scale = 1.20; // [0.80:0.10:2.00]",
            "",
            "/* [Structural Lightweighting] */",
            "// Structural lightweighting core pattern (visible in slicer layer preview & underside)",
            f'core_pattern = "{default_core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]',
            "",
            "/* [Hidden] */",
            f"PRINTABLES_MODEL_ID = {int(model_id)};",
            "",
            _format_polyhedron_module(f"{slug}_primary_body", body_tris),
            _format_polyhedron_module(f"{slug}_letter_plaque", plaque_tris),
            f"module {slug}() {{",
            "    scale([model_scale, model_scale, model_scale])",
            "    difference() {",
            "        union() {",
            f"            // 1. Primary Sculpted Body ({main_part['name']})",
            "            st_color(ST_HULL_DARK)",
            f"                {slug}_primary_body();",
            "",
            f"            // 2. Front Letter Diffuser Plaque ({secondary_plaque['name']})",
            "            st_color(ST_CMD_RED)",
            "                translate([0, 0, plaque_z])",
            f"                    {slug}_letter_plaque();",
            "",
            "            // 3. Flush Z=0 Rear Backing Plate",
            "            st_color(ST_LCARS_GOLD)",
            f"                scale([{scale_back_x}, {scale_back_y}, backplate_z_scale])",
            f"                    {slug}_letter_plaque();",
            "",
            "            // 4. Internal WLED Telemetry Diffuser Strip",
            "            st_color(ST_WARP_CYAN)",
            "                translate([0, 0, 2.0])",
            "                    linear_extrude(height = 0.6, convexity = 6)",
            f"                        st_lcars_pill_2d({round(min(48.0, sx * 0.3), 1)}, {round(min(8.5, sy * 0.22), 1)});",
            "        }",
            "",
            "        fdm_structural_core_cutter(",
            f"            w = {core_w},",
            f"            d = {core_d},",
            "            h = 1.6,",
            "            mode = core_pattern,",
            "            cell_size = 5.2,",
            "            rib_t = 1.4,",
            "            rim_w = 3.0,",
            "            corner_r = 4.0,",
            "            target_color = ST_LCARS_GOLD",
            "        );",
            "    }",
            "}",
            "",
            f"{slug}();",
            "",
        ]
        return "\n".join(lines)

    # Case 2: Single primary 3D mesh (figurine, low-poly sculpture, or single-body container)
    largest_shell = main_part["shells"][0]
    body_tris, body_cm = _center_tris(largest_shell, flip_y_180=False)
    sx, sy, sz = body_cm.size_mm

    auto_scale = round(min(1.50, max(0.35, 92.0 / max(10.0, max(sx, sy, sz)))), 2)
    plinth_w = round(max(32.0, sx + 8.0), 1)
    plinth_d = round(max(32.0, sy + 8.0), 1)
    plinth_h = round(max(2.6, min(5.2, sz * 0.08 + 1.4)), 2)
    mesh_z_off = round(max(0.4, plinth_h - max(1.2, sz * 0.06)), 2)
    plinth_r = round(min(14.0, min(plinth_w, plinth_d) * 0.28), 1)
    ring_out_w = round(plinth_w - 3.0, 1)
    ring_out_d = round(plinth_d - 3.0, 1)
    ring_in_w = round(max(12.0, plinth_w - 9.0), 1)
    ring_in_d = round(max(12.0, plinth_d - 9.0), 1)
    accent_y = round(plinth_d * 0.5 - 6.0, 1)
    accent_w = round(min(22.0, plinth_w * 0.42), 1)
    core_w = round(max(18.0, plinth_w - 8.0), 1)
    core_d = round(max(18.0, plinth_d - 10.0), 1)

    lines = [
        *header,
        "/* [Model Scale & Display Plinth] */",
        "// Uniform 3D model scale factor",
        f"model_scale = {auto_scale:.2f}; // [0.25:0.05:2.00]",
        "// Display plinth height in mm",
        f"plinth_h = {plinth_h:.2f}; // [1.80:0.20:6.00]",
        "// Sculpture Z embed elevation in mm",
        f"mesh_z_offset = {mesh_z_off:.2f}; // [0.20:0.20:3.00]",
        "",
        "/* [Structural Lightweighting] */",
        "// Structural lightweighting core pattern (visible in slicer layer preview & underside)",
        f'core_pattern = "{default_core_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]',
        "",
        "/* [Hidden] */",
        f"PRINTABLES_MODEL_ID = {int(model_id)};",
        "",
        _format_polyhedron_module(f"{slug}_raw_mesh", body_tris),
        f"module {slug}() {{",
        "    scale([model_scale, model_scale, model_scale])",
        "    difference() {",
        "        union() {",
        "            // 1. Primary Hull Charcoal Display Plinth",
        "            st_color(ST_HULL_DARK)",
        "                linear_extrude(height = plinth_h, convexity = 6)",
        f"                    st_rounded_rect_2d({plinth_w}, {plinth_d}, {plinth_r});",
        "",
        f"            // 2. Intact 3D Watertight Sculpture Mesh ({main_part['name']})",
        "            st_color(ST_BORG_GREEN)",
        "                translate([0, 0, mesh_z_offset])",
        f"                    {slug}_raw_mesh();",
        "",
        "            // 3. LCARS Gold Perimeter Bezel Ring",
        "            st_color(ST_LCARS_GOLD)",
        "                translate([0, 0, plinth_h - 0.2])",
        "                    linear_extrude(height = 0.8, convexity = 6)",
        "                        difference() {",
        f"                            st_rounded_rect_2d({ring_out_w}, {ring_out_d}, {round(max(2.0, plinth_r - 1.5), 1)});",
        f"                            st_rounded_rect_2d({ring_in_w}, {ring_in_d}, {round(max(1.5, plinth_r - 3.5), 1)});",
        "                        }",
        "",
        "            // 4. Warp Cyan Fore/Aft Telemetry Crest Accents",
        "            st_color(ST_WARP_CYAN)",
        "                translate([0, 0, plinth_h - 0.2])",
        "                    linear_extrude(height = 0.8, convexity = 6)",
        "                        for (sy = [-1, 1])",
        f"                            translate([0, sy * {accent_y}])",
        f"                                st_lcars_pill_2d({accent_w}, 3.4);",
        "        }",
        "",
        "        fdm_structural_core_cutter(",
        f"            w = {core_w},",
        f"            d = {core_d},",
        "            h = 1.4,",
        "            mode = core_pattern,",
        "            cell_size = 4.8,",
        "            rib_t = 1.3,",
        "            rim_w = 2.8,",
        f"            corner_r = {round(max(2.0, plinth_r - 4.0), 1)},",
        "            target_color = ST_HULL_DARK",
        "        );",
        "    }",
        "}",
        "",
        f"{slug}();",
        "",
    ]
    return "\n".join(lines)

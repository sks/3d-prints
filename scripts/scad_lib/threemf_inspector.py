#!/usr/bin/env python3
"""3MF mesh parser, internal socket/cavity detector, and 3MF-to-OpenSCAD reverse-engineering inspector."""

from __future__ import annotations

import collections
import io
import math
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from typing import Sequence

from .mesh_analysis import analyze_mesh
from .models import (
    MeshMetrics,
    Triangle,
    Vertex,
    match_3mf_cavity_hardware_spec,
)

_3MF_CORE_NS = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
_3MF_MAT_NS = "http://schemas.microsoft.com/3dmanufacturing/material/2015/02"
_3MF_PROD_NS = "http://schemas.microsoft.com/3dmanufacturing/production/2015/06"


def _parse_3mf_transform(transform_str: str | None) -> tuple[float, ...]:
    """Parse a 3MF 3x4 affine transform string ('m00 m01 m02 m10 m11 m12 m20 m21 m22 m30 m31 m32')."""
    if not transform_str:
        return (1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0)
    parts = [float(x) for x in transform_str.strip().split()]
    if len(parts) != 12:
        return (1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0)
    return tuple(parts)


def _compose_3mf_transforms(parent_t: tuple[float, ...], child_t: tuple[float, ...]) -> tuple[float, ...]:
    """Compose two 3MF 3x4 row-vector affine transforms (v' = v * Child * Parent)."""
    a00, a01, a02, a10, a11, a12, a20, a21, a22, a30, a31, a32 = child_t
    b00, b01, b02, b10, b11, b12, b20, b21, b22, b30, b31, b32 = parent_t
    return (
        a00 * b00 + a01 * b10 + a02 * b20,
        a00 * b01 + a01 * b11 + a02 * b21,
        a00 * b02 + a01 * b12 + a02 * b22,
        a10 * b00 + a11 * b10 + a12 * b20,
        a10 * b01 + a11 * b11 + a12 * b21,
        a10 * b02 + a11 * b12 + a12 * b22,
        a20 * b00 + a21 * b10 + a22 * b20,
        a20 * b01 + a21 * b11 + a22 * b21,
        a20 * b02 + a21 * b12 + a22 * b22,
        a30 * b00 + a31 * b10 + a32 * b20 + b30,
        a30 * b01 + a31 * b11 + a32 * b21 + b31,
        a30 * b02 + a31 * b12 + a32 * b22 + b32,
    )


def _apply_3mf_transform(v: Vertex, t: tuple[float, ...]) -> Vertex:
    x, y, z = v
    m00, m01, m02, m10, m11, m12, m20, m21, m22, m30, m31, m32 = t
    return (
        round(x * m00 + y * m10 + z * m20 + m30, 4),
        round(x * m01 + y * m11 + z * m21 + m31, 4),
        round(x * m02 + y * m12 + z * m22 + m32, 4),
    )


def _open_3mf_zip(threemf_source: Path | bytes) -> zipfile.ZipFile:
    if isinstance(threemf_source, (bytes, bytearray)):
        return zipfile.ZipFile(io.BytesIO(threemf_source), "r")
    return zipfile.ZipFile(Path(threemf_source), "r")


def parse_3mf(threemf_source: Path | bytes, include_support_objects: bool = False) -> list[Triangle]:
    """Parse all 3D mesh triangles from a .3mf archive (supporting component hierarchies and p:path sub-models)."""
    ns = {"m": _3MF_CORE_NS}
    prod_path_attr = f"{{{_3MF_PROD_NS}}}path"

    with _open_3mf_zip(threemf_source) as zf:
        names = set(zf.namelist())
        model_files = [n for n in zf.namelist() if n.endswith(".model")]
        if not model_files:
            return []

        roots_by_path: dict[str, ET.Element] = {}
        objects_by_key: dict[tuple[str, str], ET.Element] = {}
        for mf in model_files:
            norm_path = "/" + mf.lstrip("/")
            root = ET.fromstring(zf.read(mf))
            roots_by_path[norm_path] = root
            for obj in root.findall(".//m:resources/m:object", ns):
                oid = obj.attrib.get("id", "")
                if oid:
                    objects_by_key[(norm_path, oid)] = obj

        main_path = "/3D/3dmodel.model" if "3D/3dmodel.model" in names else ("/" + model_files[0].lstrip("/"))
        main_root = roots_by_path.get(main_path)
        if main_root is None:
            return []

        mesh_cache: dict[tuple[str, str], tuple[list[Vertex], list[tuple[int, int, int]]]] = {}

        def _get_raw_mesh(model_path: str, oid: str) -> tuple[list[Vertex], list[tuple[int, int, int]]]:
            key = (model_path, oid)
            if key in mesh_cache:
                return mesh_cache[key]
            obj = objects_by_key.get(key)
            if obj is None:
                mesh_cache[key] = ([], [])
                return ([], [])
            verts = [
                (float(v.attrib["x"]), float(v.attrib["y"]), float(v.attrib["z"]))
                for v in obj.findall("./m:mesh/m:vertices/m:vertex", ns)
            ]
            tris_idx = [
                (int(t.attrib["v1"]), int(t.attrib["v2"]), int(t.attrib["v3"]))
                for t in obj.findall("./m:mesh/m:triangles/m:triangle", ns)
            ]
            mesh_cache[key] = (verts, tris_idx)
            return (verts, tris_idx)

        out_tris: list[Triangle] = []

        def _collect_object(model_path: str, oid: str, xform: tuple[float, ...], depth: int = 0) -> None:
            if depth > 12:
                return
            obj = objects_by_key.get((model_path, oid))
            if obj is None:
                return
            obj_type = obj.attrib.get("type", "model").lower()
            obj_name = obj.attrib.get("name", "")
            if not include_support_objects and (
                obj_type in {"support", "solidsupport"}
                or "support" in obj_name.lower()
            ):
                return

            verts, tris_idx = _get_raw_mesh(model_path, oid)
            if verts and tris_idx:
                t_verts = [_apply_3mf_transform(v, xform) for v in verts]
                for i1, i2, i3 in tris_idx:
                    if 0 <= i1 < len(t_verts) and 0 <= i2 < len(t_verts) and 0 <= i3 < len(t_verts):
                        out_tris.append((t_verts[i1], t_verts[i2], t_verts[i3]))

            for comp in obj.findall("./m:components/m:component", ns):
                cid = comp.attrib.get("objectid", "")
                c_path = comp.attrib.get(prod_path_attr)
                target_path = ("/" + c_path.lstrip("/")) if c_path else model_path
                c_xform = _compose_3mf_transforms(xform, _parse_3mf_transform(comp.attrib.get("transform")))
                _collect_object(target_path, cid, c_xform, depth + 1)

        build_items = main_root.findall("./m:build/m:item", ns)
        if build_items:
            for item in build_items:
                oid = item.attrib.get("objectid", "")
                i_path = item.attrib.get(prod_path_attr)
                target_path = ("/" + i_path.lstrip("/")) if i_path else main_path
                i_xform = _parse_3mf_transform(item.attrib.get("transform"))
                _collect_object(target_path, oid, i_xform, 0)
        else:
            identity = _parse_3mf_transform(None)
            for (m_path, oid) in objects_by_key:
                _collect_object(m_path, oid, identity, 0)

        return out_tris


def detect_3mf_cavities(
    verts: Sequence[Vertex],
    tris_idx: Sequence[tuple[int, int, int]],
    bbox_min: tuple[float, float, float],
    bbox_max: tuple[float, float, float],
) -> list[dict]:
    """Detect internal socket/pocket floors, bore diameters, rectangular dimensions, and pitch from a 3MF object mesh."""
    if not verts or not tris_idx:
        return []

    min_z, max_z = bbox_min[2], bbox_max[2]
    total_h = max_z - min_z
    if total_h < 2.0:
        return []

    z_tris: dict[float, list[tuple[int, int, int, float]]] = collections.defaultdict(list)
    for i1, i2, i3 in tris_idx:
        v1, v2, v3 = verts[i1], verts[i2], verts[i3]
        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-6:
            continue
        if cz / norm > 0.97:
            zc = round((v1[2] + v2[2] + v3[2]) / 3.0, 2)
            if min_z + 0.5 <= zc <= max_z - 2.5:
                z_tris[zc].append((i1, i2, i3, 0.5 * norm))

    cavity_groups: list[dict] = []
    for z_floor, fl_tris in sorted(z_tris.items(), key=lambda kv: -sum(t[3] for t in kv[1])):
        total_plane_area = sum(t[3] for t in fl_tris)
        if total_plane_area < 25.0:
            continue

        parent: dict[int, int] = {}
        for i1, i2, i3, _ in fl_tris:
            for idx in (i1, i2, i3):
                parent.setdefault(idx, idx)

        def _find(x: int) -> int:
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        def _union(a: int, b: int) -> None:
            ra, rb = _find(a), _find(b)
            if ra != rb:
                parent[ra] = rb

        for i1, i2, i3, _ in fl_tris:
            _union(i1, i2)
            _union(i2, i3)

        comp_verts: dict[int, list[Vertex]] = collections.defaultdict(list)
        comp_area: dict[int, float] = collections.defaultdict(float)
        for idx in parent:
            comp_verts[_find(idx)].append(verts[idx])
        for i1, _, _, area in fl_tris:
            comp_area[_find(i1)] += area

        by_size: dict[tuple[float, float], list[tuple[float, float, float]]] = collections.defaultdict(list)
        for root_idx, pts in comp_verts.items():
            c_area = comp_area[root_idx]
            if c_area < 8.0:
                continue
            xs = [p[0] for p in pts]
            ys = [p[1] for p in pts]
            dx = round(max(xs) - min(xs), 1)
            dy = round(max(ys) - min(ys), 1)
            if dx < 3.0 or dy < 3.0:
                continue
            cx = (min(xs) + max(xs)) * 0.5
            cy = (min(ys) + max(ys)) * 0.5
            by_size[(dx, dy)].append((cx, cy, c_area))

        for (dx, dy), instances in sorted(by_size.items(), key=lambda kv: -len(kv[1])):
            avg_area = sum(item[2] for item in instances) / len(instances)
            rect_area = dx * dy
            fill_ratio = avg_area / rect_area if rect_area > 0 else 0.0
            is_circular = abs(dx - dy) <= 0.4 and 0.68 <= fill_ratio <= 0.84
            shape = "circle_bore" if is_circular else "rect_pocket"
            bore_d = round((dx + dy) * 0.5, 2) if is_circular else None

            pitch_mm: float | None = None
            if len(instances) >= 2:
                nn_dists: list[float] = []
                for idx_a, (ax, ay, _) in enumerate(instances):
                    best_d = min(
                        math.hypot(ax - bx, ay - by)
                        for idx_b, (bx, by, _) in enumerate(instances)
                        if idx_a != idx_b
                    )
                    if best_d > 1.0:
                        nn_dists.append(best_d)
                if nn_dists:
                    pitch_mm = round(min(nn_dists), 2)

            cavity_groups.append(
                {
                    "z_floor_mm": z_floor,
                    "floor_septum_mm": round(z_floor - min_z, 2),
                    "depth_to_top_mm": round(max_z - z_floor, 2),
                    "count": len(instances),
                    "shape": shape,
                    "size_xy_mm": [dx, dy],
                    "diameter_mm": bore_d,
                    "pitch_mm": pitch_mm,
                    "min_wall_between_mm": round(pitch_mm - bore_d, 2)
                    if (pitch_mm is not None and bore_d is not None and pitch_mm > bore_d)
                    else None,
                    "hardware_hint": match_3mf_cavity_hardware_spec(bore_d, (dx, dy)),
                }
            )
    return cavity_groups[:12]


def inspect_3mf_package(threemf_source: Path | bytes, label: str | None = None) -> dict:
    """Reverse-engineer a .3mf package into object metrics, multi-color inlay specs, cavities, and OpenSCAD code."""
    ns = {"m": _3MF_CORE_NS, "mat": _3MF_MAT_NS}
    src_name = label or (Path(threemf_source).name if isinstance(threemf_source, Path) else "model.3mf")

    with _open_3mf_zip(threemf_source) as zf:
        archive_files = zf.namelist()
        model_files = [n for n in archive_files if n.endswith(".model")]
        if not model_files:
            raise ValueError(f"No .model XML found in {src_name}")

        materials: list[dict] = []
        objects_report: list[dict] = []
        all_cavities: list[dict] = []

        for mf in model_files:
            root = ET.fromstring(zf.read(mf))
            for bm in root.findall(".//m:basematerials", ns):
                bm_id = bm.attrib.get("id", "1")
                for idx, base in enumerate(bm):
                    materials.append(
                        {
                            "group_type": "basematerials",
                            "group_id": bm_id,
                            "index": idx,
                            "name": base.attrib.get("name", f"Material_{idx}"),
                            "color": base.attrib.get("displaycolor", ""),
                        }
                    )
            for cg in root.findall(".//mat:colorgroup", ns):
                cg_id = cg.attrib.get("id", "")
                colors = [c.attrib.get("color", "") for c in cg.findall("./mat:color", ns)]
                materials.append(
                    {
                        "group_type": "colorgroup",
                        "group_id": cg_id,
                        "colors": colors,
                    }
                )

            raw_objs = root.findall(".//m:resources/m:object", ns)
            parsed_objs: list[tuple[ET.Element, list[Vertex], list[tuple[int, int, int]], MeshMetrics, float]] = []
            for obj in raw_objs:
                verts = [
                    (
                        round(float(v.attrib["x"]), 4),
                        round(float(v.attrib["y"]), 4),
                        round(float(v.attrib["z"]), 4),
                    )
                    for v in obj.findall("./m:mesh/m:vertices/m:vertex", ns)
                ]
                tris_idx = [
                    (int(t.attrib["v1"]), int(t.attrib["v2"]), int(t.attrib["v3"]))
                    for t in obj.findall("./m:mesh/m:triangles/m:triangle", ns)
                ]
                if not verts or not tris_idx:
                    continue
                tris: list[Triangle] = [
                    (verts[i1], verts[i2], verts[i3])
                    for i1, i2, i3 in tris_idx
                    if 0 <= i1 < len(verts) and 0 <= i2 < len(verts) and 0 <= i3 < len(verts)
                ]
                metrics = analyze_mesh(tris)
                sx, sy, sz = metrics.size_mm
                bbox_vol = sx * sy * sz
                parsed_objs.append((obj, verts, tris_idx, metrics, bbox_vol))

            non_support_vols = [
                bvol
                for obj, _, _, _, bvol in parsed_objs
                if "support" not in obj.attrib.get("name", "").lower()
                and obj.attrib.get("type", "model").lower() not in {"support", "solidsupport"}
            ]
            max_bvol = max(non_support_vols) if non_support_vols else 0.0

            for obj, verts, tris_idx, metrics, bvol in parsed_objs:
                oid = obj.attrib.get("id", "")
                oname = obj.attrib.get("name", f"object_{oid}")
                otype = obj.attrib.get("type", "model")
                sx, sy, sz = metrics.size_mm

                if "support" in oname.lower() or otype.lower() in {"support", "solidsupport"}:
                    role = "custom_support"
                elif sz <= 1.25 and len(parsed_objs) > 1 and bvol < max_bvol * 0.5:
                    role = "color_inlay"
                elif abs(bvol - max_bvol) < 1e-4:
                    role = "primary_body"
                else:
                    role = "sub_part"

                cavities = detect_3mf_cavities(verts, tris_idx, metrics.bbox_min, metrics.bbox_max) if role == "primary_body" else []
                all_cavities.extend(cavities)

                objects_report.append(
                    {
                        "id": oid,
                        "name": oname,
                        "type": otype,
                        "role": role,
                        "pid": obj.attrib.get("pid"),
                        "pindex": obj.attrib.get("pindex"),
                        "vertices": metrics.vertices,
                        "triangles": metrics.tris,
                        "shells": metrics.shells,
                        "is_watertight": metrics.is_watertight,
                        "volume_cm3": metrics.volume_cm3,
                        "bbox_min": list(metrics.bbox_min),
                        "bbox_max": list(metrics.bbox_max),
                        "size_mm": list(metrics.size_mm),
                        "steep_overhang_mm2": metrics.steep_overhang_mm2,
                        "cavities": cavities,
                    }
                )

    combined_tris = parse_3mf(threemf_source, include_support_objects=False)
    combined_metrics = analyze_mesh(combined_tris)
    inlay_objs = [o for o in objects_report if o["role"] == "color_inlay"]
    support_objs = [o for o in objects_report if o["role"] == "custom_support"]
    primary_objs = [o for o in objects_report if o["role"] == "primary_body"]

    inlay_thickness_mm = round(inlay_objs[0]["size_mm"][2], 2) if inlay_objs else None
    dfm_insights: list[str] = []
    if inlay_objs:
        dfm_insights.append(
            f"Flush Multi-Color Text/Symbol Inlay Pattern: {len(inlay_objs)} separate inlay object(s) "
            f"with z_thickness={inlay_thickness_mm} mm ({round((inlay_thickness_mm or 0.6) / 0.2)} layers at 0.20 mm) "
            "embedded co-planar inside the parent surface so Bambu Studio prints crisp multi-color labels on a single face."
        )
    if support_objs:
        s_sizes = ", ".join(
            f"{o['name']} ({o['size_mm'][0]:.1f}x{o['size_mm'][1]:.1f}x{o['size_mm'][2]:.1f} mm)"
            for o in support_objs
        )
        dfm_insights.append(
            f"Custom CAD Breakaway Support Fin(s) Detected: {s_sizes}. In OpenSCAD, replace detachable support fins "
            "with a self-supporting <= 45 deg chamfer/vault or necked Z=0 breakaway sprue (st_breakaway_sprue)."
        )
    for cav in all_cavities:
        if cav["shape"] == "circle_bore" and cav["diameter_mm"]:
            hint = f" [{cav['hardware_hint']}]" if cav["hardware_hint"] else ""
            pitch_s = f", pitch={cav['pitch_mm']:.2f} mm (rib={cav['min_wall_between_mm']:.2f} mm)" if cav["pitch_mm"] else ""
            dfm_insights.append(
                f"Detected {cav['count']}x Circular Bores: d={cav['diameter_mm']:.2f} mm, "
                f"floor_z={cav['z_floor_mm']:.2f} mm (septum={cav['floor_septum_mm']:.2f} mm), "
                f"depth={cav['depth_to_top_mm']:.2f} mm{pitch_s}{hint}."
            )
        elif cav["shape"] == "rect_pocket":
            dx, dy = cav["size_xy_mm"]
            hint = f" [{cav['hardware_hint']}]" if cav["hardware_hint"] else ""
            dfm_insights.append(
                f"Detected {cav['count']}x Rectangular Pockets: {dx:.2f} x {dy:.2f} mm, "
                f"floor_z={cav['z_floor_mm']:.2f} mm (septum={cav['floor_septum_mm']:.2f} mm), "
                f"depth={cav['depth_to_top_mm']:.2f} mm{hint}."
            )

    scad_snippet = generate_scad_reference_from_3mf_inspection(
        src_name=src_name,
        combined_metrics=combined_metrics,
        primary_objs=primary_objs,
        inlay_objs=inlay_objs,
        cavities=all_cavities,
    )

    return {
        "file": src_name,
        "archive_files": archive_files,
        "object_count": len(objects_report),
        "primary_count": len(primary_objs),
        "color_inlay_count": len(inlay_objs),
        "custom_support_count": len(support_objs),
        "inlay_thickness_mm": inlay_thickness_mm,
        "materials": materials,
        "combined_metrics": combined_metrics.to_dict(),
        "objects": objects_report,
        "cavities": all_cavities,
        "dfm_insights": dfm_insights,
        "scad_snippet": scad_snippet,
    }


def generate_scad_reference_from_3mf_inspection(
    src_name: str,
    combined_metrics: MeshMetrics,
    primary_objs: Sequence[dict],
    inlay_objs: Sequence[dict],
    cavities: Sequence[dict],
) -> str:
    """Generate a parametric OpenSCAD snippet encoding dimensions, bore tolerances, and flush inlays extracted from a 3MF."""
    sx, sy, sz = (
        primary_objs[0]["size_mm"]
        if primary_objs
        else list(combined_metrics.size_mm)
    )
    inlay_h = round(inlay_objs[0]["size_mm"][2], 2) if inlay_objs else 0.60
    floor_h = round(cavities[0]["floor_septum_mm"], 2) if cavities else 2.40
    bore_d = round(cavities[0]["diameter_mm"], 2) if (cavities and cavities[0].get("diameter_mm")) else 14.80
    pitch = round(cavities[0]["pitch_mm"], 2) if (cavities and cavities[0].get("pitch_mm")) else round(bore_d + 2.2, 2)

    lines = [
        "// ============================================================================",
        f"// OpenSCAD Parametric Reference Extracted from {src_name}",
        f"// Overall Envelope: {sx:.2f} x {sy:.2f} x {sz:.2f} mm | Objects: {1 + len(inlay_objs)} | Flush Inlay: {inlay_h:.2f} mm",
        "// ============================================================================",
        "include <../../lib/fdm_std.scad>",
        "include <../../lib/startrek_lcars.scad>",
        "",
        "/* [Reference Dimensions Extracted from 3MF] */",
        "// Overall outer width X in mm",
        f"body_w = {sx:.2f}; // [{max(20.0, round(sx * 0.6, 1))}:0.5:{round(sx * 1.4, 1)}]",
        "// Overall outer depth Y in mm",
        f"body_d = {sy:.2f}; // [{max(20.0, round(sy * 0.6, 1))}:0.5:{round(sy * 1.4, 1)}]",
        "// Overall height Z in mm",
        f"body_h = {sz:.2f}; // [{max(8.0, round(sz * 0.6, 1))}:0.5:{round(sz * 1.4, 1)}]",
        f"// Solid floor thickness below sockets in mm (3MF measured: {floor_h:.2f} mm)",
        f"floor_t = {max(2.4, floor_h):.2f}; // [1.6:0.2:6.0]",
        f"// Calibrated cell/socket bore diameter in mm (3MF measured: {bore_d:.2f} mm)",
        f"socket_bore_d = {bore_d:.2f}; // [{max(4.0, round(bore_d - 4.0, 1))}:0.1:{round(bore_d + 6.0, 1)}]",
        f"// Center-to-center socket pitch in mm (3MF measured: {pitch:.2f} mm)",
        f"socket_pitch = {pitch:.2f}; // [{max(6.0, round(pitch - 4.0, 1))}:0.2:{round(pitch + 8.0, 1)}]",
        "// Multi-color flush text/symbol inlay thickness in mm (3 layers @ 0.20 mm = 0.60 mm)",
        f"inlay_t = {inlay_h:.2f}; // [0.40:0.20:1.20]",
        "",
        "/* [Structural Lightweighting] */",
        'core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]',
    ]
    return "\n".join(lines)

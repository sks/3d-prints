#!/usr/bin/env python3
"""Pure-Python binary/ASCII STL parser, 2-manifold topology analyzer, keyhole/septum verifier, and DFM evaluator."""

from __future__ import annotations

import collections
import math
import struct
from pathlib import Path
from typing import Sequence

from .models import MeshMetrics, Triangle, Vertex


def parse_stl(stl_path: Path) -> list[Triangle]:
    """Parse binary or ASCII STL file into rounded 3D triangles."""
    data = stl_path.read_bytes()
    if len(data) >= 84 and not data[:5].lower().startswith(b"solid"):
        count = struct.unpack("<I", data[80:84])[0]
        if 84 + count * 50 == len(data):
            return _parse_binary_stl(data, count)

    if len(data) >= 84:
        count = struct.unpack("<I", data[80:84])[0]
        if count > 0 and 84 + count * 50 == len(data) and b"facet normal" not in data[:512]:
            return _parse_binary_stl(data, count)

    tris: list[Triangle] = []
    cur: list[Vertex] = []
    for line in data.decode("utf-8", errors="ignore").splitlines():
        s = line.strip()
        if s.startswith("vertex "):
            parts = s.split()
            if len(parts) >= 4:
                cur.append((round(float(parts[1]), 4), round(float(parts[2]), 4), round(float(parts[3]), 4)))
                if len(cur) == 3:
                    tris.append((cur[0], cur[1], cur[2]))
                    cur = []
    return tris


def _parse_binary_stl(data: bytes, count: int) -> list[Triangle]:
    tris: list[Triangle] = []
    offset = 84
    for _ in range(count):
        vals = struct.unpack("<12fH", data[offset : offset + 50])
        v1 = (round(vals[3], 4), round(vals[4], 4), round(vals[5], 4))
        v2 = (round(vals[6], 4), round(vals[7], 4), round(vals[8], 4))
        v3 = (round(vals[9], 4), round(vals[10], 4), round(vals[11], 4))
        tris.append((v1, v2, v3))
        offset += 50
    return tris


def _point_in_tri_2d(px: float, py: float, v1: Vertex, v2: Vertex, v3: Vertex) -> bool:
    d1 = (px - v2[0]) * (v1[1] - v2[1]) - (v1[0] - v2[0]) * (py - v2[1])
    d2 = (px - v3[0]) * (v2[1] - v3[1]) - (v2[0] - v3[0]) * (py - v3[1])
    d3 = (px - v1[0]) * (v3[1] - v1[1]) - (v3[0] - v1[0]) * (py - v1[1])
    has_neg = (d1 < -1e-6) or (d2 < -1e-6) or (d3 < -1e-6)
    has_pos = (d1 > 1e-6) or (d2 > 1e-6) or (d3 > 1e-6)
    return not (has_neg and has_pos)


def analyze_mesh(tris: Sequence[Triangle], overhang_deg: float = 50.0) -> MeshMetrics:
    """Compute topology (shells, watertightness) and DFM metrics (volume, bed area, overhangs, septum thickness)."""
    if not tris:
        return MeshMetrics()

    parent: dict[Vertex, Vertex] = {}

    def find(x: Vertex) -> Vertex:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: Vertex, b: Vertex) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    undirected_edges: collections.Counter[tuple[Vertex, Vertex]] = collections.Counter()
    directed_edges: collections.Counter[tuple[Vertex, Vertex]] = collections.Counter()

    all_zs = [v[2] for t in tris for v in t]
    xs = [v[0] for t in tris for v in t]
    ys = [v[1] for t in tris for v in t]
    min_z, max_z = min(all_zs), max(all_zs)
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)

    nz_thresh = -math.sin(math.radians(90.0 - overhang_deg))
    total_area = 0.0
    bed_area = 0.0
    steep_overhang_area = 0.0
    signed_vol6 = 0.0
    degenerate_tris = 0
    cavity_caps: list[tuple[float, float, float]] = []
    upward_tris: list[Triangle] = []

    for v1, v2, v3 in tris:
        for v in (v1, v2, v3):
            parent.setdefault(v, v)

        if v1 == v2 or v2 == v3 or v3 == v1:
            degenerate_tris += 1
            continue

        union(v1, v2)
        union(v2, v3)

        for a, b in ((v1, v2), (v2, v3), (v3, v1)):
            undirected_edges[(a, b) if a < b else (b, a)] += 1
            directed_edges[(a, b)] += 1

        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            degenerate_tris += 1
            continue

        area = 0.5 * norm
        nz = cz / norm
        total_area += area

        signed_vol6 += (
            v1[0] * (v2[1] * v3[2] - v2[2] * v3[1])
            - v1[1] * (v2[0] * v3[2] - v2[2] * v3[0])
            + v1[2] * (v2[0] * v3[1] - v2[1] * v3[0])
        )

        tri_max_z = max(v1[2], v2[2], v3[2])
        tri_min_z = min(v1[2], v2[2], v3[2])
        if abs(tri_max_z - min_z) < 0.05 and nz < -0.95:
            bed_area += area
        elif tri_min_z > min_z + 0.6 and nz < nz_thresh:
            steep_overhang_area += area

        zc = (v1[2] + v2[2] + v3[2]) / 3.0
        rel_z = zc - min_z
        if nz < -0.95 and area < 2.5 and ((3.50 <= rel_z <= 3.68) or (5.00 <= rel_z <= 5.15)):
            cavity_caps.append(((v1[0] + v2[0] + v3[0]) / 3.0, (v1[1] + v2[1] + v3[1]) / 3.0, zc))
        elif nz > 0.15:
            upward_tris.append((v1, v2, v3))

    min_cavity_roof_mm: float | None = None
    if cavity_caps:
        best_septum = 999.0
        for qx, qy, qz in cavity_caps:
            above_deltas = [
                ((u1[2] + u2[2] + u3[2]) / 3.0) - qz
                for u1, u2, u3 in upward_tris
                if max(u1[2], u2[2], u3[2]) > qz + 0.05
                and ((u1[2] + u2[2] + u3[2]) / 3.0) > qz + 0.05
                and _point_in_tri_2d(qx, qy, u1, u2, u3)
            ]
            if above_deltas:
                best_septum = min(best_septum, min(above_deltas))
        if best_septum < 999.0:
            min_cavity_roof_mm = round(best_septum, 3)

    shells = len({find(v) for v in parent})
    open_edges = sum(1 for c in undirected_edges.values() if c == 1)
    non_manifold_edges = sum(1 for c in undirected_edges.values() if c > 2)
    winding_mismatch = sum(
        1
        for (a, b), c in undirected_edges.items()
        if c == 2 and (directed_edges[(a, b)] != 1 or directed_edges[(b, a)] != 1)
    )
    non_manifold_edges += winding_mismatch

    vol_mm3 = signed_vol6 / 6.0
    is_watertight = (
        len(tris) > 0
        and open_edges == 0
        and non_manifold_edges == 0
        and vol_mm3 > 0.0
    )

    return MeshMetrics(
        tris=len(tris),
        vertices=len(parent),
        shells=shells,
        open_edges=open_edges,
        non_manifold_edges=non_manifold_edges,
        degenerate_tris=degenerate_tris,
        is_watertight=is_watertight,
        volume_mm3=round(vol_mm3, 2),
        volume_cm3=round(vol_mm3 / 1000.0, 3),
        total_area_mm2=round(total_area, 1),
        bed_area_mm2=round(bed_area, 1),
        steep_overhang_mm2=round(steep_overhang_area, 1),
        min_cavity_roof_mm=min_cavity_roof_mm,
        bbox_min=(round(min_x, 3), round(min_y, 3), round(min_z, 3)),
        bbox_max=(round(max_x, 3), round(max_y, 3), round(max_z, 3)),
        size_mm=(round(max_x - min_x, 3), round(max_y - min_y, 3), round(max_z - min_z, 3)),
    )


def split_mesh_shells(tris: Sequence[Triangle]) -> list[list[Triangle]]:
    """Partition a triangle mesh into its connected component shells (largest first)."""
    if not tris:
        return []
    parent: dict[Vertex, Vertex] = {}

    def find(x: Vertex) -> Vertex:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: Vertex, b: Vertex) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for v1, v2, v3 in tris:
        for v in (v1, v2, v3):
            parent.setdefault(v, v)
        union(v1, v2)
        union(v2, v3)

    by_root: dict[Vertex, list[Triangle]] = collections.defaultdict(list)
    for t in tris:
        by_root[find(t[0])].append(t)
    return sorted(by_root.values(), key=len, reverse=True)


def verify_keyhole_lip_mesh(tris: Sequence[Triangle]) -> tuple[bool, float, float, str]:
    """Verify 3D keyhole retaining-lip shelves at z=1.3..1.7 mm have an intact Z=0 bed floor underneath."""
    if not tris:
        return False, 0.0, 0.0, "Empty keyhole mesh"

    min_z = min(v[2] for t in tris for v in t)
    lip_top_tris: list[tuple[Vertex, Vertex, Vertex, float, float]] = []
    bed_tris: list[Triangle] = []
    down_tris: list[tuple[Vertex, Vertex, Vertex, float]] = []

    for v1, v2, v3 in tris:
        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            continue
        nz = cz / norm
        area = 0.5 * norm
        zc = (v1[2] + v2[2] + v3[2]) / 3.0 - min_z
        if nz > 0.95 and 1.30 <= zc <= 1.75:
            lip_top_tris.append((v1, v2, v3, area, zc))
        elif nz < -0.95 and zc <= 0.05:
            bed_tris.append((v1, v2, v3))
        elif nz < -0.55 and 1.0 <= zc <= 9.5:
            down_tris.append((v1, v2, v3, zc))

    valid_lip_area = 0.0
    eroded_lip_area = 0.0
    for v1, v2, v3, area, zc in lip_top_tris:
        qx = (v1[0] + v2[0] + v3[0]) / 3.0
        qy = (v1[1] + v2[1] + v3[1]) / 3.0
        has_roof = any(
            dz > zc + 1.5 and _point_in_tri_2d(qx, qy, d1, d2, d3)
            for d1, d2, d3, dz in down_tris
        )
        if not has_roof:
            continue
        has_bed = any(_point_in_tri_2d(qx, qy, b1, b2, b3) for b1, b2, b3 in bed_tris)
        if has_bed:
            valid_lip_area += area
        else:
            eroded_lip_area += area

    valid_lip_area = round(valid_lip_area, 2)
    eroded_lip_area = round(eroded_lip_area, 2)
    if valid_lip_area < 12.0:
        return (
            False,
            valid_lip_area,
            eroded_lip_area,
            f"Keyhole retaining lip missing or erased by overlapping underside cutout "
            f"(valid_lip_area={valid_lip_area:.1f} mm^2 < 12.0 mm^2)",
        )
    if eroded_lip_area > 0.5:
        return (
            False,
            valid_lip_area,
            eroded_lip_area,
            f"Keyhole retaining lip partially undercut at Z=0 by overlapping Command-strip/WLED recess or flange edge "
            f"(eroded_lip_area={eroded_lip_area:.1f} mm^2)",
        )
    return True, valid_lip_area, eroded_lip_area, f"keyhole lip intact ({valid_lip_area:.1f} mm^2)"


def evaluate_dfm(
    metrics: MeshMetrics,
    bed_xyz: tuple[float, float, float],
    z_tol: float = 0.05,
    min_bed_area: float = 15.0,
    allow_multi_shell: bool = False,
    overhang_deg: float = 50.0,
    min_septum_mm: float = 0.60,
) -> tuple[bool, list[str], str]:
    """Evaluate 3D-printability rules against computed mesh metrics."""
    issues: list[str] = []
    bed_x, bed_y, bed_z = bed_xyz
    sx, sy, sz = metrics.size_mm
    min_z = metrics.bbox_min[2]

    if metrics.tris == 0:
        issues.append("Empty mesh (0 triangles)")
        return False, issues, "N/A"

    if not metrics.is_watertight:
        issues.append(
            f"Non-watertight/non-manifold mesh (open_edges={metrics.open_edges}, "
            f"non_manifold_edges={metrics.non_manifold_edges}, volume={metrics.volume_mm3:.1f} mm^3)"
        )

    if not allow_multi_shell and metrics.shells != 1:
        issues.append(f"Expected 1 connected shell, found {metrics.shells} (floating/detached parts)")

    if abs(min_z) > z_tol:
        issues.append(f"Model does not rest on Z=0 plane (min_z={min_z:+.3f} mm, tolerance=+/-{z_tol} mm)")

    if metrics.bed_area_mm2 < min_bed_area:
        issues.append(
            f"Insufficient first-layer bed contact area ({metrics.bed_area_mm2:.1f} mm^2 < {min_bed_area:.1f} mm^2)"
        )

    if metrics.min_cavity_roof_mm is not None and metrics.min_cavity_roof_mm < min_septum_mm:
        issues.append(
            f"Underside magnet/cavity roof septum too thin ({metrics.min_cavity_roof_mm:.2f} mm < "
            f"{min_septum_mm:.2f} mm; increase base_h or raise top bowl/socket floor Z)"
        )

    fits_xy = (sx <= bed_x and sy <= bed_y) or (sy <= bed_x and sx <= bed_y)
    if not (fits_xy and sz <= bed_z):
        issues.append(
            f"Bounding box {sx:.1f}x{sy:.1f}x{sz:.1f} mm exceeds printer build volume "
            f"{bed_x:.0f}x{bed_y:.0f}x{bed_z:.0f} mm"
        )

    supports_hint = (
        "None needed"
        if metrics.steep_overhang_mm2 < 25.0
        else f"Tree(auto) recommended (~{metrics.steep_overhang_mm2:.0f} mm^2 >{overhang_deg:.0f} deg overhang)"
    )

    return len(issues) == 0, issues, supports_hint

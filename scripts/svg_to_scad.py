#!/usr/bin/env python3
"""Generic 2D-SVG to 3D-Printable OpenSCAD (.scad) Relief Compiler Utility.

Domain-independent utility and CLI tool that converts any 2D SVG vector file
(or multi-SVG set) into a manifold, multi-color 3D-printable OpenSCAD (.scad)
model with sensible, contoured 5-tier Z-axis relief:
  - Tier 0: Contoured die-cut sticker base plate with stepped outer bezel,
            optional rear T-slot keyhole, underside 8x3 mm magnet pockets, and
            45-degree vaulted structural lightweighting
  - Tier 1: Background appendages / outer silhouette elements
  - Tier 2: 3D domed main body cushion + raised cloisonne outline border
  - Tier 3: Mid-relief surface markings, caps, bands, and emblems
  - Tier 4: 3D pillowed foreground pads, eyes, and cheek accents
  - Tier 5: Protruding 3D tapered hero features (noses, beaks, fangs, highlights)

Can be used standalone from the CLI to convert any SVG(s) to OpenSCAD, or
imported as a library by domain generators (such as
scripts/generate_national_animal_faces.py).

Usage:
  # Convert any single SVG into a 3D-printable OpenSCAD model:
  python3 scripts/svg_to_scad.py input.svg -o output.scad --label "MY BADGE"

  # Convert a pair of SVGs into a side-by-side twin plaque:
  python3 scripts/svg_to_scad.py left.svg right.svg -o twin_plaque.scad --label "DUO"
"""

from __future__ import annotations

import argparse
import math
import re
import sys
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

Point = tuple[float, float]


@dataclass
class SvgZProfile:
    """Configuration for sensible 3D Z-axis relief generation from 2D SVG vectors."""

    scale: float = 0.44
    min_relief_mm: float = 1.60
    max_relief_mm: float = 7.60
    dome_main_body: bool = True
    dome_step_mm: float = 0.70
    protrude_hero_features: bool = True
    hero_boost_mm: float = 0.90
    cloisonne_stroke_boost_mm: float = 0.35


@dataclass
class SvgDrawOp:
    """Single 2D/3D drawing operation in SVG Painter's Algorithm order with Z-tier metadata."""

    color_token: str
    scad_2d: str
    is_silhouette: bool
    comment: str
    z_height_mm: float = 2.0
    tier: int = 1


def normalize_svg_color_to_scad_token(hex_str: str | None) -> str | None:
    """Convert an SVG color attribute (#RRGGBB) to a registered st_color(...) argument."""
    if not hex_str:
        return None
    c = hex_str.strip().lower()
    if c in ("none", "transparent", ""):
        return None
    # Map near-black outline to ST_HULL_DARK (so structural core cutter matches base color)
    if c in ("#1e1e24", "#1e293b", "#000000", "black"):
        return "ST_HULL_DARK"
    # Map pure white to ER_DIFFUSER_WHITE
    if c in ("#ffffff", "#f8fafc", "white"):
        return "ER_DIFFUSER_WHITE"
    # Consolidate pastel pink blush (#ff758f) and kawaii pink nose (#ff5c8a) into one pink slot
    if c in ("#ff758f", "#ff5c8a"):
        return '"#ff5c8a"'
    # Consolidate Uganda yellow (#ffcc00 on cute beak vs #fcdc04 on crown/eyes) when close
    if re.fullmatch(r"#[0-9a-f]{6}", c):
        return f'"{c}"'
    return "ST_HULL_DARK"


def transform_pt(pt: Point, cx: float = 100.0, cy: float = 100.0, scale: float = 0.44) -> Point:
    """Transform SVG (x, y) coordinates (top-left origin, +Y down) to OpenSCAD mm (center origin, +Y up)."""
    return (round((pt[0] - cx) * scale, 3), round((cy - pt[1]) * scale, 3))


def dedup_points(pts: Iterable[Point], eps: float = 0.04, closed: bool = False) -> list[Point]:
    """Remove consecutive duplicate points within eps distance."""
    out: list[Point] = []
    for p in pts:
        if not out or math.hypot(p[0] - out[-1][0], p[1] - out[-1][1]) > eps:
            out.append(p)
    if closed and len(out) > 2 and math.hypot(out[0][0] - out[-1][0], out[0][1] - out[-1][1]) <= eps:
        out.pop()
    return out


def sample_cubic_bezier(p0: Point, p1: Point, p2: Point, p3: Point, steps: int = 18) -> list[Point]:
    """Sample a cubic Bezier curve into a polyline."""
    pts: list[Point] = []
    for i in range(steps + 1):
        t = i / steps
        mt = 1.0 - t
        x = (mt**3) * p0[0] + 3 * (mt**2) * t * p1[0] + 3 * mt * (t**2) * p2[0] + (t**3) * p3[0]
        y = (mt**3) * p0[1] + 3 * (mt**2) * t * p1[1] + 3 * mt * (t**2) * p2[1] + (t**3) * p3[1]
        pts.append((x, y))
    return pts


def sample_quad_bezier(p0: Point, p1: Point, p2: Point, steps: int = 14) -> list[Point]:
    """Sample a quadratic Bezier curve into a polyline."""
    pts: list[Point] = []
    for i in range(steps + 1):
        t = i / steps
        mt = 1.0 - t
        x = (mt**2) * p0[0] + 2 * mt * t * p1[0] + (t**2) * p2[0]
        y = (mt**2) * p0[1] + 2 * mt * t * p1[1] + (t**2) * p2[1]
        pts.append((x, y))
    return pts


def sample_svg_arc(
    p0: Point,
    rx: float,
    ry: float,
    x_axis_rot_deg: float,
    large_arc_flag: int,
    sweep_flag: int,
    p1: Point,
    steps: int = 20,
) -> list[Point]:
    """W3C SVG 1.1 Appendix F.6.5 endpoint-to-center elliptical arc sampler."""
    if math.hypot(p1[0] - p0[0], p1[1] - p0[1]) < 1e-6:
        return [p0]
    rx = abs(rx)
    ry = abs(ry)
    if rx < 1e-6 or ry < 1e-6:
        return [p0, p1]

    phi = math.radians(x_axis_rot_deg % 360.0)
    cos_phi = math.cos(phi)
    sin_phi = math.sin(phi)

    dx2 = (p0[0] - p1[0]) / 2.0
    dy2 = (p0[1] - p1[1]) / 2.0
    x1p = cos_phi * dx2 + sin_phi * dy2
    y1p = -sin_phi * dx2 + cos_phi * dy2

    # Ensure radii are large enough
    lam = (x1p**2) / (rx**2) + (y1p**2) / (ry**2)
    if lam > 1.0:
        s = math.sqrt(lam)
        rx *= s
        ry *= s

    num = max(0.0, (rx**2) * (ry**2) - (rx**2) * (y1p**2) - (ry**2) * (x1p**2))
    den = (rx**2) * (y1p**2) + (ry**2) * (x1p**2)
    coef = math.sqrt(num / den) if den > 1e-9 else 0.0
    if large_arc_flag == sweep_flag:
        coef = -coef

    cxp = coef * (rx * y1p / ry)
    cyp = coef * (-ry * x1p / rx)

    cx = cos_phi * cxp - sin_phi * cyp + (p0[0] + p1[0]) / 2.0
    cy = sin_phi * cxp + cos_phi * cyp + (p0[1] + p1[1]) / 2.0

    def vec_angle(ux: float, uy: float, vx: float, vy: float) -> float:
        dot = ux * vx + uy * vy
        mag = math.hypot(ux, uy) * math.hypot(vx, vy)
        ang = math.acos(max(-1.0, min(1.0, dot / mag))) if mag > 1e-9 else 0.0
        return -ang if (ux * vy - uy * vx) < 0 else ang

    ux = (x1p - cxp) / rx
    uy = (y1p - cyp) / ry
    vx = (-x1p - cxp) / rx
    vy = (-y1p - cyp) / ry

    theta1 = vec_angle(1.0, 0.0, ux, uy)
    dtheta = vec_angle(ux, uy, vx, vy)
    if sweep_flag == 0 and dtheta > 0:
        dtheta -= 2.0 * math.pi
    elif sweep_flag == 1 and dtheta < 0:
        dtheta += 2.0 * math.pi

    pts: list[Point] = []
    for i in range(steps + 1):
        t = theta1 + dtheta * (i / steps)
        ct = math.cos(t)
        st = math.sin(t)
        x = cos_phi * (rx * ct) - sin_phi * (ry * st) + cx
        y = sin_phi * (rx * ct) + cos_phi * (ry * st) + cy
        pts.append((x, y))
    return pts


def parse_svg_path_d(d: str) -> tuple[list[Point], list[list[Point]], bool]:
    """Parse an SVG <path d="..."> attribute into (full_points, smooth_subcurves, is_closed)."""
    tokens = re.findall(r"[MmLlHhVvCcQqAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?", d)
    idx = 0
    cmd = ""
    cur: Point = (0.0, 0.0)
    start_pt: Point = (0.0, 0.0)
    full_pts: list[Point] = []
    subcurves: list[list[Point]] = []
    is_closed = False

    def next_float() -> float:
        nonlocal idx
        val = float(tokens[idx])
        idx += 1
        return val

    while idx < len(tokens):
        tok = tokens[idx]
        if re.fullmatch(r"[MmLlHhVvCcQqAaZz]", tok):
            cmd = tok
            idx += 1
            if cmd in ("Z", "z"):
                is_closed = True
                if math.hypot(cur[0] - start_pt[0], cur[1] - start_pt[1]) > 1e-3:
                    subcurves.append([cur, start_pt])
                    full_pts.append(start_pt)
                cur = start_pt
                continue

        if cmd == "M":
            x, y = next_float(), next_float()
            cur = (x, y)
            start_pt = cur
            full_pts.append(cur)
            cmd = "L"
        elif cmd == "m":
            dx, dy = next_float(), next_float()
            cur = (cur[0] + dx, cur[1] + dy)
            start_pt = cur
            full_pts.append(cur)
            cmd = "l"
        elif cmd == "L":
            x, y = next_float(), next_float()
            nxt = (x, y)
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "l":
            dx, dy = next_float(), next_float()
            nxt = (cur[0] + dx, cur[1] + dy)
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "H":
            x = next_float()
            nxt = (x, cur[1])
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "h":
            dx = next_float()
            nxt = (cur[0] + dx, cur[1])
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "V":
            y = next_float()
            nxt = (cur[0], y)
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "v":
            dy = next_float()
            nxt = (cur[0], cur[1] + dy)
            subcurves.append([cur, nxt])
            full_pts.append(nxt)
            cur = nxt
        elif cmd == "C":
            p1 = (next_float(), next_float())
            p2 = (next_float(), next_float())
            p3 = (next_float(), next_float())
            seg = sample_cubic_bezier(cur, p1, p2, p3)
            subcurves.append(seg)
            full_pts.extend(seg[1:])
            cur = p3
        elif cmd == "c":
            p1 = (cur[0] + next_float(), cur[1] + next_float())
            p2 = (cur[0] + next_float(), cur[1] + next_float())
            p3 = (cur[0] + next_float(), cur[1] + next_float())
            seg = sample_cubic_bezier(cur, p1, p2, p3)
            subcurves.append(seg)
            full_pts.extend(seg[1:])
            cur = p3
        elif cmd == "Q":
            p1 = (next_float(), next_float())
            p2 = (next_float(), next_float())
            seg = sample_quad_bezier(cur, p1, p2)
            subcurves.append(seg)
            full_pts.extend(seg[1:])
            cur = p2
        elif cmd == "q":
            p1 = (cur[0] + next_float(), cur[1] + next_float())
            p2 = (cur[0] + next_float(), cur[1] + next_float())
            seg = sample_quad_bezier(cur, p1, p2)
            subcurves.append(seg)
            full_pts.extend(seg[1:])
            cur = p2
        elif cmd in ("A", "a"):
            rx = next_float()
            ry = next_float()
            x_rot = next_float()
            large_arc = int(round(next_float()))
            sweep = int(round(next_float()))
            x, y = next_float(), next_float()
            p1 = (x, y) if cmd == "A" else (cur[0] + x, cur[1] + y)
            seg = sample_svg_arc(cur, rx, ry, x_rot, large_arc, sweep, p1)
            subcurves.append(seg)
            full_pts.extend(seg[1:])
            cur = p1
        else:
            idx += 1

    return full_pts, subcurves, is_closed


def polyline_to_ribbon_polygon_pts(pts: list[Point], half_w: float, cap_steps: int = 8) -> list[Point]:
    """Compute a closed 2D round-capped offset ribbon polygon around a smooth open polyline in OpenSCAD coords."""
    clean = dedup_points(pts, eps=0.02, closed=False)
    if len(clean) < 2:
        return []
    n = len(clean)
    normals: list[Point] = []
    tangents: list[Point] = []
    for i in range(n):
        if i == 0:
            dx = clean[1][0] - clean[0][0]
            dy = clean[1][1] - clean[0][1]
        elif i == n - 1:
            dx = clean[-1][0] - clean[-2][0]
            dy = clean[-1][1] - clean[-2][1]
        else:
            dx1 = clean[i][0] - clean[i - 1][0]
            dy1 = clean[i][1] - clean[i - 1][1]
            m1 = max(1e-6, math.hypot(dx1, dy1))
            dx2 = clean[i + 1][0] - clean[i][0]
            dy2 = clean[i + 1][1] - clean[i][1]
            m2 = max(1e-6, math.hypot(dx2, dy2))
            dx = dx1 / m1 + dx2 / m2
            dy = dy1 / m1 + dy2 / m2
        mag = max(1e-6, math.hypot(dx, dy))
        tx, ty = dx / mag, dy / mag
        tangents.append((tx, ty))
        normals.append((-ty, tx))

    left_side: list[Point] = [
        (round(clean[i][0] + half_w * normals[i][0], 3), round(clean[i][1] + half_w * normals[i][1], 3))
        for i in range(n)
    ]
    right_side: list[Point] = [
        (round(clean[i][0] - half_w * normals[i][0], 3), round(clean[i][1] - half_w * normals[i][1], 3))
        for i in range(n - 1, -1, -1)
    ]

    # End semicircular cap around clean[-1] from +normal[-1] through +tangent[-1] to -normal[-1]
    end_cap: list[Point] = []
    base_ang_end = math.atan2(normals[-1][1], normals[-1][0])
    for k in range(1, cap_steps):
        ang = base_ang_end - math.pi * (k / cap_steps)
        end_cap.append(
            (
                round(clean[-1][0] + half_w * math.cos(ang), 3),
                round(clean[-1][1] + half_w * math.sin(ang), 3),
            )
        )

    # Start semicircular cap around clean[0] from -normal[0] through -tangent[0] to +normal[0]
    start_cap: list[Point] = []
    base_ang_start = math.atan2(-normals[0][1], -normals[0][0])
    for k in range(1, cap_steps):
        ang = base_ang_start - math.pi * (k / cap_steps)
        start_cap.append(
            (
                round(clean[0][0] + half_w * math.cos(ang), 3),
                round(clean[0][1] + half_w * math.sin(ang), 3),
            )
        )

    return dedup_points(left_side + end_cap + right_side + start_cap, eps=0.02, closed=True)


def format_pts_scad(pts: list[Point]) -> str:
    """Format a list of 2D points as an OpenSCAD point array string."""
    return "[" + ", ".join(f"[{p[0]:.3f}, {p[1]:.3f}]" for p in pts) + "]"


def polygon_area_and_perimeter(pts: list[Point]) -> tuple[float, float]:
    """Return (unsigned_area, perimeter) of a closed 2D polygon."""
    n = len(pts)
    if n < 3:
        return 0.0, 0.0
    area2 = 0.0
    perim = 0.0
    for i in range(n):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % n]
        area2 += x1 * y2 - x2 * y1
        perim += math.hypot(x2 - x1, y2 - y1)
    return abs(area2) * 0.5, perim


def polygon_thinness_radius(pts: list[Point]) -> float:
    """Estimate the hydraulic inradius 2*Area/Perimeter of a polygon to detect thin acute spikes."""
    area, perim = polygon_area_and_perimeter(pts)
    if perim < 1e-6:
        return 0.0
    return (2.0 * area) / perim


def assign_sculpted_z_heights(raw_ops: list[dict], profile: SvgZProfile) -> list[SvgDrawOp]:
    """Assign sensible 5-tier 3D Z-axis relief heights, 3D dome cushions, and hero protrusions."""
    if not raw_ops:
        return []

    # Identify the primary body shape (largest area fill shape)
    max_area = 0.0
    main_idx = 0
    for idx, item in enumerate(raw_ops):
        if item.get("kind") == "fill" and item.get("area", 0.0) > max_area:
            max_area = item["area"]
            main_idx = idx

    total_n = len(raw_ops)
    tier_ops: list[SvgDrawOp] = []
    z_cursor = profile.min_relief_mm

    for idx, item in enumerate(raw_ops):
        kind = item["kind"]
        color_tok = item["color"]
        scad_2d = item["scad_2d"]
        is_sil = item["is_sil"]
        comment = item["comment"]
        area = item.get("area", 0.0)
        span = item.get("span", 0.0)
        inner_poly = item.get("inner_poly")

        if idx < main_idx:
            # Tier 1: Background appendages (ears, outer mane, crown plumes)
            tier = 1
            frac = idx / max(1, main_idx)
            target_z = profile.min_relief_mm + frac * 0.80
        elif idx == main_idx or (area >= max_area * 0.55 and idx <= main_idx + 2):
            # Tier 2: Main body / cranium
            tier = 2
            target_z = max(z_cursor + 0.45, profile.min_relief_mm + 1.50)
        else:
            post_frac = (idx - main_idx) / max(1, total_n - 1 - main_idx)
            if post_frac <= 0.36:
                # Tier 3: Forehead caps, cheek masks, flag stripes, stars
                tier = 3
                target_z = profile.min_relief_mm + 2.60 + (post_frac / 0.36) * 0.90
            elif post_frac <= 0.72:
                # Tier 4: Pillowed muzzle pads, eye sockets, mouths, cheek blush
                tier = 4
                target_z = profile.min_relief_mm + 3.70 + ((post_frac - 0.36) / 0.36) * 1.15
            else:
                # Tier 5: Hero protruding features (noses, beaks, fangs, eyebrows, catchlights)
                tier = 5
                target_z = profile.min_relief_mm + 5.00 + ((post_frac - 0.72) / 0.28) * (
                    profile.max_relief_mm - (profile.min_relief_mm + 5.00)
                )

        if kind == "cloisonne_stroke":
            z_val = round(max(z_cursor + 0.18, target_z + profile.cloisonne_stroke_boost_mm), 3)
        else:
            z_val = round(max(z_cursor + 0.14, target_z), 3)
        z_cursor = z_val

        tier_ops.append(
            SvgDrawOp(
                color_token=color_tok,
                scad_2d=scad_2d,
                is_silhouette=is_sil,
                comment=f"[Tier {tier}] {comment}",
                z_height_mm=z_val,
                tier=tier,
            )
        )

        # Add 3D Domed Cushion inner step on Tier 2 main body shapes
        if tier == 2 and kind == "fill" and profile.dome_main_body and inner_poly and span >= 26.0:
            z_dome1 = round(z_cursor + profile.dome_step_mm * 0.55, 3)
            z_cursor = z_dome1
            tier_ops.append(
                SvgDrawOp(
                    color_token=color_tok,
                    scad_2d=f"offset(r = -2.200, $fn = 24) {inner_poly};",
                    is_silhouette=False,
                    comment="[Tier 2 Dome Cushion] 3D contoured inner cranium dome",
                    z_height_mm=z_dome1,
                    tier=2,
                )
            )

        # Add 3D Pillowed Cushion on Tier 4 muzzle puffs / eye irises
        if tier == 4 and kind == "fill" and inner_poly and 8.5 <= span <= 32.0:
            z_pillow = round(z_cursor + 0.32, 3)
            z_cursor = z_pillow
            tier_ops.append(
                SvgDrawOp(
                    color_token=color_tok,
                    scad_2d=f"offset(r = -1.100, $fn = 20) {inner_poly};",
                    is_silhouette=False,
                    comment="[Tier 4 Pillow] 3D rounded feature cushion",
                    z_height_mm=z_pillow,
                    tier=4,
                )
            )

        # Add Protruding 3D Tapered Ridge on Tier 5 hero beaks & noses
        if (
            tier == 5
            and kind == "fill"
            and profile.protrude_hero_features
            and inner_poly
            and 5.5 <= span <= 24.0
        ):
            z_hero = round(z_cursor + profile.hero_boost_mm * 0.55, 3)
            z_cursor = z_hero
            tier_ops.append(
                SvgDrawOp(
                    color_token=color_tok,
                    scad_2d=f"offset(r = -0.850, $fn = 20) {inner_poly};",
                    is_silhouette=False,
                    comment="[Tier 5 Hero Peak] 3D protruding nose/beak ridge",
                    z_height_mm=z_hero,
                    tier=5,
                )
            )

    return tier_ops


def parse_svg_file(
    svg_path: Path,
    scale: float = 0.44,
    profile: SvgZProfile | None = None,
) -> list[SvgDrawOp]:
    """Parse an SVG file into an ordered list of SvgDrawOp operations with sensible 3D Z-axis heights."""
    z_prof = profile or SvgZProfile(scale=scale)
    eff_scale = z_prof.scale
    tree = ET.parse(svg_path)
    root = tree.getroot()

    vb = root.attrib.get("viewBox", "0 0 200 200").strip().split()
    if len(vb) == 4:
        cx = float(vb[0]) + float(vb[2]) * 0.5
        cy = float(vb[1]) + float(vb[3]) * 0.5
    else:
        cx, cy = 100.0, 100.0

    raw_ops: list[dict] = []

    def walk_node(node: ET.Element, inherited: dict[str, str]) -> None:
        attrs = dict(inherited)
        for k in ("fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin", "opacity"):
            if k in node.attrib:
                attrs[k] = node.attrib[k]

        tag = node.tag.split("}")[-1]

        if tag in ("svg", "g"):
            for child in node:
                walk_node(child, attrs)
            return

        fill_raw = node.attrib.get("fill", attrs.get("fill"))
        stroke_raw = node.attrib.get("stroke", attrs.get("stroke"))
        sw_raw = node.attrib.get("stroke-width", attrs.get("stroke-width", "0"))
        try:
            sw = float(sw_raw) * eff_scale
        except ValueError:
            sw = 0.0

        fill_tok = normalize_svg_color_to_scad_token(fill_raw)
        stroke_tok = normalize_svg_color_to_scad_token(stroke_raw) if sw > 0.02 else None

        if tag == "circle":
            c_pt = transform_pt((float(node.attrib.get("cx", "0")), float(node.attrib.get("cy", "0"))), cx, cy, eff_scale)
            r_mm = round(float(node.attrib.get("r", "0")) * eff_scale, 3)
            if r_mm <= 0.02:
                return
            is_sil = r_mm >= 5.0
            area = math.pi * (r_mm**2)
            span = 2.0 * r_mm
            base_circle = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) circle(r = {r_mm:.3f}, $fn = 48)"
            if fill_tok:
                raw_ops.append(
                    {
                        "kind": "fill",
                        "color": fill_tok,
                        "scad_2d": f"{base_circle};",
                        "inner_poly": base_circle,
                        "is_sil": is_sil,
                        "area": area,
                        "span": span,
                        "comment": f"circle fill r={r_mm:.2f}",
                    }
                )
            if stroke_tok:
                r_out = round(r_mm + sw * 0.5, 3)
                r_in = round(max(0.10, r_mm - sw * 0.45), 3)
                scad_stroke = (
                    f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) "
                    f"difference() {{ circle(r = {r_out:.3f}, $fn = 48); circle(r = {r_in:.3f}, $fn = 48); }}"
                )
                raw_ops.append(
                    {
                        "kind": "cloisonne_stroke",
                        "color": stroke_tok,
                        "scad_2d": scad_stroke,
                        "inner_poly": None,
                        "is_sil": is_sil,
                        "area": 0.0,
                        "span": span,
                        "comment": f"circle cloisonne rim r={r_mm:.2f}",
                    }
                )

        elif tag == "ellipse":
            ec_svg = (float(node.attrib.get("cx", "0")), float(node.attrib.get("cy", "0")))
            rx_svg = float(node.attrib.get("rx", "0"))
            ry_svg = float(node.attrib.get("ry", "0"))
            pts = [
                transform_pt(
                    (
                        ec_svg[0] + rx_svg * math.cos(2.0 * math.pi * i / 40),
                        ec_svg[1] + ry_svg * math.sin(2.0 * math.pi * i / 40),
                    ),
                    cx,
                    cy,
                    eff_scale,
                )
                for i in range(40)
            ]
            pts = dedup_points(pts, closed=True)
            if len(pts) < 3:
                return
            poly_str = f"polygon(points = {format_pts_scad(pts)})"
            span = 2.0 * max(rx_svg, ry_svg) * eff_scale
            area = math.pi * (rx_svg * eff_scale) * (ry_svg * eff_scale)
            is_sil = span >= 20.0
            if fill_tok:
                raw_ops.append(
                    {
                        "kind": "fill",
                        "color": fill_tok,
                        "scad_2d": f"offset(r = 0.04, $fn = 16) {poly_str};",
                        "inner_poly": poly_str,
                        "is_sil": is_sil,
                        "area": area,
                        "span": span,
                        "comment": "ellipse fill",
                    }
                )
            if stroke_tok:
                hw = round(sw * 0.5, 3)
                r_in = round(hw * 0.45, 3)
                scad_stroke = (
                    f"difference() {{ offset(r = {hw:.3f}, $fn = 24) {poly_str}; "
                    f"offset(r = -{r_in:.3f}, $fn = 24) {poly_str}; }}"
                )
                raw_ops.append(
                    {
                        "kind": "cloisonne_stroke",
                        "color": stroke_tok,
                        "scad_2d": scad_stroke,
                        "inner_poly": None,
                        "is_sil": is_sil,
                        "area": 0.0,
                        "span": span,
                        "comment": "ellipse cloisonne stroke",
                    }
                )

        elif tag == "rect":
            x_svg = float(node.attrib.get("x", "0"))
            y_svg = float(node.attrib.get("y", "0"))
            w_svg = float(node.attrib.get("width", "0"))
            h_svg = float(node.attrib.get("height", "0"))
            rx_svg = float(node.attrib.get("rx", node.attrib.get("ry", "0")))
            c_pt = transform_pt((x_svg + w_svg * 0.5, y_svg + h_svg * 0.5), cx, cy, eff_scale)
            w_mm = round(w_svg * eff_scale, 3)
            h_mm = round(h_svg * eff_scale, 3)
            rx_mm = round(min(rx_svg * eff_scale, min(w_mm, h_mm) * 0.48), 3)
            span = max(w_mm, h_mm)
            if rx_mm > 0.05:
                base_2d = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) st_rounded_rect_2d({w_mm:.3f}, {h_mm:.3f}, {rx_mm:.3f})"
            else:
                base_2d = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) square([{w_mm:.3f}, {h_mm:.3f}], center = true)"
            if fill_tok:
                raw_ops.append(
                    {
                        "kind": "fill",
                        "color": fill_tok,
                        "scad_2d": f"{base_2d};",
                        "inner_poly": base_2d,
                        "is_sil": False,
                        "area": w_mm * h_mm * 0.4,
                        "span": span,
                        "comment": "rect fill",
                    }
                )
            if stroke_tok:
                hw = round(sw * 0.5, 3)
                r_in = round(hw * 0.45, 3)
                scad_stroke = (
                    f"difference() {{ offset(r = {hw:.3f}, $fn = 24) {base_2d}; "
                    f"offset(r = -{r_in:.3f}, $fn = 24) {base_2d}; }}"
                )
                raw_ops.append(
                    {
                        "kind": "cloisonne_stroke",
                        "color": stroke_tok,
                        "scad_2d": scad_stroke,
                        "inner_poly": None,
                        "is_sil": False,
                        "area": 0.0,
                        "span": span,
                        "comment": "rect cloisonne stroke",
                    }
                )

        elif tag == "polygon":
            raw_nums = [float(v) for v in re.findall(r"[-+]?(?:\d+\.?\d*|\.\d+)", node.attrib.get("points", ""))]
            svg_pts = [(raw_nums[i], raw_nums[i + 1]) for i in range(0, len(raw_nums) - 1, 2)]
            pts = dedup_points([transform_pt(p, cx, cy, eff_scale) for p in svg_pts], closed=True)
            if len(pts) < 3:
                return
            poly_str = f"polygon(points = {format_pts_scad(pts)})"
            xs = [p[0] for p in pts]
            ys = [p[1] for p in pts]
            span = max(max(xs) - min(xs), max(ys) - min(ys))
            area, _ = polygon_area_and_perimeter(pts)
            r_thin = polygon_thinness_radius(pts)
            is_sil = span >= 14.0
            hw = round(sw * 0.5, 3)
            if fill_tok and stroke_tok and r_thin <= 2.3 * hw:
                # Thin acute triangle: solid stroke pedestal first, then fill on top
                raw_ops.append(
                    {
                        "kind": "stroke_pedestal",
                        "color": stroke_tok,
                        "scad_2d": f"offset(r = {hw:.3f}, $fn = 24) {poly_str};",
                        "inner_poly": None,
                        "is_sil": is_sil,
                        "area": 0.0,
                        "span": span,
                        "comment": "thin polygon stroke pedestal",
                    }
                )
                raw_ops.append(
                    {
                        "kind": "fill",
                        "color": fill_tok,
                        "scad_2d": f"offset(r = 0.04, $fn = 16) {poly_str};",
                        "inner_poly": poly_str,
                        "is_sil": is_sil,
                        "area": area,
                        "span": span,
                        "comment": "polygon fill",
                    }
                )
            else:
                if fill_tok:
                    raw_ops.append(
                        {
                            "kind": "fill",
                            "color": fill_tok,
                            "scad_2d": f"offset(r = 0.04, $fn = 16) {poly_str};",
                            "inner_poly": poly_str,
                            "is_sil": is_sil,
                            "area": area,
                            "span": span,
                            "comment": "polygon fill",
                        }
                    )
                if stroke_tok:
                    r_in = round(hw * 0.45, 3)
                    scad_stroke = (
                        f"difference() {{ offset(r = {hw:.3f}, $fn = 24) {poly_str}; "
                        f"offset(r = -{r_in:.3f}, $fn = 24) {poly_str}; }}"
                    )
                    raw_ops.append(
                        {
                            "kind": "cloisonne_stroke",
                            "color": stroke_tok,
                            "scad_2d": scad_stroke,
                            "inner_poly": None,
                            "is_sil": is_sil,
                            "area": 0.0,
                            "span": span,
                            "comment": "polygon cloisonne stroke",
                        }
                    )

        elif tag == "line":
            p1 = transform_pt((float(node.attrib.get("x1", "0")), float(node.attrib.get("y1", "0"))), cx, cy, eff_scale)
            p2 = transform_pt((float(node.attrib.get("x2", "0")), float(node.attrib.get("y2", "0"))), cx, cy, eff_scale)
            if stroke_tok:
                hw = max(0.32, round(sw * 0.5, 3))
                rib_pts = polyline_to_ribbon_polygon_pts([p1, p2], hw)
                if len(rib_pts) >= 3:
                    raw_ops.append(
                        {
                            "kind": "open_stroke",
                            "color": stroke_tok,
                            "scad_2d": f"offset(r = 0.03, $fn = 12) polygon(points = {format_pts_scad(rib_pts)});",
                            "inner_poly": None,
                            "is_sil": False,
                            "area": 0.0,
                            "span": math.hypot(p2[0] - p1[0], p2[1] - p1[1]),
                            "comment": "line stroke",
                        }
                    )

        elif tag == "path":
            d_str = node.attrib.get("d", "")
            full_svg_pts, svg_subcurves, is_closed = parse_svg_path_d(d_str)
            pts = dedup_points([transform_pt(p, cx, cy, eff_scale) for p in full_svg_pts], closed=is_closed)
            has_valid_fill = (fill_tok is not None) and (is_closed or len(pts) >= 3) and (fill_raw is not None)
            if has_valid_fill and len(pts) >= 3:
                xs = [p[0] for p in pts]
                ys = [p[1] for p in pts]
                span = max(max(xs) - min(xs), max(ys) - min(ys))
                area, _ = polygon_area_and_perimeter(pts)
                r_thin = polygon_thinness_radius(pts)
                is_sil = span >= 16.0
                poly_str = f"polygon(points = {format_pts_scad(pts)})"
                hw = round(sw * 0.5, 3)
                if stroke_tok and r_thin <= 2.3 * hw:
                    raw_ops.append(
                        {
                            "kind": "stroke_pedestal",
                            "color": stroke_tok,
                            "scad_2d": f"offset(r = {hw:.3f}, $fn = 24) {poly_str};",
                            "inner_poly": None,
                            "is_sil": is_sil,
                            "area": 0.0,
                            "span": span,
                            "comment": "thin path stroke pedestal",
                        }
                    )
                    raw_ops.append(
                        {
                            "kind": "fill",
                            "color": fill_tok,
                            "scad_2d": f"offset(r = 0.04, $fn = 16) {poly_str};",
                            "inner_poly": poly_str,
                            "is_sil": is_sil,
                            "area": area,
                            "span": span,
                            "comment": "path fill",
                        }
                    )
                else:
                    raw_ops.append(
                        {
                            "kind": "fill",
                            "color": fill_tok,
                            "scad_2d": f"offset(r = 0.04, $fn = 16) {poly_str};",
                            "inner_poly": poly_str,
                            "is_sil": is_sil,
                            "area": area,
                            "span": span,
                            "comment": "path fill",
                        }
                    )
                    if stroke_tok:
                        r_in = round(hw * 0.45, 3)
                        scad_stroke = (
                            f"difference() {{ offset(r = {hw:.3f}, $fn = 24) {poly_str}; "
                            f"offset(r = -{r_in:.3f}, $fn = 24) {poly_str}; }}"
                        )
                        raw_ops.append(
                            {
                                "kind": "cloisonne_stroke",
                                "color": stroke_tok,
                                "scad_2d": scad_stroke,
                                "inner_poly": None,
                                "is_sil": is_sil,
                                "area": 0.0,
                                "span": span,
                                "comment": "closed path cloisonne stroke",
                            }
                        )
            elif stroke_tok:
                hw = max(0.35, round(sw * 0.5, 3))
                ribbon_polys: list[str] = []
                for sub in svg_subcurves:
                    sub_mm = [transform_pt(p, cx, cy, eff_scale) for p in sub]
                    rib_pts = polyline_to_ribbon_polygon_pts(sub_mm, hw)
                    if len(rib_pts) >= 3:
                        ribbon_polys.append(f"offset(r = 0.03, $fn = 12) polygon(points = {format_pts_scad(rib_pts)});")
                if len(ribbon_polys) == 1:
                    raw_ops.append(
                        {
                            "kind": "open_stroke",
                            "color": stroke_tok,
                            "scad_2d": ribbon_polys[0],
                            "inner_poly": None,
                            "is_sil": False,
                            "area": 0.0,
                            "span": 8.0,
                            "comment": "open path stroke",
                        }
                    )
                elif len(ribbon_polys) > 1:
                    joined = "union() { " + " ".join(ribbon_polys) + " }"
                    raw_ops.append(
                        {
                            "kind": "open_stroke",
                            "color": stroke_tok,
                            "scad_2d": joined,
                            "inner_poly": None,
                            "is_sil": False,
                            "area": 0.0,
                            "span": 12.0,
                            "comment": "multi-segment open path stroke",
                        }
                    )

    walk_node(root, {})
    return assign_sculpted_z_heights(raw_ops, z_prof)


def compile_svg_to_scad_modules(
    ops: list[SvgDrawOp],
    module_prefix: str = "svg_art",
    base_z_expr: str = "base_h",
    rim_offset_mm: float = 2.4,
) -> str:
    """Compile parsed SvgDrawOp list into reusable OpenSCAD 2D silhouette & 3D relief modules."""
    sil_lines = [f"        {op.scad_2d}" for op in ops if op.is_silhouette]
    if not sil_lines:
        sil_lines = ["        circle(r = 32.0, $fn = 56);"]

    layer_lines: list[str] = []
    for idx, op in enumerate(ops):
        h_ext = round(0.20 + op.z_height_mm, 3)
        layer_lines.append(
            f"        // SVG Layer {idx + 1:02d} ({op.z_height_mm:.2f} mm proud): {op.comment}\n"
            f"        st_color({op.color_token})\n"
            f"            up({base_z_expr} - 0.2)\n"
            f"                linear_extrude(height = {h_ext:.3f} * z_scale, convexity = 8)\n"
            f"                    {op.scad_2d}"
        )

    return f"""module {module_prefix}_silhouette_2d() {{
    offset(r = {rim_offset_mm:.2f}, $fn = 32)
        union() {{
{chr(10).join(sil_lines)}
        }}
}}

module {module_prefix}_svg_layers_3d(z_scale = 1.0) {{
    union() {{
{chr(10).join(layer_lines)}
    }}
}}"""


def generate_generic_svg_scad(
    svg_paths: list[Path],
    model_id: str = "custom_svg_3d_plaque",
    label_text: str = "",
    base_h: float = 7.2,
    profile: SvgZProfile | None = None,
    core_pattern: str = "honeycomb",
) -> str:
    """Compile 1 or 2 arbitrary SVG files into a complete, standalone, 3D-printable OpenSCAD (.scad) model."""
    z_prof = profile or SvgZProfile()
    is_duo = len(svg_paths) >= 2
    ops_a = parse_svg_file(svg_paths[0], profile=z_prof)
    mods_a = compile_svg_to_scad_modules(ops_a, module_prefix="svg_part_a", base_z_expr="base_h")
    mods_b = ""
    if is_duo:
        ops_b = parse_svg_file(svg_paths[1], profile=z_prof)
        mods_b = compile_svg_to_scad_modules(ops_b, module_prefix="svg_part_b", base_z_expr="base_h")

    cx_a = -42.0 if is_duo else 0.0
    cx_b = 42.0 if is_duo else 0.0

    duo_sil = (
        f"translate([{cx_a:.1f}, 6.0]) svg_part_a_silhouette_2d();\n"
        + (f"        translate([{cx_b:.1f}, 6.0]) svg_part_b_silhouette_2d();" if is_duo else "")
    )
    duo_3d = (
        f"translate([{cx_a:.1f}, 6.0, 0.0]) svg_part_a_svg_layers_3d(relief_scale);\n"
        + (f"                translate([{cx_b:.1f}, 6.0, 0.0]) svg_part_b_svg_layers_3d(relief_scale);" if is_duo else "")
    )

    return f"""// ============================================================================
// {model_id.upper()}: Generic 3D-Printable SVG Relief Plaque
// Generated by scripts/svg_to_scad.py
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [ Plaque Parameters ] */
base_h = {base_h:.1f}; // [4.0:0.2:12.0]
relief_scale = 1.0; // [0.5:0.1:2.0]
core_pattern = "{core_pattern}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
{mods_a}

{mods_b}

module {model_id}_base_2d() {{
    union() {{
        {duo_sil}
    }}
}}

module {model_id}() {{
    difference() {{
        union() {{
            difference() {{
                union() {{
                    st_color(ST_HULL_DARK) {{
                        linear_extrude(height = base_h - 1.4, convexity = 8)
                            offset(r = 1.6, $fn = 24)
                                {model_id}_base_2d();
                        linear_extrude(height = base_h, convexity = 8)
                            {model_id}_base_2d();
                    }}
                    {duo_3d}
                }}
                translate([{cx_a:.1f}, 18.0, 0.0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);
                translate([{cx_a:.1f}, -6.0, 0.0])
                    st_mag_pocket_bottom(8.28, 3.2);
            }}
        }}
        fdm_structural_core_cutter(
            w = {152.0 if is_duo else 76.0:.1f},
            d = 76.0,
            h = 3.2,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[{cx_a:.1f}, 6.0, 26.0, 14.0]]
        );
    }}
}}

{model_id}();
"""


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("svg_files", nargs="*", type=Path, help="One or more input .svg files to compile to OpenSCAD")
    p.add_argument("-o", "--output", type=Path, help="Output .scad file path")
    p.add_argument("--label", default="", help="Optional ribbon banner label")
    p.add_argument("--scale", type=float, default=0.44, help="MM per SVG viewBox unit (default: 0.44)")
    p.add_argument("--base-h", type=float, default=7.2, help="Structural base plate height in mm (default: 7.2)")
    p.add_argument("--max-relief", type=float, default=7.6, help="Maximum Z-relief height above base in mm (default: 7.6)")
    p.add_argument(
        "--animals",
        action="store_true",
        help="Delegate to scripts/generate_national_animal_faces.py to regenerate na01-na05",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    if args.animals or not args.svg_files:
        from generate_national_animal_faces import main as gen_animals_main

        return gen_animals_main([])

    svg_paths = [p.resolve() for p in args.svg_files]
    out_path = (args.output or svg_paths[0].with_suffix(".scad")).resolve()
    prof = SvgZProfile(scale=args.scale, max_relief_mm=args.max_relief)
    scad_code = generate_generic_svg_scad(
        svg_paths,
        model_id=out_path.stem,
        label_text=args.label,
        base_h=args.base_h,
        profile=prof,
    )
    out_path.write_text(scad_code, encoding="utf-8")
    print(f"[GENERATED] {out_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())


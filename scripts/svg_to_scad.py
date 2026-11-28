#!/usr/bin/env python3
"""Compile Cute & Ferocious Kawaii National Animal Face SVG files into multi-color 3D-printable OpenSCAD (.scad) models.

Supports:
  - <circle>, <ellipse>, <rect>, <polygon>, <line>, <path>, and <g> group attribute inheritance
  - Full SVG path commands: M/m, L/l, H/h, V/v, C/c (cubic Bezier), Q/q (quadratic Bezier),
    A/a (W3C F.6.5 elliptical arc), and Z/z
  - Exact SVG Painter's Algorithm order mapped to monotonically stepped 3D Z-relief heights
    anchored into the structural base plate (zero z-fighting, zero floating 3MF islands)
  - Heraldic Country Name Ribbon Banner ("INDIA", "AMERICA", "AUSTRALIA", "ENGLAND", "UGANDA")
    and 4-pointed Kawaii sparkle accents from the reference illustration
  - Interactive flush-seated rotary flag mood pointer medallion (Part B with hidden underside
    st_rotary_ratchet_socket + st_rotary_ratchet_nubs), rear straight-bridged T-slot keyholes,
    underside 8x3 mm neodymium magnet pockets, and 45-deg vaulted structural lightweighting

Usage:
  # Batch-generate all 5 national animal face .scad models from the 10 SVGs:
  python3 scripts/svg_to_scad.py --batch

  # Or generate from Downloads folder directly:
  python3 scripts/svg_to_scad.py --batch --downloads-dir /Users/sabithks/Downloads

  # Or compile a specific Cute + Ferocious SVG pair into an OpenSCAD file:
  python3 scripts/svg_to_scad.py cute.svg ferocious.svg -o out.scad --country INDIA --title "Royal Bengal Tiger"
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
class SvgDrawOp:
    """Single 2D drawing operation (fill or stroke) in SVG Painter's Algorithm order."""

    color_token: str
    scad_2d: str
    is_silhouette: bool
    comment: str


@dataclass
class AnimalModelSpec:
    """Metadata for generating a complete Cute + Ferocious National Animal Face .scad model."""

    model_id: str
    country_label: str
    animal_title: str
    scientific_name: str
    cute_svg: str
    ferocious_svg: str
    downloads_cute_svg: str
    downloads_ferocious_svg: str
    flag_description: str
    dial_primary_color: str
    dial_accent_color: str
    sparkle_color: str
    core_pattern: str = "honeycomb"


BATCH_SPECS: list[AnimalModelSpec] = [
    AnimalModelSpec(
        model_id="na01_india_bengal_tiger_tricolor_face",
        country_label="INDIA",
        animal_title="India Royal Bengal Tiger — Cute & Ferocious Kawaii Tiranga Face Plaque",
        scientific_name="Panthera tigris tigris",
        cute_svg="na01_india_cute.svg",
        ferocious_svg="na01_india_ferocious.svg",
        downloads_cute_svg="gemini-svg.svg",
        downloads_ferocious_svg="gemini-svg (1).svg",
        flag_description=(
            "India's Tiranga flag colors: India Saffron (#ff9933), Pure White (#f8fafc), "
            "India Emerald Green (#138808), Ashoka Chakra Navy (#000080), Kawaii Blush Pink (#ff5c8a), "
            "Predator Eye Gold (#ffcc00), Roaring Crimson (#9b1b30), and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#000080"',
        dial_accent_color='"#ff9933"',
        sparkle_color='"#ff9933"',
        core_pattern="honeycomb",
    ),
    AnimalModelSpec(
        model_id="na02_america_bald_eagle_stars_stripes_face",
        country_label="AMERICA",
        animal_title="America Bald Eagle — Cute & Ferocious Kawaii Stars & Stripes Face Plaque",
        scientific_name="Haliaeetus leucocephalus",
        cute_svg="na02_america_cute.svg",
        ferocious_svg="na02_america_ferocious.svg",
        downloads_cute_svg="gemini-svg (2).svg",
        downloads_ferocious_svg="gemini-svg (3).svg",
        flag_description=(
            "USA Stars & Stripes flag colors: Union Star Navy (#3c3b6e), Old Glory Red (#b22234), "
            "Pure White (#f8fafc), Liberty Golden Beak (#ffcc00), Kawaii Blush Pink (#ff5c8a), "
            "and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#3c3b6e"',
        dial_accent_color='"#b22234"',
        sparkle_color='"#3c3b6e"',
        core_pattern="ortho_rib",
    ),
    AnimalModelSpec(
        model_id="na03_australia_red_kangaroo_southern_cross_face",
        country_label="AUSTRALIA",
        animal_title="Australia Kangaroo — Cute & Ferocious Kawaii Southern Cross Face Plaque",
        scientific_name="Osphranter rufus",
        cute_svg="na03_australia_cute.svg",
        ferocious_svg="na03_australia_ferocious.svg",
        downloads_cute_svg="gemini-svg (4).svg",
        downloads_ferocious_svg="gemini-svg (5).svg",
        flag_description=(
            "Australian Southern Cross flag colors: Southern Cross Royal Navy (#00008b), "
            "Outback Scarlet Red (#ff0000), Pure Starlight White (#f8fafc), Golden Yellow (#ffcc00), "
            "Kawaii Blush Pink (#ff5c8a), and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#00008b"',
        dial_accent_color='"#ffcc00"',
        sparkle_color='"#ff0000"',
        core_pattern="isogrid",
    ),
    AnimalModelSpec(
        model_id="na04_england_royal_lion_st_george_face",
        country_label="ENGLAND",
        animal_title="England Royal Lion — Cute & Ferocious Kawaii St George's Cross Face Plaque",
        scientific_name="Panthera leo",
        cute_svg="na04_england_cute.svg",
        ferocious_svg="na04_england_ferocious.svg",
        downloads_cute_svg="gemini-svg (6).svg",
        downloads_ferocious_svg="gemini-svg (7).svg",
        flag_description=(
            "England St George's Cross & Royal Lion colors: Pure White (#f8fafc), "
            "St George Cross Red (#ce1124), Royal Lion Golden Tan (#f4a261), Warm Cream Muzzle (#fff3e0), "
            "Kawaii Nose Pink (#ff5c8a), Predator Eye Gold (#ffcc00), Royal Burgundy (#800f2f), "
            "and Obsidian Outline (#1e293b)."
        ),
        dial_primary_color='"#ce1124"',
        dial_accent_color='"#f4a261"',
        sparkle_color='"#f4a261"',
        core_pattern="radial_web",
    ),
    AnimalModelSpec(
        model_id="na05_uganda_crowned_crane_flag_crest_face",
        country_label="UGANDA",
        animal_title="Uganda Grey Crowned Crane — Cute & Ferocious Kawaii Flag Crest Face Plaque",
        scientific_name="Balearica regulorum",
        cute_svg="na05_uganda_cute.svg",
        ferocious_svg="na05_uganda_ferocious.svg",
        downloads_cute_svg="gemini-svg (8).svg",
        downloads_ferocious_svg="gemini-svg (9).svg",
        flag_description=(
            "Uganda National Flag & Grey Crowned Crane colors: Obsidian Black (#1e293b), "
            "Uganda Sunshine Yellow (#fcdc04), Uganda Brotherhood Red (#d90000), "
            "Pure White Cheek Patch (#f8fafc), and Spear-Beak Slate (#4a4e69)."
        ),
        dial_primary_color='"#fcdc04"',
        dial_accent_color='"#d90000"',
        sparkle_color='"#fcdc04"',
        core_pattern="diamond_truss",
    ),
]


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


def parse_svg_file(svg_path: Path, scale: float = 0.44) -> list[SvgDrawOp]:
    """Parse an SVG file into an ordered list of SvgDrawOp operations in SVG Painter's order."""
    tree = ET.parse(svg_path)
    root = tree.getroot()

    # Determine viewBox center
    vb = root.attrib.get("viewBox", "0 0 200 200").strip().split()
    if len(vb) == 4:
        cx = float(vb[0]) + float(vb[2]) * 0.5
        cy = float(vb[1]) + float(vb[3]) * 0.5
    else:
        cx, cy = 100.0, 100.0

    ops: list[SvgDrawOp] = []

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
            sw = float(sw_raw) * scale
        except ValueError:
            sw = 0.0

        fill_tok = normalize_svg_color_to_scad_token(fill_raw)
        stroke_tok = normalize_svg_color_to_scad_token(stroke_raw) if sw > 0.02 else None

        if tag == "circle":
            c_pt = transform_pt((float(node.attrib.get("cx", "0")), float(node.attrib.get("cy", "0"))), cx, cy, scale)
            r_mm = round(float(node.attrib.get("r", "0")) * scale, 3)
            if r_mm <= 0.02:
                return
            is_sil = r_mm >= 5.0
            if fill_tok and stroke_tok:
                r_out = round(r_mm + sw * 0.5, 3)
                r_in = round(max(0.25, r_mm - sw * 0.35), 3)
                ops.append(
                    SvgDrawOp(
                        stroke_tok,
                        f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) circle(r = {r_out:.3f}, $fn = 48);",
                        is_sil,
                        f"circle stroke base r={r_out:.2f}",
                    )
                )
                ops.append(
                    SvgDrawOp(
                        fill_tok,
                        f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) circle(r = {r_in:.3f}, $fn = 48);",
                        is_sil,
                        f"circle fill r={r_in:.2f}",
                    )
                )
            elif fill_tok:
                scad_fill = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) circle(r = {r_mm:.3f}, $fn = 48);"
                ops.append(SvgDrawOp(fill_tok, scad_fill, is_sil, f"circle fill r={r_mm:.2f}"))
            elif stroke_tok:
                r_out = round(r_mm + sw * 0.5, 3)
                r_in = round(max(0.10, r_mm - sw * 0.5), 3)
                scad_stroke = (
                    f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) "
                    f"difference() {{ circle(r = {r_out:.3f}, $fn = 48); circle(r = {r_in:.3f}, $fn = 48); }}"
                )
                ops.append(SvgDrawOp(stroke_tok, scad_stroke, is_sil, f"circle ring stroke r={r_mm:.2f}"))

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
                    scale,
                )
                for i in range(40)
            ]
            pts = dedup_points(pts, closed=True)
            if len(pts) < 3:
                return
            poly_str = f"polygon(points = {format_pts_scad(pts)})"
            is_sil = max(rx_svg, ry_svg) * scale >= 10.0
            if fill_tok and stroke_tok:
                hw = round(sw * 0.5, 3)
                ops.append(SvgDrawOp(stroke_tok, f"offset(r = {hw:.3f}, $fn = 24) {poly_str};", is_sil, "ellipse stroke base"))
                ops.append(SvgDrawOp(fill_tok, f"offset(r = 0.04, $fn = 16) {poly_str};", is_sil, "ellipse fill"))
            elif fill_tok:
                ops.append(SvgDrawOp(fill_tok, f"offset(r = 0.04, $fn = 16) {poly_str};", is_sil, "ellipse fill"))

        elif tag == "rect":
            x_svg = float(node.attrib.get("x", "0"))
            y_svg = float(node.attrib.get("y", "0"))
            w_svg = float(node.attrib.get("width", "0"))
            h_svg = float(node.attrib.get("height", "0"))
            rx_svg = float(node.attrib.get("rx", node.attrib.get("ry", "0")))
            c_pt = transform_pt((x_svg + w_svg * 0.5, y_svg + h_svg * 0.5), cx, cy, scale)
            w_mm = round(w_svg * scale, 3)
            h_mm = round(h_svg * scale, 3)
            rx_mm = round(min(rx_svg * scale, min(w_mm, h_mm) * 0.48), 3)
            if rx_mm > 0.05:
                base_2d = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) st_rounded_rect_2d({w_mm:.3f}, {h_mm:.3f}, {rx_mm:.3f})"
            else:
                base_2d = f"translate([{c_pt[0]:.3f}, {c_pt[1]:.3f}]) square([{w_mm:.3f}, {h_mm:.3f}], center = true)"
            if fill_tok and stroke_tok:
                hw = round(sw * 0.5, 3)
                ops.append(SvgDrawOp(stroke_tok, f"offset(r = {hw:.3f}, $fn = 24) {base_2d};", False, "rect stroke base"))
                ops.append(SvgDrawOp(fill_tok, f"{base_2d};", False, "rect fill"))
            elif fill_tok:
                ops.append(SvgDrawOp(fill_tok, f"{base_2d};", False, "rect fill"))

        elif tag == "polygon":
            raw_nums = [float(v) for v in re.findall(r"[-+]?(?:\d+\.?\d*|\.\d+)", node.attrib.get("points", ""))]
            svg_pts = [(raw_nums[i], raw_nums[i + 1]) for i in range(0, len(raw_nums) - 1, 2)]
            pts = dedup_points([transform_pt(p, cx, cy, scale) for p in svg_pts], closed=True)
            if len(pts) < 3:
                return
            poly_str = f"polygon(points = {format_pts_scad(pts)})"
            xs = [p[0] for p in pts]
            ys = [p[1] for p in pts]
            span = max(max(xs) - min(xs), max(ys) - min(ys))
            is_sil = span >= 14.0
            if fill_tok and stroke_tok:
                hw = round(sw * 0.5, 3)
                ops.append(SvgDrawOp(stroke_tok, f"offset(r = {hw:.3f}, $fn = 24) {poly_str};", is_sil, "polygon stroke base"))
                ops.append(SvgDrawOp(fill_tok, f"offset(r = 0.04, $fn = 16) {poly_str};", is_sil, "polygon fill"))
            elif fill_tok:
                ops.append(SvgDrawOp(fill_tok, f"offset(r = 0.04, $fn = 16) {poly_str};", is_sil, "polygon fill"))

        elif tag == "line":
            p1 = transform_pt((float(node.attrib.get("x1", "0")), float(node.attrib.get("y1", "0"))), cx, cy, scale)
            p2 = transform_pt((float(node.attrib.get("x2", "0")), float(node.attrib.get("y2", "0"))), cx, cy, scale)
            if stroke_tok:
                hw = max(0.32, round(sw * 0.5, 3))
                rib_pts = polyline_to_ribbon_polygon_pts([p1, p2], hw)
                if len(rib_pts) >= 3:
                    ops.append(SvgDrawOp(stroke_tok, f"offset(r = 0.03, $fn = 12) polygon(points = {format_pts_scad(rib_pts)});", False, "line stroke"))

        elif tag == "path":
            d_str = node.attrib.get("d", "")
            full_svg_pts, svg_subcurves, is_closed = parse_svg_path_d(d_str)
            pts = dedup_points([transform_pt(p, cx, cy, scale) for p in full_svg_pts], closed=is_closed)
            has_valid_fill = (fill_tok is not None) and (is_closed or len(pts) >= 3) and (fill_raw is not None)
            if has_valid_fill and len(pts) >= 3:
                xs = [p[0] for p in pts]
                ys = [p[1] for p in pts]
                span = max(max(xs) - min(xs), max(ys) - min(ys))
                is_sil = span >= 16.0
                poly_str = f"polygon(points = {format_pts_scad(pts)})"
                if stroke_tok:
                    hw = round(sw * 0.5, 3)
                    ops.append(SvgDrawOp(stroke_tok, f"offset(r = {hw:.3f}, $fn = 24) {poly_str};", is_sil, "closed path stroke base"))
                ops.append(SvgDrawOp(fill_tok, f"offset(r = 0.04, $fn = 16) {poly_str};", is_sil, "path fill"))
            elif stroke_tok:
                hw = max(0.35, round(sw * 0.5, 3))
                ribbon_polys: list[str] = []
                for sub in svg_subcurves:
                    sub_mm = [transform_pt(p, cx, cy, scale) for p in sub]
                    rib_pts = polyline_to_ribbon_polygon_pts(sub_mm, hw)
                    if len(rib_pts) >= 3:
                        ribbon_polys.append(f"offset(r = 0.03, $fn = 12) polygon(points = {format_pts_scad(rib_pts)});")
                if len(ribbon_polys) == 1:
                    ops.append(SvgDrawOp(stroke_tok, ribbon_polys[0], False, "open path stroke"))
                elif len(ribbon_polys) > 1:
                    joined = "union() { " + " ".join(ribbon_polys) + " }"
                    ops.append(SvgDrawOp(stroke_tok, joined, False, "multi-segment open path stroke"))

    walk_node(root, {})
    return ops


def generate_scad_for_animal(spec: AnimalModelSpec, cute_svg_path: Path, ferocious_svg_path: Path) -> str:
    """Compile Cute + Ferocious SVG files into a complete OpenSCAD (.scad) model file."""
    scale = 0.44
    cute_ops = parse_svg_file(cute_svg_path, scale=scale)
    fero_ops = parse_svg_file(ferocious_svg_path, scale=scale)

    prefix = spec.model_id.split("_")[0]

    # Build 2D base silhouette modules for Cute and Ferocious faces
    cute_sil_lines = [f"        {op.scad_2d}" for op in cute_ops if op.is_silhouette]
    if not cute_sil_lines:
        cute_sil_lines = ["        circle(r = 32.0, $fn = 56);"]
    fero_sil_lines = [f"        {op.scad_2d}" for op in fero_ops if op.is_silhouette]
    if not fero_sil_lines:
        fero_sil_lines = ["        circle(r = 32.0, $fn = 56);"]

    # Build stepped 3D SVG layer extrusions in exact Painter's Algorithm order:
    # Each op k is extruded from z = base_h - 0.2 up to height = 0.55 + (k + 1) * dz
    def build_stepped_3d_ops(ops: list[SvgDrawOp]) -> list[str]:
        n = max(1, len(ops))
        max_relief = 3.60
        min_relief = 0.55
        dz = (max_relief - min_relief) / n
        lines: list[str] = []
        for idx, op in enumerate(ops):
            h_ext = round(0.20 + min_relief + (idx + 1) * dz, 3)
            lines.append(
                f"        // SVG Layer {idx + 1:02d}: {op.comment}\n"
                f"        st_color({op.color_token})\n"
                f"            up(base_h - 0.2)\n"
                f"                linear_extrude(height = {h_ext:.3f}, convexity = 8)\n"
                f"                    {op.scad_2d}"
            )
        return lines

    cute_3d_block = "\n".join(build_stepped_3d_ops(cute_ops))
    fero_3d_block = "\n".join(build_stepped_3d_ops(fero_ops))

    text_len = len(spec.country_label)
    banner_w = max(56.0, round(text_len * 7.2 + 16.0, 1))
    font_sz = 6.2 if text_len <= 7 else 5.4

    scad_source = f"""// ============================================================================
// {spec.model_id.upper()}: {spec.animal_title}
// ============================================================================
// Generated by scripts/svg_to_scad.py from:
//   - Cute Kawaii SVG : models/national_animal_faces/svg/{spec.cute_svg} ({spec.downloads_cute_svg})
//   - Ferocious SVG   : models/national_animal_faces/svg/{spec.ferocious_svg} ({spec.downloads_ferocious_svg})
//
// Species: {spec.scientific_name} ({spec.country_label})
// Colors : {spec.flag_description}
//
// Features BOTH the 100% symmetric Cute Kawaii Chibi Face (Left) AND the
// 100% symmetric Ferocious Battle Face (Right) in stepped 3D SVG Painter's
// relief above a sculpted 3D Heraldic "{spec.country_label}" Country Ribbon Banner,
// plus a clicky 12-position rotary mood selector medallion (Part B) with
// hidden underside ratchet teeth.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Export & Assembly View] */
// Select "print_plate" for the flat Z=0 support-free print plate (with breakaway sprue), or "assembly" for the posed 3D full-assembly product view
part = "print_plate"; // ["assembly", "print_plate"]

/* [National Animal Face Plaque Parameters] */
// Overall twin-face plaque width in mm
face_width = 166.0; // [130:2:200]
// Overall plaque height from ribbon banner to ear/crest tips in mm
face_height = 104.0; // [86:2:136]
// Structural base plate thickness in mm (>= 6.8 mm for underside magnet septum)
base_h = 7.2; // [6.8:0.2:10.0]
// Display mode: Both Cute & Ferocious SVG Faces (Twin Mascot Duo), Cute Kawaii Face Only, or Ferocious Face Only
expression_style = "both"; // ["both", "cute", "ferocious"]

/* [Structural Lightweighting] */
// 45-degree vaulted underside structural lightweighting core pattern
core_pattern = "{spec.core_pattern}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module {prefix}_kawaii_sparkle_2d(r_long = 4.2, r_short = 1.4) {{
    union() {{
        hull() {{
            translate([-r_long, 0]) circle(r = 0.35, $fn = 12);
            circle(r = r_short, $fn = 16);
            translate([r_long, 0]) circle(r = 0.35, $fn = 12);
        }}
        hull() {{
            translate([0, -r_long]) circle(r = 0.35, $fn = 12);
            circle(r = r_short, $fn = 16);
            translate([0, r_long]) circle(r = 0.35, $fn = 12);
        }}
    }}
}}

module {prefix}_cute_silhouette_2d() {{
    offset(r = 2.4, $fn = 32)
        union() {{
{chr(10).join(cute_sil_lines)}
        }}
}}

module {prefix}_ferocious_silhouette_2d() {{
    offset(r = 2.4, $fn = 32)
        union() {{
{chr(10).join(fero_sil_lines)}
        }}
}}

module {prefix}_heraldic_ribbon_silhouette_2d(bw = {banner_w:.1f}) {{
    union() {{
        // Center raised scroll banner plate
        st_rounded_rect_2d(bw, 14.5, 3.2);
        // Left & right folded swallowtail ribbon wings
        for (sx = [-1, 1])
            translate([sx * (bw * 0.5 + 5.5), -2.0])
                polygon(points = [
                    [-sx * 7.5,  5.8],
                    [ sx * 6.5,  5.8],
                    [ sx * 3.0,  0.0],
                    [ sx * 6.5, -5.8],
                    [-sx * 7.5, -5.8]
                ]);
    }}
}}

module {prefix}_plaque_base_2d(show_cute = true, show_fero = true) {{
    cute_cx = (show_cute && show_fero) ? -42.0 : 0.0;
    fero_cx = (show_cute && show_fero) ?  42.0 : 0.0;
    face_cy = 9.0;
    union() {{
        if (show_cute)
            translate([cute_cx, face_cy])
                {prefix}_cute_silhouette_2d();
        if (show_fero)
            translate([fero_cx, face_cy])
                {prefix}_ferocious_silhouette_2d();
        // Smooth structural bridge uniting the faces with the lower heraldic country ribbon banner
        if (show_cute && show_fero) {{
            hull() {{
                translate([-28.0, 4.0]) circle(r = 16.0, $fn = 36);
                translate([ 28.0, 4.0]) circle(r = 16.0, $fn = 36);
                translate([  0.0, -28.0]) st_rounded_rect_2d({banner_w + 12.0:.1f}, 16.0, 5.0);
            }}
        }} else {{
            hull() {{
                translate([0.0, 0.0]) circle(r = 22.0, $fn = 36);
                translate([0.0, -28.0]) st_rounded_rect_2d({banner_w + 10.0:.1f}, 16.0, 5.0);
            }}
        }}
        translate([0.0, -35.0])
            offset(r = 2.0, $fn = 24)
                {prefix}_heraldic_ribbon_silhouette_2d({banner_w:.1f});
    }}
}}

module {prefix}_cute_svg_layers_3d() {{
    union() {{
{cute_3d_block}
    }}
}}

module {prefix}_ferocious_svg_layers_3d() {{
    union() {{
{fero_3d_block}
    }}
}}

module {prefix}_heraldic_ribbon_banner_3d(bw = {banner_w:.1f}) {{
    translate([0.0, -35.0, 0.0]) {{
        // 1. Dark Obsidian Swallowtail Ribbon Border
        st_color(ST_HULL_DARK)
            up(base_h - 0.2)
                linear_extrude(height = 1.1, convexity = 6)
                    {prefix}_heraldic_ribbon_silhouette_2d(bw);

        // 2. Warm Cream Scroll Ribbon Fill (#fff3e0)
        st_color("#fff3e0")
            up(base_h - 0.2)
                linear_extrude(height = 1.6, convexity = 6)
                    union() {{
                        st_rounded_rect_2d(bw - 3.2, 11.4, 2.2);
                        for (sx = [-1, 1])
                            translate([sx * (bw * 0.5 + 5.0), -2.0])
                                polygon(points = [
                                    [-sx * 5.2,  4.0],
                                    [ sx * 4.2,  4.0],
                                    [ sx * 1.6,  0.0],
                                    [ sx * 4.2, -4.0],
                                    [-sx * 5.2, -4.0]
                                ]);
                    }}

        // 3. Raised 3D Country Name Lettering ("{spec.country_label}") + Ribbon Fold Dividers
        st_color(ST_HULL_DARK)
            up(base_h - 0.2)
                linear_extrude(height = 2.4, convexity = 8)
                    union() {{
                        text("{spec.country_label}", size = {font_sz:.1f}, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
                        for (sx = [-1, 1])
                            translate([sx * (bw * 0.5 - 0.8), -1.0])
                                square([1.8, 11.5], center = true);
                    }}
    }}
}}

module {spec.model_id}() {{
    show_cute = (expression_style != "ferocious");
    show_fero = (expression_style != "cute");
    cute_cx = (show_cute && show_fero) ? -42.0 : 0.0;
    fero_cx = (show_cute && show_fero) ?  42.0 : 0.0;
    face_cy = 9.0;

    dial_pos = [0.0, -16.5];
    rotor_pos = [{banner_w * 0.5 + 24.0:.1f}, -35.0];

    difference() {{ // [STRUCTURAL_WRAP_START]
        union() {{
            // ================================================================
            // PART A: Sculpted Kawaii & Ferocious SVG Face Plaque + "{spec.country_label}" Ribbon
            // ================================================================
            difference() {{
                union() {{
                    // 1. TIER 0 (z = 0..base_h): Die-Cut Contour Sticker Base Plate
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 8)
                            {prefix}_plaque_base_2d(show_cute, show_fero);

                    // 2. CUTE KAWAII SVG FACE (Left in "both" mode, or centered in "cute" mode)
                    if (show_cute)
                        translate([cute_cx, face_cy, 0.0])
                            {prefix}_cute_svg_layers_3d();

                    // 3. FEROCIOUS BATTLE SVG FACE (Right in "both" mode, or centered in "ferocious" mode)
                    if (show_fero)
                        translate([fero_cx, face_cy, 0.0])
                            {prefix}_ferocious_svg_layers_3d();

                    // 4. HERALDIC COUNTRY NAME RIBBON BANNER ("{spec.country_label}")
                    {prefix}_heraldic_ribbon_banner_3d({banner_w:.1f});

                    // 5. KAWAII 4-POINTED SPARKLE STARS ON CENTRAL BRIDGE
                    st_color({spec.sparkle_color})
                        up(base_h - 0.2)
                            linear_extrude(height = 1.6, convexity = 6)
                                union() {{
                                    if (show_cute && show_fero) {{
                                        translate([0.0, 2.0])
                                            {prefix}_kawaii_sparkle_2d(4.4, 1.4);
                                        translate([-21.0, -23.5])
                                            {prefix}_kawaii_sparkle_2d(3.4, 1.1);
                                        translate([ 21.0, -23.5])
                                            {prefix}_kawaii_sparkle_2d(3.4, 1.1);
                                    }}
                                }}

                    // 6. CENTRAL ROTARY MOOD DIAL AXLE POST & 12-TOOTH EXTERNAL RATCHET GEAR
                    st_color({spec.dial_primary_color}) {{
                        translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                            linear_extrude(height = 2.8, convexity = 8)
                                st_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
                        translate([dial_pos[0], dial_pos[1], 0.0])
                            st_rotary_axle_post(base_h, 4.4, 6.2, 5.6, flange_h = 0);
                    }}
                }}

                // 2x Rear Straight-Bridged Wall-Screw Keyholes (strictly disjoint from magnets)
                if (show_cute && show_fero) {{
                    for (kx = [-42.0, 42.0])
                        translate([kx, 20.0, 0.0])
                            er_keyhole_thru(plate_h = base_h, total_h = base_h);
                }} else {{
                    translate([0.0, 22.0, 0.0])
                        er_keyhole_thru(plate_h = base_h, total_h = base_h);
                }}

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (7.2 mm base > 5.08 mm cone -> 2.12 mm solid floor!)
                if (show_cute && show_fero) {{
                    for (mx = [-42.0, 42.0])
                        translate([mx, -4.0, 0.0])
                            st_mag_pocket_bottom(8.28, 3.2);
                }} else {{
                    for (mx = [-18.0, 18.0])
                        translate([mx, -4.0, 0.0])
                            st_mag_pocket_bottom(8.28, 3.2);
                }}
            }}

            // ================================================================
            // PART B: Flush-Seated Clicky 12-Position Mood Selector Flag Medallion
            // (Hidden underside ratchet socket & compliant nubs -> zero exposed gear teeth!)
            // ================================================================
            part_b_pos = (part == "assembly")
                ? [dial_pos[0], dial_pos[1], base_h + 0.15]
                : [rotor_pos[0], rotor_pos[1], 0.0];

            translate(part_b_pos) {{
                difference() {{
                    union() {{
                        // Medallion body & raised center boss roofing over the underside flexure slits
                        st_color({spec.dial_primary_color}) {{
                            cylinder(h = 4.4, r = 11.4, $fn = 48);
                            up(4.2)
                                cylinder(h = 2.0, r1 = 9.6, r2 = 7.4, $fn = 48);
                        }}
                        // Flag accent ring & Cute-vs-Ferocious mood pointer chevron on top face
                        st_color({spec.dial_accent_color})
                            up(4.2)
                                linear_extrude(height = 1.2, convexity = 6)
                                    difference() {{
                                        circle(r = 10.6, $fn = 48);
                                        circle(r = 8.4, $fn = 48);
                                    }}
                        st_color(ER_DIFFUSER_WHITE)
                            up(5.2)
                                linear_extrude(height = 1.2, convexity = 6)
                                    difference() {{
                                        union() {{
                                            translate([-6.2, 0.0])
                                                rotate([0, 0, 90])
                                                    st_delta_2d(4.4, 4.8, 0.4);
                                            translate([6.2, 0.0])
                                                rotate([0, 0, -90])
                                                    st_delta_2d(4.4, 4.8, 0.4);
                                        }}
                                        circle(r = 5.4, $fn = 36);
                                    }}
                    }}

                    // Underside 45-deg tapered ratchet socket + snap-catch shoulder + 3 flexure relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 6.2
                    );
                }}

                // Inward compliant click-detent nubs added OUTSIDE difference() so never erased!
                st_color({spec.dial_primary_color})
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }}

            // First-Layer Z=0 Breakaway Print Sprue linking Ribbon Banner to Mood Medallion (print_plate only)
            if (part != "assembly")
                st_color(ST_HULL_DARK)
                    st_breakaway_sprue([{banner_w * 0.5 + 3.0:.1f}, -35.0], [rotor_pos[0] - 9.6, -35.0], 2.4, 1.0);
        }} // [STRUCTURAL_WRAP_BODY_END]

        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 152.0,
            d = 92.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [
                [-42.0, 9.0, 26.0, 14.0],
                [ 42.0, 9.0, 26.0, 14.0],
                [  0.0, -35.0, 44.0, 9.0]
            ]
        );
        // [STRUCTURAL_CORE_END]
    }} // [STRUCTURAL_WRAP_END]
}}

{spec.model_id}();
"""
    return scad_source


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("cute_svg", nargs="?", type=Path, help="Path to Cute Kawaii SVG file")
    p.add_argument("ferocious_svg", nargs="?", type=Path, help="Path to Ferocious SVG file (optional; defaults to cute_svg)")
    p.add_argument("-o", "--output", type=Path, help="Output .scad file path")
    p.add_argument("--country", default="INDIA", help="Country ribbon banner label (e.g. INDIA, AMERICA)")
    p.add_argument("--title", default="National Animal Kawaii & Ferocious Face Plaque", help="Model title comment")
    p.add_argument("--batch", action="store_true", help="Batch-generate all 5 national animal face .scad models (na01-na05)")
    p.add_argument(
        "--svg-dir",
        type=Path,
        default=Path("models/national_animal_faces/svg"),
        help="Directory containing canonical SVG files (default: models/national_animal_faces/svg)",
    )
    p.add_argument(
        "--downloads-dir",
        type=Path,
        default=None,
        help="Optional Downloads directory with gemini-svg*.svg files to sync from first",
    )
    p.add_argument(
        "--out-dir",
        type=Path,
        default=Path("models/national_animal_faces"),
        help="Output directory for generated .scad files in --batch mode",
    )
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()

    if args.batch or args.cute_svg is None:
        svg_dir = (repo_root / args.svg_dir).resolve()
        out_dir = (repo_root / args.out_dir).resolve()
        svg_dir.mkdir(parents=True, exist_ok=True)
        out_dir.mkdir(parents=True, exist_ok=True)

        for spec in BATCH_SPECS:
            cute_path = svg_dir / spec.cute_svg
            fero_path = svg_dir / spec.ferocious_svg
            if args.downloads_dir is not None:
                dl_cute = args.downloads_dir / spec.downloads_cute_svg
                dl_fero = args.downloads_dir / spec.downloads_ferocious_svg
                if dl_cute.exists():
                    cute_path.write_bytes(dl_cute.read_bytes())
                if dl_fero.exists():
                    fero_path.write_bytes(dl_fero.read_bytes())

            if not cute_path.exists() or not fero_path.exists():
                print(f"[ERROR] Missing SVG input(s) for {spec.model_id}: {cute_path}, {fero_path}", file=sys.stderr)
                return 1

            scad_code = generate_scad_for_animal(spec, cute_path, fero_path)
            scad_out = out_dir / f"{spec.model_id}.scad"
            scad_out.write_text(scad_code, encoding="utf-8")
            print(f"[GENERATED] {scad_out.relative_to(repo_root)} (from {cute_path.name} + {fero_path.name})")
        return 0

    cute_path = args.cute_svg.resolve()
    fero_path = (args.ferocious_svg or args.cute_svg).resolve()
    out_path = (args.output or cute_path.with_suffix(".scad")).resolve()
    model_id = out_path.stem
    custom_spec = AnimalModelSpec(
        model_id=model_id,
        country_label=args.country.upper(),
        animal_title=args.title,
        scientific_name="National Emblem",
        cute_svg=cute_path.name,
        ferocious_svg=fero_path.name,
        downloads_cute_svg=cute_path.name,
        downloads_ferocious_svg=fero_path.name,
        flag_description="Multi-color SVG palette",
        dial_primary_color="ST_SCI_BLUE",
        dial_accent_color="ST_LCARS_GOLD",
        sparkle_color="ST_LCARS_GOLD",
    )
    scad_code = generate_scad_for_animal(custom_spec, cute_path, fero_path)
    out_path.write_text(scad_code, encoding="utf-8")
    print(f"[GENERATED] {out_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

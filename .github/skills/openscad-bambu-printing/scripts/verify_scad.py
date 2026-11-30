#!/usr/bin/env python3
"""Validate OpenSCAD (.scad) printable parts, render inspection views, and pack Bambu .3mf plates."""

from __future__ import annotations

import argparse
import collections
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import time
from pathlib import Path


def discover_parts(scad_path: Path) -> list[str]:
    text = scad_path.read_text(encoding="utf-8")
    m = re.search(r'^\s*part\s*=\s*"[^"]*"\s*;\s*//\s*\[([^\]]+)\]', text, re.MULTILINE)
    if not m:
        return []
    items = [x.strip().strip('"').strip("'") for x in m.group(1).split(",")]
    return [x for x in items if x and x != "assembly"]


def parse_stl(stl_path: Path) -> list[tuple[tuple[float, float, float], ...]]:
    data = stl_path.read_bytes()
    if len(data) >= 84 and not data[:5].lower().startswith(b"solid"):
        count = struct.unpack("<I", data[80:84])[0]
        if 84 + count * 50 == len(data):
            tris = []
            offset = 84
            for _ in range(count):
                vals = struct.unpack("<12fH", data[offset : offset + 50])
                v1 = (round(vals[3], 4), round(vals[4], 4), round(vals[5], 4))
                v2 = (round(vals[6], 4), round(vals[7], 4), round(vals[8], 4))
                v3 = (round(vals[9], 4), round(vals[10], 4), round(vals[11], 4))
                tris.append((v1, v2, v3))
                offset += 50
            return tris

    tris = []
    cur = []
    for line in data.decode("utf-8", errors="ignore").splitlines():
        s = line.strip()
        if s.startswith("vertex "):
            parts = s.split()
            cur.append((round(float(parts[1]), 4), round(float(parts[2]), 4), round(float(parts[3]), 4)))
            if len(cur) == 3:
                tris.append(tuple(cur))
                cur = []
    return tris


def analyze_mesh(tris: list[tuple[tuple[float, float, float], ...]], overhang_deg: float = 50.0) -> dict:
    if not tris:
        return {"shells": 0, "tris": 0}

    parent: dict[tuple[float, float, float], tuple[float, float, float]] = {}

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    total_area = 0.0
    bed_area = 0.0
    steep_overhang_area = 0.0
    # Normal Z threshold for downward overhang steeper than `overhang_deg` from vertical
    # (0 deg = vertical wall -> nz = 0; 45 deg overhang -> nz = -sin(45) = -0.707; 90 deg flat roof -> nz = -1.0)
    nz_thresh = -math.sin(math.radians(overhang_deg))

    all_zs = [v[2] for t in tris for v in t]
    min_z = min(all_zs)
    max_z = max(all_zs)
    xs = [v[0] for t in tris for v in t]
    ys = [v[1] for t in tris for v in t]

    for v1, v2, v3 in tris:
        for v in (v1, v2, v3):
            parent.setdefault(v, v)
        union(v1, v2)
        union(v2, v3)

        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx = ay * bz - az * by
        cy = az * bx - ax * bz
        cz = ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            continue
        area = 0.5 * norm
        nz = cz / norm
        total_area += area

        tri_max_z = max(v1[2], v2[2], v3[2])
        tri_min_z = min(v1[2], v2[2], v3[2])
        if abs(tri_max_z - min_z) < 0.05 and nz < -0.95:
            bed_area += area
        elif tri_min_z > min_z + 0.6 and nz < nz_thresh:
            steep_overhang_area += area

    comps = collections.defaultdict(list)
    for v in parent:
        comps[find(v)].append(v)

    # Vertical ray-cast above underside magnet-pocket caps to detect pierced/thin floors
    def _pt_in_tri(px, py, a, b, c):
        d1 = (px - b[0]) * (a[1] - b[1]) - (a[0] - b[0]) * (py - b[1])
        d2 = (px - c[0]) * (b[1] - c[1]) - (b[0] - c[0]) * (py - c[1])
        d3 = (px - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (py - a[1])
        return not (((d1 < -1e-6) or (d2 < -1e-6) or (d3 < -1e-6)) and ((d1 > 1e-6) or (d2 > 1e-6) or (d3 > 1e-6)))

    caps = []
    up_tris = []
    for v1, v2, v3 in tris:
        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx, cy, cz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        if norm < 1e-9:
            continue
        nz = cz / norm
        area = 0.5 * norm
        zc = (v1[2] + v2[2] + v3[2]) / 3.0
        rel_z = zc - min_z
        if nz < -0.95 and area < 2.5 and ((3.50 <= rel_z <= 3.68) or (5.00 <= rel_z <= 5.15)):
            caps.append(((v1[0] + v2[0] + v3[0]) / 3.0, (v1[1] + v2[1] + v3[1]) / 3.0, zc))
        elif nz > 0.15:
            up_tris.append((v1, v2, v3))

    min_septum = None
    if caps:
        best = 999.0
        for qx, qy, qz in caps:
            above = [
                ((u1[2] + u2[2] + u3[2]) / 3.0) - qz
                for u1, u2, u3 in up_tris
                if max(u1[2], u2[2], u3[2]) > qz + 0.05
                and ((u1[2] + u2[2] + u3[2]) / 3.0) > qz + 0.05
                and _pt_in_tri(qx, qy, u1, u2, u3)
            ]
            if above:
                best = min(best, min(above))
        if best < 999.0:
            min_septum = round(best, 3)

    # Layer-by-layer Z sweep for unanchored mid-air starting islands (downward local Z-minima)
    layer_h = 0.20
    tri_min_z = [min(t[0][2], t[1][2], t[2][2]) for t in tris]
    tri_area_l = []
    tri_nz_l = []
    for v1, v2, v3 in tris:
        ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
        bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
        cx, cy, cz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
        norm = math.sqrt(cx * cx + cy * cy + cz * cz)
        tri_area_l.append(0.5 * norm)
        tri_nz_l.append(cz / norm if norm > 1e-9 else 0.0)

    order = sorted(range(len(tris)), key=lambda i: tri_min_z[i])
    z_parent = {}
    c_min_z = {}
    c_area = {}
    c_down = {}
    c_up = {}
    c_grounded = {}
    v_root = {}

    def z_find(x):
        while z_parent[x] != x:
            z_parent[x] = z_parent[z_parent[x]]
            x = z_parent[x]
        return x

    buckets = collections.defaultdict(list)
    for i in order:
        buckets[int(round((tri_min_z[i] - min_z) / layer_h))].append(i)

    mid_air_islands = 0
    for b in sorted(buckets.keys()):
        z_cur = min_z + b * layer_h
        for i in buckets[b]:
            z_parent[i] = i
            tz = tri_min_z[i]
            c_min_z[i] = tz
            c_area[i] = tri_area_l[i]
            c_down[i] = tri_area_l[i] if tri_nz_l[i] < -0.15 else 0.0
            c_up[i] = tri_area_l[i] if tri_nz_l[i] > 0.15 else 0.0
            c_grounded[i] = tz <= min_z + 0.25
        for i in buckets[b]:
            for v in tris[i]:
                if v in v_root:
                    ra = z_find(i)
                    rb = z_find(v_root[v])
                    if ra != rb:
                        for r_un, r_gr in ((ra, rb), (rb, ra)):
                            if not c_grounded[r_un] and c_grounded[r_gr]:
                                if (
                                    (z_cur - c_min_z[r_un]) >= 0.45
                                    and c_area[r_un] >= 1.5
                                    and c_down[r_un] > c_up[r_un]
                                    and c_down[r_un] >= 0.4
                                ):
                                    mid_air_islands += 1
                        if abs(c_min_z[ra] - c_min_z[rb]) <= layer_h * 1.5:
                            c_down[ra] += c_down[rb]
                            c_up[ra] += c_up[rb]
                        elif c_min_z[rb] < c_min_z[ra]:
                            c_down[ra] = c_down[rb]
                            c_up[ra] = c_up[rb]
                        c_min_z[ra] = min(c_min_z[ra], c_min_z[rb])
                        c_area[ra] += c_area[rb]
                        c_grounded[ra] = c_grounded[ra] or c_grounded[rb]
                        z_parent[rb] = ra
                v_root[v] = z_find(i)

    return {
        "tris": len(tris),
        "shells": len(comps),
        "bbox_min": (min(xs), min(ys), min_z),
        "bbox_max": (max(xs), max(ys), max_z),
        "size": (max(xs) - min(xs), max(ys) - min(ys), max_z - min_z),
        "bed_area_mm2": round(bed_area, 1),
        "steep_overhang_mm2": round(steep_overhang_area, 1),
        "total_area_mm2": round(total_area, 1),
        "min_cavity_roof_mm": min_septum,
        "mid_air_islands": mid_air_islands,
    }


def render_views(openscad_bin: str, scad_path: Path, out_dir: Path) -> list[Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    views = [
        ("assembly_front.png", ["-D", 'part="assembly"', "--camera=0,0,65,68,0,20,460"]),
        ("assembly_back_right.png", ["-D", 'part="assembly"', "--camera=0,0,65,68,0,130,460"]),
        ("assembly_top_iso.png", ["-D", 'part="assembly"', "--camera=0,0,65,45,0,40,460"]),
    ]
    generated = []
    for name, extra in views:
        img = out_dir / name
        subprocess.run(
            [openscad_bin, "--render", "--imgsize=900,675", *extra, "-o", str(img), str(scad_path)],
            check=True,
            capture_output=True,
            text=True,
        )
        generated.append(img)

    # Generate vertical cross-section of body
    sec_scad = out_dir / "_section_probe.scad"
    sec_scad.write_text(
        f'include <{scad_path.resolve()}>\n'
        f'module _sec() {{\n'
        f'  difference() {{\n'
        f'    snitch_body_and_pedestal();\n'
        f'    translate([-500, -1000, -50]) cube([1000, 1000, 1000]);\n'
        f'  }}\n'
        f'}}\n',
        encoding="utf-8",
    )
    # Render cross-section by overriding part="none" and calling difference on imported STL
    body_stl = (scad_path.parent / "stl" / f"{scad_path.stem}_body.stl")
    if not body_stl.exists():
        body_stl = (out_dir / f"{scad_path.stem}_body.stl")
    sec_scad.write_text(
        f'difference() {{\n'
        f'  import("{body_stl.resolve()}");\n'
        f'  translate([-500, -1000, -50]) cube([1000, 1000, 1000]);\n'
        f'}}\n',
        encoding="utf-8",
    )
    sec_img = out_dir / "body_cross_section.png"
    r = subprocess.run(
        [
            openscad_bin,
            "--render",
            "--camera=0,0,65,78,0,15,360",
            "--imgsize=900,675",
            "-o",
            str(sec_img),
            str(sec_scad),
        ],
        capture_output=True,
        text=True,
    )
    sec_scad.unlink(missing_ok=True)
    if r.returncode == 0:
        generated.append(sec_img)
    return generated


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("scad", type=Path, help="Path to .scad file")
    ap.add_argument("--parts", help="Comma-separated printable part names (default: auto-discover)")
    ap.add_argument("--bed", default="256,256,256", help="Printer build volume X,Y,Z in mm")
    ap.add_argument("--export-dir", type=Path, help="Directory to save per-part STLs (default: alongside .scad/stl)")
    ap.add_argument("--render-dir", type=Path, help="Directory to render inspection PNGs")
    ap.add_argument("--pack-3mf", type=Path, help="Optional output .3mf plate packed via BambuStudio CLI")
    args = ap.parse_args()

    openscad_bin = shutil.which("openscad") or "/opt/homebrew/bin/openscad"
    bambu_bin = "/Applications/BambuStudio.app/Contents/MacOS/BambuStudio"
    bed_x, bed_y, bed_z = (float(v) for v in args.bed.split(","))

    scad_path = args.scad.resolve()
    parts = [p.strip() for p in args.parts.split(",")] if args.parts else discover_parts(scad_path)
    if not parts:
        parts = ["default"]

    stl_dir = (args.export_dir or (scad_path.parent / "build")).resolve()
    stl_dir.mkdir(parents=True, exist_ok=True)

    failed = False
    stl_paths: list[Path] = []
    print(f"Checking {scad_path.name} against {bed_x:.0f}x{bed_y:.0f}x{bed_z:.0f} mm bed...")

    for part in parts:
        stl_out = stl_dir / f"{scad_path.stem}_{part}.stl"
        cmd = [openscad_bin, "--summary=all", "--export-format=binstl", "-o", str(stl_out)]
        if part != "default":
            cmd.extend(["-D", f'part="{part}"'])
        cmd.append(str(scad_path))

        t0 = time.time()
        res = subprocess.run(cmd, capture_output=True, text=True)
        dt = time.time() - t0
        log = res.stderr + "\n" + res.stdout

        warnings = [ln for ln in log.splitlines() if "WARNING:" in ln or "ERROR:" in ln]
        manifold_ok = "Status:     NoError" in log or res.returncode == 0
        if res.returncode != 0 or warnings or not stl_out.exists():
            print(f"  [FAIL] {part}: exit={res.returncode} warnings={warnings}")
            failed = True
            continue

        metrics = analyze_mesh(parse_stl(stl_out))
        sx, sy, sz = metrics["size"]
        min_z = metrics["bbox_min"][2]
        fits_bed = (sx <= bed_x and sy <= bed_y) or (sy <= bed_x and sx <= bed_y)
        fits_bed = fits_bed and (sz <= bed_z)
        on_bed = abs(min_z) <= 0.05 and metrics["bed_area_mm2"] >= 15.0
        single_shell = metrics["shells"] == 1
        min_septum = metrics.get("min_cavity_roof_mm")
        septum_ok = min_septum is None or min_septum >= 0.60
        mid_air_ok = metrics.get("mid_air_islands", 0) == 0

        supports_hint = (
            "None needed"
            if metrics["steep_overhang_mm2"] < 25.0
            else f"Tree(auto) recommended (~{metrics['steep_overhang_mm2']:.0f} mm^2 >50 deg overhang)"
        )

        status_ok = manifold_ok and fits_bed and on_bed and single_shell and septum_ok and mid_air_ok
        if not status_ok:
            failed = True
        tag = "PASS" if status_ok else "FAIL"
        septum_str = f" | septum={min_septum:.2f}mm" if min_septum is not None else ""
        print(
            f"  [{tag}] {part:<12} | {dt:.2f}s | {metrics['tris']:>6} tris | "
            f"shells={metrics['shells']} | size={sx:.1f}x{sy:.1f}x{sz:.1f} mm | "
            f"min_z={min_z:+.2f} mm | bed={metrics['bed_area_mm2']:.0f} mm^2{septum_str} | supports: {supports_hint}"
        )
        if not on_bed:
            print(f"         -> Not flat on Z=0 (min_z={min_z:+.2f}, bed_area={metrics['bed_area_mm2']} mm^2)")
        if not single_shell:
            print(f"         -> Expected 1 connected shell, found {metrics['shells']} (floating parts!)")
        if not fits_bed:
            print(f"         -> Exceeds build volume {bed_x}x{bed_y}x{bed_z} mm")
        if not septum_ok:
            print(f"         -> Underside magnet/cavity roof septum too thin ({min_septum:.2f} mm < 0.60 mm)")
        if not mid_air_ok:
            print(f"         -> Unanchored mid-air spaghetti island(s) detected: {metrics['mid_air_islands']}")
        stl_paths.append(stl_out)

    if args.render_dir:
        imgs = render_views(openscad_bin, scad_path, args.render_dir.resolve())
        print(f"Rendered {len(imgs)} inspection views to {args.render_dir.resolve()}")

    if args.pack_3mf and stl_paths and os.path.exists(bambu_bin):
        out_3mf = args.pack_3mf.resolve()
        bambu_cmd = [
            bambu_bin,
            "--arrange",
            "1",
            "--orient",
            "0",
            "--ensure-on-bed",
            "--export-3mf",
            str(out_3mf),
            *(str(p) for p in stl_paths),
        ]
        r = subprocess.run(bambu_cmd, capture_output=True, text=True)
        if r.returncode == 0 and out_3mf.exists():
            print(f"Packed Bambu Studio project plate: {out_3mf} ({out_3mf.stat().st_size // 1024} KB)")
        else:
            print(f"Warning: BambuStudio 3MF pack returned {r.returncode}: {r.stderr[:300]}")

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

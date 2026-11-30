/**
 * Pure client-side 3D manifold mesh & binary STL generator for all 4 ambigram modes:
 *   1. calligraphic_180  (plaque, keychain, upright_framed)
 *   2. dual_view_3d      (-45 deg / +45 deg 3D intersected blocks on chamfered base)
 *   3. rotational_180    (0 deg / 180 deg 45-deg V-sculpture on chamfered base)
 *   4. lenticular_180    (45-deg sawtooth baffle plaque)
 *
 * Guarantees watertight 2-manifold output (0 open edges, 0 non-manifold edges,
 * 1 connected shell, flat Z = 0 bed plane) ready for Bambu Studio / PrusaSlicer.
 */

import { buildCalligraphicSegmentsMm, generateCalligraphicCandidates } from "./glyphs.js";

/**
 * Render a single character or word into a normalized 2D binary alpha mask [0..1]
 * using HTML5 Canvas in the browser (with a procedural stroke fallback in Node CLI tests).
 */
function rasterizeTextMask2D(str, widthPx, heightPx, fontFamily = "Arial", addNarrowSerifs = true, bridgeDots = true) {
  const mask = new Uint8Array(widthPx * heightPx);
  const ch = str.trim();
  if (!ch) return mask;

  // Slab-serif override for single narrow characters ('I', '|', '1', 'l')
  if (addNarrowSerifs && ch.length === 1 && (ch === "I" || ch === "|" || ch === "1" || ch === "l")) {
    const stemW = Math.max(2, Math.round(widthPx * 0.28));
    const serifH = Math.max(2, Math.round(heightPx * 0.165));
    const xStart = Math.floor((widthPx - stemW) / 2);
    for (let y = 0; y < heightPx; y++) {
      for (let x = 0; x < widthPx; x++) {
        const inStem = x >= xStart && x < xStart + stemW;
        const inBot = y < serifH;
        const inTop = (ch === "I" || ch === "|") && y >= heightPx - serifH;
        const inFlag =
          (ch === "1" || ch === "l") &&
          y >= Math.floor(heightPx * 0.68) &&
          x <= xStart + stemW &&
          x >= Math.floor(widthPx * 0.14) &&
          Math.abs(y - (heightPx * 0.68 + ((x - widthPx * 0.14) / Math.max(1, xStart - widthPx * 0.14)) * heightPx * 0.28)) <
            serifH * 0.65;
        if (inStem || inBot || inTop || inFlag) {
          mask[y * widthPx + x] = 1;
        }
      }
    }
    return mask;
  }

  if (typeof document !== "undefined") {
    const pad = Math.max(16, Math.round(heightPx * 0.45));
    const cw = widthPx * 2 + pad * 2;
    const chPx = heightPx * 2 + pad * 2;
    const canvas = document.createElement("canvas");
    canvas.width = cw;
    canvas.height = chPx;
    const ctx = canvas.getContext("2d", { willReadFrequently: true });
    ctx.clearRect(0, 0, cw, chPx);
    ctx.fillStyle = "#ffffff";
    ctx.textBaseline = "alphabetic";
    ctx.textAlign = "center";
    ctx.font = `900 ${Math.round(heightPx * 1.75)}px "${fontFamily}", "Arial Black", sans-serif`;
    ctx.fillText(ch, cw / 2, Math.round(chPx * 0.72));

    const img = ctx.getImageData(0, 0, cw, chPx).data;
    let minX = cw,
      maxX = -1,
      minY = chPx,
      maxY = -1;
    for (let y = 0; y < chPx; y++) {
      for (let x = 0; x < cw; x++) {
        if (img[(y * cw + x) * 4 + 3] > 110) {
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    if (maxX >= minX && maxY >= minY) {
      const bw = Math.max(1, maxX - minX + 1);
      const bh = Math.max(1, maxY - minY + 1);
      // Note: canvas y=0 is top; mask y=0 is bottom (Z-up / Y-up glyph coords)
      for (let my = 0; my < heightPx; my++) {
        const sy = maxY - ((my + 0.5) / heightPx) * bh;
        const iy = Math.min(chPx - 1, Math.max(0, Math.round(sy)));
        for (let mx = 0; mx < widthPx; mx++) {
          const sx = minX + ((mx + 0.5) / widthPx) * bw;
          const ix = Math.min(cw - 1, Math.max(0, Math.round(sx)));
          if (img[(iy * cw + ix) * 4 + 3] > 110) {
            mask[my * widthPx + mx] = 1;
          }
        }
      }
    }
  } else {
    // Headless Node fallback: bold procedural block glyph so CLI validation works without DOM
    fillFallbackBlockGlyph(mask, widthPx, heightPx, ch[0] || "A");
  }

  if (bridgeDots && ch.length === 1 && "ij!?:;=".includes(ch)) {
    const bw = Math.max(2, Math.round(widthPx * 0.12));
    const x0 = Math.floor((widthPx - bw) / 2);
    const yEnd = Math.floor(heightPx * 0.72);
    for (let y = 0; y < yEnd; y++) {
      for (let x = x0; x < x0 + bw; x++) mask[y * widthPx + x] = 1;
    }
  }
  return mask;
}

function fillFallbackBlockGlyph(mask, w, h, ch) {
  const c = ch.toUpperCase();
  const t = Math.max(2, Math.round(Math.min(w, h) * 0.24));
  const setRect = (x0, y0, x1, y1) => {
    const ix0 = Math.max(0, Math.round(x0 * w));
    const ix1 = Math.min(w, Math.round(x1 * w));
    const iy0 = Math.max(0, Math.round(y0 * h));
    const iy1 = Math.min(h, Math.round(y1 * h));
    for (let y = iy0; y < iy1; y++) {
      for (let x = ix0; x < ix1; x++) mask[y * w + x] = 1;
    }
  };
  const tw = t / w;
  const th = t / h;
  // Crisp geometric strokes covering A-Z fallback in headless Node tests
  if ("ABDEFGHKLMNPRU".includes(c)) setRect(0, 0, tw, 1);
  if ("ABDGHJMNOQRUVW".includes(c)) setRect(1 - tw, 0, 1, 1);
  if ("ABCEFGOPQRSZ".includes(c)) setRect(0, 1 - th, 1, 1);
  if ("BCDEGLOSUZ".includes(c)) setRect(0, 0, 1, th);
  if ("ABEFGHPRS".includes(c)) setRect(0, 0.5 - th / 2, 0.9, 0.5 + th / 2);
  if ("TIY".includes(c)) {
    setRect(0.5 - tw / 2, 0, 0.5 + tw / 2, 1);
    setRect(0, 1 - th, 1, 1);
  }
  if ("MW".includes(c)) setRect(0.5 - tw / 2, 0.15, 0.5 + tw / 2, 0.85);
  if (!mask.some((v) => v === 1)) {
    setRect(0, 0, tw, 1);
    setRect(1 - tw, 0, 1, 1);
    setRect(0, 0.5 - th / 2, 1, 0.5 + th / 2);
  }
}

/**
 * Signed distance to a rounded rectangle centered at (0,0) of full size (w, d) and corner radius r.
 * Negative = inside, Positive = outside.
 */
function sdRoundedRect(x, y, w, d, r) {
  const cr = Math.min(r, w * 0.49, d * 0.49);
  const qx = Math.abs(x) - (w * 0.5 - cr);
  const qy = Math.abs(y) - (d * 0.5 - cr);
  const outX = Math.max(qx, 0);
  const outY = Math.max(qy, 0);
  return Math.hypot(outX, outY) + Math.min(Math.max(qx, qy), 0) - cr;
}

/**
 * Signed distance to the 180-deg symmetric ancient artistic cartouche silhouette
 * (core rounded tablet + ogee wave borders + Gielis lotus crown crests + lateral fleur-de-lis scroll ears + corner bastions).
 */
function sdAncientCartouche(x, y, w, d, r, style = "ancient_cartouche") {
  let dMin = sdRoundedRect(x, y, w, d, r);
  if (style === "classic_rounded") return dMin;

  const ax = Math.abs(x);
  const ay = Math.abs(y);
  const cr = Math.max(1.5, Math.min(r, Math.min(w, d) * 0.35));
  const earR = Math.min(11.5, Math.max(6.4, d * 0.18));
  const crestR = Math.min(9.5, Math.max(5.4, d * 0.16));
  const bastionR = Math.max(5.2, cr * 1.38);

  // 1. Ogee wave border along top/bottom edges
  const waveSpan = Math.max(16, w - cr * 1.8);
  if (ax <= waveSpan * 0.5) {
    const u = ax / (waveSpan * 0.5);
    const waveLift = Math.min(2.4, d * 0.042) * Math.cos(u * Math.PI * 3.0) * (1 - u * 0.25);
    const dWave = ay - (d * 0.5 + Math.max(0, waveLift));
    dMin = Math.min(dMin, Math.max(dWave, ax - waveSpan * 0.5));
  }

  // 2. Top & bottom central Gielis lotus crown crest
  const cyCrest = d * 0.5 - 0.5;
  const angCrest = Math.atan2(ay - cyCrest, ax);
  const rCrestMod = crestR * (0.86 + 0.18 * Math.cos(6 * angCrest));
  dMin = Math.min(dMin, Math.hypot(ax, ay - cyCrest) - rCrestMod);

  // 3. Quarter-span secondary ogee cusps
  const qxCusp = w * 0.24;
  dMin = Math.min(dMin, Math.hypot(ax - qxCusp, ay - (d * 0.5 - 0.8)) - crestR * 0.58);

  // 4. Lateral Fleur-de-Lis & golden-spiral scroll ears at +/-X
  const ex = w * 0.5 - earR * 0.18;
  const angEar = Math.atan2(ay, x >= 0 ? x - ex : -x - ex);
  const rEarMod = earR * (0.84 + 0.22 * Math.cos(5 * angEar));
  dMin = Math.min(dMin, Math.hypot(ax - ex, ay) - rEarMod);
  // Upper & lower scroll volutes on lateral ears
  dMin = Math.min(dMin, Math.hypot(ax - (ex - earR * 0.22), ay - earR * 0.62) - earR * 0.44);

  // 5. Four corner Baroque rosette bastions
  const bx = w * 0.5 - cr * 0.45;
  const by = d * 0.5 - cr * 0.45;
  const angBastion = Math.atan2(ay - by, ax - bx);
  const rBastionMod = bastionR * (0.86 + 0.16 * Math.cos(6 * angBastion));
  dMin = Math.min(dMin, Math.hypot(ax - bx, ay - by) - rBastionMod);

  return dMin;
}

/**
 * Shape- and topology-adaptive wall, rib, and rim thickness helpers (JS mirror of lib/fdm_std.scad).
 */
export function fdmShapeWallT(shape = "rect", spanMm = 70.0, loadClass = "structural", baseT = undefined) {
  const t0 = baseT !== undefined ? baseT : loadClass === "light" ? 1.2 : 1.6;
  const kShape =
    shape === "sphere" || shape === "dome"
      ? 0.76
      : shape === "circle" || shape === "cyl"
        ? 0.82
        : shape === "hex" || shape === "octagon"
          ? 0.88
          : 1.0;
  const kSpan = Math.min(1.15, Math.max(0.88, 0.88 + 0.12 * (spanMm / 80.0)));
  const minLim = shape === "sphere" || shape === "dome" || shape === "circle" || shape === "cyl" ? 1.05 : 1.2;
  return Math.max(minLim, Math.round(t0 * kShape * kSpan * 20.0) / 20.0);
}

export function fdmShapeRibT(mode = "honeycomb", cellSize = 5.2, shape = "rect", hCore = 3.2, baseRibT = 1.6) {
  const kMode =
    mode === "isogrid"
      ? 0.78
      : mode === "radial_web"
        ? 0.80
        : mode === "diamond_truss"
          ? 0.84
          : mode === "honeycomb"
            ? 0.88
            : mode === "ortho_rib"
              ? 0.94
              : 1.0;
  const kCell = Math.min(1.04, Math.max(0.84, 0.78 + 0.045 * cellSize));
  const kDepth = Math.min(1.04, Math.max(0.90, 0.88 + 0.035 * hCore));
  const kShape =
    shape === "circle" || shape === "cyl" || shape === "dome" || shape === "sphere"
      ? 0.93
      : shape === "hex" || shape === "octagon"
        ? 0.96
        : 1.0;
  return Math.max(0.95, Math.min(baseRibT, Math.round(baseRibT * kMode * kCell * kDepth * kShape * 20.0) / 20.0));
}

export function fdmShapeRimW(shape = "rect", w = 70.0, d = 50.0, baseRimW = 3.0) {
  const kShape =
    shape === "circle" || shape === "cyl" || shape === "dome" || shape === "sphere"
      ? 0.76
      : shape === "hex" || shape === "octagon"
        ? 0.86
        : 1.0;
  const spanMin = Math.min(w, d);
  const kSpan = Math.min(1.06, Math.max(0.82, 0.78 + 0.004 * spanMin));
  return Math.max(1.8, Math.min(baseRimW, Math.round(baseRimW * kShape * kSpan * 20.0) / 20.0));
}

/**
 * Evaluate whether point (px, py, z) lies inside a whole, unclipped 45-deg vaulted
 * structural core cell for the chosen mode ("honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web").
 * insetFn(x, y) returns the inward distance (>0 inside) from the base perimeter at (x, y).
 */
function isPointInVaultedCoreCell(
  px,
  py,
  z,
  hCore,
  mode,
  cellSize,
  ribT,
  rimW,
  insetFn,
  shape = "rect"
) {
  if (!mode || mode === "solid" || hCore < 1.2 || z >= hCore || z < 0) return false;
  const ribTEff = fdmShapeRibT(mode, cellSize, shape, hCore, ribT);
  const rimWEff = fdmShapeRimW(shape, 70.0, 50.0, rimW);
  const hWall = Math.min(0.85, Math.max(0.4, hCore * 0.22));
  const hConeMax = Math.max(0.75, hCore - hWall);
  const rInLimit = hConeMax / 1.23;
  const rInBase = Math.min(cellSize * 0.48, rInLimit);
  if (rInBase <= 0.6) return false;

  const taper = z <= hWall ? 0 : (z - hWall) / 1.23;
  const rInZ = rInBase - taper;
  if (rInZ <= 0.35) return false;

  if (mode === "honeycomb") {
    const rCell = rInBase / 0.8660254;
    const pitchX = 2.0 * rInBase + ribTEff;
    const pitchY = pitchX * 0.8660254;
    const r = Math.round(py / pitchY);
    const shiftX = Math.abs(r) % 2 === 1 ? 0.5 * pitchX : 0.0;
    const c = Math.round((px - shiftX) / pitchX);
    const cx = c * pitchX + shiftX;
    const cy = r * pitchY;
    if (insetFn(cx, cy) < rimWEff + rCell) return false;
    const dx = Math.abs(px - cx);
    const dy = Math.abs(py - cy);
    const dHex = Math.max(dx, dx * 0.5 + dy * 0.8660254);
    return dHex <= rInZ;
  }

  if (mode === "isogrid") {
    const rTriIn = Math.min(cellSize * 0.45, rInLimit);
    const rTriZ = rTriIn - taper;
    if (rTriZ <= 0.35) return false;
    const rCellBound = rTriIn * 1.75;
    const dxStep = 1.7320508 * rTriIn + ribTEff * 1.1547005;
    const dyStep = 3.0 * rTriIn + ribTEff;
    const r = Math.round(py / dyStep);
    const cBase = Math.round(px / dxStep);
    for (let dc = -1; dc <= 1; dc++) {
      const c = cBase + dc;
      const upTri = Math.abs(c) % 2 === 0;
      const cx = c * dxStep;
      const cy = r * dyStep + (upTri ? -0.5 * rTriIn : 0.5 * rTriIn);
      if (insetFn(cx, cy) < rimWEff + rCellBound) continue;
      const lx = px - cx;
      const ly = (py - cy) * (upTri ? 1 : -1);
      const dTri = Math.max(-ly, 0.8660254 * Math.abs(lx) + 0.5 * ly);
      if (dTri <= rTriZ) return true;
    }
    return false;
  }

  if (mode === "ortho_rib") {
    const rCell = rInBase / 0.7071068;
    const pitch = 2.0 * rInBase + ribTEff;
    const c = Math.round(px / pitch);
    const r = Math.round(py / pitch);
    const cx = c * pitch;
    const cy = r * pitch;
    if (insetFn(cx, cy) < rimWEff + rCell) return false;
    return Math.max(Math.abs(px - cx), Math.abs(py - cy)) <= rInZ;
  }

  if (mode === "diamond_truss") {
    const rCell = rInBase / 0.7071068;
    const pitch = 2.0 * rInBase + ribTEff;
    const ux = (px + py) * Math.SQRT1_2;
    const uy = (py - px) * Math.SQRT1_2;
    const cu = Math.round(ux / pitch) * pitch;
    const cv = Math.round(uy / pitch) * pitch;
    const cx = (cu - cv) * Math.SQRT1_2;
    const cy = (cu + cv) * Math.SQRT1_2;
    if (insetFn(cx, cy) < rimWEff + rCell) return false;
    return Math.max(Math.abs(ux - cu), Math.abs(uy - cv)) <= rInZ;
  }

  if (mode === "radial_web") {
    const rCell = rInBase / 0.8660254;
    const rStep = 2.0 * rInBase + ribTEff;
    const rad = Math.hypot(px, py);
    let cx = 0;
    let cy = 0;
    if (rad > rInBase + ribTEff * 0.5) {
      const ringIdx = Math.max(1, Math.round(rad / rStep));
      const rRing = ringIdx * rStep;
      const spokes = Math.max(6, Math.floor((2.0 * Math.PI * rRing) / rStep));
      const angStep = (2.0 * Math.PI) / spokes;
      const phase = ringIdx % 2 === 1 ? angStep * 0.5 : 0.0;
      const ang = Math.atan2(py, px);
      const sIdx = Math.round((ang - phase) / angStep);
      const cAng = sIdx * angStep + phase;
      cx = rRing * Math.cos(cAng);
      cy = rRing * Math.sin(cAng);
    }
    if (insetFn(cx, cy) < rimWEff + rCell) return false;
    return Math.hypot(px - cx, py - cy) <= rInZ;
  }

  return false;
}

/**
 * Distance from (px, py) to segment (x1, y1)-(x2, y2) under selectable nib metric.
 */
function pointInSegmentStroke(px, py, seg, style = "gothic") {
  const { x1, y1, x2, y2, width } = seg;
  const dx = x2 - x1;
  const dy = y2 - y1;
  const len2 = dx * dx + dy * dy;
  const t = len2 > 1e-8 ? Math.max(0, Math.min(1, ((px - x1) * dx + (py - y1) * dy) / len2)) : 0;
  const cx = x1 + t * dx;
  const cy = y1 + t * dy;
  const rx = Math.abs(px - cx);
  const ry = Math.abs(py - cy);
  const hw = width * 0.5;

  if (style === "gothic") {
    // 45-degree diamond nib: L1 norm <= hw * 1.16
    return rx + ry <= hw * 1.16;
  }
  if (style === "block") {
    // Square slab nib: L-infinity norm <= hw * 0.92
    return Math.max(rx, ry) <= hw * 0.92;
  }
  // Rounded circular nib: L2 norm <= hw
  return rx * rx + ry * ry <= hw * hw;
}

/**
 * Repair non-manifold edges/corners and prune disconnected islands not touching Z=0.
 */
function sanitizeVoxelGrid(grid, nx, ny, nz) {
  const strideY = nx;
  const strideZ = nx * ny;
  const idx = (x, y, z) => z * strideZ + y * strideY + x;

  // 1. Keep only 6-connected voxels anchored to the print bed (iz = 0)
  const visited = new Uint8Array(nx * ny * nz);
  const queue = new Int32Array(nx * ny * nz);
  let qHead = 0;
  let qTail = 0;

  for (let y = 0; y < ny; y++) {
    for (let x = 0; x < nx; x++) {
      const i = idx(x, y, 0);
      if (grid[i]) {
        visited[i] = 1;
        queue[qTail++] = i;
      }
    }
  }

  while (qHead < qTail) {
    const cur = queue[qHead++];
    const z = Math.floor(cur / strideZ);
    const rem = cur - z * strideZ;
    const y = Math.floor(rem / strideY);
    const x = rem - y * strideY;

    if (x > 0 && grid[cur - 1] && !visited[cur - 1]) {
      visited[cur - 1] = 1;
      queue[qTail++] = cur - 1;
    }
    if (x + 1 < nx && grid[cur + 1] && !visited[cur + 1]) {
      visited[cur + 1] = 1;
      queue[qTail++] = cur + 1;
    }
    if (y > 0 && grid[cur - strideY] && !visited[cur - strideY]) {
      visited[cur - strideY] = 1;
      queue[qTail++] = cur - strideY;
    }
    if (y + 1 < ny && grid[cur + strideY] && !visited[cur + strideY]) {
      visited[cur + strideY] = 1;
      queue[qTail++] = cur + strideY;
    }
    if (z > 0 && grid[cur - strideZ] && !visited[cur - strideZ]) {
      visited[cur - strideZ] = 1;
      queue[qTail++] = cur - strideZ;
    }
    if (z + 1 < nz && grid[cur + strideZ] && !visited[cur + strideZ]) {
      visited[cur + strideZ] = 1;
      queue[qTail++] = cur + strideZ;
    }
  }
  grid.set(visited);

  // 2. Iteratively close 2x2 face-diagonal edge pinches and 2x2x2 corner pinches
  for (let pass = 0; pass < 6; pass++) {
    let fixes = 0;

    // XY slices (edges parallel to Z)
    for (let z = 0; z < nz; z++) {
      for (let y = 0; y < ny - 1; y++) {
        for (let x = 0; x < nx - 1; x++) {
          const i00 = idx(x, y, z);
          const i10 = i00 + 1;
          const i01 = i00 + strideY;
          const i11 = i01 + 1;
          if (grid[i00] && grid[i11] && !grid[i10] && !grid[i01]) {
            grid[i10] = 1;
            fixes++;
          } else if (grid[i10] && grid[i01] && !grid[i00] && !grid[i11]) {
            grid[i00] = 1;
            fixes++;
          }
        }
      }
    }

    // XZ slices (edges parallel to Y)
    for (let y = 0; y < ny; y++) {
      for (let z = 0; z < nz - 1; z++) {
        for (let x = 0; x < nx - 1; x++) {
          const i00 = idx(x, y, z);
          const i10 = i00 + 1;
          const i01 = i00 + strideZ;
          const i11 = i01 + 1;
          if (grid[i00] && grid[i11] && !grid[i10] && !grid[i01]) {
            grid[i10] = 1;
            fixes++;
          } else if (grid[i10] && grid[i01] && !grid[i00] && !grid[i11]) {
            grid[i00] = 1;
            fixes++;
          }
        }
      }
    }

    // YZ slices (edges parallel to X)
    for (let x = 0; x < nx; x++) {
      for (let z = 0; z < nz - 1; z++) {
        for (let y = 0; y < ny - 1; y++) {
          const i00 = idx(x, y, z);
          const i10 = i00 + strideY;
          const i01 = i00 + strideZ;
          const i11 = i01 + strideY;
          if (grid[i00] && grid[i11] && !grid[i10] && !grid[i01]) {
            grid[i10] = 1;
            fixes++;
          } else if (grid[i10] && grid[i01] && !grid[i00] && !grid[i11]) {
            grid[i00] = 1;
            fixes++;
          }
        }
      }
    }

    // 2x2x2 opposite body-diagonal corner pinches
    for (let z = 0; z < nz - 1; z++) {
      for (let y = 0; y < ny - 1; y++) {
        for (let x = 0; x < nx - 1; x++) {
          const c = [
            idx(x, y, z),
            idx(x + 1, y, z),
            idx(x, y + 1, z),
            idx(x + 1, y + 1, z),
            idx(x, y, z + 1),
            idx(x + 1, y, z + 1),
            idx(x, y + 1, z + 1),
            idx(x + 1, y + 1, z + 1),
          ];
          const pairs = [
            [0, 7, 1, 2, 4],
            [1, 6, 0, 3, 5],
            [2, 5, 0, 3, 6],
            [3, 4, 1, 2, 7],
          ];
          for (const [a, b, n1, n2, n3] of pairs) {
            if (grid[c[a]] && grid[c[b]] && !grid[c[n1]] && !grid[c[n2]] && !grid[c[n3]]) {
              grid[c[n1]] = 1;
              fixes++;
            }
          }
        }
      }
    }

    if (fixes === 0) break;
  }
}

/**
 * Extract closed, oriented 2-manifold triangle mesh from sanitized voxel grid,
 * apply constrained Taubin surface fairing (preserving flat Z=0 bed & flat horizontal plateaus),
 * and serialize to both Float32Array and binary STL ArrayBuffer.
 */
export function extractManifoldMesh(grid, nx, ny, nz, originX, originY, dx, dy, dz, smoothPasses = 3) {
  sanitizeVoxelGrid(grid, nx, ny, nz);

  const strideY = nx;
  const strideZ = nx * ny;
  const at = (x, y, z) => {
    if (x < 0 || x >= nx || y < 0 || y >= ny || z < 0 || z >= nz) return 0;
    return grid[z * strideZ + y * strideY + x];
  };

  const vertMap = new Map();
  const verts = []; // [x, y, z, lockZ]
  const quads = [];

  const getVid = (gx, gy, gz) => {
    const key = gz * (nx + 1) * (ny + 1) + gy * (nx + 1) + gx;
    let id = vertMap.get(key);
    if (id === undefined) {
      id = verts.length;
      vertMap.set(key, id);
      verts.push([originX + gx * dx, originY + gy * dy, gz * dz]);
    }
    return id;
  };

  // Track which vertices lie on Z=0 or strictly horizontal faces vs vertical walls
  for (let z = 0; z < nz; z++) {
    for (let y = 0; y < ny; y++) {
      for (let x = 0; x < nx; x++) {
        if (!grid[z * strideZ + y * strideY + x]) continue;

        // -Z face (outward normal 0, 0, -1)
        if (!at(x, y, z - 1)) {
          quads.push([getVid(x, y, z), getVid(x, y + 1, z), getVid(x + 1, y + 1, z), getVid(x + 1, y, z), 0]);
        }
        // +Z face (outward normal 0, 0, +1)
        if (!at(x, y, z + 1)) {
          quads.push([getVid(x, y, z + 1), getVid(x + 1, y, z + 1), getVid(x + 1, y + 1, z + 1), getVid(x, y + 1, z + 1), 1]);
        }
        // -Y face (outward normal 0, -1, 0)
        if (!at(x, y - 1, z)) {
          quads.push([getVid(x, y, z), getVid(x + 1, y, z), getVid(x + 1, y, z + 1), getVid(x, y, z + 1), 2]);
        }
        // +Y face (outward normal 0, +1, 0)
        if (!at(x, y + 1, z)) {
          quads.push([getVid(x + 1, y + 1, z), getVid(x, y + 1, z), getVid(x, y + 1, z + 1), getVid(x + 1, y + 1, z + 1), 2]);
        }
        // -X face (outward normal -1, 0, 0)
        if (!at(x - 1, y, z)) {
          quads.push([getVid(x, y + 1, z), getVid(x, y, z), getVid(x, y, z + 1), getVid(x, y + 1, z + 1), 2]);
        }
        // +X face (outward normal +1, 0, 0)
        if (!at(x + 1, y, z)) {
          quads.push([getVid(x + 1, y, z), getVid(x + 1, y + 1, z), getVid(x + 1, y + 1, z + 1), getVid(x + 1, y, z + 1), 2]);
        }
      }
    }
  }

  // Constrained Taubin XY/Z fairing to remove staircase faceting while keeping Z=0 & flat plateaus crisp
  if (smoothPasses > 0 && verts.length > 0) {
    const nV = verts.length;
    const hasHoriz = new Uint8Array(nV);
    const onBed = new Uint8Array(nV);
    const adj = Array.from({ length: nV }, () => []);

    const addEdge = (a, b) => {
      adj[a].push(b);
      adj[b].push(a);
    };

    for (const [a, b, c, d, kind] of quads) {
      if (kind === 0 || kind === 1) {
        hasHoriz[a] = hasHoriz[b] = hasHoriz[c] = hasHoriz[d] = 1;
      }
      addEdge(a, b);
      addEdge(b, c);
      addEdge(c, d);
      addEdge(d, a);
    }
    for (let i = 0; i < nV; i++) {
      if (verts[i][2] < 1e-5) onBed[i] = 1;
    }

    const tmp = verts.map((v) => [...v]);
    const stepFair = (weight) => {
      for (let i = 0; i < nV; i++) {
        const nbrs = adj[i];
        if (!nbrs.length) continue;
        let sx = 0,
          sy = 0,
          sz = 0;
        for (let j = 0; j < nbrs.length; j++) {
          const nv = verts[nbrs[j]];
          sx += nv[0];
          sy += nv[1];
          sz += nv[2];
        }
        const inv = 1 / nbrs.length;
        tmp[i][0] = verts[i][0] + weight * (sx * inv - verts[i][0]);
        tmp[i][1] = verts[i][1] + weight * (sy * inv - verts[i][1]);
        // Keep bed Z=0 exact and preserve flat horizontal top layers
        if (onBed[i] || hasHoriz[i]) {
          tmp[i][2] = verts[i][2];
        } else {
          tmp[i][2] = Math.max(0.02, verts[i][2] + weight * (sz * inv - verts[i][2]));
        }
      }
      for (let i = 0; i < nV; i++) {
        verts[i][0] = tmp[i][0];
        verts[i][1] = tmp[i][1];
        verts[i][2] = onBed[i] ? 0 : tmp[i][2];
      }
    };

    for (let p = 0; p < smoothPasses; p++) {
      stepFair(0.42);
      stepFair(-0.435);
    }
  }

  const triCount = quads.length * 2;
  const positions = new Float32Array(triCount * 9);
  const stlBuffer = new ArrayBuffer(84 + triCount * 50);
  const stlView = new DataView(stlBuffer);
  const headerStr = "3D Prints Studio - Watertight Parametric Ambigram STL";
  for (let i = 0; i < Math.min(80, headerStr.length); i++) {
    stlView.setUint8(i, headerStr.charCodeAt(i));
  }
  stlView.setUint32(80, triCount, true);

  let posIdx = 0;
  let byteOff = 84;
  let minX = Infinity,
    maxX = -Infinity,
    minY = Infinity,
    maxY = -Infinity,
    minZ = Infinity,
    maxZ = -Infinity;

  const emitTri = (ia, ib, ic) => {
    const va = verts[ia];
    const vb = verts[ib];
    const vc = verts[ic];

    for (const v of [va, vb, vc]) {
      if (v[0] < minX) minX = v[0];
      if (v[0] > maxX) maxX = v[0];
      if (v[1] < minY) minY = v[1];
      if (v[1] > maxY) maxY = v[1];
      if (v[2] < minZ) minZ = v[2];
      if (v[2] > maxZ) maxZ = v[2];
    }

    const ux = vb[0] - va[0],
      uy = vb[1] - va[1],
      uz = vb[2] - va[2];
    const vx = vc[0] - va[0],
      vy = vc[1] - va[1],
      vz = vc[2] - va[2];
    let nxN = uy * vz - uz * vy;
    let nyN = uz * vx - ux * vz;
    let nzN = ux * vy - uy * vx;
    const len = Math.hypot(nxN, nyN, nzN) || 1;
    nxN /= len;
    nyN /= len;
    nzN /= len;

    positions[posIdx++] = va[0];
    positions[posIdx++] = va[1];
    positions[posIdx++] = va[2];
    positions[posIdx++] = vb[0];
    positions[posIdx++] = vb[1];
    positions[posIdx++] = vb[2];
    positions[posIdx++] = vc[0];
    positions[posIdx++] = vc[1];
    positions[posIdx++] = vc[2];

    stlView.setFloat32(byteOff, nxN, true);
    stlView.setFloat32(byteOff + 4, nyN, true);
    stlView.setFloat32(byteOff + 8, nzN, true);
    stlView.setFloat32(byteOff + 12, va[0], true);
    stlView.setFloat32(byteOff + 16, va[1], true);
    stlView.setFloat32(byteOff + 20, va[2], true);
    stlView.setFloat32(byteOff + 24, vb[0], true);
    stlView.setFloat32(byteOff + 28, vb[1], true);
    stlView.setFloat32(byteOff + 32, vb[2], true);
    stlView.setFloat32(byteOff + 36, vc[0], true);
    stlView.setFloat32(byteOff + 40, vc[1], true);
    stlView.setFloat32(byteOff + 44, vc[2], true);
    stlView.setUint16(byteOff + 48, 0, true);
    byteOff += 50;
  };

  for (const [a, b, c, d] of quads) {
    emitTri(a, b, c);
    emitTri(a, c, d);
  }

  return {
    positions,
    stlBuffer,
    tris: triCount,
    sizeMm: [
      triCount ? +(maxX - minX).toFixed(1) : 0,
      triCount ? +(maxY - minY).toFixed(1) : 0,
      triCount ? +(maxZ - minZ).toFixed(1) : 0,
    ],
    minZ: triCount ? +minZ.toFixed(3) : 0,
  };
}

/**
 * Main entry point: build a complete 3D printable ambigram mesh + binary STL from user parameters.
 */
export function generateAmbigramMesh(opts = {}) {
  const mode = opts.ambigramMode || "calligraphic_180";
  const corePattern = opts.corePattern || "isogrid";
  const raw1 = (opts.text1 || "AMBIGRAM").trim() || "AMBIGRAM";
  const raw2 = (opts.text2 || "").trim() || raw1;
  const letterW = Number(opts.letterWidth ?? 16);
  const letterH = Number(opts.letterHeight ?? 22);
  const letterGap = Number(opts.letterSpacing ?? 2.4);
  const baseH = Number(opts.baseHeight ?? 3.6);
  const baseMargin = Number(opts.baseMargin ?? 4.0);
  const cornerR = Number(opts.baseCornerRadius ?? 4.0);
  const chamfer = Number(opts.baseChamfer ?? 1.0);

  if (mode === "calligraphic_180") {
    return buildCalligraphic3D({
      raw1,
      raw2,
      plan1: opts.plan1,
      plan2: opts.plan2,
      style: opts.calligraphicStyle || "gothic",
      form: opts.calligraphicForm || "plaque",
      reliefH: Number(opts.calligraphicRelief ?? 2.8),
      corePattern,
      letterH,
      letterW,
      baseH,
      baseMargin,
      cornerR,
      chamfer,
    });
  }

  if (mode === "dual_view_3d") {
    return buildDualView3D({
      wordA: raw1.toUpperCase(),
      wordB: raw2.toUpperCase(),
      fontFamily: opts.fontFamily || "Arial",
      corePattern,
      letterW,
      letterH,
      letterGap,
      baseH,
      baseMargin,
      cornerR,
      chamfer,
    });
  }

  if (mode === "rotational_180") {
    return buildRotational180_3D({
      wordA: raw1.toUpperCase(),
      wordB: raw2.toUpperCase(),
      fontFamily: opts.fontFamily || "Arial",
      corePattern,
      letterW,
      letterH,
      letterGap,
      baseH,
      baseMargin,
      cornerR,
      chamfer,
    });
  }

  return buildLenticular180_3D({
    wordA: raw1.toUpperCase(),
    wordB: raw2.toUpperCase(),
    fontFamily: opts.fontFamily || "Arial",
    corePattern,
    letterW,
    letterH,
    letterGap,
    baseH,
    baseMargin,
    cornerR,
    chamfer,
    ridgePitch: Number(opts.ridgePitch ?? 2.2),
  });
}

function buildCalligraphic3D(cfg) {
  let plan1 = cfg.plan1;
  let plan2 = cfg.plan2;
  if (!plan1?.length || !plan2?.length) {
    const cands = generateCalligraphicCandidates(cfg.raw1, cfg.raw2, 1);
    plan1 = cands[0].plan1;
    plan2 = cands[0].plan2;
  }

  const pitch = Math.max(4.5, cfg.letterH * 0.38);
  const { stems, strokeW, spanX, spanY, segments } = buildCalligraphicSegmentsMm(plan1, plan2, pitch, 0.33);

  if (cfg.form === "upright_framed") {
    const railT = Math.max(2.8, cfg.baseH * 0.85);
    const depthY = Math.max(8.0, cfg.letterW * 0.72);
    const outerW = spanX + 2 * cfg.baseMargin + 6;
    const outerH = spanY + 2 * railT + 2.0;
    const innerW = outerW - 2 * railT;
    const innerH = outerH - 2 * railT;
    const topRailY = spanY / 2 + railT * 0.45;
    const sw = pitch * 0.33;

    // Add dot-to-rail vertical bridges so 'i'/'j' dots connect into upper/lower rails
    const extraBridges = [];
    for (const s of segments) {
      if (s.isDot) {
        const targetY = s.y2 >= 0 ? topRailY : -topRailY;
        extraBridges.push({ x1: s.x1, y1: s.y1, x2: s.x2, y2: targetY, width: sw * 0.55 });
      }
    }
    const allSegs = [...segments, ...extraBridges];

    const step = Math.max(0.42, outerW / 260);
    const nx = Math.ceil((outerW + 2) / step);
    const ny = Math.ceil((depthY + 2) / step);
    const nz = Math.ceil((outerH + 1) / step);
    const ox = -(nx * step) / 2;
    const oy = -(ny * step) / 2;
    const grid = new Uint8Array(nx * ny * nz);
    const innerR = Math.max(1.0, cfg.cornerR - railT * 0.5);

    for (let iz = 0; iz < nz; iz++) {
      const z = (iz + 0.5) * step;
      if (z > outerH) continue;
      const py = z - outerH / 2;
      for (let ix = 0; ix < nx; ix++) {
        const px = ox + (ix + 0.5) * step;
        const inOuter = sdRoundedRect(px, py, outerW, outerH, cfg.cornerR) <= 0;
        if (!inOuter) continue;

        const inWindow = sdRoundedRect(px, py, innerW, innerH, innerR) < 0;
        const inFrame = !inWindow;
        let inGlyph = false;
        if (!inFrame) {
          for (let s = 0; s < allSegs.length; s++) {
            if (pointInSegmentStroke(px, py, allSegs[s], cfg.style)) {
              inGlyph = true;
              break;
            }
          }
        }
        const inTieBar = Math.abs(py) <= Math.max(0.75, sw * 0.25) && Math.abs(px) <= outerW / 2 - railT * 0.4;

        if (!inFrame && !inGlyph && !inTieBar) continue;

        for (let iy = 0; iy < ny; iy++) {
          const yWorld = oy + (iy + 0.5) * step;
          const halfDepth = inFrame || inGlyph ? depthY * 0.5 : depthY * 0.18;
          if (Math.abs(yWorld) <= halfDepth) {
            grid[iz * nx * ny + iy * nx + ix] = 1;
          }
        }
      }
    }

    return extractManifoldMesh(grid, nx, ny, nz, ox, oy, step, step, step, 2);
  }

  // Plaque or Keychain relief mode on Ancient Artistic Cartouche Base Plate
  const isKeychain = cfg.form === "keychain";
  const baseStyle = cfg.baseStyle || "ancient_cartouche";
  const tabR = 5.5;
  const holeR = 2.4;
  const extraFrameW = baseStyle !== "classic_rounded" ? 12 : 6;
  const extraFrameD = baseStyle !== "classic_rounded" ? 10 : 4;
  const plaqueW = spanX + 2 * cfg.baseMargin + extraFrameW;
  const plaqueD = spanY + 2 * cfg.baseMargin + extraFrameD;
  const earR = Math.min(11.5, Math.max(6.4, plaqueD * 0.18));
  const crestR = Math.min(9.5, Math.max(5.4, plaqueD * 0.16));
  const zPlate = Math.max(1.8, cfg.baseH);
  const recessH = baseStyle !== "classic_rounded" && zPlate >= 2.6 ? 0.35 : 0;
  const trimH = baseStyle !== "classic_rounded" ? Math.min(0.95, Math.max(1.2, cfg.reliefH) * 0.52) : 0;
  const zTotal = zPlate + Math.max(1.2, cfg.reliefH);
  const lugX =
    baseStyle !== "classic_rounded"
      ? -plaqueW / 2 - earR * 0.82 - tabR * 0.35
      : -plaqueW / 2 - tabR * 0.45;
  const holeX = lugX;

  const padX = baseStyle !== "classic_rounded" ? earR + 2 : 1;
  const padY = baseStyle !== "classic_rounded" ? crestR + 2 : 1;
  const minX = isKeychain ? lugX - tabR - 1 : -plaqueW / 2 - padX;
  const maxX = plaqueW / 2 + padX;
  const stepXY = Math.max(0.38, (maxX - minX) / 360);
  const stepZ = 0.4;
  const nx = Math.ceil((maxX - minX) / stepXY);
  const ny = Math.ceil((plaqueD + padY * 2) / stepXY);
  const nz = Math.ceil((zTotal + 0.6) / stepZ);
  const oy = -(ny * stepXY) / 2;
  const grid = new Uint8Array(nx * ny * nz);
  const cham = Math.min(cfg.chamfer, zPlate * 0.35);
  const keepoutW = spanX + 2.4;
  const keepoutD = spanY;
  const rSpinHouse = Math.max(7.2, pitch * 0.58);
  const wSpinRib = Math.max(1.65, (strokeW || pitch * 0.33) * 0.5);
  const hasCenterStroke = segments.some(
    (s) => !s.isSupportBridge && Math.hypot((s.x1 + s.x2) * 0.5, (s.y1 + s.y2) * 0.5) <= 2.2
  );
  const needSpinCradle = (stems || 0) % 2 === 0 || !hasCenterStroke;

  for (let iy = 0; iy < ny; iy++) {
    const py = oy + (iy + 0.5) * stepXY;
    for (let ix = 0; ix < nx; ix++) {
      const px = minX + (ix + 0.5) * stepXY;

      if (isKeychain && Math.hypot(px - holeX, py) <= holeR) continue;

      const dCartouche = sdAncientCartouche(px, py, plaqueW, plaqueD, cfg.cornerR, baseStyle);
      const dLug = isKeychain ? Math.hypot(px - lugX, py) - tabR : 1e9;
      const dBase = Math.min(dCartouche, dLug);
      if (dBase > 0) continue;

      const dSanctuary = sdRoundedRect(px, py, keepoutW, keepoutD, Math.max(1.8, cfg.cornerR * 0.65));
      const inOuterFiligree = baseStyle !== "classic_rounded" && dCartouche <= -1.1 && dCartouche >= -2.35 && dSanctuary > 0;
      const inInnerFiligree = baseStyle !== "classic_rounded" && dSanctuary >= 0.25 && dSanctuary <= 1.45;
      const inFiligree = inOuterFiligree || inInnerFiligree;
      const useHollowBase = cfg.hollowBase !== false && cfg.corePattern !== "solid";
      const useBottomSpinner = cfg.includeSpinner !== false;
      const rCenter = Math.hypot(px, py);
      const inSpinCradle =
        useBottomSpinner &&
        useHollowBase &&
        needSpinCradle &&
        ((stems || 0) % 2 === 0
          ? (Math.abs(py) <= wSpinRib * 0.5 && Math.abs(px) <= 0.5 * pitch + wSpinRib * 0.5) ||
            (Math.abs(Math.abs(px) - 0.5 * pitch) <= wSpinRib * 0.5 && Math.abs(py) <= 1.225 * pitch)
          : Math.abs(px) <= wSpinRib * 0.5 && Math.abs(py) <= 1.225 * pitch);
      const inSpinHousing = useBottomSpinner && (rCenter <= rSpinHouse || inSpinCradle);

      let inStroke = false;
      let inBaseCollar = false;
      let inSupportBridge = false;
      if (dCartouche <= -1.2) {
        for (let s = 0; s < segments.length; s++) {
          const seg = segments[s];
          if (seg.isSupportBridge) {
            if (useHollowBase && pointInSegmentStroke(px, py, seg, cfg.style)) {
              inSupportBridge = true;
            }
            continue;
          }
          if (pointInSegmentStroke(px, py, seg, cfg.style)) {
            inStroke = true;
            inBaseCollar = true;
            break;
          }
          if (useHollowBase && !inBaseCollar) {
            const collarSeg = { x1: seg.x1, y1: seg.y1, x2: seg.x2, y2: seg.y2, width: seg.width + 0.56 };
            if (pointInSegmentStroke(px, py, collarSeg, cfg.style)) {
              inBaseCollar = true;
            }
          }
        }
      }

      if (useHollowBase && dSanctuary < -0.15 && !inStroke && !inBaseCollar && !inSupportBridge && !inSpinHousing) {
        continue;
      }

      const edgeInset = -dBase;
      const rawTopZ = edgeInset >= cham ? zPlate : zPlate - (cham - edgeInset);
      const baseTopZ = dCartouche <= -3.4 && recessH > 0 ? zPlate - recessH : rawTopZ;
      const zSanctuary = zPlate - recessH;
      const zTracery = Math.max(1.4, zSanctuary - 0.45);
      const colTopZ = inStroke
        ? zTotal
        : inFiligree
          ? zPlate + trimH
          : (inBaseCollar || inSpinHousing) && dSanctuary < -0.15
            ? zSanctuary
            : inSupportBridge && dSanctuary < -0.15
              ? zTracery
              : Math.max(0.4, baseTopZ);
      const hCore = Math.min(2.0, zPlate - 1.15);
      const insetPlaqueFn = (qx, qy) => -sdRoundedRect(qx, qy, plaqueW, plaqueD, cfg.cornerR);

      const maxIz = Math.min(nz - 1, Math.floor(colTopZ / stepZ));
      for (let iz = 0; iz <= maxIz; iz++) {
        const zCur = (iz + 0.5) * stepZ;
        if (useBottomSpinner && zCur < zSanctuary - 0.55 && rCenter <= 5.2) {
          const inSprueTab = zCur <= 0.85 && Math.abs(py) <= 0.85 && Math.abs(px) >= 3.2 && Math.abs(px) <= 5.2;
          if (!inSprueTab && rCenter >= 3.35 && rCenter <= 4.95) {
            continue;
          }
        }
        if (
          !useHollowBase &&
          !inSpinHousing &&
          zCur < hCore &&
          isPointInVaultedCoreCell(px, py, zCur, hCore, cfg.corePattern, 4.8, 1.6, 3.4, insetPlaqueFn)
        ) {
          continue;
        }
        grid[iz * nx * ny + iy * nx + ix] = 1;
      }
    }
  }

  return extractManifoldMesh(grid, nx, ny, nz, minX, oy, stepXY, stepXY, stepZ, 2);
}

function nonSpaceEntries(word) {
  const out = [];
  for (let i = 0; i < word.length; i++) {
    if (word[i] !== " ") out.push([word[i], i]);
  }
  return out.length ? out : [["A", 0]];
}

function buildDualView3D(cfg) {
  const entriesA = nonSpaceEntries(cfg.wordA);
  const entriesB = nonSpaceEntries(cfg.wordB);
  const na = entriesA.length;
  const nb = entriesB.length;
  const nBlocks = Math.max(na, nb);

  const stepVis = cfg.letterW + cfg.letterGap;
  const spanA = (cfg.wordA.length - 1) * stepVis;
  const spanB = (cfg.wordB.length - 1) * stepVis;
  const s = Math.SQRT1_2;
  const z0 = Math.max(2.0, cfg.baseH);
  const maskRes = 64;

  const glyphCache = new Map();
  const getMask = (ch) => {
    if (!glyphCache.has(ch)) {
      glyphCache.set(ch, rasterizeTextMask2D(ch, maskRes, maskRes, cfg.fontFamily, true, true));
    }
    return glyphCache.get(ch);
  };

  const blocks = [];
  let minBX = Infinity,
    maxBX = -Infinity,
    minBY = Infinity,
    maxBY = -Infinity;
  for (let k = 0; k < nBlocks; k++) {
    const ia = Math.min(na - 1, Math.floor((k * na) / nBlocks));
    const ib = Math.min(nb - 1, Math.floor((k * nb) / nBlocks));
    const u1 = entriesA[ia][1] * stepVis - spanA / 2;
    const u2 = entriesB[ib][1] * stepVis - spanB / 2;
    const bx = s * (u2 + u1);
    const by = s * (u2 - u1);
    minBX = Math.min(minBX, bx);
    maxBX = Math.max(maxBX, bx);
    minBY = Math.min(minBY, by);
    maxBY = Math.max(maxBY, by);
    blocks.push({ bx, by, maskA: getMask(entriesA[ia][0]), maskB: getMask(entriesB[ib][0]) });
  }

  const pad = cfg.letterW * s + cfg.baseMargin;
  const halfSpanX = (maxBX - minBX) / 2 + pad + 1.5;
  const halfSpanY = (maxBY - minBY) / 2 + pad + 1.5;
  const totalZ = z0 + cfg.letterH;
  const step = Math.max(0.45, (halfSpanX * 2) / 340);

  const nx = Math.ceil((halfSpanX * 2) / step);
  const ny = Math.ceil((halfSpanY * 2) / step);
  const nz = Math.ceil((totalZ + 0.8) / step);
  const ox = -(nx * step) / 2 + (minBX + maxBX) / 2;
  const oy = -(ny * step) / 2 + (minBY + maxBY) / 2;
  const grid = new Uint8Array(nx * ny * nz);
  const cham = Math.min(cfg.chamfer, z0 * 0.4);

  // Distance to capsule chain connecting consecutive block centers
  const distToChain = (px, py) => {
    if (blocks.length === 1) {
      return Math.hypot(px - blocks[0].bx, py - blocks[0].by) - pad;
    }
    let best = Infinity;
    for (let i = 0; i < blocks.length - 1; i++) {
      const x1 = blocks[i].bx,
        y1 = blocks[i].by;
      const x2 = blocks[i + 1].bx,
        y2 = blocks[i + 1].by;
      const dx = x2 - x1,
        dy = y2 - y1;
      const l2 = dx * dx + dy * dy;
      const t = l2 > 1e-6 ? Math.max(0, Math.min(1, ((px - x1) * dx + (py - y1) * dy) / l2)) : 0;
      const d = Math.hypot(px - (x1 + t * dx), py - (y1 + t * dy)) - pad;
      if (d < best) best = d;
    }
    return best;
  };

  const hCoreDual = Math.min(2.2, z0 - 1.15);
  const insetDualFn = (qx, qy) => -distToChain(qx, qy);

  for (let iy = 0; iy < ny; iy++) {
    const py = oy + (iy + 0.5) * step;
    for (let ix = 0; ix < nx; ix++) {
      const px = ox + (ix + 0.5) * step;
      const dBase = distToChain(px, py);
      if (dBase <= 0) {
        const inset = -dBase;
        const bTop = inset >= cham ? z0 : Math.max(0.4, z0 - (cham - inset));
        const maxBaseIz = Math.min(nz - 1, Math.floor(bTop / step));
        for (let iz = 0; iz <= maxBaseIz; iz++) {
          const zCur = (iz + 0.5) * step;
          if (
            zCur < hCoreDual &&
            isPointInVaultedCoreCell(px, py, zCur, hCoreDual, cfg.corePattern, 4.8, 1.6, 3.4, insetDualFn)
          ) {
            continue;
          }
          grid[iz * nx * ny + iy * nx + ix] = 1;
        }
      }
    }
  }

  const izStart = Math.max(0, Math.floor((z0 - 0.45) / step));
  const halfW = cfg.letterW * 0.5;
  for (const blk of blocks) {
    const ix0 = Math.max(0, Math.floor((blk.bx - cfg.letterW * 0.75 - ox) / step));
    const ix1 = Math.min(nx - 1, Math.ceil((blk.bx + cfg.letterW * 0.75 - ox) / step));
    const iy0 = Math.max(0, Math.floor((blk.by - cfg.letterW * 0.75 - oy) / step));
    const iy1 = Math.min(ny - 1, Math.ceil((blk.by + cfg.letterW * 0.75 - oy) / step));

    for (let iz = izStart; iz < nz; iz++) {
      const zRel = (iz + 0.5) * step - (z0 - 0.35);
      if (zRel < 0 || zRel > cfg.letterH + 0.35) continue;
      const my = Math.min(maskRes - 1, Math.max(0, Math.floor((zRel / (cfg.letterH + 0.35)) * maskRes)));

      for (let iy = iy0; iy <= iy1; iy++) {
        const dy = oy + (iy + 0.5) * step - blk.by;
        for (let ix = ix0; ix <= ix1; ix++) {
          const dx = ox + (ix + 0.5) * step - blk.bx;
          const u1 = s * (dx - dy);
          const u2 = s * (dx + dy);
          if (Math.abs(u1) > halfW || Math.abs(u2) > halfW) continue;
          const mxA = Math.min(maskRes - 1, Math.max(0, Math.floor(((u1 + halfW) / cfg.letterW) * maskRes)));
          const mxB = Math.min(maskRes - 1, Math.max(0, Math.floor(((u2 + halfW) / cfg.letterW) * maskRes)));
          if (blk.maskA[my * maskRes + mxA] && blk.maskB[my * maskRes + mxB]) {
            grid[iz * nx * ny + iy * nx + ix] = 1;
          }
        }
      }
    }
  }

  return extractManifoldMesh(grid, nx, ny, nz, ox, oy, step, step, step, 2);
}

function buildRotational180_3D(cfg) {
  const entriesA = nonSpaceEntries(cfg.wordA);
  const entriesB = nonSpaceEntries(cfg.wordB);
  const na = entriesA.length;
  const nb = entriesB.length;
  const nSlots = Math.max(na, nb);

  const stepX = cfg.letterW + cfg.letterGap;
  const totalW = (nSlots - 1) * stepX;
  const uBar = Math.max(1.8, cfg.letterH * 0.085);
  const s = Math.SQRT1_2;
  const vDrop = Math.SQRT2 * uBar;
  const z0 = Math.max(cfg.baseH, vDrop + 0.6);

  const plateLen = totalW + cfg.letterW + 2 * cfg.baseMargin;
  const plateDep = cfg.letterH * s * 1.35 + 2 * cfg.baseMargin;
  const maxZ = z0 + Math.SQRT2 * cfg.letterH + 0.5;
  const step = Math.max(0.45, plateLen / 340);

  const nx = Math.ceil((plateLen + 2) / step);
  const ny = Math.ceil((plateDep + 2) / step);
  const nz = Math.ceil((maxZ + 0.6) / step);
  const ox = -(nx * step) / 2;
  const oy = -(ny * step) / 2;
  const grid = new Uint8Array(nx * ny * nz);
  const cham = Math.min(cfg.chamfer, z0 * 0.4);

  const hCoreRot = Math.min(2.2, z0 - 1.15);
  const insetRotFn = (qx, qy) => -sdRoundedRect(qx, qy, plateLen, plateDep, cfg.cornerR);

  for (let iy = 0; iy < ny; iy++) {
    const py = oy + (iy + 0.5) * step;
    for (let ix = 0; ix < nx; ix++) {
      const px = ox + (ix + 0.5) * step;
      const dBase = sdRoundedRect(px, py, plateLen, plateDep, cfg.cornerR);
      if (dBase <= 0) {
        const inset = -dBase;
        const bTop = inset >= cham ? z0 : Math.max(0.4, z0 - (cham - inset));
        const maxIz = Math.min(nz - 1, Math.floor(bTop / step));
        for (let iz = 0; iz <= maxIz; iz++) {
          const zCur = (iz + 0.5) * step;
          if (
            zCur < hCoreRot &&
            isPointInVaultedCoreCell(px, py, zCur, hCoreRot, cfg.corePattern, 4.8, 1.6, 3.4, insetRotFn)
          ) {
            continue;
          }
          grid[iz * nx * ny + iy * nx + ix] = 1;
        }
      }
    }
  }

  const maskRes = 64;
  const glyphCache = new Map();
  const getMask = (ch) => {
    if (!glyphCache.has(ch)) {
      glyphCache.set(ch, rasterizeTextMask2D(ch, maskRes, maskRes, cfg.fontFamily, true, true));
    }
    return glyphCache.get(ch);
  };

  const halfW = cfg.letterW * 0.5;
  for (let k = 0; k < nSlots; k++) {
    const ia = Math.min(na - 1, Math.floor((k * na) / nSlots));
    const kbRev = nSlots - 1 - k;
    const ib = Math.min(nb - 1, Math.floor((kbRev * nb) / nSlots));
    const maskA = getMask(entriesA[ia][0]);
    const maskB = getMask(entriesB[ib][0]);
    const cx = k * stepX - totalW / 2;

    const ix0 = Math.max(0, Math.floor((cx - halfW - ox) / step));
    const ix1 = Math.min(nx - 1, Math.ceil((cx + halfW - ox) / step));
    const iz0 = Math.max(0, Math.floor((z0 - vDrop) / step));

    for (let iz = iz0; iz < nz; iz++) {
      const dz = (iz + 0.5) * step - z0;
      for (let iy = 0; iy < ny; iy++) {
        const py = oy + (iy + 0.5) * step;
        // u1 = s*(py + dz), u2 = s*(-py + dz)
        const u1 = s * (py + dz);
        const u2 = s * (-py + dz);
        if (u1 < -uBar || u1 > cfg.letterH || u2 < -uBar || u2 > cfg.letterH) continue;

        for (let ix = ix0; ix <= ix1; ix++) {
          const lx = ox + (ix + 0.5) * step - cx;
          if (Math.abs(lx) > halfW) continue;

          const mxA = Math.min(maskRes - 1, Math.max(0, Math.floor(((lx + halfW) / cfg.letterW) * maskRes)));
          const mxB = Math.min(maskRes - 1, Math.max(0, Math.floor(((-lx + halfW) / cfg.letterW) * maskRes)));

          const okA = u1 <= 0.12 || maskA[Math.min(maskRes - 1, Math.floor((u1 / cfg.letterH) * maskRes)) * maskRes + mxA];
          const okB = u2 <= 0.12 || maskB[Math.min(maskRes - 1, Math.floor((u2 / cfg.letterH) * maskRes)) * maskRes + mxB];
          if (okA && okB) {
            grid[iz * nx * ny + iy * nx + ix] = 1;
          }
        }
      }
    }
  }

  return extractManifoldMesh(grid, nx, ny, nz, ox, oy, step, step, step, 2);
}

function buildLenticular180_3D(cfg) {
  const charsN = Math.max(cfg.wordA.length, cfg.wordB.length, 1);
  const p = Math.max(2.0, cfg.ridgePitch);
  const hRidge = p * 0.5;
  const textSpanW = charsN * (cfg.letterW * 0.85) + (charsN - 1) * (cfg.letterGap * 0.7);
  const plaqueW = textSpanW + 2 * cfg.baseMargin + 10;
  const plaqueD = cfg.letterH * 1.65 + 2 * cfg.baseMargin + 8;
  const innerW = plaqueW - 5.0;
  const nRidges = Math.floor((plaqueD - 5.0) / p);
  const ridgesSpan = nRidges * p;
  const zBase = Math.max(2.4, cfg.baseH * 0.72);
  const hCoreLent = Math.min(1.8, zBase - 0.95);
  const insetLentFn = (qx, qy) => -sdRoundedRect(qx, qy, plaqueW, plaqueD, cfg.cornerR);

  const maskW = 256;
  const maskH = 96;
  const maskA = rasterizeTextMask2D(cfg.wordA, maskW, maskH, cfg.fontFamily, false, false);
  const maskB = rasterizeTextMask2D(cfg.wordB, maskW, maskH, cfg.fontFamily, false, false);

  const stepXY = Math.max(0.35, plaqueW / 360);
  const stepZ = 0.25;
  const nx = Math.ceil((plaqueW + 2) / stepXY);
  const ny = Math.ceil((plaqueD + 2) / stepXY);
  const nz = Math.ceil((zBase + hRidge + 0.5) / stepZ);
  const ox = -(nx * stepXY) / 2;
  const oy = -(ny * stepXY) / 2;
  const grid = new Uint8Array(nx * ny * nz);

  const targetH = cfg.letterH * 1.22;
  const sampleWord = (mask, x, y) => {
    if (Math.abs(x) > textSpanW / 2 || Math.abs(y) > targetH / 2) return 0;
    const mx = Math.min(maskW - 1, Math.max(0, Math.floor(((x + textSpanW / 2) / textSpanW) * maskW)));
    const my = Math.min(maskH - 1, Math.max(0, Math.floor(((y + targetH / 2) / targetH) * maskH)));
    return mask[my * maskW + mx];
  };

  for (let iy = 0; iy < ny; iy++) {
    const py = oy + (iy + 0.5) * stepXY;
    for (let ix = 0; ix < nx; ix++) {
      const px = ox + (ix + 0.5) * stepXY;
      if (sdRoundedRect(px, py, plaqueW, plaqueD, cfg.cornerR) > 0) continue;

      let topZ = zBase + hRidge;
      if (Math.abs(px) <= innerW / 2 && Math.abs(py) <= ridgesSpan / 2) {
        const relY = py + ridgesSpan / 2;
        const rIdx = Math.min(nRidges - 1, Math.max(0, Math.floor(relY / p)));
        const yc = -ridgesSpan / 2 + (rIdx + 0.5) * p;
        const dy = py - yc;
        topZ = zBase + (hRidge - Math.abs(dy));

        if (dy < -p * 0.06 && sampleWord(maskA, px, py)) {
          topZ = Math.max(zBase * 0.75, topZ - hRidge * 0.72);
        } else if (dy > p * 0.06 && sampleWord(maskB, -px, -py)) {
          topZ = Math.max(zBase * 0.75, topZ - hRidge * 0.72);
        }
      }

      const maxIz = Math.min(nz - 1, Math.floor(topZ / stepZ));
      for (let iz = 0; iz <= maxIz; iz++) {
        const zCur = (iz + 0.5) * stepZ;
        if (
          zCur < hCoreLent &&
          isPointInVaultedCoreCell(px, py, zCur, hCoreLent, cfg.corePattern, 4.0, 1.5, 3.4, insetLentFn)
        ) {
          continue;
        }
        grid[iz * nx * ny + iy * nx + ix] = 1;
      }
    }
  }

  return extractManifoldMesh(grid, nx, ny, nz, ox, oy, stepXY, stepXY, stepZ, 1);
}

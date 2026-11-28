/**
 * Client-side Planetary Kinetic Two-Word Sign solver, 60-FPS kinematic rig builder,
 * and watertight Z=0 binary .STL part generator matching `models/kinetic_sign/kinetic_sign.scad`.
 */

import { extractManifoldMesh } from "./mesh-builder.js";

export const KINETIC_DEFAULTS = {
  mainPitchR: 50.0,
  mainTeeth: 50,
  orbitR: 25.0,
  letterSize: 45.0,
  letterThickness: 6.6,
  baseStrutH: 5.4,
  standLegDrop: 63.0,
  standFootDepth: 30.0,
  carrierH: 8.8,
  journalD: 12.0,
  planetPinD: 6.4,
  hexAfSun: 8.6,
  hexAfTile: 6.2,
  rotaryClearance: 0.22,
  pressClearance: 0.12,
  gearBacklash: 0.16,
};

const DIGIT_MAP = { 0: "o", 1: "l", 2: "z", 3: "e", 4: "a", 5: "s", 6: "g", 7: "t", 8: "b", 9: "q" };

export function cleanKineticWord(raw) {
  let out = "";
  for (const ch of String(raw || "").toLowerCase()) {
    if (ch >= "a" && ch <= "z") out += ch;
    else if (DIGIT_MAP[ch]) out += DIGIT_MAP[ch];
  }
  return out || "open";
}

function partition4(w, isSecond = false) {
  if (w === "closed") return ["cl", "o", "s", "ed"];
  const n = w.length;
  if (n === 1) return [w, w, w, w];
  if (n === 2) return [w[0], w[0], w[1], w[1]];
  if (n === 3) return !isSecond ? [w[0], w[1], w[2], w[2]] : [w[0], w[0], w[1], w[2]];
  if (n === 5) {
    return !isSecond
      ? [w.slice(0, 1), w.slice(1, 2), w.slice(2, 4), w.slice(4, 5)]
      : [w.slice(0, 1), w.slice(1, 2), w.slice(2, 3), w.slice(3, 5)];
  }
  if (n === 6) {
    return !isSecond
      ? [w.slice(0, 2), w.slice(2, 3), w.slice(3, 5), w.slice(5, 6)]
      : [w.slice(0, 1), w.slice(1, 3), w.slice(3, 4), w.slice(4, 6)];
  }
  if (n === 7) {
    return !isSecond
      ? [w.slice(0, 2), w.slice(2, 3), w.slice(3, 5), w.slice(5, 7)]
      : [w.slice(0, 1), w.slice(1, 3), w.slice(3, 5), w.slice(5, 7)];
  }
  const b1 = Math.floor(n / 4);
  const b2 = Math.floor(n / 2);
  const b3 = Math.floor((3 * n) / 4);
  return [w.slice(0, b1), w.slice(b1, b2), w.slice(b2, b3), w.slice(b3, n)];
}

function is90Dual(a, b, side) {
  if ((a === "n" && (b === "s" || b === "z")) || ((a === "s" || a === "z") && b === "n")) return true;
  if (side === "L") {
    return (a === "e" && b === "m") || (a === "w" && b === "e") || (a === "u" && b === "c") || (a === "c" && b === "n");
  }
  return (a === "e" && b === "w") || (a === "m" && b === "e") || (a === "c" && b === "u") || (a === "n" && b === "c");
}

function is180Natural(a, b) {
  return (
    (a === "o" && b === "o") ||
    (a === "i" && b === "i") ||
    (a === "x" && b === "x") ||
    (a === "s" && b === "s") ||
    (a === "z" && b === "z") ||
    (a === "h" && b === "h") ||
    (a === "d" && b === "p") ||
    (a === "p" && b === "d") ||
    (a === "b" && b === "q") ||
    (a === "q" && b === "b") ||
    (a === "u" && b === "n") ||
    (a === "n" && b === "u") ||
    (a === "m" && b === "w") ||
    (a === "w" && b === "m") ||
    (a === "p" && b === "cl") ||
    (a === "cl" && b === "p") ||
    (a === "d" && b === "lc") ||
    (a === "lc" && b === "d")
  );
}

function classifyPair(a, b, side) {
  if (a === b) return "planet_1to1";
  if (is90Dual(a, b, side)) return "planet_3to2";
  if (is180Natural(a, b)) return "fixed_dual";
  return "fixed_ambi";
}

const MODE_BADGES = {
  planet_1to1: "1:1 Upright Planet (0°)",
  planet_3to2: "3:2 Planet (±90°)",
  fixed_dual: "180° Natural Dual",
  fixed_ambi: "180° Stem Ambigram",
};

export function buildKineticSlots(raw1, raw2, orbitR = KINETIC_DEFAULTS.orbitR) {
  const w1 = cleanKineticWord(raw1);
  const w2 = cleanKineticWord(raw2 && String(raw2).trim().length > 0 ? raw2 : raw1);
  const p1 = partition4(w1, false);
  const p2 = partition4(w2, true);

  const rawSlots = [
    ["L", -orbitR, p1[0], p2[1], classifyPair(p1[0], p2[1], "L")],
    ["L", orbitR, p1[1], p2[0], classifyPair(p1[1], p2[0], "L")],
    ["R", -orbitR, p1[2], p2[3], classifyPair(p1[2], p2[3], "R")],
    ["R", orbitR, p1[3], p2[2], classifyPair(p1[3], p2[2], "R")],
  ];

  return rawSlots.map(([side, dx, chunk0, chunk180, mode], index) => ({
    index,
    partId: `tile_${index + 1}`,
    side,
    dx,
    chunk0,
    chunk180,
    mode,
    modeLabel: MODE_BADGES[mode] || mode,
  }));
}

// ============================================================================
// CALLIGRAPHIC & BLOCK VECTOR STROKES (IDENTICAL TO kinetic_sign.scad)
// ============================================================================

const KS_GLYPHS = {
  a1: [1, [[0, -0.05, 0, 1.24, 1], [-0.52, 1.2, 0, 1.24, 0.82], [-0.54, 0.68, 0, 0.72, 0.76], [-0.54, 0.2, -0.54, 0.68, 0.78], [-0.54, 0.2, 0, 0.18, 0.78]]],
  a2: [2, [[0, -0.05, 0, 1.22, 1], [1, -0.05, 1, 1.22, 1], [0, 1.22, 1, 1.22, 0.92], [0, 0.62, 1, 0.62, 0.78]]],
  b1: [1, [[0, -0.05, 0, 1.84, 1], [0, 1.12, 0.52, 1.08, 0.84], [0.52, 0.2, 0.52, 1.08, 0.82], [0, 0.18, 0.52, 0.2, 0.82]]],
  b2: [2, [[0, -0.05, 0, 1.86, 1], [0, 1.84, 0.86, 1.8, 0.88], [0.86, 1.06, 0.86, 1.8, 0.86], [0, 1.06, 0.98, 1.02, 0.86], [1, -0.05, 1, 1.02, 1]]],
  c1: [1, [[0, -0.05, 0, 1.22, 1], [0, 1.22, 0.48, 1.22, 0.86], [0.48, 0.94, 0.48, 1.22, 0.78]]],
  c2: [2, [[0, -0.05, 0, 1.24, 1], [0, 1.24, 1, 1.24, 0.92], [1, 0.9, 1, 1.24, 0.88], [1, -0.05, 1, 0.22, 1]]],
  d1: [1, [[0, -0.05, 0, 1.84, 1], [-0.52, 1.08, 0, 1.12, 0.84], [-0.52, 0.2, -0.52, 1.08, 0.82], [-0.52, 0.2, 0, 0.18, 0.82]]],
  d2: [2, [[0, -0.05, 0, 1.14, 1], [0, 1.14, 1, 1.22, 0.92], [1, -0.05, 1, 1.86, 1]]],
  e1: [1, [[-0.08, -0.05, -0.08, 1.24, 1], [-0.08, 1.24, 0.44, 1.24, 0.84], [0.44, 0.68, 0.44, 1.24, 0.78], [-0.08, 0.68, 0.44, 0.68, 0.8]]],
  e2: [2, [[0, -0.05, 0, 1.24, 1], [0, 1.24, 1, 1.24, 0.92], [1, 0.62, 1, 1.24, 0.88], [0, 0.62, 1, 0.62, 0.82], [1, -0.05, 1, 0.2, 1]]],
  f1: [1, [[0, -0.05, 0, 1.84, 1], [0, 1.84, 0.5, 1.84, 0.88], [-0.3, 1.12, 0.44, 1.12, 0.84]]],
  f2: [2, [[0, -0.05, 0, 1.86, 1], [0, 1.86, 0.88, 1.82, 0.88], [-0.26, 1.12, 0.78, 1.12, 0.84], [1, -0.05, 1, 0.22, 1]]],
  g1: [1, [[0, -0.05, 0, 1.24, 1], [-0.5, 1.22, 0, 1.24, 0.84], [-0.5, 0.56, -0.5, 1.22, 0.8], [-0.5, 0.56, 0, 0.56, 0.8]]],
  g2: [2, [[0, 0.56, 0, 1.24, 0.9], [0, 1.24, 1, 1.24, 0.9], [0, 0.56, 1, 0.56, 0.82], [1, -0.05, 1, 1.26, 1], [0, -0.05, 0, 0.22, 1]]],
  h1: [1, [[-0.24, -0.05, -0.24, 1.84, 0.92], [-0.24, 1.1, 0.28, 1.1, 0.82], [0.28, -0.05, 0.28, 1.1, 0.92]]],
  h2: [2, [[0, -0.05, 0, 1.86, 1], [0, 1.14, 1, 1.14, 0.88], [1, -0.05, 1, 1.14, 1]]],
  i1: [1, [[0, -0.05, 0, 1.14, 1], [0, 1.54, 0, 1.82, 1.05]]],
  i2: [2, [[0, -0.05, 0, 1.18, 1], [0, 1.56, 0, 1.84, 1.05], [0, 0.16, 1, 0.16, 0.76], [1, -0.05, 1, 0.22, 1]]],
  j1: [1, [[0, -0.05, 0, 1.14, 1], [0, 1.54, 0, 1.82, 1.05]]],
  j2: [2, [[0, -0.05, 0, 0.26, 1], [1, -0.05, 1, 1.18, 1], [1, 1.56, 1, 1.84, 1.05]]],
  k1: [1, [[-0.2, -0.05, -0.2, 1.84, 0.94], [-0.14, 0.84, 0.38, 1.44, 0.82], [0.02, 0.96, 0.38, 0.2, 0.84]]],
  k2: [2, [[0, -0.05, 0, 1.86, 1], [0.08, 0.86, 1, 1.74, 0.86], [0.34, 1.04, 1, 0.42, 0.88], [1, -0.05, 1, 0.42, 1]]],
  l1: [1, [[0, -0.05, 0, 1.86, 1]]],
  l2: [2, [[0, -0.05, 0, 1.88, 1], [-0.2, 1.86, 0.16, 1.86, 0.8], [0, 0.16, 1, 0.16, 0.78], [1, -0.05, 1, 0.22, 1]]],
  m2: [2, [[0, -0.05, 0, 1.28, 1], [1, -0.05, 1, 1.28, 1], [0, 1.24, 0.5, 0.66, 0.84], [0.5, 0.66, 1, 1.24, 0.84]]],
  m3: [3, [[0, -0.05, 0, 1.24, 1], [1, -0.05, 1, 1.2, 1], [2, -0.05, 2, 1.2, 1], [0, 1.2, 2, 1.2, 0.88]]],
  n1: [1, [[-0.26, -0.05, -0.26, 1.22, 0.9], [-0.26, 1.18, 0.26, 1.14, 0.84], [0.26, -0.05, 0.26, 1.14, 0.9]]],
  n2: [2, [[0, -0.05, 0, 1.26, 1], [0, 1.2, 1, 1.16, 0.9], [1, -0.05, 1, 1.16, 1]]],
  o1: [1, [[-0.3, 0.22, -0.3, 1.18, 0.8], [0.3, 0.22, 0.3, 1.18, 0.8], [-0.3, 1.18, 0.3, 1.18, 0.82], [0, -0.05, 0, 0.26, 1]]],
  o2: [2, [[0, -0.05, 0, 1.22, 1], [1, -0.05, 1, 1.22, 1], [0, 1.22, 1, 1.22, 0.9]]],
  p1: [1, [[0, -0.05, 0, 1.26, 1], [0, 1.22, 0.48, 1.18, 0.84], [0.48, 0.58, 0.48, 1.18, 0.8], [0, 0.58, 0.48, 0.58, 0.82]]],
  p2: [2, [[0, -0.05, 0, 1.26, 1], [0, 1.22, 1, 1.18, 0.9], [1, 0.58, 1, 1.18, 0.88], [0, 0.58, 1, 0.58, 0.84], [1, -0.05, 1, 0.2, 1]]],
  q1: [1, [[0, -0.05, 0, 1.24, 1], [-0.48, 1.2, 0, 1.22, 0.84], [-0.48, 0.56, -0.48, 1.2, 0.8], [-0.48, 0.56, 0, 0.56, 0.82]]],
  q2: [2, [[0, 0.56, 0, 1.22, 0.9], [0, 1.22, 1, 1.24, 0.9], [0, 0.56, 1, 0.56, 0.84], [1, -0.05, 1, 1.26, 1], [0, -0.05, 0, 0.2, 1]]],
  r1: [1, [[0, -0.05, 0, 1.26, 1], [0, 1.04, 0.46, 1.22, 0.86]]],
  r2: [2, [[0, -0.05, 0, 1.26, 1], [0, 1.18, 1, 1.14, 0.88], [1, 0.86, 1, 1.14, 0.84], [1, -0.05, 1, 0.2, 1]]],
  s1: [1, [[0, -0.05, 0.26, 0.38, 0.88], [0.26, 0.38, -0.26, 0.88, 0.84], [-0.26, 0.88, 0.34, 1.22, 0.84]]],
  s2: [2, [[0, 0.72, 0, 1.24, 0.9], [0, 1.24, 0.96, 1.24, 0.9], [0, 0.72, 1, 0.5, 0.88], [1, -0.05, 1, 0.5, 1], [0, -0.05, 0, 0.22, 1]]],
  t1: [1, [[0, -0.05, 0, 1.8, 1], [-0.4, 1.2, 0.42, 1.2, 0.86]]],
  t2: [2, [[0, -0.05, 0, 1.84, 1], [-0.36, 1.22, 0.86, 1.22, 0.86], [0, 0.16, 1, 0.16, 0.76], [1, -0.05, 1, 0.22, 1]]],
  u1: [1, [[-0.26, 0.18, -0.26, 1.22, 0.88], [0.26, 0.18, 0.26, 1.22, 0.88], [-0.26, 0.18, 0.26, 0.18, 0.84], [0, -0.05, 0, 0.2, 1]]],
  u2: [2, [[0, -0.05, 0, 1.24, 1], [1, -0.05, 1, 1.24, 1]]],
  v1: [1, [[-0.36, 1.24, 0, 0.22, 0.86], [0.36, 1.24, 0, 0.22, 0.86], [0, -0.05, 0, 0.28, 1]]],
  v2: [2, [[-0.06, 1.24, 0.26, 0.24, 0.88], [0, -0.05, 0, 0.24, 1], [1.06, 1.24, 0.74, 0.24, 0.88], [1, -0.05, 1, 0.24, 1]]],
  w2: [2, [[0, -0.05, 0, 1.24, 1], [1, -0.05, 1, 1.24, 1], [0, 0.34, 0.5, 0.96, 0.82], [0.5, 0.96, 1, 0.34, 0.82]]],
  w3: [3, [[0, -0.05, 0, 1.24, 1], [1, -0.05, 1, 1.12, 0.94], [2, -0.05, 2, 1.24, 1]]],
  x2: [2, [[0, 1.24, 1, 0.22, 0.88], [1, 1.24, 0, 0.22, 0.88], [0, -0.05, 0, 0.26, 1], [1, -0.05, 1, 0.26, 1]]],
  y1: [1, [[-0.38, 1.26, 0, 0.5, 0.86], [0.38, 1.26, 0, 0.5, 0.86], [0, -0.05, 0, 0.54, 1]]],
  y2: [2, [[0, -0.05, 0, 1.24, 1], [1, -0.05, 1, 1.24, 1]]],
  z1: [1, [[-0.36, 1.24, 0.36, 1.24, 0.86], [0.36, 1.24, -0.22, 0.34, 0.84], [0, -0.05, 0, 0.34, 1]]],
  z2: [2, [[0, 1.24, 1, 1.24, 0.9], [1, 1.24, 0, 0.28, 0.88], [0, -0.05, 0, 0.3, 1], [1, -0.05, 1, 0.22, 1]]],
  swash: [1, [[0, -0.05, 0, 0.92, 0.84]]],
};

const KS_CHAR_OPTS = {
  a: ["a1", "a2"], b: ["b1", "b2"], c: ["c1", "c2"], d: ["d1", "d2"], e: ["e1", "e2"],
  f: ["f1", "f2"], g: ["g1", "g2"], h: ["h1", "h2"], i: ["i1", "i2"], j: ["j1", "j2"],
  k: ["k1", "k2"], l: ["l1", "l2"], m: ["m2", "m3"], n: ["n1", "n2"], o: ["o1", "o2"],
  p: ["p1", "p2"], q: ["q1", "q2"], r: ["r1", "r2"], s: ["s1", "s2"], t: ["t1", "t2"],
  u: ["u1", "u2"], v: ["v1", "v2"], w: ["w2", "w3"], x: ["x2", "x2"], y: ["y1", "y2"], z: ["z1", "z2"],
};

// Clean bold uppercase/lowercase vector strokes in [-0.7..0.7, -0.9..0.9] for upright/dual glyphs
const BLOCK_STROKES = {
  A: [[-0.65, -0.9, 0, 0.9], [0.65, -0.9, 0, 0.9], [-0.42, -0.2, 0.42, -0.2]],
  B: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.38, 0.9], [0.38, 0.9, 0.56, 0.55], [0.56, 0.55, 0.38, 0.05], [-0.58, 0.05, 0.42, 0.05], [0.42, 0.05, 0.62, -0.45], [0.62, -0.45, 0.4, -0.9], [-0.58, -0.9, 0.4, -0.9]],
  C: [[0.58, 0.65, 0.25, 0.9], [0.25, 0.9, -0.35, 0.9], [-0.35, 0.9, -0.62, 0.5], [-0.62, 0.5, -0.62, -0.5], [-0.62, -0.5, -0.35, -0.9], [-0.35, -0.9, 0.25, -0.9], [0.25, -0.9, 0.58, -0.65]],
  D: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.22, 0.9], [0.22, 0.9, 0.62, 0.45], [0.62, 0.45, 0.62, -0.45], [0.62, -0.45, 0.22, -0.9], [-0.58, -0.9, 0.22, -0.9]],
  E: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.58, 0.9], [-0.58, 0, 0.44, 0], [-0.58, -0.9, 0.58, -0.9]],
  F: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.58, 0.9], [-0.58, 0.05, 0.42, 0.05]],
  G: [[0.58, 0.65, 0.22, 0.9], [0.22, 0.9, -0.35, 0.9], [-0.35, 0.9, -0.62, 0.45], [-0.62, 0.45, -0.62, -0.45], [-0.62, -0.45, -0.35, -0.9], [-0.35, -0.9, 0.45, -0.9], [0.45, -0.9, 0.6, -0.1], [0.05, -0.1, 0.6, -0.1]],
  H: [[-0.6, -0.9, -0.6, 0.9], [0.6, -0.9, 0.6, 0.9], [-0.6, 0, 0.6, 0]],
  I: [[0, -0.9, 0, 0.9], [-0.38, 0.9, 0.38, 0.9], [-0.38, -0.9, 0.38, -0.9]],
  J: [[0.42, 0.9, 0.42, -0.55], [0.42, -0.55, 0.08, -0.9], [0.08, -0.9, -0.38, -0.82], [-0.38, -0.82, -0.52, -0.48]],
  K: [[-0.58, -0.9, -0.58, 0.9], [-0.52, -0.05, 0.58, 0.9], [-0.22, 0.2, 0.6, -0.9]],
  L: [[-0.56, -0.9, -0.56, 0.9], [-0.56, -0.9, 0.58, -0.9]],
  M: [[-0.68, -0.9, -0.68, 0.9], [0.68, -0.9, 0.68, 0.9], [-0.68, 0.9, 0, -0.15], [0, -0.15, 0.68, 0.9]],
  N: [[-0.62, -0.9, -0.62, 0.9], [0.62, -0.9, 0.62, 0.9], [-0.62, 0.9, 0.62, -0.9]],
  O: [[-0.32, 0.9, 0.32, 0.9], [0.32, 0.9, 0.64, 0.48], [0.64, 0.48, 0.64, -0.48], [0.64, -0.48, 0.32, -0.9], [0.32, -0.9, -0.32, -0.9], [-0.32, -0.9, -0.64, -0.48], [-0.64, -0.48, -0.64, 0.48], [-0.64, 0.48, -0.32, 0.9]],
  P: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.36, 0.9], [0.36, 0.9, 0.6, 0.5], [0.6, 0.5, 0.36, 0.05], [-0.58, 0.05, 0.36, 0.05]],
  Q: [[-0.32, 0.9, 0.32, 0.9], [0.32, 0.9, 0.64, 0.48], [0.64, 0.48, 0.64, -0.48], [0.64, -0.48, 0.32, -0.9], [0.32, -0.9, -0.32, -0.9], [-0.32, -0.9, -0.64, -0.48], [-0.64, -0.48, -0.64, 0.48], [-0.64, 0.48, -0.32, 0.9], [0.15, -0.35, 0.68, -0.95]],
  R: [[-0.58, -0.9, -0.58, 0.9], [-0.58, 0.9, 0.36, 0.9], [0.36, 0.9, 0.6, 0.5], [0.6, 0.5, 0.36, 0.05], [-0.58, 0.05, 0.36, 0.05], [0.08, 0.05, 0.6, -0.9]],
  S: [[0.56, 0.66, 0.2, 0.9], [0.2, 0.9, -0.42, 0.9], [-0.42, 0.9, -0.6, 0.45], [-0.6, 0.45, 0.6, -0.38], [0.6, -0.38, 0.4, -0.9], [0.4, -0.9, -0.32, -0.9], [-0.32, -0.9, -0.58, -0.64]],
  T: [[0, -0.9, 0, 0.9], [-0.64, 0.9, 0.64, 0.9]],
  U: [[-0.6, 0.9, -0.6, -0.52], [-0.6, -0.52, -0.28, -0.9], [-0.28, -0.9, 0.28, -0.9], [0.28, -0.9, 0.6, -0.52], [0.6, -0.52, 0.6, 0.9]],
  V: [[-0.64, 0.9, 0, -0.9], [0.64, 0.9, 0, -0.9]],
  W: [[-0.72, 0.9, -0.38, -0.9], [-0.38, -0.9, 0, 0.25], [0, 0.25, 0.38, -0.9], [0.38, -0.9, 0.72, 0.9]],
  X: [[-0.62, 0.9, 0.62, -0.9], [0.62, 0.9, -0.62, -0.9]],
  Y: [[-0.62, 0.9, 0, 0.05], [0.62, 0.9, 0, 0.05], [0, 0.05, 0, -0.9]],
  Z: [[-0.6, 0.9, 0.6, 0.9], [0.6, 0.9, -0.6, -0.9], [-0.6, -0.9, 0.6, -0.9]],
  // Natural lowercase duals: d/p, b/q, u/n, m/w
  d: [[0.52, -0.92, 0.52, 1.02], [0.52, 0.42, -0.38, 0.42], [-0.38, 0.42, -0.56, 0], [-0.56, 0, -0.38, -0.78], [-0.38, -0.78, 0.52, -0.78]],
  p: [[-0.52, 0.92, -0.52, -1.02], [-0.52, -0.42, 0.38, -0.42], [0.38, -0.42, 0.56, 0], [0.56, 0, 0.38, 0.78], [0.38, 0.78, -0.52, 0.78]],
  b: [[-0.52, -0.92, -0.52, 1.02], [-0.52, 0.42, 0.38, 0.42], [0.38, 0.42, 0.56, 0], [0.56, 0, 0.38, -0.78], [0.38, -0.78, -0.52, -0.78]],
  q: [[0.52, 0.92, 0.52, -1.02], [0.52, -0.42, -0.38, -0.42], [-0.38, -0.42, -0.56, 0], [-0.56, 0, -0.38, 0.78], [-0.38, 0.78, 0.52, 0.78]],
};

function solveAmbiPlan(word, targetStems) {
  const plan = [];
  let used = 0;
  for (let i = 0; i < word.length; i++) {
    let remMin = 0;
    for (let j = i + 1; j < word.length; j++) {
      const o = KS_CHAR_OPTS[word[j]] || ["l1", "l2"];
      remMin += KS_GLYPHS[o[0]][0];
    }
    const opts = KS_CHAR_OPTS[word[i]] || ["l1", "l2"];
    const hiStems = KS_GLYPHS[opts[1]][0];
    const pick = used + hiStems + remMin <= targetStems ? opts[1] : opts[0];
    plan.push(pick);
    used += KS_GLYPHS[pick][0];
  }
  while (used < targetStems) {
    plan.push("swash");
    used += 1;
  }
  return { plan, stems: used };
}

function rotateSegs(segs, deg) {
  const rad = (deg * Math.PI) / 180;
  const c = Math.cos(rad);
  const s = Math.sin(rad);
  return segs.map(([x1, y1, x2, y2, r]) => [
    x1 * c - y1 * s,
    x1 * s + y1 * c,
    x2 * c - y2 * s,
    x2 * s + y2 * c,
    r,
  ]);
}

function textStringSegs(str, maxD, forceLower = false) {
  const chars = forceLower ? str : str.toUpperCase();
  const n = chars.length;
  const scale = n === 1 ? maxD * 0.30 : maxD * 0.20;
  const stepX = scale * 1.65;
  const xStart = -((n - 1) * stepX) / 2;
  const r = scale * 0.24;
  const segs = [];

  for (let i = 0; i < n; i++) {
    const ch = chars[i];
    const strokes = BLOCK_STROKES[ch] || BLOCK_STROKES[ch.toUpperCase()] || BLOCK_STROKES.I;
    const cx = xStart + i * stepX;
    for (const [x1, y1, x2, y2] of strokes) {
      segs.push([cx + x1 * scale, y1 * scale, cx + x2 * scale, y2 * scale, r]);
    }
  }
  return segs;
}

/**
 * Return list of 2D capsule segments `[x1, y1, x2, y2, radius]` in mm for a 3D letter slot.
 */
function buildTileSymbolSegments(slot, maxD) {
  const { side, chunk0: a, chunk180: b, mode } = slot;
  const delta90 = side === "L" ? -90 : 90;

  if (mode === "planet_1to1") {
    return textStringSegs(a, maxD, false);
  }

  if (mode === "planet_3to2") {
    if ((a === "n" && b === "s") || (a === "s" && b === "n")) {
      // S has 180-deg symmetry: +90 deg CCW gives 'n' (arch on top!), and +/-90 deg from +90 lands at 0/180 = upright 'S'!
      const s = maxD * 0.27;
      const r = 0.22 * s;
      const base = [
        [0.62 * s, 0.56 * s, 0.48 * s, 0.88 * s, r],
        [0.48 * s, 0.88 * s, -0.48 * s, 0.88 * s, r],
        [-0.48 * s, 0.88 * s, -0.68 * s, 0.58 * s, r],
        [-0.68 * s, 0.58 * s, -0.68 * s, 0.22 * s, r],
        [-0.68 * s, 0.22 * s, 0.68 * s, -0.22 * s, r],
        [0.68 * s, -0.22 * s, 0.68 * s, -0.58 * s, r],
        [0.68 * s, -0.58 * s, 0.48 * s, -0.88 * s, r],
        [0.48 * s, -0.88 * s, -0.48 * s, -0.88 * s, r],
        [-0.48 * s, -0.88 * s, -0.62 * s, -0.56 * s, r],
      ];
      return rotateSegs(base, a === "s" ? 0 : 90);
    }
    if ((a === "n" && b === "z") || (a === "z" && b === "n")) {
      return rotateSegs(textStringSegs("N", maxD, false), a === "n" ? 0 : -delta90);
    }
    return textStringSegs(a, maxD, false);
  }

  if (mode === "fixed_dual") {
    if ((a === "p" && b === "cl") || (a === "cl" && b === "p")) {
      const s = maxD * 0.30;
      const r = 0.205 * s;
      const pSegs = [
        [-0.72 * s, -1.12 * s, -0.72 * s, 1.04 * s, r],
        [-0.48 * s, 1.02 * s, 0.50 * s, 1.02 * s, r * 0.96],
        [0.50 * s, 1.02 * s, 0.70 * s, 0.72 * s, r * 0.96],
        [0.70 * s, 0.72 * s, 0.70 * s, 0.22 * s, r * 0.96],
        [0.70 * s, 0.22 * s, 0.50 * s, -0.08 * s, r * 0.96],
        [0.50 * s, -0.08 * s, 0.02 * s, -0.08 * s, r * 0.96],
      ];
      return a === "cl" ? rotateSegs(pSegs, 180) : pSegs;
    }
    if (BLOCK_STROKES[a]) {
      return textStringSegs(a, maxD, true);
    }
    return textStringSegs(a, maxD, false);
  }

  // Stem-matched 180-deg calligraphic ambigram cluster
  let minA = 0, maxA = 0, minB = 0, maxB = 0;
  for (const ch of a) {
    const o = KS_CHAR_OPTS[ch] || ["l1", "l2"];
    minA += KS_GLYPHS[o[0]][0];
    maxA += KS_GLYPHS[o[1]][0];
  }
  for (const ch of b) {
    const o = KS_CHAR_OPTS[ch] || ["l1", "l2"];
    minB += KS_GLYPHS[o[0]][0];
    maxB += KS_GLYPHS[o[1]][0];
  }

  const target = maxA >= minB && maxB >= minA ? Math.min(maxA, maxB) : Math.max(minA, minB);
  const resA = solveAmbiPlan(a, target);
  const resB = solveAmbiPlan(b, resA.stems);
  const tot = Math.max(resA.stems, resB.stems);

  const pitch = Math.min(maxD * 0.25, maxD / Math.max(2.35, tot + 0.95));
  const sw = pitch * (tot >= 3 ? 0.32 : 0.37);
  const x0 = -((tot - 1) * pitch) / 2;
  const segs = [];

  const appendPlan = (plan, flipSign) => {
    let pref = 0;
    for (const code of plan) {
      const [stems, strokes] = KS_GLYPHS[code] || KS_GLYPHS.swash;
      const gx = x0 + pref * pitch;
      for (const [x1, y1, x2, y2, wScale] of strokes) {
        const ax1 = (gx + x1 * pitch) * flipSign;
        const ay1 = y1 * pitch * flipSign;
        const ax2 = (gx + x2 * pitch) * flipSign;
        const ay2 = y2 * pitch * flipSign;
        segs.push([ax1, ay1, ax2, ay2, sw * (wScale || 1) * 0.5]);
      }
      pref += stems;
    }
  };

  appendPlan(resA.plan, 1);
  appendPlan(resB.plan, -1);
  return segs;
}

// ============================================================================
// ANALYTIC 2D PRIMITIVES FOR FAST WATERTIGHT VOXELIZATION
// ============================================================================

function inHex2D(x, y, af) {
  const ax = Math.abs(x);
  const ay = Math.abs(y);
  const halfAf = af * 0.5;
  if (ay > halfAf) return false;
  // Regular hexagon with vertices at +/- af/sqrt(3) on X axis and flat top/bottom at y = +/- af/2
  return ax * 0.8660254 + ay * 0.5 <= halfAf;
}

function inSpurGear2D(x, y, teeth, mod, backlash = 0.16, phaseDeg = 0) {
  const r = Math.hypot(x, y);
  const pitchR = (teeth * mod) / 2;
  const outerR = pitchR + mod * 0.86;
  const rootR = Math.max(1.5, pitchR - mod * 1.16);

  if (r <= rootR) return true;
  if (r > outerR) return false;

  const stepRad = (2 * Math.PI) / teeth;
  let ang = Math.atan2(y, x) - (phaseDeg * Math.PI) / 180;
  ang = ((ang % stepRad) + stepRad) % stepRad;
  if (ang > stepRad * 0.5) ang = stepRad - ang; // [0 .. stepRad/2] from nearest tooth centerline

  const halfThickRad = Math.PI / (2 * teeth) - backlash / (2 * pitchR);
  const tipHalf = halfThickRad * 0.52;
  const rootHalf = halfThickRad * 1.28;

  const t = (r - rootR) / Math.max(1e-6, outerR - rootR);
  const allowedHalf = t < 0.55 ? rootHalf + (halfThickRad - rootHalf) * (t / 0.55) : halfThickRad + (tipHalf - halfThickRad) * ((t - 0.55) / 0.45);
  return ang <= allowedHalf;
}

function inSegments2D(x, y, segs) {
  for (let i = 0; i < segs.length; i++) {
    const [x1, y1, x2, y2, r] = segs[i];
    const vx = x2 - x1;
    const vy = y2 - y1;
    const lenSq = vx * vx + vy * vy;
    let t = 0;
    if (lenSq > 1e-8) {
      t = ((x - x1) * vx + (y - y1) * vy) / lenSq;
      if (t < 0) t = 0;
      else if (t > 1) t = 1;
    }
    const dx = x - (x1 + t * vx);
    const dy = y - (y1 + t * vy);
    if (dx * dx + dy * dy <= r * r) return true;
  }
  return false;
}

function inRoundedBox2D(x, y, cx, cy, halfW, halfH, cornerR) {
  const dx = Math.max(0, Math.abs(x - cx) - Math.max(0, halfW - cornerR));
  const dy = Math.max(0, Math.abs(y - cy) - Math.max(0, halfH - cornerR));
  return dx * dx + dy * dy <= cornerR * cornerR;
}

/**
 * Exact O(nx * ny) 2D Euclidean squared-distance transform (Meijster separable algorithm)
 * used for OpenSCAD-equivalent 2D morphological closing `offset(-rErode) offset(+rDilate)`
 * on the recessed 2.0 mm rear web of free-standing 3D letters!
 */
function edt2DSquared(binaryMask, nx, ny, targetVal = 1) {
  const INF = 1e12;
  const g = new Float64Array(nx * ny);
  for (let iy = 0; iy < ny; iy++) {
    const rowOff = iy * nx;
    let d = INF;
    for (let ix = 0; ix < nx; ix++) {
      d = binaryMask[rowOff + ix] === targetVal ? 0 : d + 1;
      g[rowOff + ix] = d * d;
    }
    d = INF;
    for (let ix = nx - 1; ix >= 0; ix--) {
      d = binaryMask[rowOff + ix] === targetVal ? 0 : d + 1;
      const d2 = d * d;
      if (d2 < g[rowOff + ix]) g[rowOff + ix] = d2;
    }
  }

  const out = new Float64Array(nx * ny);
  const v = new Int32Array(ny);
  const z = new Float64Array(ny + 1);
  for (let ix = 0; ix < nx; ix++) {
    let k = 0;
    v[0] = 0;
    z[0] = -INF;
    z[1] = INF;
    for (let q = 1; q < ny; q++) {
      let s = 0;
      while (k >= 0) {
        const vk = v[k];
        s = (g[q * nx + ix] + q * q - (g[vk * nx + ix] + vk * vk)) / (2 * q - 2 * vk);
        if (s > z[k]) break;
        k--;
      }
      k++;
      v[k] = q;
      z[k] = s;
      z[k + 1] = INF;
    }
    k = 0;
    for (let q = 0; q < ny; q++) {
      while (z[k + 1] < q) k++;
      const dy = q - v[k];
      out[q * nx + ix] = dy * dy + g[v[k] * nx + ix];
    }
  }
  return out;
}

function buildMorphClosedWebMask(nx, ny, ox, oy, dxy, segs, bossRadius, dilateMm = 5.2, erodeMm = 5.4) {
  const seed = new Uint8Array(nx * ny);
  const bossR2 = bossRadius * bossRadius;
  for (let iy = 0; iy < ny; iy++) {
    const y = oy + (iy + 0.5) * dxy;
    const off = iy * nx;
    for (let ix = 0; ix < nx; ix++) {
      const x = ox + (ix + 0.5) * dxy;
      if (x * x + y * y <= bossR2 || inSegments2D(x, y, segs)) {
        seed[off + ix] = 1;
      }
    }
  }

  // Dilate by +dilateMm (cells within dilateMm of seed=1)
  const distToSeedSq = edt2DSquared(seed, nx, ny, 1);
  const dilateCellsSq = (dilateMm / dxy) ** 2;
  const dilated = new Uint8Array(nx * ny);
  for (let i = 0; i < seed.length; i++) {
    if (distToSeedSq[i] <= dilateCellsSq) dilated[i] = 1;
  }

  // Erode by -erodeMm (cells at least erodeMm away from dilated=0)
  const distToEmptySq = edt2DSquared(dilated, nx, ny, 0);
  const erodeCellsSq = (erodeMm / dxy) ** 2;
  const closed = new Uint8Array(nx * ny);
  for (let i = 0; i < seed.length; i++) {
    if (distToEmptySq[i] >= erodeCellsSq) closed[i] = 1;
  }
  return closed;
}

function buildSlabMesh({ minX, maxX, minY, maxY, maxZ, dxy, dz, smoothPasses = 2, prepare2DFn, testFn }) {
  const pad = Math.max(6.2, dxy * 3);
  const ox = minX - pad;
  const oy = minY - pad;
  const nx = Math.ceil((maxX - minX + pad * 2) / dxy);
  const ny = Math.ceil((maxY - minY + pad * 2) / dxy);
  const nz = Math.max(2, Math.round(maxZ / dz));
  const grid = new Uint8Array(nx * ny * nz);
  const strideZ = nx * ny;
  const ctx2D = prepare2DFn ? prepare2DFn({ nx, ny, ox, oy, dxy }) : null;

  for (let iz = 0; iz < nz; iz++) {
    const z = (iz + 0.5) * dz;
    const zOff = iz * strideZ;
    for (let iy = 0; iy < ny; iy++) {
      const y = oy + (iy + 0.5) * dxy;
      const yOff = zOff + iy * nx;
      for (let ix = 0; ix < nx; ix++) {
        const x = ox + (ix + 0.5) * dxy;
        if (testFn(x, y, z, ix, iy, ctx2D)) {
          grid[yOff + ix] = 1;
        }
      }
    }
  }

  return extractManifoldMesh(grid, nx, ny, nz, ox, oy, dxy, dxy, dz, smoothPasses);
}

// ============================================================================
// INDIVIDUAL PRINTABLE PART GENERATORS (ALL Z=0, WATERTIGHT, SHELLS=1)
// ============================================================================

/**
 * Free-standing 3D sculpted letter piece (NO circular poker-chip disc!).
 * Uses 2D morphological closing on Z = 0..2.0 mm so hollow 'O' centers, 'c l' duals,
 * and 'i'/'j' dots fuse cleanly to the underside 45-deg vaulted hex socket (shells=1)
 * while remaining recessed 4.6 mm behind the proud white front 3D letter!
 */
export function buildLetterTileMesh(slot, opts = {}) {
  const letterSize = Number(opts.letterSize ?? opts.tileDiameter ?? KINETIC_DEFAULTS.letterSize);
  const letterThickness = Number(opts.letterThickness ?? KINETIC_DEFAULTS.letterThickness);
  const pressClr = KINETIC_DEFAULTS.pressClearance;
  const isPlanet = slot.mode === "planet_1to1" || slot.mode === "planet_3to2";
  const sockAf = (isPlanet ? 11.6 : KINETIC_DEFAULTS.hexAfTile) + 2 * pressClr;
  const segs = buildTileSymbolSegments(slot, letterSize);

  let minX = -(sockAf * 0.5 + 3.5);
  let maxX = sockAf * 0.5 + 3.5;
  let minY = minX;
  let maxY = maxX;
  for (const [x1, y1, x2, y2, r] of segs) {
    minX = Math.min(minX, x1 - r, x2 - r);
    maxX = Math.max(maxX, x1 + r, x2 + r);
    minY = Math.min(minY, y1 - r, y2 - r);
    maxY = Math.max(maxY, y1 + r, y2 + r);
  }

  const webH = 2.0;
  const bossH = 3.4;

  return buildSlabMesh({
    minX,
    maxX,
    minY,
    maxY,
    maxZ: letterThickness,
    dxy: opts.fastPreview ? 0.44 : 0.34,
    dz: 0.36,
    smoothPasses: 2,
    prepare2DFn({ nx, ny, ox, oy, dxy }) {
      return {
        nx,
        closedWeb: buildMorphClosedWebMask(nx, ny, ox, oy, dxy, segs, sockAf * 0.5 + 2.2, 5.2, 5.4),
      };
    },
    testFn(x, y, z, ix, iy, ctx) {
      // Underside hex socket with 45-deg conical ceiling (zero supports!)
      if (z < 1.95) {
        if (inHex2D(x, y, sockAf)) return false;
      } else if (z < 2.95) {
        const shrinkAf = sockAf * Math.max(0, 1 - (z - 1.95) / 1.0);
        if (shrinkAf > 0.35 && inHex2D(x, y, shrinkAf)) return false;
      }

      // Chamfered rear socket collar on Z = 0..bossH
      if (z <= bossH) {
        const t = z / bossH;
        const collarR = sockAf * 0.5 + (2.5 - 0.7 * t);
        if (x * x + y * y <= collarR * collarR) return true;
      }

      // Recessed contour-hugging morphological-closing web on Z = 0..webH
      if (z <= webH && ctx.closedWeb[iy * ctx.nx + ix] === 1) {
        return true;
      }

      // Full-thickness free-standing 3D letter strokes!
      return inSegments2D(x, y, segs);
    },
  });
}

export function buildSunGearMesh(opts = {}) {
  const planetMod = (2 * KINETIC_DEFAULTS.orbitR) / 40;
  const hexBoreAf = KINETIC_DEFAULTS.hexAfSun + 2 * KINETIC_DEFAULTS.pressClearance;
  const rMax = 16.5;

  return buildSlabMesh({
    minX: -rMax,
    maxX: rMax,
    minY: -rMax,
    maxY: rMax,
    maxZ: 7.6,
    dxy: opts.fastPreview ? 0.5 : 0.32,
    dz: 0.38,
    smoothPasses: 1,
    testFn(x, y, z) {
      if (inHex2D(x, y, hexBoreAf)) return false;
      const teeth = z <= 3.8 ? 24 : 20;
      return inSpurGear2D(x, y, teeth, planetMod, KINETIC_DEFAULTS.gearBacklash);
    },
  });
}

export function buildPlanetGearMesh(ratioType = "planet_1to1", opts = {}) {
  const planetMod = (2 * KINETIC_DEFAULTS.orbitR) / 40;
  const boreR = KINETIC_DEFAULTS.planetPinD * 0.5 + KINETIC_DEFAULTS.rotaryClearance;
  const is1to1 = ratioType === "planet_1to1";
  const teeth = is1to1 ? 20 : 16;
  const gearTopZ = is1to1 ? 3.8 : 7.6;
  const rMax = is1to1 ? 14.2 : 11.8;

  return buildSlabMesh({
    minX: -rMax,
    maxX: rMax,
    minY: -rMax,
    maxY: rMax,
    maxZ: 9.6,
    dxy: opts.fastPreview ? 0.48 : 0.3,
    dz: 0.4,
    smoothPasses: 1,
    testFn(x, y, z) {
      if (x * x + y * y <= boreR * boreR) return false;
      if (z <= gearTopZ) {
        return inSpurGear2D(x, y, teeth, planetMod, KINETIC_DEFAULTS.gearBacklash);
      }
      return inHex2D(x, y, 11.6);
    },
  });
}

export function buildCarrierGearMesh(side, slots, opts = {}) {
  const { mainPitchR, mainTeeth, orbitR, carrierH, journalD, planetPinD, hexAfTile, rotaryClearance, pressClearance, gearBacklash } =
    KINETIC_DEFAULTS;
  const mainMod = (2 * mainPitchR) / mainTeeth;
  const rimInR = mainPitchR - mainMod * 1.2 - 5.0; // ~42.6 mm open inner rim
  const spokeH = 4.6;
  const boreR = journalD * 0.5 + rotaryClearance;
  const hubR = boreR + 3.2;
  const phase = side === "R" ? 180 / mainTeeth : 0;
  const sideSlots = slots.filter((s) => s.side === side);
  const hasFixed = sideSlots.some((s) => s.mode !== "planet_1to1" && s.mode !== "planet_3to2");
  const maxZ = hasFixed ? carrierH + 7.8 : carrierH + 5.2;
  const rBound = mainPitchR + mainMod;

  return buildSlabMesh({
    minX: -rBound,
    maxX: rBound,
    minY: -rBound,
    maxY: rBound,
    maxZ,
    dxy: opts.fastPreview ? 0.72 : 0.48,
    dz: 0.7,
    smoothPasses: 1,
    testFn(x, y, z) {
      const r2 = x * x + y * y;
      if (r2 <= boreR * boreR) return false;

      // Orbital mounts at dx = +/- orbitR
      for (const s of sideSlots) {
        const lx = x - s.dx;
        const lr2 = lx * lx + y * y;
        const isPla = s.mode === "planet_1to1" || s.mode === "planet_3to2";
        if (isPla) {
          if (z <= spokeH + 0.8 && lr2 <= (planetPinD * 0.5 + 2.1) ** 2) return true;
          if (z <= carrierH + 5.2 && lr2 <= (planetPinD * 0.5) ** 2) return true;
        } else {
          if (z <= carrierH + 4.8 && lr2 <= 5.3 ** 2) return true;
          if (z <= carrierH + 7.8 && inHex2D(lx, y, hexAfTile - 2 * pressClearance)) return true;
        }
      }

      // Center bearing hub collar
      if (z <= carrierH && r2 <= hubR * hubR) return true;

      // 6 sleek radial spokes (open pie-slice windows between spokes!)
      if (z <= spokeH && r2 <= (rimInR + 1.0) ** 2) {
        if (r2 <= (boreR + 4.2) ** 2) return true;
        for (const dx of [-orbitR, orbitR]) {
          if ((x - dx) ** 2 + y * y <= 7.0 ** 2) return true;
        }
        for (const deg of [0, 60, 120]) {
          const rad = (deg * Math.PI) / 180;
          const perp = Math.abs(-x * Math.sin(rad) + y * Math.cos(rad));
          if (perp <= (deg === 0 ? 4.8 : 3.4)) return true;
        }
      }

      // Outer toothed spur-gear ring (no solid floor!)
      if (z <= carrierH && r2 >= rimInR * rimInR) {
        return inSpurGear2D(x, y, mainTeeth, mainMod, gearBacklash, phase);
      }
      return false;
    },
  });
}

export function buildBaseFrameMesh(opts = {}) {
  const { mainPitchR, baseStrutH, standLegDrop, standFootDepth, carrierH, journalD, hexAfSun, pressClearance } =
    KINETIC_DEFAULTS;
  const footY = -standLegDrop;
  const postTopJournal = baseStrutH + 1.4 + carrierH;
  const maxZ = Math.max(standFootDepth, postTopJournal + 7.4);

  const strutSegs = [
    [-mainPitchR, 0, 0, -10.0, 5.75],
    [mainPitchR, 0, 0, -10.0, 5.75],
    [-mainPitchR, 0, -mainPitchR - 18.0, footY + 4.5, 5.0],
    [-mainPitchR, 0, -mainPitchR + 18.0, footY + 4.5, 5.0],
    [mainPitchR, 0, mainPitchR - 18.0, footY + 4.5, 5.0],
    [mainPitchR, 0, mainPitchR + 18.0, footY + 4.5, 5.0],
    [-mainPitchR + 18.0, footY + 4.5, mainPitchR - 18.0, footY + 4.5, 3.8],
  ];

  return buildSlabMesh({
    minX: -(mainPitchR + 25.0),
    maxX: mainPitchR + 25.0,
    minY: footY - 1.0,
    maxY: 13.0,
    maxZ,
    dxy: opts.fastPreview ? 0.85 : 0.58,
    dz: 0.78,
    smoothPasses: 1,
    testFn(x, y, z) {
      // Left & Right stationary axle posts + integrated desk feet
      for (const sx of [-mainPitchR, mainPitchR]) {
        const lx = x - sx;
        const lr2 = lx * lx + y * y;
        if (z <= baseStrutH && lr2 <= (journalD * 0.5 + 5.5) ** 2) return true;
        if (z <= baseStrutH + 1.0 && lr2 <= (journalD * 0.5 + 3.0) ** 2) return true;
        if (z <= postTopJournal && lr2 <= (journalD * 0.5) ** 2) return true;
        if (z <= postTopJournal + 7.4 && inHex2D(lx, y, hexAfSun - 2 * pressClearance)) return true;

        // Integrated front-extending desk sole (Z = 0..30 mm -> zero supports on print bed!)
        if (z <= standFootDepth && inRoundedBox2D(x, y, sx, footY + 3.2, 23.6, 3.2, 1.6)) {
          return true;
        }

        // 45-deg gusset ribs tying the footpad into the splayed V-legs
        if (z >= baseStrutH - 0.4 && z <= baseStrutH + 16.0) {
          const dz = z - (baseStrutH - 0.4);
          const dy = y - (footY + 5.0);
          if (dy >= 0 && dy + dz <= 16.0) {
            if (Math.abs(lx + 18.0) <= 3.5 || Math.abs(lx - 18.0) <= 3.5) return true;
          }
        }
      }

      if (z <= baseStrutH && inSegments2D(x, y, strutSegs)) {
        return true;
      }
      return false;
    },
  });
}

// ============================================================================
// BINARY STL MERGER & POSED KINEMATIC RIG FOR 60-FPS THREE.JS ANIMATION
// ============================================================================

function transformPositionsZUp(srcPos, { tx = 0, ty = 0, tz = 0, rotZDeg = 0, flipX180 = false }) {
  const out = new Float32Array(srcPos.length);
  const rad = (rotZDeg * Math.PI) / 180;
  const c = Math.cos(rad);
  const s = Math.sin(rad);

  for (let i = 0; i < srcPos.length; i += 9) {
    // Transform triangle vertices
    const pts = [];
    for (let k = 0; k < 3; k++) {
      let x = srcPos[i + k * 3];
      let y = srcPos[i + k * 3 + 1];
      let z = srcPos[i + k * 3 + 2];
      if (flipX180) {
        y = -y;
        z = -z;
      }
      const rx = x * c - y * s + tx;
      const ry = x * s + y * c + ty;
      const rz = z + tz;
      pts.push([rx, ry, rz]);
    }
    // Note: Rx(180) has det = +1, Rz(theta) has det = +1 -> triangle winding stays outward!
    for (let k = 0; k < 3; k++) {
      out[i + k * 3] = pts[k][0];
      out[i + k * 3 + 1] = pts[k][1];
      out[i + k * 3 + 2] = pts[k][2];
    }
  }
  return out;
}

export function packPositionsToBinaryStl(posChunks, headerText = "3D Prints Studio - Kinetic Two-Word Sign STL") {
  let totalFloats = 0;
  for (const arr of posChunks) totalFloats += arr.length;
  const triCount = Math.floor(totalFloats / 9);
  const positions = new Float32Array(totalFloats);
  const stlBuffer = new ArrayBuffer(84 + triCount * 50);
  const view = new DataView(stlBuffer);

  for (let i = 0; i < Math.min(80, headerText.length); i++) {
    view.setUint8(i, headerText.charCodeAt(i));
  }
  view.setUint32(80, triCount, true);

  let pOff = 0;
  let bOff = 84;
  let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity, minZ = Infinity, maxZ = -Infinity;

  for (const chunk of posChunks) {
    for (let i = 0; i < chunk.length; i += 9) {
      const ax = chunk[i], ay = chunk[i + 1], az = chunk[i + 2];
      const bx = chunk[i + 3], by = chunk[i + 4], bz = chunk[i + 5];
      const cx = chunk[i + 6], cy = chunk[i + 7], cz = chunk[i + 8];

      positions.set(chunk.subarray(i, i + 9), pOff);
      pOff += 9;

      minX = Math.min(minX, ax, bx, cx);
      maxX = Math.max(maxX, ax, bx, cx);
      minY = Math.min(minY, ay, by, cy);
      maxY = Math.max(maxY, ay, by, cy);
      minZ = Math.min(minZ, az, bz, cz);
      maxZ = Math.max(maxZ, az, bz, cz);

      const ux = bx - ax, uy = by - ay, uz = bz - az;
      const vx = cx - ax, vy = cy - ay, vz = cz - az;
      let nx = uy * vz - uz * vy;
      let ny = uz * vx - ux * vz;
      let nz = ux * vy - uy * vx;
      const len = Math.hypot(nx, ny, nz) || 1;

      view.setFloat32(bOff, nx / len, true);
      view.setFloat32(bOff + 4, ny / len, true);
      view.setFloat32(bOff + 8, nz / len, true);
      view.setFloat32(bOff + 12, ax, true);
      view.setFloat32(bOff + 16, ay, true);
      view.setFloat32(bOff + 20, az, true);
      view.setFloat32(bOff + 24, bx, true);
      view.setFloat32(bOff + 28, by, true);
      view.setFloat32(bOff + 32, bz, true);
      view.setFloat32(bOff + 36, cx, true);
      view.setFloat32(bOff + 40, cy, true);
      view.setFloat32(bOff + 44, cz, true);
      view.setUint16(bOff + 48, 0, true);
      bOff += 50;
    }
  }

  return {
    positions,
    stlBuffer,
    tris: triCount,
    sizeMm: triCount ? [+(maxX - minX).toFixed(1), +(maxY - minY).toFixed(1), +(maxZ - minZ).toFixed(1)] : [0, 0, 0],
    minZ: triCount ? +minZ.toFixed(3) : 0,
  };
}

/**
 * Compute local mechanism placements for all assembly components at `turnAngleDeg` (0..180).
 */
export function computeKineticTransforms(slots, turnAngleDeg = 0) {
  const { mainPitchR, baseStrutH, carrierH } = KINETIC_DEFAULTS;
  const angL = Number(turnAngleDeg) || 0;
  const angR = -angL;
  const zCarrier = baseStrutH + 1.1;
  const zSun = zCarrier + 4.8;
  const zTile = zCarrier + carrierH + 5.0;

  const slotPoses = slots.map((s) => {
    const carrierAng = s.side === "L" ? angL : angR;
    const cx = s.side === "L" ? -mainPitchR : mainPitchR;
    const rad = (carrierAng * Math.PI) / 180;
    const wx = cx + s.dx * Math.cos(rad);
    const wy = s.dx * Math.sin(rad);
    const tileRot = s.mode === "planet_1to1" ? 0 : s.mode === "planet_3to2" ? -0.5 * carrierAng : carrierAng;
    return { wx, wy, zPlanet: zCarrier + 4.8, zTile, tileRot };
  });

  return { mainPitchR, angL, angR, zCarrier, zSun, zTile, slotPoses };
}

/**
 * Build reusable component meshes for the interactive 3D planetary sign rig.
 */
export function buildKineticAssemblyRig(opts = {}) {
  const slots = buildKineticSlots(opts.word1, opts.word2);
  const fastOpts = { ...opts, fastPreview: opts.fastPreview ?? true };

  const base = buildBaseFrameMesh(fastOpts);
  const sun = buildSunGearMesh(fastOpts);
  const gearL = buildCarrierGearMesh("L", slots, fastOpts);
  const gearR = buildCarrierGearMesh("R", slots, fastOpts);

  const need1to1 = slots.some((s) => s.mode === "planet_1to1");
  const need3to2 = slots.some((s) => s.mode === "planet_3to2");
  const planet1to1 = need1to1 ? buildPlanetGearMesh("planet_1to1", fastOpts) : null;
  const planet3to2 = need3to2 ? buildPlanetGearMesh("planet_3to2", fastOpts) : null;
  const tiles = slots.map((s) => buildLetterTileMesh(s, { ...opts, fastPreview: false }));

  return { slots, base, sun, gearL, gearR, planet1to1, planet3to2, tiles };
}

/**
 * Export any selected target ('assembly', 'tiles_plate', 'base_frame', 'gear_left',
 * 'gear_right', 'sun_gear', 'planet_1to1', 'planet_3to2', 'tile_1'..'tile_4') as a binary STL.
 */
export function generateKineticExportMesh(partId, opts = {}) {
  const slots = buildKineticSlots(opts.word1, opts.word2);
  const hq = { ...opts, fastPreview: false };

  if (partId === "base_frame") return buildBaseFrameMesh(hq);
  if (partId === "sun_gear") return buildSunGearMesh(hq);
  if (partId === "planet_1to1") return buildPlanetGearMesh("planet_1to1", hq);
  if (partId === "planet_3to2") return buildPlanetGearMesh("planet_3to2", hq);
  if (partId === "gear_left") return buildCarrierGearMesh("L", slots, hq);
  if (partId === "gear_right") return buildCarrierGearMesh("R", slots, hq);

  if ((partId.startsWith("letter_") || partId.startsWith("tile_")) && partId !== "letters_plate" && partId !== "tiles_plate") {
    const idx = Math.max(0, Math.min(3, Number(partId.split("_")[1]) - 1));
    return buildLetterTileMesh(slots[idx], hq);
  }

  if (partId === "letters_plate" || partId === "tiles_plate") {
    const spacing = Number(opts.letterSize ?? opts.tileDiameter ?? 45) + 8;
    const offsets = [
      [-spacing * 0.5, spacing * 0.5],
      [spacing * 0.5, spacing * 0.5],
      [-spacing * 0.5, -spacing * 0.5],
      [spacing * 0.5, -spacing * 0.5],
    ];
    const chunks = slots.map((s, i) => {
      const m = buildLetterTileMesh(s, hq);
      return transformPositionsZUp(m.positions, { tx: offsets[i][0], ty: offsets[i][1], tz: 0 });
    });
    return packPositionsToBinaryStl(chunks, "3D Prints Studio - 4 Custom 3D Letters Plate STL");
  }

  // Default: posed assembly at opts.turnAngle
  const rig = buildKineticAssemblyRig(opts);
  return exportPosedAssemblyFromRig(rig, Number(opts.turnAngle ?? 0));
}

function standUprightZUp(srcPos, footDepth = KINETIC_DEFAULTS.standFootDepth, legDrop = KINETIC_DEFAULTS.standLegDrop) {
  const out = new Float32Array(srcPos.length);
  const yShift = footDepth * 0.45;
  for (let i = 0; i < srcPos.length; i += 3) {
    const x = srcPos[i];
    const y = srcPos[i + 1];
    const z = srcPos[i + 2];
    // Rx(+90 deg) has det = +1: (x, y, z) -> (x, -z + yShift, y + legDrop)
    out[i] = x;
    out[i + 1] = -z + yShift;
    out[i + 2] = y + legDrop;
  }
  return out;
}

export function exportPosedAssemblyFromRig(rig, turnAngleDeg = 0) {
  const pose = computeKineticTransforms(rig.slots, turnAngleDeg);
  const rawChunks = [
    rig.base.positions,
    transformPositionsZUp(rig.sun.positions, { tx: -pose.mainPitchR, ty: 0, tz: pose.zSun + 7.6, flipX180: true }),
    transformPositionsZUp(rig.sun.positions, { tx: pose.mainPitchR, ty: 0, tz: pose.zSun + 7.6, flipX180: true }),
    transformPositionsZUp(rig.gearL.positions, { tx: -pose.mainPitchR, ty: 0, tz: pose.zCarrier, rotZDeg: pose.angL }),
    transformPositionsZUp(rig.gearR.positions, { tx: pose.mainPitchR, ty: 0, tz: pose.zCarrier, rotZDeg: pose.angR }),
  ];

  rig.slots.forEach((s, i) => {
    const sp = pose.slotPoses[i];
    if (s.mode === "planet_1to1" && rig.planet1to1) {
      rawChunks.push(transformPositionsZUp(rig.planet1to1.positions, { tx: sp.wx, ty: sp.wy, tz: sp.zPlanet, rotZDeg: sp.tileRot }));
    } else if (s.mode === "planet_3to2" && rig.planet3to2) {
      rawChunks.push(transformPositionsZUp(rig.planet3to2.positions, { tx: sp.wx, ty: sp.wy, tz: sp.zPlanet, rotZDeg: sp.tileRot }));
    }
    rawChunks.push(transformPositionsZUp(rig.tiles[i].positions, { tx: sp.wx, ty: sp.wy, tz: sp.zTile, rotZDeg: sp.tileRot }));
  });

  const chunks = rawChunks.map((c) => standUprightZUp(c));
  return packPositionsToBinaryStl(chunks, "3D Prints Studio - Upright Kinetic Sign Assembly STL");
}

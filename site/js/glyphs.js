/**
 * Clean-room parametric vector stem-decomposition engine for 180-degree
 * calligraphic rotational ambigrams.
 *
 * Coordinate convention per glyph variant (stems in {1, 2, 3}):
 *   - Stem j (0 <= j < stems) is centered at local x = j, meeting the 180-deg
 *     symmetry midline at y = 0 with vertical stroke tangent.
 *   - Lowercase x-height is y = 1.25; ascender / cap-height is y = 2.08.
 *   - Each segment is [x1, y1, x2, y2, widthScale] in units of stemPitch.
 */

export const GLYPH_LIBRARY = {
  // ---- A ----
  a1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [-0.36, 1.22, 0.02, 1.26, 0.82],
      [-0.40, 0.70, 0, 0.74, 0.78],
      [-0.40, 0.24, -0.40, 0.70, 0.78],
      [-0.40, 0.24, 0, 0.20, 0.78],
    ],
  },
  a2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 0.78, 1.0],
      [1, -0.04, 1, 1.26, 1.0],
      [0.08, 1.24, 1, 1.24, 0.90],
      [0, 0.72, 1, 0.72, 0.82],
    ],
  },
  a2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0.12, 2.04, 1.0],
      [1, -0.04, 0.88, 2.04, 1.0],
      [0.12, 2.04, 0.88, 2.04, 0.95],
      [0.04, 0.82, 0.96, 0.82, 0.85],
    ],
  },

  // ---- B ----
  b2: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [-0.22, 2.06, 0.04, 2.08, 0.82],
      [0, 1.22, 0.92, 1.18, 0.92],
      [0.92, 1.18, 1, 0.92, 0.95],
      [1, -0.04, 1, 0.92, 1.0],
    ],
  },
  b2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0, 2.06, 0.88, 2.02, 0.92],
      [0.88, 2.02, 0.88, 1.14, 0.90],
      [0, 1.12, 0.98, 1.06, 0.88],
      [1, -0.04, 1, 1.06, 1.0],
    ],
  },

  // ---- C ----
  c1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.22, 1.0],
      [0, 1.22, 0.42, 1.22, 0.88],
      [0.42, 1.22, 0.42, 0.98, 0.80],
    ],
  },
  c2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.24, 1.0],
      [0, 1.24, 1, 1.24, 0.92],
      [1, 0.92, 1, 1.24, 0.90],
    ],
  },
  c2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.06, 1.0],
      [0, 2.06, 1, 2.06, 0.95],
      [1, 1.58, 1, 2.06, 0.90],
    ],
  },

  // ---- D ----
  d2: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.14, 1.0],
      [0, 1.14, 1, 1.22, 0.92],
      [1, -0.04, 1, 2.08, 1.0],
      [0.80, 2.08, 1.18, 2.08, 0.80],
    ],
  },
  d2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [-0.18, 2.08, 0.76, 2.06, 0.95],
      [0.76, 2.06, 1, 1.62, 0.95],
      [1, -0.04, 1, 1.62, 1.0],
    ],
  },

  // ---- E ----
  e1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.24, 1.0],
      [0, 1.24, 0.40, 1.24, 0.85],
      [0.40, 0.70, 0.40, 1.24, 0.80],
      [0, 0.70, 0.40, 0.70, 0.82],
    ],
  },
  e2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.24, 1.0],
      [0, 1.24, 1, 1.24, 0.92],
      [1, 0.64, 1, 1.24, 0.92],
      [0, 0.64, 1, 0.64, 0.85],
    ],
  },
  e2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0, 2.08, 1, 2.08, 0.95],
      [0, 1.06, 0.82, 1.06, 0.88],
    ],
  },

  // ---- F ----
  f1: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.98, 1.0],
      [0, 1.98, 0.48, 2.08, 0.90],
      [-0.32, 1.20, 0.44, 1.20, 0.86],
    ],
  },
  f1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0, 2.08, 0.62, 2.08, 0.95],
      [-0.24, 1.16, 0.50, 1.16, 0.88],
    ],
  },

  // ---- G ----
  g2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, 0.56, 0, 1.24, 0.95],
      [0, 1.24, 1, 1.24, 0.92],
      [0, 0.56, 1, 0.56, 0.86],
      [1, -0.04, 1, 1.28, 1.0],
    ],
  },
  g2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 2.06, 1.0],
      [0, 2.06, 1, 2.06, 0.95],
      [1, 1.64, 1, 2.06, 0.88],
      [0.46, 0.88, 1, 0.88, 0.88],
      [1, -0.04, 1, 0.88, 1.0],
    ],
  },

  // ---- H ----
  h2: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [-0.20, 2.08, 0.04, 2.08, 0.80],
      [0, 1.16, 0.45, 1.28, 0.92],
      [0.45, 1.28, 1, 1.14, 0.92],
      [1, -0.04, 1, 1.14, 1.0],
    ],
  },
  h2i: {
    stems: 2,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [1, -0.04, 1, 2.08, 1.0],
      [0, 1.04, 1, 1.04, 0.92],
    ],
  },

  // ---- I ----
  i1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    hasDot: true,
    segs: [
      [0, -0.04, 0, 1.10, 1.0],
      [-0.16, 1.10, 0.04, 1.10, 0.78],
      [0, 1.68, 0, 2.04, 1.05],
    ],
  },
  i1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.06, 1.0],
      [-0.36, 2.06, 0.36, 2.06, 0.90],
    ],
  },

  // ---- J ----
  j1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    hasDot: true,
    segs: [
      [0, -0.04, 0, 1.10, 1.0],
      [0, 1.68, 0, 2.04, 1.05],
    ],
  },
  j2: {
    stems: 2,
    cap: false,
    topBridge: false,
    needsBottomBridge: true,
    hasDot: true,
    segs: [
      [0, -0.04, 0, 0.42, 1.0],
      [0, 0.16, 1, 0.08, 0.88],
      [1, -0.04, 1, 1.10, 1.0],
      [1, 1.68, 1, 2.04, 1.05],
    ],
  },
  j2i: {
    stems: 2,
    cap: true,
    topBridge: false,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 0.56, 1.0],
      [0, 0.18, 1, 0.10, 0.88],
      [1, -0.04, 1, 2.08, 1.0],
      [0.64, 2.08, 1.24, 2.08, 0.90],
    ],
  },

  // ---- K ----
  k2: {
    stems: 2,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0.08, 0.84, 0.98, 1.44, 0.88],
      [0.34, 0.98, 1, 0.42, 0.90],
      [1, -0.04, 1, 0.42, 1.0],
    ],
  },
  k2i: {
    stems: 2,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0.08, 0.94, 1, 2.04, 0.90],
      [0.36, 1.14, 1, 0.44, 0.92],
      [1, -0.04, 1, 0.44, 1.0],
    ],
  },

  // ---- L ----
  l1: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [-0.22, 2.08, 0.06, 2.08, 0.82],
    ],
  },

  // ---- M ----
  m2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.30, 1.0],
      [1, -0.04, 1, 1.30, 1.0],
      [0, 1.26, 0.50, 0.68, 0.86],
      [0.50, 0.68, 1, 1.26, 0.86],
    ],
  },
  m2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [1, -0.04, 1, 2.08, 1.0],
      [0, 2.02, 0.50, 1.12, 0.90],
      [0.50, 1.12, 1, 2.02, 0.90],
    ],
  },
  m3: {
    stems: 3,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [1, -0.04, 1, 1.22, 1.0],
      [2, -0.04, 2, 1.22, 1.0],
      [0, 1.18, 0.50, 1.30, 0.90],
      [0.50, 1.30, 1, 1.18, 0.90],
      [1, 1.18, 1.50, 1.30, 0.90],
      [1.50, 1.30, 2, 1.18, 0.90],
    ],
  },

  // ---- N ----
  n2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.28, 1.0],
      [-0.18, 1.24, 0.04, 1.26, 0.80],
      [0, 1.16, 0.50, 1.28, 0.92],
      [0.50, 1.28, 1, 1.16, 0.92],
      [1, -0.04, 1, 1.16, 1.0],
    ],
  },
  n2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [1, -0.04, 1, 2.08, 1.0],
      [0, 1.98, 1, 0.42, 0.90],
    ],
  },

  // ---- O ----
  o1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.28, 0.26, -0.28, 1.18, 0.78],
      [0.28, 0.26, 0.28, 1.18, 0.78],
      [-0.28, 1.18, 0.28, 1.18, 0.82],
      [-0.28, 0.26, 0, 0.12, 0.82],
      [0.28, 0.26, 0, 0.12, 0.82],
      [0, -0.04, 0, 0.22, 1.0],
    ],
  },
  o2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.14, 1.0],
      [1, -0.04, 1, 1.14, 1.0],
      [0, 1.14, 0.24, 1.28, 0.92],
      [0.24, 1.28, 0.76, 1.28, 0.92],
      [0.76, 1.28, 1, 1.14, 0.92],
    ],
  },

  // ---- P ----
  p1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.28, 1.0],
      [0, 1.24, 0.52, 1.20, 0.88],
      [0.52, 0.58, 0.52, 1.20, 0.86],
      [0, 0.58, 0.52, 0.58, 0.86],
    ],
  },
  p1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0, 2.06, 0.58, 2.02, 0.92],
      [0.58, 1.12, 0.58, 2.02, 0.90],
      [0, 1.12, 0.58, 1.12, 0.88],
    ],
  },
  p2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.28, 1.0],
      [0, 1.24, 1, 1.20, 0.92],
      [1, 0.58, 1, 1.20, 0.92],
      [0, 0.58, 1, 0.58, 0.86],
    ],
  },

  // ---- Q ----
  q2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, 0.56, 0, 1.22, 0.92],
      [0, 1.22, 1, 1.26, 0.92],
      [0, 0.56, 1, 0.56, 0.86],
      [1, -0.04, 1, 1.28, 1.0],
    ],
  },

  // ---- R ----
  r1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.28, 1.0],
      [0, 1.04, 0.24, 1.28, 0.88],
      [0.24, 1.28, 0.44, 1.20, 0.84],
    ],
  },
  r2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 1.28, 1.0],
      [-0.16, 1.24, 0.04, 1.26, 0.80],
      [0, 1.12, 0.56, 1.28, 0.90],
      [0.56, 1.28, 1, 1.12, 0.88],
      [1, 0.88, 1, 1.12, 0.86],
    ],
  },
  r2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [0, 2.06, 0.94, 2.02, 0.92],
      [0.94, 1.12, 0.94, 2.02, 0.90],
      [0, 1.12, 0.94, 1.12, 0.88],
      [0.38, 1.12, 1, 0.38, 0.90],
      [1, -0.04, 1, 0.38, 1.0],
    ],
  },

  // ---- S ----
  s1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0.24, 0.38, 0.92],
      [0.24, 0.38, -0.26, 0.88, 0.88],
      [-0.26, 0.88, 0, 1.26, 0.88],
      [0, 1.26, 0.36, 1.22, 0.86],
    ],
  },
  s2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, 0.74, 0, 1.26, 0.92],
      [0, 1.26, 0.96, 1.26, 0.92],
      [0, 0.74, 1, 0.52, 0.90],
      [1, -0.04, 1, 0.52, 1.0],
    ],
  },
  s2i: {
    stems: 2,
    cap: true,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, 1.16, 0, 2.06, 0.94],
      [0, 2.06, 0.98, 2.06, 0.94],
      [0, 1.16, 1, 0.82, 0.92],
      [1, -0.04, 1, 0.82, 1.0],
    ],
  },

  // ---- T ----
  t1: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.06, 1.0],
      [-0.40, 1.22, 0.42, 1.22, 0.88],
    ],
  },
  t1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [0, -0.04, 0, 2.08, 1.0],
      [-0.52, 2.08, 0.52, 2.08, 0.95],
    ],
  },

  // ---- U ----
  u2: {
    stems: 2,
    cap: false,
    topBridge: false,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [-0.16, 1.26, 0.04, 1.26, 0.80],
      [1, -0.04, 1, 1.26, 1.0],
    ],
  },

  // ---- V ----
  v1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.34, 1.26, 0, 0.24, 0.88],
      [0.34, 1.26, 0, 0.24, 0.88],
      [0, -0.04, 0, 0.30, 1.0],
    ],
  },
  v1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.42, 2.06, 0, 0.30, 0.92],
      [0.42, 2.06, 0, 0.30, 0.92],
      [0, -0.04, 0, 0.34, 1.0],
    ],
  },
  v2: {
    stems: 2,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.08, 1.28, 0.28, 0.26, 0.92],
      [0.28, 0.26, 0, 0.08, 0.90],
      [0, -0.04, 0, 0.20, 1.0],
      [0.28, 0.26, 0.72, 0.26, 0.86],
      [1.08, 1.28, 0.72, 0.26, 0.92],
      [0.72, 0.26, 1, 0.08, 0.90],
      [1, -0.04, 1, 0.20, 1.0],
    ],
  },

  // ---- W ----
  w2: {
    stems: 2,
    cap: false,
    topBridge: false,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [1, -0.04, 1, 1.26, 1.0],
      [0, 0.34, 0.50, 0.98, 0.84],
      [0.50, 0.98, 1, 0.34, 0.84],
    ],
  },
  w3: {
    stems: 3,
    cap: false,
    topBridge: false,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [1, -0.04, 1, 1.20, 0.96],
      [2, -0.04, 2, 1.26, 1.0],
      [0, 0.34, 0.50, 0.96, 0.84],
      [0.50, 0.96, 1, 0.34, 0.84],
      [1, 0.34, 1.50, 0.96, 0.84],
      [1.50, 0.96, 2, 0.34, 0.84],
    ],
  },

  // ---- X ----
  x2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: false,
    segs: [
      [0, 1.26, 1, 0.22, 0.90],
      [1, 1.26, 0, 0.22, 0.90],
      [0, -0.04, 0, 0.28, 1.0],
      [1, -0.04, 1, 0.28, 1.0],
    ],
  },

  // ---- Y ----
  y1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.36, 1.28, 0, 0.52, 0.88],
      [0.36, 1.28, 0, 0.52, 0.88],
      [0, -0.04, 0, 0.56, 1.0],
    ],
  },
  y1i: {
    stems: 1,
    cap: true,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.44, 2.06, 0, 0.76, 0.92],
      [0.44, 2.06, 0, 0.76, 0.92],
      [0, -0.04, 0, 0.80, 1.0],
    ],
  },
  y2: {
    stems: 2,
    cap: false,
    topBridge: false,
    needsBottomBridge: true,
    segs: [
      [0, -0.04, 0, 1.26, 1.0],
      [1, -0.04, 1, 1.26, 1.0],
      [0, 0.58, 0.50, 0.32, 0.86],
      [0.50, 0.32, 1, 0.58, 0.86],
    ],
  },

  // ---- Z ----
  z1: {
    stems: 1,
    cap: false,
    topBridge: false,
    needsBottomBridge: false,
    segs: [
      [-0.36, 1.26, 0.36, 1.26, 0.88],
      [0.36, 1.26, -0.22, 0.36, 0.86],
      [-0.22, 0.36, 0, 0.14, 0.88],
      [0, -0.04, 0, 0.20, 1.0],
    ],
  },
  z2: {
    stems: 2,
    cap: false,
    topBridge: true,
    needsBottomBridge: true,
    segs: [
      [0, 1.26, 1, 1.26, 0.92],
      [1, 1.26, 0, 0.28, 0.90],
      [0, -0.04, 0, 0.32, 1.0],
    ],
  },
};

/**
 * Positional lookup table (starter, middle, ender) per letter a..z.
 */
export const POSITION_GLYPHS = {
  a: { start: ["a2i", "a2", "a1"], mid: ["a2", "a1"], end: ["a2", "a1"] },
  b: { start: ["b2i", "b2"], mid: ["b2"], end: ["b2"] },
  c: { start: ["c2i", "c2", "c1"], mid: ["c2", "c1"], end: ["c2", "c1"] },
  d: { start: ["d2i", "d2"], mid: ["d2"], end: ["d2"] },
  e: { start: ["e2i", "e2", "e1"], mid: ["e2", "e1"], end: ["e2", "e1"] },
  f: { start: ["f1i", "f1"], mid: ["f1"], end: ["f1"] },
  g: { start: ["g2i", "g2"], mid: ["g2"], end: ["g2"] },
  h: { start: ["h2i", "h2"], mid: ["h2"], end: ["h2"] },
  i: { start: ["i1", "i1i"], mid: ["i1"], end: ["i1"] },
  j: { start: ["j2i", "j1", "j2"], mid: ["j1", "j2"], end: ["j1", "j2"] },
  k: { start: ["k2i", "k2"], mid: ["k2"], end: ["k2"] },
  l: { start: ["l1"], mid: ["l1"], end: ["l1"] },
  m: { start: ["m3", "m2i", "m2"], mid: ["m3", "m2"], end: ["m3", "m2"] },
  n: { start: ["n2i", "n2"], mid: ["n2"], end: ["n2"] },
  o: { start: ["o2", "o1"], mid: ["o2", "o1"], end: ["o2", "o1"] },
  p: { start: ["p1i", "p2", "p1"], mid: ["p2", "p1"], end: ["p1", "p2"] },
  q: { start: ["q2"], mid: ["q2"], end: ["q2"] },
  r: { start: ["r2i", "r2", "r1"], mid: ["r1", "r2"], end: ["r1", "r2"] },
  s: { start: ["s2i", "s2", "s1"], mid: ["s2", "s1"], end: ["s2", "s1"] },
  t: { start: ["t1i", "t1"], mid: ["t1"], end: ["t1"] },
  u: { start: ["u2"], mid: ["u2"], end: ["u2"] },
  v: { start: ["v2", "v1i", "v1"], mid: ["v2", "v1"], end: ["v2", "v1"] },
  w: { start: ["w3", "w2"], mid: ["w3", "w2"], end: ["w3", "w2"] },
  x: { start: ["x2"], mid: ["x2"], end: ["x2"] },
  y: { start: ["y1i", "y1", "y2"], mid: ["y1", "y2"], end: ["y1", "y2"] },
  z: { start: ["z2", "z1"], mid: ["z2", "z1"], end: ["z2", "z1"] },
};

const DIGIT_FALLBACK = {
  "0": "o",
  "1": "l",
  "2": "z",
  "3": "e",
  "4": "a",
  "5": "s",
  "6": "g",
  "7": "t",
  "8": "b",
  "9": "q",
};

export function sanitizeLettersOnly(str) {
  const out = [];
  for (const ch of (str || "").toLowerCase()) {
    if (ch >= "a" && ch <= "z") out.push(ch);
    else if (DIGIT_FALLBACK[ch]) out.push(DIGIT_FALLBACK[ch]);
  }
  return out.join("");
}

export function countPlanStems(plan) {
  let s = 0;
  for (const code of plan) s += GLYPH_LIBRARY[code].stems;
  return s;
}

function enumeratePlansForWord(word, maxPlans = 256) {
  const clean = sanitizeLettersOnly(word);
  if (!clean) return [];
  const choicesPerPos = [];
  for (let i = 0; i < clean.length; i++) {
    const entry = POSITION_GLYPHS[clean[i]];
    if (i === 0) choicesPerPos.push(entry.start);
    else if (i === clean.length - 1) choicesPerPos.push(entry.end);
    else choicesPerPos.push(entry.mid);
  }

  let acc = [[]];
  for (const opts of choicesPerPos) {
    const next = [];
    for (const prefix of acc) {
      for (const g of opts) {
        next.push([...prefix, g]);
        if (next.length >= maxPlans) break;
      }
      if (next.length >= maxPlans) break;
    }
    acc = next;
  }
  return acc;
}

/**
 * Score optical legibility of pairing planA (upright) with planB (180-deg rotated).
 */
function scoreCandidatePair(planA, planB) {
  const total = countPlanStems(planA);
  // Build per-stem metadata arrays of length `total`
  const expand = (plan) => {
    const arr = [];
    plan.forEach((code, glyphIdx) => {
      const g = GLYPH_LIBRARY[code];
      for (let local = 0; local < g.stems; local++) {
        arr.push({ code, glyphIdx, local, g });
      }
    });
    return arr;
  };

  const stemsA = expand(planA);
  const stemsB = expand(planB);
  let score = 100;

  // Prefer natural stem widths (m3/w3 over squeezed m2/w2, a2 over cramped a1)
  for (const code of [...planA, ...planB]) {
    if (code === "m3" || code === "w3" || code === "a2" || code === "a2i" || code === "o2") score += 6;
    if (code === "a1" || code === "o1" || code === "m2" || code === "w2") score -= 3;
    if (code.endsWith("i")) score += 2;
  }

  // Check stem-pair closure compatibility across 180-deg inversion
  const checkClosure = (sUpright, sPartner) => {
    for (let k = 0; k < total - 1; k++) {
      const cur = sUpright[k];
      const nxt = sUpright[k + 1];
      if (cur.glyphIdx === nxt.glyphIdx && cur.g.needsBottomBridge) {
        // Opposite stems are (total - 1 - (k + 1)) and (total - 1 - k)
        const opp1 = sPartner[total - 2 - k];
        const opp2 = sPartner[total - 1 - k];
        if (opp1.glyphIdx === opp2.glyphIdx && opp1.g.topBridge) {
          score += 22; // Partner's inverted top arch closes upright glyph's bottom!
        } else {
          score -= 18;
        }
      }
    }
  };

  checkClosure(stemsA, stemsB);
  checkClosure(stemsB, stemsA);
  return score;
}

/**
 * Generate ranked stem-matched calligraphic 180-deg ambigram candidates for (word1, word2).
 */
export function generateCalligraphicCandidates(rawWord1, rawWord2, maxResults = 16) {
  const w1 = sanitizeLettersOnly(rawWord1) || "ambigram";
  const w2 = sanitizeLettersOnly(rawWord2) || w1;
  const sameWord = rawWord2 === "" || w1 === w2;

  const plansA = enumeratePlansForWord(w1);
  const plansB = sameWord ? plansA : enumeratePlansForWord(w2);

  // Group plansB by total stem count for O(1) matching
  const byStemsB = new Map();
  for (const pb of plansB) {
    const k = countPlanStems(pb);
    if (!byStemsB.has(k)) byStemsB.set(k, []);
    byStemsB.get(k).push(pb);
  }

  const candidates = [];
  const seen = new Set();

  if (sameWord) {
    // Include symmetric self-pairings [p, p] first PLUS cross-variant pairings [p1, p2] of equal stems
    for (const pa of plansA) {
      const key = `${pa.join(",")}|${pa.join(",")}`;
      seen.add(key);
      candidates.push({
        word1: w1,
        word2: w1,
        plan1: pa,
        plan2: pa,
        stems: countPlanStems(pa),
        score: scoreCandidatePair(pa, pa) + 10,
      });
    }
  }

  for (const pa of plansA) {
    const k = countPlanStems(pa);
    const matches = byStemsB.get(k) || [];
    for (const pb of matches) {
      const key = `${pa.join(",")}|${pb.join(",")}`;
      if (seen.has(key)) continue;
      seen.add(key);
      candidates.push({
        word1: w1,
        word2: w2,
        plan1: pa,
        plan2: pb,
        stems: k,
        score: scoreCandidatePair(pa, pb),
      });
      if (candidates.length >= 400) break;
    }
    if (candidates.length >= 400) break;
  }

  candidates.sort((a, b) => b.score - a.score);
  return candidates.slice(0, maxResults);
}

function cubicBezierPt2D(p0, p1, p2, p3, t) {
  const u = 1 - t;
  const u2 = u * u;
  const t2 = t * t;
  const b0 = u2 * u;
  const b1 = 3 * u2 * t;
  const b2 = 3 * u * t2;
  const b3 = t2 * t;
  return [
    b0 * p0[0] + b1 * p1[0] + b2 * p2[0] + b3 * p3[0],
    b0 * p0[1] + b1 * p1[1] + b2 * p2[1] + b3 * p3[1],
  ];
}

function expandPlanStems(plan) {
  const codes = [];
  const locals = [];
  const gidxs = [];
  plan.forEach((code, idx) => {
    const g = GLYPH_LIBRARY[code];
    for (let l = 0; l < g.stems; l++) {
      codes.push(code);
      locals.push(l);
      gidxs.push(idx);
    }
  });
  return { codes, locals, gidxs };
}

function glyphBridgesInternal(code) {
  return GLYPH_LIBRARY[code].stems >= 2 && code !== "u2";
}

function stemTouchesY0(code, loc) {
  for (const [x1, y1, x2, y2] of GLYPH_LIBRARY[code].segs) {
    const minY = Math.min(y1, y2);
    if (minY <= 0.05 && (Math.abs(x1 - loc) <= 0.15 || Math.abs(x2 - loc) <= 0.15)) {
      return true;
    }
  }
  return false;
}

function stemTouchesFrameY(code, loc) {
  for (const [x1, y1, x2, y2] of GLYPH_LIBRARY[code].segs) {
    if (Math.min(y1, y2) < 1.45 && Math.max(y1, y2) >= 1.84 && (Math.abs(x1 - loc) <= 0.25 || Math.abs(x2 - loc) <= 0.25)) {
      return true;
    }
  }
  return false;
}

function stemAnchorY(code, loc) {
  if (code === "s2i" && loc === 1) return 0.78;
  if (code === "s2" && loc === 1) return 0.5;
  if ((code === "j2" || code === "j2i") && loc === 0) return 0.38;
  if ((code === "k2" || code === "k2i" || code === "r2i") && loc === 1) return 0.4;
  if (code === "z2" && loc === 0) return 0.3;
  return 1.1;
}

/**
 * Smart text-aware connectivity solver for open-work calligraphic ambigrams.
 * Determines which inter-stem gaps [k, k+1] actually require a short 1-pitch horizontal
 * support bridge and whether the end clusters require a side-wall flourish bridge.
 */
export function computeSmartCalligraphicConnectivity(plan1, plan2, hasFrame = true) {
  const n = countPlanStems(plan1);
  if (n <= 1) {
    return { needGaps: [], needSideWallFlourish: true, expA: expandPlanStems(plan1), expB: expandPlanStems(plan2) };
  }
  const expA = expandPlanStems(plan1);
  const expB = expandPlanStems(plan2);
  const { codes: ca, locals: la, gidxs: ga } = expA;
  const { codes: cb, locals: lb, gidxs: gb } = expB;

  const y0A = Array.from({ length: n }, (_, k) => stemTouchesY0(ca[k], la[k]));
  const y0B = Array.from({ length: n }, (_, k) => stemTouchesY0(cb[n - 1 - k], lb[n - 1 - k]));
  const fused = Array.from({ length: n }, (_, k) => y0A[k] && y0B[k]);
  const tb = Array.from({ length: n - 1 }, (_, k) => ga[k] === ga[k + 1] && glyphBridgesInternal(ca[k]));
  const bb = Array.from({ length: n - 1 }, (_, k) => gb[n - 1 - k] === gb[n - 2 - k] && glyphBridgesInternal(cb[n - 1 - k]));

  const colUni = Array.from(
    { length: n },
    (_, k) =>
      fused[k] ||
      (k > 0 && tb[k - 1] && bb[k - 1] && fused[k - 1]) ||
      (k + 1 < n && tb[k] && bb[k] && fused[k + 1])
  );

  const gapConn = Array.from(
    { length: n - 1 },
    (_, k) =>
      colUni[k] &&
      colUni[k + 1] &&
      ((tb[k] && fused[k] && fused[k + 1]) ||
        (bb[k] && fused[k] && fused[k + 1]) ||
        (tb[k] && bb[k] && (fused[k] || fused[k + 1])))
  );

  const colAnc = Array.from(
    { length: n },
    (_, k) => hasFrame && (stemTouchesFrameY(ca[k], la[k]) || stemTouchesFrameY(cb[n - 1 - k], lb[n - 1 - k]))
  );

  const clusterLeft = (k) => {
    let i = k;
    while (i > 0 && gapConn[i - 1]) i--;
    return i;
  };
  const clusterRight = (k) => {
    let i = k;
    while (i < n - 1 && gapConn[i]) i++;
    return i;
  };
  const isClusterAnchored = (L, R) => {
    let anyAnc = false;
    for (let i = L; i <= R; i++) {
      if (!colUni[i]) return false;
      if (colAnc[i]) anyAnc = true;
    }
    return anyAnc;
  };

  const needGaps = Array.from({ length: n - 1 }, (_, k) => {
    const L1 = clusterLeft(k);
    const R1 = clusterRight(k);
    const L2 = clusterLeft(k + 1);
    const R2 = clusterRight(k + 1);
    const anc1 = isClusterAnchored(L1, R1);
    const anc2 = isClusterAnchored(L2, R2);
    return (!gapConn[k] && !(anc1 && anc2)) || !colUni[k] || !colUni[k + 1];
  });

  const ancFirst = isClusterAnchored(0, clusterRight(0));
  const ancLast = isClusterAnchored(clusterLeft(n - 1), n - 1);
  const needSideWallFlourish = hasFrame && (!ancFirst || !ancLast);

  return { needGaps, needSideWallFlourish, expA, expB };
}

/**
 * Convert a (plan1, plan2) calligraphic candidate into world-space 2D stroke segments
 * centered at (0, 0) in mm. When naturalWordCurves is true (default), strokes are
 * subdivided along Cubic-Bezier calligraphic arches, waisted stems, and outer flourishes.
 */
export function buildCalligraphicSegmentsMm(
  plan1,
  plan2,
  stemPitchMm = 8.5,
  strokeRatio = 0.33,
  naturalWordCurves = true,
  hasFrame = true
) {
  const totalStems = countPlanStems(plan1);
  const x0 = -((totalStems - 1) * stemPitchMm) / 2;
  const xEnd = ((totalStems - 1) * stemPitchMm) / 2;
  const baseWidth = stemPitchMm * strokeRatio;
  const segments = [];
  const { needGaps, needSideWallFlourish, expA, expB } = computeSmartCalligraphicConnectivity(plan1, plan2, hasFrame);

  const pushSeg = (ax, ay, bx, by, width, rotated180, isDot = false, isSupportBridge = false) => {
    segments.push({
      x1: rotated180 ? -ax : ax,
      y1: rotated180 ? -ay : ay,
      x2: rotated180 ? -bx : bx,
      y2: rotated180 ? -by : by,
      width: Math.max(0.75, width),
      isDot,
      isSupportBridge,
    });
  };

  const pushBezierStroke = (p0, p1, p2, p3, w0, wMid, w1, rotated180, steps = 5, isDot = false) => {
    for (let i = 0; i < steps; i++) {
      const ta = i / steps;
      const tb = (i + 1) / steps;
      const qa = cubicBezierPt2D(p0, p1, p2, p3, ta);
      const qb = cubicBezierPt2D(p0, p1, p2, p3, tb);
      const tm = (ta + tb) * 0.5;
      const w =
        tm < 0.5
          ? w0 * (1 - tm * 2) + wMid * (tm * 2)
          : wMid * (1 - (tm - 0.5) * 2) + w1 * ((tm - 0.5) * 2);
      pushSeg(qa[0], qa[1], qb[0], qb[1], w, rotated180, isDot && i === steps - 1);
    }
  };

  const emitPlan = (plan, rotated180) => {
    let stemCursor = 0;
    for (const code of plan) {
      const g = GLYPH_LIBRARY[code];
      const gx = x0 + stemCursor * stemPitchMm;
      for (const [sx1, sy1, sx2, sy2, wScale] of g.segs) {
        const p1 = [gx + sx1 * stemPitchMm, sy1 * stemPitchMm];
        const p2 = [gx + sx2 * stemPitchMm, sy2 * stemPitchMm];
        const w = baseWidth * wScale;
        const dx = sx2 - sx1;
        const dy = sy2 - sy1;
        const ym = (sy1 + sy2) * 0.5;
        const isDot = sy1 > 1.45 && sy2 > 1.45 && Math.abs(dx) < 0.05;

        if (!naturalWordCurves) {
          pushSeg(p1[0], p1[1], p2[0], p2[1], w, rotated180, isDot);
          continue;
        }

        if (isDot) {
          pushSeg(p1[0], p1[1], p2[0] + w * 0.16, p2[1] + w * 0.24, w * 1.05, rotated180, true);
        } else if (Math.abs(dx) < 0.08 && Math.abs(dy) > 0.35) {
          // Vertical stem -> waisted calligraphic entasis + subtle S-inflection + Gothic crown finial
          const pb = sy1 <= sy2 ? p1 : p2;
          const pt = sy1 <= sy2 ? p2 : p1;
          const yTop = Math.max(sy1, sy2);
          const sway = stemPitchMm * 0.032;
          const c1 = [pb[0] - sway, pb[1] + (pt[1] - pb[1]) * 0.33];
          const c2 = [pt[0] + sway, pb[1] + (pt[1] - pb[1]) * 0.68];
          pushBezierStroke(pb, c1, c2, pt, w * 1.06, w * 0.84, w * 1.05, rotated180, 5);
          if (yTop >= 1.78) {
            pushSeg(pt[0], pt[1], pt[0], pt[1] + w * 0.42, w * 0.86, rotated180, false);
            pushSeg(pt[0] - w * 0.38, pt[1] - w * 0.12, pt[0] + w * 0.32, pt[1] + w * 0.18, w * 0.58, rotated180, false);
          }
        } else if (Math.abs(dx) >= 0.15 && Math.abs(dy) <= 0.45) {
          // Horizontal / arch / bowl bridge -> Gothic ogee arch or sweeping under-bowl
          const pl = sx1 <= sx2 ? p1 : p2;
          const pr = sx1 <= sx2 ? p2 : p1;
          const span = Math.abs(dx) * stemPitchMm;
          const isUpperArch = ym >= 0.85;
          const archLift = isUpperArch
            ? Math.min(stemPitchMm * 0.23, span * 0.22)
            : -Math.min(stemPitchMm * 0.14, span * 0.16);
          const c1 = [pl[0] + (pr[0] - pl[0]) * 0.3, pl[1] + (pr[1] - pl[1]) * 0.3 + archLift];
          const c2 = [pl[0] + (pr[0] - pl[0]) * 0.7, pl[1] + (pr[1] - pl[1]) * 0.7 + archLift * 0.92];
          pushBezierStroke(
            pl,
            c1,
            c2,
            pr,
            w * 0.95,
            w * (isUpperArch ? 1.08 : 0.9),
            w * 0.95,
            rotated180,
            5
          );
        } else if (Math.abs(dx) >= 0.15 && Math.abs(dy) > 0.45) {
          // Diagonal / swash stroke -> S-inflected Cubic-Bezier curve
          const dist = Math.hypot(p2[0] - p1[0], p2[1] - p1[1]);
          const bend = Math.min(stemPitchMm * 0.16, dist * 0.14) * (dx * dy >= 0 ? 1 : -1);
          const c1 = [p1[0] + (p2[0] - p1[0]) * 0.28 - bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.35 + bend * 0.45];
          const c2 = [p1[0] + (p2[0] - p1[0]) * 0.72 + bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.65 - bend * 0.45];
          pushBezierStroke(p1, c1, c2, p2, w * 1.02, w * 0.9, w * 1.02, rotated180, 5);
        } else {
          pushSeg(p1[0], p1[1], p2[0], p2[1], w, rotated180, isDot);
        }
      }
      stemCursor += g.stems;
    }

    if ((naturalWordCurves || needSideWallFlourish) && totalStems >= 2) {
      const wFl = Math.max(1.05, baseWidth * 0.6);
      const reach = needSideWallFlourish ? stemPitchMm * 1.35 + 1.5 : stemPitchMm * 0.52;
      const targetLx = x0 - reach;
      const targetRx = xEnd + reach;
      pushBezierStroke(
        [x0, stemPitchMm * 1.12],
        [x0 - stemPitchMm * 0.22, stemPitchMm * 0.96],
        [targetLx + stemPitchMm * 0.22, stemPitchMm * 1.32],
        [targetLx, stemPitchMm * 1.16],
        baseWidth * 0.82,
        wFl,
        wFl * 0.84,
        rotated180,
        4
      );
      pushBezierStroke(
        [xEnd, stemPitchMm * 1.12],
        [xEnd + stemPitchMm * 0.22, stemPitchMm * 1.28],
        [targetRx - stemPitchMm * 0.22, stemPitchMm * 0.98],
        [targetRx, stemPitchMm * 1.16],
        baseWidth * 0.82,
        wFl,
        wFl * 0.84,
        rotated180,
        4
      );
    }
  };

  emitPlan(plan1, false);
  emitPlan(plan2, true);

  // Emit smart 1-pitch horizontal support bridges only across unanchored inter-cluster gaps
  if (totalStems >= 2) {
    const wBr = Math.max(1.25, baseWidth * 0.5);
    const { codes: ca, locals: la } = expA;
    const { codes: cb, locals: lb } = expB;
    for (let k = 0; k < totalStems - 1; k++) {
      if (!needGaps[k]) continue;
      const xa = x0 + k * stemPitchMm;
      const xb = x0 + (k + 1) * stemPitchMm;
      const ya1 = stemAnchorY(ca[k], la[k]) * stemPitchMm;
      const ya2 = stemAnchorY(ca[k + 1], la[k + 1]) * stemPitchMm;
      const yb1 = -stemAnchorY(cb[totalStems - 1 - k], lb[totalStems - 1 - k]) * stemPitchMm;
      const yb2 = -stemAnchorY(cb[totalStems - 2 - k], lb[totalStems - 2 - k]) * stemPitchMm;
      pushSeg(xa, ya1, xb, ya2, wBr, false, false, true);
      pushSeg(xa, yb1, xb, yb2, wBr, false, false, true);
    }
  }

  return {
    totalStems,
    spanX: (totalStems + 1.5) * stemPitchMm,
    spanY: 4.0 * stemPitchMm,
    segments,
  };
}

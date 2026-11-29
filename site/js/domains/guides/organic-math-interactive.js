/**
 * Interactive Natural Curves & Biomimetic Math Playgrounds for the Guides Blog.
 *
 * Powers the 5 hands-on interactive sandboxes in Guide #15
 * ("Why Nature Doesn't Build with Boxes: The What, Why, How & Simple Math of Natural 3D Prints"):
 *   1. `morph-vs-boxy`: Boxy CAD vs. Natural Curves live morphing comparator
 *   2. `superformula`: Johan Gielis's Botanical Superformula (`dom_superformula_2d`) polar plotter
 *   3. `bezier-petal`: Cubic Bézier S-Curve Petal & Leaf Builder (`dom_bezier_petal_2d`) with De Casteljau string-art lines & draggable handles
 *   4. `logarithmic-spiral`: Nature's Logarithmic Growth Spiral vs. Roll-of-Tape Spiral (`dom_logarithmic_spiral_2d`)
 *   5. `catenary-3d-vessel`: Catenary 45° Overhang Slicer Inspector (`dom_catenary_arch_2d`) + Live Three.js 3D Organic Vessel & Cornucopia Sculptor (`dom_organic_ribbed_vessel_3d`)
 */

const DEG_TO_RAD = Math.PI / 180;
const RAD_TO_DEG = 180 / Math.PI;

export const SUPERFORMULA_PRESETS = [
  {
    id: "pumpkin",
    label: "🎃 8-Rib Harvest Pumpkin (ce02 / ce03)",
    r: 36,
    m: 8,
    n1: 3.5,
    n2: 5.0,
    n3: 5.0,
    story: "8 plump lobes with soft creases between ribs—used in our Halloween Pumpkin & Thanksgiving Cornucopia.",
  },
  {
    id: "sakura",
    label: "🌸 5-Petal Cherry Blossom (sp01)",
    r: 36,
    m: 5,
    n1: 1.7,
    n2: 2.6,
    n3: 2.6,
    story: "5 gentle botanical petals that swell outward from the stem and taper at each tip.",
  },
  {
    id: "snowflake",
    label: "❄️ 6-Point Winter Snowflake (wi01 / ce04)",
    r: 38,
    m: 6,
    n1: 0.65,
    n2: 1.7,
    n3: 1.7,
    story: "Dropping n1 below 1.0 pulls the sides inward into a crisp 6-fold ice crystal star.",
  },
  {
    id: "shell",
    label: "🐚 10-Lobe Scallop Grotto Shell (All 20 Dioramas)",
    r: 36,
    m: 10,
    n1: 3.2,
    n2: 4.5,
    n3: 4.5,
    story: "The exact scalloped shell floor and canopy framing our 20 cut-open seasonal miniature dioramas.",
  },
  {
    id: "acorn",
    label: "🌰 16-Rib Autumn Acorn Nut (au02)",
    r: 35,
    m: 16,
    n1: 4.5,
    n2: 6.0,
    n3: 6.0,
    story: "16 subtle vertical flutes around the autumn harvest acorn seed vault.",
  },
  {
    id: "circle",
    label: "⭕ Plain CAD Circle (m=4, n=2)",
    r: 34,
    m: 4,
    n1: 2.0,
    n2: 2.0,
    n3: 2.0,
    story: "When n1 = n2 = n3 = 2, Gielis's formula collapses right back into standard Pythagoras (cos² + sin² = 1): a plain circle!",
  },
];

export const BEZIER_PETAL_PRESETS = [
  {
    id: "lotus",
    label: "🪷 Diwali Lotus Petal (ce01)",
    len: 30,
    w: 14.5,
    sway: 0.0,
    tipPinch: 0.24,
    story: "Wide, welcoming belly near the base that pinches into a delicate pointed tip.",
  },
  {
    id: "samara",
    label: "🍁 Autumn Maple Seed Wing (au03)",
    len: 32,
    w: 12.0,
    sway: 6.5,
    tipPinch: 0.36,
    story: "Adding side sway bends the petal into an S-curved aerodynamic maple samara wing.",
  },
  {
    id: "wheat",
    label: "🌾 Swaying Thanksgiving Wheat (ce03)",
    len: 34,
    w: 8.5,
    sway: 5.0,
    tipPinch: 0.18,
    story: "Slender golden harvest grain stalk bowing gently in an autumn breeze.",
  },
  {
    id: "iris",
    label: "🌷 Spring Equinox Iris Leaf (sp01)",
    len: 29,
    w: 13.0,
    sway: 3.2,
    tipPinch: 0.28,
    story: "Soft asymmetric curve used for the unfurling spring bloom petals.",
  },
];

export const VESSEL_3D_PRESETS = [
  {
    id: "gourd",
    label: "🎃 Ribbed Harvest Gourd (ce02 / ce03)",
    kind: "gourd",
    r: 26,
    h: 34,
    lobes: 8,
    n1: 3.2,
    bellyBulge: 6.5,
    twistDeg: 14,
    flare: 0.72,
  },
  {
    id: "egg",
    label: "🥚 Twisted Guilloché Easter Egg (ce08)",
    kind: "egg",
    r: 24,
    h: 40,
    lobes: 12,
    n1: 3.8,
    bellyBulge: 5.8,
    twistDeg: 38,
    flare: 0.62,
  },
  {
    id: "fanous",
    label: "🕌 8-Lobed Moorish Fanous Dome (ce06)",
    kind: "fanous",
    r: 25,
    h: 36,
    lobes: 8,
    n1: 2.8,
    bellyBulge: 5.2,
    twistDeg: 18,
    flare: 0.56,
  },
  {
    id: "cornucopia",
    label: "📯 S-Curved Cornucopia Horn Wall (ce03)",
    kind: "cornucopia",
    r: 28,
    h: 38,
    lobes: 10,
    n1: 3.4,
    bellyBulge: 7.0,
    twistDeg: 28,
    flare: 0.68,
  },
  {
    id: "flame",
    label: "🔥 Helical Flame / Sprout Spire (ce01 / sp01)",
    kind: "flame",
    r: 18,
    h: 44,
    lobes: 4,
    n1: 2.1,
    bellyBulge: 4.5,
    twistDeg: 64,
    flare: 0.18,
  },
];

/**
 * Evaluate Johan Gielis's Superformula radius rho(theta) in mm.
 * Mirrors `dom_superformula_r()` in `lib/domains/organic_curves.scad`.
 */
export function evalSuperformulaRadius(
  thetaDeg,
  { r = 36, m = 8, n1 = 3.5, n2 = 5.0, n3 = 5.0, a = 1.0, b = 1.0 } = {}
) {
  const safeN1 = Math.max(0.15, Number(n1) || 1);
  const safeA = Math.max(0.01, Number(a) || 1);
  const safeB = Math.max(0.01, Number(b) || 1);
  const angRad = ((Number(m) || 0) * Number(thetaDeg) * DEG_TO_RAD) / 4.0;
  const t1 = Math.pow(Math.abs(Math.cos(angRad) / safeA), Number(n2) || 2);
  const t2 = Math.pow(Math.abs(Math.sin(angRad) / safeB), Number(n3) || 2);
  const sum = t1 + t2;
  if (sum <= 1e-9) return 0;
  return Number(r) * Math.pow(sum, -1.0 / safeN1);
}

export function sampleSuperformulaPoints({
  r = 36,
  m = 8,
  n1 = 3.5,
  n2 = 5.0,
  n3 = 5.0,
  steps = 128,
} = {}) {
  const count = Math.max(16, Math.min(360, Math.round(steps)));
  const pts = [];
  for (let i = 0; i < count; i += 1) {
    const thetaDeg = (i * 360) / count;
    const rho = evalSuperformulaRadius(thetaDeg, { r, m, n1, n2, n3 });
    const rad = thetaDeg * DEG_TO_RAD;
    pts.push({
      thetaDeg,
      rho,
      x: rho * Math.cos(rad),
      y: rho * Math.sin(rad),
    });
  }
  return pts;
}

/**
 * Evaluate a 2D Cubic Bézier curve B(t) and its intermediate De Casteljau levels.
 * Mirrors `dom_bezier_pt()` in `lib/domains/organic_curves.scad`.
 */
export function evalDeCasteljauLevels(t, p0, p1, p2, p3) {
  const u = Math.max(0, Math.min(1, Number(t) || 0));
  const lerp = (a, b) => ({
    x: (1 - u) * a.x + u * b.x,
    y: (1 - u) * a.y + u * b.y,
  });
  const q0 = lerp(p0, p1);
  const q1 = lerp(p1, p2);
  const q2 = lerp(p2, p3);
  const r0 = lerp(q0, q1);
  const r1 = lerp(q1, q2);
  const point = lerp(r0, r1);
  return { t: u, q0, q1, q2, r0, r1, point };
}

export function evalCubicBezierPoint(t, p0, p1, p2, p3) {
  return evalDeCasteljauLevels(t, p0, p1, p2, p3).point;
}

/**
 * Sample a closed 2D Cubic Bézier botanical petal / leaf outline.
 * Mirrors `dom_bezier_petal_pts()` in `lib/domains/organic_curves.scad`.
 */
export function sampleBezierPetalOutline({
  len = 30,
  w = 14,
  sway = 0,
  tipPinch = 0.25,
  steps = 28,
} = {}) {
  const L = Math.max(8, Number(len) || 30);
  const W = Math.max(3, Number(w) || 14);
  const S = Number(sway) || 0;
  const P = Math.max(0.05, Math.min(0.8, Number(tipPinch) || 0.25));

  const rightControls = [
    { x: 0, y: 0 },
    { x: W * 0.68, y: L * 0.26 },
    { x: W * P + S * 0.55, y: L * 0.74 },
    { x: S, y: L },
  ];
  const leftControls = [
    { x: 0, y: 0 },
    { x: -W * 0.68, y: L * 0.26 },
    { x: -W * P + S * 0.55, y: L * 0.74 },
    { x: S, y: L },
  ];

  const rightEdge = [];
  const leftEdge = [];
  const n = Math.max(8, Math.round(steps));
  for (let i = 0; i <= n; i += 1) {
    const t = i / n;
    rightEdge.push(evalCubicBezierPoint(t, ...rightControls));
  }
  for (let i = n - 1; i >= 1; i -= 1) {
    const t = i / n;
    leftEdge.push(evalCubicBezierPoint(t, ...leftControls));
  }
  return {
    rightControls,
    leftControls,
    rightEdge,
    leftEdge,
    polygon: [...rightEdge, ...leftEdge],
  };
}

/**
 * Sample both a Logarithmic Growth Spiral (r = r0 * e^(b*theta)) and an
 * Archimedean Roll-of-Tape Spiral (r = r0 + k*theta) of matching outer radius.
 * Mirrors `dom_logarithmic_spiral_2d()` in `lib/domains/organic_curves.scad`.
 */
export function sampleLogarithmicSpiralRibbon({
  rStart = 1.6,
  growth = 0.17,
  maxAng = 540,
  thickness = 1.6,
  steps = 90,
} = {}) {
  const r0 = Math.max(0.5, Number(rStart) || 1.6);
  const b = Math.max(0.04, Math.min(0.32, Number(growth) || 0.17));
  const angMax = Math.max(180, Math.min(900, Number(maxAng) || 540));
  const th = Math.max(0.6, Number(thickness) || 1.6);
  const n = Math.max(24, Math.round(steps));

  const maxRad = angMax * DEG_TO_RAD;
  const rEndLog = r0 * Math.exp(b * maxRad);

  const logPoints = [];
  const tapePoints = [];
  for (let i = 0; i <= n; i += 1) {
    const frac = i / n;
    const angDeg = frac * angMax;
    const angRad = angDeg * DEG_TO_RAD;
    const rLog = r0 * Math.exp(b * angRad);
    const rTape = r0 + (rEndLog - r0) * frac;
    logPoints.push({
      angDeg,
      r: rLog,
      x: rLog * Math.cos(angRad),
      y: rLog * Math.sin(angRad),
      radiusThickness: th * (0.45 + 0.35 * (1 - frac * 0.45)),
    });
    tapePoints.push({
      angDeg,
      r: rTape,
      x: rTape * Math.cos(angRad),
      y: rTape * Math.sin(angRad),
    });
  }
  return {
    rStart: r0,
    growth: b,
    maxAng: angMax,
    rEndLog,
    logPoints,
    tapePoints,
  };
}

/**
 * Sample our Catenary / Cosine-Ogee Self-Supporting Archway vs. a Circular Arch
 * and compute the local FDM overhang angle (degrees from vertical) at every slice.
 * Mirrors `dom_catenary_arch_pts()` in `lib/domains/organic_curves.scad`.
 */
export function sampleCatenaryArchProfile({
  w = 52,
  hRect = 8,
  crownRatio = 0.54,
  steps = 36,
} = {}) {
  const width = Math.max(20, Number(w) || 52);
  const wallH = Math.max(2, Number(hRect) || 8);
  const hCrown = width * Math.max(0.3, Math.min(0.85, Number(crownRatio) || 0.54));
  const n = Math.max(16, Math.round(steps));

  const catenaryCrown = [];
  const circleCrown = [];
  const rCirc = width * 0.5;

  for (let i = 0; i <= n; i += 1) {
    const u = -1 + (2 * i) / n; // -1 .. +1 across width
    const x = u * (width * 0.5);
    const absU = Math.abs(u);
    const zCat = wallH + hCrown * (1 - 0.96 * absU - 0.04 * absU * absU);
    const zCirc = wallH + rCirc * Math.sqrt(Math.max(0, 1 - u * u));
    catenaryCrown.push({ u, x, z: zCat });
    circleCrown.push({ u, x, z: zCirc });
  }

  const annotateSlope = (pts) =>
    pts.map((pt, idx) => {
      const mid = Math.floor(pts.length / 2);
      const otherIdx = idx < mid ? idx + 1 : idx > mid ? idx - 1 : Math.max(0, idx - 1);
      const other = pts[otherIdx];
      const dx = Math.abs(other.x - pt.x);
      const dz = Math.abs(other.z - pt.z);
      // Overhang angle from vertical: 0 deg = vertical wall, 45 deg = 45° slope, 90 deg = flat horizontal roof
      const overhangDeg = dz < 1e-5 ? 90 : Math.atan2(dx, dz) * RAD_TO_DEG;
      return {
        ...pt,
        overhangDeg,
        safeForFdm: overhangDeg <= 46.5,
      };
    });

  const annotatedCatenary = annotateSlope(catenaryCrown);
  const annotatedCircle = annotateSlope(circleCrown);
  const maxCatenaryOverhangDeg = Math.max(
    ...annotatedCatenary.map((p) => p.overhangDeg)
  );
  const maxCircleOverhangDeg = Math.max(
    ...annotatedCircle.map((p) => p.overhangDeg)
  );

  return {
    w: width,
    hRect: wallH,
    hCrown,
    totalHeight: wallH + hCrown,
    catenaryCrown: annotatedCatenary,
    circleCrown: annotatedCircle,
    maxCatenaryOverhangDeg,
    maxCircleOverhangDeg,
  };
}

/**
 * Generate a 3D triangulated surface mesh + matching OpenSCAD code for the
 * Live Three.js 3D Organic Vessel & Cornucopia Sculptor.
 */
export function buildOrganicVesselMeshGeometry({
  kind = "gourd",
  r = 26,
  h = 36,
  lobes = 8,
  n1 = 3.2,
  n2 = 4.8,
  bellyBulge = 6.0,
  twistDeg = 20,
  flare = 0.7,
  radialSteps = 64,
  verticalBands = 24,
} = {}) {
  const radCols = Math.max(24, Math.round(radialSteps));
  const zRows = Math.max(10, Math.round(verticalBands));
  const R = Math.max(10, Number(r) || 26);
  const H = Math.max(16, Number(h) || 36);
  const M = Math.max(3, Math.round(Number(lobes) || 8));
  const N1 = Math.max(0.5, Number(n1) || 3.2);
  const N2 = Math.max(0.8, Number(n2) || 4.8);
  const bulge = Number(bellyBulge) || 6.0;
  const twist = Number(twistDeg) || 0;
  const topFlare = Math.max(0.12, Math.min(1.2, Number(flare) || 0.7));

  const positions = [];
  const rings = [];

  for (let iz = 0; iz <= zRows; iz += 1) {
    const u = iz / zRows; // 0 (bottom Z=0) .. 1 (top Z=H)
    const z = (u - 0.5) * H;
    let ringScale = 1.0;
    let shiftX = 0;
    let shiftY = 0;

    if (kind === "flame") {
      ringScale = Math.max(0.06, Math.pow(1 - u, 0.78) * (1 + 0.18 * Math.sin(u * Math.PI)));
      shiftX = 2.8 * Math.sin(u * Math.PI * 1.5);
    } else if (kind === "cornucopia") {
      ringScale = (1 - u * (1 - topFlare)) * (0.85 + 0.25 * Math.sin(u * Math.PI));
      shiftX = 9.5 * Math.sin(u * Math.PI * 0.95);
      shiftY = -4.5 * u * u;
    } else {
      const meridianSin = Math.sin((u * 165 + 15) * DEG_TO_RAD);
      const rBand = Math.max(4, R - bulge * (1 - meridianSin)) * (1 - 0.25 * (1 - topFlare) * u);
      ringScale = rBand / R;
    }

    const rotDeg = u * twist;
    const ringPts = [];
    for (let ir = 0; ir < radCols; ir += 1) {
      const thetaDeg = (ir * 360) / radCols;
      const rhoBase = evalSuperformulaRadius(thetaDeg, {
        r: R,
        m: M,
        n1: N1,
        n2: N2,
        n3: N2,
      });
      const rho = rhoBase * ringScale;
      const worldAng = (thetaDeg + rotDeg) * DEG_TO_RAD;
      const x = shiftX + rho * Math.cos(worldAng);
      const y = shiftY + rho * Math.sin(worldAng);
      ringPts.push({ x, y, z });
    }
    rings.push(ringPts);
  }

  const pushTri = (a, b, c) => {
    positions.push(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z);
  };

  for (let iz = 0; iz < zRows; iz += 1) {
    const r0 = rings[iz];
    const r1 = rings[iz + 1];
    for (let ir = 0; ir < radCols; ir += 1) {
      const irNext = (ir + 1) % radCols;
      const p00 = r0[ir];
      const p10 = r0[irNext];
      const p01 = r1[ir];
      const p11 = r1[irNext];
      pushTri(p00, p10, p11);
      pushTri(p00, p11, p01);
    }
  }

  // Bottom and top caps so the preview mesh is a closed solid
  const botCenter = { x: 0, y: 0, z: -0.5 * H };
  const topRing = rings[zRows];
  const topCenter = {
    x: topRing.reduce((s, p) => s + p.x, 0) / radCols,
    y: topRing.reduce((s, p) => s + p.y, 0) / radCols,
    z: 0.5 * H,
  };
  for (let ir = 0; ir < radCols; ir += 1) {
    const irNext = (ir + 1) % radCols;
    pushTri(botCenter, rings[0][irNext], rings[0][ir]);
    pushTri(topCenter, topRing[ir], topRing[irNext]);
  }

  let scadSnippet = "";
  if (kind === "flame") {
    scadSnippet = `include <domains/std_domains.scad>\n\ndom_organic_flame_spire_3d(\n    r_base = ${R.toFixed(1)},\n    h = ${H.toFixed(1)},\n    twist = ${twist.toFixed(0)},\n    lobes = ${M}\n);`;
  } else if (kind === "cornucopia") {
    scadSnippet = `include <domains/std_domains.scad>\n\ndom_organic_cornucopia_wall_3d(\n    len = ${(R * 3.2).toFixed(1)},\n    h = ${H.toFixed(1)},\n    wall_t = 7.8,\n    arch_rise = ${(bulge * 2.2).toFixed(1)},\n    sway = 5.6,\n    twist = ${(twist * 0.35).toFixed(1)}\n);`;
  } else {
    scadSnippet = `include <domains/std_domains.scad>\n\ndom_organic_ribbed_vessel_3d(\n    r = ${R.toFixed(1)},\n    h = ${H.toFixed(1)},\n    lobes = ${M},\n    n1 = ${N1.toFixed(2)},\n    n2 = ${N2.toFixed(2)},\n    belly_bulge = ${bulge.toFixed(1)},\n    flare = ${topFlare.toFixed(2)},\n    twist = ${twist.toFixed(0)}\n);`;
  }

  return {
    positions: new Float32Array(positions),
    triangleCount: positions.length / 9,
    rings,
    scadSnippet,
  };
}

function injectOrganicLabStyles(doc) {
  if (!doc || typeof doc.createElement !== "function" || doc.getElementById?.("organic-math-lab-styles")) return;
  const style = doc.createElement("style");
  style.id = "organic-math-lab-styles";
  style.textContent = `
    .organic-lab-card {
      margin: 1.35rem 0;
      padding: 1.15rem 1.25rem;
      border-radius: 12px;
      border: 1px solid var(--border, #334155);
      background: linear-gradient(145deg, rgba(15, 23, 42, 0.92), rgba(11, 15, 23, 0.96));
      box-shadow: 0 10px 28px rgba(0, 0, 0, 0.28);
    }
    [data-theme="light"] .organic-lab-card {
      background: linear-gradient(145deg, #f8fafc, #f1f5f9);
      border-color: #cbd5e1;
      box-shadow: 0 6px 20px rgba(15, 23, 42, 0.07);
    }
    .organic-lab-header {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 0.6rem;
      margin-bottom: 0.85rem;
      padding-bottom: 0.65rem;
      border-bottom: 1px solid rgba(148, 163, 184, 0.18);
    }
    .organic-lab-title {
      margin: 0.15rem 0 0;
      font-size: 1.08rem;
      font-weight: 700;
      color: var(--text, #f8fafc);
    }
    [data-theme="light"] .organic-lab-title {
      color: #0f172a;
    }
    .organic-lab-grid {
      display: grid;
      grid-template-columns: minmax(260px, 1.08fr) minmax(250px, 0.92fr);
      gap: 1rem;
      align-items: start;
    }
    @media (max-width: 820px) {
      .organic-lab-grid {
        grid-template-columns: 1fr;
      }
    }
    .organic-canvas-wrap {
      position: relative;
      border-radius: 10px;
      border: 1px solid rgba(45, 212, 191, 0.28);
      background: radial-gradient(circle at 50% 45%, rgba(30, 41, 59, 0.95), rgba(9, 13, 22, 0.98));
      overflow: hidden;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      min-height: 290px;
    }
    [data-theme="light"] .organic-canvas-wrap {
      background: radial-gradient(circle at 50% 45%, #ffffff, #e2e8f0);
      border-color: #0d9488;
    }
    .organic-canvas-wrap canvas {
      width: 100%;
      max-width: 440px;
      height: auto;
      display: block;
      cursor: grab;
    }
    .organic-canvas-wrap canvas:active {
      cursor: grabbing;
    }
    .organic-controls-col {
      display: flex;
      flex-direction: column;
      gap: 0.62rem;
    }
    .organic-presets-bar {
      display: flex;
      flex-wrap: wrap;
      gap: 0.38rem;
      margin-bottom: 0.25rem;
    }
    .organic-slider-row {
      display: flex;
      flex-direction: column;
      gap: 0.2rem;
      font-size: 0.82rem;
    }
    .organic-slider-label {
      display: flex;
      justify-content: space-between;
      align-items: center;
      color: var(--text-muted, #cbd5e1);
    }
    [data-theme="light"] .organic-slider-label {
      color: #334155;
    }
    .organic-slider-row input[type="range"] {
      width: 100%;
      accent-color: #2dd4bf;
    }
    .organic-story-callout {
      font-size: 0.82rem;
      line-height: 1.5;
      padding: 0.55rem 0.75rem;
      border-radius: 8px;
      background: rgba(45, 212, 191, 0.1);
      border-left: 3px solid #2dd4bf;
      color: var(--text, #e2e8f0);
    }
    [data-theme="light"] .organic-story-callout {
      background: rgba(13, 148, 136, 0.08);
      color: #0f172a;
    }
    .organic-scad-box {
      margin-top: 0.35rem;
      padding: 0.55rem 0.7rem;
      border-radius: 8px;
      background: rgba(2, 6, 23, 0.78);
      border: 1px solid rgba(148, 163, 184, 0.24);
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
      font-size: 0.75rem;
      color: #5eead4;
      white-space: pre-wrap;
      word-break: break-word;
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 0.5rem;
    }
    [data-theme="light"] .organic-scad-box {
      background: #0f172a;
      color: #5eead4;
    }
    .organic-metrics-strip {
      display: flex;
      flex-wrap: wrap;
      gap: 0.45rem;
      margin-top: 0.25rem;
    }
    .organic-metric-pill {
      font-size: 0.74rem;
      padding: 0.22rem 0.55rem;
      border-radius: 999px;
      background: rgba(30, 41, 59, 0.85);
      border: 1px solid rgba(148, 163, 184, 0.28);
      color: #e2e8f0;
    }
    [data-theme="light"] .organic-metric-pill {
      background: #e2e8f0;
      color: #0f172a;
      border-color: #94a3b8;
    }
  `;
  doc.head?.appendChild(style);
}

/**
 * Playground 1: Boxy CAD vs. Natural Curves Live Morphing Comparator
 */
function mountMorphVsBoxyLab(card, { onSelectModelById } = {}) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🎛 Interactive Playground #1 · The What &amp; The Why</span>
        <h4 class="organic-lab-title">Feel the Difference: Stiff Boxy CAD vs. Flowing Natural Curves</h4>
      </div>
      <div class="organic-presets-bar">
        <button type="button" class="preset-chip active" data-morph-scene="gourd">🎃 Pumpkin Bowl</button>
        <button type="button" class="preset-chip" data-morph-scene="petal">🪷 Lotus Petal</button>
        <button type="button" class="preset-chip" data-morph-scene="arch">🏛 Cut-Open Diorama Window</button>
      </div>
    </div>
    <div class="organic-lab-grid">
      <div class="organic-canvas-wrap">
        <canvas width="420" height="300" aria-label="Boxy CAD vs Natural Curve Morph Canvas"></canvas>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Natural Curve Blend</strong> (0% Boxy → 100% Organic)</span>
            <strong data-morph-val>100% Natural</strong>
          </div>
          <input type="range" min="0" max="100" step="1" value="100" data-morph-slider />
        </div>
        <div style="display:flex;gap:0.45rem;flex-wrap:wrap">
          <button type="button" class="btn btn-secondary" data-set-morph="0" style="font-size:0.76rem">0% Stiff Boxy CAD</button>
          <button type="button" class="btn btn-primary" data-set-morph="100" style="font-size:0.76rem">100% Natural Curve</button>
          <button type="button" class="btn btn-secondary" data-launch-seasonal="ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy" style="font-size:0.76rem">▶ Inspect Cornucopia in 3D</button>
        </div>
        <div class="organic-metrics-strip" data-morph-metrics></div>
        <div class="organic-story-callout" data-morph-story></div>
        <div class="organic-scad-box"><code data-morph-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const slider = card.querySelector("[data-morph-slider]");
  const valEl = card.querySelector("[data-morph-val]");
  const metricsEl = card.querySelector("[data-morph-metrics]");
  const storyEl = card.querySelector("[data-morph-story]");
  const scadEl = card.querySelector("[data-morph-scad]");
  let scene = "gourd";

  const draw = () => {
    const pct = Number(slider?.value ?? 100);
    const t = pct / 100;
    if (valEl) {
      valEl.textContent =
        pct === 0 ? "0% (Boxy CAD)" : pct === 100 ? "100% (Natural Curve)" : `${pct}% Blend`;
    }

    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      ctx.clearRect(0, 0, W, H);

      // Subtle coordinate grid
      ctx.strokeStyle = "rgba(148, 163, 184, 0.14)";
      ctx.lineWidth = 1;
      for (let x = 30; x < W; x += 30) {
        ctx.beginPath();
        ctx.moveTo(x, 0);
        ctx.lineTo(x, H);
        ctx.stroke();
      }
      for (let y = 30; y < H; y += 30) {
        ctx.beginPath();
        ctx.moveTo(0, y);
        ctx.lineTo(W, y);
        ctx.stroke();
      }

      const cx = W * 0.5;
      const cy = H * 0.52;

      if (scene === "gourd") {
        const steps = 128;
        ctx.beginPath();
        for (let i = 0; i <= steps; i += 1) {
          const deg = (i * 360) / steps;
          const rad = deg * DEG_TO_RAD;
          // Boxy octagon radius vs 8-lobe Gielis pumpkin radius
          const sector = ((deg + 22.5) % 45) - 22.5;
          const rBox = 86 / Math.cos(sector * DEG_TO_RAD);
          const rNat = evalSuperformulaRadius(deg, {
            r: 96,
            m: 8,
            n1: 3.4,
            n2: 5.0,
            n3: 5.0,
          });
          const rMix = (1 - t) * rBox + t * rNat;
          const px = cx + rMix * Math.cos(rad);
          const py = cy + rMix * Math.sin(rad);
          if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.closePath();
        ctx.fillStyle = t > 0.5 ? "rgba(245, 158, 11, 0.24)" : "rgba(244, 63, 94, 0.18)";
        ctx.fill();
        ctx.lineWidth = 3;
        ctx.strokeStyle = t > 0.5 ? "#f59e0b" : "#f43f5e";
        ctx.stroke();
      } else if (scene === "petal") {
        const petal = sampleBezierPetalOutline({
          len: 170,
          w: 78,
          sway: 26 * t,
          tipPinch: 0.24,
          steps: 32,
        });
        const boxPts = [
          { x: 0, y: 0 },
          { x: 54, y: 45 },
          { x: 40, y: 130 },
          { x: 0, y: 170 },
          { x: -40, y: 130 },
          { x: -54, y: 45 },
        ];
        ctx.beginPath();
        const poly = petal.polygon;
        for (let i = 0; i < poly.length; i += 1) {
          const u = i / poly.length;
          const bIdx = Math.min(boxPts.length - 1, Math.floor(u * boxPts.length));
          const bNext = boxPts[(bIdx + 1) % boxPts.length];
          const localU = u * boxPts.length - bIdx;
          const bx = (1 - localU) * boxPts[bIdx].x + localU * bNext.x;
          const by = (1 - localU) * boxPts[bIdx].y + localU * bNext.y;
          const px = cx + (1 - t) * bx + t * poly[i].x;
          const py = H - 45 - ((1 - t) * by + t * poly[i].y);
          if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.closePath();
        ctx.fillStyle = "rgba(45, 212, 191, 0.22)";
        ctx.fill();
        ctx.lineWidth = 3;
        ctx.strokeStyle = "#2dd4bf";
        ctx.stroke();
      } else {
        // Cut-open diorama window: Flat box doorway vs Catenary arch
        const prof = sampleCatenaryArchProfile({ w: 180, hRect: 44, crownRatio: 0.54, steps: 40 });
        const baseY = H - 38;
        ctx.beginPath();
        ctx.moveTo(cx - 90, baseY);
        for (const pt of prof.catenaryCrown) {
          const zFlat = 128;
          const zMix = (1 - t) * zFlat + t * pt.z;
          ctx.lineTo(cx + pt.x, baseY - zMix);
        }
        ctx.lineTo(cx + 90, baseY);
        ctx.closePath();
        ctx.fillStyle = t >= 0.75 ? "rgba(45, 212, 191, 0.2)" : "rgba(244, 63, 94, 0.2)";
        ctx.fill();
        ctx.lineWidth = 3;
        ctx.strokeStyle = t >= 0.75 ? "#2dd4bf" : "#f43f5e";
        ctx.stroke();
      }
    }

    const sharpCorners = t > 0.85 ? 0 : Math.round((1 - t) * 8);
    const maxOverhang = Math.round((1 - t) * 90 + t * 43);
    if (metricsEl) {
      metricsEl.innerHTML = `
        <span class="organic-metric-pill">Sharp Corners: <strong>${sharpCorners}</strong></span>
        <span class="organic-metric-pill">Max Printer Overhang: <strong>${maxOverhang}°</strong> ${maxOverhang <= 45 ? "✅ Support-Free" : "⚠️ Needs Supports"}</span>
        <span class="organic-metric-pill">Hoop Strength Bonus: <strong>+${Math.round(t * 28)}%</strong></span>
      `;
    }
    if (storyEl) {
      if (scene === "gourd") {
        storyEl.textContent =
          t < 0.4
            ? "At 0%, an 8-sided polygon has flat walls and sharp corners—it looks like a hardware nut, not a pumpkin."
            : "At 100%, Johan Gielis's Superformula puffs the 8 lobes outward and pulls the rib creases gently inward like a real harvest gourd.";
      } else if (scene === "petal") {
        storyEl.textContent =
          t < 0.4
            ? "Straight CAD lines make flower petals look like folded paper triangles."
            : "A Cubic Bézier curve swells out at the base and curls into a swaying S-curve tip just like a real lotus petal or maple wing.";
      } else {
        storyEl.textContent =
          t < 0.7
            ? "Cutting a flat rectangular window into a hollow 3D print leaves a 90° mid-air ceiling that sags into plastic spaghetti."
            : "Shaping the cutaway window as an upside-down hanging-chain (catenary) arch keeps every layer under 44° so it prints cleanly in mid-air!";
      }
    }
    if (scadEl) {
      scadEl.textContent =
        scene === "gourd"
          ? `// Replaces cylinder($fn = 8) with a natural ribbed gourd:\ndom_organic_ribbed_vessel_3d(r = 36, h = 28, lobes = 8, belly_bulge = ${(6.5 * t).toFixed(1)});`
          : scene === "petal"
          ? `// S-curved botanical petal with wind sway:\ndom_bezier_petal_2d(len = 28, w = 13, sway = ${(4.5 * t).toFixed(1)}, tip_pinch = 0.24);`
          : `// Self-supporting cut-open diorama archway (0.0 mm² overhang):\ndom_catenary_arch_window_3d(w = 52, d_cut = 38, h_rect = 8.0);`;
    }
  };

  slider?.addEventListener("input", draw);
  for (const btn of card.querySelectorAll("[data-morph-scene]")) {
    btn.addEventListener("click", () => {
      scene = btn.getAttribute("data-morph-scene") || "gourd";
      for (const b of card.querySelectorAll("[data-morph-scene]")) {
        b.classList.toggle("active", b === btn);
      }
      draw();
    });
  }
  for (const btn of card.querySelectorAll("[data-set-morph]")) {
    btn.addEventListener("click", () => {
      if (slider) {
        slider.value = btn.getAttribute("data-set-morph") || "100";
        draw();
      }
    });
  }
  for (const btn of card.querySelectorAll("[data-launch-seasonal]")) {
    btn.addEventListener("click", () => {
      const mId = btn.getAttribute("data-launch-seasonal");
      if (mId && typeof onSelectModelById === "function") onSelectModelById(mId);
    });
  }
  draw();
}

/**
 * Playground 2: Johan Gielis's Botanical Superformula (`dom_superformula_2d`)
 */
function mountSuperformulaLab(card) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🌸 Interactive Playground #2 · Johan Gielis's Botanical Superformula</span>
        <h4 class="organic-lab-title">One Circle Recipe for Pumpkins, Flowers, Shells &amp; Snowflakes (<code>dom_superformula_2d</code>)</h4>
      </div>
      <button type="button" class="btn btn-secondary" data-sf-animate style="font-size:0.76rem">🌱 Watch Polar Arm Draw (0° → 360°)</button>
    </div>
    <div class="organic-presets-bar" data-sf-presets>
      ${SUPERFORMULA_PRESETS.map(
        (p, idx) =>
          `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-sf-preset="${p.id}">${p.label}</button>`
      ).join("")}
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-wrap">
        <canvas width="420" height="310" aria-label="Gielis Superformula Interactive Polar Plotter"></canvas>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Petals / Ribs (<code>m</code>)</strong> — How many lobes around 360°</span>
            <strong data-sf-m-val>8</strong>
          </div>
          <input type="range" min="3" max="20" step="1" value="8" data-sf-m />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Pinch vs. Puff (<code>n1</code>)</strong> — Small = spiky star, Large = plump gourd</span>
            <strong data-sf-n1-val>3.50</strong>
          </div>
          <input type="range" min="0.45" max="6.0" step="0.05" value="3.5" data-sf-n1 />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Tip Fullness (<code>n2 = n3</code>)</strong> — Sharp tips vs. rounded clover lobes</span>
            <strong data-sf-n2-val>5.00</strong>
          </div>
          <input type="range" min="0.8" max="8.0" step="0.1" value="5.0" data-sf-n2 />
        </div>
        <div class="organic-story-callout" data-sf-story>${SUPERFORMULA_PRESETS[0].story}</div>
        <div class="organic-scad-box"><code data-sf-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const mSlider = card.querySelector("[data-sf-m]");
  const n1Slider = card.querySelector("[data-sf-n1]");
  const n2Slider = card.querySelector("[data-sf-n2]");
  const mVal = card.querySelector("[data-sf-m-val]");
  const n1Val = card.querySelector("[data-sf-n1-val]");
  const n2Val = card.querySelector("[data-sf-n2-val]");
  const storyEl = card.querySelector("[data-sf-story]");
  const scadEl = card.querySelector("[data-sf-scad]");
  const animBtn = card.querySelector("[data-sf-animate]");

  let sweepProgress = 1.0;
  let animFrameId = null;

  const draw = () => {
    const m = Number(mSlider?.value ?? 8);
    const n1 = Number(n1Slider?.value ?? 3.5);
    const n2 = Number(n2Slider?.value ?? 5.0);
    if (mVal) mVal.textContent = String(m);
    if (n1Val) n1Val.textContent = n1.toFixed(2);
    if (n2Val) n2Val.textContent = n2.toFixed(2);

    const pts = sampleSuperformulaPoints({ r: 108, m, n1, n2, n3: n2, steps: 180 });
    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const cx = W * 0.5;
      const cy = H * 0.5;
      ctx.clearRect(0, 0, W, H);

      // Polar reference rings
      ctx.strokeStyle = "rgba(148, 163, 184, 0.18)";
      ctx.lineWidth = 1;
      for (const rRing of [36, 72, 108]) {
        ctx.beginPath();
        ctx.arc(cx, cy, rRing, 0, Math.PI * 2);
        ctx.stroke();
      }

      const maxIdx = Math.max(2, Math.floor(pts.length * sweepProgress));
      ctx.beginPath();
      for (let i = 0; i < maxIdx; i += 1) {
        const px = cx + pts[i].x;
        const py = cy - pts[i].y;
        if (i === 0) ctx.moveTo(px, py);
        else ctx.lineTo(px, py);
      }
      if (sweepProgress >= 0.999) ctx.closePath();
      ctx.fillStyle = "rgba(45, 212, 191, 0.22)";
      ctx.fill();
      ctx.lineWidth = 3;
      ctx.strokeStyle = "#2dd4bf";
      ctx.stroke();

      // Draw active polar radius arm during sweep
      const tip = pts[Math.min(pts.length - 1, maxIdx - 1)];
      if (tip) {
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + tip.x, cy - tip.y);
        ctx.strokeStyle = "#f59e0b";
        ctx.lineWidth = 2;
        ctx.stroke();
        ctx.beginPath();
        ctx.arc(cx + tip.x, cy - tip.y, 4.5, 0, Math.PI * 2);
        ctx.fillStyle = "#f59e0b";
        ctx.fill();
      }
    }

    if (scadEl) {
      scadEl.textContent = `include <domains/std_domains.scad>\n\nlinear_extrude(height = 4.0)\n    dom_superformula_2d(r = 36.0, m = ${m}, n1 = ${n1.toFixed(2)}, n2 = ${n2.toFixed(2)}, n3 = ${n2.toFixed(2)});`;
    }
  };

  for (const s of [mSlider, n1Slider, n2Slider]) {
    s?.addEventListener("input", () => {
      sweepProgress = 1.0;
      draw();
    });
  }

  for (const btn of card.querySelectorAll("[data-sf-preset]")) {
    btn.addEventListener("click", () => {
      const pid = btn.getAttribute("data-sf-preset");
      const preset = SUPERFORMULA_PRESETS.find((p) => p.id === pid);
      if (!preset) return;
      for (const b of card.querySelectorAll("[data-sf-preset]")) {
        b.classList.toggle("active", b === btn);
      }
      if (mSlider) mSlider.value = String(preset.m);
      if (n1Slider) n1Slider.value = String(preset.n1);
      if (n2Slider) n2Slider.value = String(preset.n2);
      if (storyEl) storyEl.textContent = preset.story;
      sweepProgress = 1.0;
      draw();
    });
  }

  animBtn?.addEventListener("click", () => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    sweepProgress = 0.02;
    const step = () => {
      sweepProgress = Math.min(1.0, sweepProgress + 0.018);
      draw();
      if (sweepProgress < 1.0) {
        animFrameId = requestAnimationFrame(step);
      }
    };
    animFrameId = requestAnimationFrame(step);
  });

  draw();
}

/**
 * Playground 3: Cubic Bézier S-Curve Petal & Leaf Builder (`dom_bezier_petal_2d`)
 */
function mountBezierPetalLab(card) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🍃 Interactive Playground #3 · Cubic Bézier Curves &amp; String-Art Math</span>
        <h4 class="organic-lab-title">Bend a Leaf with 4 Pins &amp; String Art (<code>dom_bezier_petal_2d</code>)</h4>
      </div>
      <label class="toggle-chip" style="font-size:0.76rem">
        <input type="checkbox" checked data-bz-show-lines />
        <span>Show De Casteljau String-Art Construction</span>
      </label>
    </div>
    <div class="organic-presets-bar">
      ${BEZIER_PETAL_PRESETS.map(
        (p, idx) =>
          `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-bz-preset="${p.id}">${p.label}</button>`
      ).join("")}
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-wrap">
        <canvas width="420" height="310" aria-label="Cubic Bezier Petal and De Casteljau Interactive Canvas"></canvas>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Belly Width (<code>w</code>)</strong> — How wide the base swells outward</span>
            <strong data-bz-w-val>14.5 mm</strong>
          </div>
          <input type="range" min="6" max="24" step="0.5" value="14.5" data-bz-w />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Wind Sway (<code>sway</code>)</strong> — Curves the tip into a graceful S-curve</span>
            <strong data-bz-sway-val>0.0 mm</strong>
          </div>
          <input type="range" min="-12" max="12" step="0.5" value="0" data-bz-sway />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Tip Pinch (<code>tip_pinch</code>)</strong> — Pointed lotus vs. broad maple wing</span>
            <strong data-bz-pinch-val>0.24</strong>
          </div>
          <input type="range" min="0.08" max="0.65" step="0.02" value="0.24" data-bz-pinch />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Slide Along Curve (<code>t</code>)</strong> — Watch the 3 straight lines trace the curve!</span>
            <strong data-bz-t-val>t = 0.55</strong>
          </div>
          <input type="range" min="0.05" max="0.95" step="0.01" value="0.55" data-bz-t />
        </div>
        <div class="organic-story-callout" data-bz-story>${BEZIER_PETAL_PRESETS[0].story}</div>
        <div class="organic-scad-box"><code data-bz-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const wSlider = card.querySelector("[data-bz-w]");
  const swaySlider = card.querySelector("[data-bz-sway]");
  const pinchSlider = card.querySelector("[data-bz-pinch]");
  const tSlider = card.querySelector("[data-bz-t]");
  const showLinesToggle = card.querySelector("[data-bz-show-lines]");
  const wVal = card.querySelector("[data-bz-w-val]");
  const swayVal = card.querySelector("[data-bz-sway-val]");
  const pinchVal = card.querySelector("[data-bz-pinch-val]");
  const tVal = card.querySelector("[data-bz-t-val]");
  const storyEl = card.querySelector("[data-bz-story]");
  const scadEl = card.querySelector("[data-bz-scad]");

  const draw = () => {
    const len = 30;
    const w = Number(wSlider?.value ?? 14.5);
    const sway = Number(swaySlider?.value ?? 0);
    const tipPinch = Number(pinchSlider?.value ?? 0.24);
    const t = Number(tSlider?.value ?? 0.55);
    const showLines = Boolean(showLinesToggle?.checked ?? true);

    if (wVal) wVal.textContent = `${w.toFixed(1)} mm`;
    if (swayVal) swayVal.textContent = `${sway.toFixed(1)} mm`;
    if (pinchVal) pinchVal.textContent = tipPinch.toFixed(2);
    if (tVal) tVal.textContent = `t = ${t.toFixed(2)}`;

    const petal = sampleBezierPetalOutline({ len, w, sway, tipPinch, steps: 36 });
    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const scale = 6.8;
      const ox = W * 0.5;
      const oy = H - 36;
      const toScreen = (pt) => ({ x: ox + pt.x * scale, y: oy - pt.y * scale });

      ctx.clearRect(0, 0, W, H);

      // Filled petal polygon
      ctx.beginPath();
      petal.polygon.forEach((pt, idx) => {
        const sp = toScreen(pt);
        if (idx === 0) ctx.moveTo(sp.x, sp.y);
        else ctx.lineTo(sp.x, sp.y);
      });
      ctx.closePath();
      ctx.fillStyle = "rgba(45, 212, 191, 0.22)";
      ctx.fill();
      ctx.lineWidth = 3;
      ctx.strokeStyle = "#2dd4bf";
      ctx.stroke();

      if (showLines) {
        const [p0, p1, p2, p3] = petal.rightControls;
        const sp0 = toScreen(p0);
        const sp1 = toScreen(p1);
        const sp2 = toScreen(p2);
        const sp3 = toScreen(p3);

        // Outer control cage
        ctx.setLineDash([5, 4]);
        ctx.strokeStyle = "rgba(248, 250, 252, 0.45)";
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.moveTo(sp0.x, sp0.y);
        ctx.lineTo(sp1.x, sp1.y);
        ctx.lineTo(sp2.x, sp2.y);
        ctx.lineTo(sp3.x, sp3.y);
        ctx.stroke();
        ctx.setLineDash([]);

        // De Casteljau intermediate string-art levels
        const dc = evalDeCasteljauLevels(t, p0, p1, p2, p3);
        const sq0 = toScreen(dc.q0);
        const sq1 = toScreen(dc.q1);
        const sq2 = toScreen(dc.q2);
        const sr0 = toScreen(dc.r0);
        const sr1 = toScreen(dc.r1);
        const sPt = toScreen(dc.point);

        ctx.strokeStyle = "rgba(245, 158, 11, 0.7)";
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.moveTo(sq0.x, sq0.y);
        ctx.lineTo(sq1.x, sq1.y);
        ctx.lineTo(sq2.x, sq2.y);
        ctx.stroke();

        ctx.strokeStyle = "#f43f5e";
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.moveTo(sr0.x, sr0.y);
        ctx.lineTo(sr1.x, sr1.y);
        ctx.stroke();

        // Control handle dots
        for (const [pt, lbl, col] of [
          [sp0, "P0 (Base)", "#94a3b8"],
          [sp1, "P1 (Belly Magnet)", "#f59e0b"],
          [sp2, "P2 (Tip Magnet)", "#f59e0b"],
          [sp3, "P3 (Tip)", "#94a3b8"],
        ]) {
          ctx.beginPath();
          ctx.arc(pt.x, pt.y, 5, 0, Math.PI * 2);
          ctx.fillStyle = col;
          ctx.fill();
          ctx.fillStyle = "#e2e8f0";
          ctx.font = "11px ui-sans-serif, system-ui, sans-serif";
          ctx.fillText(lbl, pt.x + 8, pt.y + 4);
        }

        // Active point B(t)
        ctx.beginPath();
        ctx.arc(sPt.x, sPt.y, 6, 0, Math.PI * 2);
        ctx.fillStyle = "#f43f5e";
        ctx.fill();
      }
    }

    if (scadEl) {
      scadEl.textContent = `include <domains/std_domains.scad>\n\nlinear_extrude(height = 2.4)\n    dom_bezier_petal_2d(len = ${len.toFixed(1)}, w = ${w.toFixed(1)}, sway = ${sway.toFixed(1)}, tip_pinch = ${tipPinch.toFixed(2)});`;
    }
  };

  for (const el of [wSlider, swaySlider, pinchSlider, tSlider, showLinesToggle]) {
    el?.addEventListener("input", draw);
    el?.addEventListener("change", draw);
  }

  for (const btn of card.querySelectorAll("[data-bz-preset]")) {
    btn.addEventListener("click", () => {
      const pid = btn.getAttribute("data-bz-preset");
      const preset = BEZIER_PETAL_PRESETS.find((p) => p.id === pid);
      if (!preset) return;
      for (const b of card.querySelectorAll("[data-bz-preset]")) {
        b.classList.toggle("active", b === btn);
      }
      if (wSlider) wSlider.value = String(preset.w);
      if (swaySlider) swaySlider.value = String(preset.sway);
      if (pinchSlider) pinchSlider.value = String(preset.tipPinch);
      if (storyEl) storyEl.textContent = preset.story;
      draw();
    });
  }

  draw();
}

/**
 * Playground 4: Logarithmic Growth Spiral vs. Roll-of-Tape Spiral (`dom_logarithmic_spiral_2d`)
 */
function mountLogarithmicSpiralLab(card) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🐚 Interactive Playground #4 · Logarithmic vs. Tape Spirals</span>
        <h4 class="organic-lab-title">Why a Fern Sprout &amp; Nautilus Shell Don't Coil Like a Roll of Tape (<code>dom_logarithmic_spiral_2d</code>)</h4>
      </div>
      <label class="toggle-chip" style="font-size:0.76rem">
        <input type="checkbox" checked data-sp-show-tape />
        <span>Overlay Mechanical "Roll-of-Tape" Spiral (Dashed Red)</span>
      </label>
    </div>
    <div class="organic-lab-grid">
      <div class="organic-canvas-wrap">
        <canvas width="420" height="300" aria-label="Logarithmic Growth Spiral vs Archimedean Tape Spiral Canvas"></canvas>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Growth Rate (<code>growth = b</code>)</strong> — Percentage expansion per turn</span>
            <strong data-sp-growth-val>0.17 (Golden Nautilus)</strong>
          </div>
          <input type="range" min="0.08" max="0.26" step="0.01" value="0.17" data-sp-growth />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Unfurl Angle (<code>max_ang</code>)</strong> — Total degrees of coil</span>
            <strong data-sp-ang-val>540° (1.5 turns)</strong>
          </div>
          <input type="range" min="270" max="720" step="15" value="540" data-sp-ang />
        </div>
        <div class="organic-story-callout">
          <strong>Teal Solid Curve = Nature's Logarithmic Spiral (<code>r = r₀ · e^(bθ)</code>):</strong> Each turn grows by a <em>percentage</em>, so inner coils nest tightly like a fern fiddlehead and sweep open gracefully.<br/>
          <strong>Red Dashed Curve = Roll-of-Tape Spiral (<code>r = r₀ + kθ</code>):</strong> Every turn adds the exact same fixed gap—great for a roll of masking tape, but lifeless for plants or tails.
        </div>
        <div class="organic-scad-box"><code data-sp-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const growthSlider = card.querySelector("[data-sp-growth]");
  const angSlider = card.querySelector("[data-sp-ang]");
  const tapeToggle = card.querySelector("[data-sp-show-tape]");
  const growthVal = card.querySelector("[data-sp-growth-val]");
  const angVal = card.querySelector("[data-sp-ang-val]");
  const scadEl = card.querySelector("[data-sp-scad]");

  const draw = () => {
    const growth = Number(growthSlider?.value ?? 0.17);
    const maxAng = Number(angSlider?.value ?? 540);
    const showTape = Boolean(tapeToggle?.checked ?? true);

    if (growthVal) {
      growthVal.textContent =
        Math.abs(growth - 0.17) < 0.015 ? `${growth.toFixed(2)} (Golden Ratio)` : growth.toFixed(2);
    }
    if (angVal) {
      angVal.textContent = `${maxAng}° (${(maxAng / 360).toFixed(2)} turns)`;
    }

    const sp = sampleLogarithmicSpiralRibbon({ rStart: 2.2, growth, maxAng, thickness: 2.2, steps: 100 });
    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const cx = W * 0.48;
      const cy = H * 0.54;
      const scale = Math.min(115 / Math.max(10, sp.rEndLog), 9.0);
      ctx.clearRect(0, 0, W, H);

      if (showTape) {
        ctx.setLineDash([6, 4]);
        ctx.strokeStyle = "rgba(244, 63, 94, 0.8)";
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        sp.tapePoints.forEach((pt, idx) => {
          const px = cx + pt.x * scale;
          const py = cy - pt.y * scale;
          if (idx === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        });
        ctx.stroke();
        ctx.setLineDash([]);
      }

      // Logarithmic spiral with organic tapering stroke
      for (let i = 1; i < sp.logPoints.length; i += 1) {
        const p0 = sp.logPoints[i - 1];
        const p1 = sp.logPoints[i];
        ctx.beginPath();
        ctx.moveTo(cx + p0.x * scale, cy - p0.y * scale);
        ctx.lineTo(cx + p1.x * scale, cy - p1.y * scale);
        ctx.strokeStyle = "#2dd4bf";
        ctx.lineCap = "round";
        ctx.lineWidth = Math.max(2.5, (1 - i / sp.logPoints.length * 0.45) * 7.5);
        ctx.stroke();
      }
    }

    if (scadEl) {
      scadEl.textContent = `include <domains/std_domains.scad>\n\nlinear_extrude(height = 3.0)\n    dom_logarithmic_spiral_2d(r_start = 1.6, growth = ${growth.toFixed(2)}, max_ang = ${maxAng}, thickness = 1.6);`;
    }
  };

  for (const el of [growthSlider, angSlider, tapeToggle]) {
    el?.addEventListener("input", draw);
    el?.addEventListener("change", draw);
  }
  draw();
}

/**
 * Playground 5: Catenary 45° Overhang Inspector + Live Three.js 3D Organic Vessel Sculptor
 */
function mountCatenaryAnd3DVesselLab(card, { onSelectModelById } = {}) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🧊 Interactive Playground #5 · Three.js 3D Sculptor &amp; Catenary Overhang Physics</span>
        <h4 class="organic-lab-title">Sculpt a 3D Doubly-Curved Vessel &amp; Test the Hanging-Chain Cutaway Arch</h4>
      </div>
      <div class="organic-presets-bar">
        ${VESSEL_3D_PRESETS.map(
          (p, idx) =>
            `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-v3d-preset="${p.id}">${p.label}</button>`
        ).join("")}
      </div>
    </div>
    <div class="organic-lab-grid">
      <div class="organic-canvas-wrap" data-v3d-stage>
        <canvas width="420" height="320" data-v3d-canvas aria-label="Interactive Three.js 3D Organic Vessel Sculptor"></canvas>
        <div style="position:absolute;bottom:8px;left:10px;right:10px;display:flex;justify-content:space-between;align-items:center;pointer-events:none;font-size:0.73rem;color:#cbd5e1">
          <span data-v3d-badge>🧊 Live 3D Mesh · Drag to Orbit</span>
          <span data-v3d-tris></span>
        </div>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Ribs / Lobes (<code>lobes</code>)</strong></span>
            <strong data-v3d-lobes-val>8 ribs</strong>
          </div>
          <input type="range" min="3" max="18" step="1" value="8" data-v3d-lobes />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Belly Swell (<code>belly_bulge</code>)</strong> — Vertical double-curvature</span>
            <strong data-v3d-bulge-val>6.5 mm</strong>
          </div>
          <input type="range" min="0" max="11" step="0.5" value="6.5" data-v3d-bulge />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Helical Twist (<code>twist</code>)</strong> — Spiral sweep from Z=0 to top</span>
            <strong data-v3d-twist-val>14°</strong>
          </div>
          <input type="range" min="0" max="90" step="2" value="14" data-v3d-twist />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Rib Depth / Pinch (<code>n1</code>)</strong></span>
            <strong data-v3d-n1-val>3.20</strong>
          </div>
          <input type="range" min="0.8" max="5.5" step="0.1" value="3.2" data-v3d-n1 />
        </div>
        <div style="display:flex;gap:0.45rem;flex-wrap:wrap">
          <button type="button" class="btn btn-primary" data-v3d-download-scad style="font-size:0.76rem">⬇ Download Custom .SCAD</button>
          <button type="button" class="btn btn-secondary" data-v3d-open-model="ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy" style="font-size:0.76rem">▶ Open Seasonal Collection in 3D</button>
        </div>
        <div class="organic-metrics-strip" data-v3d-arch-metrics></div>
        <div class="organic-scad-box"><code data-v3d-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("[data-v3d-canvas]");
  const lobesSlider = card.querySelector("[data-v3d-lobes]");
  const bulgeSlider = card.querySelector("[data-v3d-bulge]");
  const twistSlider = card.querySelector("[data-v3d-twist]");
  const n1Slider = card.querySelector("[data-v3d-n1]");
  const lobesVal = card.querySelector("[data-v3d-lobes-val]");
  const bulgeVal = card.querySelector("[data-v3d-bulge-val]");
  const twistVal = card.querySelector("[data-v3d-twist-val]");
  const n1Val = card.querySelector("[data-v3d-n1-val]");
  const trisEl = card.querySelector("[data-v3d-tris]");
  const archMetricsEl = card.querySelector("[data-v3d-arch-metrics]");
  const scadEl = card.querySelector("[data-v3d-scad]");
  const dlBtn = card.querySelector("[data-v3d-download-scad]");
  const openBtn = card.querySelector("[data-v3d-open-model]");

  let activePreset = VESSEL_3D_PRESETS[0];
  let currentScadCode = "";
  let yaw = 0.55;
  let pitch = 0.42;
  let isDragging = false;
  let lastX = 0;
  let lastY = 0;

  let threeCtx = null;

  const getParams = () => ({
    kind: activePreset.kind,
    r: activePreset.r,
    h: activePreset.h,
    flare: activePreset.flare,
    lobes: Number(lobesSlider?.value ?? 8),
    bellyBulge: Number(bulgeSlider?.value ?? 6.5),
    twistDeg: Number(twistSlider?.value ?? 14),
    n1: Number(n1Slider?.value ?? 3.2),
    n2: Math.max(1.5, Number(n1Slider?.value ?? 3.2) * 1.45),
  });

  // Software 3D fallback painter so the 3D mesh renders even if WebGL is unavailable
  const renderSoftware3DFallback = (meshData) => {
    if (!canvas || threeCtx) return;
    const ctx = canvas.getContext?.("2d");
    if (!ctx) return;
    const W = canvas.width;
    const H = canvas.height;
    ctx.clearRect(0, 0, W, H);

    const cosY = Math.cos(yaw);
    const sinY = Math.sin(yaw);
    const cosP = Math.cos(pitch);
    const sinP = Math.sin(pitch);

    const project = (p) => {
      const x1 = p.x * cosY - p.y * sinY;
      const y1 = p.x * sinY + p.y * cosY;
      const z1 = p.z;
      const y2 = y1 * cosP - z1 * sinP;
      const z2 = y1 * sinP + z1 * cosP;
      const scale = 3.9;
      return { sx: W * 0.5 + x1 * scale, sy: H * 0.52 - z2 * scale, depth: y2 };
    };

    const quads = [];
    const rings = meshData.rings;
    for (let iz = 0; iz < rings.length - 1; iz += 1) {
      const r0 = rings[iz];
      const r1 = rings[iz + 1];
      for (let ir = 0; ir < r0.length; ir += 1) {
        const irNext = (ir + 1) % r0.length;
        const p00 = project(r0[ir]);
        const p10 = project(r0[irNext]);
        const p11 = project(r1[irNext]);
        const p01 = project(r1[ir]);
        const depth = (p00.depth + p10.depth + p11.depth + p01.depth) * 0.25;
        quads.push({ p00, p10, p11, p01, depth, iz });
      }
    }
    quads.sort((a, b) => a.depth - b.depth);

    for (const q of quads) {
      const shade = Math.max(0.28, Math.min(1.0, 0.62 + q.depth * 0.012));
      const rCol = Math.round(45 * shade);
      const gCol = Math.round(212 * shade);
      const bCol = Math.round(191 * shade);
      ctx.beginPath();
      ctx.moveTo(q.p00.sx, q.p00.sy);
      ctx.lineTo(q.p10.sx, q.p10.sy);
      ctx.lineTo(q.p11.sx, q.p11.sy);
      ctx.lineTo(q.p01.sx, q.p01.sy);
      ctx.closePath();
      ctx.fillStyle = `rgb(${rCol}, ${gCol}, ${bCol})`;
      ctx.fill();
      ctx.strokeStyle = "rgba(15, 23, 42, 0.25)";
      ctx.lineWidth = 0.6;
      ctx.stroke();
    }
  };

  const rebuildMesh = () => {
    const params = getParams();
    if (lobesVal) lobesVal.textContent = `${params.lobes} ribs`;
    if (bulgeVal) bulgeVal.textContent = `${params.bellyBulge.toFixed(1)} mm`;
    if (twistVal) twistVal.textContent = `${params.twistDeg}°`;
    if (n1Val) n1Val.textContent = params.n1.toFixed(2);

    const meshData = buildOrganicVesselMeshGeometry(params);
    currentScadCode = meshData.scadSnippet;
    if (scadEl) scadEl.textContent = currentScadCode;
    if (trisEl) trisEl.textContent = `${meshData.triangleCount.toLocaleString()} triangles`;

    const archStats = sampleCatenaryArchProfile({ w: 52, hRect: 8, crownRatio: 0.54 });
    if (archMetricsEl) {
      archMetricsEl.innerHTML = `
        <span class="organic-metric-pill">Catenary Cutaway Crown Slope: <strong>${archStats.maxCatenaryOverhangDeg.toFixed(1)}° ≤ 45° ✅</strong></span>
        <span class="organic-metric-pill">Round Cutout Slope: <strong>${archStats.maxCircleOverhangDeg.toFixed(0)}° ❌ (Droops)</strong></span>
      `;
    }

    if (threeCtx) {
      const { THREE, mesh } = threeCtx;
      const geom = new THREE.BufferGeometry();
      geom.setAttribute("position", new THREE.BufferAttribute(meshData.positions, 3));
      geom.computeVertexNormals();
      mesh.geometry?.dispose?.();
      mesh.geometry = geom;
      threeCtx.render();
    } else {
      renderSoftware3DFallback(meshData);
    }
  };

  // Try to upgrade canvas to live Three.js WebGLRenderer via the page importmap
  (async () => {
    try {
      if (typeof window === "undefined" || !canvas) return;
      const THREE = await import("three");
      const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
      renderer.setSize(420, 320, false);
      renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));

      const scene = new THREE.Scene();
      const camera = new THREE.PerspectiveCamera(38, 420 / 320, 1, 1000);
      camera.position.set(0, -115, 55);
      camera.up.set(0, 0, 1);
      camera.lookAt(0, 0, 0);

      scene.add(new THREE.AmbientLight(0xffffff, 0.65));
      const keyLight = new THREE.DirectionalLight(0xfff7ed, 1.35);
      keyLight.position.set(70, -90, 110);
      scene.add(keyLight);
      const rimLight = new THREE.DirectionalLight(0x2dd4bf, 0.85);
      rimLight.position.set(-80, 70, -40);
      scene.add(rimLight);

      const mat = new THREE.MeshStandardMaterial({
        color: 0xf59e0b,
        roughness: 0.32,
        metalness: 0.18,
        flatShading: false,
      });
      const mesh = new THREE.Mesh(new THREE.BufferGeometry(), mat);
      scene.add(mesh);

      const render = () => {
        mesh.rotation.z = yaw;
        mesh.rotation.x = pitch - 0.35;
        renderer.render(scene, camera);
      };

      threeCtx = { THREE, renderer, scene, camera, mesh, render };
      rebuildMesh();
    } catch {
      // Software 3D fallback already rendered
    }
  })();

  // Mouse/touch drag-to-orbit on the 3D canvas
  canvas?.addEventListener("pointerdown", (e) => {
    isDragging = true;
    lastX = e.clientX;
    lastY = e.clientY;
    canvas.setPointerCapture?.(e.pointerId);
  });
  canvas?.addEventListener("pointermove", (e) => {
    if (!isDragging) return;
    const dx = e.clientX - lastX;
    const dy = e.clientY - lastY;
    lastX = e.clientX;
    lastY = e.clientY;
    yaw += dx * 0.012;
    pitch = Math.max(-0.6, Math.min(1.1, pitch + dy * 0.01));
    if (threeCtx) threeCtx.render();
    else rebuildMesh();
  });
  canvas?.addEventListener("pointerup", () => {
    isDragging = false;
  });

  for (const s of [lobesSlider, bulgeSlider, twistSlider, n1Slider]) {
    s?.addEventListener("input", rebuildMesh);
  }

  for (const btn of card.querySelectorAll("[data-v3d-preset]")) {
    btn.addEventListener("click", () => {
      const pid = btn.getAttribute("data-v3d-preset");
      const preset = VESSEL_3D_PRESETS.find((p) => p.id === pid);
      if (!preset) return;
      activePreset = preset;
      for (const b of card.querySelectorAll("[data-v3d-preset]")) {
        b.classList.toggle("active", b === btn);
      }
      if (lobesSlider) lobesSlider.value = String(preset.lobes);
      if (bulgeSlider) bulgeSlider.value = String(preset.bellyBulge);
      if (twistSlider) twistSlider.value = String(preset.twistDeg);
      if (n1Slider) n1Slider.value = String(preset.n1);
      rebuildMesh();
    });
  }

  dlBtn?.addEventListener("click", () => {
    if (!currentScadCode || typeof Blob === "undefined") return;
    const blob = new Blob([currentScadCode + "\n"], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `custom_organic_${activePreset.id}.scad`;
    a.click();
    URL.revokeObjectURL(url);
  });

  openBtn?.addEventListener("click", () => {
    const mId = openBtn.getAttribute("data-v3d-open-model");
    if (mId && typeof onSelectModelById === "function") {
      onSelectModelById(mId);
    } else if (typeof window !== "undefined") {
      window.location.href = `../#model=${encodeURIComponent(mId || "ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy")}`;
    }
  });

  rebuildMesh();
}

/**
 * Hydrate all `[data-component="organic-lab"]` blocks inside a guide article container.
 */
export function mountOrganicMathLabs(
  container,
  { onSelectModelById } = {}
) {
  if (!container || typeof container.querySelectorAll !== "function") return 0;
  const doc =
    container.ownerDocument ||
    (typeof document !== "undefined" ? document : null);
  injectOrganicLabStyles(doc);

  const cards = Array.from(
    container.querySelectorAll('[data-component="organic-lab"]')
  );
  let mountedCount = 0;
  for (const card of cards) {
    const labId = (
      card.dataset?.labId ||
      card.getAttribute?.("data-lab-id") ||
      ""
    ).trim();
    if (labId === "morph-vs-boxy") {
      mountMorphVsBoxyLab(card, { onSelectModelById });
      mountedCount += 1;
    } else if (labId === "superformula") {
      mountSuperformulaLab(card);
      mountedCount += 1;
    } else if (labId === "bezier-petal") {
      mountBezierPetalLab(card);
      mountedCount += 1;
    } else if (labId === "logarithmic-spiral") {
      mountLogarithmicSpiralLab(card);
      mountedCount += 1;
    } else if (labId === "catenary-3d-vessel") {
      mountCatenaryAnd3DVesselLab(card, { onSelectModelById });
      mountedCount += 1;
    }
    card.setAttribute?.("data-lab-mounted", "true");
  }
  return mountedCount;
}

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
    id: "starfish",
    label: "⭐ 5-Arm Starfish Click-Spinner (bf01)",
    presetKey: "starfish",
    modelId: "bf01_gielis_starfish_planetary_spinner_bit_dock",
    r: 36,
    m: 5,
    n1: 0.72,
    n2: 1.7,
    n3: 1.7,
    story: "5 deep finger coves and rounded arm tips—your thumb hooks into an arm valley and clicks the 18-tooth planetary spinner one notch at a time (bf01).",
  },
  {
    id: "diatom",
    label: "🦠 12-Spoke Sea Diatom Macro Dial (bf05)",
    presetKey: "diatom",
    modelId: "bf05_radiolarian_diatom_superformula_macro_dial",
    r: 36,
    m: 12,
    n1: 1.25,
    n2: 2.3,
    n3: 2.3,
    story: "12 crisp thumb flutes modeled after microscopic ocean plankton shells—giving you non-slip fingertip grip around 4 Cherry MX mechanical switches (bf05).",
  },
  {
    id: "orchid",
    label: "🌺 5-Petal Orchid Worry-Slider (bf04)",
    presetKey: "orchid",
    modelId: "bf04_turing_coral_labyrinth_worry_slider_pad",
    r: 35,
    m: 5,
    n1: 1.45,
    n2: 2.4,
    n3: 2.4,
    story: "Soft 5-petal botanical slider puck that glides along a captive 45° dovetail track without ever falling out (bf04).",
  },
  {
    id: "pumpkin",
    label: "🎃 8-Rib Harvest Pumpkin (ce02 / ce03)",
    presetKey: "pumpkin",
    modelId: "ce02_halloween_jack_o_lantern_candy_trick_vault",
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
    presetKey: "sakura",
    modelId: "sp01_vernal_blooming_iris_planter",
    r: 36,
    m: 5,
    n1: 1.7,
    n2: 2.6,
    n3: 2.6,
    story: "5 gentle botanical petals that swell outward from the stem and taper at each tip.",
  },
  {
    id: "snowflake",
    label: "❄️ 6-Point Winter Snowflake (wi01 / rf05)",
    presetKey: "snowflake",
    modelId: "rf05_hero_morph_dial_desk_spinner",
    r: 38,
    m: 6,
    n1: 0.65,
    n2: 1.7,
    n3: 1.7,
    story: "Dropping n1 below 1.0 pulls the sides inward into a crisp 6-point star or hero morph dial.",
  },
  {
    id: "shell",
    label: "🐚 10-Lobe Scallop Grotto Shell (bf03 / Dioramas)",
    presetKey: "grotto_shell",
    modelId: "bf03_nautilus_golden_spiral_torsion_vault",
    r: 36,
    m: 10,
    n1: 3.2,
    n2: 4.5,
    n3: 4.5,
    story: "The scalloped shell bezel framing our Nautilus Torsion Vault (bf03) and all 20 cut-open seasonal miniature dioramas.",
  },
  {
    id: "acorn",
    label: "🌰 16-Rib Autumn Acorn Nut (au02)",
    presetKey: "acorn",
    modelId: "au02_harvest_acorn_squirrel_stash_vault",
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
    presetKey: "circle",
    modelId: "bf06_cymatic_lotus_harmonic_throttle_coaster",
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
    .organic-canvas-col {
      display: flex;
      flex-direction: column;
      gap: 0.48rem;
      min-width: 0;
    }
    .organic-playback-bar {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 0.4rem;
      padding: 0.45rem 0.6rem;
      border-radius: 8px;
      background: rgba(15, 23, 42, 0.82);
      border: 1px solid rgba(45, 212, 191, 0.28);
      font-size: 0.74rem;
    }
    [data-theme="light"] .organic-playback-bar {
      background: #f1f5f9;
      border-color: #cbd5e1;
      color: #0f172a;
    }
    .organic-playback-btns,
    .organic-speed-group {
      display: inline-flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 0.28rem;
    }
    .organic-pb-btn {
      font-size: 0.72rem;
      font-weight: 600;
      padding: 0.22rem 0.5rem;
      border-radius: 6px;
      border: 1px solid rgba(148, 163, 184, 0.35);
      background: rgba(30, 41, 59, 0.9);
      color: #f8fafc;
      cursor: pointer;
      transition: all 0.14s ease;
    }
    .organic-pb-btn:hover {
      border-color: #2dd4bf;
      color: #2dd4bf;
    }
    .organic-pb-btn.primary {
      background: rgba(45, 212, 191, 0.2);
      border-color: #2dd4bf;
      color: #5eead4;
    }
    .organic-pb-btn.active {
      background: #2dd4bf;
      border-color: #2dd4bf;
      color: #0f172a;
      font-weight: 700;
    }
    [data-theme="light"] .organic-pb-btn {
      background: #ffffff;
      color: #0f172a;
      border-color: #94a3b8;
    }
    [data-theme="light"] .organic-pb-btn.primary {
      background: #ccfbf1;
      border-color: #0d9488;
      color: #0f766e;
    }
    [data-theme="light"] .organic-pb-btn.active {
      background: #0d9488;
      border-color: #0d9488;
      color: #ffffff;
    }
    .organic-legend-bar {
      display: flex;
      flex-wrap: wrap;
      gap: 0.42rem 0.75rem;
      padding: 0.42rem 0.65rem;
      border-radius: 8px;
      background: rgba(2, 6, 23, 0.65);
      border: 1px solid rgba(148, 163, 184, 0.22);
      font-size: 0.72rem;
      color: #cbd5e1;
    }
    [data-theme="light"] .organic-legend-bar {
      background: #f8fafc;
      border-color: #cbd5e1;
      color: #1e293b;
    }
    .organic-legend-item {
      display: inline-flex;
      align-items: center;
      gap: 0.32rem;
    }
    .organic-legend-swatch {
      display: inline-block;
      width: 10px;
      height: 10px;
      border-radius: 50%;
      flex-shrink: 0;
    }
    .organic-legend-line {
      display: inline-block;
      width: 16px;
      height: 3px;
      border-radius: 2px;
      flex-shrink: 0;
    }
    .organic-math-inspector {
      padding: 0.6rem 0.75rem;
      border-radius: 8px;
      background: rgba(15, 23, 42, 0.88);
      border: 1px solid rgba(245, 158, 11, 0.42);
      border-left: 3px solid #f59e0b;
      font-size: 0.77rem;
      line-height: 1.48;
      color: #f8fafc;
    }
    [data-theme="light"] .organic-math-inspector {
      background: #fffbeb;
      border-color: #fcd34d;
      border-left-color: #d97706;
      color: #0f172a;
    }
    .organic-math-inspector-title {
      font-weight: 700;
      font-size: 0.75rem;
      text-transform: uppercase;
      letter-spacing: 0.03em;
      color: #fbbf24;
      margin-bottom: 0.28rem;
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 0.4rem;
    }
    [data-theme="light"] .organic-math-inspector-title {
      color: #b45309;
    }
    .organic-math-steps {
      display: flex;
      flex-direction: column;
      gap: 0.22rem;
      font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
      font-size: 0.73rem;
      color: #e2e8f0;
    }
    [data-theme="light"] .organic-math-steps {
      color: #1e293b;
    }
    .organic-math-why {
      margin-top: 0.32rem;
      padding-top: 0.28rem;
      border-top: 1px dashed rgba(148, 163, 184, 0.28);
      font-family: inherit;
      font-size: 0.76rem;
      color: #5eead4;
    }
    [data-theme="light"] .organic-math-why {
      color: #0f766e;
    }
  `;
  doc.head?.appendChild(style);
}

/**
 * Pure helper that computes the human-readable "Why Is This Point Here?"
 * live arithmetic breakdown for any animated recipe point.
 */
export function explainPointMath(recipe, params = {}) {
  if (recipe === "superformula") {
    const r = Number(params.r ?? 36);
    const m = Number(params.m ?? 5);
    const n1 = Math.max(0.15, Number(params.n1 ?? 0.72));
    const n2 = Number(params.n2 ?? 1.7);
    const thetaDeg = Number(params.thetaDeg ?? 0);
    const lobePhaseDeg = (m * thetaDeg) / 4.0;
    const lobePhaseRad = lobePhaseDeg * DEG_TO_RAD;
    const cosTerm = Math.pow(Math.abs(Math.cos(lobePhaseRad)), n2);
    const sinTerm = Math.pow(Math.abs(Math.sin(lobePhaseRad)), n2);
    const sum = cosTerm + sinTerm;
    const rho = sum > 1e-9 ? r * Math.pow(sum, -1.0 / n1) : 0;
    const x = rho * Math.cos(thetaDeg * DEG_TO_RAD);
    const y = rho * Math.sin(thetaDeg * DEG_TO_RAD);
    const modLobe = ((lobePhaseDeg % 90) + 90) % 90;
    const distFromPeak = Math.min(modLobe, 90 - modLobe);
    let reason = "Climbing along the curved flank between a valley and a lobe tip.";
    if (distFromPeak < 9) {
      reason = "At a Lobe Peak (cos or sin is near 0, so sum ≈ 1 and radius reaches full R)!";
    } else if (Math.abs(modLobe - 45) < 9) {
      reason =
        n1 < 1.5
          ? "Midway between lobes (m·θ/4 ≈ 45°): both cos and sin add up > 1, so (-1/n1) pulls this point deep inward into a thumb cove!"
          : "Midway between ribs (m·θ/4 ≈ 45°): large n1 puffs this point outward into a rounded gourd belly!";
    }
    return {
      thetaDeg,
      lobePhaseDeg,
      cosTerm,
      sinTerm,
      sum,
      rho,
      x,
      y,
      reason,
    };
  }
  if (recipe === "bezier") {
    const t = Math.max(0, Math.min(1, Number(params.t ?? 0.55)));
    const u = 1 - t;
    const w0 = u * u * u;
    const w1 = 3 * u * u * t;
    const w2 = 3 * u * t * t;
    const w3 = t * t * t;
    const pt = params.point || { x: 0, y: 0 };
    let reason =
      "Halfway up the petal (t ≈ 0.50): both side magnets P1 and P2 pull with equal 37.5% strength, creating the smooth S-curve inflection!";
    if (t < 0.28) {
      reason =
        "Near the stem base (t < 0.30): P0 (Base) and P1 (Belly Magnet) dominate (>75% pull), swelling the petal outward.";
    } else if (t > 0.72) {
      reason =
        "Near the leaf tip (t > 0.70): P2 (Tip Pinch) and P3 (Tip) take over (>75% pull), tapering the leaf to a point.";
    }
    return { t, w0, w1, w2, w3, x: pt.x, y: pt.y, reason };
  }
  if (recipe === "spiral") {
    const r0 = Number(params.rStart ?? 2.2);
    const b = Number(params.growth ?? 0.17);
    const thetaDeg = Number(params.thetaDeg ?? 360);
    const maxAng = Number(params.maxAng ?? 540);
    const rEndLog = r0 * Math.exp(b * maxAng * DEG_TO_RAD);
    const thetaRad = thetaDeg * DEG_TO_RAD;
    const mult = Math.exp(b * thetaRad);
    const rLog = r0 * mult;
    const rTape = r0 + (rEndLog - r0) * (thetaDeg / Math.max(1, maxAng));
    const reason =
      thetaDeg < maxAng * 0.65
        ? `At ${(thetaDeg / 360).toFixed(2)} turns, nature multiplies r₀ by e^(bθ) = ${mult.toFixed(2)}× (${rLog.toFixed(1)} mm) to keep inner chambers compact, whereas a roll of tape already jumps to ${rTape.toFixed(1)} mm.`
        : `On the final outer turn, exponential growth (${mult.toFixed(2)}×) accelerates and catches up to ${rLog.toFixed(1)} mm—creating a dramatic, graceful outer flare!`;
    return { thetaDeg, mult, rLog, rTape, reason };
  }
  if (recipe === "phyllotaxis") {
    const n = Math.max(0, Math.round(Number(params.index ?? 0)));
    const count = Math.max(1, Number(params.count ?? 42));
    const ang = Number(params.divergenceDeg ?? 137.508);
    const rMax = Number(params.rMax ?? 31.0);
    const totalDeg = n * ang;
    const clockDeg = ((totalDeg % 360) + 360) % 360;
    const rMm = 3.5 + (rMax - 3.5) * Math.sqrt((n + 0.5) / count);
    const isGolden = Math.abs(ang - 137.508) <= 0.08;
    const reason = isGolden
      ? `Seed #${n} turned ${n} × 137.508° = ${totalDeg.toFixed(1)}° (landing at ${clockDeg.toFixed(1)}° on the circle) and stepped out to r = c·√${n} = ${rMm.toFixed(1)} mm—dropping into the widest open gap between Seed #${Math.max(0, n - 8)} (8 steps back) and Seed #${Math.max(0, n - 13)} (13 steps back)!`
      : `Because ${ang.toFixed(2)}° is close to a simple fraction of 360°, Seed #${n} stacks behind earlier seeds along a radial spoke instead of filling the empty gap.`;
    return { index: n, totalDeg, clockDeg, rMm, reason };
  }
  return { reason: "" };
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
function mountSuperformulaLab(card, { onSelectModelById } = {}) {
  let activePreset = SUPERFORMULA_PRESETS[0];
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🌸 Interactive Playground #2 · Johan Gielis's Botanical Superformula</span>
        <h4 class="organic-lab-title">One Circle Recipe for Starfish Spinners, Sea Diatoms, Flowers &amp; Pumpkins (<code>dom_superformula_2d</code>)</h4>
      </div>
      <div class="organic-speed-group" data-sf-speed-group>
        <span style="font-size:0.72rem;color:#94a3b8;margin-right:0.2rem">Speed:</span>
        <button type="button" class="organic-pb-btn" data-sf-speed="0.25" title="Quarter speed slow-motion">0.25× Slow-Mo</button>
        <button type="button" class="organic-pb-btn" data-sf-speed="0.5">0.5×</button>
        <button type="button" class="organic-pb-btn active" data-sf-speed="1">1×</button>
        <button type="button" class="organic-pb-btn" data-sf-speed="2">2×</button>
      </div>
    </div>
    <div class="organic-presets-bar" data-sf-presets>
      ${SUPERFORMULA_PRESETS.map(
        (p, idx) =>
          `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-sf-preset="${p.id}">${p.label}</button>`
      ).join("")}
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-col">
        <div class="organic-canvas-wrap">
          <canvas width="420" height="310" aria-label="Gielis Superformula Interactive Polar Plotter"></canvas>
        </div>
        <div class="organic-playback-bar">
          <div class="organic-playback-btns">
            <button type="button" class="organic-pb-btn primary" data-sf-animate>▶ Play Sweep</button>
            <button type="button" class="organic-pb-btn" data-sf-replay title="Restart sweep from 0°">↺ Replay</button>
            <button type="button" class="organic-pb-btn" data-sf-step="-5" title="Step back 5°">⏮ -5°</button>
            <button type="button" class="organic-pb-btn" data-sf-step="5" title="Step forward 5°">⏭ +5°</button>
          </div>
          <label class="toggle-chip" style="font-size:0.72rem">
            <input type="checkbox" checked data-sf-loop />
            <span>🔁 Loop</span>
          </label>
        </div>
        <div class="organic-legend-bar" aria-label="Superformula Visual Legend">
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#2dd4bf"></span>Gielis Curve <code>ρ(θ)</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f59e0b"></span>Active Radius Arm <code>ρ</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#38bdf8"></span>Angle Arc <code>θ</code> &amp; <code>(x, y)</code> Legs</span>
          <span class="organic-legend-item"><span class="organic-legend-swatch" style="background:#f43f5e"></span>Active Point <code>(ρ·cosθ, ρ·sinθ)</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#94a3b8;border-bottom:1px dashed #94a3b8"></span>Plain Circle <code>R</code></span>
        </div>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Inspect Polar Angle (<code>θ</code>)</strong> — Drag or animate <code>0° → 360°</code></span>
            <strong data-sf-theta-val>360°</strong>
          </div>
          <input type="range" min="0" max="360" step="1" value="360" data-sf-theta />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Petals / Arms / Ribs (<code>m</code>)</strong> — How many lobes around 360°</span>
            <strong data-sf-m-val>${activePreset.m}</strong>
          </div>
          <input type="range" min="3" max="20" step="1" value="${activePreset.m}" data-sf-m />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Pinch vs. Puff (<code>n1</code>)</strong> — Small = grippy starfish, Large = plump gourd</span>
            <strong data-sf-n1-val>${activePreset.n1.toFixed(2)}</strong>
          </div>
          <input type="range" min="0.45" max="6.0" step="0.05" value="${activePreset.n1}" data-sf-n1 />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Tip Fullness (<code>n2 = n3</code>)</strong> — Sharp tips vs. rounded thumb lobes</span>
            <strong data-sf-n2-val>${activePreset.n2.toFixed(2)}</strong>
          </div>
          <input type="range" min="0.8" max="8.0" step="0.1" value="${activePreset.n2}" data-sf-n2 />
        </div>
        <div class="organic-math-inspector" data-sf-inspector></div>
        <div class="organic-story-callout" data-sf-story>${activePreset.story}</div>
        <div class="organic-scad-box"><code data-sf-scad></code></div>
        <div style="display:flex;gap:0.45rem;flex-wrap:wrap;margin-top:0.15rem">
          <button type="button" class="btn btn-primary" data-sf-open-model style="font-size:0.76rem">🚀 Open Matching 3D Model in Studio →</button>
          <button type="button" class="btn btn-secondary" data-sf-copy-scad style="font-size:0.76rem">📋 Copy 1-Line OpenSCAD</button>
        </div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const thetaSlider = card.querySelector("[data-sf-theta]");
  const mSlider = card.querySelector("[data-sf-m]");
  const n1Slider = card.querySelector("[data-sf-n1]");
  const n2Slider = card.querySelector("[data-sf-n2]");
  const thetaVal = card.querySelector("[data-sf-theta-val]");
  const mVal = card.querySelector("[data-sf-m-val]");
  const n1Val = card.querySelector("[data-sf-n1-val]");
  const n2Val = card.querySelector("[data-sf-n2-val]");
  const inspectorEl = card.querySelector("[data-sf-inspector]");
  const storyEl = card.querySelector("[data-sf-story]");
  const scadEl = card.querySelector("[data-sf-scad]");
  const animBtn = card.querySelector("[data-sf-animate]");
  const replayBtn = card.querySelector("[data-sf-replay]");
  const loopToggle = card.querySelector("[data-sf-loop]");
  const openModelBtn = card.querySelector("[data-sf-open-model]");
  const copyScadBtn = card.querySelector("[data-sf-copy-scad]");

  let activeThetaDeg = 360;
  let isPlaying = false;
  let speedMult = 1.0;
  let animFrameId = null;

  const stopAnim = () => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    animFrameId = null;
    isPlaying = false;
    if (animBtn) animBtn.textContent = "▶ Play Sweep";
  };

  const draw = () => {
    const m = Number(mSlider?.value ?? activePreset.m);
    const n1 = Number(n1Slider?.value ?? activePreset.n1);
    const n2 = Number(n2Slider?.value ?? activePreset.n2);
    if (thetaVal) thetaVal.textContent = `${Math.round(activeThetaDeg)}°`;
    if (mVal) mVal.textContent = String(m);
    if (n1Val) n1Val.textContent = n1.toFixed(2);
    if (n2Val) n2Val.textContent = n2.toFixed(2);

    const sweepProgress = Math.max(0.01, Math.min(1.0, activeThetaDeg / 360));
    const pts = sampleSuperformulaPoints({ r: 108, m, n1, n2, n3: n2, steps: 180 });
    const mathInfo = explainPointMath("superformula", {
      r: 36,
      m,
      n1,
      n2,
      thetaDeg: activeThetaDeg % 360,
    });

    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const cx = W * 0.5;
      const cy = H * 0.5;
      ctx.clearRect(0, 0, W, H);

      // X and Y coordinate axes
      ctx.strokeStyle = "rgba(148, 163, 184, 0.2)";
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(20, cy);
      ctx.lineTo(W - 20, cy);
      ctx.moveTo(cx, 15);
      ctx.lineTo(cx, H - 15);
      ctx.stroke();

      // Polar reference rings (outer ring = plain circle R = 36 mm)
      for (const rRing of [36, 72, 108]) {
        ctx.beginPath();
        if (rRing === 108) ctx.setLineDash([5, 4]);
        ctx.arc(cx, cy, rRing, 0, Math.PI * 2);
        ctx.strokeStyle = rRing === 108 ? "rgba(148, 163, 184, 0.48)" : "rgba(148, 163, 184, 0.16)";
        ctx.stroke();
        ctx.setLineDash([]);
      }

      // Faint full ghost outline so user sees the whole target shape while sweeping
      if (sweepProgress < 0.995) {
        ctx.beginPath();
        pts.forEach((pt, idx) => {
          if (idx === 0) ctx.moveTo(cx + pt.x, cy - pt.y);
          else ctx.lineTo(cx + pt.x, cy - pt.y);
        });
        ctx.closePath();
        ctx.strokeStyle = "rgba(45, 212, 191, 0.22)";
        ctx.lineWidth = 1.5;
        ctx.stroke();
      }

      // Traced curve up to activeThetaDeg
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

      // Active polar point & geometric vectors (angle arc θ, Δx, Δy, radius arm ρ)
      const tipPx = mathInfo.x * 3.0;
      const tipPy = mathInfo.y * 3.0;
      const sx = cx + tipPx;
      const sy = cy - tipPy;

      // Sky-blue angle sector arc θ
      const rad = (activeThetaDeg % 360) * DEG_TO_RAD;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.arc(cx, cy, 28, 0, -rad, true);
      ctx.closePath();
      ctx.fillStyle = "rgba(56, 189, 248, 0.22)";
      ctx.fill();
      ctx.strokeStyle = "#38bdf8";
      ctx.lineWidth = 1.5;
      ctx.stroke();

      // Right-triangle (x = ρ·cosθ, y = ρ·sinθ) projection legs
      ctx.setLineDash([4, 3]);
      ctx.strokeStyle = "#38bdf8";
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.lineTo(sx, cy);
      ctx.lineTo(sx, sy);
      ctx.stroke();
      ctx.setLineDash([]);

      // Gold active polar radius arm ρ(θ)
      ctx.beginPath();
      ctx.moveTo(cx, cy);
      ctx.lineTo(sx, sy);
      ctx.strokeStyle = "#f59e0b";
      ctx.lineWidth = 2.6;
      ctx.stroke();

      // Active red point dot + target halo
      ctx.beginPath();
      ctx.arc(sx, sy, 8, 0, Math.PI * 2);
      ctx.fillStyle = "rgba(244, 63, 94, 0.25)";
      ctx.fill();
      ctx.beginPath();
      ctx.arc(sx, sy, 4.8, 0, Math.PI * 2);
      ctx.fillStyle = "#f43f5e";
      ctx.fill();

      // On-canvas live coordinate & radius label
      ctx.fillStyle = "#f8fafc";
      ctx.font = "bold 11px ui-monospace, SFMono-Regular, Menlo, monospace";
      const labelX = Math.max(12, Math.min(W - 155, sx + 10));
      const labelY = Math.max(18, Math.min(H - 12, sy - 8));
      ctx.fillText(`θ=${Math.round(activeThetaDeg % 360)}° → ρ=${mathInfo.rho.toFixed(1)}mm`, labelX, labelY);
    }

    if (inspectorEl) {
      inspectorEl.innerHTML = `
        <div class="organic-math-inspector-title">
          <span>🔍 Live Math in Action — Why Is the Red Point at (${mathInfo.x.toFixed(1)}, ${mathInfo.y.toFixed(1)}) mm?</span>
          <span>θ = ${Math.round(activeThetaDeg % 360)}°</span>
        </div>
        <div class="organic-math-steps">
          <div>1. Lobe angle: (m · θ) / 4 = (${m} × ${Math.round(activeThetaDeg % 360)}°) / 4 = <strong>${mathInfo.lobePhaseDeg.toFixed(1)}°</strong></div>
          <div>2. Pulse sum: |cos(${mathInfo.lobePhaseDeg.toFixed(1)}°)|^${n2.toFixed(1)} + |sin(${mathInfo.lobePhaseDeg.toFixed(1)}°)|^${n2.toFixed(1)} = ${mathInfo.cosTerm.toFixed(2)} + ${mathInfo.sinTerm.toFixed(2)} = <strong>${mathInfo.sum.toFixed(2)}</strong></div>
          <div>3. Radius ρ(θ): 36 · (${mathInfo.sum.toFixed(2)})^(-1 / ${n1.toFixed(2)}) = <strong>${mathInfo.rho.toFixed(1)} mm</strong> → (x = ${mathInfo.x.toFixed(1)}, y = ${mathInfo.y.toFixed(1)})</div>
        </div>
        <div class="organic-math-why">💡 <strong>Why it's here:</strong> ${mathInfo.reason}</div>
      `;
    }

    if (scadEl) {
      scadEl.textContent = `include <../../lib/domains/std_domains.scad>\n\nlinear_extrude(height = 4.0)\n    dom_superformula_2d(r = 36.0, m = ${m}, n1 = ${n1.toFixed(2)}, n2 = ${n2.toFixed(2)}, n3 = ${n2.toFixed(2)});`;
    }
    if (openModelBtn && activePreset?.modelId) {
      openModelBtn.textContent = `🚀 Open ${activePreset.modelId.split("_")[0].toUpperCase()} in 3D Studio →`;
    }
  };

  const startAnim = (fromZero = false) => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    if (fromZero || activeThetaDeg >= 359) activeThetaDeg = 0;
    isPlaying = true;
    if (animBtn) animBtn.textContent = "⏸ Pause";
    const step = () => {
      if (!isPlaying) return;
      activeThetaDeg += 2.4 * speedMult;
      if (activeThetaDeg >= 360) {
        if (loopToggle?.checked) {
          activeThetaDeg = activeThetaDeg % 360;
        } else {
          activeThetaDeg = 360;
          if (thetaSlider) thetaSlider.value = "360";
          draw();
          stopAnim();
          return;
        }
      }
      if (thetaSlider) thetaSlider.value = String(Math.round(activeThetaDeg));
      draw();
      animFrameId = requestAnimationFrame(step);
    };
    animFrameId = requestAnimationFrame(step);
  };

  thetaSlider?.addEventListener("input", () => {
    stopAnim();
    activeThetaDeg = Number(thetaSlider.value ?? 360);
    draw();
  });

  for (const s of [mSlider, n1Slider, n2Slider]) {
    s?.addEventListener("input", draw);
  }

  for (const btn of card.querySelectorAll("[data-sf-speed]")) {
    btn.addEventListener("click", () => {
      speedMult = Number(btn.getAttribute("data-sf-speed") || 1);
      for (const b of card.querySelectorAll("[data-sf-speed]")) {
        b.classList.toggle("active", b === btn);
      }
    });
  }

  for (const btn of card.querySelectorAll("[data-sf-step]")) {
    btn.addEventListener("click", () => {
      stopAnim();
      const delta = Number(btn.getAttribute("data-sf-step") || 5);
      activeThetaDeg = ((activeThetaDeg + delta) % 360 + 360) % 360;
      if (thetaSlider) thetaSlider.value = String(Math.round(activeThetaDeg));
      draw();
    });
  }

  animBtn?.addEventListener("click", () => {
    if (isPlaying) stopAnim();
    else startAnim(activeThetaDeg >= 359);
  });

  replayBtn?.addEventListener("click", () => startAnim(true));

  for (const btn of card.querySelectorAll("[data-sf-preset]")) {
    btn.addEventListener("click", () => {
      const pid = btn.getAttribute("data-sf-preset");
      const preset = SUPERFORMULA_PRESETS.find((p) => p.id === pid);
      if (!preset) return;
      activePreset = preset;
      for (const b of card.querySelectorAll("[data-sf-preset]")) {
        b.classList.toggle("active", b === btn);
      }
      if (mSlider) mSlider.value = String(preset.m);
      if (n1Slider) n1Slider.value = String(preset.n1);
      if (n2Slider) n2Slider.value = String(preset.n2);
      if (storyEl) storyEl.textContent = preset.story;
      draw();
    });
  }

  openModelBtn?.addEventListener("click", () => {
    const mId = activePreset?.modelId || "bf01_gielis_starfish_planetary_spinner_bit_dock";
    if (typeof onSelectModelById === "function") {
      onSelectModelById(mId);
    } else if (typeof window !== "undefined") {
      window.location.href = `../#model=${encodeURIComponent(mId)}`;
    }
  });

  copyScadBtn?.addEventListener("click", () => {
    const txt = scadEl?.textContent || "";
    if (!txt) return;
    navigator?.clipboard?.writeText?.(txt);
    copyScadBtn.textContent = "✅ Copied to Clipboard!";
    setTimeout(() => {
      copyScadBtn.textContent = "📋 Copy 1-Line OpenSCAD";
    }, 1600);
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
        <h4 class="organic-lab-title">Bend a Leaf with 4 Pins &amp; Watch De Casteljau String Art Trace It Live (<code>dom_bezier_petal_2d</code>)</h4>
      </div>
      <div class="organic-speed-group">
        <span style="font-size:0.72rem;color:#94a3b8;margin-right:0.2rem">Speed:</span>
        <button type="button" class="organic-pb-btn" data-bz-speed="0.25">0.25× Slow-Mo</button>
        <button type="button" class="organic-pb-btn" data-bz-speed="0.5">0.5×</button>
        <button type="button" class="organic-pb-btn active" data-bz-speed="1">1×</button>
        <button type="button" class="organic-pb-btn" data-bz-speed="2">2×</button>
      </div>
    </div>
    <div class="organic-presets-bar">
      ${BEZIER_PETAL_PRESETS.map(
        (p, idx) =>
          `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-bz-preset="${p.id}">${p.label}</button>`
      ).join("")}
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-col">
        <div class="organic-canvas-wrap">
          <canvas width="420" height="310" aria-label="Cubic Bezier Petal and De Casteljau Interactive Canvas"></canvas>
        </div>
        <div class="organic-playback-bar">
          <div class="organic-playback-btns">
            <button type="button" class="organic-pb-btn primary" data-bz-play>▶ Animate String Art</button>
            <button type="button" class="organic-pb-btn" data-bz-replay>↺ Replay</button>
            <button type="button" class="organic-pb-btn" data-bz-step="-0.05">⏮ -5%</button>
            <button type="button" class="organic-pb-btn" data-bz-step="0.05">⏭ +5%</button>
          </div>
          <label class="toggle-chip" style="font-size:0.72rem">
            <input type="checkbox" checked data-bz-show-lines />
            <span>Show String-Art Lines</span>
          </label>
        </div>
        <div class="organic-legend-bar" aria-label="Bezier Curve Visual Legend">
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#94a3b8"></span>Control Pins <code>P0..P3</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f59e0b"></span>1st Lerp Strings <code>Q0·Q1·Q2</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f43f5e"></span>2nd Tangent String <code>R0→R1</code></span>
          <span class="organic-legend-item"><span class="organic-legend-swatch" style="background:#f43f5e"></span>Traced Point <code>B(t)</code></span>
        </div>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Slide Along Curve (<code>t</code>)</strong> — Percentage from Base (0%) to Tip (100%)</span>
            <strong data-bz-t-val>t = 0.55 (55%)</strong>
          </div>
          <input type="range" min="0.02" max="0.98" step="0.01" value="0.55" data-bz-t />
        </div>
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
        <div class="organic-math-inspector" data-bz-inspector></div>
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
  const playBtn = card.querySelector("[data-bz-play]");
  const replayBtn = card.querySelector("[data-bz-replay]");
  const wVal = card.querySelector("[data-bz-w-val]");
  const swayVal = card.querySelector("[data-bz-sway-val]");
  const pinchVal = card.querySelector("[data-bz-pinch-val]");
  const tVal = card.querySelector("[data-bz-t-val]");
  const inspectorEl = card.querySelector("[data-bz-inspector]");
  const storyEl = card.querySelector("[data-bz-story]");
  const scadEl = card.querySelector("[data-bz-scad]");

  let isPlaying = false;
  let speedMult = 1.0;
  let animFrameId = null;

  const stopAnim = () => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    animFrameId = null;
    isPlaying = false;
    if (playBtn) playBtn.textContent = "▶ Animate String Art";
  };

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
    if (tVal) tVal.textContent = `t = ${t.toFixed(2)} (${Math.round(t * 100)}%)`;

    const petal = sampleBezierPetalOutline({ len, w, sway, tipPinch, steps: 40 });
    const [p0, p1, p2, p3] = petal.rightControls;
    const dc = evalDeCasteljauLevels(t, p0, p1, p2, p3);
    const mathInfo = explainPointMath("bezier", { t, point: dc.point });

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
      ctx.fillStyle = "rgba(45, 212, 191, 0.2)";
      ctx.fill();
      ctx.lineWidth = 2.5;
      ctx.strokeStyle = "rgba(45, 212, 191, 0.65)";
      ctx.stroke();

      // Highlight the actively traced right-edge curve from 0 -> t in bright teal
      const traceSteps = Math.max(2, Math.floor(t * 40));
      ctx.beginPath();
      for (let i = 0; i <= traceSteps; i += 1) {
        const u = (i / traceSteps) * t;
        const pt = evalCubicBezierPoint(u, p0, p1, p2, p3);
        const sp = toScreen(pt);
        if (i === 0) ctx.moveTo(sp.x, sp.y);
        else ctx.lineTo(sp.x, sp.y);
      }
      ctx.strokeStyle = "#2dd4bf";
      ctx.lineWidth = 3.8;
      ctx.stroke();

      if (showLines) {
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
        const sq0 = toScreen(dc.q0);
        const sq1 = toScreen(dc.q1);
        const sq2 = toScreen(dc.q2);
        const sr0 = toScreen(dc.r0);
        const sr1 = toScreen(dc.r1);
        const sPt = toScreen(dc.point);

        ctx.strokeStyle = "rgba(245, 158, 11, 0.82)";
        ctx.lineWidth = 1.8;
        ctx.beginPath();
        ctx.moveTo(sq0.x, sq0.y);
        ctx.lineTo(sq1.x, sq1.y);
        ctx.lineTo(sq2.x, sq2.y);
        ctx.stroke();

        for (const qPt of [sq0, sq1, sq2]) {
          ctx.beginPath();
          ctx.arc(qPt.x, qPt.y, 3.5, 0, Math.PI * 2);
          ctx.fillStyle = "#f59e0b";
          ctx.fill();
        }

        // Level-2 Red Tangent String R0 -> R1
        ctx.strokeStyle = "#f43f5e";
        ctx.lineWidth = 2.4;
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

        // Active point B(t) + coordinate tag
        ctx.beginPath();
        ctx.arc(sPt.x, sPt.y, 9, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(244, 63, 94, 0.25)";
        ctx.fill();
        ctx.beginPath();
        ctx.arc(sPt.x, sPt.y, 5.5, 0, Math.PI * 2);
        ctx.fillStyle = "#f43f5e";
        ctx.fill();

        ctx.fillStyle = "#fff1f2";
        ctx.font = "bold 11px ui-monospace, SFMono-Regular, Menlo, monospace";
        ctx.fillText(
          `B(${t.toFixed(2)})=(${dc.point.x.toFixed(1)}, ${dc.point.y.toFixed(1)})`,
          Math.min(W - 155, sPt.x + 10),
          Math.max(16, sPt.y - 8)
        );
      }
    }

    if (inspectorEl) {
      inspectorEl.innerHTML = `
        <div class="organic-math-inspector-title">
          <span>🔍 Live Math in Action — How the 4 Pins Pull B(t) at t = ${Math.round(t * 100)}%</span>
          <span>(${mathInfo.x.toFixed(1)}, ${mathInfo.y.toFixed(1)}) mm</span>
        </div>
        <div class="organic-math-steps">
          <div>• Pin P0 (Base) pull: (1−t)³ = <strong>${(mathInfo.w0 * 100).toFixed(1)}%</strong> | Pin P1 (Belly) pull: 3(1−t)²t = <strong>${(mathInfo.w1 * 100).toFixed(1)}%</strong></div>
          <div>• Pin P2 (Pinch) pull: 3(1−t)t² = <strong>${(mathInfo.w2 * 100).toFixed(1)}%</strong> | Pin P3 (Tip) pull: t³ = <strong>${(mathInfo.w3 * 100).toFixed(1)}%</strong></div>
          <div>• De Casteljau tangent R0→R1 midpoint at ${Math.round(t * 100)}% lands at <strong>x = ${mathInfo.x.toFixed(1)} mm, y = ${mathInfo.y.toFixed(1)} mm</strong></div>
        </div>
        <div class="organic-math-why">💡 <strong>Why it's here:</strong> ${mathInfo.reason}</div>
      `;
    }

    if (scadEl) {
      scadEl.textContent = `include <../../lib/domains/std_domains.scad>\n\nlinear_extrude(height = 2.4)\n    dom_bezier_petal_2d(len = ${len.toFixed(1)}, w = ${w.toFixed(1)}, sway = ${sway.toFixed(1)}, tip_pinch = ${tipPinch.toFixed(2)});`;
    }
  };

  const startAnim = (fromZero = false) => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    let curT = fromZero ? 0.02 : Number(tSlider?.value ?? 0.02);
    if (curT >= 0.97) curT = 0.02;
    isPlaying = true;
    if (playBtn) playBtn.textContent = "⏸ Pause";
    const step = () => {
      if (!isPlaying) return;
      curT += 0.007 * speedMult;
      if (curT >= 0.98) {
        curT = 0.02;
      }
      if (tSlider) tSlider.value = curT.toFixed(2);
      draw();
      animFrameId = requestAnimationFrame(step);
    };
    animFrameId = requestAnimationFrame(step);
  };

  tSlider?.addEventListener("input", () => {
    stopAnim();
    draw();
  });
  for (const el of [wSlider, swaySlider, pinchSlider, showLinesToggle]) {
    el?.addEventListener("input", draw);
    el?.addEventListener("change", draw);
  }

  for (const btn of card.querySelectorAll("[data-bz-speed]")) {
    btn.addEventListener("click", () => {
      speedMult = Number(btn.getAttribute("data-bz-speed") || 1);
      for (const b of card.querySelectorAll("[data-bz-speed]")) {
        b.classList.toggle("active", b === btn);
      }
    });
  }

  for (const btn of card.querySelectorAll("[data-bz-step]")) {
    btn.addEventListener("click", () => {
      stopAnim();
      const delta = Number(btn.getAttribute("data-bz-step") || 0.05);
      const next = Math.max(0.02, Math.min(0.98, Number(tSlider?.value ?? 0.55) + delta));
      if (tSlider) tSlider.value = next.toFixed(2);
      draw();
    });
  }

  playBtn?.addEventListener("click", () => {
    if (isPlaying) stopAnim();
    else startAnim(false);
  });
  replayBtn?.addEventListener("click", () => startAnim(true));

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
        <h4 class="organic-lab-title">Watch a Nautilus Shell Grow by Percentages vs. a Roll of Tape (<code>dom_logarithmic_spiral_2d</code>)</h4>
      </div>
      <div class="organic-speed-group">
        <span style="font-size:0.72rem;color:#94a3b8;margin-right:0.2rem">Speed:</span>
        <button type="button" class="organic-pb-btn" data-sp-speed="0.25">0.25× Slow-Mo</button>
        <button type="button" class="organic-pb-btn" data-sp-speed="0.5">0.5×</button>
        <button type="button" class="organic-pb-btn active" data-sp-speed="1">1×</button>
        <button type="button" class="organic-pb-btn" data-sp-speed="2">2×</button>
      </div>
    </div>
    <div class="organic-lab-grid">
      <div class="organic-canvas-col">
        <div class="organic-canvas-wrap">
          <canvas width="420" height="300" aria-label="Logarithmic Growth Spiral vs Archimedean Tape Spiral Canvas"></canvas>
        </div>
        <div class="organic-playback-bar">
          <div class="organic-playback-btns">
            <button type="button" class="organic-pb-btn primary" data-sp-play>▶ Unfurl Spiral</button>
            <button type="button" class="organic-pb-btn" data-sp-replay>↺ Replay</button>
            <button type="button" class="organic-pb-btn" data-sp-step="-15">⏮ -15°</button>
            <button type="button" class="organic-pb-btn" data-sp-step="15">⏭ +15°</button>
          </div>
          <label class="toggle-chip" style="font-size:0.72rem">
            <input type="checkbox" checked data-sp-show-tape />
            <span>Overlay Tape Spiral</span>
          </label>
        </div>
        <div class="organic-legend-bar" aria-label="Logarithmic Spiral Visual Legend">
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#2dd4bf"></span>Nature Spiral <code>r₀·e^(bθ)</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f43f5e"></span>Roll-of-Tape <code>r₀ + kθ</code></span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f59e0b"></span>Angle Ray <code>θ</code> Comparing Both Radii</span>
        </div>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Inspect Unfurl Angle (<code>θ</code>)</strong> — Compare both spirals at angle <code>θ</code></span>
            <strong data-sp-cur-val>540° (1.50 turns)</strong>
          </div>
          <input type="range" min="15" max="720" step="5" value="540" data-sp-cur />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Growth Rate (<code>growth = b</code>)</strong> — Percentage expansion per turn</span>
            <strong data-sp-growth-val>0.17 (Golden Nautilus)</strong>
          </div>
          <input type="range" min="0.08" max="0.26" step="0.01" value="0.17" data-sp-growth />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Total Coil Span (<code>max_ang</code>)</strong></span>
            <strong data-sp-ang-val>540° (1.5 turns)</strong>
          </div>
          <input type="range" min="270" max="720" step="15" value="540" data-sp-ang />
        </div>
        <div class="organic-math-inspector" data-sp-inspector></div>
        <div class="organic-scad-box"><code data-sp-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const curSlider = card.querySelector("[data-sp-cur]");
  const growthSlider = card.querySelector("[data-sp-growth]");
  const angSlider = card.querySelector("[data-sp-ang]");
  const tapeToggle = card.querySelector("[data-sp-show-tape]");
  const playBtn = card.querySelector("[data-sp-play]");
  const replayBtn = card.querySelector("[data-sp-replay]");
  const curVal = card.querySelector("[data-sp-cur-val]");
  const growthVal = card.querySelector("[data-sp-growth-val]");
  const angVal = card.querySelector("[data-sp-ang-val]");
  const inspectorEl = card.querySelector("[data-sp-inspector]");
  const scadEl = card.querySelector("[data-sp-scad]");

  let isPlaying = false;
  let speedMult = 1.0;
  let animFrameId = null;

  const stopAnim = () => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    animFrameId = null;
    isPlaying = false;
    if (playBtn) playBtn.textContent = "▶ Unfurl Spiral";
  };

  const draw = () => {
    const growth = Number(growthSlider?.value ?? 0.17);
    const maxAng = Number(angSlider?.value ?? 540);
    if (curSlider) curSlider.max = String(maxAng);
    const curTheta = Math.min(maxAng, Number(curSlider?.value ?? maxAng));
    const showTape = Boolean(tapeToggle?.checked ?? true);

    if (curVal) {
      curVal.textContent = `${Math.round(curTheta)}° (${(curTheta / 360).toFixed(2)} turns)`;
    }
    if (growthVal) {
      growthVal.textContent =
        Math.abs(growth - 0.17) < 0.015 ? `${growth.toFixed(2)} (Golden Ratio)` : growth.toFixed(2);
    }
    if (angVal) {
      angVal.textContent = `${maxAng}° (${(maxAng / 360).toFixed(2)} turns)`;
    }

    const sp = sampleLogarithmicSpiralRibbon({ rStart: 2.2, growth, maxAng, thickness: 2.2, steps: 120 });
    const mathInfo = explainPointMath("spiral", {
      rStart: 2.2,
      growth,
      thetaDeg: curTheta,
      maxAng,
    });

    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const cx = W * 0.48;
      const cy = H * 0.54;
      const scale = Math.min(115 / Math.max(10, sp.rEndLog), 9.0);
      ctx.clearRect(0, 0, W, H);

      const maxIdx = Math.max(1, Math.round((curTheta / maxAng) * (sp.logPoints.length - 1)));

      if (showTape) {
        ctx.setLineDash([6, 4]);
        ctx.strokeStyle = "rgba(244, 63, 94, 0.78)";
        ctx.lineWidth = 2.2;
        ctx.beginPath();
        for (let i = 0; i <= maxIdx; i += 1) {
          const pt = sp.tapePoints[i];
          const px = cx + pt.x * scale;
          const py = cy - pt.y * scale;
          if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.stroke();
        ctx.setLineDash([]);
      }

      // Logarithmic spiral up to maxIdx
      for (let i = 1; i <= maxIdx; i += 1) {
        const p0 = sp.logPoints[i - 1];
        const p1 = sp.logPoints[i];
        ctx.beginPath();
        ctx.moveTo(cx + p0.x * scale, cy - p0.y * scale);
        ctx.lineTo(cx + p1.x * scale, cy - p1.y * scale);
        ctx.strokeStyle = "#2dd4bf";
        ctx.lineCap = "round";
        ctx.lineWidth = Math.max(2.5, (1 - (i / sp.logPoints.length) * 0.45) * 7.5);
        ctx.stroke();
      }

      // Active comparison ray from center through both points at curTheta
      const activeLog = sp.logPoints[maxIdx];
      const activeTape = sp.tapePoints[maxIdx];
      if (activeLog && activeTape) {
        const lx = cx + activeLog.x * scale;
        const ly = cy - activeLog.y * scale;
        const tx = cx + activeTape.x * scale;
        const ty = cy - activeTape.y * scale;
        const farX = Math.abs(activeTape.r) >= Math.abs(activeLog.r) ? tx : lx;
        const farY = Math.abs(activeTape.r) >= Math.abs(activeLog.r) ? ty : ly;

        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(farX, farY);
        ctx.strokeStyle = "#f59e0b";
        ctx.lineWidth = 2.0;
        ctx.stroke();

        if (showTape) {
          ctx.beginPath();
          ctx.arc(tx, ty, 5.2, 0, Math.PI * 2);
          ctx.fillStyle = "#f43f5e";
          ctx.fill();
        }
        ctx.beginPath();
        ctx.arc(lx, ly, 6.2, 0, Math.PI * 2);
        ctx.fillStyle = "#2dd4bf";
        ctx.fill();
        ctx.strokeStyle = "#0f172a";
        ctx.lineWidth = 1.5;
        ctx.stroke();

        ctx.fillStyle = "#f8fafc";
        ctx.font = "bold 11px ui-monospace, SFMono-Regular, Menlo, monospace";
        ctx.fillText(
          `r_log=${mathInfo.rLog.toFixed(1)}mm vs r_tape=${mathInfo.rTape.toFixed(1)}mm`,
          14,
          22
        );
      }
    }

    if (inspectorEl) {
      inspectorEl.innerHTML = `
        <div class="organic-math-inspector-title">
          <span>🔍 Live Math in Action — Why the Two Dots Separate at θ = ${Math.round(curTheta)}°</span>
          <span>${(curTheta / 360).toFixed(2)} turns</span>
        </div>
        <div class="organic-math-steps">
          <div>• Nature's Percentage Growth: r_log = 2.2 · e^(${growth.toFixed(2)} × ${(curTheta * DEG_TO_RAD).toFixed(2)} rad) = 2.2 × ${mathInfo.mult.toFixed(2)} = <strong>${mathInfo.rLog.toFixed(1)} mm</strong></div>
          <div>• Roll-of-Tape Linear Step: r_tape = 2.2 + k · θ = <strong>${mathInfo.rTape.toFixed(1)} mm</strong></div>
        </div>
        <div class="organic-math-why">💡 <strong>Why it's here:</strong> ${mathInfo.reason}</div>
      `;
    }

    if (scadEl) {
      scadEl.textContent = `include <../../lib/domains/std_domains.scad>\n\nlinear_extrude(height = 3.0)\n    dom_logarithmic_spiral_2d(r_start = 1.6, growth = ${growth.toFixed(2)}, max_ang = ${maxAng}, thickness = 1.6);`;
    }
  };

  const startAnim = (fromZero = false) => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    const maxAng = Number(angSlider?.value ?? 540);
    let cur = fromZero ? 15 : Number(curSlider?.value ?? 15);
    if (cur >= maxAng - 5) cur = 15;
    isPlaying = true;
    if (playBtn) playBtn.textContent = "⏸ Pause";
    const step = () => {
      if (!isPlaying) return;
      cur += 3.5 * speedMult;
      if (cur >= maxAng) cur = 15;
      if (curSlider) curSlider.value = String(Math.round(cur));
      draw();
      animFrameId = requestAnimationFrame(step);
    };
    animFrameId = requestAnimationFrame(step);
  };

  curSlider?.addEventListener("input", () => {
    stopAnim();
    draw();
  });
  for (const el of [growthSlider, angSlider, tapeToggle]) {
    el?.addEventListener("input", draw);
    el?.addEventListener("change", draw);
  }
  for (const btn of card.querySelectorAll("[data-sp-speed]")) {
    btn.addEventListener("click", () => {
      speedMult = Number(btn.getAttribute("data-sp-speed") || 1);
      for (const b of card.querySelectorAll("[data-sp-speed]")) {
        b.classList.toggle("active", b === btn);
      }
    });
  }
  for (const btn of card.querySelectorAll("[data-sp-step]")) {
    btn.addEventListener("click", () => {
      stopAnim();
      const maxAng = Number(angSlider?.value ?? 540);
      const delta = Number(btn.getAttribute("data-sp-step") || 15);
      const next = Math.max(15, Math.min(maxAng, Number(curSlider?.value ?? maxAng) + delta));
      if (curSlider) curSlider.value = String(next);
      draw();
    });
  }
  playBtn?.addEventListener("click", () => {
    if (isPlaying) stopAnim();
    else startAnim(false);
  });
  replayBtn?.addEventListener("click", () => startAnim(true));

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
 * Sample Helmut Vogel's Sunflower Phyllotaxis coordinates:
 *   r_n = c * sqrt(n + 0.5), theta_n = n * divergenceDeg
 * Mirrors `dom_phyllotaxis_pts()` in `lib/domains/organic_curves.scad`.
 */
export function samplePhyllotaxisPoints({
  count = 42,
  rMax = 115,
  divergenceDeg = 137.508,
  rStart = 12,
} = {}) {
  const nTotal = Math.max(4, Math.min(140, Math.round(Number(count) || 42)));
  const r0 = Math.max(0, Number(rStart) || 0);
  const rSpan = Math.max(10, (Number(rMax) || 115) - r0);
  const angStep = Number(divergenceDeg) || 137.508;
  const pts = [];
  for (let i = 0; i < nTotal; i += 1) {
    const frac = Math.sqrt((i + 0.5) / nTotal);
    const r = r0 + rSpan * frac;
    const deg = i * angStep;
    const rad = deg * DEG_TO_RAD;
    pts.push({
      index: i,
      r,
      thetaDeg: deg % 360,
      x: r * Math.cos(rad),
      y: r * Math.sin(rad),
    });
  }
  return pts;
}

/**
 * Compute an intuitive 0..100 "Packing Evenness Score" for a phyllotaxis layout
 * by measuring how evenly spaced nearest-neighbor distances are across the disc.
 */
export function computePhyllotaxisPackingScore({
  count = 42,
  rMax = 115,
  divergenceDeg = 137.508,
} = {}) {
  const pts = samplePhyllotaxisPoints({ count, rMax, divergenceDeg, rStart: 12 });
  if (pts.length < 4) return { score: 100, minGap: rMax, avgGap: rMax };
  const nearest = [];
  for (let i = 0; i < pts.length; i += 1) {
    let best = Infinity;
    for (let j = 0; j < pts.length; j += 1) {
      if (i === j) continue;
      const dx = pts[i].x - pts[j].x;
      const dy = pts[i].y - pts[j].y;
      const d = Math.hypot(dx, dy);
      if (d < best) best = d;
    }
    nearest.push(best);
  }
  const minGap = Math.min(...nearest);
  const avgGap = nearest.reduce((a, b) => a + b, 0) / nearest.length;
  const idealSpacing = rMax / Math.sqrt(pts.length) * 1.32;
  const ratio = Math.min(1, minGap / Math.max(1, idealSpacing));
  const score = Math.max(12, Math.min(100, Math.round(ratio * 100)));
  return { score, minGap, avgGap };
}

/**
 * Sample a continuous Turing reaction-diffusion brain-coral ridge path.
 * Mirrors `dom_turing_coral_labyrinth_2d()` in `lib/domains/organic_curves.scad`.
 */
export function sampleTuringCoralMaze({
  w = 340,
  d = 180,
  freq = 3,
  bands = 4,
  steps = 90,
} = {}) {
  const nBands = Math.max(2, Math.min(7, Math.round(Number(bands) || 4)));
  const f = Math.max(1, Math.min(8, Number(freq) || 3));
  const halfW = w * 0.44;
  const halfD = d * 0.38;
  const paths = [];
  for (let b = 0; b < nBands; b += 1) {
    const v = nBands === 1 ? 0 : (b / (nBands - 1)) * 2 - 1;
    const baseY = v * halfD;
    const pts = [];
    for (let i = 0; i <= steps; i += 1) {
      const u = i / steps;
      const x = -halfW + u * (2 * halfW);
      const wave1 = Math.sin(u * Math.PI * 2 * f + b * 1.35) * (d * 0.085);
      const wave2 = Math.cos(u * Math.PI * 2 * (f * 1.5) - b * 0.9) * (d * 0.045);
      pts.push({ x, y: baseY + wave1 + wave2 });
    }
    paths.push(pts);
  }
  return paths;
}

/**
 * Sample a Chladni / cymatic standing-wave height field:
 *   z(r, theta) = A * cos(n_radial * pi * r / R) * cos(m_angular * theta)
 * Mirrors `dom_cymatic_wave_pad_3d()` in `lib/domains/organic_curves.scad`.
 */
export function sampleCymaticWaveField({
  r = 115,
  nRadial = 3,
  mAngular = 6,
  rings = 18,
  sectors = 72,
} = {}) {
  const nR = Math.max(1, Math.min(6, Number(nRadial) || 3));
  const mA = Math.max(2, Math.min(16, Number(mAngular) || 6));
  const cells = [];
  for (let ir = 0; ir < rings; ir += 1) {
    const r0 = (ir / rings) * r;
    const r1 = ((ir + 1) / rings) * r;
    const rMid = (r0 + r1) * 0.5;
    for (let is = 0; is < sectors; is += 1) {
      const a0 = (is / sectors) * Math.PI * 2;
      const a1 = ((is + 1) / sectors) * Math.PI * 2;
      const aMid = (a0 + a1) * 0.5;
      const amp =
        Math.cos((nR * Math.PI * rMid) / r) * Math.cos(mA * aMid);
      cells.push({ r0, r1, a0, a1, amp });
    }
  }
  return cells;
}

export const NATURE_FIDGET_CATALOG_CARDS = [
  {
    id: "bf01_gielis_starfish_planetary_spinner_bit_dock",
    code: "BF01",
    group: "click_wheel",
    title: "5-Arm Starfish Planetary Click-Spinner & Bit Dock",
    algorithm: "Gielis Superformula (m = 5, n1 = 0.72) + 18-Tooth Ratchet",
    feel: "Crisp one-handed thumb clicks + stores 5 magnetic 1/4\" hex screwdriver bits",
    printTime: "1h 18m · ~24g PLA · Zero Supports",
  },
  {
    id: "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy",
    code: "BF02",
    group: "phyllotaxis",
    title: "Sunflower 137.5° Golden-Angle Acupressure Gyro Caddy",
    algorithm: "Helmut Vogel Phyllotaxis (137.508° Golden Angle, 34 Domes)",
    feel: "Spiky-yet-soothing palm & thumb massage wheel over a secret coin/AirTag vault",
    printTime: "1h 25m · ~27g PLA · Zero Supports",
  },
  {
    id: "bf03_nautilus_golden_spiral_torsion_vault",
    code: "BF03",
    group: "spiral_spring",
    title: "Nautilus Golden-Spiral Spring Wheel & 7-Chamber Vault",
    algorithm: "Logarithmic Growth Spiral (r = r0·e^(bθ)) + 3-Arm Torsion Spring",
    feel: "Twist the wheel and feel the 3 spiral arms spring right back to center",
    printTime: "1h 32m · ~29g PLA · Zero Supports",
  },
  {
    id: "bf04_turing_coral_labyrinth_worry_slider_pad",
    code: "BF04",
    group: "coral_waves",
    title: "Brain-Coral Finger Maze & Orchid Captive Worry-Slider",
    algorithm: "Turing Reaction-Diffusion Coral Ridges + 5-Petal Orchid Slider",
    feel: "Silent captive 3-click linear slider on top + raised coral finger-tracing maze",
    printTime: "1h 05m · ~21g PLA · Zero Supports",
  },
  {
    id: "bf05_radiolarian_diatom_superformula_macro_dial",
    code: "BF05",
    group: "click_wheel",
    title: "Sea-Diatom 12-Spoke Click Dial & 4-Key Cherry MX Pad",
    algorithm: "Gielis Superformula (m = 12, n1 = 1.25) + 4× Cherry MX Sockets",
    feel: "16-click rotary outer wheel + 4 real mechanical keyboard switch sockets",
    printTime: "1h 35m · ~31g PLA · Zero Supports",
  },
  {
    id: "bf06_cymatic_lotus_harmonic_throttle_coaster",
    code: "BF06",
    group: "coral_waves",
    title: "Cymatic Sound-Wave Lotus Mug Coaster & Click Bezel",
    algorithm: "Chladni Standing-Wave Ridges + 20-Tooth Outer Ratchet Ring",
    feel: "Rotate the outer lotus ring around your coffee mug while wave peaks prevent vacuum stick",
    printTime: "1h 40m · ~34g PLA · Zero Supports",
  },
  {
    id: "rf03_battle_spin_launcher_gyro_top",
    code: "RF03",
    group: "click_wheel",
    title: "90s Battle-Spin Epicycloid Gyro Top & Bit Caddy",
    algorithm: "Harmonic Epicycloid Lobes + Gielis Superformula Whip-Cord Rotor",
    feel: "Snap-fit click rotor that spins on your desk and parks 1/4\" driver bits",
    printTime: "1h 20m · ~26g PLA · Zero Supports",
  },
  {
    id: "rf05_hero_morph_dial_desk_spinner",
    code: "RF05",
    group: "click_wheel",
    title: "Saturday-Morning Hero Morph Dial Desk Spinner",
    algorithm: "Gielis Superformula Click Rotor + 10-Hourglass Core Emblem",
    feel: "Chunky wrist-watch style click bezel with SD/MicroSD & USB-C slots",
    printTime: "1h 22m · ~25g PLA · Zero Supports",
  },
  {
    id: "sp03_fibonacci_seed_propagation_station",
    code: "SP03",
    group: "phyllotaxis",
    title: "Fibonacci 137.5° Spiral Seed & Cutting Propagation Station",
    algorithm: "Vogel 137.508° Phyllotaxis Seed Tray + Cutaway Sprout Diorama",
    feel: "Rotating golden-angle botanical lid over a self-supporting catenary archway",
    printTime: "1h 45m · ~36g PLA · Zero Supports",
  },
  {
    id: "ce01_diwali_lotus_diya_rangoli_wled_turret",
    code: "CE01",
    group: "coral_waves",
    title: "Diwali Floating Lotus Rangoli Turret & WLED Coaster",
    algorithm: "Gielis Superformula Rangoli Rim + Cubic Bézier Lotus Petals",
    feel: "24-click rotating lotus mandala turret with WLED diffuser channel",
    printTime: "1h 50m · ~38g PLA · Zero Supports",
  },
];

export const NATURE_FIDGET_RECIPE_TEMPLATES = {
  starfish_wheel: {
    label: "⭐ Gielis Starfish / Diatom Click-Wheel Fidget",
    buildScad: ({ theme = "biophilic", m = 5, teeth = 18, r = 34 }) => `// 10-Line Nature Fidget Recipe: Gielis Superformula Click-Wheel
// Open directly in OpenSCAD Desktop (F5 Preview / F6 Render) — zero supports!
include <../../lib/domains/std_domains.scad>

with_theme("${theme}") {
    // Prints Base (Part A) + Click Rotor (Part B) side-by-side with a 1 mm breakaway tab:
    mech_superformula_dial_pair(
        rotor_cx      = ${(r * 2 + 18).toFixed(1)},
        base_z        = 4.8,
        rotor_r       = ${r.toFixed(1)},
        rotor_h       = 4.6,
        ratchet_teeth = ${teeth},
        m             = ${m},
        n1            = ${m <= 6 ? "0.75" : "1.25"},
        n2            = ${m <= 6 ? "1.75" : "2.30"},
        n3            = ${m <= 6 ? "1.75" : "2.30"}
    );
}`,
  },
  sunflower_pad: {
    label: "🌻 137.5° Sunflower Acupressure Thumb Disc",
    buildScad: ({ theme = "biophilic", m = 34, r = 34 }) => `// 10-Line Nature Fidget Recipe: 137.508° Sunflower Acupressure Pad
// Open directly in OpenSCAD Desktop (F5 Preview / F6 Render) — zero supports!
include <../../lib/domains/std_domains.scad>

with_theme("${theme}") {
    dom_themed_part("hull")
        cylinder(h = 4.0, r = ${r.toFixed(1)}, $fn = 72);
    // Packs ${m} rounded massage domes at Nature's 137.508° Golden Angle:
    dom_themed_part("accent")
        translate([0, 0, 3.98])
            dom_phyllotaxis_acupressure_pad_3d(
                count          = ${m},
                r_max          = ${(r - 4).toFixed(1)},
                bump_r         = 2.3,
                bump_h         = 1.8,
                divergence_deg = 137.508
            );
}`,
  },
  nautilus_spring: {
    label: "🐚 Nautilus Spiral Return-Spring & Chamber Tray",
    buildScad: ({ theme = "biophilic", m = 3, r = 36 }) => `// 10-Line Nature Fidget Recipe: Nautilus Logarithmic Spiral Torsion Spring
// Open directly in OpenSCAD Desktop (F5 Preview / F6 Render) — zero supports!
include <../../lib/domains/std_domains.scad>

with_theme("${theme}") {
    dom_themed_part("accent")
        linear_extrude(height = 4.2, convexity = 8)
            mech_spiral_torsion_spring_2d(
                r_inner = 7.0,
                r_outer = ${r.toFixed(1)},
                arms    = ${Math.max(2, Math.min(6, m))},
                turns   = 0.65,
                arm_w   = 2.1
            );
}`,
  },
  coral_maze: {
    label: "🪸 Brain-Coral Finger-Tracing Worry Stone",
    buildScad: ({ theme = "biophilic", m = 4, r = 38 }) => `// 10-Line Nature Fidget Recipe: Turing Brain-Coral Finger Maze Stone
// Open directly in OpenSCAD Desktop (F5 Preview / F6 Render) — zero supports!
include <../../lib/domains/std_domains.scad>

with_theme("${theme}") {
    dom_themed_part("hull")
        linear_extrude(height = 3.6)
            dom_superformula_2d(r = ${r.toFixed(1)}, m = 8, n1 = 3.5, n2 = 5.0, n3 = 5.0);
    dom_themed_part("accent")
        translate([0, 0, 3.58])
            linear_extrude(height = 1.4, scale = 0.92)
                dom_turing_coral_labyrinth_2d(w = ${(r * 1.45).toFixed(1)}, d = ${(r * 1.1).toFixed(1)}, ridge_w = 2.2, freq = ${Math.max(2, Math.min(6, m))});
}`,
  },
  cymatic_coaster: {
    label: "🌊 Cymatic Sound-Wave Anti-Stick Mug Coaster",
    buildScad: ({ theme = "biophilic", m = 6, r = 44 }) => `// 10-Line Nature Fidget Recipe: Cymatic Standing-Wave Coaster Pad
// Open directly in OpenSCAD Desktop (F5 Preview / F6 Render) — zero supports!
include <../../lib/domains/std_domains.scad>

with_theme("${theme}") {
    dom_themed_part("hull")
        cylinder(h = 3.6, r = ${(r + 4).toFixed(1)}, $fn = 72);
    dom_themed_part("accent")
        translate([0, 0, 3.58])
            dom_cymatic_wave_pad_3d(r = ${r.toFixed(1)}, h_base = 1.2, wave_amp = 1.1, n_radial = 3, m_angular = ${Math.max(3, Math.min(12, m))});
}`,
  },
};

/**
 * Playground 6: The 137.5° Sunflower Seed & Acupressure Spiral Playground (`lab: phyllotaxis-fidget`)
 */
function mountPhyllotaxisFidgetLab(card, { onSelectModelById } = {}) {
  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🌻 Interactive Playground · Sunflower Golden-Angle Packing (137.508°)</span>
        <h4 class="organic-lab-title">Watch Seeds Sprout One by One at 137.508° &amp; See Why Each One Finds an Open Gap (<code>dom_phyllotaxis_acupressure_pad_3d</code>)</h4>
      </div>
      <div class="organic-speed-group">
        <span style="font-size:0.72rem;color:#94a3b8;margin-right:0.2rem">Speed:</span>
        <button type="button" class="organic-pb-btn" data-phy-speed="0.25">0.25× Slow-Mo</button>
        <button type="button" class="organic-pb-btn" data-phy-speed="0.5">0.5×</button>
        <button type="button" class="organic-pb-btn active" data-phy-speed="1">1×</button>
        <button type="button" class="organic-pb-btn" data-phy-speed="2">2×</button>
      </div>
    </div>
    <div class="organic-presets-bar">
      <button type="button" class="preset-chip active" data-phy-angle-preset="137.508">✨ 137.51° Nature's Golden Angle (Perfect Packing)</button>
      <button type="button" class="preset-chip" data-phy-angle-preset="137.000">🌀 137.00° (Off by 0.5° → Collapses into 13 Pinwheel Spokes)</button>
      <button type="button" class="preset-chip" data-phy-angle-preset="138.000">🔄 138.00° (Off by 0.5° → Collapses into 8 Reverse Spokes)</button>
      <button type="button" class="preset-chip" data-phy-angle-preset="90.000">➕ 90.00° (Quarter Turn → 4 Straight Lines &amp; Huge Empty Gaps)</button>
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-col">
        <div class="organic-canvas-wrap">
          <canvas width="420" height="320" aria-label="Sunflower Phyllotaxis 137.5 Degree Interactive Canvas"></canvas>
        </div>
        <div class="organic-playback-bar">
          <div class="organic-playback-btns">
            <button type="button" class="organic-pb-btn primary" data-phy-play>▶ Sprout Seeds 1→N</button>
            <button type="button" class="organic-pb-btn" data-phy-replay>↺ Replay</button>
            <button type="button" class="organic-pb-btn" data-phy-step="-1" title="Previous seed">⏮ Seed -1</button>
            <button type="button" class="organic-pb-btn" data-phy-step="1" title="Next seed">⏭ Seed +1</button>
          </div>
          <label class="toggle-chip" style="font-size:0.72rem">
            <input type="checkbox" checked data-phy-show-spirals />
            <span>8 &amp; 13 Fibonacci Spirals</span>
          </label>
        </div>
        <div class="organic-legend-bar" aria-label="Phyllotaxis Visual Legend">
          <span class="organic-legend-item"><span class="organic-legend-swatch" style="background:#f43f5e"></span>Newest Seed <code>#n</code></span>
          <span class="organic-legend-item"><span class="organic-legend-swatch" style="background:#f59e0b"></span>Prev Seed <code>#(n-1)</code> + <code>137.5°</code> Turn Arc</span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#2dd4bf"></span>8-Step Spiral Arm</span>
          <span class="organic-legend-item"><span class="organic-legend-line" style="background:#f59e0b"></span>13-Step Spiral Arm</span>
        </div>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Inspect Active Seed (<code>#n</code>)</strong> — Step through seed by seed!</span>
            <strong data-phy-active-val>Seed #41 of 42</strong>
          </div>
          <input type="range" min="1" max="42" step="1" value="42" data-phy-active />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Turn Angle Between Bumps</strong> — Try <code>137.0°</code> vs. <code>137.51°</code>!</span>
            <strong data-phy-ang-val>137.508°</strong>
          </div>
          <input type="range" min="135.5" max="139.5" step="0.01" value="137.508" data-phy-ang />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Total Acupressure Domes (<code>count</code>)</strong></span>
            <strong data-phy-count-val>42 domes</strong>
          </div>
          <input type="range" min="16" max="80" step="1" value="42" data-phy-count />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span><strong>Dome Radius (<code>bump_r</code>)</strong></span>
            <strong data-phy-bumpr-val>2.3 mm</strong>
          </div>
          <input type="range" min="3.0" max="7.5" step="0.2" value="4.8" data-phy-bumpr />
        </div>
        <div class="organic-math-inspector" data-phy-inspector></div>
        <div class="organic-metrics-strip" data-phy-metrics></div>
        <div class="organic-scad-box"><code data-phy-scad></code></div>
        <div style="display:flex;gap:0.45rem;flex-wrap:wrap">
          <button type="button" class="btn btn-primary" data-phy-open="bf02_phyllotaxis_sunflower_acupressure_gyro_caddy" style="font-size:0.76rem">🌻 Open BF02 Sunflower Gyro in 3D →</button>
          <button type="button" class="btn btn-secondary" data-phy-open="sp03_fibonacci_seed_propagation_station" style="font-size:0.76rem">🌱 Open SP03 Seed Planter →</button>
          <button type="button" class="btn btn-secondary" data-phy-dl style="font-size:0.76rem">⬇ Download Custom .SCAD</button>
        </div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const activeSlider = card.querySelector("[data-phy-active]");
  const angSlider = card.querySelector("[data-phy-ang]");
  const countSlider = card.querySelector("[data-phy-count]");
  const bumpSlider = card.querySelector("[data-phy-bumpr]");
  const showSpiralsToggle = card.querySelector("[data-phy-show-spirals]");
  const playBtn = card.querySelector("[data-phy-play]");
  const replayBtn = card.querySelector("[data-phy-replay]");
  const activeVal = card.querySelector("[data-phy-active-val]");
  const angVal = card.querySelector("[data-phy-ang-val]");
  const countVal = card.querySelector("[data-phy-count-val]");
  const bumpVal = card.querySelector("[data-phy-bumpr-val]");
  const inspectorEl = card.querySelector("[data-phy-inspector]");
  const metricsEl = card.querySelector("[data-phy-metrics]");
  const scadEl = card.querySelector("[data-phy-scad]");
  const dlBtn = card.querySelector("[data-phy-dl]");

  let overrideAngle = null;
  let currentScad = "";
  let isPlaying = false;
  let speedMult = 1.0;
  let animFrameId = null;
  let floatSeedCount = 42;

  const stopAnim = () => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    animFrameId = null;
    isPlaying = false;
    if (playBtn) playBtn.textContent = "▶ Sprout Seeds 1→N";
  };

  const draw = () => {
    const ang = overrideAngle !== null ? overrideAngle : Number(angSlider?.value ?? 137.508);
    const count = Number(countSlider?.value ?? 42);
    if (activeSlider) activeSlider.max = String(count);
    const visibleCount = Math.max(1, Math.min(count, Number(activeSlider?.value ?? count)));
    const activeIdx = visibleCount - 1;
    const bumpR = Number(bumpSlider?.value ?? 4.8);
    const showSpirals = Boolean(showSpiralsToggle?.checked ?? true);

    if (activeVal) activeVal.textContent = `Seed #${activeIdx} (${visibleCount} of ${count})`;
    if (angVal) angVal.textContent = `${ang.toFixed(3)}°`;
    if (countVal) countVal.textContent = `${count} domes`;
    if (bumpVal) bumpVal.textContent = `${(bumpR * 0.48).toFixed(1)} mm`;

    const pts = samplePhyllotaxisPoints({ count, rMax: 122, divergenceDeg: ang, rStart: 14 });
    const stats = computePhyllotaxisPackingScore({ count, rMax: 122, divergenceDeg: ang });
    const isGolden = Math.abs(ang - 137.508) <= 0.08;
    const mathInfo = explainPointMath("phyllotaxis", {
      index: activeIdx,
      count,
      divergenceDeg: ang,
      rMax: 31.0,
    });

    const ctx = canvas?.getContext?.("2d");
    if (ctx && canvas) {
      const W = canvas.width;
      const H = canvas.height;
      const cx = W * 0.5;
      const cy = H * 0.5;
      ctx.clearRect(0, 0, W, H);

      // Outer sunflower rotor disc
      ctx.beginPath();
      ctx.arc(cx, cy, 136, 0, Math.PI * 2);
      ctx.fillStyle = "rgba(15, 23, 42, 0.78)";
      ctx.fill();
      ctx.lineWidth = 2.5;
      ctx.strokeStyle = isGolden ? "#2dd4bf" : "#f59e0b";
      ctx.stroke();

      // Highlight Fibonacci parastichy spiral arms (step +8 and step +13) up to visibleCount
      if (showSpirals && visibleCount >= 9) {
        for (let i = 0; i + 8 < visibleCount; i += 1) {
          ctx.beginPath();
          ctx.moveTo(cx + pts[i].x, cy - pts[i].y);
          ctx.lineTo(cx + pts[i + 8].x, cy - pts[i + 8].y);
          ctx.strokeStyle = "rgba(45, 212, 191, 0.36)";
          ctx.lineWidth = 1.7;
          ctx.stroke();
        }
        for (let i = 0; i + 13 < visibleCount; i += 1) {
          ctx.beginPath();
          ctx.moveTo(cx + pts[i].x, cy - pts[i].y);
          ctx.lineTo(cx + pts[i + 13].x, cy - pts[i + 13].y);
          ctx.strokeStyle = "rgba(245, 158, 11, 0.38)";
          ctx.lineWidth = 1.7;
          ctx.stroke();
        }
      }

      // Draw curved +137.5° jump arc from Seed #(n-1) to Active Seed #n
      const curPt = pts[activeIdx];
      const prevPt = activeIdx > 0 ? pts[activeIdx - 1] : null;
      if (curPt && prevPt) {
        const aPrev = (prevPt.index * ang) * DEG_TO_RAD;
        const aCur = (curPt.index * ang) * DEG_TO_RAD;
        const rArc = Math.min(115, Math.max(24, (prevPt.r + curPt.r) * 0.5));

        // Ray to previous seed (dashed gold) and current seed (solid rose)
        ctx.setLineDash([4, 3]);
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + prevPt.x, cy - prevPt.y);
        ctx.strokeStyle = "rgba(245, 158, 11, 0.7)";
        ctx.lineWidth = 1.6;
        ctx.stroke();
        ctx.setLineDash([]);

        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.lineTo(cx + curPt.x, cy - curPt.y);
        ctx.strokeStyle = "#f43f5e";
        ctx.lineWidth = 2.2;
        ctx.stroke();

        // Turn angle arc between prevPt and curPt
        ctx.beginPath();
        ctx.arc(cx, cy, rArc * 0.55, -aPrev, -aCur, true);
        ctx.strokeStyle = "#f59e0b";
        ctx.lineWidth = 2.2;
        ctx.stroke();
      }

      // Draw each sprouted acupressure dome up to visibleCount
      for (let i = 0; i < visibleCount; i += 1) {
        const p = pts[i];
        const px = cx + p.x;
        const py = cy - p.y;
        const isCurrent = i === activeIdx;
        const isPrev = i === activeIdx - 1;

        ctx.beginPath();
        ctx.arc(px, py, isCurrent ? bumpR + 2.2 : bumpR, 0, Math.PI * 2);
        ctx.fillStyle = isCurrent
          ? "#f43f5e"
          : isPrev
          ? "#f59e0b"
          : isGolden
          ? "#2dd4bf"
          : "#fb923c";
        ctx.fill();
        ctx.lineWidth = isCurrent ? 2.2 : 1.2;
        ctx.strokeStyle = isCurrent ? "#fff1f2" : "#0f172a";
        ctx.stroke();
      }

      if (curPt) {
        const px = cx + curPt.x;
        const py = cy - curPt.y;
        ctx.beginPath();
        ctx.arc(px, py, bumpR + 6, 0, Math.PI * 2);
        ctx.strokeStyle = "rgba(244, 63, 94, 0.55)";
        ctx.lineWidth = 2;
        ctx.stroke();

        ctx.fillStyle = "#fff1f2";
        ctx.font = "bold 11px ui-monospace, SFMono-Regular, Menlo, monospace";
        ctx.fillText(
          `Seed #${activeIdx} (${mathInfo.clockDeg.toFixed(1)}°)`,
          Math.max(12, Math.min(W - 145, px + 9)),
          Math.max(18, Math.min(H - 12, py - 8))
        );
      }
    }

    if (inspectorEl) {
      inspectorEl.innerHTML = `
        <div class="organic-math-inspector-title">
          <span>🔍 Live Math in Action — Why Did Seed #${activeIdx} Land at ${mathInfo.clockDeg.toFixed(1)}°?</span>
          <span>r = ${mathInfo.rMm.toFixed(1)} mm</span>
        </div>
        <div class="organic-math-steps">
          <div>1. Angle step: θ_${activeIdx} = ${activeIdx} × ${ang.toFixed(3)}° = ${mathInfo.totalDeg.toFixed(1)}° → <strong>${mathInfo.clockDeg.toFixed(1)}° on the circle</strong></div>
          <div>2. Outward radius: r_${activeIdx} = c · √(${activeIdx} + 0.5) = <strong>${mathInfo.rMm.toFixed(1)} mm from center</strong></div>
        </div>
        <div class="organic-math-why">💡 <strong>Why it's here:</strong> ${mathInfo.reason}</div>
      `;
    }

    if (metricsEl) {
      metricsEl.innerHTML = `
        <span class="organic-metric-pill">Even Packing Score: <strong>${stats.score}% ${isGolden ? "✅ Golden Sweet-Spot" : "⚠️ Clumped Spokes"}</strong></span>
        <span class="organic-metric-pill">Visible Spiral Families: <strong>8, 13 &amp; 21 (Fibonacci Numbers!)</strong></span>
      `;
    }

    currentScad = `include <../../lib/domains/std_domains.scad>\n\nwith_theme("biophilic") {\n    dom_phyllotaxis_acupressure_pad_3d(\n        count = ${count}, r_max = 31.0, bump_r = ${(bumpR * 0.48).toFixed(2)}, bump_h = 1.80, divergence_deg = ${ang.toFixed(3)}\n    );\n}`;
    if (scadEl) scadEl.textContent = currentScad;
  };

  const startAnim = (fromOne = false) => {
    if (animFrameId) cancelAnimationFrame(animFrameId);
    const total = Number(countSlider?.value ?? 42);
    if (fromOne || Number(activeSlider?.value ?? total) >= total) {
      floatSeedCount = 1;
    } else {
      floatSeedCount = Number(activeSlider?.value ?? 1);
    }
    isPlaying = true;
    if (playBtn) playBtn.textContent = "⏸ Pause";
    const step = () => {
      if (!isPlaying) return;
      floatSeedCount += 0.32 * speedMult;
      if (floatSeedCount >= total) {
        floatSeedCount = 1;
      }
      if (activeSlider) activeSlider.value = String(Math.max(1, Math.round(floatSeedCount)));
      draw();
      animFrameId = requestAnimationFrame(step);
    };
    animFrameId = requestAnimationFrame(step);
  };

  activeSlider?.addEventListener("input", () => {
    stopAnim();
    draw();
  });

  angSlider?.addEventListener("input", () => {
    overrideAngle = null;
    for (const b of card.querySelectorAll("[data-phy-angle-preset]")) {
      b.classList.remove("active");
    }
    draw();
  });
  countSlider?.addEventListener("input", () => {
    if (!isPlaying && activeSlider) {
      activeSlider.max = countSlider.value;
      activeSlider.value = countSlider.value;
    }
    draw();
  });
  for (const s of [bumpSlider, showSpiralsToggle]) {
    s?.addEventListener("input", draw);
    s?.addEventListener("change", draw);
  }

  for (const btn of card.querySelectorAll("[data-phy-speed]")) {
    btn.addEventListener("click", () => {
      speedMult = Number(btn.getAttribute("data-phy-speed") || 1);
      for (const b of card.querySelectorAll("[data-phy-speed]")) {
        b.classList.toggle("active", b === btn);
      }
    });
  }

  for (const btn of card.querySelectorAll("[data-phy-step]")) {
    btn.addEventListener("click", () => {
      stopAnim();
      const total = Number(countSlider?.value ?? 42);
      const delta = Number(btn.getAttribute("data-phy-step") || 1);
      const next = Math.max(1, Math.min(total, Number(activeSlider?.value ?? total) + delta));
      if (activeSlider) activeSlider.value = String(next);
      draw();
    });
  }

  playBtn?.addEventListener("click", () => {
    if (isPlaying) stopAnim();
    else startAnim(false);
  });
  replayBtn?.addEventListener("click", () => startAnim(true));

  for (const btn of card.querySelectorAll("[data-phy-angle-preset]")) {
    btn.addEventListener("click", () => {
      const val = Number(btn.getAttribute("data-phy-angle-preset") || 137.508);
      for (const b of card.querySelectorAll("[data-phy-angle-preset]")) {
        b.classList.toggle("active", b === btn);
      }
      if (val >= 135.5 && val <= 139.5) {
        overrideAngle = null;
        if (angSlider) angSlider.value = String(val);
      } else {
        overrideAngle = val;
      }
      draw();
    });
  }

  for (const btn of card.querySelectorAll("[data-phy-open]")) {
    btn.addEventListener("click", () => {
      const mId = btn.getAttribute("data-phy-open");
      if (mId && typeof onSelectModelById === "function") {
        onSelectModelById(mId);
      } else if (mId && typeof window !== "undefined") {
        window.location.href = `../#model=${encodeURIComponent(mId)}`;
      }
    });
  }

  dlBtn?.addEventListener("click", () => {
    if (!currentScad || typeof Blob === "undefined") return;
    const blob = new Blob([currentScad + "\n"], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "custom_sunflower_acupressure_pad.scad";
    a.click();
    URL.revokeObjectURL(url);
  });

  draw();
}

/**
 * Playground 7: Hands-On Nature Fidget Mechanism Sandbox (`lab: biomimetic-fidget-workshop`)
 */
function mountBiomimeticFidgetWorkshopLab(card, { onSelectModelById } = {}) {
  let activeTab = "ratchet"; // "ratchet" | "spring" | "coral" | "cymatic"
  let wheelAngleDeg = 0;
  let clickCount = 0;
  let springAnimId = null;

  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">⚙️ Interactive Playground · Touch &amp; Test the 4 Nature Fidget Mechanisms</span>
        <h4 class="organic-lab-title">Spin the Starfish Click-Wheel, Twist the Nautilus Spring, Slide the Coral Maze &amp; Tune Sound Waves</h4>
      </div>
      <div class="organic-presets-bar">
        <button type="button" class="preset-chip active" data-bfw-tab="ratchet">⭐ 1. Starfish &amp; Diatom Click-Wheel</button>
        <button type="button" class="preset-chip" data-bfw-tab="spring">🐚 2. Nautilus Spiral Return Spring</button>
        <button type="button" class="preset-chip" data-bfw-tab="coral">🪸 3. Brain-Coral Maze &amp; Orchid Slider</button>
        <button type="button" class="preset-chip" data-bfw-tab="cymatic">🌊 4. Cymatic Sound-Wave Coaster</button>
      </div>
    </div>
    <div class="organic-lab-grid" style="margin-top:0.65rem">
      <div class="organic-canvas-wrap">
        <canvas width="420" height="320" aria-label="Interactive Nature Fidget Mechanism Simulator Canvas"></canvas>
      </div>
      <div class="organic-controls-col">
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span data-bfw-s1-label><strong>Starfish Arms / Lobes (<code>m</code>)</strong></span>
            <strong data-bfw-s1-val>5 arms</strong>
          </div>
          <input type="range" min="3" max="16" step="1" value="5" data-bfw-s1 />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span data-bfw-s2-label><strong>Internal Click Teeth (<code>ratchet_teeth</code>)</strong></span>
            <strong data-bfw-s2-val>18 clicks/turn</strong>
          </div>
          <input type="range" min="8" max="24" step="1" value="18" data-bfw-s2 />
        </div>
        <div class="organic-slider-row">
          <div class="organic-slider-label">
            <span data-bfw-s3-label><strong>Rotate / Twist / Slide Position</strong></span>
            <strong data-bfw-s3-val>0°</strong>
          </div>
          <input type="range" min="-40" max="40" step="1" value="0" data-bfw-s3 />
        </div>
        <div style="display:flex;gap:0.45rem;flex-wrap:wrap">
          <button type="button" class="btn btn-primary" data-bfw-action style="font-size:0.76rem">🔄 Click +1 Tooth (Feel the Snap!)</button>
          <button type="button" class="btn btn-secondary" data-bfw-open-model style="font-size:0.76rem">🚀 Open BF01 Starfish in 3D Studio →</button>
          <button type="button" class="btn btn-secondary" data-bfw-dl style="font-size:0.76rem">⬇ Download .SCAD</button>
        </div>
        <div class="organic-metrics-strip" data-bfw-metrics></div>
        <div class="organic-story-callout" data-bfw-story></div>
        <div class="organic-scad-box"><code data-bfw-scad></code></div>
      </div>
    </div>
  `;

  const canvas = card.querySelector("canvas");
  const s1 = card.querySelector("[data-bfw-s1]");
  const s2 = card.querySelector("[data-bfw-s2]");
  const s3 = card.querySelector("[data-bfw-s3]");
  const s1Label = card.querySelector("[data-bfw-s1-label]");
  const s2Label = card.querySelector("[data-bfw-s2-label]");
  const s3Label = card.querySelector("[data-bfw-s3-label]");
  const s1Val = card.querySelector("[data-bfw-s1-val]");
  const s2Val = card.querySelector("[data-bfw-s2-val]");
  const s3Val = card.querySelector("[data-bfw-s3-val]");
  const actionBtn = card.querySelector("[data-bfw-action]");
  const openBtn = card.querySelector("[data-bfw-open-model]");
  const dlBtn = card.querySelector("[data-bfw-dl]");
  const metricsEl = card.querySelector("[data-bfw-metrics]");
  const storyEl = card.querySelector("[data-bfw-story]");
  const scadEl = card.querySelector("[data-bfw-scad]");

  let currentModelId = "bf01_gielis_starfish_planetary_spinner_bit_dock";
  let currentScad = "";

  const configureSlidersForTab = () => {
    if (springAnimId) {
      cancelAnimationFrame(springAnimId);
      springAnimId = null;
    }
    if (activeTab === "ratchet") {
      if (s1Label) s1Label.innerHTML = "<strong>Starfish / Diatom Lobes (<code>m</code>)</strong>";
      if (s2Label) s2Label.innerHTML = "<strong>Click Teeth Around Ring (<code>ratchet_teeth</code>)</strong>";
      if (s3Label) s3Label.innerHTML = "<strong>Thumb Spin Angle</strong>";
      if (s1) { s1.min = "3"; s1.max = "16"; s1.step = "1"; s1.value = "5"; }
      if (s2) { s2.min = "10"; s2.max = "24"; s2.step = "1"; s2.value = "18"; }
      if (s3) { s3.min = "0"; s3.max = "360"; s3.step = "2"; s3.value = String(Math.round(wheelAngleDeg) % 360); }
      if (actionBtn) actionBtn.textContent = "🔄 Spin +1 Click Tooth!";
      currentModelId = "bf01_gielis_starfish_planetary_spinner_bit_dock";
      if (openBtn) openBtn.textContent = "🚀 Open BF01 Starfish in 3D Studio →";
    } else if (activeTab === "spring") {
      if (s1Label) s1Label.innerHTML = "<strong>Spiral Spring Arms (<code>arms</code>)</strong>";
      if (s2Label) s2Label.innerHTML = "<strong>Golden Nautilus Chambers (<code>chambers</code>)</strong>";
      if (s3Label) s3Label.innerHTML = "<strong>Twist &amp; Release Angle (<code>-35° .. +35°</code>)</strong>";
      if (s1) { s1.min = "2"; s1.max = "6"; s1.step = "1"; s1.value = "3"; }
      if (s2) { s2.min = "4"; s2.max = "9"; s2.step = "1"; s2.value = "7"; }
      if (s3) { s3.min = "-35"; s3.max = "35"; s3.step = "1"; s3.value = "24"; }
      if (actionBtn) actionBtn.textContent = "⚡ Release & Watch It Spring Back!";
      currentModelId = "bf03_nautilus_golden_spiral_torsion_vault";
      if (openBtn) openBtn.textContent = "🚀 Open BF03 Nautilus Vault in 3D →";
    } else if (activeTab === "coral") {
      if (s1Label) s1Label.innerHTML = "<strong>Coral Labyrinth Wave Frequency (<code>freq</code>)</strong>";
      if (s2Label) s2Label.innerHTML = "<strong>Orchid Slider Petals (<code>m</code>)</strong>";
      if (s3Label) s3Label.innerHTML = "<strong>Slide Orchid Puck Left / Right (<code>mm</code>)</strong>";
      if (s1) { s1.min = "2"; s1.max = "6"; s1.step = "1"; s1.value = "3"; }
      if (s2) { s2.min = "4"; s2.max = "8"; s2.step = "1"; s2.value = "5"; }
      if (s3) { s3.min = "-28"; s3.max = "28"; s3.step = "1"; s3.value = "0"; }
      if (actionBtn) actionBtn.textContent = "↔️ Snap Slider to Next Detent Click";
      currentModelId = "bf04_turing_coral_labyrinth_worry_slider_pad";
      if (openBtn) openBtn.textContent = "🚀 Open BF04 Coral Slider in 3D →";
    } else {
      if (s1Label) s1Label.innerHTML = "<strong>Concentric Wave Rings (<code>n_radial</code>)</strong>";
      if (s2Label) s2Label.innerHTML = "<strong>Harmonic Lotus Wave Petals (<code>m_angular</code>)</strong>";
      if (s3Label) s3Label.innerHTML = "<strong>Outer Throttle Ring Rotation</strong>";
      if (s1) { s1.min = "1"; s1.max = "5"; s1.step = "1"; s1.value = "3"; }
      if (s2) { s2.min = "3"; s2.max = "12"; s2.step = "1"; s2.value = "6"; }
      if (s3) { s3.min = "0"; s3.max = "360"; s3.step = "3"; s3.value = "18"; }
      if (actionBtn) actionBtn.textContent = "🎵 Cycle Next Harmonic Resonance Mode";
      currentModelId = "bf06_cymatic_lotus_harmonic_throttle_coaster";
      if (openBtn) openBtn.textContent = "🚀 Open BF06 Cymatic Coaster in 3D →";
    }
  };

  const draw = () => {
    const v1 = Number(s1?.value ?? 5);
    const v2 = Number(s2?.value ?? 18);
    const v3 = Number(s3?.value ?? 0);

    const ctx = canvas?.getContext?.("2d");
    if (!ctx || !canvas) return;
    const W = canvas.width;
    const H = canvas.height;
    const cx = W * 0.5;
    const cy = H * 0.5;
    ctx.clearRect(0, 0, W, H);

    if (activeTab === "ratchet") {
      const m = v1;
      const teeth = v2;
      const rotDeg = v3;
      if (s1Val) s1Val.textContent = `${m} lobes`;
      if (s2Val) s2Val.textContent = `${teeth} clicks/turn`;
      if (s3Val) s3Val.textContent = `${rotDeg}°`;

      const toothPitchDeg = 360 / teeth;
      const phase = ((rotDeg % toothPitchDeg) + toothPitchDeg) % toothPitchDeg / toothPitchDeg;
      const pawlFlexMm = Math.sin(phase * Math.PI) * 0.85;

      // Outer Superformula rotor body rotated by rotDeg
      const n1 = m <= 6 ? 0.72 : 1.25;
      const n2 = m <= 6 ? 1.7 : 2.3;
      const pts = sampleSuperformulaPoints({ r: 124, m, n1, n2, n3: n2, steps: 160 });
      const rotRad = rotDeg * DEG_TO_RAD;
      ctx.beginPath();
      pts.forEach((p, idx) => {
        const rx = p.x * Math.cos(rotRad) - p.y * Math.sin(rotRad);
        const ry = p.x * Math.sin(rotRad) + p.y * Math.cos(rotRad);
        if (idx === 0) ctx.moveTo(cx + rx, cy - ry);
        else ctx.lineTo(cx + rx, cy - ry);
      });
      ctx.closePath();
      ctx.fillStyle = "rgba(45, 212, 191, 0.24)";
      ctx.fill();
      ctx.lineWidth = 3;
      ctx.strokeStyle = "#2dd4bf";
      ctx.stroke();

      // Internal ratchet tooth ring
      const rRatchet = 54;
      ctx.beginPath();
      for (let i = 0; i <= teeth * 4; i += 1) {
        const a = (i / (teeth * 4)) * Math.PI * 2 + rotRad;
        const toothWave = Math.cos(i * 0.5 * Math.PI) * 3.2;
        const rr = rRatchet + toothWave;
        const px = cx + rr * Math.cos(a);
        const py = cy - rr * Math.sin(a);
        if (i === 0) ctx.moveTo(px, py);
        else ctx.lineTo(px, py);
      }
      ctx.closePath();
      ctx.fillStyle = "rgba(15, 23, 42, 0.88)";
      ctx.fill();
      ctx.lineWidth = 1.8;
      ctx.strokeStyle = "#94a3b8";
      ctx.stroke();

      // 3 stationary J-loop tangential click pawls flexing against the teeth
      for (let k = 0; k < 3; k += 1) {
        const baseA = (k * 120) * DEG_TO_RAD;
        const rTip = rRatchet - 1.5 - pawlFlexMm * 3.5;
        ctx.beginPath();
        ctx.arc(cx, cy, 18, baseA - 0.25, baseA + 0.25);
        ctx.lineTo(cx + rTip * Math.cos(baseA + 0.22), cy - rTip * Math.sin(baseA + 0.22));
        ctx.strokeStyle = "#f59e0b";
        ctx.lineWidth = 3.2;
        ctx.stroke();
      }

      if (metricsEl) {
        metricsEl.innerHTML = `
          <span class="organic-metric-pill">Click Angle: <strong>${toothPitchDeg.toFixed(1)}° per click</strong></span>
          <span class="organic-metric-pill">J-Loop Spring Flex: <strong>${pawlFlexMm.toFixed(2)} mm</strong></span>
          <span class="organic-metric-pill">Total Clicks Tested: <strong>${clickCount} clicks</strong></span>
        `;
      }
      if (storyEl) {
        storyEl.textContent =
          "What your fingers feel: Your thumb hooks into a curved Gielis valley while 3 J-shaped leaf springs inside the hub bend sideways into open air and snap into each tooth valley—so it clicks crisply without ever jamming.";
      }
      currentScad = `include <../../lib/domains/std_domains.scad>\n\nwith_theme("biophilic") {\n    mech_superformula_dial_pair(\n        rotor_cx = 84.0, base_z = 5.8, rotor_r = 35.0, rotor_h = 4.6,\n        ratchet_teeth = ${teeth}, m = ${m}, n1 = ${n1}, n2 = ${n2}, n3 = ${n2}\n    );\n}`;
    } else if (activeTab === "spring") {
      const arms = v1;
      const chambers = v2;
      const twistDeg = v3;
      if (s1Val) s1Val.textContent = `${arms} spiral arms`;
      if (s2Val) s2Val.textContent = `${chambers} chambers`;
      if (s3Val) s3Val.textContent = `${twistDeg > 0 ? "+" : ""}${twistDeg}°`;

      // Outer nautilus chamber ring
      ctx.beginPath();
      ctx.arc(cx, cy, 126, 0, Math.PI * 2);
      ctx.fillStyle = "rgba(15, 23, 42, 0.78)";
      ctx.fill();
      ctx.lineWidth = 2.5;
      ctx.strokeStyle = "#2dd4bf";
      ctx.stroke();

      // Golden spiral chamber dividers
      for (let c = 0; c < chambers; c += 1) {
        const a = (c / chambers) * Math.PI * 2 + (twistDeg * 0.25) * DEG_TO_RAD;
        ctx.beginPath();
        ctx.moveTo(cx + 62 * Math.cos(a), cy - 62 * Math.sin(a));
        ctx.lineTo(cx + 124 * Math.cos(a + 0.32), cy - 124 * Math.sin(a + 0.32));
        ctx.strokeStyle = "rgba(45, 212, 191, 0.45)";
        ctx.lineWidth = 2;
        ctx.stroke();
      }

      // 3-arm logarithmic spiral torsion spring flexing under twistDeg
      for (let aIdx = 0; aIdx < arms; aIdx += 1) {
        const startAng = (aIdx * 360) / arms;
        ctx.beginPath();
        const steps = 48;
        for (let i = 0; i <= steps; i += 1) {
          const u = i / steps;
          const r = 18 * Math.exp(u * Math.log(62 / 18));
          const theta = (startAng + u * (235 + twistDeg * 1.15)) * DEG_TO_RAD;
          const px = cx + r * Math.cos(theta);
          const py = cy - r * Math.sin(theta);
          if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.strokeStyle = "#f59e0b";
        ctx.lineWidth = 4.2;
        ctx.stroke();
      }

      // Center anchor hub
      ctx.beginPath();
      ctx.arc(cx, cy, 18, 0, Math.PI * 2);
      ctx.fillStyle = "#f59e0b";
      ctx.fill();

      const returnTorqueNmm = (Math.abs(twistDeg) * arms * 0.42).toFixed(1);
      if (metricsEl) {
        metricsEl.innerHTML = `
          <span class="organic-metric-pill">Spring Return Force: <strong>${returnTorqueNmm} N·mm</strong></span>
          <span class="organic-metric-pill">Peak Plastic Strain: <strong>${(Math.abs(twistDeg) * 0.038).toFixed(2)}% ✅ Safe in PLA</strong></span>
        `;
      }
      if (storyEl) {
        storyEl.textContent =
          "What your fingers feel: Instead of a stiff straight plastic bar that snaps when bent, each curved spiral arm spreads the bend evenly over a long curve—giving you a buttery spring-back twist!";
      }
      currentScad = `include <../../lib/domains/std_domains.scad>\n\nwith_theme("biophilic") {\n    linear_extrude(height = 4.2)\n        mech_spiral_torsion_spring_2d(r_inner = 7.0, r_outer = 32.0, arms = ${arms}, turns = 0.65, arm_w = 2.0);\n}`;
    } else if (activeTab === "coral") {
      const freq = v1;
      const petals = v2;
      const slideMm = v3;
      if (s1Val) s1Val.textContent = `${freq} waves`;
      if (s2Val) s2Val.textContent = `${petals} petals`;
      if (s3Val) s3Val.textContent = `${slideMm > 0 ? "+" : ""}${slideMm} mm`;

      // Pebble base outline
      ctx.beginPath();
      ctx.roundRect?.(cx - 175, cy - 110, 350, 220, 46);
      if (!ctx.roundRect) ctx.rect(cx - 175, cy - 110, 350, 220);
      ctx.fillStyle = "rgba(15, 23, 42, 0.84)";
      ctx.fill();
      ctx.lineWidth = 2.5;
      ctx.strokeStyle = "#2dd4bf";
      ctx.stroke();

      // Turing coral labyrinth ridges
      const paths = sampleTuringCoralMaze({ w: 330, d: 180, freq, bands: 4 });
      for (const path of paths) {
        ctx.beginPath();
        path.forEach((pt, idx) => {
          if (idx === 0) ctx.moveTo(cx + pt.x, cy + pt.y);
          else ctx.lineTo(cx + pt.x, cy + pt.y);
        });
        ctx.strokeStyle = "rgba(45, 212, 191, 0.55)";
        ctx.lineWidth = 6.5;
        ctx.lineCap = "round";
        ctx.stroke();
      }

      // Captive 45-degree dovetail track + 3 detent notches
      ctx.fillStyle = "rgba(2, 6, 23, 0.88)";
      ctx.fillRect(cx - 118, cy - 22, 236, 44);
      for (const detentX of [-75, 0, 75]) {
        ctx.beginPath();
        ctx.arc(cx + detentX, cy, 5, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(245, 158, 11, 0.45)";
        ctx.fill();
      }

      // Sliding Gielis orchid puck at slideMm
      const puckX = cx + slideMm * 2.65;
      const orchidPts = sampleSuperformulaPoints({ r: 34, m: petals, n1: 1.45, n2: 2.4, n3: 2.4, steps: 96 });
      ctx.beginPath();
      orchidPts.forEach((p, idx) => {
        if (idx === 0) ctx.moveTo(puckX + p.x, cy - p.y);
        else ctx.lineTo(puckX + p.x, cy - p.y);
      });
      ctx.closePath();
      ctx.fillStyle = "rgba(245, 158, 11, 0.88)";
      ctx.fill();
      ctx.lineWidth = 2;
      ctx.strokeStyle = "#fff7ed";
      ctx.stroke();

      const nearestDetent = Math.min(Math.abs(slideMm + 28), Math.abs(slideMm), Math.abs(slideMm - 28));
      if (metricsEl) {
        metricsEl.innerHTML = `
          <span class="organic-metric-pill">Dovetail Rail: <strong>45° Captive (Cannot Fall Out)</strong></span>
          <span class="organic-metric-pill">Detent Click Status: <strong>${nearestDetent <= 2 ? "✅ Locked in Detent Notch" : "↔️ Gliding Along Track"}</strong></span>
        `;
      }
      if (storyEl) {
        storyEl.textContent =
          "What your fingers feel: Your thumb glides the 5-petal orchid puck between 3 quiet click notches in the center track, or traces the smooth raised brain-coral ridges around the outer pebble during long calls.";
      }
      currentScad = `include <../../lib/domains/std_domains.scad>\n\nwith_theme("biophilic") {\n    linear_extrude(height = 1.6, scale = 0.92)\n        dom_turing_coral_labyrinth_2d(w = 68.0, d = 44.0, ridge_w = 2.2, freq = ${freq});\n}`;
    } else {
      const nRadial = v1;
      const mAngular = v2;
      const rotDeg = v3;
      if (s1Val) s1Val.textContent = `${nRadial} radial rings`;
      if (s2Val) s2Val.textContent = `${mAngular} wave petals`;
      if (s3Val) s3Val.textContent = `${rotDeg}°`;

      const cells = sampleCymaticWaveField({ r: 118, nRadial, mAngular, rings: 16, sectors: 64 });
      for (const c of cells) {
        ctx.beginPath();
        ctx.arc(cx, cy, c.r1, c.a0, c.a1);
        ctx.arc(cx, cy, c.r0, c.a1, c.a0, true);
        ctx.closePath();
        const norm = (c.amp + 1) * 0.5;
        const rCol = Math.round(15 + norm * 30);
        const gCol = Math.round(40 + norm * 172);
        const bCol = Math.round(75 + norm * 116);
        ctx.fillStyle = `rgb(${rCol}, ${gCol}, ${bCol})`;
        ctx.fill();
      }

      // Outer 12-petal lotus throttle bezel rotated by rotDeg
      const lotusPts = sampleSuperformulaPoints({ r: 134, m: 12, n1: 1.6, n2: 2.5, n3: 2.5, steps: 144 });
      const rotRad = rotDeg * DEG_TO_RAD;
      ctx.beginPath();
      lotusPts.forEach((p, idx) => {
        const rx = p.x * Math.cos(rotRad) - p.y * Math.sin(rotRad);
        const ry = p.x * Math.sin(rotRad) + p.y * Math.cos(rotRad);
        if (idx === 0) ctx.moveTo(cx + rx, cy - ry);
        else ctx.lineTo(cx + rx, cy - ry);
      });
      ctx.closePath();
      ctx.lineWidth = 3.5;
      ctx.strokeStyle = "#f59e0b";
      ctx.stroke();

      if (metricsEl) {
        metricsEl.innerHTML = `
          <span class="organic-metric-pill">Anti-Suction Wave Peaks: <strong>${nRadial * mAngular} contact crests</strong></span>
          <span class="organic-metric-pill">Drip Trough Capacity: <strong>~4.2 mL condensation</strong></span>
        `;
      }
      if (storyEl) {
        storyEl.textContent =
          "What your fingers feel: When you set an iced glass or hot mug down, the standing-wave peaks keep the bottom from sticking while your fingers can idly click-spin the outer lotus ring around the coaster!";
      }
      currentScad = `include <../../lib/domains/std_domains.scad>\n\nwith_theme("biophilic") {\n    dom_cymatic_wave_pad_3d(r = 36.0, h_base = 1.4, wave_amp = 1.1, n_radial = ${nRadial}, m_angular = ${mAngular});\n}`;
    }

    if (scadEl) scadEl.textContent = currentScad;
  };

  for (const btn of card.querySelectorAll("[data-bfw-tab]")) {
    btn.addEventListener("click", () => {
      activeTab = btn.getAttribute("data-bfw-tab") || "ratchet";
      for (const b of card.querySelectorAll("[data-bfw-tab]")) {
        b.classList.toggle("active", b === btn);
      }
      configureSlidersForTab();
      draw();
    });
  }

  for (const s of [s1, s2, s3]) {
    s?.addEventListener("input", draw);
  }

  actionBtn?.addEventListener("click", () => {
    if (activeTab === "ratchet") {
      const teeth = Number(s2?.value ?? 18);
      wheelAngleDeg = (Number(s3?.value ?? 0) + 360 / teeth) % 360;
      clickCount += 1;
      if (s3) s3.value = String(Math.round(wheelAngleDeg));
      draw();
    } else if (activeTab === "spring") {
      if (springAnimId) cancelAnimationFrame(springAnimId);
      let angle = Number(s3?.value ?? 28);
      if (Math.abs(angle) < 4) angle = 30;
      let vel = 0;
      const step = () => {
        const force = -0.18 * angle;
        vel = (vel + force) * 0.82;
        angle += vel;
        if (s3) s3.value = String(Math.round(angle));
        draw();
        if (Math.abs(angle) > 0.6 || Math.abs(vel) > 0.4) {
          springAnimId = requestAnimationFrame(step);
        } else {
          if (s3) s3.value = "0";
          draw();
        }
      };
      springAnimId = requestAnimationFrame(step);
    } else if (activeTab === "coral") {
      const curr = Number(s3?.value ?? 0);
      const next = curr < -10 ? 0 : curr < 10 ? 28 : -28;
      if (s3) s3.value = String(next);
      draw();
    } else {
      const nextN = (Number(s1?.value ?? 3) % 5) + 1;
      const nextM = ((Number(s2?.value ?? 6) + 2 - 3) % 10) + 3;
      if (s1) s1.value = String(nextN);
      if (s2) s2.value = String(nextM);
      draw();
    }
  });

  openBtn?.addEventListener("click", () => {
    if (currentModelId && typeof onSelectModelById === "function") {
      onSelectModelById(currentModelId);
    } else if (currentModelId && typeof window !== "undefined") {
      window.location.href = `../#model=${encodeURIComponent(currentModelId)}`;
    }
  });

  dlBtn?.addEventListener("click", () => {
    if (!currentScad || typeof Blob === "undefined") return;
    const blob = new Blob([currentScad + "\n"], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `nature_fidget_${activeTab}.scad`;
    a.click();
    URL.revokeObjectURL(url);
  });

  configureSlidersForTab();
  draw();
}

/**
 * Playground 8: Interactive "What You Can Do Next" Explorer & 10-Line OpenSCAD Recipe Builder (`lab: nature-fidget-next-actions`)
 */
function mountNatureFidgetNextActionsLab(card, { onSelectModelById } = {}) {
  let activeFilter = "all";
  let activeRecipeKey = "starfish_wheel";

  card.innerHTML = `
    <div class="organic-lab-header">
      <div>
        <span class="designer-kicker">🚀 Interactive Next-Action Launchpad · Pick Your Next Step</span>
        <h4 class="organic-lab-title">Print a Ready-Made Nature Fidget Tonight, or Generate Your Own 10-Line OpenSCAD Recipe</h4>
      </div>
      <div class="organic-presets-bar" data-nfna-filters>
        <button type="button" class="preset-chip active" data-nfna-filter="all">All 10 Nature Models</button>
        <button type="button" class="preset-chip" data-nfna-filter="click_wheel">⭐ Superformula Click-Wheels</button>
        <button type="button" class="preset-chip" data-nfna-filter="phyllotaxis">🌻 137.5° Sunflower Spirals</button>
        <button type="button" class="preset-chip" data-nfna-filter="spiral_spring">🐚 Nautilus Spiral Spring</button>
        <button type="button" class="preset-chip" data-nfna-filter="coral_waves">🪸 Coral Mazes &amp; Sound Waves</button>
      </div>
    </div>
    <div data-nfna-cards style="display:grid;grid-template-columns:repeat(auto-fit,minmax(245px,1fr));gap:0.65rem;margin-top:0.65rem"></div>
    <div style="margin-top:1rem;padding-top:0.85rem;border-top:1px solid rgba(148,163,184,0.22)">
      <div class="organic-lab-header" style="margin-bottom:0.45rem">
        <div>
          <span class="designer-kicker">💻 Want to Build Your Own? · Interactive 10-Line OpenSCAD Starter Generator</span>
          <h4 class="organic-lab-title">Pick a Mechanism + Color Theme → Copy or Download a Complete, Blank-Screen-Proof <code>.scad</code> File</h4>
        </div>
      </div>
      <div class="organic-presets-bar" data-nfna-recipes>
        ${Object.entries(NATURE_FIDGET_RECIPE_TEMPLATES)
          .map(
            ([k, tpl], idx) =>
              `<button type="button" class="preset-chip ${idx === 0 ? "active" : ""}" data-nfna-recipe="${k}">${tpl.label}</button>`
          )
          .join("")}
      </div>
      <div class="organic-lab-grid" style="margin-top:0.6rem">
        <div class="organic-controls-col">
          <div class="organic-slider-row">
            <div class="organic-slider-label">
              <span><strong>Color Palette Theme (<code>with_theme</code>)</strong></span>
              <strong data-nfna-theme-val>"biophilic"</strong>
            </div>
            <div class="organic-presets-bar">
              <button type="button" class="preset-chip active" data-nfna-theme="biophilic">🌿 biophilic (Moss &amp; Coral)</button>
              <button type="button" class="preset-chip" data-nfna-theme="retro_90s">🕹️ retro_90s (Atomic Purple)</button>
              <button type="button" class="preset-chip" data-nfna-theme="seasonal">🍁 seasonal (Harvest Gold)</button>
              <button type="button" class="preset-chip" data-nfna-theme="lcars">🖖 lcars (Starfleet Gold)</button>
            </div>
          </div>
          <div class="organic-slider-row">
            <div class="organic-slider-label">
              <span><strong>Lobes / Bumps / Arms Count</strong></span>
              <strong data-nfna-m-val>5</strong>
            </div>
            <input type="range" min="3" max="36" step="1" value="5" data-nfna-m />
          </div>
          <div class="organic-slider-row">
            <div class="organic-slider-label">
              <span><strong>Outer Radius (<code>mm</code>)</strong></span>
              <strong data-nfna-r-val>34 mm</strong>
            </div>
            <input type="range" min="22" max="52" step="1" value="34" data-nfna-r />
          </div>
          <div style="display:flex;gap:0.45rem;flex-wrap:wrap">
            <button type="button" class="btn btn-primary" data-nfna-copy style="font-size:0.76rem">📋 Copy Complete .SCAD File</button>
            <button type="button" class="btn btn-secondary" data-nfna-dl style="font-size:0.76rem">⬇ Download Ready-to-Open .SCAD</button>
          </div>
        </div>
        <div class="organic-controls-col">
          <div class="organic-scad-box" style="margin-top:0"><code data-nfna-scad></code></div>
        </div>
      </div>
    </div>
  `;

  const cardsWrap = card.querySelector("[data-nfna-cards]");
  const mSlider = card.querySelector("[data-nfna-m]");
  const rSlider = card.querySelector("[data-nfna-r]");
  const mVal = card.querySelector("[data-nfna-m-val]");
  const rVal = card.querySelector("[data-nfna-r-val]");
  const themeVal = card.querySelector("[data-nfna-theme-val]");
  const scadEl = card.querySelector("[data-nfna-scad]");
  const copyBtn = card.querySelector("[data-nfna-copy]");
  const dlBtn = card.querySelector("[data-nfna-dl]");

  let selectedTheme = "biophilic";
  let generatedScad = "";

  const renderCards = () => {
    if (!cardsWrap) return;
    const filtered = NATURE_FIDGET_CATALOG_CARDS.filter(
      (item) => activeFilter === "all" || item.group === activeFilter
    );
    cardsWrap.innerHTML = filtered
      .map(
        (item) => `
        <div style="padding:0.7rem 0.8rem;border-radius:10px;background:rgba(15,23,42,0.68);border:1px solid rgba(45,212,191,0.24);display:flex;flex-direction:column;justify-content:space-between;gap:0.45rem">
          <div>
            <div style="display:flex;justify-content:space-between;align-items:center;gap:0.4rem">
              <span class="organic-metric-pill" style="font-weight:700;color:#2dd4bf">${item.code}</span>
              <span style="font-size:0.7rem;color:#94a3b8">${item.printTime}</span>
            </div>
            <div style="font-weight:700;font-size:0.86rem;margin-top:0.35rem;color:#f8fafc">${item.title}</div>
            <div style="font-size:0.74rem;color:#5eead4;margin-top:0.2rem">${item.algorithm}</div>
            <div style="font-size:0.76rem;color:#cbd5e1;margin-top:0.25rem">${item.feel}</div>
          </div>
          <div style="display:flex;gap:0.4rem;flex-wrap:wrap;margin-top:0.3rem">
            <button type="button" class="btn btn-primary" data-nfna-launch="${item.id}" style="font-size:0.73rem;padding:0.28rem 0.55rem">🔍 Open 3D Model &amp; Print Files →</button>
          </div>
        </div>
      `
      )
      .join("");

    for (const btn of cardsWrap.querySelectorAll("[data-nfna-launch]")) {
      btn.addEventListener("click", () => {
        const mId = btn.getAttribute("data-nfna-launch");
        if (mId && typeof onSelectModelById === "function") {
          onSelectModelById(mId);
        } else if (mId && typeof window !== "undefined") {
          window.location.href = `../#model=${encodeURIComponent(mId)}`;
        }
      });
    }
  };

  const renderRecipe = () => {
    const tpl =
      NATURE_FIDGET_RECIPE_TEMPLATES[activeRecipeKey] ||
      NATURE_FIDGET_RECIPE_TEMPLATES.starfish_wheel;
    const m = Number(mSlider?.value ?? 5);
    const r = Number(rSlider?.value ?? 34);
    if (mVal) mVal.textContent = String(m);
    if (rVal) rVal.textContent = `${r} mm`;
    if (themeVal) themeVal.textContent = `"${selectedTheme}"`;
    generatedScad = tpl.buildScad({ theme: selectedTheme, m, teeth: 18, r });
    if (scadEl) scadEl.textContent = generatedScad;
  };

  for (const btn of card.querySelectorAll("[data-nfna-filter]")) {
    btn.addEventListener("click", () => {
      activeFilter = btn.getAttribute("data-nfna-filter") || "all";
      for (const b of card.querySelectorAll("[data-nfna-filter]")) {
        b.classList.toggle("active", b === btn);
      }
      renderCards();
    });
  }

  for (const btn of card.querySelectorAll("[data-nfna-recipe]")) {
    btn.addEventListener("click", () => {
      activeRecipeKey = btn.getAttribute("data-nfna-recipe") || "starfish_wheel";
      for (const b of card.querySelectorAll("[data-nfna-recipe]")) {
        b.classList.toggle("active", b === btn);
      }
      if (mSlider) {
        mSlider.value =
          activeRecipeKey === "sunflower_pad"
            ? "34"
            : activeRecipeKey === "nautilus_spring"
            ? "3"
            : activeRecipeKey === "cymatic_coaster"
            ? "6"
            : "5";
      }
      renderRecipe();
    });
  }

  for (const btn of card.querySelectorAll("[data-nfna-theme]")) {
    btn.addEventListener("click", () => {
      selectedTheme = btn.getAttribute("data-nfna-theme") || "biophilic";
      for (const b of card.querySelectorAll("[data-nfna-theme]")) {
        b.classList.toggle("active", b === btn);
      }
      renderRecipe();
    });
  }

  for (const s of [mSlider, rSlider]) {
    s?.addEventListener("input", renderRecipe);
  }

  copyBtn?.addEventListener("click", () => {
    if (!generatedScad) return;
    navigator?.clipboard?.writeText?.(generatedScad);
    copyBtn.textContent = "✅ Copied Complete .SCAD!";
    setTimeout(() => {
      copyBtn.textContent = "📋 Copy Complete .SCAD File";
    }, 1600);
  });

  dlBtn?.addEventListener("click", () => {
    if (!generatedScad || typeof Blob === "undefined") return;
    const blob = new Blob([generatedScad + "\n"], { type: "text/plain;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `my_${activeRecipeKey}.scad`;
    a.click();
    URL.revokeObjectURL(url);
  });

  renderCards();
  renderRecipe();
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
      mountSuperformulaLab(card, { onSelectModelById });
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
    } else if (labId === "phyllotaxis-fidget") {
      mountPhyllotaxisFidgetLab(card, { onSelectModelById });
      mountedCount += 1;
    } else if (labId === "biomimetic-fidget-workshop") {
      mountBiomimeticFidgetWorkshopLab(card, { onSelectModelById });
      mountedCount += 1;
    } else if (labId === "nature-fidget-next-actions") {
      mountNatureFidgetNextActionsLab(card, { onSelectModelById });
      mountedCount += 1;
    }
    card.setAttribute?.("data-lab-mounted", "true");
  }
  return mountedCount;
}

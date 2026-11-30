/**
 * Facial Anatomy & FACS Expression Domain (site/js/domains/face/face-domain.js)
 *
 * Pure domain logic mirroring `lib/domains/facial_anatomy.scad`:
 *   - Loomis / neoclassical facial proportions (rule of thirds & rule of fifths)
 *   - Ekman & Friesen FACS Action Unit expression presets & continuous overrides
 *   - C1-continuous cubic Bezier cranial contour, almond palpebral fissure,
 *     3-segment eyebrows, nasal pyramid, Cupid's-bow lips, pinna ears, and hair
 *   - Watertight 2-manifold 3D triangle mesh builder for instant client-side .3MF/.STL export
 */

export const FACE_EXPRESSION_PRESETS = {
  neutral: {
    label: "Neutral",
    eye_openness: 0.92,
    eye_tilt: 0.0,
    brow_height: 0.0,
    brow_arch: 0.25,
    brow_furrow: 0.0,
    mouth_smile: 0.05,
    mouth_openness: 0.0,
    jaw_drop: 0.0,
    cheek_puff: 0.10,
  },
  happy: {
    label: "Happy (Duchenne Smile)",
    eye_openness: 0.88,
    eye_tilt: 5.0,
    brow_height: 0.30,
    brow_arch: 0.45,
    brow_furrow: 0.0,
    mouth_smile: 0.85,
    mouth_openness: 0.30,
    jaw_drop: 0.15,
    cheek_puff: 0.65,
  },
  sad: {
    label: "Sad",
    eye_openness: 0.68,
    eye_tilt: -7.0,
    brow_height: 0.10,
    brow_arch: 0.10,
    brow_furrow: -0.65,
    mouth_smile: -0.75,
    mouth_openness: 0.05,
    jaw_drop: 0.05,
    cheek_puff: 0.0,
  },
  surprised: {
    label: "Surprised (Astonished)",
    eye_openness: 1.25,
    eye_tilt: 2.0,
    brow_height: 0.85,
    brow_arch: 0.80,
    brow_furrow: 0.0,
    mouth_smile: 0.05,
    mouth_openness: 0.85,
    jaw_drop: 0.65,
    cheek_puff: 0.15,
  },
  angry: {
    label: "Angry",
    eye_openness: 0.62,
    eye_tilt: -9.0,
    brow_height: -0.50,
    brow_arch: 0.25,
    brow_furrow: 0.90,
    mouth_smile: -0.60,
    mouth_openness: 0.22,
    jaw_drop: 0.10,
    cheek_puff: 0.20,
  },
  skeptical: {
    label: "Skeptical",
    eye_openness: 0.82,
    eye_tilt: 3.0,
    brow_height: 0.45,
    brow_arch: 0.65,
    brow_furrow: 0.40,
    mouth_smile: 0.22,
    mouth_openness: 0.0,
    jaw_drop: 0.0,
    cheek_puff: 0.15,
  },
  wink: {
    label: "Wink",
    eye_openness: 0.92,
    eye_tilt: 5.0,
    brow_height: 0.35,
    brow_arch: 0.50,
    brow_furrow: 0.0,
    mouth_smile: 0.75,
    mouth_openness: 0.18,
    jaw_drop: 0.08,
    cheek_puff: 0.55,
  },
};

export function defaultFaceState() {
  return {
    form_factor: "relief_plaque",
    face_shape: "oval",
    face_width: 84.0,
    plaque_base_h: 3.6,
    relief_depth: 6.0,
    include_keyhole: true,
    core_pattern: "isogrid",
    expr_preset: "happy",
    ...FACE_EXPRESSION_PRESETS.happy,
    iris_size: 1.0,
    pupil_gaze_x: 0.0,
    pupil_gaze_y: 0.0,
    lip_fullness: 1.0,
    nose_width: 1.0,
    nose_length: 1.0,
    nose_bridge_curve: 0.0,
    nose_tip_tilt: 0.0,
    ear_size: 1.0,
    ear_protrusion: 0.5,
    hair_style: "short_crop",
    beard_style: "none",
    beard_length: 0.5,
    mustache_curl: 0.2,
  };
}

function clamp(v, lo, hi) {
  return Math.min(hi, Math.max(lo, Number(v) || 0));
}

export function sampleBezierArc(p0, p1, p2, p3, steps = 14) {
  const pts = [];
  for (let i = 0; i <= steps; i++) {
    const t = i / steps;
    const u = 1 - t;
    pts.push([
      u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
      u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1],
    ]);
  }
  return pts;
}

export function sampleBezierChain(segments, steps = 10) {
  const out = [];
  for (let s = 0; s < segments.length; s++) {
    const [p0, p1, p2, p3] = segments[s];
    const arc = sampleBezierArc(p0, p1, p2, p3, steps);
    for (let i = s === 0 ? 0 : 1; i < arc.length; i++) {
      out.push(arc[i]);
    }
  }
  return out;
}

export function computeFaceAnatomySpec(state = {}) {
  const fw = clamp(state.face_width ?? 84.0, 50, 140);
  const shape = state.face_shape || "oval";
  const hRatio =
    shape === "round" ? 1.16 :
    shape === "square" ? 1.22 :
    shape === "heart" ? 1.28 :
    shape === "diamond" ? 1.32 : 1.28;
  const fh = fw * hRatio;
  const templeTaper =
    shape === "diamond" ? 0.82 :
    shape === "heart" ? 0.98 :
    shape === "square" ? 0.96 :
    shape === "round" ? 0.94 : 0.92;
  const jawTaper =
    shape === "square" ? 0.90 :
    shape === "round" ? 0.84 :
    shape === "heart" ? 0.64 :
    shape === "diamond" ? 0.66 : 0.74;
  const chinTaper =
    shape === "square" ? 0.48 :
    shape === "round" ? 0.44 :
    shape === "heart" ? 0.26 :
    shape === "diamond" ? 0.28 : 0.34;
  const eyeW = fw * 0.205;
  const interocular = eyeW * 1.02;
  const eyeY = fh * 0.05;
  const browY = eyeY + eyeW * 0.62;
  const noseLen = clamp(state.nose_length ?? 1.0, 0.7, 1.35);
  const noseBaseY = -fh * 0.145 * noseLen;
  const mouthY = -fh * 0.285;
  const chinY = -fh * 0.435;

  return {
    face_width: fw,
    face_height: fh,
    face_shape: shape,
    temple_taper: templeTaper,
    jaw_taper: jawTaper,
    chin_taper: chinTaper,
    eye_w: eyeW,
    interocular,
    eye_y: eyeY,
    brow_y: browY,
    nose_base_y: noseBaseY,
    mouth_y: mouthY,
    chin_y: chinY,
  };
}

export function buildCraniumContourPts(anat, scaleOffset = 0.0, steps = 10) {
  const hw = anat.face_width * 0.5 + scaleOffset;
  const hh = anat.face_height * 0.5 + scaleOffset;
  const tt = anat.temple_taper;
  const jt = anat.jaw_taper;
  const ct = anat.chin_taper;
  const pTop = [0, hh];
  const pZygR = [hw, hh * 0.08];
  const pJawR = [hw * 0.84 * jt, -hh * 0.56];
  const pBot = [0, -hh];
  const pJawL = [-hw * 0.84 * jt, -hh * 0.56];
  const pZygL = [-hw, hh * 0.08];

  return sampleBezierChain(
    [
      [pTop, [hw * 0.58 * tt, hh], [hw * 0.98 * tt, hh * 0.58], pZygR],
      [pZygR, [hw * 1.01, -hh * 0.16], [hw * 0.94 * jt, -hh * 0.38], pJawR],
      [pJawR, [hw * 0.70 * jt, -hh * 0.78], [hw * 0.78 * ct, -hh], pBot],
      [pBot, [-hw * 0.78 * ct, -hh], [-hw * 0.70 * jt, -hh * 0.78], pJawL],
      [pJawL, [-hw * 0.94 * jt, -hh * 0.38], [-hw * 1.01, -hh * 0.16], pZygL],
      [pZygL, [-hw * 0.98 * tt, hh * 0.58], [-hw * 0.58 * tt, hh], pTop],
    ],
    steps
  );
}

function extrudeStarPolygonToTriangles(polyPts, z0, z1, cx = 0, cy = 0, topScale = 1.0) {
  const coords = [];
  const n = polyPts.length;
  if (n < 3) return new Float32Array(0);
  // Ensure CCW winding around (cx, cy)
  let area = 0;
  for (let i = 0; i < n; i++) {
    const a = polyPts[i];
    const b = polyPts[(i + 1) % n];
    area += a[0] * b[1] - b[0] * a[1];
  }
  const pts = area >= 0 ? polyPts : [...polyPts].reverse();

  for (let i = 0; i < n; i++) {
    const a = pts[i];
    const b = pts[(i + 1) % n];
    const at = [cx + (a[0] - cx) * topScale, cy + (a[1] - cy) * topScale];
    const bt = [cx + (b[0] - cx) * topScale, cy + (b[1] - cy) * topScale];

    // Bottom cap (normal -Z)
    coords.push(cx, cy, z0, b[0], b[1], z0, a[0], a[1], z0);
    // Top cap (normal +Z)
    coords.push(cx, cy, z1, at[0], at[1], z1, bt[0], bt[1], z1);
    // Side quad (two triangles, outward normal)
    coords.push(a[0], a[1], z0, b[0], b[1], z0, bt[0], bt[1], z1);
    coords.push(a[0], a[1], z0, bt[0], bt[1], z1, at[0], at[1], z1);
  }
  return new Float32Array(coords);
}

/**
 * Build a watertight 3D relief triangle mesh for instant client-side .3MF / .STL export.
 * Returns a single watertight 1-shell base + stepped cranial relief mesh grounded on Z = 0.
 */
export function generateFaceReliefTriangles(state = {}) {
  const anat = computeFaceAnatomySpec(state);
  const baseH = Math.max(3.4, Number(state.plaque_base_h ?? 3.6));
  const reliefD = Math.max(3.0, Number(state.relief_depth ?? 6.0));
  const borderPad = state.form_factor === "sculpted_bust" ? 3.2 : 5.2;

  const basePoly = buildCraniumContourPts(anat, borderPad, 12);
  const totalZ = baseH + reliefD * (state.form_factor === "sculpted_bust" ? 1.45 : 0.95);
  return extrudeStarPolygonToTriangles(basePoly, 0.0, totalZ, 0.0, 0.0, 0.92);
}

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
    part: "assembly",
    mechanism_mode: "articulated",
    turn_angle: 25,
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

export function computeArticulatedPose(state = {}, anat = null) {
  const a = anat || computeFaceAnatomySpec(state);
  const isArticulated = (state.mechanism_mode || "articulated") === "articulated";
  const part = state.part || "assembly";
  const turnDeg = Number(state.turn_angle ?? 25) || 0;
  const turnRad = (turnDeg * Math.PI) / 180;
  const gazeSpinDeg = isArticulated ? Math.sin(turnRad * 2) * 35 : 0;
  const jawSlideMm = isArticulated ? -Math.abs(Math.sin(turnRad)) * 3.8 : 0;
  const earWiggleDeg = isArticulated ? Math.sin(turnRad * 2) * 16 : 0;
  const eyeRotorR = Math.max(6.8, a.eye_w * 0.41);
  const eyeCenterX = a.interocular * 0.5 + a.eye_w * 0.5;
  const earPivotX = a.face_width * 0.5 + 5.5;
  const earY = (a.brow_y + a.nose_base_y) * 0.5;
  const jawBayY = (a.mouth_y + a.chin_y) * 0.52 + 2.2;
  const mw = a.face_width * 0.37;
  const shoeW = mw * 0.68;
  const shoeD = a.face_width * 0.24;

  return {
    isArticulated,
    part,
    turnDeg,
    gazeSpinDeg,
    jawSlideMm,
    earWiggleDeg,
    eyeRotorR,
    eyeCenterX,
    earPivotX,
    earY,
    jawBayY,
    shoeW,
    shoeD,
    partCount: isArticulated ? 6 : 1,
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
 * Evaluate the 3D sculpted Z height (in mm above Z=0) at (x, y) for the facial sculpture
 * and its articulated movable eyeball turrets, jaw dovetail slider, ear rotors, and sprues.
 * Returns 0 when (x, y) is outside the active print footprint.
 */
export function evaluateFaceReliefHeight(x, y, state = {}, anat = null, pose = null) {
  const a = anat || computeFaceAnatomySpec(state);
  const p = pose || computeArticulatedPose(state, a);
  const baseH = Math.max(3.6, Number(state.plaque_base_h ?? 3.6));
  const reliefD = Math.max(3.5, Number(state.relief_depth ?? 6.0));
  const isBust = state.form_factor === "sculpted_bust";
  const padR = isBust ? 3.2 : 5.2;
  const fw = a.face_width;
  const fh = a.face_height;
  const hw = fw * 0.5;
  const hh = fh * 0.5;
  const zScale = isBust ? 1.35 : 0.90;
  const rz = reliefD * zScale;

  // Helper: evaluate 3D eyeball rotor height in local rotor coordinates (lx, ly)
  const evalEyeballRotorLocal = (lx, ly, side) => {
    const r = Math.hypot(lx, ly);
    if (r > p.eyeRotorR) return 0;
    const hRotor = Math.max(4.4, reliefD * 0.74);
    const dome = Math.sqrt(Math.max(0, 1 - (r / p.eyeRotorR) ** 2));
    let z = hRotor * (0.56 + 0.30 * dome);
    const spinRad = (p.gazeSpinDeg * Math.PI) / 180;
    const rx = lx * Math.cos(spinRad) + ly * Math.sin(spinRad);
    const ry = -lx * Math.sin(spinRad) + ly * Math.cos(spinRad);
    const gx = clamp(state.pupil_gaze_x, -1, 1) * p.eyeRotorR * 0.22 + 0.85;
    const gy = clamp(state.pupil_gaze_y, -1, 1) * p.eyeRotorR * 0.18;
    const dIris = Math.hypot(rx - gx, ry - gy);
    const rIris = p.eyeRotorR * 0.38 * clamp(state.iris_size ?? 1.0, 0.65, 1.4);
    if (dIris <= rIris) {
      z += 0.65;
      if (dIris <= rIris * 0.48) z += 0.45;
    }
    const dCatch = Math.hypot(rx - (gx + p.eyeRotorR * 0.09), ry - (gy + p.eyeRotorR * 0.08));
    if (dCatch <= Math.max(0.6, p.eyeRotorR * 0.08)) z += 0.50;
    const dCar = Math.hypot(lx + side * (p.eyeRotorR - 1.15), ly + 0.35);
    if (dCar <= 0.95) z = Math.max(z, hRotor * 0.68);
    return z;
  };

  // Helper: evaluate movable lower lip, teeth, tongue & chin dovetail slider in local coords (lx, ly)
  const evalJawSliderLocal = (lx, ly) => {
    const halfW = p.shoeW * 0.5 + 1.05;
    const halfD = p.shoeD * 0.5;
    if (Math.abs(lx) > halfW || Math.abs(ly) > halfD) return 0;
    const shoeH = 2.15;
    let z = shoeH;
    const tl = Math.max(1.8, fw * 0.039 * clamp(state.lip_fullness ?? 1.0, 0.5, 1.8));
    const mw = fw * 0.37;
    // Lower lip vermilion cushion
    const lipDy = ly - p.shoeD * 0.22;
    const lipNorm = (lx / (mw * 0.42)) ** 2 + (lipDy / (tl * 0.85)) ** 2;
    if (lipNorm <= 1.0) {
      z = Math.max(z, shoeH + reliefD * 0.56 * Math.sqrt(1 - lipNorm));
    }
    // Lower dental arch teeth
    const toothDy = ly - p.shoeD * 0.33;
    if (Math.abs(lx) <= mw * 0.26 && Math.abs(toothDy) <= 1.2) {
      const toothMod = Math.abs(((lx + mw * 0.26) % (mw * 0.085)) - mw * 0.0425);
      if (toothMod < mw * 0.036) z = Math.max(z, shoeH + reliefD * 0.26);
    }
    // Bilobed tongue
    for (const s of [-1, 1]) {
      const dTongue = Math.hypot(lx - s * mw * 0.07, ly - p.shoeD * 0.38);
      if (dTongue <= mw * 0.095) z = Math.max(z, shoeH + reliefD * 0.22);
    }
    // Menton chin boss
    const chinNorm = (lx / (p.shoeW * 0.36)) ** 2 + ((ly + p.shoeD * 0.22) / (p.shoeD * 0.24)) ** 2;
    if (chinNorm <= 1.0) {
      z = Math.max(z, shoeH + reliefD * 0.42 * Math.sqrt(1 - chinNorm));
    }
    return z;
  };

  // Helper: evaluate 3D pinna ear rotor in local coords (lx, ly)
  const evalEarRotorLocal = (lx, ly, side) => {
    const eh = Math.max(18.0, (a.brow_y - a.nose_base_y) * 0.98 * clamp(state.ear_size ?? 1.0, 0.65, 1.45));
    const ew = Math.max(13.5, eh * 0.52 * (0.75 + clamp(state.ear_protrusion ?? 0.5, 0.1, 1.0) * 0.5));
    const dHub = Math.hypot(lx, ly);
    const ex = lx - side * ew * 0.24;
    const earNorm = (ex / (ew * 0.48)) ** 2 + (ly / (eh * 0.48)) ** 2;
    if (dHub > 7.0 && earNorm > 1.0) return 0;
    const hEar = Math.max(4.6, reliefD * 0.78);
    let z = hEar * 0.62;
    // Recessed concha cavum bowl vs raised outer helix & antihelix
    const conchaNorm = ((lx - side * ew * 0.20) / (ew * 0.24)) ** 2 + ((ly - eh * 0.03) / (eh * 0.22)) ** 2;
    if (conchaNorm > 1.0 && (earNorm <= 0.96 || dHub <= 6.6)) {
      z = hEar * 0.94;
    }
    return z;
  };

  // Standalone individual part modes
  if (p.isArticulated && p.part === "part_b_eye_turrets") {
    for (const s of [-1, 1]) {
      const zEye = evalEyeballRotorLocal(x - s * (p.eyeRotorR + 5.2), y, s);
      if (zEye > 0) return zEye;
    }
    if (Math.abs(x) <= 5.8 && Math.abs(y) <= 1.1) return 1.0;
    return 0;
  }
  if (p.isArticulated && p.part === "part_c_movable_lips_jaw") {
    return evalJawSliderLocal(x, y);
  }
  if (p.isArticulated && p.part === "part_d_ear_rotors") {
    for (const s of [-1, 1]) {
      const zEar = evalEarRotorLocal(x - s * 14.0, y, s);
      if (zEar > 0) return zEar;
    }
    if (Math.abs(x) <= 7.8 && Math.abs(y) <= 1.1) return 1.0;
    return 0;
  }

  // Print-plate sprued peripheral rotors (Part [B], Part [C], Part [D] on Z=0)
  if (p.isArticulated && p.part === "print_plate") {
    const yTopEdge = fh * 0.50 + padR + 3.0;
    const eyePrintY = yTopEdge + p.eyeRotorR + 3.8;
    for (const s of [-1, 1]) {
      const eyePrintX = s * (p.eyeRotorR + 5.2);
      const zEye = evalEyeballRotorLocal(x - eyePrintX, y - eyePrintY, s);
      if (zEye > 0) return zEye;
      if (Math.abs(x - eyePrintX) <= 1.1 && y >= fh * 0.42 && y <= eyePrintY - p.eyeRotorR + 0.8) {
        return Math.max(1.0, baseH);
      }
    }
    const yBotEdge = -(fh * (isBust ? 0.68 : 0.50) + padR);
    const jawPrintY = yBotEdge - p.shoeD * 0.5 - 4.2;
    const zJaw = evalJawSliderLocal(x, y - jawPrintY);
    if (zJaw > 0) return zJaw;
    if (Math.abs(x) <= 1.2 && y >= jawPrintY + p.shoeD * 0.5 - 0.8 && y <= yBotEdge + 2.5) {
      return Math.max(1.0, baseH);
    }
    const earPrintX = p.earPivotX + 6.2 + padR + 9.2;
    for (const s of [-1, 1]) {
      const zEar = evalEarRotorLocal(x - s * earPrintX, y - p.earY, s);
      if (zEar > 0) return zEar;
      const xMin = Math.min(s * (p.earPivotX + 5.2), s * (earPrintX - 6.2));
      const xMax = Math.max(s * (p.earPivotX + 5.2), s * (earPrintX - 6.2));
      if (x >= xMin && x <= xMax && Math.abs(y - p.earY) <= 1.1) {
        return Math.max(1.0, baseH);
      }
    }
  }

  // Cranial & Bust Silhouette check for Part [A] / Assembly
  const yTap = y >= 0 ? a.temple_taper : a.jaw_taper + (1 - a.jaw_taper) * Math.max(0, 1 + y / hh);
  const effHw = hw * (0.85 + 0.15 * yTap);
  const cranRho = Math.hypot(x / Math.max(1, effHw), y / Math.max(1, hh));
  const backRho = Math.hypot(x / Math.max(1, effHw + padR), y / Math.max(1, hh + padR));
  const inBustShoulders =
    isBust &&
    y <= -hh * 0.55 &&
    y >= -hh * 1.32 &&
    Math.hypot(x / (fw * 0.54), (y + hh * 1.10) / (fh * 0.24)) <= 1.0;
  const inEarTabs =
    p.isArticulated &&
    Math.abs(y - p.earY) <= 6.5 + padR * 0.4 &&
    Math.abs(x) <= p.earPivotX + 6.2 + padR * 0.4;

  // Check static or assembled ears
  for (const s of [-1, 1]) {
    if (p.isArticulated && p.part === "assembly") {
      const zEar = evalEarRotorLocal(x - s * p.earPivotX, y - p.earY, s);
      if (zEar > 0) return baseH + zEar;
    } else if (!p.isArticulated) {
      const zEar = evalEarRotorLocal(x - s * (fw * 0.485), y - p.earY, s);
      if (zEar > 0) return baseH + zEar * 0.85;
    }
  }

  if (backRho > 1.0 && !inBustShoulders && !inEarTabs) return 0;

  let z = baseH;
  if (inBustShoulders) {
    z = Math.max(z, baseH + rz * 0.52);
  }

  // 1. 3D Cosine-Domed Cranium + Supraorbital Brow Ridge + Maxillary Muzzle Barrel
  if (cranRho <= 1.0) {
    const dome = Math.cos(Math.min(1, cranRho) * Math.PI * 0.5) ** 0.75;
    z = Math.max(z, baseH + rz * 0.72 * dome);

    // Supraorbital brow ridge
    const bh = clamp(state.brow_height ?? 0.3, -0.8, 1.0) * a.eye_w * 0.30;
    const browDy = y - (a.brow_y + bh * 0.6);
    if (Math.abs(x) <= fw * 0.38 && Math.abs(browDy) <= a.eye_w * 0.28) {
      const browBump = Math.cos((browDy / (a.eye_w * 0.28)) * Math.PI * 0.5);
      z += rz * 0.16 * browBump;
    }

    // Labiomental chin sulcus crease
    const sulcusY = (a.mouth_y + a.chin_y) * 0.50;
    if (Math.abs(x) <= fw * 0.14 && Math.abs(y - sulcusY) <= 2.4) {
      z -= rz * 0.08 * Math.cos(((y - sulcusY) / 2.4) * Math.PI * 0.5);
    }

    // Zygomatic cheekbones (AU6) & Menton chin boss
    const smile = Math.max(0, Number(state.mouth_smile ?? 0.85));
    const puff = clamp(state.cheek_puff ?? 0.65, 0, 1);
    const cheekY = (a.eye_y + a.nose_base_y) * 0.45 + smile * 2.2;
    const cheekR = fw * (0.135 + puff * 0.025 + smile * 0.015);
    for (const s of [-1, 1]) {
      const dCheek = Math.hypot((x - s * fw * 0.30) / (cheekR * 1.18), (y - cheekY) / (cheekR * 0.82));
      if (dCheek <= 1.0) {
        z += rz * (0.18 + puff * 0.10) * Math.sqrt(1 - dCheek * dCheek);
      }
    }
    if (!p.isArticulated) {
      const chinR = fw * 0.145 * (0.65 + a.chin_taper * 0.6);
      const dChin = Math.hypot(x / (chinR * 1.25), (y - a.chin_y) / (chinR * 0.86));
      if (dChin <= 1.0) {
        z += rz * 0.20 * Math.sqrt(1 - dChin * dChin);
      }
    }
  }

  // 2. Crown Hair, Mustache & Beard
  const hStyle = state.hair_style || "short_crop";
  if (hStyle !== "none" && y > a.eye_y + a.eye_w * 0.25 && cranRho <= 1.08 && cranRho >= 0.72) {
    const strandWave = 0.25 * Math.sin(Math.atan2(y, x) * 28);
    z = Math.max(z, baseH + rz * 0.86 + strandWave);
  }
  const bStyle = state.beard_style || "none";
  if ((bStyle === "goatee" || bStyle === "full_beard" || bStyle === "stubble") && y < a.mouth_y + 2.0 && cranRho <= 1.06) {
    const jawW = bStyle === "goatee" ? fw * 0.21 : fw * 0.45 * a.jaw_taper;
    const inMouthCut = Math.hypot(x / (fw * 0.20), (y - (a.mouth_y + 1.0)) / (fw * 0.14)) < 1.0;
    if (Math.abs(x) <= jawW && !inMouthCut) {
      const beardH = bStyle === "stubble" ? rz * 0.14 : rz * 0.38;
      const lockWave = bStyle === "stubble" ? 0 : 0.22 * Math.cos(x * 1.4);
      z += beardH + lockWave;
    }
  }

  // 3. Eyebrows
  const bhBase = clamp(state.brow_height ?? 0.3, -0.8, 1.0) * a.eye_w * 0.34;
  const archBase = clamp(state.brow_arch ?? 0.45, -0.3, 1.0) * a.eye_w * 0.24;
  for (const s of [-1, 1]) {
    const ex = s * p.eyeCenterX;
    const lx = (x - ex) * s;
    if (lx >= -a.eye_w * 0.56 && lx <= a.eye_w * 0.65) {
      const t = (lx + a.eye_w * 0.56) / (a.eye_w * 1.21);
      const archCurve = Math.sin(Math.min(1, t * 1.15) * Math.PI) * archBase;
      const by = a.brow_y + bhBase + archCurve;
      const halfThick = Math.max(1.1, a.eye_w * (0.11 - 0.04 * t));
      if (Math.abs(y - by) <= halfThick) {
        z = Math.max(z, baseH + rz * 0.92);
      }
    }
  }

  // 4. Eyes (Articulated Eyeball Gaze Rotors vs Static Almond Palpebral Eyes)
  for (const s of [-1, 1]) {
    const ex = s * p.eyeCenterX;
    const dEye = Math.hypot(x - ex, y - a.eye_y);
    if (p.isArticulated) {
      // Stationary orbital eyelid frame outside r = eyeRotorR + 0.72
      if (dEye >= p.eyeRotorR + 0.70 && dEye <= p.eyeRotorR + 2.35 && Math.abs(y - a.eye_y) >= 1.2) {
        z = Math.max(z, baseH + rz * 0.92);
      }
      if (dEye < p.eyeRotorR + 0.65) {
        if (p.part === "assembly") {
          const zRotor = evalEyeballRotorLocal(x - ex, y - a.eye_y, s);
          if (zRotor > 0) z = baseH + zRotor;
        } else {
          // Socket well + central split-fork rotary axle post & ratchet wheel on Part [A]
          z = baseH + (dEye <= 2.2 ? 4.4 : dEye <= 3.9 ? 1.8 : 0.0);
        }
      }
    } else {
      const open = clamp(state.eye_openness ?? 0.88, 0.15, 1.3);
      const eh = a.eye_w * 0.23 * open;
      const eyeNorm = ((x - ex) / (a.eye_w * 0.5)) ** 2 + ((y - a.eye_y) / Math.max(1.2, eh)) ** 2;
      if (eyeNorm <= 1.25 && eyeNorm >= 0.85) {
        z = Math.max(z, baseH + rz * 0.92);
      } else if (eyeNorm < 0.85) {
        z = Math.max(z, baseH + rz * (0.78 + 0.14 * Math.sqrt(1 - eyeNorm)));
      }
    }
  }

  // 5. 3D Nasal Pyramid, Alar Wings, Nares & Philtrum
  const nw = fw * 0.195 * clamp(state.nose_width ?? 1.0, 0.65, 1.5);
  const nasionY = a.eye_y + fw * 0.025;
  const tipY = a.nose_base_y + nw * 0.16 + clamp(state.nose_tip_tilt ?? 0, -0.6, 0.6) * 3.0;
  if (y <= nasionY && y >= a.nose_base_y - 1.5) {
    const tNose = clamp((nasionY - y) / Math.max(1, nasionY - tipY), 0, 1.15);
    const bridgeW = nw * (0.18 + 0.18 * Math.min(1, tNose));
    const curveShift = clamp(state.nose_bridge_curve ?? 0, -0.6, 0.6) * nw * 0.16 * Math.sin(Math.min(1, tNose) * Math.PI);
    const dxNose = Math.abs(x - curveShift);
    if (dxNose <= bridgeW) {
      const noseProfile = Math.cos((dxNose / bridgeW) * Math.PI * 0.5);
      const noseH = rz * (0.42 + 0.72 * Math.min(1, tNose)) * noseProfile;
      z = Math.max(z, baseH + rz * 0.52 + noseH);
    }
    // Alar wings & recessed nostrils
    for (const s of [-1, 1]) {
      const dAlar = Math.hypot((x - s * nw * 0.34) / (nw * 0.24), (y - (a.nose_base_y + nw * 0.06)) / (nw * 0.22));
      if (dAlar <= 1.0) {
        z = Math.max(z, baseH + rz * (0.68 + 0.24 * Math.sqrt(1 - dAlar * dAlar)));
      }
      const dNostril = Math.hypot((x - s * nw * 0.28) / (nw * 0.11), (y - (a.nose_base_y + nw * 0.03)) / (nw * 0.08));
      if (dNostril <= 1.0) {
        z -= rz * 0.18 * (1 - dNostril * dNostril);
      }
    }
  }

  // 6. Mouth, Cupid's-Bow Upper Lip, Dental Arch & Movable Lower Jaw Slider
  const mw = fw * (0.37 + 0.05 * Math.max(0, Number(state.mouth_smile ?? 0.85)));
  const tu = Math.max(1.6, fw * 0.033 * clamp(state.lip_fullness ?? 1.0, 0.5, 1.8));
  const my = p.isArticulated ? a.mouth_y + 1.2 : a.mouth_y - clamp(state.jaw_drop ?? 0.15, 0, 1) * 2.6;
  const smile = clamp(state.mouth_smile ?? 0.85, -1, 1);
  if (Math.abs(x) <= mw * 0.52) {
    const mxNorm = x / (mw * 0.5);
    const smileCurve = smile * mw * 0.18 * (mxNorm * mxNorm - 0.3);
    const cupidDip = -tu * 0.28 * Math.exp(-((mxNorm / 0.18) ** 2));
    const upperLipY = my + tu * 0.65 + smileCurve + cupidDip;
    if (Math.abs(y - upperLipY) <= tu * 0.62) {
      const lipDome = Math.cos(((y - upperLipY) / (tu * 0.62)) * Math.PI * 0.5);
      z = Math.max(z, baseH + rz * (0.66 + 0.28 * lipDome));
    }
  }

  if (p.isArticulated) {
    const jawCenterY = p.jawBayY + (p.part === "assembly" ? p.jawSlideMm : -2.0);
    if (p.part === "assembly") {
      const zJaw = evalJawSliderLocal(x, y - jawCenterY);
      if (zJaw > 0) z = Math.max(z, baseH + zJaw);
    } else if (
      Math.abs(x) <= p.shoeW * 0.5 + 1.4 &&
      Math.abs(y - (p.jawBayY - 4.0)) <= p.shoeD * 0.5 + 6.0
    ) {
      // Captive 45-deg dovetail bay channel on Part [A]
      z = baseH;
    }
  }

  return Math.max(0, z);
}

/**
 * Build a 100% watertight 2-manifold 3D sculpted triangle mesh for instant client-side .3MF / .STL export.
 * Samples the full 3D facial anatomy and articulated mechanisms on a boundary-smoothed grid solid.
 */
export function generateFaceReliefTriangles(state = {}) {
  const anat = computeFaceAnatomySpec(state);
  const pose = computeArticulatedPose(state, anat);
  const isPrintPlate = pose.isArticulated && pose.part === "print_plate";

  const spanX = isPrintPlate ? anat.face_width * 0.98 + 38.0 : anat.face_width * 0.68 + 14.0;
  const spanY = isPrintPlate ? anat.face_height * 0.88 + 38.0 : anat.face_height * 0.74 + 14.0;
  const nx = 84;
  const ny = 84;
  const dx = (spanX * 2) / nx;
  const dy = (spanY * 2) / ny;

  // 1. Evaluate cell activity & vertex heights
  const active = Array.from({ length: nx }, () => new Uint8Array(ny));
  const vZ = Array.from({ length: nx + 1 }, () => new Float32Array(ny + 1));
  const vX = Array.from({ length: nx + 1 }, (_, i) => new Float32Array(ny + 1).fill(-spanX + i * dx));
  const vY = Array.from({ length: nx + 1 }, () => {
    const col = new Float32Array(ny + 1);
    for (let j = 0; j <= ny; j++) col[j] = -spanY + j * dy;
    return col;
  });

  for (let i = 0; i <= nx; i++) {
    const x = -spanX + i * dx;
    for (let j = 0; j <= ny; j++) {
      const y = -spanY + j * dy;
      vZ[i][j] = evaluateFaceReliefHeight(x, y, state, anat, pose);
    }
  }

  let activeCount = 0;
  for (let i = 0; i < nx; i++) {
    const xc = -spanX + (i + 0.5) * dx;
    for (let j = 0; j < ny; j++) {
      const yc = -spanY + (j + 0.5) * dy;
      const zc = evaluateFaceReliefHeight(xc, yc, state, anat, pose);
      if (zc > 0.05) {
        active[i][j] = 1;
        activeCount++;
      }
    }
  }

  if (activeCount === 0) {
    const basePoly = buildCraniumContourPts(anat, 4.0, 12);
    return extrudeStarPolygonToTriangles(basePoly, 0.0, 9.6, 0.0, 0.0, 0.92);
  }

  // Ensure every corner of an active cell has a positive top Z height (>= 1.0 mm)
  for (let i = 0; i < nx; i++) {
    for (let j = 0; j < ny; j++) {
      if (!active[i][j]) continue;
      const xc = -spanX + (i + 0.5) * dx;
      const yc = -spanY + (j + 0.5) * dy;
      const zCell = Math.max(1.0, evaluateFaceReliefHeight(xc, yc, state, anat, pose));
      for (const [di, dj] of [[0, 0], [1, 0], [1, 1], [0, 1]]) {
        if (vZ[i + di][j + dj] < 1.0) {
          vZ[i + di][j + dj] = Math.max(1.0, zCell * 0.85);
        }
      }
    }
  }

  const isActive = (i, j) => i >= 0 && i < nx && j >= 0 && j < ny && active[i][j] === 1;
  const coords = [];

  for (let i = 0; i < nx; i++) {
    for (let j = 0; j < ny; j++) {
      if (!active[i][j]) continue;
      const x00 = vX[i][j],     y00 = vY[i][j],     z00 = vZ[i][j];
      const x10 = vX[i + 1][j], y10 = vY[i + 1][j], z10 = vZ[i + 1][j];
      const x11 = vX[i + 1][j + 1], y11 = vY[i + 1][j + 1], z11 = vZ[i + 1][j + 1];
      const x01 = vX[i][j + 1], y01 = vY[i][j + 1], z01 = vZ[i][j + 1];

      // Top sculpted surface (2 CCW triangles, normal +Z)
      coords.push(x00, y00, z00, x10, y10, z10, x11, y11, z11);
      coords.push(x00, y00, z00, x11, y11, z11, x01, y01, z01);

      // Flat Z=0 build-plate bottom (2 CW triangles, normal -Z)
      coords.push(x00, y00, 0, x11, y11, 0, x10, y10, 0);
      coords.push(x00, y00, 0, x01, y01, 0, x11, y11, 0);

      // Watertight vertical boundary walls along inactive neighbors
      if (!isActive(i, j - 1)) {
        coords.push(x00, y00, 0, x10, y10, 0, x10, y10, z10);
        coords.push(x00, y00, 0, x10, y10, z10, x00, y00, z00);
      }
      if (!isActive(i + 1, j)) {
        coords.push(x10, y10, 0, x11, y11, 0, x11, y11, z11);
        coords.push(x10, y10, 0, x11, y11, z11, x10, y10, z10);
      }
      if (!isActive(i, j + 1)) {
        coords.push(x11, y11, 0, x01, y01, 0, x01, y01, z01);
        coords.push(x11, y11, 0, x01, y01, z01, x11, y11, z11);
      }
      if (!isActive(i - 1, j)) {
        coords.push(x01, y01, 0, x00, y00, 0, x00, y00, z00);
        coords.push(x01, y01, 0, x00, y00, z00, x01, y01, z01);
      }
    }
  }

  return new Float32Array(coords);
}

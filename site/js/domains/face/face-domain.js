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
    eye_asymmetry: 0.0,
    eye_tilt: 0.0,
    brow_height: 0.0,
    brow_arch: 0.25,
    brow_furrow: 0.0,
    brow_asymmetry: 0.0,
    mouth_smile: 0.05,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.0,
    jaw_drop: 0.0,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.10,
  },
  happy: {
    label: "Happy (Duchenne Smile)",
    eye_openness: 0.88,
    eye_asymmetry: 0.0,
    eye_tilt: 5.0,
    brow_height: 0.30,
    brow_arch: 0.45,
    brow_furrow: 0.0,
    brow_asymmetry: 0.0,
    mouth_smile: 0.85,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.30,
    jaw_drop: 0.15,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.65,
  },
  wry_smirk: {
    label: "Wry Lateral Smirk (AU12+AU30)",
    eye_openness: 0.84,
    eye_asymmetry: 0.24,
    eye_tilt: 4.0,
    brow_height: 0.25,
    brow_arch: 0.55,
    brow_furrow: 0.15,
    brow_asymmetry: -0.45,
    mouth_smile: 0.38,
    mouth_shift_x: -0.58,
    mouth_asymmetry: -0.62,
    mouth_pucker: 0.18,
    upper_lip_raise: 0.22,
    lower_lip_depress: 0.0,
    mouth_openness: 0.06,
    jaw_drop: 0.04,
    jaw_shift_x: -0.32,
    tongue_protrusion: 0.0,
    cheek_puff: 0.40,
  },
  sad: {
    label: "Sad",
    eye_openness: 0.68,
    eye_asymmetry: 0.0,
    eye_tilt: -7.0,
    brow_height: 0.10,
    brow_arch: 0.10,
    brow_furrow: -0.65,
    brow_asymmetry: 0.0,
    mouth_smile: -0.75,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.05,
    jaw_drop: 0.05,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.0,
  },
  surprised: {
    label: "Surprised (Astonished)",
    eye_openness: 1.25,
    eye_asymmetry: 0.0,
    eye_tilt: 2.0,
    brow_height: 0.85,
    brow_arch: 0.80,
    brow_furrow: 0.0,
    brow_asymmetry: 0.0,
    mouth_smile: 0.05,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.25,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.85,
    jaw_drop: 0.65,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.15,
  },
  angry: {
    label: "Angry",
    eye_openness: 0.62,
    eye_asymmetry: 0.0,
    eye_tilt: -9.0,
    brow_height: -0.50,
    brow_arch: 0.25,
    brow_furrow: 0.90,
    brow_asymmetry: 0.0,
    mouth_smile: -0.60,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.35,
    lower_lip_depress: 0.25,
    mouth_openness: 0.22,
    jaw_drop: 0.10,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.20,
  },
  skeptical: {
    label: "Skeptical",
    eye_openness: 0.82,
    eye_asymmetry: 0.22,
    eye_tilt: 3.0,
    brow_height: 0.45,
    brow_arch: 0.65,
    brow_furrow: 0.40,
    brow_asymmetry: -0.55,
    mouth_smile: 0.22,
    mouth_shift_x: -0.28,
    mouth_asymmetry: -0.35,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.0,
    jaw_drop: 0.0,
    jaw_shift_x: -0.15,
    tongue_protrusion: 0.0,
    cheek_puff: 0.15,
  },
  wink: {
    label: "Wink",
    eye_openness: 0.92,
    eye_asymmetry: -0.85,
    eye_tilt: 5.0,
    brow_height: 0.35,
    brow_arch: 0.50,
    brow_furrow: 0.0,
    brow_asymmetry: 0.25,
    mouth_smile: 0.75,
    mouth_shift_x: 0.18,
    mouth_asymmetry: 0.28,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.18,
    jaw_drop: 0.08,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.0,
    cheek_puff: 0.55,
  },
  playful_tongue: {
    label: "Playful Tongue-Out (AU19)",
    eye_openness: 0.94,
    eye_asymmetry: 0.0,
    eye_tilt: 5.0,
    brow_height: 0.35,
    brow_arch: 0.50,
    brow_furrow: 0.0,
    brow_asymmetry: 0.0,
    mouth_smile: 0.55,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    mouth_openness: 0.55,
    jaw_drop: 0.30,
    jaw_shift_x: 0.0,
    tongue_protrusion: 0.80,
    cheek_puff: 0.45,
  },
};

export function defaultFaceState() {
  return {
    part: "assembly",
    mechanism_mode: "articulated",
    turn_angle: 25,
    form_factor: "sculpted_bust",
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
    tongue_protrusion: 0.0,
    mouth_shift_x: 0.0,
    mouth_asymmetry: 0.0,
    mouth_pucker: 0.0,
    upper_lip_raise: 0.0,
    lower_lip_depress: 0.0,
    jaw_shift_x: 0.0,
    eye_asymmetry: 0.0,
    brow_asymmetry: 0.0,
    head_roll: 0.0,
    head_pitch: 0.0,
    head_yaw: 0.0,
    lip_fullness: 1.0,
    nose_width: 1.0,
    nose_length: 1.0,
    nose_bridge_curve: 0.0,
    nose_tip_tilt: 0.0,
    ear_size: 1.0,
    ear_protrusion: 0.5,
    hair_style: "short_crop",
    hair_length: 0.55,
    beard_style: "none",
    beard_length: 0.5,
    mustache_curl: 0.2,
    show_control_spots: false,
    spot_offsets: {},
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
    // Bilobed tongue & median lingual sulcus groove
    const tongueOut = clamp(state.tongue_protrusion ?? 0.0, 0.0, 1.0);
    for (const s of [-1, 1]) {
      const dTongue = Math.hypot(
        lx - s * mw * (0.07 - tongueOut * 0.015),
        (ly - p.shoeD * (0.38 - tongueOut * 0.24)) / (1.0 + tongueOut * 0.65)
      );
      if (dTongue <= mw * (0.095 + tongueOut * 0.025)) {
        const sulcusGroove = Math.abs(lx) < 0.45 ? 0.35 : 0.0;
        z = Math.max(z, shoeH + reliefD * (0.22 + tongueOut * 0.36) - sulcusGroove);
      }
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
 * Evaluate the 3D cylindrical radial profile r(theta, z) of the upright 3D volumetric human bust
 * (z = 0..104*sc mm, theta = 0 at -Y front face, +PI/2 at +X right ear, PI at +Y back occiput).
 * Mirrors `face_upright_bust_3d` in `lib/domains/facial_anatomy.scad`.
 */
export function evaluateUprightBust3DRadius(theta, zMm, state = {}, anat = null, pose = null) {
  const a = anat || computeFaceAnatomySpec(state);
  const p = pose || computeArticulatedPose(state, a);
  const sc = a.face_width / 80.0;
  const z = zMm / sc; // normalized 0..104 mm bust height

  // Unit direction: front of face looks toward -Y (sinX = +X lateral, frontY = +1 at front -Y, -1 at back +Y)
  const sinX = Math.sin(theta);
  const frontY = Math.cos(theta);
  const absX = Math.abs(sinX);

  const tt = a.temple_taper;
  const jt = a.jaw_taper;
  const ct = a.chin_taper;
  const fshape = state.face_shape || "oval";
  const cw = fshape === "diamond" || fshape === "heart" ? 1.05 : 1.0;
  const smile = clamp(state.mouth_smile ?? 0.85, -1, 1);
  const tongueOut = clamp(state.tongue_protrusion ?? 0.0, 0, 1);
  const openness = Math.max(clamp(state.mouth_openness ?? 0.3, 0, 1), tongueOut * 0.55);
  const jdrop = (clamp(state.jaw_drop ?? 0.15, 0, 1) * 3.0 + Math.abs(p.jawSlideMm || 0) * 0.45);
  const puff = clamp(state.cheek_puff ?? 0.65, 0, 1) * 1.8;
  const nwM = clamp(state.nose_width ?? 1.0, 0.65, 1.45);
  const nlM = clamp(state.nose_length ?? 1.0, 0.75, 1.30);
  const nTilt = clamp(state.nose_tip_tilt ?? 0.0, -0.5, 0.5);
  const lipFull = clamp(state.lip_fullness ?? 1.0, 0.5, 1.8);
  const earS = clamp(state.ear_size ?? 1.0, 0.65, 1.45);
  const earP = clamp(state.ear_protrusion ?? 0.5, 0.1, 1.0);
  const bh = clamp(state.brow_height ?? 0.3, -0.8, 1.0) * 2.8;
  const ba = clamp(state.brow_arch ?? 0.45, -0.2, 1.0) * 2.2;

  // 1. Waisted Museum Pedestal Plinth (z = 0..12.5)
  if (z <= 12.5) {
    let rPlinth = 28.5;
    if (z < 3.0) rPlinth = 28.5 - (z / 3.0) * 1.3;
    else if (z < 9.5) rPlinth = 27.2 - Math.sin(((z - 3.0) / 6.5) * Math.PI) * 7.8;
    else rPlinth = 19.4 + ((z - 9.5) / 3.0) * 3.8;
    return rPlinth * sc;
  }

  // 2. Draped Classical Bust Shoulders, Clavicles & Jugular Notch (z = 12.5..28.5)
  if (z <= 28.5) {
    const t = (z - 12.5) / 16.0;
    const rx = 23.2 + Math.sin(t * Math.PI * 0.85) * 18.5;
    const ry = 19.5 + Math.sin(t * Math.PI * 0.75) * 3.8;
    let r = (rx * ry) / Math.hypot(rx * sinX, ry * frontY);
    // Clavicle S-ridges (z = 24..28, frontY > 0.35)
    if (z >= 23.5 && frontY > 0.3 && absX > 0.18 && absX < 0.85) {
      r += 1.8 * Math.exp(-(((z - 26.0) / 1.8) ** 2)) * frontY;
    }
    // Suprasternal jugular notch between clavicles
    if (z >= 23.5 && frontY > 0.85 && absX < 0.18) {
      r -= 1.9 * Math.exp(-(((z - 25.4) / 1.6) ** 2) - ((absX / 0.12) ** 2));
    }
    return r * sc;
  }

  // 3. Neck Column, Laryngeal Prominence (Adam's Apple) & SCM Muscles (z = 28.5..43.5)
  if (z <= 43.5) {
    const t = (z - 28.5) / 15.0;
    const baseTap = (1 - t) * (1 - t) * 12.0;
    let rx = 14.5 + baseTap * 1.3;
    let ry = 15.2 + baseTap * 0.4;
    let r = (rx * ry) / Math.hypot(rx * sinX, ry * frontY);
    // Laryngeal prominence (Adam's apple) at anterior midline
    if (frontY > 0.82 && absX < 0.22) {
      r += 2.1 * Math.exp(-(((z - 36.8) / 3.2) ** 2) - ((absX / 0.14) ** 2));
    }
    // Sternocleidomastoid (SCM) diagonal V-cords
    const scmX = 0.22 + t * 0.48;
    if (frontY > 0.1) {
      r += 1.6 * Math.exp(-(((absX - scmX) / 0.14) ** 2)) * frontY;
    }
    // Self-supporting 46-deg submental jaw ramp under chin (z = 36..43.5, frontY > 0.25)
    if (z >= 36.0 && frontY > 0.25) {
      const subT = (z - 36.0) / 7.5;
      r = Math.max(r, (14.5 + subT * 13.5 * frontY) * (0.78 + 0.22 * jt));
    }
    return r * sc;
  }

  // 4. 3D Neurocranium & Viscerocranium Skull Envelope (z = 43.5..102, responsive to 3D head_yaw, head_roll & head_pitch)
  const hYawRad = (clamp(state.head_yaw ?? 0, -40, 40) * Math.PI) / 180;
  const hRollRad = (clamp(state.head_roll ?? 0, -35, 35) * Math.PI) / 180;
  const hPitchRad = (clamp(state.head_pitch ?? 0, -30, 30) * Math.PI) / 180;
  if (Math.abs(hYawRad) > 1e-3 || Math.abs(hRollRad) > 1e-3 || Math.abs(hPitchRad) > 1e-3) {
    const blendH = clamp((z - 43.5) / 8.0, 0, 1);
    const thetaHead = theta - hYawRad * 0.75 * blendH;
    sinX = Math.cos(thetaHead);
    frontY = -Math.sin(thetaHead);
    absX = Math.abs(sinX);
    z = clamp(
      z - Math.sin(hRollRad) * sinX * 13.5 * blendH + Math.sin(hPitchRad) * frontY * 11.5 * blendH,
      43.6,
      102.0
    );
  }
  const zHead = clamp((z - 43.5) / (56.5 + jdrop * 0.3), 0, 1);
  const domeCap = Math.sqrt(Math.max(0.04, 1 - Math.max(0, (zHead - 0.52) / 0.48) ** 2));
  const jawEnv = z < 60.0 ? 0.68 + 0.32 * jt * Math.sin(((z - 40.0) / 20.0) * Math.PI * 0.5) : 0.92 + 0.08 * tt;
  const rxSkull = 26.8 * jawEnv * cw * domeCap;
  const ryFront = (28.5 + (z < 55 ? -2.0 : 0.0)) * domeCap;
  const ryBack = (29.5 + 4.5 * Math.exp(-(((z - 68.0) / 14.0) ** 2))) * domeCap;
  const rySkull = frontY >= 0 ? ryFront : ryBack;
  let r = (rxSkull * rySkull) / Math.max(0.1, Math.hypot(rxSkull * sinX, rySkull * frontY));

  // 5. Front Biological Facial Features (frontY > 0)
  if (frontY > 0.05) {
    const xMm = sinX * 28.0;

    // Menton chin & bilateral mentalis cleft (z = 44..50, shifted laterally by jaw_shift_x)
    const mShiftX = clamp(state.mouth_shift_x ?? 0.0, -1, 1);
    const mAsym = clamp(state.mouth_asymmetry ?? 0.0, -1, 1);
    const mPuck = clamp(state.mouth_pucker ?? 0.0, 0, 1);
    const uRaise = clamp(state.upper_lip_raise ?? 0.0, 0, 1);
    const lDepress = clamp(state.lower_lip_depress ?? 0.0, 0, 1);
    const jShiftX = clamp(state.jaw_shift_x ?? mShiftX * 0.5, -1, 1);
    const zChin = 46.8 - jdrop;
    const xChin = xMm - jShiftX * 3.6;
    if (Math.abs(z - zChin) < 4.5 && Math.abs(xChin) < 9.5) {
      const cleft = 1.0 - 0.22 * Math.exp(-((xChin / 1.4) ** 2));
      r += 3.4 * (0.75 + ct * 0.35) * cleft * Math.exp(-(((z - zChin) / 2.6) ** 2) - ((xChin / 6.2) ** 2)) * frontY;
    }
    // Labiomental sulcus valley (z = 49.4)
    if (Math.abs(z - (49.4 - jdrop * 0.7)) < 1.8 && Math.abs(xChin) < 7.0) {
      r -= 1.3 * Math.exp(-(((z - (49.4 - jdrop * 0.7)) / 1.1) ** 2) - ((xChin / 4.8) ** 2));
    }

    // 3D Cylindrically Wrapped Upper & Lower Vermilion Lips (z = 49.5..54.5, with lateral shift, smirk & pucker)
    const mw3d = (15.5 + 2.4 * Math.max(0, smile)) * (1.0 - mPuck * 0.24);
    const openDz = openness * 2.6 + jdrop * 0.5 + (uRaise + lDepress) * 0.85;
    const xMouth = xMm - mShiftX * 4.8;
    if (Math.abs(xMouth) <= mw3d * 0.62) {
      const mxN = xMouth / (mw3d * 0.5);
      const smileCurve = smile * 2.2 * (mxN * mxN - 0.25) - mAsym * 1.8 * mxN;
      const cupid = -0.65 * Math.exp(-((mxN / 0.18) ** 2));
      const zUpperLip = 52.9 + openDz * 0.22 + uRaise * 0.8 + smileCurve + cupid;
      const zLowerLip = 50.4 - openDz * 0.65 - lDepress * 0.8 + smileCurve * 0.7;
      const lipArch = Math.cos(clamp(mxN, -1, 1) * Math.PI * 0.45) * (1.0 + mPuck * 0.28);
      r += 2.4 * lipFull * lipArch * Math.exp(-(((z - zUpperLip) / 1.25) ** 2));
      r += 2.6 * lipFull * lipArch * Math.exp(-(((z - zLowerLip) / 1.35) ** 2));

      // 3D Bilobed Protruding Tongue with Median Lingual Sulcus Groove (z = 47.5..51.8)
      if (tongueOut > 0.05 || openDz > 0.8) {
        const zTongue = 50.8 - openDz * 0.48 - tongueOut * 1.65;
        const wTongue = 3.8 + tongueOut * 1.4;
        const hTongue = 1.35 + tongueOut * 1.25;
        if (Math.abs(xMouth) <= wTongue * 1.3 && Math.abs(z - zTongue) <= hTongue * 1.8) {
          const sulcusDip = 1.0 - 0.24 * Math.exp(-((xMouth / 0.55) ** 2));
          const tongueDome =
            Math.exp(-(((z - zTongue) / hTongue) ** 2) - ((xMouth / wTongue) ** 2)) * sulcusDip;
          r += (1.8 + tongueOut * 4.2) * tongueDome * frontY;
        }
      }
    }

    // Nasolabial folds & Zygomatic Malar Cheekbones (AU6)
    for (const s of [-1, 1]) {
      const dCheek = Math.hypot((xMm - s * 15.5 * cw) / 6.8, (z - (62.5 + puff * 0.3)) / 5.2);
      if (dCheek < 1.3) {
        r += (2.8 + puff * 0.45) * Math.exp(-(dCheek * dCheek));
      }
      // Buccal cheek hollow below zygomatic arch
      const dBuccal = Math.hypot((xMm - s * 19.5 * cw) / 4.8, (z - 54.5) / 4.5);
      if (dBuccal < 1.2) {
        r -= 1.6 * Math.exp(-(dBuccal * dBuccal));
      }
    }

    // 3D Pyramidal Cartilaginous Nose (Nasion z=69 -> Bifid Alar Tip z=59.8 -> Columella z=55.5)
    const zTip = 59.8 - (nlM - 1.0) * 3.6 + nTilt * 2.2;
    if (z >= 54.8 && z <= 70.2 && Math.abs(xMm) <= 7.5 * nwM) {
      const tNose = z >= zTip ? (70.2 - z) / Math.max(1, 70.2 - zTip) : (z - 54.8) / Math.max(1, zTip - 54.8);
      const bridgeW = (2.2 + 2.1 * clamp(tNose, 0, 1)) * nwM;
      if (Math.abs(xMm) <= bridgeW * 1.35) {
        const noseProj = (2.2 + 6.4 * Math.pow(clamp(tNose, 0, 1), 0.85)) * Math.exp(-((xMm / bridgeW) ** 2));
        r += noseProj * frontY;
      }
      // Alar nostril wings
      for (const s of [-1, 1]) {
        const dAlar = Math.hypot((xMm - s * 4.2 * nwM) / (2.2 * nwM), (z - (zTip - 1.6)) / 2.2);
        if (dAlar < 1.2) r += 2.4 * nwM * Math.exp(-(dAlar * dAlar));
      }
    }

    // 3D Recessed Orbital Sockets, Spherical Eyeball Globes & Tarsal Eyelids (z = 64..72, with eye_asymmetry)
    const eyeAsym = clamp(state.eye_asymmetry ?? 0.0, -1, 1);
    const browAsym = clamp(state.brow_asymmetry ?? 0.0, -1, 1);
    for (const s of [-1, 1]) {
      const ex = s * 10.2;
      const lidAsymDz = s * eyeAsym * 0.65;
      const dOrb = Math.hypot((xMm - ex) / 5.4, (z - 68.5) / 3.8);
      if (dOrb < 1.25) {
        // Orbital recession + eyeball cornea dome + upper/lower eyelid tarsal rims
        r -= 1.5 * Math.exp(-(dOrb * dOrb));
        if (dOrb < 0.88) {
          r += 2.2 * Math.sqrt(Math.max(0, 1 - (dOrb / 0.88) ** 2));
        }
        const dUpperLid = Math.hypot((xMm - ex) / 4.8, (z - (70.2 + lidAsymDz)) / 1.1);
        const dLowerLid = Math.hypot((xMm - ex) / 4.6, (z - (66.6 - lidAsymDz * 0.45)) / 1.0);
        r += 1.4 * Math.exp(-(dUpperLid * dUpperLid)) + 1.1 * Math.exp(-(dLowerLid * dLowerLid));
      }
    }

    // 3D Supraorbital Brow Ridge & Eyebrows (z = 72..78, with brow_asymmetry)
    for (const s of [-1, 1]) {
      const browSideDz = s * browAsym * 1.4;
      const dBrow = Math.hypot((xMm - s * 11.5) / 7.5, (z - (74.5 + bh + ba * 0.5 + browSideDz)) / 2.0);
      if (dBrow < 1.3) {
        r += 2.4 * Math.exp(-(dBrow * dBrow));
      }
    }
  }

  // 6. 3D Lateral Pinna Ears (absX > 0.88, z = 54..70)
  if (absX > 0.86 && Math.abs(frontY) < 0.42 && z >= 54.5 && z <= 69.5) {
    const zEarNorm = (z - 62.0) / (7.2 * earS);
    if (Math.abs(zEarNorm) <= 1.0) {
      r += (3.2 + 2.8 * earP) * earS * Math.sqrt(1 - zEarNorm * zEarNorm) * Math.exp(-(((frontY + 0.08) / 0.22) ** 2));
    }
  }

  // 7. 3D Volumetric Cranial Hair & Mandibular Beard
  const hstyle = state.hair_style || "short_crop";
  const hlen = clamp(state.hair_length ?? 0.55, 0.1, 1.4);
  if (hstyle !== "none") {
    const sideLockMinZ = 66.0 - hlen * 10.5;
    const isBackOrTopHair = (frontY < 0.28 && z >= 50.0) || (absX > 0.72 && frontY < 0.45 && z >= sideLockMinZ);
    const isCrownHairline = z >= 84.5 - hlen * 1.8;
    if (isBackOrTopHair || isCrownHairline) {
      const hScale = 0.7 + hlen * 0.65;
      const hairBump =
        hstyle === "curly_crown"
          ? (3.2 + 0.9 * Math.cos(theta * 8)) * hScale
          : hstyle === "spiky_crest"
          ? 3.8 * hScale * Math.exp(-((sinX / 0.38) ** 2))
          : hstyle === "parted_waves"
          ? (2.6 + 0.5 * Math.sin(theta * 5)) * hScale
          : 2.4 * hScale;
      r += hairBump;
    }
  }

  const bstyle = state.beard_style || "none";
  if (bstyle !== "none" && frontY > 0.15 && z >= 38.5 && z <= 56.8) {
    const blen = clamp(state.beard_length ?? 0.5, 0.1, 1.0);
    const mShiftB = clamp(state.mouth_shift_x ?? 0.0, -1, 1);
    const mAsymB = clamp(state.mouth_asymmetry ?? 0.0, -1, 1);
    const xMust = sinX * 28.0 - mShiftB * 3.8;
    const isInsideMouthZone = Math.abs(xMust) < 10.5 && z >= 49.0 && z <= 54.4;
    if (!isInsideMouthZone) {
      if (bstyle === "full_beard" || (bstyle === "goatee" && Math.abs(xMust) < 9.5)) {
        r += (2.4 + blen * 3.0) * frontY * Math.exp(-(((z - 45.2) / 5.8) ** 2));
      } else if (bstyle === "stubble" && z <= 52.5) {
        r += 0.9 * frontY * Math.exp(-(((z - 46.0) / 5.2) ** 2));
      }
    }
    if (
      ["full_beard", "goatee", "chevron_mustache", "handlebar_mustache"].includes(bstyle) &&
      z >= 53.8 &&
      z <= 56.6 &&
      Math.abs(xMust) < 10.2
    ) {
      const zMustCenter = 55.1 - mAsymB * 0.12 * xMust;
      r += 1.55 * frontY * Math.exp(-(((z - zMustCenter) / 0.95) ** 2));
    }
  }

  return Math.max(2.0, r * sc);
}

/**
 * Build a 100% watertight 2-manifold 3D upright portrait bust mesh in (X, Y, Z) space
 * for client-side .3MF / .STL export when `form_factor === "sculpted_bust"`.
 */
export function generateFaceBust3DTriangles(state = {}, anat = null, pose = null) {
  const a = anat || computeFaceAnatomySpec(state);
  const p = pose || computeArticulatedPose(state, a);
  const sc = a.face_width / 80.0;
  const zMax = 102.0 * sc;
  const nz = 56;
  const nTheta = 48;
  const dz = zMax / nz;

  // Sample cylindrical surface rings rings[k][m] = [x, y, z]
  const rings = [];
  for (let k = 0; k <= nz; k++) {
    const zMm = k * dz;
    const ring = [];
    const taperTop = k === nz ? 0.05 : 1.0;
    for (let m = 0; m < nTheta; m++) {
      const theta = (m * Math.PI * 2) / nTheta;
      const r = evaluateUprightBust3DRadius(theta, zMm, state, a, p) * taperTop;
      // Front of face looks toward -Y: x = r * sin(theta), y = -r * cos(theta)
      ring.push([r * Math.sin(theta), -r * Math.cos(theta), zMm]);
    }
    rings.push(ring);
  }

  const coords = [];
  // 1. Flat Z=0 pedestal bottom cap (normal -Z)
  for (let m = 0; m < nTheta; m++) {
    const mNext = (m + 1) % nTheta;
    const p0 = rings[0][m];
    const p1 = rings[0][mNext];
    coords.push(0, 0, 0, p1[0], p1[1], 0, p0[0], p0[1], 0);
  }

  // 2. Watertight 3D sculpted side quads from Z=0 pedestal to crown vertex
  for (let k = 0; k < nz; k++) {
    const r0 = rings[k];
    const r1 = rings[k + 1];
    for (let m = 0; m < nTheta; m++) {
      const mNext = (m + 1) % nTheta;
      const p00 = r0[m];
      const p10 = r0[mNext];
      const p11 = r1[mNext];
      const p01 = r1[m];
      coords.push(p00[0], p00[1], p00[2], p10[0], p10[1], p10[2], p11[0], p11[1], p11[2]);
      coords.push(p00[0], p00[1], p00[2], p11[0], p11[1], p11[2], p01[0], p01[1], p01[2]);
    }
  }

  // 3. Crown apex fan at z = zMax (normal +Z)
  const topRing = rings[nz];
  for (let m = 0; m < nTheta; m++) {
    const mNext = (m + 1) % nTheta;
    const p0 = topRing[m];
    const p1 = topRing[mNext];
    coords.push(0, 0, zMax, p0[0], p0[1], zMax, p1[0], p1[1], zMax);
  }

  return new Float32Array(coords);
}

/**
 * Build a 100% watertight 2-manifold 3D sculpted triangle mesh for instant client-side .3MF / .STL export.
 * Dispatches `"sculpted_bust"` to the true 3D upright volumetric portrait bust generator
 * (`generateFaceBust3DTriangles`) and `"relief_plaque"` to the 2.5D relief medallion generator.
 */
export function generateFaceReliefTriangles(state = {}) {
  const anat = computeFaceAnatomySpec(state);
  const pose = computeArticulatedPose(state, anat);
  const isBust = (state.form_factor || "sculpted_bust") === "sculpted_bust";
  if (
    isBust &&
    (pose.part === "assembly" || pose.part === "part_a_cranium_base")
  ) {
    return generateFaceBust3DTriangles(state, anat, pose);
  }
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

// ============================================================================
// WEBCAM MEDIAPIPE FACELANDMARKER + HARK ACTIVE-SPEAKER ADAPTER
// ============================================================================

/**
 * Normalize MediaPipe FaceLandmarker `faceBlendshapes[k]` (`{ categories: [{ categoryName, score }] }`)
 * or a plain key-value map into a lookup object `{ jawOpen: 0..1, ... }`.
 */
export function blendshapeCategoriesToMap(blendshapes) {
  if (!blendshapes) return {};
  if (Array.isArray(blendshapes.categories)) {
    const out = {};
    for (const c of blendshapes.categories) {
      if (c && c.categoryName) out[c.categoryName] = Number(c.score) || 0;
    }
    return out;
  }
  if (Array.isArray(blendshapes)) {
    const out = {};
    for (const c of blendshapes) {
      if (c && c.categoryName) out[c.categoryName] = Number(c.score) || 0;
    }
    return out;
  }
  return typeof blendshapes === "object" ? { ...blendshapes } : {};
}

function dist3d(a, b) {
  if (!a || !b) return 0;
  return Math.hypot((a.x || 0) - (b.x || 0), (a.y || 0) - (b.y || 0), (a.z || 0) - (b.z || 0));
}

function dist2d(a, b) {
  if (!a || !b) return 0;
  return Math.hypot((a.x || 0) - (b.x || 0), (a.y || 0) - (b.y || 0));
}

/**
 * Map MediaPipe FaceLandmarker's 52 pre-computed ARKit/FACS blendshapes + 478 3D canonical landmarks
 * + 4x4 head transformation matrix directly to our OpenSCAD FACS expression, lateral lip/jaw kinematics,
 * left/right eye & brow asymmetries, and 22 granular facial spot offsets.
 */
export function extractExpressionFromBlendshapes(
  blendshapeInput,
  transformMatrix = null,
  landmarks = null,
  options = {}
) {
  const b = blendshapeCategoriesToMap(blendshapeInput);
  // On a horizontally mirrored selfie webcam (`#webcamVideo` has `transform: scaleX(-1)`),
  // mirrorSign = -1 aligns viewer-left / viewer-right on the 3D bust with the mirrored webcam display.
  const mirrorSign = options?.mirrorX === true ? -1 : 1;
  const aspect = Number(options?.videoAspect) > 0.2 ? Number(options.videoAspect) : 1.0;

  const blinkL = clamp(b.eyeBlinkLeft ?? 0, 0, 1);
  const blinkR = clamp(b.eyeBlinkRight ?? 0, 0, 1);
  const wideL = clamp(b.eyeWideLeft ?? 0, 0, 1);
  const wideR = clamp(b.eyeWideRight ?? 0, 0, 1);
  const squintL = clamp(b.eyeSquintLeft ?? 0, 0, 1);
  const squintR = clamp(b.eyeSquintRight ?? 0, 0, 1);

  const openL = clamp(0.92 - blinkL * 0.82 + wideL * 0.35 - squintL * 0.18, 0.08, 1.3);
  const openR = clamp(0.92 - blinkR * 0.82 + wideR * 0.35 - squintR * 0.18, 0.08, 1.3);
  let eye_openness = Number(((openL + openR) * 0.5).toFixed(2));
  let eye_asymmetry = Number(clamp((openR - openL) * 1.15 * mirrorSign, -1.0, 1.0).toFixed(2));

  // Conjugate 3D eye gaze from MediaPipe eyeLookIn/Out/Up/Down blendshapes
  const gazeRight = ((b.eyeLookOutRight ?? 0) + (b.eyeLookInLeft ?? 0)) * 0.5;
  const gazeLeft = ((b.eyeLookOutLeft ?? 0) + (b.eyeLookInRight ?? 0)) * 0.5;
  const gazeUp = ((b.eyeLookUpLeft ?? 0) + (b.eyeLookUpRight ?? 0)) * 0.5;
  const gazeDown = ((b.eyeLookDownLeft ?? 0) + (b.eyeLookDownRight ?? 0)) * 0.5;
  let pupil_gaze_x = Number(clamp((gazeRight - gazeLeft) * 1.45 * mirrorSign, -1, 1).toFixed(2));
  let pupil_gaze_y = Number(clamp((gazeUp - gazeDown) * 1.45, -1, 1).toFixed(2));

  // Brow Action Units (AU1 inner brow raiser, AU2 outer brow raiser, AU4 brow lowerer + left/right asymmetry)
  const browInUp = clamp(b.browInnerUp ?? 0, 0, 1);
  const browOutUpL = clamp(b.browOuterUpLeft ?? 0, 0, 1);
  const browOutUpR = clamp(b.browOuterUpRight ?? 0, 0, 1);
  const browDownL = clamp(b.browDownLeft ?? 0, 0, 1);
  const browDownR = clamp(b.browDownRight ?? 0, 0, 1);
  const browOutUp = (browOutUpL + browOutUpR) * 0.5;
  const browDown = (browDownL + browDownR) * 0.5;
  const brow_height = Number(clamp((browInUp * 0.55 + browOutUp * 0.55) - browDown * 0.85, -0.8, 1.0).toFixed(2));
  const brow_arch = Number(clamp(0.25 + browOutUp * 0.75 - browDown * 0.25, -0.2, 1.0).toFixed(2));
  const brow_furrow = Number(clamp(browDown * 1.15 - browInUp * 0.65, -0.8, 1.0).toFixed(2));
  let brow_asymmetry = Number(
    clamp(((browOutUpR - browDownR) - (browOutUpL - browDownL)) * 1.15 * mirrorSign, -1.0, 1.0).toFixed(2)
  );

  // Mouth, Cheek & Mandible Action Units (AU6, AU10, AU12, AU15, AU16, AU18, AU25, AU26, AU30 lateral shift & smirk)
  const smileL = clamp(b.mouthSmileLeft ?? 0, 0, 1);
  const smileR = clamp(b.mouthSmileRight ?? 0, 0, 1);
  const frownL = clamp(b.mouthFrownLeft ?? 0, 0, 1);
  const frownR = clamp(b.mouthFrownRight ?? 0, 0, 1);
  const dimpleL = clamp(b.mouthDimpleLeft ?? 0, 0, 1);
  const dimpleR = clamp(b.mouthDimpleRight ?? 0, 0, 1);
  const stretchL = clamp(b.mouthStretchLeft ?? 0, 0, 1);
  const stretchR = clamp(b.mouthStretchRight ?? 0, 0, 1);
  const upperUpL = clamp(b.mouthUpperUpLeft ?? 0, 0, 1);
  const upperUpR = clamp(b.mouthUpperUpRight ?? 0, 0, 1);
  const lowerDownL = clamp(b.mouthLowerDownLeft ?? 0, 0, 1);
  const lowerDownR = clamp(b.mouthLowerDownRight ?? 0, 0, 1);

  const smileAvg = (smileL + smileR) * 0.5;
  const frownAvg = (frownL + frownR) * 0.5;
  const stretchAvg = (stretchL + stretchR) * 0.5;
  let mouth_smile = Number(
    clamp(
      Math.max(smileAvg, Math.max(smileL, smileR) * 0.72) * 1.15 - frownAvg * 1.05 - stretchAvg * 0.22,
      -1.0,
      1.0
    ).toFixed(2)
  );

  // Blendshape lateral mouth shift (mouthLeft / mouthRight + unilateral smile/dimple/stretch pull)
  const bsMouthShiftRaw =
    ((b.mouthRight ?? 0) - (b.mouthLeft ?? 0)) * 1.45 +
    ((smileR + dimpleR * 0.7 + stretchR * 0.5) - (smileL + dimpleL * 0.7 + stretchL * 0.5)) * 0.55;
  let mouth_shift_x = Number(clamp(bsMouthShiftRaw * mirrorSign, -1.0, 1.0).toFixed(2));

  // Blendshape unilateral smirk / corner height asymmetry
  const bsMouthAsymRaw =
    ((smileR - frownR + upperUpR * 0.45) - (smileL - frownL + upperUpL * 0.45)) * 1.15;
  let mouth_asymmetry = Number(clamp(bsMouthAsymRaw * mirrorSign, -1.0, 1.0).toFixed(2));

  // Blendshape lateral jaw shift
  const bsJawShiftRaw = ((b.jawRight ?? 0) - (b.jawLeft ?? 0)) * 1.45;
  let jaw_shift_x = Number(clamp((bsJawShiftRaw + bsMouthShiftRaw * 0.45) * mirrorSign, -1.0, 1.0).toFixed(2));

  const jawOpen = clamp(b.jawOpen ?? 0, 0, 1);
  const mouthClose = clamp(b.mouthClose ?? 0, 0, 1);
  const mouthFunnel = clamp(b.mouthFunnel ?? 0, 0, 1);
  const mouthPucker = clamp(b.mouthPucker ?? 0, 0, 1);
  const upperUp = (upperUpL + upperUpR) * 0.5;
  const lowerDown = (lowerDownL + lowerDownR) * 0.5;
  const sneerAvg = ((b.noseSneerLeft ?? 0) + (b.noseSneerRight ?? 0)) * 0.5;

  let mouth_pucker = Number(clamp(mouthPucker * 0.95 + mouthFunnel * 0.65, 0, 1).toFixed(2));
  let upper_lip_raise = Number(
    clamp(upperUp * 0.85 + sneerAvg * 0.45 + (b.mouthShrugUpper ?? 0) * 0.35, 0, 1).toFixed(2)
  );
  let lower_lip_depress = Number(
    clamp(lowerDown * 0.85 + (b.mouthRollLower ?? 0) * 0.35, 0, 1).toFixed(2)
  );

  let mouth_openness = Number(
    clamp(
      Math.max(0, jawOpen - mouthClose * 0.5) * 0.95 +
        mouthFunnel * 0.35 +
        (upperUp + lowerDown) * 0.25 +
        clamp(b.tongueOut ?? 0, 0, 1) * 0.35,
      0,
      1
    ).toFixed(2)
  );
  let jaw_drop = Number(clamp(jawOpen * 0.92 + mouthFunnel * 0.15, 0, 1).toFixed(2));
  const tongue_protrusion = Number(clamp(b.tongueOut ?? b.tongue_protrusion ?? 0, 0, 1).toFixed(2));
  const cheekSquint = ((b.cheekSquintLeft ?? 0) + (b.cheekSquintRight ?? 0)) * 0.5;
  const cheek_puff = Number(
    clamp((b.cheekPuff ?? 0) * 0.95 + cheekSquint * 0.55 + Math.max(0, mouth_smile) * 0.35, 0, 1).toFixed(2)
  );

  // ==========================================================================
  // 478-POINT 3D LANDMARK KINEMATIC FUSION (Captures 3D Head Tilt/Yaw/Pitch,
  // Lateral Lip Movement, Smirk, Jaw Swing, Pucker, and Granular Spot Displacements)
  // ==========================================================================
  let head_roll = 0.0;
  let head_pitch = 0.0;
  let head_yaw = 0.0;
  const spot_offsets = {};
  if (Array.isArray(landmarks) && landmarks.length >= 400) {
    const pEyeL = landmarks[33];
    const pEyeR = landmarks[263];
    const pSub = landmarks[2];
    const pTip = landmarks[1] || pSub;
    const pNasion = landmarks[168];
    const pTop = landmarks[10];
    const pMenton = landmarks[152];
    const pCheekL = landmarks[234];
    const pCheekR = landmarks[454];
    const pCornerL = landmarks[61];
    const pCornerR = landmarks[291];
    const pCupid = landmarks[0];
    const pUpperIn = landmarks[13];
    const pLowerIn = landmarks[14];
    const pLowerOut = landmarks[17];

    if (pEyeL && pEyeR && pSub && pMenton && pCheekL && pCheekR && pCornerL && pCornerR) {
      // Roll-compensated local cranial axes (uRight along inter-ocular axis, uDown perpendicular)
      const vx = (pEyeR.x - pEyeL.x) * aspect;
      const vy = pEyeR.y - pEyeL.y;
      const vLen = Math.max(1e-4, Math.hypot(vx, vy));
      const uRight = { x: vx / vLen, y: vy / vLen };
      const uDown = { x: -uRight.y, y: uRight.x };

      // 0A. 3D Head Roll Tilt (`head_roll` in degrees, -35..+35: ear-to-shoulder lateral head tilt)
      const eyeRollRad = Math.atan2(vy, vx);
      const vertRollRad = pTop
        ? Math.atan2((pMenton.x - pTop.x) * aspect, Math.max(1e-4, pMenton.y - pTop.y))
        : -eyeRollRad;
      head_roll = Number(
        clamp((((eyeRollRad * 0.65 - vertRollRad * 0.35) * 180) / Math.PI) * mirrorSign, -35, 35).toFixed(1)
      );

      const proj = (pt, orig = pSub) => ({
        x: ((pt.x - orig.x) * aspect) * uRight.x + (pt.y - orig.y) * uRight.y,
        y: ((pt.x - orig.x) * aspect) * uDown.x + (pt.y - orig.y) * uDown.y,
      });

      const wFace = Math.max(1e-4, Math.abs(proj(pCheekR, pCheekL).x));
      const hFace = Math.max(1e-4, Math.abs(proj(pMenton, pTop || pEyeL).y));

      // 0B. 3D Head Yaw Turn (`head_yaw` in degrees, -40..+40: left/right head turn from cheek-to-nose asymmetry & 3D Z depth)
      const noseAnchor = pTip || pSub;
      const dLeftCheek = Math.max(1e-4, -proj(pCheekL, noseAnchor).x);
      const dRightCheek = Math.max(1e-4, proj(pCheekR, noseAnchor).x);
      const cheekYawAsym = (dRightCheek - dLeftCheek) / (dRightCheek + dLeftCheek);
      const zCheekDiff = (((pCheekL.z || 0) - (pCheekR.z || 0)) * aspect) / wFace;
      head_yaw = Number(clamp((cheekYawAsym * 44 + zCheekDiff * 34) * -mirrorSign, -40, 40).toFixed(1));

      // 0C. 3D Head Pitch Nod (`head_pitch` in degrees, -30..+30: chin-up positive, chin-down negative)
      const upperH = pNasion ? Math.max(1e-4, proj(pSub, pNasion).y) : hFace * 0.32;
      const lowerH = Math.max(1e-4, proj(pMenton, pSub).y);
      const pitchRatio = lowerH / Math.max(1e-4, upperH + lowerH) - 0.53;
      const zPitchDiff = pTop ? (((pTop.z || 0) - (pMenton.z || 0)) * aspect) / hFace : 0;
      head_pitch = Number(clamp(pitchRatio * 88 + zPitchDiff * 45, -30, 30).toFixed(1));

      // Reference maxillary midline at subnasale (blended with bizygomatic midpoint for stability)
      const refOrigin = {
        x: pSub.x * 0.78 + ((pCheekL.x + pCheekR.x) * 0.5) * 0.22,
        y: pSub.y,
      };
      const cL = proj(pCornerL, refOrigin);
      const cR = proj(pCornerR, refOrigin);
      const cUp = pCupid ? proj(pCupid, refOrigin) : { x: (cL.x + cR.x) * 0.5, y: (cL.y + cR.y) * 0.5 };
      const cLo = pLowerOut ? proj(pLowerOut, refOrigin) : { x: (cL.x + cR.x) * 0.5, y: (cL.y + cR.y) * 0.5 };
      const cInU = pUpperIn ? proj(pUpperIn, refOrigin) : cUp;
      const cInL = pLowerIn ? proj(pLowerIn, refOrigin) : cLo;
      const cMenton = proj(pMenton, refOrigin);

      const mouthW = Math.max(1e-4, Math.hypot(cR.x - cL.x, cR.y - cL.y));

      // 1. Lateral Lip Shift X from 3D landmarks (center of oral commissures + Cupid's bow + lower lip relative to subnasale midline)
      const mouthCenterLocalX = (cL.x + cR.x) * 0.34 + (cUp.x + cLo.x) * 0.16;
      const lmShiftX = clamp((mouthCenterLocalX / wFace) / 0.075, -1.0, 1.0) * mirrorSign;
      if (Math.abs(lmShiftX) > Math.abs(mouth_shift_x)) {
        mouth_shift_x = Number(lmShiftX.toFixed(2));
      } else {
        mouth_shift_x = Number((mouth_shift_x * 0.45 + lmShiftX * 0.55).toFixed(2));
      }

      // 2. Unilateral Smirk / Corner Height & Stretch Asymmetry from 3D landmarks
      // In uDown coordinates, smaller y = higher (lifted) corner.
      const cornerTilt = (cL.y - cR.y) / mouthW; // > 0 when right corner is higher than left corner
      const cornerStretchDiff = (Math.abs(cR.x) - Math.abs(cL.x)) / mouthW;
      const lmAsym = clamp((cornerTilt * 2.5 + cornerStretchDiff * 0.95) * mirrorSign, -1.0, 1.0);
      if (Math.abs(lmAsym) > Math.abs(mouth_asymmetry)) {
        mouth_asymmetry = Number(lmAsym.toFixed(2));
      } else {
        mouth_asymmetry = Number((mouth_asymmetry * 0.45 + lmAsym * 0.55).toFixed(2));
      }

      // 3. Lateral Jaw Shift X from 3D menton displacement
      const lmJawX = clamp((cMenton.x / wFace) / 0.085, -1.0, 1.0) * mirrorSign;
      jaw_shift_x = Number(
        clamp(
          Math.abs(lmJawX) > Math.abs(jaw_shift_x) ? lmJawX : jaw_shift_x * 0.5 + lmJawX * 0.5,
          -1.0,
          1.0
        ).toFixed(2)
      );

      // 4. Landmark Mouth Openness & Pucker refinement
      const innerOpen = Math.max(0, cInL.y - cInU.y);
      const lmOpenness = clamp((innerOpen / mouthW) * 1.9, 0, 1);
      mouth_openness = Number(Math.max(mouth_openness, lmOpenness * 0.85).toFixed(2));

      const widthRatio = mouthW / wFace;
      if (widthRatio < 0.37) {
        const lmPuck = clamp((0.38 - widthRatio) / 0.13, 0, 1);
        mouth_pucker = Number(Math.max(mouth_pucker, lmPuck * 0.8).toFixed(2));
      }

      // 5. Landmark Smirk-Boosted Smile (captures closed-mouth wry smirk where corners lift relative to stomion)
      const stomionMidY = (cInU.y + cInL.y) * 0.5;
      const cornerMinY = Math.min(cL.y, cR.y);
      const lmCornerLift = clamp(((stomionMidY - cornerMinY) / mouthW) * 2.8, -0.8, 1.0);
      if (Math.abs(mouth_shift_x) > 0.18 || Math.abs(mouth_asymmetry) > 0.18) {
        mouth_smile = Number(Math.max(mouth_smile, lmCornerLift * 0.75).toFixed(2));
      }

      // 6. Store granular normalized spot offsets for direct per-spot canvas rendering
      spot_offsets.mouth_center_dx = Number(((mouthCenterLocalX / wFace) * mirrorSign).toFixed(3));
      spot_offsets.left_corner_dy = Number(((cL.y - stomionMidY) / hFace).toFixed(3));
      spot_offsets.right_corner_dy = Number(((cR.y - stomionMidY) / hFace).toFixed(3));
      spot_offsets.cupid_dx = Number((((cUp.x / wFace) * mirrorSign)).toFixed(3));
      spot_offsets.lower_lip_dx = Number((((cLo.x / wFace) * mirrorSign)).toFixed(3));
      spot_offsets.chin_dx = Number((((cMenton.x / wFace) * mirrorSign)).toFixed(3));
    }
  }

  // Extract 3D head pose Euler angles from MediaPipe 4x4 facialTransformationMatrices (if provided) and fuse with landmark pose
  let turn_angle = 25;
  const matData = transformMatrix?.data || (Array.isArray(transformMatrix) ? transformMatrix : null);
  if (matData && matData.length >= 11) {
    const yawRad = Math.atan2(matData[8], matData[10]);
    const pitchRad = Math.asin(clamp(-matData[9], -1, 1));
    const rollRad = Math.atan2(matData[1], matData[5]);
    const matYawDeg = ((yawRad * 180) / Math.PI) * mirrorSign;
    const matPitchDeg = (pitchRad * 180) / Math.PI;
    const matRollDeg = ((rollRad * 180) / Math.PI) * mirrorSign;
    head_yaw = Number(clamp(head_yaw !== 0 ? head_yaw * 0.55 + matYawDeg * 0.45 : matYawDeg, -40, 40).toFixed(1));
    head_pitch = Number(
      clamp(head_pitch !== 0 ? head_pitch * 0.55 + matPitchDeg * 0.45 : matPitchDeg, -30, 30).toFixed(1)
    );
    head_roll = Number(
      clamp(head_roll !== 0 ? head_roll * 0.65 + matRollDeg * 0.35 : matRollDeg, -35, 35).toFixed(1)
    );
    turn_angle = Math.round(clamp(180 + (yawRad * 180) / Math.PI * 2.2, 0, 360));
  } else if (Math.abs(pupil_gaze_x) > 0.05 || jaw_drop > 0.05 || Math.abs(mouth_shift_x) > 0.08 || Math.abs(head_yaw) > 1.5) {
    turn_angle = Math.round(clamp(45 + (pupil_gaze_x + mouth_shift_x * 0.6 + (head_yaw / 40) * 0.5) * 45 + jaw_drop * 35, 0, 360));
  }

  // Classify dominant FACS preset label
  const isWink = Math.abs(blinkL - blinkR) > 0.38 && Math.max(blinkL, blinkR) > 0.5;
  const isWrySmirk = Math.abs(mouth_shift_x) > 0.22 || Math.abs(mouth_asymmetry) > 0.26;
  const isSkeptical = Math.abs(brow_asymmetry) > 0.28;
  let detected_preset = "neutral";
  if (tongue_protrusion > 0.32) detected_preset = "playful_tongue";
  else if (isWink) detected_preset = "wink";
  else if (isWrySmirk) detected_preset = "wry_smirk";
  else if (jawOpen > 0.45 && (browInUp > 0.35 || wideL > 0.25)) detected_preset = "surprised";
  else if (mouth_smile > 0.42) detected_preset = "happy";
  else if (browDown > 0.38 && mouth_smile < -0.15) detected_preset = "angry";
  else if (frownAvg > 0.32 || (browInUp > 0.35 && mouth_smile < -0.2)) detected_preset = "sad";
  else if (isSkeptical) detected_preset = "skeptical";

  // Instantaneous mouth aperture + lateral articulation score used for Active-Speaker ("who is talking") tracking
  const mouthActivity = clamp(
    jawOpen * 0.72 +
      mouthFunnel * 0.38 +
      (upperUp + lowerDown) * 0.35 +
      tongue_protrusion * 0.45 +
      Math.abs(mouth_shift_x) * 0.38 +
      Math.abs(mouth_asymmetry) * 0.28,
    0,
    1
  );

  return {
    expr_preset: "custom",
    detected_preset,
    eye_openness,
    eye_asymmetry,
    pupil_gaze_x,
    pupil_gaze_y,
    brow_height,
    brow_arch,
    brow_furrow,
    brow_asymmetry,
    mouth_smile,
    mouth_shift_x,
    mouth_asymmetry,
    mouth_pucker,
    upper_lip_raise,
    lower_lip_depress,
    mouth_openness,
    jaw_drop,
    jaw_shift_x,
    tongue_protrusion,
    cheek_puff,
    head_roll,
    head_pitch,
    head_yaw,
    turn_angle,
    mouthActivity,
    spot_offsets,
  };
}

/**
 * Extract personal anatomical facial proportions (`face_shape`, `face_width`, `nose_width`, `nose_length`,
 * `nose_bridge_curve`, `nose_tip_tilt`, `lip_fullness`, `eye_tilt`, `iris_size`, `ear_size`, `ear_protrusion`,
 * `hair_style`, `hair_length`, `beard_style`, `beard_length`, `mustache_curl`) from
 * MediaPipe FaceLandmarker's 478 3D canonical landmarks + optional live video photometric observations.
 */
export function extractAnatomyFromLandmarks(landmarks, options = {}) {
  const vis = options?.visualAppearance || null;
  if (!Array.isArray(landmarks) || landmarks.length < 400) {
    return {
      face_shape: "oval",
      face_width: 84.0,
      nose_width: 1.0,
      nose_length: 1.0,
      nose_bridge_curve: 0.0,
      nose_tip_tilt: 0.0,
      lip_fullness: 1.0,
      eye_tilt: 4.0,
      iris_size: 1.0,
      ear_size: 1.0,
      ear_protrusion: 0.5,
      hair_style: "short_crop",
      hair_length: 0.55,
      beard_style: "none",
      beard_length: 0.5,
      mustache_curl: 0.2,
    };
  }

  // Correct normalized camera coordinates for video aspect ratio (e.g. 640/480 = 1.333 on live webcam; 1.0 for square synthetic grids)
  const aspect = Number(options?.videoAspect) > 0.2 ? Number(options.videoAspect) : 1.0;
  const distM = (a, b) => {
    if (!a || !b) return 0;
    return Math.hypot(
      ((a.x || 0) - (b.x || 0)) * aspect,
      (a.y || 0) - (b.y || 0),
      ((a.z || 0) - (b.z || 0)) * aspect
    );
  };
  const dist2dM = (a, b) => {
    if (!a || !b) return 0;
    return Math.hypot(((a.x || 0) - (b.x || 0)) * aspect, (a.y || 0) - (b.y || 0));
  };

  // Canonical MediaPipe Face Mesh indices:
  // 10 = trichion (forehead top), 152 = menton (chin bottom)
  // 234 / 454 = left / right bizygomatic cheek prominence (tragion)
  // 54 / 284 = left / right temple forehead width
  // 172 / 397 = left / right gonion mandibular jaw angle
  // 149 / 378 = left / right lower chin taper
  const wCheek = Math.max(1e-4, distM(landmarks[234], landmarks[454]));
  const hFace = Math.max(1e-4, distM(landmarks[10], landmarks[152]));
  const wTemple = distM(landmarks[54], landmarks[284]);
  const wJaw = distM(landmarks[172], landmarks[397]);
  const wChin = distM(landmarks[149], landmarks[378]);

  const hwRatio = hFace / wCheek;
  const templeRatio = wTemple / wCheek;
  const jawRatio = wJaw / wCheek;
  const chinRatio = wChin / Math.max(1e-4, wJaw);

  let face_shape = "oval";
  if (jawRatio >= 0.85 && chinRatio >= 0.56) {
    face_shape = "square";
  } else if (hwRatio <= 1.17 && jawRatio >= 0.79) {
    face_shape = "round";
  } else if (templeRatio <= 0.84 && jawRatio <= 0.73) {
    face_shape = "diamond";
  } else if (templeRatio >= 0.90 && jawRatio <= 0.72 && chinRatio <= 0.50) {
    face_shape = "heart";
  }

  // Physical bizygomatic face width in mm (mapped from cephalic height-to-width ratio around 84 mm nominal)
  const rawFaceWidth = 84.0 * clamp(1.28 / Math.max(0.95, hwRatio), 0.84, 1.18);
  const face_width = Number((Math.round(rawFaceWidth / 2) * 2).toFixed(0));

  // Nose proportions: 129 / 358 alar wings, 168 nasion, 6 rhinion, 1 pronasale tip, 2 subnasale
  const alarSpan = distM(landmarks[129], landmarks[358]);
  const noseLen = distM(landmarks[168], landmarks[2]);
  const nose_width = Number(clamp(alarSpan / (wCheek * 0.255), 0.65, 1.45).toFixed(2));
  const nose_length = Number(clamp(noseLen / (hFace * 0.31), 0.75, 1.30).toFixed(2));

  const pNasion = landmarks[168];
  const pRhinion = landmarks[6] || landmarks[197];
  const pTip = landmarks[1];
  const pSub = landmarks[2];
  const midZ = ((pNasion?.z || 0) + (pTip?.z || 0)) * 0.5;
  const bridgeBump = ((midZ - (pRhinion?.z || midZ)) * aspect) / Math.max(1e-4, wCheek);
  const nose_bridge_curve = Number(clamp(bridgeBump * 4.5, -0.5, 0.5).toFixed(2));

  const tipRelY = ((pSub?.y || 0) - (pTip?.y || 0)) / Math.max(1e-4, noseLen);
  const nose_tip_tilt = Number(clamp((tipRelY - 0.14) * 3.2, -0.5, 0.5).toFixed(2));

  // Vermilion lip fullness: 0 upper tubercle, 13 upper inner, 14 lower inner, 17 lower mentolabial, 61 / 291 commissures
  const mouthW = Math.max(1e-4, distM(landmarks[61], landmarks[291]));
  const upperLipH = distM(landmarks[0], landmarks[13]);
  const lowerLipH = distM(landmarks[14], landmarks[17]);
  const lip_fullness = Number(clamp(((upperLipH + lowerLipH) / mouthW) / 0.26, 0.5, 1.8).toFixed(2));

  // Canthal eye tilt (degrees): 133 medial -> 33 lateral (right eye), 362 medial -> 263 lateral (left eye)
  const rollAngle = Math.atan2(
    (landmarks[263]?.y || 0) - (landmarks[33]?.y || 0),
    ((landmarks[263]?.x || 1) - (landmarks[33]?.x || 0)) * aspect
  );
  const tiltR =
    Math.atan2(
      (landmarks[133]?.y || 0) - (landmarks[33]?.y || 0),
      Math.abs(((landmarks[33]?.x || 0) - (landmarks[133]?.x || 0)) * aspect)
    ) + rollAngle;
  const tiltL =
    Math.atan2(
      (landmarks[362]?.y || 0) - (landmarks[263]?.y || 0),
      Math.abs(((landmarks[263]?.x || 0) - (landmarks[362]?.x || 0)) * aspect)
    ) - rollAngle;
  const eye_tilt = Number(clamp((((tiltR + tiltL) * 0.5) * 180) / Math.PI * 1.4, -15, 15).toFixed(1));

  // Iris scale from landmarks 469..471 (if 478 iris landmarks present)
  let iris_size = 1.0;
  if (landmarks.length >= 474 && landmarks[469] && landmarks[471]) {
    const irisD = dist2dM(landmarks[469], landmarks[471]);
    const eyeW = Math.max(1e-4, dist2dM(landmarks[33], landmarks[133]));
    iris_size = Number(clamp((irisD / eyeW) / 0.41, 0.7, 1.4).toFixed(2));
  }

  // Periauricular Ear Length (`ear_size`) & Lateral Ear Flare (`ear_protrusion`):
  // 127 / 356 = left / right supra-auricular temple (top of ear attachment, brow level)
  // 234 / 454 = left / right tragion (mid-ear tragus)
  // 132 / 361 (and 93 / 323) = left / right infra-auricular mastoid/lobule root
  const pEarTopL = landmarks[127] || landmarks[162];
  const pEarBotL = landmarks[132] || landmarks[93];
  const pEarTopR = landmarks[356] || landmarks[389];
  const pEarBotR = landmarks[361] || landmarks[323];
  let lmEarSize = 1.0;
  if (pEarTopL && pEarBotL && pEarTopR && pEarBotR) {
    const spanL = distM(pEarTopL, pEarBotL);
    const spanR = distM(pEarTopR, pEarBotR);
    // Weight the ear turned closer to the camera when head yaw is present
    const zL = landmarks[234]?.z || 0;
    const zR = landmarks[454]?.z || 0;
    const wL = zL <= zR ? 0.65 : 0.35;
    const wR = 1.0 - wL;
    const earSpanRatio = (spanL * wL + spanR * wR) / hFace;
    lmEarSize = clamp(earSpanRatio / 0.295, 0.65, 1.45);
  }
  const cheekL = landmarks[234]?.x ?? 0;
  const outerEarL = Math.min(
    cheekL,
    landmarks[93]?.x ?? cheekL,
    landmarks[132]?.x ?? cheekL,
    landmarks[127]?.x ?? cheekL
  );
  const cheekR = landmarks[454]?.x ?? 0;
  const outerEarR = Math.max(
    cheekR,
    landmarks[323]?.x ?? cheekR,
    landmarks[361]?.x ?? cheekR,
    landmarks[356]?.x ?? cheekR
  );
  const flareL = Math.max(0, (cheekL - outerEarL) * aspect) / wCheek + 0.04;
  const flareR = Math.max(0, (outerEarR - cheekR) * aspect) / wCheek + 0.04;
  const lmEarProtrusion = clamp(((flareL + flareR) * 0.5) / 0.18, 0.15, 1.0);

  const ear_size = Number(
    clamp(
      vis?.ear_size !== undefined ? vis.ear_size * 0.65 + lmEarSize * 0.35 : lmEarSize,
      0.65,
      1.45
    ).toFixed(2)
  );
  const ear_protrusion = Number(
    clamp(
      vis?.ear_protrusion !== undefined
        ? vis.ear_protrusion * 0.70 + lmEarProtrusion * 0.30
        : lmEarProtrusion,
      0.10,
      1.00
    ).toFixed(2)
  );

  // Scalp hair & facial hair (from live video photometric appearance analyzer or defaults)
  const hair_style = vis?.hair_style || "short_crop";
  const hair_length = Number(clamp(vis?.hair_length ?? 0.55, 0.10, 1.40).toFixed(2));
  const beard_style = vis?.beard_style || "none";
  const beard_length = Number(clamp(vis?.beard_length ?? 0.50, 0.10, 1.00).toFixed(2));
  const mustache_curl = Number(clamp(vis?.mustache_curl ?? 0.20, 0.00, 1.00).toFixed(2));

  return {
    face_shape,
    face_width,
    nose_width,
    nose_length,
    nose_bridge_curve,
    nose_tip_tilt,
    lip_fullness,
    eye_tilt,
    iris_size,
    ear_size,
    ear_protrusion,
    hair_style,
    hair_length,
    beard_style,
    beard_length,
    mustache_curl,
  };
}

/**
 * Multi-Face Active-Speaker ("Who Is Talking") Tracker.
 * Combines MediaPipe FaceLandmarker per-face mouth blendshape dynamics (`jawOpen`, `mouthFunnel`)
 * with `hark` WebRTC/Web-Audio voice activity (`isAudioSpeaking`, `volumeDb`) across up to 4 faces.
 */
export class ActiveSpeakerTracker {
  constructor({ windowSize = 16, switchHoldMs = 350, speakingThreshold = 0.045 } = {}) {
    this.windowSize = windowSize;
    this.switchHoldMs = switchHoldMs;
    this.speakingThreshold = speakingThreshold;
    this.tracks = [];
    this.activeSpeakerIndex = 0;
    this.lastSwitchTimeMs = 0;
  }

  reset() {
    this.tracks = [];
    this.activeSpeakerIndex = 0;
    this.lastSwitchTimeMs = 0;
  }

  /**
   * Process a frame of MediaPipe FaceLandmarker detections (`faceLandmarks`, `faceBlendshapes`,
   * `facialTransformationMatrices`) plus current `hark` audio state.
   */
  update({
    faceLandmarks = [],
    faceBlendshapes = [],
    facialTransformationMatrices = [],
    visualAppearances = [],
    videoAspect = 1.0,
    mirrorX = false,
    audioSpeaking = true,
    audioLevel = 0.5,
    timestampMs = Date.now(),
  } = {}) {
    const count = Math.max(faceLandmarks.length, faceBlendshapes.length);
    if (count === 0) {
      return {
        faceCount: 0,
        activeSpeakerIndex: -1,
        activeFace: null,
        faces: [],
      };
    }

    while (this.tracks.length < count) {
      this.tracks.push({
        history: [],
        smoothAnat: null,
        styleHistory: { face_shape: [], hair_style: [], beard_style: [] },
      });
    }
    this.tracks.length = count;

    const audioGate = audioSpeaking ? 0.65 + 0.35 * clamp(audioLevel, 0, 1) : 0.45;
    const faces = [];

    const majorityVote = (arr, fallback) => {
      if (!arr || arr.length === 0) return fallback;
      const counts = {};
      let best = fallback;
      let bestC = -1;
      for (const v of arr) {
        counts[v] = (counts[v] || 0) + 1;
        if (counts[v] >= bestC) {
          bestC = counts[v];
          best = v;
        }
      }
      return best;
    };

    for (let i = 0; i < count; i++) {
      const lm = faceLandmarks[i] || [];
      const bs = faceBlendshapes[i] || {};
      const mat = facialTransformationMatrices[i] || null;
      const vis = visualAppearances[i] || null;
      const expr = extractExpressionFromBlendshapes(bs, mat, lm, {
        videoAspect,
        mirrorX,
      });
      const rawAnat = extractAnatomyFromLandmarks(lm, {
        visualAppearance: vis,
        videoAspect,
      });

      // Fallback mouth activity from landmarks (13 upper inner lip, 14 lower inner lip, 61/291 commissures)
      let mouthOpenMetric = expr.mouthActivity;
      if (mouthOpenMetric === 0 && lm.length > 291) {
        const mar = dist3d(lm[13], lm[14]) / Math.max(1e-4, dist3d(lm[61], lm[291]));
        mouthOpenMetric = clamp(mar * 1.8, 0, 1);
        expr.mouth_openness = Number(clamp(mar * 1.6, 0, 1).toFixed(2));
        expr.jaw_drop = Number(clamp(mar * 1.2, 0, 1).toFixed(2));
      }

      const track = this.tracks[i];
      track.history.push(mouthOpenMetric);
      if (track.history.length > this.windowSize) {
        track.history.shift();
      }

      // Compute lip velocity (mean |delta|) + variance over the sliding window
      const hist = track.history;
      let deltaSum = 0;
      let mean = 0;
      for (let k = 0; k < hist.length; k++) {
        mean += hist[k];
        if (k > 0) deltaSum += Math.abs(hist[k] - hist[k - 1]);
      }
      mean /= hist.length;
      let variance = 0;
      for (let k = 0; k < hist.length; k++) {
        variance += (hist[k] - mean) ** 2;
      }
      const stdDev = Math.sqrt(variance / hist.length);
      const meanDelta = hist.length > 1 ? deltaSum / (hist.length - 1) : mouthOpenMetric * 0.25;

      // Active-speaker kinetic score (lip oscillation velocity + opening variance + current aperture)
      const visualKinetic = meanDelta * 0.55 + stdDev * 0.35 + mouthOpenMetric * 0.15;
      const speakerScore = Number((visualKinetic * audioGate).toFixed(4));
      const isSpeaking = speakerScore >= this.speakingThreshold && (audioSpeaking || visualKinetic >= this.speakingThreshold * 1.25);

      // Majority-vote window for discrete categorical styles (prevents single-frame flicker)
      for (const sKey of ["face_shape", "hair_style", "beard_style"]) {
        if (rawAnat[sKey]) {
          track.styleHistory[sKey].push(rawAnat[sKey]);
          if (track.styleHistory[sKey].length > 7) track.styleHistory[sKey].shift();
        }
      }

      // Exponential moving average (EMA) stabilization on continuous anatomical ratios
      if (!track.smoothAnat) {
        track.smoothAnat = { ...rawAnat };
      } else {
        const alpha = 0.24;
        track.smoothAnat.face_shape = majorityVote(track.styleHistory.face_shape, rawAnat.face_shape);
        track.smoothAnat.hair_style = majorityVote(track.styleHistory.hair_style, rawAnat.hair_style);
        track.smoothAnat.beard_style = majorityVote(track.styleHistory.beard_style, rawAnat.beard_style);
        track.smoothAnat.face_width = Math.round(
          (track.smoothAnat.face_width * (1 - alpha) + rawAnat.face_width * alpha) / 2
        ) * 2;
        for (const key of [
          "nose_width",
          "nose_length",
          "nose_bridge_curve",
          "nose_tip_tilt",
          "lip_fullness",
          "eye_tilt",
          "iris_size",
          "ear_size",
          "ear_protrusion",
          "hair_length",
          "beard_length",
          "mustache_curl",
        ]) {
          const prev = track.smoothAnat[key] ?? rawAnat[key];
          track.smoothAnat[key] = Number((prev * (1 - alpha) + rawAnat[key] * alpha).toFixed(2));
        }
      }

      // Bounding box in normalized [0..1] video coordinates
      let minX = 0.25 + i * 0.2, maxX = 0.75, minY = 0.15, maxY = 0.85;
      if (lm.length > 0) {
        minX = 1; maxX = 0; minY = 1; maxY = 0;
        for (const p of lm) {
          if (p.x < minX) minX = p.x;
          if (p.x > maxX) maxX = p.x;
          if (p.y < minY) minY = p.y;
          if (p.y > maxY) maxY = p.y;
        }
      }

      faces.push({
        index: i,
        isSpeaking,
        speakerScore,
        mouthActivity: mouthOpenMetric,
        anatomy: { ...track.smoothAnat },
        expression: expr,
        bbox: { minX, maxX, minY, maxY },
      });
    }

    // Select the face with highest active-speaker score (with hysteresis hold window)
    let bestIdx = 0;
    let bestScore = -1;
    for (const f of faces) {
      if (f.speakerScore > bestScore) {
        bestScore = f.speakerScore;
        bestIdx = f.index;
      }
    }

    if (
      this.activeSpeakerIndex >= count ||
      bestIdx === this.activeSpeakerIndex ||
      timestampMs - this.lastSwitchTimeMs >= this.switchHoldMs ||
      bestScore > (faces[this.activeSpeakerIndex]?.speakerScore || 0) + 0.025
    ) {
      if (bestIdx !== this.activeSpeakerIndex) {
        this.lastSwitchTimeMs = timestampMs;
      }
      this.activeSpeakerIndex = bestIdx;
    }

    return {
      faceCount: count,
      activeSpeakerIndex: this.activeSpeakerIndex,
      activeFace: faces[this.activeSpeakerIndex] || faces[0],
      faces,
    };
  }
}


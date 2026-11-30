import {
  FACE_EXPRESSION_PRESETS,
  buildCraniumContourPts,
  computeArticulatedPose,
  computeFaceAnatomySpec,
  defaultFaceState,
  generateFaceReliefTriangles,
} from "./face-domain.js";
import {
  DEFAULT_HUMAN_FACE_SCAD_TEMPLATE,
  buildFaceFilename,
  generateFaceScadSource,
} from "./face-scad-generator.js";
import { FaceWebcamController } from "./face-webcam-tracker.js";
import { trianglesToSingleColor3mf } from "../wasm-lab/threemf-reverse-engineer.js";

const state = defaultFaceState();
let baseScadCode = DEFAULT_HUMAN_FACE_SCAD_TEMPLATE;
let animFrameId = null;

const canvas = document.getElementById("faceCanvas");
const ctx = canvas.getContext("2d");
const statusEl = document.getElementById("faceStatus");
const telemetryEl = document.getElementById("mechTelemetry");
const animateBtn = document.getElementById("animatePhysicsBtn");

const SLIDER_IDS = [
  "turn_angle",
  "face_width",
  "relief_depth",
  "eye_openness",
  "eye_tilt",
  "iris_size",
  "brow_height",
  "brow_arch",
  "brow_furrow",
  "pupil_gaze_x",
  "pupil_gaze_y",
  "mouth_smile",
  "mouth_openness",
  "lip_fullness",
  "jaw_drop",
  "cheek_puff",
  "nose_width",
  "nose_length",
  "nose_bridge_curve",
  "nose_tip_tilt",
  "ear_size",
  "ear_protrusion",
  "beard_length",
  "mustache_curl",
];
const SELECT_IDS = [
  "mechanism_mode",
  "part",
  "form_factor",
  "face_shape",
  "core_pattern",
  "expr_preset",
  "hair_style",
  "beard_style",
];
const FACS_SLIDER_IDS = new Set([
  "eye_openness",
  "eye_tilt",
  "brow_height",
  "brow_arch",
  "brow_furrow",
  "mouth_smile",
  "mouth_openness",
  "jaw_drop",
  "cheek_puff",
]);

async function loadBaseScad() {
  const candidateUrls = [
    "./assets/scad/human_face_generator/human_face_generator.scad",
    "../models/human_faces/human_face_generator.scad",
  ];
  for (const url of candidateUrls) {
    try {
      const res = await fetch(url);
      if (res.ok) {
        const text = await res.text();
        if (text && text.includes("face_complete_assembly")) {
          baseScadCode = text;
          return;
        }
      }
    } catch (_) {
      // Proceed to next candidate URL or embedded canonical template
    }
  }
}

function syncInputsFromState() {
  for (const id of SLIDER_IDS) {
    const el = document.getElementById(id);
    const valEl = document.getElementById(`val_${id}`);
    if (el && state[id] !== undefined) el.value = state[id];
    if (valEl && state[id] !== undefined) {
      valEl.textContent = Number(state[id]).toFixed(2).replace(/\.00$/, "");
    }
  }
  for (const id of SELECT_IDS) {
    const el = document.getElementById(id);
    if (el && state[id] !== undefined) el.value = state[id];
  }
}

function tracePolygonPath(pts, cx, cy, pxPerMm) {
  if (!pts.length) return;
  ctx.beginPath();
  for (let i = 0; i < pts.length; i++) {
    const x = cx + pts[i][0] * pxPerMm;
    const y = cy - pts[i][1] * pxPerMm;
    if (i === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  }
  ctx.closePath();
}

function drawRatchetAxleSvg(x, y, rPx) {
  ctx.save();
  ctx.translate(x, y);
  ctx.fillStyle = "#1e293b";
  ctx.beginPath();
  ctx.arc(0, 0, rPx * 1.05, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "#64748b";
  ctx.lineWidth = 1.5;
  ctx.beginPath();
  for (let i = 0; i < 12; i++) {
    const a0 = (i * Math.PI * 2) / 12;
    const a1 = ((i + 0.5) * Math.PI * 2) / 12;
    ctx.lineTo(Math.cos(a0) * rPx * 0.72, Math.sin(a0) * rPx * 0.72);
    ctx.lineTo(Math.cos(a1) * rPx * 0.54, Math.sin(a1) * rPx * 0.54);
  }
  ctx.closePath();
  ctx.stroke();
  ctx.fillStyle = "#94a3b8";
  ctx.beginPath();
  ctx.arc(0, 0, rPx * 0.36, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = "#0f172a";
  ctx.fillRect(-rPx * 0.38, -1.2, rPx * 0.76, 2.4);
  ctx.restore();
}

function draw3DEyeballTurret(x, y, rPx, side, pose) {
  ctx.save();
  ctx.translate(x, y);

  // 3D spherical sclera globe shading
  const globeGrad = ctx.createRadialGradient(-rPx * 0.2, -rPx * 0.2, rPx * 0.1, 0, 0, rPx);
  globeGrad.addColorStop(0, "#ffffff");
  globeGrad.addColorStop(0.72, "#f1f5f9");
  globeGrad.addColorStop(1, "#cbd5e1");
  ctx.fillStyle = globeGrad;
  ctx.beginPath();
  ctx.arc(0, 0, rPx, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "#475569";
  ctx.lineWidth = 1.4;
  ctx.stroke();

  // Medial lacrimal caruncle (inner tear-duct pad)
  ctx.fillStyle = "#ef4444";
  ctx.beginPath();
  ctx.arc(-side * (rPx - 3.2), 1.0, Math.max(2.2, rPx * 0.13), 0, Math.PI * 2);
  ctx.fill();

  // Conjugate rotation of eccentric iris/pupil/catchlight
  const spinRad = ((pose.gazeSpinDeg || 0) * Math.PI) / 180;
  const gxBase = state.pupil_gaze_x * rPx * 0.22 + rPx * 0.12;
  const gyBase = -state.pupil_gaze_y * rPx * 0.18;
  const gx = gxBase * Math.cos(spinRad) - gyBase * Math.sin(spinRad);
  const gy = gxBase * Math.sin(spinRad) + gyBase * Math.cos(spinRad);
  const irisR = rPx * 0.38 * state.iris_size;

  const irisGrad = ctx.createRadialGradient(gx, gy, irisR * 0.2, gx, gy, irisR);
  irisGrad.addColorStop(0, "#38bdf8");
  irisGrad.addColorStop(0.7, "#0284c7");
  irisGrad.addColorStop(1, "#0f172a");
  ctx.fillStyle = irisGrad;
  ctx.beginPath();
  ctx.arc(gx, gy, irisR, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = "#090d16";
  ctx.beginPath();
  ctx.arc(gx, gy, irisR * 0.48, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = "#ffffff";
  ctx.beginPath();
  ctx.arc(gx + rPx * 0.09, gy - rPx * 0.08, Math.max(1.8, rPx * 0.08), 0, Math.PI * 2);
  ctx.fill();

  ctx.restore();
}

function draw3DPinnaEarRotor(x, y, earW, earH, side, wiggleDeg = 0) {
  ctx.save();
  ctx.translate(x, y);
  ctx.rotate(((side * -7 + side * wiggleDeg) * Math.PI) / 180);

  // Outer helix 3D shaded auricle
  const earGrad = ctx.createLinearGradient(-earW * 0.5, -earH * 0.5, earW * 0.5, earH * 0.5);
  earGrad.addColorStop(0, "#fcd34d");
  earGrad.addColorStop(0.6, "#f59e0b");
  earGrad.addColorStop(1, "#b45309");
  ctx.fillStyle = earGrad;
  ctx.beginPath();
  ctx.ellipse(side * earW * 0.1, 0, earW * 0.52, earH * 0.5, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "#92400e";
  ctx.lineWidth = 1.5;
  ctx.stroke();

  // Recessed concha cavum bowl
  ctx.fillStyle = "#b45309";
  ctx.beginPath();
  ctx.ellipse(side * earW * 0.05, -earH * 0.03, earW * 0.28, earH * 0.25, 0, 0, Math.PI * 2);
  ctx.fill();

  // Antihelix Y-crura ridge & tragus tab
  ctx.strokeStyle = "#fde68a";
  ctx.lineWidth = Math.max(2.0, earW * 0.11);
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.arc(side * earW * 0.08, -earH * 0.04, earW * 0.30, -Math.PI * 0.45, Math.PI * 0.45, side < 0);
  ctx.stroke();

  ctx.fillStyle = "#f59e0b";
  ctx.beginPath();
  ctx.arc(-side * earW * 0.18, earH * 0.04, Math.max(2.6, earW * 0.16), 0, Math.PI * 2);
  ctx.fill();

  ctx.restore();
}

function drawMovableJawShuttle(x, y, mw, lipT, shoeW, shoeD, showDovetail = false) {
  ctx.save();
  ctx.translate(x, y);

  if (showDovetail) {
    ctx.fillStyle = "#d97706";
    ctx.strokeStyle = "#78350f";
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.roundRect(-shoeW * 0.5, -shoeD * 0.5, shoeW, shoeD, 6);
    ctx.fill();
    ctx.stroke();
    // Compliant leaf-spring relief slots
    ctx.fillStyle = "#0f172a";
    for (const s of [-1, 1]) {
      ctx.beginPath();
      ctx.roundRect(s * (shoeW * 0.5 - 5) - 1.8, -shoeD * 0.28, 3.6, shoeD * 0.56, 2);
      ctx.fill();
    }
  }

  // Lower dental arch (6 individual sculpted teeth with embrasures)
  const toothW = mw * 0.074;
  ctx.fillStyle = "#f8fafc";
  ctx.strokeStyle = "#cbd5e1";
  ctx.lineWidth = 0.8;
  for (let ti = -2.5; ti <= 2.5; ti += 1.0) {
    const tx = ti * (toothW + 1.1);
    ctx.beginPath();
    ctx.roundRect(tx - toothW * 0.5, -shoeD * 0.36, toothW, Math.max(4.5, lipT * 0.55), 2);
    ctx.fill();
    ctx.stroke();
  }

  // Bilobed 3D tongue with median lingual groove
  ctx.fillStyle = "#ef4444";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.ellipse(s * mw * 0.07, -shoeD * 0.40, mw * 0.095, Math.max(3.5, lipT * 0.42), 0, 0, Math.PI * 2);
    ctx.fill();
  }

  // 3D-cushioned Lower Lip Vermilion
  const lipGrad = ctx.createLinearGradient(0, -shoeD * 0.30, 0, -shoeD * 0.05);
  lipGrad.addColorStop(0, "#f87171");
  lipGrad.addColorStop(0.5, "#dc2626");
  lipGrad.addColorStop(1, "#991b1b");
  ctx.strokeStyle = lipGrad;
  ctx.lineWidth = lipT * 1.08;
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(-mw * 0.44, -shoeD * 0.26);
  ctx.quadraticCurveTo(0, -shoeD * 0.08, mw * 0.44, -shoeD * 0.26);
  ctx.stroke();

  // Menton 3D Chin Cushion
  const chinGrad = ctx.createRadialGradient(0, shoeD * 0.20, 2, 0, shoeD * 0.22, shoeW * 0.35);
  chinGrad.addColorStop(0, "#fde68a");
  chinGrad.addColorStop(0.7, "#f59e0b");
  chinGrad.addColorStop(1, "rgba(217, 119, 6, 0.2)");
  ctx.fillStyle = chinGrad;
  ctx.beginPath();
  ctx.ellipse(0, shoeD * 0.22, shoeW * 0.32, shoeD * 0.20, 0, 0, Math.PI * 2);
  ctx.fill();

  ctx.restore();
}

function drawFacePreview() {
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  const anat = computeFaceAnatomySpec(state);
  const pose = computeArticulatedPose(state, anat);
  const isPrintPlate = pose.isArticulated && pose.part === "print_plate";
  const pxPerMm = isPrintPlate ? 2.15 : 2.95;
  const cx = w * 0.5;
  const cy = h * (isPrintPlate ? 0.49 : 0.48);
  const fw = anat.face_width * pxPerMm;
  const fh = anat.face_height * pxPerMm;
  const earSpanMm = (anat.brow_y - anat.nose_base_y) * 0.98 * state.ear_size;
  const earH = earSpanMm * pxPerMm;
  const earW = earH * 0.48 * (0.72 + state.ear_protrusion * 0.55);
  const earY = cy - pose.earY * pxPerMm;
  const eyeW = anat.eye_w * pxPerMm;
  const eyeRotorR = pose.eyeRotorR * pxPerMm;
  const mw = fw * (0.37 + 0.05 * Math.max(0, state.mouth_smile));
  const lipT = Math.max(3.2, fw * 0.036 * state.lip_fullness);
  const shoeW = pose.shoeW * pxPerMm;
  const shoeD = pose.shoeD * pxPerMm;

  if (telemetryEl) {
    if (pose.isArticulated) {
      telemetryEl.innerHTML =
        `<strong>Articulated Physics (${pose.part}):</strong> ` +
        `Eyes <code>${pose.gazeSpinDeg >= 0 ? "+" : ""}${pose.gazeSpinDeg.toFixed(1)}°</code> (conjugate 12T ratchet) · ` +
        `Jaw Dovetail <code>${pose.jawSlideMm.toFixed(2)} mm</code> · ` +
        `Ears <code>±${Math.abs(pose.earWiggleDeg).toFixed(1)}°</code> · ` +
        `<code>6</code> printable Z=0 parts`;
    } else {
      telemetryEl.innerHTML =
        `<strong>Static Monolithic Mode:</strong> 1-piece multi-strata 3D cosine-domed portrait sculpture with underside <code>${state.core_pattern}</code> lattice.`;
    }
  }

  ctx.save();

  // Standalone individual part views
  if (pose.isArticulated && pose.part === "part_b_eye_turrets") {
    ctx.strokeStyle = "#475569";
    ctx.lineWidth = 5;
    ctx.beginPath();
    ctx.moveTo(cx - eyeRotorR * 1.4, cy);
    ctx.lineTo(cx + eyeRotorR * 1.4, cy);
    ctx.stroke();
    for (const s of [-1, 1]) {
      draw3DEyeballTurret(cx + s * (eyeRotorR + 16), cy, eyeRotorR * 1.35, s, pose);
    }
    ctx.restore();
    return;
  }
  if (pose.isArticulated && pose.part === "part_c_movable_lips_jaw") {
    drawMovableJawShuttle(cx, cy, mw * 1.4, lipT * 1.3, shoeW * 1.4, shoeD * 1.4, true);
    ctx.restore();
    return;
  }
  if (pose.isArticulated && pose.part === "part_d_ear_rotors") {
    ctx.strokeStyle = "#b45309";
    ctx.lineWidth = 5;
    ctx.beginPath();
    ctx.moveTo(cx - 28, cy);
    ctx.lineTo(cx + 28, cy);
    ctx.stroke();
    for (const s of [-1, 1]) {
      draw3DPinnaEarRotor(cx + s * 46, cy, earW * 1.3, earH * 1.3, s, 0);
    }
    ctx.restore();
    return;
  }

  // 1. Backing Plaque Medallion or True 3D Upright Volumetric Bust Pedestal, Shoulders, Clavicles & Neck
  const padMm = state.form_factor === "relief_plaque" ? 5.2 : 3.2;
  const backPts = buildCraniumContourPts(anat, padMm, 12);

  if (state.form_factor === "sculpted_bust") {
    // Waisted Classical Museum Pedestal Plinth
    const plinthGrad = ctx.createLinearGradient(cx - fw * 0.42, cy + fh * 0.58, cx + fw * 0.42, cy + fh * 0.58);
    plinthGrad.addColorStop(0, "#1e293b");
    plinthGrad.addColorStop(0.5, "#475569");
    plinthGrad.addColorStop(1, "#0f172a");
    ctx.fillStyle = plinthGrad;
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.80, fw * 0.42, fh * 0.08, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.beginPath();
    ctx.moveTo(cx - fw * 0.30, cy + fh * 0.64);
    ctx.quadraticCurveTo(cx - fw * 0.24, cy + fh * 0.72, cx - fw * 0.40, cy + fh * 0.80);
    ctx.lineTo(cx + fw * 0.40, cy + fh * 0.80);
    ctx.quadraticCurveTo(cx + fw * 0.24, cy + fh * 0.72, cx + fw * 0.30, cy + fh * 0.64);
    ctx.closePath();
    ctx.fill();

    // Draped Classical Bust Shoulders & Thoracic Tunic
    const tunicGrad = ctx.createRadialGradient(cx, cy + fh * 0.52, fw * 0.08, cx, cy + fh * 0.58, fw * 0.62);
    tunicGrad.addColorStop(0, "#d97706");
    tunicGrad.addColorStop(0.65, "#9a3412");
    tunicGrad.addColorStop(1, "#431407");
    ctx.fillStyle = tunicGrad;
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.57, fw * 0.58, fh * 0.14, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "#7c2d12";
    ctx.lineWidth = 2.0;
    ctx.stroke();

    // Upper Chest, Trapezius, Clavicle S-Ridges, Jugular Notch & SCM Neck Column
    const neckGrad = ctx.createLinearGradient(cx - fw * 0.22, cy + fh * 0.35, cx + fw * 0.22, cy + fh * 0.35);
    neckGrad.addColorStop(0, "#b45309");
    neckGrad.addColorStop(0.35, "#fbbf24");
    neckGrad.addColorStop(0.65, "#f59e0b");
    neckGrad.addColorStop(1, "#92400e");
    ctx.fillStyle = neckGrad;
    ctx.beginPath();
    ctx.moveTo(cx - fw * 0.20, cy + fh * 0.22);
    ctx.quadraticCurveTo(cx - fw * 0.21, cy + fh * 0.42, cx - fw * 0.36, cy + fh * 0.52);
    ctx.quadraticCurveTo(cx, cy + fh * 0.60, cx + fw * 0.36, cy + fh * 0.52);
    ctx.quadraticCurveTo(cx + fw * 0.21, cy + fh * 0.42, cx + fw * 0.20, cy + fh * 0.22);
    ctx.closePath();
    ctx.fill();

    // Sternocleidomastoid (SCM) V-cords & Clavicle S-ridges
    ctx.strokeStyle = "rgba(254, 243, 199, 0.45)";
    ctx.lineWidth = Math.max(2.5, fw * 0.028);
    ctx.lineCap = "round";
    for (const s of [-1, 1]) {
      // SCM muscle cord from mastoid to sternum
      ctx.beginPath();
      ctx.moveTo(cx + s * fw * 0.19, cy + fh * 0.24);
      ctx.quadraticCurveTo(cx + s * fw * 0.13, cy + fh * 0.38, cx + s * fw * 0.04, cy + fh * 0.49);
      ctx.stroke();
      // Clavicle S-ridge
      ctx.beginPath();
      ctx.moveTo(cx + s * fw * 0.05, cy + fh * 0.50);
      ctx.quadraticCurveTo(cx + s * fw * 0.20, cy + fh * 0.47, cx + s * fw * 0.35, cy + fh * 0.51);
      ctx.stroke();
    }
    // Suprasternal jugular notch & laryngeal prominence (Adam's apple)
    ctx.fillStyle = "rgba(120, 53, 15, 0.55)";
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.50, fw * 0.04, fh * 0.022, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "rgba(254, 243, 199, 0.38)";
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.39, fw * 0.032, fh * 0.038, 0, 0, Math.PI * 2);
    ctx.fill();
  } else {
    ctx.fillStyle = "#334155";
    tracePolygonPath(backPts, cx, cy, pxPerMm);
    ctx.fill();
    ctx.strokeStyle = "#475569";
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }

  // Lateral temporal ear pivot tabs when articulated
  if (pose.isArticulated) {
    for (const s of [-1, 1]) {
      const tabX = cx + s * pose.earPivotX * pxPerMm;
      ctx.fillStyle = "#334155";
      ctx.beginPath();
      ctx.arc(tabX, earY, 6.2 * pxPerMm, 0, Math.PI * 2);
      ctx.fill();
      if (pose.part !== "assembly") {
        drawRatchetAxleSvg(tabX, earY, 3.6 * pxPerMm);
      }
    }
  }

  // 2. Pinna Ears (Assembled, Static, or Sprued on Print Plate)
  for (const s of [-1, 1]) {
    if (!pose.isArticulated) {
      draw3DPinnaEarRotor(cx + s * (fw * 0.485 + earW * 0.18), earY, earW, earH, s, 0);
    } else if (pose.part === "assembly") {
      draw3DPinnaEarRotor(cx + s * pose.earPivotX * pxPerMm, earY, earW, earH, s, pose.earWiggleDeg);
    } else if (isPrintPlate) {
      const earPrintX = cx + s * (pose.earPivotX + 6.2 + padMm + 9.2) * pxPerMm;
      ctx.strokeStyle = "#64748b";
      ctx.lineWidth = 2.2 * pxPerMm;
      ctx.beginPath();
      ctx.moveTo(cx + s * (pose.earPivotX + 5.2) * pxPerMm, earY);
      ctx.lineTo(earPrintX - s * 6.2 * pxPerMm, earY);
      ctx.stroke();
      draw3DPinnaEarRotor(earPrintX, earY, earW, earH, s, 0);
    }
  }

  // 3. 3D Cosine-Domed C1-Continuous Cubic Bezier Cranium
  const craniumPts = buildCraniumContourPts(anat, 0.0, 14);
  const cranGrad = ctx.createRadialGradient(cx - fw * 0.08, cy - fh * 0.10, fw * 0.06, cx, cy, fh * 0.54);
  cranGrad.addColorStop(0, "#fde68a");
  cranGrad.addColorStop(0.55, "#f59e0b");
  cranGrad.addColorStop(1, "#b45309");
  ctx.fillStyle = cranGrad;
  tracePolygonPath(craniumPts, cx, cy, pxPerMm);
  ctx.fill();

  // Supraorbital brow ridge highlight & labiomental chin sulcus shadow
  const eyeY = cy - anat.eye_y * pxPerMm;
  const browY = cy - (anat.brow_y + state.brow_height * anat.eye_w * 0.34) * pxPerMm;
  ctx.fillStyle = "rgba(254, 243, 199, 0.25)";
  ctx.beginPath();
  ctx.ellipse(cx, browY + eyeW * 0.08, fw * 0.34, eyeW * 0.20, 0, 0, Math.PI * 2);
  ctx.fill();

  // 4. Zygomatic Cheekbones (AU6) & Static Chin Boss
  const smilePos = Math.max(0, state.mouth_smile);
  const cheekY = cy - ((anat.eye_y + anat.nose_base_y) * 0.45 + smilePos * 2.2) * pxPerMm;
  const cheekR = fw * (0.135 + state.cheek_puff * 0.025 + smilePos * 0.015);
  for (const s of [-1, 1]) {
    const chGrad = ctx.createRadialGradient(
      cx + s * fw * 0.29,
      cheekY - cheekR * 0.15,
      2,
      cx + s * fw * 0.30,
      cheekY,
      cheekR * 1.15
    );
    chGrad.addColorStop(0, "rgba(251, 146, 60, 0.55)");
    chGrad.addColorStop(1, "rgba(249, 115, 22, 0.0)");
    ctx.fillStyle = chGrad;
    ctx.beginPath();
    ctx.ellipse(cx + s * fw * 0.30, cheekY, cheekR * 1.18, cheekR * 0.82, (s * -15 * Math.PI) / 180, 0, Math.PI * 2);
    ctx.fill();
  }

  // 5. Crown Hair with Sculpted Strand Locks
  if (state.hair_style && state.hair_style !== "none") {
    ctx.fillStyle = "#0f172a";
    ctx.beginPath();
    ctx.ellipse(cx, cy - fh * 0.30, fw * 0.515, fh * 0.255, 0, Math.PI, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "#334155";
    ctx.lineWidth = 1.4;
    for (let a = -155; a <= -25; a += 13) {
      const rad = (a * Math.PI) / 180;
      ctx.beginPath();
      ctx.moveTo(cx + Math.cos(rad) * fw * 0.32, cy - fh * 0.26 + Math.sin(rad) * fh * 0.14);
      ctx.lineTo(cx + Math.cos(rad) * fw * 0.50, cy - fh * 0.30 + Math.sin(rad) * fh * 0.24);
      ctx.stroke();
    }
  }

  // 6. Eyes & Brows (Articulated 3D Eyeball Turrets + Orbital Eyelid Frames vs Static Almond Eyes)
  const interocular = anat.interocular * pxPerMm;
  for (const s of [-1, 1]) {
    const ex = cx + s * (interocular * 0.5 + eyeW * 0.5);

    if (pose.isArticulated) {
      // Recessed orbital socket well
      ctx.fillStyle = "#1e293b";
      ctx.beginPath();
      ctx.arc(ex, eyeY, eyeRotorR + 2.0, 0, Math.PI * 2);
      ctx.fill();

      // Stationary upper & lower palpebral eyelid arches outside clearance gap
      ctx.strokeStyle = "#334155";
      ctx.lineWidth = Math.max(2.6, eyeW * 0.10);
      ctx.lineCap = "round";
      ctx.beginPath();
      ctx.arc(ex, eyeY, eyeRotorR + 3.2, -Math.PI * 0.88, -Math.PI * 0.12);
      ctx.stroke();
      ctx.lineWidth = Math.max(2.0, eyeW * 0.075);
      ctx.beginPath();
      ctx.arc(ex, eyeY, eyeRotorR + 2.8, Math.PI * 0.14, Math.PI * 0.86);
      ctx.stroke();

      if (pose.part === "assembly") {
        draw3DEyeballTurret(ex, eyeY, eyeRotorR, s, pose);
      } else {
        drawRatchetAxleSvg(ex, eyeY, 3.4 * pxPerMm);
      }
    } else {
      const isWink = state.expr_preset === "wink" && s === 1;
      const isSkepticalL = state.expr_preset === "skeptical" && s === -1;
      const open = isWink ? 0.08 : isSkepticalL ? Math.max(0.35, state.eye_openness * 0.8) : state.eye_openness;
      const eyeH = eyeW * 0.46 * open;

      ctx.save();
      ctx.translate(ex, eyeY);
      ctx.rotate((-state.eye_tilt * s * Math.PI) / 180);

      if (open > 0.16) {
        ctx.beginPath();
        ctx.moveTo(-s * eyeW * 0.5, eyeW * 0.02);
        ctx.bezierCurveTo(-s * eyeW * 0.22, -eyeH * 0.96, s * eyeW * 0.20, -eyeH * 0.88, s * eyeW * 0.5, -eyeW * 0.02);
        ctx.bezierCurveTo(s * eyeW * 0.22, eyeH * 0.76, -s * eyeW * 0.18, eyeH * 0.68, -s * eyeW * 0.5, eyeW * 0.02);
        ctx.closePath();
        ctx.fillStyle = "#f8fafc";
        ctx.fill();

        ctx.save();
        ctx.clip();
        const gx = state.pupil_gaze_x * eyeW * 0.15;
        const gy = -state.pupil_gaze_y * eyeW * 0.09;
        ctx.fillStyle = "#0284c7";
        ctx.beginPath();
        ctx.arc(gx, gy, eyeW * 0.225 * state.iris_size, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#0f172a";
        ctx.beginPath();
        ctx.arc(gx, gy, eyeW * 0.108 * state.iris_size, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#ffffff";
        ctx.beginPath();
        ctx.arc(gx + eyeW * 0.065, gy - eyeW * 0.055, Math.max(1.8, eyeW * 0.045), 0, Math.PI * 2);
        ctx.fill();
        ctx.restore();

        ctx.strokeStyle = "#334155";
        ctx.lineWidth = Math.max(2.5, eyeW * 0.10);
        ctx.lineCap = "round";
        ctx.stroke();
      } else {
        ctx.strokeStyle = "#1e293b";
        ctx.lineWidth = Math.max(3, eyeW * 0.13);
        ctx.lineCap = "round";
        ctx.beginPath();
        ctx.moveTo(-s * eyeW * 0.52, 0);
        ctx.quadraticCurveTo(0, -eyeW * 0.24, s * eyeW * 0.52, 0);
        ctx.stroke();
      }
      ctx.restore();
    }

    // 2-Tier 3-Segment Eyebrow
    const bhOffset = state.expr_preset === "skeptical" && s === -1 ? eyeW * 0.22 : 0;
    const archPx = state.brow_arch * eyeW * 0.24;
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = Math.max(3.8, eyeW * 0.17);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(ex - s * eyeW * 0.55, browY + bhOffset + state.brow_furrow * eyeW * 0.24);
    ctx.bezierCurveTo(
      ex - s * eyeW * 0.12,
      browY + bhOffset - eyeW * 0.16 - archPx * 0.5,
      ex + s * eyeW * 0.26,
      browY + bhOffset - eyeW * 0.24 - archPx,
      ex + s * eyeW * 0.64,
      browY + bhOffset - state.brow_furrow * eyeW * 0.08 + eyeW * 0.06
    );
    ctx.stroke();
  }

  // Sprued top eyeball turrets on print_plate
  if (isPrintPlate) {
    const yTopEdge = (anat.face_height * 0.50 + padMm + 3.0) * pxPerMm;
    const eyePrintY = cy - (yTopEdge + eyeRotorR + 3.8 * pxPerMm);
    for (const s of [-1, 1]) {
      const eyePrintX = cx + s * (pose.eyeRotorR + 5.2) * pxPerMm;
      ctx.strokeStyle = "#64748b";
      ctx.lineWidth = 2.2 * pxPerMm;
      ctx.beginPath();
      ctx.moveTo(eyePrintX, cy - anat.face_height * 0.42 * pxPerMm);
      ctx.lineTo(eyePrintX, eyePrintY + eyeRotorR - 0.8 * pxPerMm);
      ctx.stroke();
      draw3DEyeballTurret(eyePrintX, eyePrintY, eyeRotorR, s, { ...pose, gazeSpinDeg: 0 });
    }
  }

  // 7. 3D Nasal Pyramid, Alar Wings, Nostrils, Columella & Philtrum
  const nw = fw * 0.195 * state.nose_width;
  const noseBaseY = cy - anat.nose_base_y * pxPerMm;
  const tipY = noseBaseY - (anat.face_width * 0.032 + state.nose_tip_tilt * 3.0) * pxPerMm;
  const curveX = state.nose_bridge_curve * nw * 0.20;

  // Philtrum columns
  const mouthYBase = cy - (pose.isArticulated ? anat.mouth_y + 1.2 : anat.mouth_y - state.jaw_drop * 2.6) * pxPerMm;
  ctx.strokeStyle = "rgba(180, 83, 9, 0.45)";
  ctx.lineWidth = 2.0;
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.moveTo(cx + s * nw * 0.13, noseBaseY);
    ctx.lineTo(cx + s * nw * 0.17, (noseBaseY + mouthYBase) * 0.52);
    ctx.stroke();
  }

  const noseGrad = ctx.createLinearGradient(cx - nw * 0.4, eyeY, cx + nw * 0.4, noseBaseY);
  noseGrad.addColorStop(0, "#fde68a");
  noseGrad.addColorStop(0.55, "#f59e0b");
  noseGrad.addColorStop(1, "#b45309");
  ctx.fillStyle = noseGrad;
  ctx.beginPath();
  ctx.moveTo(cx, eyeY - fw * 0.02);
  ctx.quadraticCurveTo(cx + curveX + nw * 0.24, (eyeY + tipY) * 0.5, cx + nw * 0.50, noseBaseY);
  ctx.quadraticCurveTo(cx, tipY + nw * 0.24, cx - nw * 0.50, noseBaseY);
  ctx.quadraticCurveTo(cx + curveX - nw * 0.24, (eyeY + tipY) * 0.5, cx, eyeY - fw * 0.02);
  ctx.closePath();
  ctx.fill();

  // Pronasale 3D nasal tip highlight
  ctx.fillStyle = "rgba(254, 243, 199, 0.55)";
  ctx.beginPath();
  ctx.arc(cx + curveX * 0.3, tipY + nw * 0.04, nw * 0.18, 0, Math.PI * 2);
  ctx.fill();

  // Recessed nostrils (nares) flanking columella
  ctx.fillStyle = "#0f172a";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.ellipse(cx + s * nw * 0.29, noseBaseY - nw * 0.03, nw * 0.115, nw * 0.072, s * 0.4, 0, Math.PI * 2);
    ctx.fill();
  }

  // 8. Beard & Mustache
  if (state.beard_style && state.beard_style !== "none") {
    ctx.fillStyle = "rgba(15, 23, 42, 0.92)";
    if (["goatee", "full_beard", "stubble"].includes(state.beard_style)) {
      const bw = state.beard_style === "goatee" ? fw * 0.22 : fw * 0.44 * anat.jaw_taper;
      const dropPx = state.beard_style === "stubble" ? 0 : state.beard_length * fh * 0.11;
      ctx.beginPath();
      ctx.ellipse(cx, cy + fh * 0.36 + dropPx * 0.5, bw, fh * 0.18 + dropPx * 0.5, 0, 0, Math.PI * 2);
      ctx.fill();
    }
    if (["chevron_mustache", "handlebar_mustache", "full_beard", "goatee"].includes(state.beard_style)) {
      const my = (noseBaseY + mouthYBase) * 0.5;
      const curlDy = state.beard_style === "handlebar_mustache" ? -(state.mustache_curl * 18 + 4) : 6;
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = Math.max(5, fw * 0.052);
      ctx.lineCap = "round";
      for (const s of [-1, 1]) {
        ctx.beginPath();
        ctx.moveTo(cx + s * 2, my - 2);
        ctx.bezierCurveTo(cx + s * mw * 0.2, my - 7, cx + s * mw * 0.38, my + 6, cx + s * mw * 0.56, my + curlDy);
        ctx.stroke();
      }
    }
  }

  // 9. Upper Cupid's-Bow Lip, Upper Dental Arch & Articulated Dovetail Lower Jaw Slider
  const cornerY = mouthYBase - state.mouth_smile * mw * 0.20;
  const openH = (state.mouth_openness * 0.24 + (pose.isArticulated ? 0.12 : state.jaw_drop * 0.14)) * mw;

  if (pose.isArticulated && pose.part !== "assembly") {
    // Exposed captive 45-deg dovetail channel on Part [A]
    const bayY = cy - (pose.jawBayY - 4.0) * pxPerMm;
    ctx.fillStyle = "#1e293b";
    ctx.strokeStyle = "#475569";
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.roundRect(cx - (shoeW + 4) * 0.5, bayY - (shoeD + 20) * 0.5, shoeW + 4, shoeD + 20, 6);
    ctx.fill();
    ctx.stroke();
  } else if (openH > 2.5 || pose.isArticulated) {
    // Dark oral pharynx cavity behind upper/lower teeth
    const jawExtraPx = pose.isArticulated ? Math.abs(pose.jawSlideMm) * pxPerMm : 0;
    ctx.fillStyle = "#0f172a";
    ctx.beginPath();
    ctx.moveTo(cx - mw * 0.48, cornerY);
    ctx.quadraticCurveTo(cx, mouthYBase - openH * 0.45, cx + mw * 0.48, cornerY);
    ctx.quadraticCurveTo(cx, mouthYBase + openH * 0.72 + jawExtraPx * 1.4, cx - mw * 0.48, cornerY);
    ctx.closePath();
    ctx.fill();
  }

  // Sculpted upper dental arch (6 individual upper incisors/canines with embrasures)
  if (openH > 2.5 || pose.isArticulated) {
    const toothW = mw * 0.088;
    ctx.fillStyle = "#f8fafc";
    ctx.strokeStyle = "#cbd5e1";
    ctx.lineWidth = 0.8;
    for (let ti = -2.5; ti <= 2.5; ti += 1.0) {
      const tx = cx + ti * (toothW + 1.0);
      ctx.beginPath();
      ctx.roundRect(tx - toothW * 0.5, mouthYBase - openH * 0.28, toothW, Math.max(4.0, openH * 0.34), 1.8);
      ctx.fill();
      ctx.stroke();
    }
  }

  // 2-Tier 3D-Cushioned Upper Cupid's-Bow Lip
  ctx.strokeStyle = "#dc2626";
  ctx.lineWidth = lipT;
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.5, cornerY);
  ctx.bezierCurveTo(
    cx - mw * 0.2,
    mouthYBase - openH * 0.45 - lipT * 0.6,
    cx - mw * 0.08,
    mouthYBase - openH * 0.45 - lipT * 0.95,
    cx,
    mouthYBase - openH * 0.45 - lipT * 0.28
  );
  ctx.bezierCurveTo(
    cx + mw * 0.08,
    mouthYBase - openH * 0.45 - lipT * 0.95,
    cx + mw * 0.2,
    mouthYBase - openH * 0.45 - lipT * 0.6,
    cx + mw * 0.5,
    cornerY
  );
  ctx.stroke();

  if (!pose.isArticulated) {
    // Static lower lip
    ctx.beginPath();
    ctx.moveTo(cx - mw * 0.5, cornerY);
    ctx.quadraticCurveTo(cx, mouthYBase + openH * 0.65 + lipT * 0.55, cx + mw * 0.5, cornerY);
    ctx.stroke();
  } else if (pose.part === "assembly") {
    // Articulated movable lower lip, teeth, tongue & chin shuttle sliding in dovetail bay
    const jawY = cy - (pose.jawBayY + pose.jawSlideMm) * pxPerMm;
    drawMovableJawShuttle(cx, jawY, mw, lipT, shoeW, shoeD, false);
  } else if (isPrintPlate) {
    // Sprued bottom jaw shuttle on Z=0 print plate
    const isBust = state.form_factor === "sculpted_bust";
    const yBotEdge = -(anat.face_height * (isBust ? 0.68 : 0.50) + padMm);
    const jawPrintY = cy - (yBotEdge - pose.shoeD * 0.5 - 4.2) * pxPerMm;
    ctx.strokeStyle = "#64748b";
    ctx.lineWidth = 2.4 * pxPerMm;
    ctx.beginPath();
    ctx.moveTo(cx, cy - (yBotEdge + 2.5) * pxPerMm);
    ctx.lineTo(cx, jawPrintY - shoeD * 0.5 + 0.8 * pxPerMm);
    ctx.stroke();
    drawMovableJawShuttle(cx, jawPrintY, mw, lipT, shoeW, shoeD, true);
  }

  ctx.restore();
}

function downloadBlob(content, filename, mime = "text/plain") {
  const blob = new Blob([content], { type: mime });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

document.getElementById("expr_preset").addEventListener("change", (e) => {
  const preset = e.target.value;
  state.expr_preset = preset;
  if (FACE_EXPRESSION_PRESETS[preset]) {
    Object.assign(state, FACE_EXPRESSION_PRESETS[preset]);
    syncInputsFromState();
  }
  drawFacePreview();
});

for (const id of SLIDER_IDS) {
  document.getElementById(id)?.addEventListener("input", (e) => {
    state[id] = Number(e.target.value);
    if (FACS_SLIDER_IDS.has(id)) {
      state.expr_preset = "custom";
      const presetEl = document.getElementById("expr_preset");
      if (presetEl) presetEl.value = "custom";
    }
    syncInputsFromState();
    drawFacePreview();
  });
}

for (const id of SELECT_IDS) {
  if (id === "expr_preset") continue;
  document.getElementById(id)?.addEventListener("change", (e) => {
    state[id] = e.target.value;
    drawFacePreview();
  });
}

// Interactive canvas pointer drag to steer gaze & kinetic pose
let isDraggingCanvas = false;
canvas.addEventListener("pointerdown", (e) => {
  isDraggingCanvas = true;
  handleCanvasPointer(e);
});
window.addEventListener("pointerup", () => {
  isDraggingCanvas = false;
});
canvas.addEventListener("pointermove", (e) => {
  if (isDraggingCanvas) handleCanvasPointer(e);
});

function handleCanvasPointer(e) {
  const rect = canvas.getBoundingClientRect();
  const nx = ((e.clientX - rect.left) / Math.max(1, rect.width)) * 2 - 1;
  const ny = 1 - ((e.clientY - rect.top) / Math.max(1, rect.height)) * 2;
  state.pupil_gaze_x = Math.max(-1, Math.min(1, Number((nx * 1.25).toFixed(2))));
  state.pupil_gaze_y = Math.max(-1, Math.min(1, Number((ny * 1.25).toFixed(2))));
  state.turn_angle = Math.round(((nx + 1) * 0.5) * 180);
  syncInputsFromState();
  drawFacePreview();
}

animateBtn?.addEventListener("click", () => {
  if (animFrameId !== null) {
    cancelAnimationFrame(animFrameId);
    animFrameId = null;
    animateBtn.textContent = "▶ Animate Physics";
    statusEl.textContent = "Kinetic animation paused.";
    return;
  }
  state.mechanism_mode = "articulated";
  if (state.part === "print_plate") state.part = "assembly";
  animateBtn.textContent = "⏸ Pause Physics";
  statusEl.textContent = "Animating conjugate eyeball gaze ratchets, captive dovetail jaw & ear rotors…";
  const tick = () => {
    state.turn_angle = (Number(state.turn_angle || 0) + 2) % 360;
    syncInputsFromState();
    drawFacePreview();
    animFrameId = requestAnimationFrame(tick);
  };
  animFrameId = requestAnimationFrame(tick);
});

document.getElementById("downloadScadBtn").addEventListener("click", () => {
  // Default exported .scad to "print_plate" when viewing "assembly" so the downloaded file slices directly on Z=0
  const exportState = state.part === "assembly" ? { ...state, part: "print_plate" } : state;
  const scad = generateFaceScadSource(baseScadCode, exportState);
  const filename = buildFaceFilename(exportState, "scad");
  downloadBlob(scad, filename, "text/plain;charset=utf-8");
  statusEl.textContent = `Downloaded ${filename} (part="${exportState.part}", mode="${exportState.mechanism_mode}")`;
});

document.getElementById("download3mfBtn").addEventListener("click", async () => {
  try {
    statusEl.textContent = "Packing watertight .3MF archive…";
    const triangles = generateFaceReliefTriangles(state);
    const filename = buildFaceFilename(state, "3mf");
    const tmfBytes = await trianglesToSingleColor3mf(triangles, {
      objectName: filename.replace(/\.3mf$/i, ""),
      colorName: "PLA Portrait Gold",
      colorHex: "#F59E0B",
    });
    downloadBlob(tmfBytes, filename, "application/vnd.ms-package.3dmanufacturing-3dmodel+xml");
    statusEl.textContent = `Exported ${filename} (${Math.floor(triangles.length / 9).toLocaleString()} watertight triangles)`;
  } catch (err) {
    statusEl.textContent = `3MF export error: ${err?.message || err}`;
  }
});

loadBaseScad().then(() => {
  syncInputsFromState();
  drawFacePreview();
});

// ============================================================================
// WEBCAM MEDIAPIPE FACELANDMARKER + HARK ACTIVE-SPEAKER WIRING
// ============================================================================
const webcamVideoEl = document.getElementById("webcamVideo");
const webcamOverlayEl = document.getElementById("webcamOverlay");
const speakerTelemetryEl = document.getElementById("speakerTelemetry");
const vadMeterFillEl = document.getElementById("vadMeterFill");
const autoLockSpeakerEl = document.getElementById("autoLockSpeaker");
const fitPersonalAnatomyEl = document.getElementById("fitPersonalAnatomy");
const freezePoseBtn = document.getElementById("freezePoseBtn");

const webcamCtrl = new FaceWebcamController({
  videoEl: webcamVideoEl,
  overlayCanvasEl: webcamOverlayEl,
  onStatusChange: (msg) => {
    if (statusEl) statusEl.textContent = msg;
  },
  onFrameResult: (res) => {
    const vadPct = Math.round(Math.min(100, Math.max(4, (res.audioLevel || 0) * 100)));
    if (vadMeterFillEl) vadMeterFillEl.style.width = `${vadPct}%`;

    if (!res.activeFace) {
      if (speakerTelemetryEl) {
        speakerTelemetryEl.innerHTML = `<strong>No face detected in frame.</strong> Position 1–4 faces in front of the camera.`;
      }
      return;
    }

    const autoLock = autoLockSpeakerEl ? autoLockSpeakerEl.checked : true;
    const fitAnat = fitPersonalAnatomyEl ? fitPersonalAnatomyEl.checked : true;
    const targetFace = autoLock ? res.activeFace : res.faces[0] || res.activeFace;

    if (fitAnat && targetFace.anatomy) {
      Object.assign(state, targetFace.anatomy);
    }
    if (targetFace.expression) {
      const {
        eye_openness,
        pupil_gaze_x,
        pupil_gaze_y,
        brow_height,
        brow_arch,
        brow_furrow,
        mouth_smile,
        mouth_openness,
        jaw_drop,
        cheek_puff,
        turn_angle,
      } = targetFace.expression;
      Object.assign(state, {
        expr_preset: "custom",
        eye_openness,
        pupil_gaze_x,
        pupil_gaze_y,
        brow_height,
        brow_arch,
        brow_furrow,
        mouth_smile,
        mouth_openness,
        jaw_drop,
        cheek_puff,
        turn_angle,
      });
    }

    if (speakerTelemetryEl) {
      const badges = res.faces
        .map(
          (f) =>
            `<span style="display:inline-block;margin-right:6px;padding:1px 6px;border-radius:4px;background:${
              f.index === targetFace.index ? "rgba(16,185,129,0.25)" : "rgba(51,65,85,0.4)"
            };border:1px solid ${f.index === targetFace.index ? "#10b981" : "#475569"};">` +
            `${f.isSpeaking ? "🗣️" : "😶"} #${f.index + 1} (${f.anatomy.face_shape}, score ${f.speakerScore.toFixed(2)})</span>`
        )
        .join("");
      speakerTelemetryEl.innerHTML =
        `<div><strong>Active Target: Speaker #${targetFace.index + 1}</strong> · ` +
        `Shape <code>${targetFace.anatomy.face_shape}</code> · ` +
        `Expression <code>${targetFace.expression.detected_preset}</code> · ` +
        `Mouth Open <code>${Math.round(targetFace.expression.mouth_openness * 100)}%</code></div>` +
        `<div style="margin-top:4px;">${badges}</div>`;
    }

    syncInputsFromState();
    drawFacePreview();
  },
});

document.getElementById("startWebcamBtn")?.addEventListener("click", () => {
  webcamCtrl.startWebcam();
});

document.getElementById("simSpeakersBtn")?.addEventListener("click", () => {
  webcamCtrl.startSimulatedSpeakers();
});

freezePoseBtn?.addEventListener("click", () => {
  const isFrozen = webcamCtrl.toggleFreeze();
  freezePoseBtn.textContent = isFrozen ? "▶ Resume Live Tracking" : "❄️ Freeze Pose";
  if (statusEl) {
    statusEl.textContent = isFrozen
      ? "Frozen active speaker's 3D facial anatomy & expression — ready to download .SCAD or .3MF!"
      : "Resumed live webcam & active-speaker tracking.";
  }
});

document.getElementById("stopWebcamBtn")?.addEventListener("click", () => {
  webcamCtrl.stop();
  if (vadMeterFillEl) vadMeterFillEl.style.width = "0%";
  if (statusEl) statusEl.textContent = "Webcam & active-speaker tracking stopped.";
});

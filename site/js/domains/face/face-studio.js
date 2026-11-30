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
  "eye_asymmetry",
  "eye_tilt",
  "iris_size",
  "brow_height",
  "brow_arch",
  "brow_furrow",
  "brow_asymmetry",
  "pupil_gaze_x",
  "pupil_gaze_y",
  "head_roll",
  "head_yaw",
  "head_pitch",
  "mouth_smile",
  "mouth_shift_x",
  "mouth_asymmetry",
  "mouth_pucker",
  "upper_lip_raise",
  "lower_lip_depress",
  "mouth_openness",
  "lip_fullness",
  "jaw_drop",
  "jaw_shift_x",
  "tongue_protrusion",
  "cheek_puff",
  "nose_width",
  "nose_length",
  "nose_bridge_curve",
  "nose_tip_tilt",
  "ear_size",
  "ear_protrusion",
  "hair_length",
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
  "eye_asymmetry",
  "eye_tilt",
  "brow_height",
  "brow_arch",
  "brow_furrow",
  "brow_asymmetry",
  "mouth_smile",
  "mouth_shift_x",
  "mouth_asymmetry",
  "mouth_pucker",
  "upper_lip_raise",
  "lower_lip_depress",
  "mouth_openness",
  "jaw_drop",
  "jaw_shift_x",
  "tongue_protrusion",
  "cheek_puff",
]);

let activeControlSpots = [];
let activeDragSpot = null;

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
  ctx.rotate(((side * -5 + side * wiggleDeg) * Math.PI) / 180);

  // Outer helix 3D shaded auricle in warm portrait skin tones
  const earGrad = ctx.createLinearGradient(-earW * 0.5, -earH * 0.5, earW * 0.5, earH * 0.5);
  earGrad.addColorStop(0, "#f2c6a8");
  earGrad.addColorStop(0.55, "#d89a74");
  earGrad.addColorStop(1, "#9c5e3e");
  ctx.fillStyle = earGrad;
  ctx.beginPath();
  ctx.ellipse(side * earW * 0.08, 0, earW * 0.48, earH * 0.48, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.strokeStyle = "rgba(120, 62, 38, 0.55)";
  ctx.lineWidth = 1.3;
  ctx.stroke();

  // Recessed concha cavum bowl
  const conchaGrad = ctx.createRadialGradient(
    side * earW * 0.02,
    -earH * 0.02,
    1,
    side * earW * 0.05,
    -earH * 0.02,
    earH * 0.24
  );
  conchaGrad.addColorStop(0, "#7c4329");
  conchaGrad.addColorStop(1, "#b57452");
  ctx.fillStyle = conchaGrad;
  ctx.beginPath();
  ctx.ellipse(side * earW * 0.05, -earH * 0.02, earW * 0.25, earH * 0.23, 0, 0, Math.PI * 2);
  ctx.fill();

  // Antihelix Y-crura ridge & tragus tab
  ctx.strokeStyle = "rgba(247, 214, 190, 0.65)";
  ctx.lineWidth = Math.max(1.8, earW * 0.095);
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.arc(side * earW * 0.07, -earH * 0.03, earW * 0.28, -Math.PI * 0.42, Math.PI * 0.42, side < 0);
  ctx.stroke();

  ctx.fillStyle = "#dfa37e";
  ctx.beginPath();
  ctx.arc(-side * earW * 0.16, earH * 0.03, Math.max(2.4, earW * 0.14), 0, Math.PI * 2);
  ctx.fill();

  ctx.restore();
}

/**
 * Render an anatomically lifelike almond-hooded human eye with palpebral fissure clipping,
 * upper eyelid cast shadow, multi-ring iris with limbal ring & radial stroma fibers,
 * dual corneal catchlights, medial lacrimal caruncle, supratarsal crease, and eyelashes.
 */
function drawNaturalHumanEye(ex, eyeY, eyeW, side, pose, isArticulated = false) {
  const eyeAsym = Number(state.eye_asymmetry ?? 0.0);
  const isWink = state.expr_preset === "wink" && side === 1 && Math.abs(eyeAsym) < 0.05;
  const isSkepticalL = state.expr_preset === "skeptical" && side === -1 && Math.abs(eyeAsym) < 0.05;
  const baseOpen = Number(state.eye_openness ?? 0.88) + side * eyeAsym * 0.42;
  const rawOpen = isWink
    ? 0.08
    : isSkepticalL
    ? Math.max(0.35, baseOpen * 0.82)
    : baseOpen;
  const open = Math.max(0.08, Math.min(1.28, rawOpen));
  const eyeH = eyeW * 0.34 * open;

  ctx.save();
  ctx.translate(ex, eyeY);
  ctx.rotate((-Number(state.eye_tilt ?? 4) * side * Math.PI) / 180);

  // Soft orbital socket & infraorbital ambient shading
  const orbGrad = ctx.createRadialGradient(0, -eyeW * 0.04, eyeW * 0.1, 0, 0, eyeW * 0.68);
  orbGrad.addColorStop(0, "rgba(124, 67, 41, 0.22)");
  orbGrad.addColorStop(1, "rgba(124, 67, 41, 0.0)");
  ctx.fillStyle = orbGrad;
  ctx.beginPath();
  ctx.ellipse(0, 0, eyeW * 0.66, eyeW * 0.42, 0, 0, Math.PI * 2);
  ctx.fill();

  // Supratarsal upper eyelid crease (folds gently above upper lid margin)
  const creaseY = -Math.max(eyeW * 0.14, eyeH * 0.92 + eyeW * 0.07);
  ctx.strokeStyle = "rgba(115, 58, 34, 0.48)";
  ctx.lineWidth = Math.max(1.3, eyeW * 0.038);
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(-side * eyeW * 0.48, eyeW * 0.01);
  ctx.bezierCurveTo(
    -side * eyeW * 0.22,
    creaseY * 1.05,
    side * eyeW * 0.22,
    creaseY * 0.98,
    side * eyeW * 0.50,
    -eyeW * 0.02
  );
  ctx.stroke();

  if (open > 0.15) {
    // Define natural almond palpebral fissure (medial canthus -> upper arch -> lateral canthus -> lower arch)
    const buildAlmondPath = () => {
      ctx.beginPath();
      ctx.moveTo(-side * eyeW * 0.52, eyeW * 0.03);
      ctx.bezierCurveTo(
        -side * eyeW * 0.24,
        -eyeH * 1.02,
        side * eyeW * 0.20,
        -eyeH * 0.96,
        side * eyeW * 0.52,
        -eyeW * 0.02
      );
      ctx.bezierCurveTo(
        side * eyeW * 0.22,
        eyeH * 0.78,
        -side * eyeW * 0.20,
        eyeH * 0.72,
        -side * eyeW * 0.52,
        eyeW * 0.03
      );
      ctx.closePath();
    };

    buildAlmondPath();
    const scleraGrad = ctx.createRadialGradient(0, 0, eyeW * 0.05, 0, 0, eyeW * 0.54);
    scleraGrad.addColorStop(0, "#ffffff");
    scleraGrad.addColorStop(0.68, "#f1f5f9");
    scleraGrad.addColorStop(1, "#cbd5e1");
    ctx.fillStyle = scleraGrad;
    ctx.fill();

    // Clip iris, pupil, caruncle, and upper-lid shadow strictly inside the almond palpebral opening
    ctx.save();
    buildAlmondPath();
    ctx.clip();

    // Gaze offset (uses pupil_gaze_x / pupil_gaze_y + optional physics animation wave)
    const animGazeX =
      isArticulated && animFrameId !== null
        ? Math.sin(((pose.turnDeg || 0) * Math.PI) / 90) * eyeW * 0.11
        : 0;
    const gx = Number(state.pupil_gaze_x ?? 0) * eyeW * 0.17 + animGazeX;
    // Slight upward offset (-eyeW * 0.025) so upper eyelid naturally hoods the top ~20% of the iris
    const gy = -Number(state.pupil_gaze_y ?? 0) * eyeW * 0.10 - eyeW * 0.025;
    const irisR = eyeW * 0.235 * Number(state.iris_size ?? 1.0);

    // Outer dark limbal ring
    ctx.fillStyle = "#162d4c";
    ctx.beginPath();
    ctx.arc(gx, gy, irisR, 0, Math.PI * 2);
    ctx.fill();

    // Multi-stop iris stroma gradient
    const irisGrad = ctx.createRadialGradient(
      gx - irisR * 0.15,
      gy + irisR * 0.15,
      irisR * 0.12,
      gx,
      gy,
      irisR * 0.92
    );
    irisGrad.addColorStop(0, "#5eead4");
    irisGrad.addColorStop(0.45, "#0284c7");
    irisGrad.addColorStop(0.85, "#1e3a8a");
    irisGrad.addColorStop(1, "#0f172a");
    ctx.fillStyle = irisGrad;
    ctx.beginPath();
    ctx.arc(gx, gy, irisR * 0.92, 0, Math.PI * 2);
    ctx.fill();

    // Subtle radial iris stroma fibers
    ctx.strokeStyle = "rgba(186, 230, 253, 0.26)";
    ctx.lineWidth = 0.85;
    for (let k = 0; k < 14; k++) {
      const a = (k * Math.PI * 2) / 14;
      ctx.beginPath();
      ctx.moveTo(gx + Math.cos(a) * irisR * 0.42, gy + Math.sin(a) * irisR * 0.42);
      ctx.lineTo(gx + Math.cos(a) * irisR * 0.86, gy + Math.sin(a) * irisR * 0.86);
      ctx.stroke();
    }

    // Deep circular pupil
    ctx.fillStyle = "#090d16";
    ctx.beginPath();
    ctx.arc(gx, gy, irisR * 0.42, 0, Math.PI * 2);
    ctx.fill();

    // Primary & secondary corneal specular catchlights
    ctx.fillStyle = "rgba(255, 255, 255, 0.94)";
    ctx.beginPath();
    ctx.arc(gx + irisR * 0.28, gy - irisR * 0.26, Math.max(1.7, irisR * 0.18), 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "rgba(255, 255, 255, 0.45)";
    ctx.beginPath();
    ctx.arc(gx - irisR * 0.24, gy + irisR * 0.24, Math.max(1.0, irisR * 0.09), 0, Math.PI * 2);
    ctx.fill();

    // Medial lacrimal caruncle (soft rose tear-duct pad tucked at inner corner)
    ctx.fillStyle = "#e17076";
    ctx.beginPath();
    ctx.ellipse(-side * eyeW * 0.46, eyeW * 0.02, eyeW * 0.065, eyeW * 0.042, 0, 0, Math.PI * 2);
    ctx.fill();

    // Upper eyelid ambient-occlusion cast shadow across top of sclera & iris
    const lidShadow = ctx.createLinearGradient(0, -eyeH * 1.0, 0, -eyeH * 0.15);
    lidShadow.addColorStop(0, "rgba(15, 23, 42, 0.38)");
    lidShadow.addColorStop(1, "rgba(15, 23, 42, 0.0)");
    ctx.fillStyle = lidShadow;
    ctx.fillRect(-eyeW * 0.6, -eyeH * 1.1, eyeW * 1.2, eyeH * 0.95);

    ctx.restore();

    // Lower lid margin waterline
    ctx.strokeStyle = "rgba(128, 68, 44, 0.62)";
    ctx.lineWidth = Math.max(1.3, eyeW * 0.042);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(side * eyeW * 0.52, -eyeW * 0.02);
    ctx.bezierCurveTo(
      side * eyeW * 0.22,
      eyeH * 0.78,
      -side * eyeW * 0.20,
      eyeH * 0.72,
      -side * eyeW * 0.52,
      eyeW * 0.03
    );
    ctx.stroke();

    // Upper ciliary lash line (warm dark espresso-slate, thicker toward lateral arch)
    ctx.strokeStyle = "#1e2430";
    ctx.lineWidth = Math.max(2.2, eyeW * 0.082);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(-side * eyeW * 0.52, eyeW * 0.03);
    ctx.bezierCurveTo(
      -side * eyeW * 0.24,
      -eyeH * 1.02,
      side * eyeW * 0.20,
      -eyeH * 0.96,
      side * eyeW * 0.54,
      -eyeW * 0.03
    );
    ctx.stroke();
  } else {
    // Gently closed / winking eyelid arch
    ctx.strokeStyle = "#1e2430";
    ctx.lineWidth = Math.max(2.4, eyeW * 0.09);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(-side * eyeW * 0.50, 0);
    ctx.quadraticCurveTo(0, eyeW * 0.16, side * eyeW * 0.52, -eyeW * 0.02);
    ctx.stroke();
  }

  ctx.restore();
}

/**
 * Render a unified, anatomically connected 3D mouth with Cupid's-bow upper vermilion,
 * plush lower lip vermilion meeting at the oral commissures, lateral lip shift (AU30),
 * unilateral smirk asymmetry, orbicularis oris pucker (AU18), upper/lower lip raise/depress,
 * shaded dental arches, and full 3D tongue features.
 */
function drawSculptedMouthAndTongue(cx, mouthY, mwBase, lipTBase, smile, openH, tongueOut) {
  const mShift = Math.max(-1, Math.min(1, Number(state.mouth_shift_x ?? 0)));
  const mAsym = Math.max(-1, Math.min(1, Number(state.mouth_asymmetry ?? 0)));
  const mPuck = Math.max(0, Math.min(1, Number(state.mouth_pucker ?? 0)));
  const uRaise = Math.max(0, Math.min(1, Number(state.upper_lip_raise ?? 0)));
  const lDepress = Math.max(0, Math.min(1, Number(state.lower_lip_depress ?? 0)));

  // Pucker narrows horizontal mouth width and plumps vermilion thickness
  const mw = mwBase * (1.0 - mPuck * 0.28);
  const lipT = lipTBase * (1.0 + mPuck * 0.30);

  // Lateral lip translation & asymmetric corner compression/stretching:
  // When pulling lips laterally toward one side, that corner moves outward while the trailing corner pulls toward the philtrum
  const shiftPx = mShift * mwBase * 0.28;
  const leftSpan = mw * 0.50 * (1.0 - mShift * 0.14);
  const rightSpan = mw * 0.50 * (1.0 + mShift * 0.14);
  const leftCornerX = cx + shiftPx - leftSpan;
  const rightCornerX = cx + shiftPx + rightSpan;
  const stomionX = cx + shiftPx * 0.82;
  const cupidX = cx + shiftPx * 0.68;
  const lowerMidX = cx + shiftPx * 0.86;

  // Vertical corner positions (smile + unilateral smirk asymmetry)
  const baseCornerY = mouthY - smile * mw * 0.17;
  const asymDy = mAsym * mw * 0.16;
  const cornerLY = baseCornerY + asymDy;
  const cornerRY = baseCornerY - asymDy;
  const cornerMeanY = (cornerLY + cornerRY) * 0.5;

  const effOpenH = openH + (uRaise * 0.18 + lDepress * 0.22) * lipT;
  const upperInnerMidY = mouthY - effOpenH * 0.44 - uRaise * lipT * 0.28;
  const lowerInnerMidY = mouthY + effOpenH * 0.56 + lDepress * lipT * 0.32;

  // Trace inner oral aperture path with asymmetric corners & lateral shift
  const traceOralAperture = () => {
    ctx.beginPath();
    ctx.moveTo(leftCornerX + 1.5, cornerLY);
    ctx.bezierCurveTo(
      stomionX - leftSpan * 0.46,
      upperInnerMidY + asymDy * 0.25,
      stomionX + rightSpan * 0.46,
      upperInnerMidY - asymDy * 0.25,
      rightCornerX - 1.5,
      cornerRY
    );
    ctx.bezierCurveTo(
      lowerMidX + rightSpan * 0.48,
      lowerInnerMidY - asymDy * 0.20,
      lowerMidX - leftSpan * 0.48,
      lowerInnerMidY + asymDy * 0.20,
      leftCornerX + 1.5,
      cornerLY
    );
    ctx.closePath();
  };

  // 1. Oral Cavity, Curved Upper/Lower Dental Arches & Intra-Oral Tongue Base
  if (effOpenH > 1.4 || tongueOut > 0.04) {
    ctx.save();
    traceOralAperture();
    const cavGrad = ctx.createRadialGradient(stomionX, mouthY, mw * 0.04, stomionX, mouthY, mw * 0.52);
    cavGrad.addColorStop(0, "#2b0d12");
    cavGrad.addColorStop(1, "#4a1820");
    ctx.fillStyle = cavGrad;
    ctx.fill();
    ctx.clip();

    // Curved Upper Dental Arch (anchored closer to maxillary midline, shifting only 35% with lips)
    const dentalCenterX = cx + shiftPx * 0.35;
    const archW = mwBase * 0.70;
    const toothCount = 6;
    const toothStep = archW / toothCount;
    const toothH = Math.max(3.5, Math.min(lipT * 0.75, effOpenH * 0.44 + 2.2));
    for (let i = 0; i < toothCount; i++) {
      const norm = (i + 0.5) / toothCount - 0.5;
      const tx = dentalCenterX + norm * archW;
      const archCurveY = upperInnerMidY - 1.5 + Math.abs(norm) * mwBase * 0.06;
      const wFactor = 1.0 - Math.abs(norm) * 0.35;
      const tw = toothStep * 0.92 * wFactor;
      const shade = Math.round(250 - Math.abs(norm) * 55);
      ctx.fillStyle = `rgb(${shade}, ${shade - 4}, ${shade - 12})`;
      ctx.strokeStyle = "rgba(148, 163, 184, 0.45)";
      ctx.lineWidth = 0.7;
      ctx.beginPath();
      ctx.roundRect(tx - tw * 0.5, archCurveY - toothH * 0.35, tw, toothH, [1, 1, 3, 3]);
      ctx.fill();
      ctx.stroke();
    }

    // Intra-oral tongue dorsum visible inside the open mouth
    const intraTongueGrad = ctx.createRadialGradient(
      stomionX,
      lowerInnerMidY - effOpenH * 0.15,
      2,
      stomionX,
      lowerInnerMidY,
      mw * 0.32
    );
    intraTongueGrad.addColorStop(0, "#f43f5e");
    intraTongueGrad.addColorStop(0.7, "#e11d48");
    intraTongueGrad.addColorStop(1, "#881337");
    ctx.fillStyle = intraTongueGrad;
    ctx.beginPath();
    ctx.ellipse(
      stomionX,
      lowerInnerMidY - effOpenH * 0.05,
      mw * 0.28,
      Math.max(3.2, effOpenH * 0.38),
      0,
      0,
      Math.PI * 2
    );
    ctx.fill();

    // Subtle lower teeth when mouth is wide open and tongue is not covering the lower lip
    if (effOpenH > 5.5 && tongueOut < 0.22) {
      const lToothH = Math.max(2.5, effOpenH * 0.24);
      for (let i = 0; i < 6; i++) {
        const norm = (i + 0.5) / 6 - 0.5;
        const tx = (cx + shiftPx * 0.55) + norm * (mwBase * 0.60);
        const tw = (mwBase * 0.60) / 6 * 0.88;
        ctx.fillStyle = "#f1ede4";
        ctx.beginPath();
        ctx.roundRect(tx - tw * 0.5, lowerInnerMidY - lToothH * 0.65, tw, lToothH, [2.5, 2.5, 1, 1]);
        ctx.fill();
      }
    }

    ctx.restore();
  }

  // 2. Plush Lower Lip Vermilion Cushion (connected smoothly at displaced left/right oral commissures)
  const lowerOuterMidY = lowerInnerMidY + lipT * 1.18;
  const lowerLipGrad = ctx.createLinearGradient(lowerMidX, lowerInnerMidY - 1, lowerMidX, lowerOuterMidY);
  lowerLipGrad.addColorStop(0, "#d95b66");
  lowerLipGrad.addColorStop(0.42, "#e56b75");
  lowerLipGrad.addColorStop(1, "#9e333f");
  ctx.fillStyle = lowerLipGrad;
  ctx.beginPath();
  ctx.moveTo(leftCornerX, cornerLY);
  ctx.bezierCurveTo(
    stomionX - leftSpan * 0.48,
    lowerInnerMidY + asymDy * 0.22,
    stomionX + rightSpan * 0.48,
    lowerInnerMidY - asymDy * 0.22,
    rightCornerX,
    cornerRY
  );
  ctx.bezierCurveTo(
    lowerMidX + rightSpan * 0.58,
    lowerOuterMidY - asymDy * 0.30,
    lowerMidX - leftSpan * 0.58,
    lowerOuterMidY + asymDy * 0.30,
    leftCornerX,
    cornerLY
  );
  ctx.closePath();
  ctx.fill();

  // Lower lip central specular sheen (follows lateral lip shift)
  if (tongueOut < 0.35) {
    ctx.strokeStyle = "rgba(255, 228, 230, 0.36)";
    ctx.lineWidth = Math.max(1.4, lipT * 0.20);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(lowerMidX - mw * 0.16, (lowerInnerMidY + lowerOuterMidY) * 0.5 + asymDy * 0.12);
    ctx.quadraticCurveTo(
      lowerMidX,
      lowerInnerMidY + lipT * 0.62,
      lowerMidX + mw * 0.16,
      (lowerInnerMidY + lowerOuterMidY) * 0.5 - asymDy * 0.12
    );
    ctx.stroke();
  }

  // 3. Protruding 3D Anatomical Tongue (Dorsum, Rounded Apex Tip, Median Lingual Sulcus & Papillae)
  if (tongueOut > 0.04) {
    const tCenterX = stomionX;
    const tRootY = upperInnerMidY + Math.min(effOpenH * 0.36, lipT * 0.46);
    const tHalfW = mw * (0.24 + tongueOut * 0.11);
    const tProtrudeLen = effOpenH * 0.42 + lipT * (0.65 + tongueOut * 2.55);
    const tTipY = tRootY + tProtrudeLen;

    ctx.save();
    // Cast shadow of protruding tongue onto lower lip & labiomental chin sulcus
    ctx.fillStyle = "rgba(42, 12, 18, 0.32)";
    ctx.beginPath();
    ctx.moveTo(tCenterX - tHalfW * 0.95, Math.max(tRootY + 2, lowerInnerMidY - 1));
    ctx.bezierCurveTo(
      tCenterX - tHalfW * 1.08,
      tRootY + tProtrudeLen * 0.66,
      tCenterX - tHalfW * 0.62,
      tTipY + 4.2,
      tCenterX,
      tTipY + 4.5
    );
    ctx.bezierCurveTo(
      tCenterX + tHalfW * 0.62,
      tTipY + 4.2,
      tCenterX + tHalfW * 1.08,
      tRootY + tProtrudeLen * 0.66,
      tCenterX + tHalfW * 0.95,
      Math.max(tRootY + 2, lowerInnerMidY - 1)
    );
    ctx.closePath();
    ctx.fill();

    // 3D Bilobed Tongue Body & Rounded U-Shaped Lingual Apex
    const tongueGrad = ctx.createRadialGradient(
      tCenterX - tHalfW * 0.14,
      tRootY + tProtrudeLen * 0.54,
      tHalfW * 0.10,
      tCenterX,
      tRootY + tProtrudeLen * 0.46,
      Math.max(tHalfW * 1.28, tProtrudeLen * 0.88)
    );
    tongueGrad.addColorStop(0, "#fda4af");
    tongueGrad.addColorStop(0.36, "#fb7185");
    tongueGrad.addColorStop(0.74, "#e11d48");
    tongueGrad.addColorStop(1, "#9f1239");

    const traceOuterTongueU = () => {
      ctx.moveTo(tCenterX - tHalfW * 0.92, tRootY);
      ctx.bezierCurveTo(
        tCenterX - tHalfW * 1.10,
        tRootY + tProtrudeLen * 0.56,
        tCenterX - tHalfW * 0.64,
        tTipY,
        tCenterX,
        tTipY
      );
      ctx.bezierCurveTo(
        tCenterX + tHalfW * 0.64,
        tTipY,
        tCenterX + tHalfW * 1.10,
        tRootY + tProtrudeLen * 0.56,
        tCenterX + tHalfW * 0.92,
        tRootY
      );
    };

    ctx.fillStyle = tongueGrad;
    ctx.beginPath();
    traceOuterTongueU();
    ctx.quadraticCurveTo(tCenterX, tRootY - 2.0, tCenterX - tHalfW * 0.92, tRootY);
    ctx.closePath();
    ctx.fill();

    // Soft ambient shadow cast by upper teeth across the intra-oral tongue root
    const rootShadow = ctx.createLinearGradient(0, tRootY - 2, 0, tRootY + tProtrudeLen * 0.30);
    rootShadow.addColorStop(0, "rgba(43, 13, 18, 0.52)");
    rootShadow.addColorStop(1, "rgba(43, 13, 18, 0.0)");
    ctx.fillStyle = rootShadow;
    ctx.beginPath();
    traceOuterTongueU();
    ctx.closePath();
    ctx.fill();

    ctx.strokeStyle = "rgba(136, 19, 55, 0.62)";
    ctx.lineWidth = 1.35;
    ctx.lineCap = "round";
    ctx.beginPath();
    traceOuterTongueU();
    ctx.stroke();

    // Bilateral Lingual Lobe Highlights flanking the central sulcus
    for (const s of [-1, 1]) {
      ctx.fillStyle = "rgba(255, 228, 230, 0.28)";
      ctx.beginPath();
      ctx.ellipse(
        tCenterX + s * tHalfW * 0.36,
        tRootY + tProtrudeLen * 0.54,
        tHalfW * 0.23,
        tProtrudeLen * 0.28,
        (s * -8 * Math.PI) / 180,
        0,
        Math.PI * 2
      );
      ctx.fill();
    }

    // Median Lingual Sulcus
    const sulcusGrad = ctx.createLinearGradient(tCenterX, tRootY + 1, tCenterX, tTipY - 3.0);
    sulcusGrad.addColorStop(0, "rgba(136, 19, 55, 0.76)");
    sulcusGrad.addColorStop(0.75, "rgba(159, 18, 57, 0.54)");
    sulcusGrad.addColorStop(1, "rgba(159, 18, 57, 0.10)");
    ctx.strokeStyle = sulcusGrad;
    ctx.lineWidth = Math.max(1.8, tHalfW * 0.095);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(tCenterX, tRootY + 1);
    ctx.lineTo(tCenterX, tTipY - Math.max(3.0, tProtrudeLen * 0.13));
    ctx.stroke();

    // Moist specular sheen on the rounded lingual apex tip
    ctx.strokeStyle = "rgba(255, 241, 242, 0.46)";
    ctx.lineWidth = Math.max(1.4, tHalfW * 0.075);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(tCenterX - tHalfW * 0.34, tTipY - tProtrudeLen * 0.16);
    ctx.quadraticCurveTo(tCenterX, tTipY - tProtrudeLen * 0.06, tCenterX + tHalfW * 0.34, tTipY - tProtrudeLen * 0.16);
    ctx.stroke();

    // Subtle Fungiform Papillae Texture
    ctx.fillStyle = "rgba(255, 241, 242, 0.38)";
    const papillaOffsets = [
      [-0.32, 0.36],
      [0.34, 0.38],
      [-0.44, 0.56],
      [0.42, 0.54],
      [-0.24, 0.72],
      [0.26, 0.70],
    ];
    for (const [pxN, pyN] of papillaOffsets) {
      ctx.beginPath();
      ctx.arc(tCenterX + pxN * tHalfW, tRootY + pyN * tProtrudeLen, 1.15, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }

  // 4. Sculpted Cupid's-Bow Upper Lip Vermilion (shears & tilts smoothly with mouth_shift_x & mouth_asymmetry)
  const cupidPeakY = upperInnerMidY - lipT * 0.92;
  const cupidDipY = upperInnerMidY - lipT * 0.62;
  const cupidPeakLY = cupidPeakY + asymDy * 0.18;
  const cupidPeakRY = cupidPeakY - asymDy * 0.18;
  const upperLipGrad = ctx.createLinearGradient(cupidX, cupidPeakY, cupidX, upperInnerMidY + 2);
  upperLipGrad.addColorStop(0, "#c84b57");
  upperLipGrad.addColorStop(0.6, "#b83b48");
  upperLipGrad.addColorStop(1, "#82232d");
  ctx.fillStyle = upperLipGrad;
  ctx.beginPath();
  ctx.moveTo(leftCornerX, cornerLY);
  // Left outer slope up to left Cupid's-bow peak
  ctx.bezierCurveTo(
    leftCornerX + leftSpan * 0.34,
    cornerLY - lipT * 0.55,
    cupidX - mw * 0.20,
    cupidPeakLY,
    cupidX - mw * 0.10,
    cupidPeakLY
  );
  // Central Cupid's-bow V-dip
  ctx.bezierCurveTo(
    cupidX - mw * 0.04,
    cupidDipY,
    cupidX + mw * 0.04,
    cupidDipY,
    cupidX + mw * 0.10,
    cupidPeakRY
  );
  // Right Cupid's-bow peak down to right oral commissure
  ctx.bezierCurveTo(
    cupidX + mw * 0.20,
    cupidPeakRY,
    rightCornerX - rightSpan * 0.34,
    cornerRY - lipT * 0.55,
    rightCornerX,
    cornerRY
  );
  // Inner upper stomion margin back to left oral commissure
  ctx.bezierCurveTo(
    stomionX + rightSpan * 0.44,
    upperInnerMidY - asymDy * 0.20 + (effOpenH <= 1.4 ? 0.6 : 0),
    stomionX - leftSpan * 0.44,
    upperInnerMidY + asymDy * 0.20 + (effOpenH <= 1.4 ? 0.6 : 0),
    leftCornerX,
    cornerLY
  );
  ctx.closePath();
  ctx.fill();

  // Soft stomion parting line
  ctx.strokeStyle = "rgba(88, 22, 31, 0.62)";
  ctx.lineWidth = 1.25;
  ctx.beginPath();
  ctx.moveTo(leftCornerX, cornerLY);
  ctx.bezierCurveTo(
    stomionX - leftSpan * 0.44,
    upperInnerMidY + asymDy * 0.20,
    stomionX + rightSpan * 0.44,
    upperInnerMidY - asymDy * 0.20,
    rightCornerX,
    cornerRY
  );
  ctx.stroke();

  // Soft feathered oral commissure shadow folds (no hard circular spots!)
  for (const [cxCorner, cyCorner, sideSign] of [
    [leftCornerX, cornerLY, -1],
    [rightCornerX, cornerRY, 1],
  ]) {
    const isPulledSide = sideSign * mShift > 0.08 || -sideSign * mAsym > 0.08;
    const dimpleR = Math.max(3.5, lipT * (isPulledSide ? 0.68 : 0.46));
    const dimpleGrad = ctx.createRadialGradient(cxCorner, cyCorner, 0.5, cxCorner, cyCorner, dimpleR);
    dimpleGrad.addColorStop(0, isPulledSide ? "rgba(92, 36, 26, 0.45)" : "rgba(92, 36, 26, 0.26)");
    dimpleGrad.addColorStop(1, "rgba(92, 36, 26, 0.0)");
    ctx.fillStyle = dimpleGrad;
    ctx.beginPath();
    ctx.arc(cxCorner, cyCorner, dimpleR, 0, Math.PI * 2);
    ctx.fill();
  }

  return {
    leftCornerX,
    cornerLY,
    rightCornerX,
    cornerRY,
    cupidX,
    cupidPeakY,
    stomionX,
    lowerMidX,
    lowerOuterMidY,
    cornerMeanY,
  };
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
    tunicGrad.addColorStop(0, "#b45309");
    tunicGrad.addColorStop(0.65, "#7c2d12");
    tunicGrad.addColorStop(1, "#3b1106");
    ctx.fillStyle = tunicGrad;
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.57, fw * 0.58, fh * 0.14, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(124, 45, 18, 0.75)";
    ctx.lineWidth = 1.8;
    ctx.stroke();

    // Upper Chest, Trapezius, Clavicle S-Ridges, Jugular Notch & SCM Neck Column in warm skin tone
    const neckGrad = ctx.createLinearGradient(cx - fw * 0.24, cy + fh * 0.35, cx + fw * 0.24, cy + fh * 0.35);
    neckGrad.addColorStop(0, "#8d5538");
    neckGrad.addColorStop(0.32, "#e0a582");
    neckGrad.addColorStop(0.65, "#c98863");
    neckGrad.addColorStop(1, "#7c472c");
    ctx.fillStyle = neckGrad;
    ctx.beginPath();
    ctx.moveTo(cx - fw * 0.20, cy + fh * 0.22);
    ctx.quadraticCurveTo(cx - fw * 0.21, cy + fh * 0.42, cx - fw * 0.36, cy + fh * 0.52);
    ctx.quadraticCurveTo(cx, cy + fh * 0.60, cx + fw * 0.36, cy + fh * 0.52);
    ctx.quadraticCurveTo(cx + fw * 0.21, cy + fh * 0.42, cx + fw * 0.20, cy + fh * 0.22);
    ctx.closePath();
    ctx.fill();

    // Submental jaw shadow under the chin
    const submentalGrad = ctx.createRadialGradient(cx, cy + fh * 0.33, fw * 0.04, cx, cy + fh * 0.34, fw * 0.24);
    submentalGrad.addColorStop(0, "rgba(74, 36, 19, 0.55)");
    submentalGrad.addColorStop(1, "rgba(74, 36, 19, 0.0)");
    ctx.fillStyle = submentalGrad;
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.34, fw * 0.22, fh * 0.08, 0, 0, Math.PI * 2);
    ctx.fill();

    // Sternocleidomastoid (SCM) V-cords & Clavicle S-ridges
    ctx.strokeStyle = "rgba(247, 214, 190, 0.32)";
    ctx.lineWidth = Math.max(2.2, fw * 0.025);
    ctx.lineCap = "round";
    for (const s of [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(cx + s * fw * 0.18, cy + fh * 0.26);
      ctx.quadraticCurveTo(cx + s * fw * 0.12, cy + fh * 0.38, cx + s * fw * 0.04, cy + fh * 0.49);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(cx + s * fw * 0.05, cy + fh * 0.50);
      ctx.quadraticCurveTo(cx + s * fw * 0.20, cy + fh * 0.47, cx + s * fw * 0.35, cy + fh * 0.51);
      ctx.stroke();
    }
    // Suprasternal jugular notch soft radial shading (no hard dark oval spot)
    const notchGrad = ctx.createRadialGradient(cx, cy + fh * 0.50, 1, cx, cy + fh * 0.50, fw * 0.065);
    notchGrad.addColorStop(0, "rgba(104, 52, 31, 0.34)");
    notchGrad.addColorStop(0.6, "rgba(104, 52, 31, 0.12)");
    notchGrad.addColorStop(1, "rgba(104, 52, 31, 0.0)");
    ctx.fillStyle = notchGrad;
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.50, fw * 0.065, fh * 0.032, 0, 0, Math.PI * 2);
    ctx.fill();
  }

  // 1B. 3D Head Pose / Cervical Tilt Transform (`head_roll`, `head_yaw`, `head_pitch` around neck pivot)
  const headRollDeg = isPrintPlate ? 0 : Math.max(-35, Math.min(35, Number(state.head_roll ?? 0)));
  const headYawDeg = isPrintPlate ? 0 : Math.max(-40, Math.min(40, Number(state.head_yaw ?? 0)));
  const headPitchDeg = isPrintPlate ? 0 : Math.max(-30, Math.min(30, Number(state.head_pitch ?? 0)));
  const rollRad = (headRollDeg * Math.PI) / 180;
  const yawSin = Math.sin((headYawDeg * Math.PI) / 180);
  const pitchSin = Math.sin((headPitchDeg * Math.PI) / 180);
  const headPivotX = cx;
  const headPivotY = cy + fh * 0.30;
  const headShiftX = yawSin * fw * 0.11;
  const headShiftY = -pitchSin * fh * 0.08;
  const yawParallax = yawSin * fw * 0.075;
  const pitchParallax = -pitchSin * fh * 0.055;

  const headToScreen = (hx, hy) => {
    const dx = hx + headShiftX - headPivotX;
    const dy = hy + headShiftY - headPivotY;
    const cosR = Math.cos(rollRad);
    const sinR = Math.sin(rollRad);
    return {
      x: headPivotX + dx * cosR - dy * sinR,
      y: headPivotY + dx * sinR + dy * cosR,
    };
  };

  ctx.save();
  ctx.translate(headPivotX, headPivotY);
  ctx.rotate(rollRad);
  ctx.translate(-headPivotX + headShiftX, -headPivotY + headShiftY);

  if (state.form_factor !== "sculpted_bust") {
    ctx.fillStyle = "#334155";
    tracePolygonPath(backPts, cx, cy, pxPerMm);
    ctx.fill();
    ctx.strokeStyle = "#475569";
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }

  // Lateral temporal ear pivot tabs only when viewing bare mechanical base or print plate
  if (pose.isArticulated && pose.part !== "assembly") {
    for (const s of [-1, 1]) {
      const tabX = cx + s * pose.earPivotX * pxPerMm;
      ctx.fillStyle = "#334155";
      ctx.beginPath();
      ctx.arc(tabX, earY, 6.2 * pxPerMm, 0, Math.PI * 2);
      ctx.fill();
      drawRatchetAxleSvg(tabX, earY, 3.6 * pxPerMm);
    }
  }

  // 2. Back Layer of Volumetric Cranial Hair & Side-Locks (behind ears & upper cranium, scaled by hair_length)
  const hairLen = Math.max(0.1, Math.min(1.4, Number(state.hair_length ?? 0.55)));
  const hairBackCx = cx - yawParallax * 0.45;
  if (state.hair_style && state.hair_style !== "none") {
    const hairBackGrad = ctx.createRadialGradient(
      hairBackCx,
      cy - fh * 0.36,
      fw * 0.08,
      hairBackCx,
      cy - fh * 0.16,
      fw * (0.60 + hairLen * 0.16)
    );
    hairBackGrad.addColorStop(0, "#352e2b");
    hairBackGrad.addColorStop(0.55, "#1f232c");
    hairBackGrad.addColorStop(1, "#0f1319");
    ctx.fillStyle = hairBackGrad;

    const rxBack = fw * ((state.hair_style === "curly_crown" ? 0.55 : 0.515) + (hairLen - 0.50) * 0.095);
    const ryBack = fh * ((state.hair_style === "spiky_crest" ? 0.44 : 0.40) + (hairLen - 0.50) * 0.085);
    ctx.beginPath();
    ctx.ellipse(
      hairBackCx,
      cy - fh * 0.16 - pitchParallax * 0.3,
      rxBack,
      ryBack,
      0,
      Math.PI * (0.90 - Math.min(0.20, hairLen * 0.15)),
      Math.PI * (2.10 + Math.min(0.20, hairLen * 0.15))
    );
    ctx.fill();

    // Lateral side-drape locks behind/around ears when hair_length > 0.55
    if (hairLen > 0.55) {
      const drapeDrop = (hairLen - 0.48) * fh * 0.36;
      const drapeW = fw * (0.075 + (hairLen - 0.48) * 0.06);
      for (const s of [-1, 1]) {
        const lx = hairBackCx + s * (fw * 0.47);
        ctx.beginPath();
        ctx.moveTo(lx - s * drapeW * 0.6, cy - fh * 0.24);
        ctx.bezierCurveTo(
          lx + s * drapeW * 1.1,
          cy - fh * 0.08,
          lx + s * drapeW * 0.95,
          earY + drapeDrop * 0.7,
          lx - s * drapeW * 0.15,
          earY + drapeDrop
        );
        ctx.bezierCurveTo(
          lx - s * drapeW * 0.65,
          earY + drapeDrop * 0.55,
          lx - s * drapeW * 0.5,
          cy - fh * 0.05,
          lx - s * drapeW * 0.6,
          cy - fh * 0.24
        );
        ctx.closePath();
        ctx.fill();
      }
    }
  }

  // 3. Tucked Anatomical Pinna Ears (with 3D Head Yaw Foreshortening & Pitch Parallax)
  const earYTurned = earY - pitchParallax * 0.55;
  for (const s of [-1, 1]) {
    // When head turns toward +X (yawSin > 0), right ear (s=+1) tucks behind cranium while left ear (s=-1) rotates forward
    const earYawScale = Math.max(0.46, Math.min(1.26, 1.0 - s * yawSin * 0.38));
    const earWPersp = earW * earYawScale;
    const tuckedEarX = cx - yawParallax * 0.48 + s * (fw * 0.472 + earWPersp * 0.08);
    if (!pose.isArticulated) {
      draw3DPinnaEarRotor(tuckedEarX, earYTurned, earWPersp, earH, s, 0);
    } else if (pose.part === "assembly") {
      const wiggle = animFrameId !== null ? pose.earWiggleDeg : 0;
      draw3DPinnaEarRotor(tuckedEarX, earYTurned, earWPersp, earH, s, wiggle);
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

  // 4. 3D Cosine-Domed C1-Continuous Cubic Bezier Cranium in Warm Portrait Skin Lighting (with Lateral Jaw Swing)
  const mShiftVal = Math.max(-1, Math.min(1, Number(state.mouth_shift_x ?? 0)));
  const mAsymVal = Math.max(-1, Math.min(1, Number(state.mouth_asymmetry ?? 0)));
  const jShiftVal = Math.max(-1, Math.min(1, Number(state.jaw_shift_x ?? mShiftVal * 0.5)));
  const jawShiftPx = (jShiftVal * 0.68 + mShiftVal * 0.32) * fw * 0.085;
  const mouthShiftPx = mShiftVal * mw * 0.28;
  const jawExtraDropPx =
    (Number(state.jaw_drop ?? 0.15) * 2.2 + Number(state.tongue_protrusion ?? 0) * 1.4) * pxPerMm;
  const craniumPts = buildCraniumContourPts(anat, 0.0, 14).map(([px, py]) => {
    const jawFactor = py < anat.nose_base_y ? Math.min(1, (anat.nose_base_y - py) / 26) : 0;
    const dropFactor = py < anat.mouth_y ? Math.min(1, (anat.mouth_y - py) / 18) : 0;
    return [
      px + (jawShiftPx / pxPerMm) * jawFactor * jawFactor,
      py - (jawExtraDropPx / pxPerMm) * dropFactor,
    ];
  });
  const cranGrad = ctx.createRadialGradient(
    cx - fw * 0.09,
    cy - fh * 0.12,
    fw * 0.05,
    cx,
    cy + fh * 0.02,
    fh * 0.56
  );
  cranGrad.addColorStop(0, "#f8dac4");
  cranGrad.addColorStop(0.38, "#e6ae8c");
  cranGrad.addColorStop(0.76, "#c2805c");
  cranGrad.addColorStop(1, "#864e32");
  ctx.fillStyle = cranGrad;
  tracePolygonPath(craniumPts, cx, cy, pxPerMm);
  ctx.fill();
  ctx.strokeStyle = "rgba(112, 62, 38, 0.45)";
  ctx.lineWidth = 1.2;
  ctx.stroke();

  // Supraorbital brow ridge & forehead frontal highlight
  const eyeY = cy - anat.eye_y * pxPerMm;
  const browY = eyeY - eyeW * (0.46 + Number(state.brow_height ?? 0.3) * 0.22);
  const foreheadGrad = ctx.createRadialGradient(cx, browY - fh * 0.10, fw * 0.04, cx, browY - fh * 0.08, fw * 0.34);
  foreheadGrad.addColorStop(0, "rgba(255, 237, 224, 0.34)");
  foreheadGrad.addColorStop(1, "rgba(255, 237, 224, 0.0)");
  ctx.fillStyle = foreheadGrad;
  ctx.beginPath();
  ctx.ellipse(cx, browY - fh * 0.08, fw * 0.34, fh * 0.14, 0, 0, Math.PI * 2);
  ctx.fill();

  // 5. Zygomatic Malar Cheekbones (AU6, shifting & bunching dynamically with lateral lip pull / smirk) & Menton Chin
  const smilePos = Math.max(0, state.mouth_smile);
  for (const s of [-1, 1]) {
    // Ipsilateral cheek lifts & bunches when mouth shifts or smirks toward side `s`
    const sidePull = Math.max(0, s * mShiftVal * 0.55 - s * mAsymVal * 0.45);
    const cheekY = cy - ((anat.eye_y + anat.nose_base_y) * 0.45 + smilePos * 2.0 + sidePull * 2.2) * pxPerMm;
    const cheekR = fw * (0.135 + state.cheek_puff * 0.025 + smilePos * 0.015 + sidePull * 0.018);
    const cheekX = cx + s * fw * 0.285 + s * sidePull * 3.5;
    const chGrad = ctx.createRadialGradient(
      cheekX - s * cheekR * 0.08,
      cheekY - cheekR * 0.12,
      2,
      cheekX,
      cheekY,
      cheekR * 1.18
    );
    chGrad.addColorStop(0, `rgba(228, 134, 108, ${(0.28 + sidePull * 0.12).toFixed(2)})`);
    chGrad.addColorStop(0.55, "rgba(214, 118, 92, 0.12)");
    chGrad.addColorStop(1, "rgba(214, 118, 92, 0.0)");
    ctx.fillStyle = chGrad;
    ctx.beginPath();
    ctx.ellipse(cheekX, cheekY, cheekR * 1.18, cheekR * 0.85, (s * -14 * Math.PI) / 180, 0, Math.PI * 2);
    ctx.fill();
  }

  // Soft Feather-Shaded Menton Chin Highlight & Labiomental Sulcus (zero hard dark oval blotch!)
  const chinX = cx + jawShiftPx;
  const chinY = cy - anat.chin_y * pxPerMm + jawExtraDropPx;
  const mouthYBase =
    cy - (pose.isArticulated ? anat.mouth_y + 0.6 : anat.mouth_y - state.jaw_drop * 2.2) * pxPerMm;
  const sulcusX = cx + (jawShiftPx + mouthShiftPx) * 0.48;
  const sulcusY = (mouthYBase + chinY) * 0.53;
  const sulcusShadow = ctx.createRadialGradient(sulcusX, sulcusY, 1, sulcusX, sulcusY, fw * 0.13);
  sulcusShadow.addColorStop(0, "rgba(112, 58, 36, 0.24)");
  sulcusShadow.addColorStop(0.55, "rgba(112, 58, 36, 0.10)");
  sulcusShadow.addColorStop(1, "rgba(112, 58, 36, 0.0)");
  ctx.fillStyle = sulcusShadow;
  ctx.beginPath();
  ctx.ellipse(sulcusX, sulcusY, fw * 0.13, fh * 0.032, 0, 0, Math.PI * 2);
  ctx.fill();

  const chinHighlight = ctx.createRadialGradient(chinX, chinY - fh * 0.02, 2, chinX, chinY - fh * 0.01, fw * 0.14);
  chinHighlight.addColorStop(0, "rgba(255, 232, 214, 0.34)");
  chinHighlight.addColorStop(1, "rgba(255, 232, 214, 0.0)");
  ctx.fillStyle = chinHighlight;
  ctx.beginPath();
  ctx.ellipse(chinX, chinY - fh * 0.015, fw * 0.14, fh * 0.06, 0, 0, Math.PI * 2);
  ctx.fill();

  // 6. Front Temple-Wrapped Volumetric Hair, Sideburns & Style-Specific Crown Locks (scaled by hair_length)
  if (state.hair_style && state.hair_style !== "none") {
    const hVol = (hairLen - 0.48) * fh * 0.105;
    const hairTopY = cy - fh * 0.545 - hVol;
    const hairlineY = cy - fh * (0.312 - Math.max(0, hairLen - 0.50) * 0.038);
    const templeBotY = earY + earH * 0.06 + Math.max(0, hairLen - 0.42) * earH * 0.42;
    const sideFlare = fw * (0.542 + (hairLen - 0.50) * 0.065);
    const hairFrontGrad = ctx.createLinearGradient(cx - yawParallax * 0.3, hairTopY - fh * 0.06, cx, templeBotY);
    hairFrontGrad.addColorStop(0, "#3b3532");
    hairFrontGrad.addColorStop(0.45, "#1f242e");
    hairFrontGrad.addColorStop(1, "#0f131a");
    ctx.fillStyle = hairFrontGrad;

    ctx.beginPath();
    // Left temple sideburn tip -> outer left cranium -> crown top -> outer right cranium -> right temple sideburn tip
    ctx.moveTo(cx - fw * 0.462, templeBotY);
    ctx.bezierCurveTo(
      cx - sideFlare,
      cy - fh * 0.25,
      cx - fw * (0.45 + (hairLen - 0.50) * 0.06),
      hairTopY,
      cx - yawParallax * 0.25,
      hairTopY - (state.hair_style === "spiky_crest" ? fh * (0.055 + hairLen * 0.04) : fh * 0.012)
    );
    ctx.bezierCurveTo(
      cx + fw * (0.45 + (hairLen - 0.50) * 0.06),
      hairTopY,
      cx + sideFlare,
      cy - fh * 0.25,
      cx + fw * 0.462,
      templeBotY
    );
    // Inner temple sideburn shelf & frontal hairline arch back to left sideburn
    ctx.bezierCurveTo(
      cx + fw * 0.425,
      earY - earH * 0.08,
      cx + fw * 0.38,
      hairlineY + fh * 0.03,
      cx + fw * 0.25,
      hairlineY
    );
    if (state.hair_style === "parted_waves") {
      const waveDrop = fh * (0.042 + hairLen * 0.035);
      ctx.bezierCurveTo(
        cx + fw * 0.10,
        hairlineY + waveDrop,
        cx - fw * 0.12,
        hairlineY - fh * 0.022,
        cx - fw * 0.26,
        hairlineY + waveDrop * 0.50
      );
    } else {
      ctx.bezierCurveTo(
        cx + fw * 0.09,
        hairlineY + fh * 0.024,
        cx - fw * 0.09,
        hairlineY + fh * 0.024,
        cx - fw * 0.25,
        hairlineY
      );
    }
    ctx.bezierCurveTo(
      cx - fw * 0.38,
      hairlineY + fh * 0.03,
      cx - fw * 0.425,
      earY - earH * 0.08,
      cx - fw * 0.462,
      templeBotY
    );
    ctx.closePath();
    ctx.fill();

    // Subtle sculpted hair strand highlights (clipped strictly inside the hair silhouette so zero wires extend outside!)
    ctx.save();
    ctx.clip();
    ctx.strokeStyle = "rgba(180, 172, 168, 0.24)";
    ctx.lineWidth = 1.35;
    ctx.lineCap = "round";
    for (let i = -6; i <= 6; i++) {
      const sx0 = cx + i * fw * 0.058;
      ctx.beginPath();
      ctx.moveTo(sx0, hairlineY + fh * 0.02);
      ctx.quadraticCurveTo(sx0 + i * 2.4, hairTopY + fh * 0.08, sx0 * 0.88 + cx * 0.12, hairTopY + fh * 0.03);
      ctx.stroke();
    }
    ctx.restore();

    // Style-specific crown silhouette details
    if (state.hair_style === "curly_crown") {
      const curlR = fw * (0.062 + hairLen * 0.035);
      for (let ang = -78; ang <= 78; ang += 19.5) {
        const rad = ((ang - 90) * Math.PI) / 180;
        const rxC = fw * (0.43 + (hairLen - 0.55) * 0.06);
        const ryC = fh * (0.37 + (hairLen - 0.55) * 0.07);
        const bx = cx + Math.cos(rad) * rxC;
        const by = cy - fh * 0.17 + Math.sin(rad) * ryC;
        ctx.fillStyle = "#1e293b";
        ctx.beginPath();
        ctx.arc(bx, by, curlR, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = "rgba(148, 163, 184, 0.28)";
        ctx.lineWidth = 1.2;
        ctx.beginPath();
        ctx.arc(bx - curlR * 0.15, by - curlR * 0.15, curlR * 0.65, Math.PI * 0.9, Math.PI * 1.95);
        ctx.stroke();
      }
    } else if (state.hair_style === "spiky_crest") {
      const spikeH = fh * (0.065 + hairLen * 0.055);
      ctx.fillStyle = hairFrontGrad;
      for (let si = -3; si <= 3; si++) {
        const sx = cx + si * fw * 0.088;
        const sy = hairTopY + Math.abs(si) * fh * 0.026;
        ctx.beginPath();
        ctx.moveTo(sx - fw * 0.055, sy + fh * 0.04);
        ctx.quadraticCurveTo(sx + si * 3, sy - spikeH * 0.5, sx + si * 5, sy - spikeH * (1 - Math.abs(si) * 0.11));
        ctx.quadraticCurveTo(sx + fw * 0.035, sy - spikeH * 0.25, sx + fw * 0.055, sy + fh * 0.04);
        ctx.closePath();
        ctx.fill();
      }
    }
  }

  // 7. Lifelike Almond-Hooded Human Eyes & Full Feathered 3-Segment Eyebrows (with Left/Right Asymmetry & 3D Head Yaw Parallax)
  const interocular = anat.interocular * pxPerMm;
  const browAsym = Number(state.brow_asymmetry ?? 0.0);
  const browSpots = {};
  const eyeSpots = {};
  for (const s of [-1, 1]) {
    const eyeYawPersp = Math.max(0.82, Math.min(1.14, 1.0 - s * yawSin * 0.14));
    const eyeWPersp = eyeW * eyeYawPersp;
    const ex = cx + yawParallax * 0.65 + s * (interocular * 0.5 + eyeW * 0.5) * eyeYawPersp;
    eyeSpots[s] = { x: ex, y: eyeY };

    if (pose.isArticulated && pose.part !== "assembly") {
      // Bare mechanical Part [A] / print_plate view: show recessed socket & 12-tooth rotary ratchet axle post
      ctx.fillStyle = "#1e293b";
      ctx.beginPath();
      ctx.arc(ex, eyeY, eyeRotorR + 2.0, 0, Math.PI * 2);
      ctx.fill();
      drawRatchetAxleSvg(ex, eyeY, 3.4 * pxPerMm);
    } else {
      // Both Static and Articulated Assembly views render natural almond-hooded human eyes!
      drawNaturalHumanEye(ex, eyeY, eyeWPersp, s, pose, pose.isArticulated);
    }

    // Full Anatomical Eyebrow with medial head, arched body, tapered tail, and feathered hair strokes
    const skepOffset = state.expr_preset === "skeptical" && s === -1 && Math.abs(browAsym) < 0.05 ? eyeW * 0.18 : 0;
    const asymOffset = -s * browAsym * eyeW * 0.22;
    const bhOffset = skepOffset + asymOffset;
    const archPx = state.brow_arch * eyeW * 0.20;
    const browInX = ex - s * eyeW * 0.56;
    const browInY = browY + bhOffset * 0.55 + state.brow_furrow * eyeW * 0.22;
    const browPeakX = ex + s * eyeW * 0.16;
    const browPeakY = browY + bhOffset - eyeW * 0.18 - archPx;
    const browOutX = ex + s * eyeW * 0.64;
    const browOutY = browY + bhOffset * 0.75 - state.brow_furrow * eyeW * 0.05 + eyeW * 0.07;
    browSpots[s] = { x: browPeakX, y: browPeakY };

    const browThick = eyeW * 0.092;
    const browGrad = ctx.createLinearGradient(browInX, browInY, browOutX, browOutY);
    browGrad.addColorStop(0, "rgba(28, 34, 46, 0.78)");
    browGrad.addColorStop(0.35, "rgba(20, 25, 35, 0.94)");
    browGrad.addColorStop(0.75, "rgba(22, 27, 38, 0.90)");
    browGrad.addColorStop(1, "rgba(28, 34, 46, 0.45)");
    ctx.fillStyle = browGrad;
    ctx.beginPath();
    ctx.moveTo(browInX, browInY + browThick * 0.85);
    ctx.bezierCurveTo(
      ex - s * eyeW * 0.20,
      browPeakY - browThick * 0.75,
      browPeakX,
      browPeakY - browThick * 0.95,
      browOutX,
      browOutY
    );
    ctx.bezierCurveTo(
      browPeakX + s * eyeW * 0.06,
      browPeakY + browThick * 0.55,
      ex - s * eyeW * 0.18,
      browInY + browThick * 0.45,
      browInX,
      browInY + browThick * 0.85
    );
    ctx.closePath();
    ctx.fill();

    // Feathered individual eyebrow hair strokes
    ctx.strokeStyle = "rgba(17, 22, 31, 0.55)";
    ctx.lineWidth = 1.05;
    ctx.lineCap = "round";
    for (let bi = 0; bi <= 8; bi++) {
      const t = bi / 8;
      const hx = browInX * (1 - t) + browOutX * t;
      const hy =
        (1 - t) * (1 - t) * browInY + 2 * (1 - t) * t * (browPeakY - browThick * 0.2) + t * t * browOutY;
      ctx.beginPath();
      ctx.moveTo(hx - s * 1.5, hy + browThick * 0.45);
      ctx.lineTo(hx + s * 2.5, hy - browThick * 0.45);
      ctx.stroke();
    }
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

  // 8. Sculpted 3D Nose (Dorsal Bridge, Rounded Pronasale Tip, Alar Wings, Nostrils & Shearing Philtrum with 3D Yaw/Pitch Parallax)
  const nw = fw * 0.195 * state.nose_width;
  const noseBaseY = cy - anat.nose_base_y * pxPerMm + pitchParallax * 0.45;
  const tipY = noseBaseY - (anat.face_width * 0.032 + state.nose_tip_tilt * 3.0) * pxPerMm + pitchParallax * 0.45;
  const curveX = state.nose_bridge_curve * nw * 0.20 + yawParallax * 1.35;

  // Dynamic Asymmetric Nasolabial Smile & Lateral-Lip Folds (from alar wings around displaced oral commissures)
  const effPuck = Math.max(0, Math.min(1, Number(state.mouth_pucker ?? 0)));
  const effMw = mw * (1.0 - effPuck * 0.28);
  const foldShiftPx = mShiftVal * mw * 0.28;
  for (const s of [-1, 1]) {
    const sideCompression = Math.max(0, s * mShiftVal * 0.75 - s * mAsymVal * 0.55);
    const foldAlpha = Math.min(0.46, Math.max(0.06, 0.11 + Math.max(0, state.mouth_smile) * 0.18 + sideCompression * 0.22));
    const cornerTargetX = cx + foldShiftPx + s * (effMw * 0.50 * (1 + s * mShiftVal * 0.14));
    const cornerTargetY = mouthYBase - state.mouth_smile * effMw * 0.17 - s * mAsymVal * effMw * 0.16;
    ctx.strokeStyle = `rgba(115, 58, 34, ${foldAlpha.toFixed(2)})`;
    ctx.lineWidth = 1.4 + sideCompression * 1.1;
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(cx + s * nw * 0.46, noseBaseY - nw * 0.05);
    ctx.quadraticCurveTo(
      cornerTargetX + s * (7 + sideCompression * 5),
      (noseBaseY + cornerTargetY) * 0.50,
      cornerTargetX + s * 4,
      cornerTargetY + 4
    );
    ctx.stroke();
  }

  // Shearing Curved Philtrum Ridges & Soft Philtral Dimple (connects columella to displaced Cupid's bow; no rectangle box!)
  const philtrumBotX = cx + foldShiftPx * 0.68;
  const philtrumBotY = mouthYBase - lipT * 0.65;
  const philtrumDimple = ctx.createRadialGradient(
    (cx + philtrumBotX) * 0.5,
    (noseBaseY + philtrumBotY) * 0.52,
    1,
    (cx + philtrumBotX) * 0.5,
    (noseBaseY + philtrumBotY) * 0.52,
    nw * 0.16
  );
  philtrumDimple.addColorStop(0, "rgba(115, 58, 34, 0.22)");
  philtrumDimple.addColorStop(1, "rgba(115, 58, 34, 0.0)");
  ctx.fillStyle = philtrumDimple;
  ctx.beginPath();
  ctx.ellipse(
    (cx + philtrumBotX) * 0.5,
    (noseBaseY + philtrumBotY) * 0.52,
    nw * 0.13,
    Math.max(3, (philtrumBotY - noseBaseY) * 0.45),
    0,
    0,
    Math.PI * 2
  );
  ctx.fill();

  ctx.strokeStyle = "rgba(255, 235, 218, 0.34)";
  ctx.lineWidth = 1.35;
  ctx.lineCap = "round";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.moveTo(cx + s * nw * 0.07, noseBaseY + 1);
    ctx.quadraticCurveTo(
      (cx + philtrumBotX) * 0.5 + s * nw * 0.09,
      (noseBaseY + philtrumBotY) * 0.52,
      philtrumBotX + s * effMw * 0.095,
      philtrumBotY
    );
    ctx.stroke();
  }

  // Lateral nasal wall soft shadows (left & right sides of the nasal bridge)
  for (const s of [-1, 1]) {
    const sideGrad = ctx.createLinearGradient(cx + curveX, (eyeY + tipY) * 0.5, cx + s * nw * 0.52, noseBaseY);
    sideGrad.addColorStop(0, "rgba(134, 78, 50, 0.03)");
    sideGrad.addColorStop(0.65, s === 1 ? "rgba(112, 58, 34, 0.28)" : "rgba(128, 70, 44, 0.18)");
    sideGrad.addColorStop(1, "rgba(112, 58, 34, 0.0)");
    ctx.fillStyle = sideGrad;
    ctx.beginPath();
    ctx.moveTo(cx, eyeY - fw * 0.01);
    ctx.quadraticCurveTo(cx + curveX + s * nw * 0.18, (eyeY + tipY) * 0.52, cx + s * nw * 0.48, noseBaseY - nw * 0.04);
    ctx.quadraticCurveTo(cx + s * nw * 0.20, noseBaseY + nw * 0.05, cx, tipY + nw * 0.14);
    ctx.closePath();
    ctx.fill();

    // Rounded Alar Nostril Wings (soft skin-blended gradient, no dark border circle)
    const alarGrad = ctx.createRadialGradient(
      cx + s * nw * 0.33,
      noseBaseY - nw * 0.10,
      1,
      cx + s * nw * 0.34,
      noseBaseY - nw * 0.08,
      nw * 0.19
    );
    alarGrad.addColorStop(0, "rgba(242, 194, 162, 0.72)");
    alarGrad.addColorStop(0.65, "rgba(197, 131, 94, 0.38)");
    alarGrad.addColorStop(1, "rgba(148, 88, 58, 0.0)");
    ctx.fillStyle = alarGrad;
    ctx.beginPath();
    ctx.arc(cx + s * nw * 0.34, noseBaseY - nw * 0.08, nw * 0.19, 0, Math.PI * 2);
    ctx.fill();
  }

  // Soft 3D Nasal Dorsum Bridge Shading (tapered soft highlight instead of a white capsule bar)
  const bridgeGrad = ctx.createLinearGradient(cx - nw * 0.12, (eyeY + tipY) * 0.5, cx + nw * 0.12, (eyeY + tipY) * 0.5);
  bridgeGrad.addColorStop(0, "rgba(255, 236, 222, 0.0)");
  bridgeGrad.addColorStop(0.5, "rgba(255, 240, 228, 0.34)");
  bridgeGrad.addColorStop(1, "rgba(255, 236, 222, 0.0)");
  ctx.fillStyle = bridgeGrad;
  ctx.beginPath();
  ctx.moveTo(cx - nw * 0.07, eyeY + fw * 0.015);
  ctx.quadraticCurveTo(cx + curveX * 0.7 - nw * 0.10, (eyeY + tipY) * 0.52, cx + curveX * 0.35 - nw * 0.09, tipY);
  ctx.lineTo(cx + curveX * 0.35 + nw * 0.09, tipY);
  ctx.quadraticCurveTo(cx + curveX * 0.7 + nw * 0.10, (eyeY + tipY) * 0.52, cx + nw * 0.07, eyeY + fw * 0.015);
  ctx.closePath();
  ctx.fill();

  const tipGrad = ctx.createRadialGradient(
    cx + curveX * 0.35 - nw * 0.03,
    tipY - nw * 0.02,
    1,
    cx + curveX * 0.35,
    tipY,
    nw * 0.20
  );
  tipGrad.addColorStop(0, "rgba(255, 243, 232, 0.54)");
  tipGrad.addColorStop(0.55, "rgba(235, 178, 146, 0.22)");
  tipGrad.addColorStop(1, "rgba(194, 128, 92, 0.0)");
  ctx.fillStyle = tipGrad;
  ctx.beginPath();
  ctx.arc(cx + curveX * 0.35, tipY, nw * 0.20, 0, Math.PI * 2);
  ctx.fill();

  // Softly shaded oblique Nostrils (Nares) flanking the central columella
  for (const s of [-1, 1]) {
    const narisX = cx + s * nw * 0.23;
    const narisY = noseBaseY - nw * 0.02;
    const narisGrad = ctx.createRadialGradient(narisX, narisY, 0.5, narisX, narisY, nw * 0.10);
    narisGrad.addColorStop(0, "rgba(48, 22, 13, 0.88)");
    narisGrad.addColorStop(0.7, "rgba(72, 35, 21, 0.55)");
    narisGrad.addColorStop(1, "rgba(92, 46, 28, 0.0)");
    ctx.fillStyle = narisGrad;
    ctx.beginPath();
    ctx.ellipse(narisX, narisY, nw * 0.10, nw * 0.055, s * 0.38, 0, Math.PI * 2);
    ctx.fill();
  }

  // 9. Contoured Jawline Beard, Goatee, Stubble & Connected Mustache (follows lateral jaw & lip shift)
  if (state.beard_style && state.beard_style !== "none") {
    const isStubble = state.beard_style === "stubble";
    const isGoatee = state.beard_style === "goatee";
    const blen = Math.max(0.1, Math.min(1.0, Number(state.beard_length ?? 0.5)));

    if (["goatee", "full_beard", "stubble"].includes(state.beard_style)) {
      const dropPx = isStubble ? fh * 0.01 : blen * fh * 0.14;
      const topSideY = isGoatee ? mouthYBase - lipT * 0.35 : earY - earH * 0.04;
      const sideW = isGoatee ? effMw * 0.60 : fw * 0.462;
      const jawW = isGoatee ? effMw * 0.54 : fw * 0.415 * anat.jaw_taper;

      const beardGrad = ctx.createLinearGradient(chinX, mouthYBase, chinX, chinY + dropPx);
      beardGrad.addColorStop(0, isStubble ? "rgba(30, 41, 59, 0.24)" : "rgba(36, 38, 46, 0.90)");
      beardGrad.addColorStop(0.55, isStubble ? "rgba(30, 41, 59, 0.34)" : "rgba(21, 24, 32, 0.95)");
      beardGrad.addColorStop(1, isStubble ? "rgba(30, 41, 59, 0.28)" : "rgba(14, 17, 23, 0.97)");
      ctx.fillStyle = beardGrad;

      ctx.beginPath();
      // Outer jawline & chin beard silhouette (meets temple sideburns seamlessly at topSideY)
      ctx.moveTo(cx - sideW, topSideY);
      ctx.bezierCurveTo(
        cx - sideW * 1.02 + jawShiftPx * 0.35,
        mouthYBase + fh * 0.06,
        chinX - jawW,
        chinY - fh * 0.02 + dropPx * 0.45,
        chinX,
        chinY + fh * 0.035 + dropPx
      );
      ctx.bezierCurveTo(
        chinX + jawW,
        chinY - fh * 0.02 + dropPx * 0.45,
        cx + sideW * 1.02 + jawShiftPx * 0.35,
        mouthYBase + fh * 0.06,
        cx + sideW,
        topSideY
      );
      // Inner cheek & sub-lip cutout contouring around the displaced mouth & oral commissures
      ctx.bezierCurveTo(
        cx + sideW * 0.86 + mouthShiftPx * 0.35,
        mouthYBase - lipT * 0.30,
        cx + mouthShiftPx + effMw * 0.56,
        mouthYBase + lipT * 0.80,
        cx + mouthShiftPx * 0.85,
        mouthYBase + lipT * 1.02
      );
      ctx.bezierCurveTo(
        cx + mouthShiftPx - effMw * 0.56,
        mouthYBase + lipT * 0.80,
        cx - sideW * 0.86 + mouthShiftPx * 0.35,
        mouthYBase - lipT * 0.30,
        cx - sideW,
        topSideY
      );
      ctx.closePath();
      ctx.fill();

      // Sub-lip soul patch tuft connecting lower vermilion sulcus into chin beard
      const soulPatchW = Math.max(5, effMw * 0.13);
      ctx.beginPath();
      ctx.ellipse(
        sulcusX,
        mouthYBase + lipT * 1.08,
        soulPatchW,
        Math.max(4, (chinY - mouthYBase) * 0.24),
        0,
        0,
        Math.PI * 2
      );
      ctx.fill();

      // Subtle vertical beard strand highlights
      if (!isStubble) {
        ctx.strokeStyle = "rgba(164, 168, 178, 0.20)";
        ctx.lineWidth = 1.2;
        for (let bi = -4; bi <= 4; bi++) {
          const bx = chinX + bi * (jawW * 0.19);
          ctx.beginPath();
          ctx.moveTo(bx, sulcusY + 2);
          ctx.quadraticCurveTo(bx + bi * 1.5, chinY + dropPx * 0.45, bx * 0.96 + chinX * 0.04, chinY + dropPx * 0.85);
          ctx.stroke();
        }
      }
    }

    if (["chevron_mustache", "handlebar_mustache", "full_beard", "goatee"].includes(state.beard_style)) {
      const my = noseBaseY * 0.44 + (mouthYBase - lipT * 0.85) * 0.56;
      const isBar =
        state.beard_style === "handlebar_mustache" ||
        (state.beard_style !== "full_beard" && Number(state.mustache_curl ?? 0.2) > 0.45);
      const connectsToBeard = state.beard_style === "full_beard" || state.beard_style === "goatee";
      const curlDy = isBar
        ? -(Number(state.mustache_curl ?? 0.2) * 14 + 2)
        : connectsToBeard
        ? lipT * 1.35 + 4
        : 6;
      const mustThick = Math.max(4.5, fw * 0.042);
      ctx.strokeStyle = "rgba(24, 27, 36, 0.93)";
      ctx.lineWidth = mustThick;
      ctx.lineCap = "round";
      for (const s of [-1, 1]) {
        const mustShift = mouthShiftPx * 0.76;
        const mustAsymDy = -s * mAsymVal * effMw * 0.13;
        ctx.beginPath();
        ctx.moveTo(cx + mustShift * 0.65 + s * 2.2, my);
        ctx.bezierCurveTo(
          cx + mustShift * 0.82 + s * effMw * 0.22,
          my - mustThick * 0.65 + mustAsymDy * 0.4,
          cx + mustShift + s * effMw * 0.46,
          my + mustThick * 0.35 + mustAsymDy * 0.8,
          cx + mustShift + s * effMw * 0.58,
          my + curlDy + mustAsymDy
        );
        ctx.stroke();
      }
    }
  }

  // 10. Unified Connected Mouth, Dental Arches & 3D Tongue Features (or Bare Dovetail Bay on Part [A] / Print Plate)
  const tongueOut = Math.max(0, Math.min(1, Number(state.tongue_protrusion ?? 0)));
  const animJawOpen =
    pose.isArticulated && animFrameId !== null ? Math.abs(pose.jawSlideMm) / 3.8 * 0.45 : 0;
  const effOpenness = Math.max(Number(state.mouth_openness ?? 0.3), tongueOut * 0.58, animJawOpen);
  const openH = (effOpenness * 0.26 + Number(state.jaw_drop ?? 0.15) * 0.12) * mw;

  let mouthGeom = null;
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
    // Draw stationary upper lip above the dovetail bay on Part [A]
    mouthGeom = drawSculptedMouthAndTongue(cx, mouthYBase, mw, lipT, state.mouth_smile, 0.5, 0);
  } else {
    // Lifelike connected upper & lower lips, lateral shift, smirk, curved dental arches, and protruding 3D tongue!
    mouthGeom = drawSculptedMouthAndTongue(cx, mouthYBase, mw, lipT, state.mouth_smile, openH, tongueOut);
  }

  // Restore the 3D head tilt/turn transform before drawing print-plate sprues or screen-space control spot labels
  ctx.restore();

  if (isPrintPlate) {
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

  // 11. Build 22 Granular Interactive Facial Control Spots (transformed through headToScreen) & Render Overlay When Enabled
  const mG = mouthGeom || {
    leftCornerX: cx - effMw * 0.5,
    cornerLY: mouthYBase,
    rightCornerX: cx + effMw * 0.5,
    cornerRY: mouthYBase,
    cupidX: cx,
    cupidPeakY: mouthYBase - lipT * 0.8,
    stomionX: cx,
    lowerMidX: cx,
    lowerOuterMidY: mouthYBase + lipT * 1.1,
  };
  const rawControlSpots = [
    { id: "mouth_corner_l", label: "Left Lip Corner (Shift/Smirk)", x: mG.leftCornerX, y: mG.cornerLY, color: "#f43f5e" },
    { id: "mouth_corner_r", label: "Right Lip Corner (Shift/Smirk)", x: mG.rightCornerX, y: mG.cornerRY, color: "#f43f5e" },
    { id: "mouth_center", label: "Stomion Center (Shift/Open)", x: mG.stomionX, y: mouthYBase, color: "#fb7185" },
    { id: "upper_lip", label: "Cupid's Bow (Upper Lip Lift/Pucker)", x: mG.cupidX, y: mG.cupidPeakY, color: "#fda4af" },
    { id: "lower_lip", label: "Lower Vermilion (Depress/Fullness)", x: mG.lowerMidX, y: mG.lowerOuterMidY, color: "#fda4af" },
    {
      id: "tongue_tip",
      label: "Lingual Apex (Tongue Protrusion AU19)",
      x: mG.stomionX,
      y: mG.lowerOuterMidY + 8 + tongueOut * lipT * 2.2,
      color: "#e11d48",
    },
    { id: "chin_menton", label: "Chin Menton (Jaw Drop & Lateral Shift)", x: chinX, y: chinY, color: "#f59e0b" },
    { id: "jaw_l", label: "Left Gonion Jaw Angle", x: cx - fw * 0.36 * anat.jaw_taper + jawShiftPx * 0.5, y: (mouthYBase + chinY) * 0.52, color: "#f59e0b" },
    { id: "jaw_r", label: "Right Gonion Jaw Angle", x: cx + fw * 0.36 * anat.jaw_taper + jawShiftPx * 0.5, y: (mouthYBase + chinY) * 0.52, color: "#f59e0b" },
    { id: "cheek_l", label: "Left Malar Cheek (Puff AU6)", x: cx - fw * 0.29, y: cy - ((anat.eye_y + anat.nose_base_y) * 0.45) * pxPerMm, color: "#fb923c" },
    { id: "cheek_r", label: "Right Malar Cheek (Puff AU6)", x: cx + fw * 0.29, y: cy - ((anat.eye_y + anat.nose_base_y) * 0.45) * pxPerMm, color: "#fb923c" },
    { id: "nose_tip", label: "Pronasale Nose Tip (Bridge Curve & Tilt)", x: cx + curveX * 0.35, y: tipY, color: "#38bdf8" },
    { id: "alar_l", label: "Left Alar Nostril Wing (Nose Width)", x: cx - nw * 0.36, y: noseBaseY - nw * 0.06, color: "#38bdf8" },
    { id: "alar_r", label: "Right Alar Nostril Wing (Nose Width)", x: cx + nw * 0.36, y: noseBaseY - nw * 0.06, color: "#38bdf8" },
    { id: "pupil_l", label: "Left Iris/Pupil Gaze", x: (eyeSpots[-1]?.x || cx - 35) + Number(state.pupil_gaze_x ?? 0) * eyeW * 0.16, y: eyeY - Number(state.pupil_gaze_y ?? 0) * eyeW * 0.10, color: "#2dd4bf" },
    { id: "pupil_r", label: "Right Iris/Pupil Gaze", x: (eyeSpots[1]?.x || cx + 35) + Number(state.pupil_gaze_x ?? 0) * eyeW * 0.16, y: eyeY - Number(state.pupil_gaze_y ?? 0) * eyeW * 0.10, color: "#2dd4bf" },
    { id: "eyelid_l", label: "Left Upper Eyelid (Openness/Wink)", x: eyeSpots[-1]?.x || cx - 35, y: eyeY - eyeW * 0.18, color: "#6ee7b7" },
    { id: "eyelid_r", label: "Right Upper Eyelid (Openness/Wink)", x: eyeSpots[1]?.x || cx + 35, y: eyeY - eyeW * 0.18, color: "#6ee7b7" },
    { id: "brow_l", label: "Left Eyebrow Arch & Lift", x: browSpots[-1]?.x || cx - 38, y: browSpots[-1]?.y || (eyeY - eyeW * 0.45), color: "#a78bfa" },
    { id: "brow_r", label: "Right Eyebrow Arch & Lift", x: browSpots[1]?.x || cx + 38, y: browSpots[1]?.y || (eyeY - eyeW * 0.45), color: "#a78bfa" },
    { id: "ear_l", label: "Left Pinna Ear (Length & Flare)", x: cx - yawParallax * 0.48 - (fw * 0.472 + earW * 0.45), y: earYTurned, color: "#facc15" },
    { id: "ear_r", label: "Right Pinna Ear (Length & Flare)", x: cx - yawParallax * 0.48 + (fw * 0.472 + earW * 0.45), y: earYTurned, color: "#facc15" },
  ];
  activeControlSpots = rawControlSpots.map((sp) => {
    const pt = headToScreen(sp.x, sp.y);
    return { ...sp, x: pt.x, y: pt.y };
  });

  if (state.show_control_spots) {
    for (const sp of activeControlSpots) {
      const isHovered = activeDragSpot && activeDragSpot.id === sp.id;
      ctx.save();
      ctx.fillStyle = sp.color;
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 1.6;
      ctx.beginPath();
      ctx.arc(sp.x, sp.y, isHovered ? 6.5 : 4.5, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();

      if (isHovered) {
        ctx.font = "bold 11px system-ui, sans-serif";
        const tw = ctx.measureText(sp.label).width + 12;
        const lx = Math.max(8, Math.min(w - tw - 8, sp.x - tw * 0.5));
        const ly = Math.max(18, sp.y - 14);
        ctx.fillStyle = "rgba(15, 23, 42, 0.92)";
        ctx.fillRect(lx, ly - 13, tw, 18);
        ctx.strokeStyle = sp.color;
        ctx.lineWidth = 1;
        ctx.strokeRect(lx, ly - 13, tw, 18);
        ctx.fillStyle = "#f8fafc";
        ctx.fillText(sp.label, lx + 6, ly);
      }
      ctx.restore();
    }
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

// Interactive granular per-spot canvas pointer drag (steers individual lips, corners, jaw, tongue, brows, eyelids, nose, cheeks, ears, or pupils)
let isDraggingCanvas = false;
const toggleSpotsBtn = document.getElementById("toggleSpotsBtn");
toggleSpotsBtn?.addEventListener("click", () => {
  state.show_control_spots = !state.show_control_spots;
  toggleSpotsBtn.textContent = state.show_control_spots
    ? "🎯 Hide 22 Facial Control Spots"
    : "🎯 Show 22 Facial Control Spots";
  drawFacePreview();
});

canvas.addEventListener("pointerdown", (e) => {
  isDraggingCanvas = true;
  const rect = canvas.getBoundingClientRect();
  const px = ((e.clientX - rect.left) / Math.max(1, rect.width)) * canvas.width;
  const py = ((e.clientY - rect.top) / Math.max(1, rect.height)) * canvas.height;
  // Find nearest anatomical control spot within 42px
  let bestSpot = null;
  let bestDist = 42;
  for (const sp of activeControlSpots) {
    const d = Math.hypot(px - sp.x, py - sp.y);
    if (d < bestDist) {
      bestDist = d;
      bestSpot = sp;
    }
  }
  activeDragSpot = bestSpot;
  handleCanvasPointer(e);
});
window.addEventListener("pointerup", () => {
  isDraggingCanvas = false;
  activeDragSpot = null;
  if (state.show_control_spots) drawFacePreview();
});
canvas.addEventListener("pointermove", (e) => {
  if (isDraggingCanvas) handleCanvasPointer(e);
});

function clampVal(v, lo, hi, decimals = 2) {
  return Number(Math.max(lo, Math.min(hi, v)).toFixed(decimals));
}

function handleCanvasPointer(e) {
  const rect = canvas.getBoundingClientRect();
  const rawPx = ((e.clientX - rect.left) / Math.max(1, rect.width)) * canvas.width;
  const rawPy = ((e.clientY - rect.top) / Math.max(1, rect.height)) * canvas.height;
  const cx = canvas.width * 0.5;
  const cy = canvas.height * 0.48;
  const anat = computeFaceAnatomySpec(state);
  const pxPerMm = 2.95;
  const fw = anat.face_width * pxPerMm;
  const fh = anat.face_height * pxPerMm;
  // Inverse-transform pointer coordinates from tilted screen space back into local head space
  const headRollRad = (Math.max(-35, Math.min(35, Number(state.head_roll ?? 0))) * Math.PI) / 180;
  const headYawSin = Math.sin((Math.max(-40, Math.min(40, Number(state.head_yaw ?? 0))) * Math.PI) / 180);
  const headPitchSin = Math.sin((Math.max(-30, Math.min(30, Number(state.head_pitch ?? 0))) * Math.PI) / 180);
  const headPivotX = cx;
  const headPivotY = cy + fh * 0.30;
  const dxScreen = rawPx - headPivotX;
  const dyScreen = rawPy - headPivotY;
  const cosR = Math.cos(-headRollRad);
  const sinR = Math.sin(-headRollRad);
  const px = headPivotX + dxScreen * cosR - dyScreen * sinR - headYawSin * fw * 0.11;
  const py = headPivotY + dxScreen * sinR + dyScreen * cosR + headPitchSin * fh * 0.08;
  const mouthYBase = cy - anat.mouth_y * pxPerMm;
  const eyeY = cy - anat.eye_y * pxPerMm;
  const noseBaseY = cy - anat.nose_base_y * pxPerMm;
  const chinY = cy - anat.chin_y * pxPerMm;

  const spotId = activeDragSpot?.id || "";
  state.expr_preset = "custom";

  if (spotId === "mouth_corner_l" || spotId === "mouth_corner_r") {
    const side = spotId === "mouth_corner_r" ? 1 : -1;
    const expectedX = cx + side * fw * 0.185;
    state.mouth_shift_x = clampVal((px - expectedX) / (fw * 0.14), -1, 1);
    const liftY = (mouthYBase - py) / (fw * 0.11);
    state.mouth_smile = clampVal(liftY * 0.75, -1, 1);
    state.mouth_asymmetry = clampVal(side * liftY * 0.85, -1, 1);
  } else if (spotId === "mouth_center") {
    state.mouth_shift_x = clampVal((px - cx) / (fw * 0.12), -1, 1);
    state.mouth_openness = clampVal((py - mouthYBase) / (fw * 0.16), 0, 1);
  } else if (spotId === "upper_lip") {
    state.mouth_shift_x = clampVal((px - cx) / (fw * 0.12), -1, 1);
    state.upper_lip_raise = clampVal((mouthYBase - py) / (fw * 0.12), 0, 1);
    state.mouth_pucker = clampVal(1.0 - Math.abs(px - cx) / (fw * 0.16), 0, 1);
  } else if (spotId === "lower_lip") {
    state.mouth_shift_x = clampVal((px - cx) / (fw * 0.12), -1, 1);
    state.lower_lip_depress = clampVal((py - mouthYBase) / (fw * 0.14), 0, 1);
    state.mouth_openness = clampVal((py - mouthYBase) / (fw * 0.18), 0, 1);
  } else if (spotId === "tongue_tip") {
    state.mouth_shift_x = clampVal((px - cx) / (fw * 0.14), -1, 1);
    state.tongue_protrusion = clampVal((py - mouthYBase) / (fw * 0.22), 0, 1);
    state.mouth_openness = Math.max(state.mouth_openness, clampVal(state.tongue_protrusion * 0.65, 0, 1));
  } else if (spotId === "chin_menton" || spotId === "jaw_l" || spotId === "jaw_r") {
    state.jaw_shift_x = clampVal((px - cx) / (fw * 0.14), -1, 1);
    state.jaw_drop = clampVal((py - (chinY - 8)) / (fh * 0.12), 0, 1);
  } else if (spotId === "cheek_l" || spotId === "cheek_r") {
    const cheekCenterY = (eyeY + noseBaseY) * 0.5;
    state.cheek_puff = clampVal(0.5 + (cheekCenterY - py) / (fh * 0.12), 0, 1);
  } else if (spotId === "nose_tip") {
    state.nose_bridge_curve = clampVal((px - cx) / (fw * 0.09), -0.5, 0.5);
    state.nose_tip_tilt = clampVal((noseBaseY - py) / (fh * 0.10) - 0.2, -0.5, 0.5);
  } else if (spotId === "alar_l" || spotId === "alar_r") {
    state.nose_width = clampVal(Math.abs(px - cx) / (fw * 0.075), 0.65, 1.45);
  } else if (spotId === "eyelid_l" || spotId === "eyelid_r") {
    const side = spotId === "eyelid_r" ? 1 : -1;
    const openDelta = (eyeY - py) / (anat.eye_w * pxPerMm * 0.35);
    state.eye_openness = clampVal(openDelta, 0.1, 1.3);
    state.eye_asymmetry = clampVal(side * (openDelta - 0.85) * 1.1, -1, 1);
  } else if (spotId === "brow_l" || spotId === "brow_r") {
    const side = spotId === "brow_r" ? 1 : -1;
    const lift = (eyeY - anat.eye_w * pxPerMm * 0.45 - py) / (anat.eye_w * pxPerMm * 0.35);
    state.brow_height = clampVal(lift, -0.8, 1.0);
    state.brow_asymmetry = clampVal(side * lift * 0.8, -1, 1);
  } else if (spotId === "ear_l" || spotId === "ear_r") {
    state.ear_protrusion = clampVal((Math.abs(px - cx) - fw * 0.46) / (fw * 0.14), 0.1, 1.0);
  } else {
    const nx = ((e.clientX - rect.left) / Math.max(1, rect.width)) * 2 - 1;
    const ny = 1 - ((e.clientY - rect.top) / Math.max(1, rect.height)) * 2;
    state.pupil_gaze_x = clampVal(nx * 1.25, -1, 1);
    state.pupil_gaze_y = clampVal(ny * 1.25, -1, 1);
    state.turn_angle = Math.round(((nx + 1) * 0.5) * 180);
  }

  if (statusEl && activeDragSpot) {
    statusEl.textContent = `Adjusting ${activeDragSpot.label} — Lip Shift ${state.mouth_shift_x}, Smirk ${state.mouth_asymmetry}, Jaw Shift ${state.jaw_shift_x}`;
  }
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

// Allow URL query parameters (e.g. ?expr_preset=wry_smirk&show_control_spots=1&sim=1) to pre-configure the studio
if (typeof window !== "undefined" && window.location.search) {
  const params = new URLSearchParams(window.location.search);
  if (params.has("expr_preset") && FACE_EXPRESSION_PRESETS[params.get("expr_preset")]) {
    const pName = params.get("expr_preset");
    state.expr_preset = pName;
    Object.assign(state, FACE_EXPRESSION_PRESETS[pName]);
  }
  for (const id of SELECT_IDS) {
    if (params.has(id) && id !== "expr_preset") {
      state[id] = params.get(id);
    }
  }
  for (const id of SLIDER_IDS) {
    if (params.has(id)) {
      state[id] = Number(params.get(id));
      if (FACS_SLIDER_IDS.has(id) && !params.has("expr_preset")) state.expr_preset = "custom";
    }
  }
  if (params.get("show_control_spots") === "1" || params.get("spots") === "1") {
    state.show_control_spots = true;
    if (toggleSpotsBtn) toggleSpotsBtn.textContent = "🎯 Hide 22 Facial Control Spots";
  }
}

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
        spot_offsets,
      } = targetFace.expression;
      Object.assign(state, {
        expr_preset: "custom",
        eye_openness,
        eye_asymmetry: eye_asymmetry ?? 0,
        pupil_gaze_x,
        pupil_gaze_y,
        brow_height,
        brow_arch,
        brow_furrow,
        brow_asymmetry: brow_asymmetry ?? 0,
        mouth_smile,
        mouth_shift_x: mouth_shift_x ?? 0,
        mouth_asymmetry: mouth_asymmetry ?? 0,
        mouth_pucker: mouth_pucker ?? 0,
        upper_lip_raise: upper_lip_raise ?? 0,
        lower_lip_depress: lower_lip_depress ?? 0,
        mouth_openness,
        jaw_drop,
        jaw_shift_x: jaw_shift_x ?? 0,
        tongue_protrusion: tongue_protrusion ?? 0,
        cheek_puff,
        head_roll: head_roll ?? 0,
        head_pitch: head_pitch ?? 0,
        head_yaw: head_yaw ?? 0,
        turn_angle,
        spot_offsets: spot_offsets || {},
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
      const tonguePct = Math.round((targetFace.expression.tongue_protrusion || 0) * 100);
      const lipShift = Number(targetFace.expression.mouth_shift_x || 0).toFixed(2);
      const lipSmirk = Number(targetFace.expression.mouth_asymmetry || 0).toFixed(2);
      const hRoll = Number(targetFace.expression.head_roll || 0).toFixed(0);
      const hYaw = Number(targetFace.expression.head_yaw || 0).toFixed(0);
      const hPitch = Number(targetFace.expression.head_pitch || 0).toFixed(0);
      const a = targetFace.anatomy || {};
      speakerTelemetryEl.innerHTML =
        `<div><strong>Active Target: Speaker #${targetFace.index + 1}</strong> · ` +
        `Shape <code>${a.face_shape} (${a.face_width || 84}mm)</code> · ` +
        `Hair <code>${a.hair_style || "short_crop"} (${Number(a.hair_length ?? 0.55).toFixed(2)})</code> · ` +
        `Beard <code>${a.beard_style || "none"}</code> · ` +
        `Ear Len <code>${Number(a.ear_size ?? 1.0).toFixed(2)}×</code></div>` +
        `<div style="margin-top:3px;">Expr <code>${targetFace.expression.detected_preset}</code> · ` +
        `Head Tilt <code>${hRoll}° / ${hYaw}° / ${hPitch}°</code> · ` +
        `Lip Shift <code>↔ ${lipShift}</code> · ` +
        `Smirk <code>↗ ${lipSmirk}</code> · ` +
        `Mouth <code>${Math.round(targetFace.expression.mouth_openness * 100)}%</code> · ` +
        `Tongue <code>👅 ${tonguePct}%</code></div>` +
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

const themeToggleBtn = document.getElementById("themeToggleBtn");
if (themeToggleBtn) {
  const savedTheme = localStorage.getItem("3d_prints_theme");
  if (savedTheme === "light" || savedTheme === "dark") {
    document.documentElement.setAttribute("data-theme", savedTheme);
  }
  const syncThemeBtn = () => {
    const current = document.documentElement.getAttribute("data-theme") || "dark";
    themeToggleBtn.textContent = current === "dark" ? "☀️ Light" : "🌙 Dark";
  };
  syncThemeBtn();
  themeToggleBtn.addEventListener("click", () => {
    const current = document.documentElement.getAttribute("data-theme") || "dark";
    const next = current === "dark" ? "light" : "dark";
    document.documentElement.setAttribute("data-theme", next);
    localStorage.setItem("3d_prints_theme", next);
    syncThemeBtn();
  });
}


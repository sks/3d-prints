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
  "tongue_protrusion",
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
  "tongue_protrusion",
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
  const isWink = state.expr_preset === "wink" && side === 1;
  const isSkepticalL = state.expr_preset === "skeptical" && side === -1;
  const rawOpen = isWink
    ? 0.08
    : isSkepticalL
    ? Math.max(0.35, state.eye_openness * 0.82)
    : Number(state.eye_openness ?? 0.88);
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
 * plush lower lip vermilion meeting at the oral commissures, shaded dental arches,
 * and full 3D tongue features (bilobed lingual dorsum, rounded lingual apex tip,
 * median lingual sulcus groove, and papillae highlights).
 */
function drawSculptedMouthAndTongue(cx, mouthY, mw, lipT, smile, openH, tongueOut) {
  const cornerY = mouthY - smile * mw * 0.18;
  const upperInnerMidY = mouthY - openH * 0.42;
  const lowerInnerMidY = mouthY + openH * 0.58;

  // Trace inner oral aperture path
  const traceOralAperture = () => {
    ctx.beginPath();
    ctx.moveTo(cx - mw * 0.48, cornerY);
    ctx.bezierCurveTo(
      cx - mw * 0.22,
      upperInnerMidY,
      cx + mw * 0.22,
      upperInnerMidY,
      cx + mw * 0.48,
      cornerY
    );
    ctx.bezierCurveTo(
      cx + mw * 0.24,
      lowerInnerMidY,
      cx - mw * 0.24,
      lowerInnerMidY,
      cx - mw * 0.48,
      cornerY
    );
    ctx.closePath();
  };

  // 1. Oral Cavity, Curved Upper/Lower Dental Arches & Intra-Oral Tongue Base
  if (openH > 1.4 || tongueOut > 0.04) {
    ctx.save();
    traceOralAperture();
    const cavGrad = ctx.createRadialGradient(cx, mouthY, mw * 0.04, cx, mouthY, mw * 0.48);
    cavGrad.addColorStop(0, "#2b0d12");
    cavGrad.addColorStop(1, "#4a1820");
    ctx.fillStyle = cavGrad;
    ctx.fill();
    ctx.clip();

    // Curved Upper Dental Arch (softly shaded natural ivory tooth crowns with corner falloff)
    const archW = mw * 0.72;
    const toothCount = 6;
    const toothStep = archW / toothCount;
    const toothH = Math.max(3.5, Math.min(lipT * 0.75, openH * 0.44 + 2.2));
    for (let i = 0; i < toothCount; i++) {
      const norm = (i + 0.5) / toothCount - 0.5; // -0.41..+0.41
      const tx = cx + norm * archW;
      const archCurveY = upperInnerMidY - 1.5 + Math.abs(norm) * mw * 0.06;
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
      cx,
      lowerInnerMidY - openH * 0.15,
      2,
      cx,
      lowerInnerMidY,
      mw * 0.32
    );
    intraTongueGrad.addColorStop(0, "#f43f5e");
    intraTongueGrad.addColorStop(0.7, "#e11d48");
    intraTongueGrad.addColorStop(1, "#881337");
    ctx.fillStyle = intraTongueGrad;
    ctx.beginPath();
    ctx.ellipse(cx, lowerInnerMidY - openH * 0.05, mw * 0.28, Math.max(3.2, openH * 0.38), 0, 0, Math.PI * 2);
    ctx.fill();

    // Subtle lower teeth when mouth is wide open and tongue is not covering the lower lip
    if (openH > 5.5 && tongueOut < 0.22) {
      const lToothH = Math.max(2.5, openH * 0.24);
      for (let i = 0; i < 6; i++) {
        const norm = (i + 0.5) / 6 - 0.5;
        const tx = cx + norm * (mw * 0.62);
        const tw = (mw * 0.62) / 6 * 0.88;
        ctx.fillStyle = "#f1ede4";
        ctx.beginPath();
        ctx.roundRect(tx - tw * 0.5, lowerInnerMidY - lToothH * 0.65, tw, lToothH, [2.5, 2.5, 1, 1]);
        ctx.fill();
      }
    }

    ctx.restore();
  }

  // 2. Plush Lower Lip Vermilion Cushion (connected smoothly at left/right oral commissures)
  const lowerOuterMidY = lowerInnerMidY + lipT * 1.18;
  const lowerLipGrad = ctx.createLinearGradient(cx, lowerInnerMidY - 1, cx, lowerOuterMidY);
  lowerLipGrad.addColorStop(0, "#d95b66");
  lowerLipGrad.addColorStop(0.42, "#e56b75");
  lowerLipGrad.addColorStop(1, "#9e333f");
  ctx.fillStyle = lowerLipGrad;
  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.50, cornerY);
  ctx.bezierCurveTo(
    cx - mw * 0.24,
    lowerInnerMidY,
    cx + mw * 0.24,
    lowerInnerMidY,
    cx + mw * 0.50,
    cornerY
  );
  ctx.bezierCurveTo(
    cx + mw * 0.28,
    lowerOuterMidY,
    cx - mw * 0.28,
    lowerOuterMidY,
    cx - mw * 0.50,
    cornerY
  );
  ctx.closePath();
  ctx.fill();

  // Lower lip central specular sheen
  if (tongueOut < 0.35) {
    ctx.strokeStyle = "rgba(255, 228, 230, 0.38)";
    ctx.lineWidth = Math.max(1.4, lipT * 0.22);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(cx - mw * 0.18, (lowerInnerMidY + lowerOuterMidY) * 0.5);
    ctx.quadraticCurveTo(cx, lowerInnerMidY + lipT * 0.62, cx + mw * 0.18, (lowerInnerMidY + lowerOuterMidY) * 0.5);
    ctx.stroke();
  }

  // 3. Protruding 3D Anatomical Tongue (Dorsum, Rounded Apex Tip, Median Lingual Sulcus & Papillae)
  if (tongueOut > 0.04) {
    const tRootY = (upperInnerMidY * 0.35 + lowerInnerMidY * 0.65);
    const tHalfW = mw * (0.21 + tongueOut * 0.08);
    const tProtrudeLen = openH * 0.35 + lipT * (0.45 + tongueOut * 2.15);
    const tTipY = tRootY + tProtrudeLen;

    ctx.save();
    // Cast shadow of protruding tongue onto lower lip & chin sulcus
    ctx.fillStyle = "rgba(42, 12, 18, 0.30)";
    ctx.beginPath();
    ctx.moveTo(cx - tHalfW * 0.96, tRootY + 2);
    ctx.bezierCurveTo(
      cx - tHalfW * 1.06,
      tRootY + tProtrudeLen * 0.68,
      cx - tHalfW * 0.52,
      tTipY + 3.5,
      cx,
      tTipY + 3.8
    );
    ctx.bezierCurveTo(
      cx + tHalfW * 0.52,
      tTipY + 3.5,
      cx + tHalfW * 1.06,
      tRootY + tProtrudeLen * 0.68,
      cx + tHalfW * 0.96,
      tRootY + 2
    );
    ctx.closePath();
    ctx.fill();

    // 3D Bilobed Tongue Body & Rounded Lingual Apex
    const tongueGrad = ctx.createRadialGradient(
      cx - tHalfW * 0.15,
      tRootY + tProtrudeLen * 0.52,
      tHalfW * 0.12,
      cx,
      tRootY + tProtrudeLen * 0.45,
      Math.max(tHalfW * 1.25, tProtrudeLen * 0.85)
    );
    tongueGrad.addColorStop(0, "#fda4af");
    tongueGrad.addColorStop(0.38, "#f43f5e");
    tongueGrad.addColorStop(0.78, "#e11d48");
    tongueGrad.addColorStop(1, "#9f1239");

    ctx.fillStyle = tongueGrad;
    ctx.beginPath();
    ctx.moveTo(cx - tHalfW * 0.92, tRootY);
    ctx.bezierCurveTo(
      cx - tHalfW * 1.08,
      tRootY + tProtrudeLen * 0.58,
      cx - tHalfW * 0.56,
      tTipY,
      cx,
      tTipY
    );
    ctx.bezierCurveTo(
      cx + tHalfW * 0.56,
      tTipY,
      cx + tHalfW * 1.08,
      tRootY + tProtrudeLen * 0.58,
      cx + tHalfW * 0.92,
      tRootY
    );
    ctx.quadraticCurveTo(cx, tRootY - openH * 0.14, cx - tHalfW * 0.92, tRootY);
    ctx.closePath();
    ctx.fill();

    ctx.strokeStyle = "rgba(136, 19, 55, 0.55)";
    ctx.lineWidth = 1.2;
    ctx.stroke();

    // Bilateral Lingual Lobe Highlights flanking the central sulcus
    for (const s of [-1, 1]) {
      ctx.fillStyle = "rgba(255, 228, 230, 0.24)";
      ctx.beginPath();
      ctx.ellipse(
        cx + s * tHalfW * 0.36,
        tRootY + tProtrudeLen * 0.54,
        tHalfW * 0.22,
        tProtrudeLen * 0.28,
        (s * -8 * Math.PI) / 180,
        0,
        Math.PI * 2
      );
      ctx.fill();
    }

    // Median Lingual Sulcus (anatomical longitudinal midline groove of the tongue)
    const sulcusGrad = ctx.createLinearGradient(cx, tRootY, cx, tTipY - 2.5);
    sulcusGrad.addColorStop(0, "rgba(136, 19, 55, 0.72)");
    sulcusGrad.addColorStop(0.75, "rgba(159, 18, 57, 0.52)");
    sulcusGrad.addColorStop(1, "rgba(159, 18, 57, 0.12)");
    ctx.strokeStyle = sulcusGrad;
    ctx.lineWidth = Math.max(1.6, tHalfW * 0.09);
    ctx.lineCap = "round";
    ctx.beginPath();
    ctx.moveTo(cx, tRootY - 1);
    ctx.lineTo(cx, tTipY - Math.max(2.5, tProtrudeLen * 0.12));
    ctx.stroke();

    // Subtle Fungiform Papillae Texture & Moist Tip Sheen
    ctx.fillStyle = "rgba(255, 241, 242, 0.35)";
    const papillaOffsets = [
      [-0.32, 0.35],
      [0.34, 0.38],
      [-0.44, 0.56],
      [0.42, 0.54],
      [-0.24, 0.72],
      [0.26, 0.70],
    ];
    for (const [pxN, pyN] of papillaOffsets) {
      ctx.beginPath();
      ctx.arc(cx + pxN * tHalfW, tRootY + pyN * tProtrudeLen, 1.1, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }

  // 4. Sculpted Cupid's-Bow Upper Lip Vermilion (overlaps top of oral aperture & tongue base)
  const cupidPeakY = upperInnerMidY - lipT * 0.92;
  const cupidDipY = upperInnerMidY - lipT * 0.62;
  const upperLipGrad = ctx.createLinearGradient(cx, cupidPeakY, cx, upperInnerMidY + 2);
  upperLipGrad.addColorStop(0, "#c84b57");
  upperLipGrad.addColorStop(0.6, "#b83b48");
  upperLipGrad.addColorStop(1, "#82232d");
  ctx.fillStyle = upperLipGrad;
  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.50, cornerY);
  // Left outer slope up to left Cupid's-bow peak
  ctx.bezierCurveTo(
    cx - mw * 0.32,
    cornerY - lipT * 0.55,
    cx - mw * 0.20,
    cupidPeakY,
    cx - mw * 0.10,
    cupidPeakY
  );
  // Central Cupid's-bow V-dip
  ctx.bezierCurveTo(
    cx - mw * 0.04,
    cupidDipY,
    cx + mw * 0.04,
    cupidDipY,
    cx + mw * 0.10,
    cupidPeakY
  );
  // Right Cupid's-bow peak down to right oral commissure
  ctx.bezierCurveTo(
    cx + mw * 0.20,
    cupidPeakY,
    cx + mw * 0.32,
    cornerY - lipT * 0.55,
    cx + mw * 0.50,
    cornerY
  );
  // Inner upper stomion margin back to left oral commissure
  ctx.bezierCurveTo(
    cx + mw * 0.22,
    upperInnerMidY + (openH <= 1.4 ? 0.6 : 0),
    cx - mw * 0.22,
    upperInnerMidY + (openH <= 1.4 ? 0.6 : 0),
    cx - mw * 0.50,
    cornerY
  );
  ctx.closePath();
  ctx.fill();

  // Soft stomion parting line & oral commissure dimples
  ctx.strokeStyle = "rgba(88, 22, 31, 0.65)";
  ctx.lineWidth = 1.2;
  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.50, cornerY);
  ctx.bezierCurveTo(
    cx - mw * 0.22,
    upperInnerMidY,
    cx + mw * 0.22,
    upperInnerMidY,
    cx + mw * 0.50,
    cornerY
  );
  ctx.stroke();

  for (const s of [-1, 1]) {
    ctx.fillStyle = "rgba(92, 36, 26, 0.38)";
    ctx.beginPath();
    ctx.arc(cx + s * mw * 0.505, cornerY, Math.max(1.6, lipT * 0.22), 0, Math.PI * 2);
    ctx.fill();
  }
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
    // Suprasternal jugular notch & laryngeal prominence
    ctx.fillStyle = "rgba(104, 52, 31, 0.42)";
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.50, fw * 0.038, fh * 0.02, 0, 0, Math.PI * 2);
    ctx.fill();
  } else {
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

  // 2. Back Layer of Volumetric Cranial Hair (behind ears & upper cranium)
  if (state.hair_style && state.hair_style !== "none") {
    const hairBackGrad = ctx.createRadialGradient(cx, cy - fh * 0.32, fw * 0.08, cx, cy - fh * 0.18, fw * 0.62);
    hairBackGrad.addColorStop(0, "#2d3748");
    hairBackGrad.addColorStop(0.65, "#1a202c");
    hairBackGrad.addColorStop(1, "#0f141c");
    ctx.fillStyle = hairBackGrad;
    ctx.beginPath();
    ctx.ellipse(
      cx,
      cy - fh * 0.16,
      fw * (state.hair_style === "curly_crown" ? 0.545 : 0.52),
      fh * (state.hair_style === "spiky_crest" ? 0.43 : 0.39),
      0,
      Math.PI * 0.92,
      Math.PI * 2.08
    );
    ctx.fill();
  }

  // 3. Tucked Anatomical Pinna Ears (Assembled, Static, or Sprued on Print Plate)
  for (const s of [-1, 1]) {
    const tuckedEarX = cx + s * (fw * 0.472 + earW * 0.08);
    if (!pose.isArticulated) {
      draw3DPinnaEarRotor(tuckedEarX, earY, earW, earH, s, 0);
    } else if (pose.part === "assembly") {
      const wiggle = animFrameId !== null ? pose.earWiggleDeg : 0;
      draw3DPinnaEarRotor(tuckedEarX, earY, earW, earH, s, wiggle);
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

  // 4. 3D Cosine-Domed C1-Continuous Cubic Bezier Cranium in Warm Portrait Skin Lighting
  const jawExtraDropPx =
    (Number(state.jaw_drop ?? 0.15) * 2.2 + Number(state.tongue_protrusion ?? 0) * 1.4) * pxPerMm;
  const craniumPts = buildCraniumContourPts(anat, 0.0, 14).map(([px, py]) => [
    px,
    py < anat.mouth_y ? py - jawExtraDropPx / pxPerMm * Math.min(1, (anat.mouth_y - py) / 18) : py,
  ]);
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
  const browY = cy - (anat.brow_y + state.brow_height * anat.eye_w * 0.34) * pxPerMm;
  const foreheadGrad = ctx.createRadialGradient(cx, browY - fh * 0.10, fw * 0.04, cx, browY - fh * 0.08, fw * 0.34);
  foreheadGrad.addColorStop(0, "rgba(255, 237, 224, 0.34)");
  foreheadGrad.addColorStop(1, "rgba(255, 237, 224, 0.0)");
  ctx.fillStyle = foreheadGrad;
  ctx.beginPath();
  ctx.ellipse(cx, browY - fh * 0.08, fw * 0.34, fh * 0.14, 0, 0, Math.PI * 2);
  ctx.fill();

  // 5. Zygomatic Malar Cheekbones (AU6) & Menton Chin Highlight
  const smilePos = Math.max(0, state.mouth_smile);
  const cheekY = cy - ((anat.eye_y + anat.nose_base_y) * 0.45 + smilePos * 2.0) * pxPerMm;
  const cheekR = fw * (0.135 + state.cheek_puff * 0.025 + smilePos * 0.015);
  for (const s of [-1, 1]) {
    const chGrad = ctx.createRadialGradient(
      cx + s * fw * 0.28,
      cheekY - cheekR * 0.12,
      2,
      cx + s * fw * 0.29,
      cheekY,
      cheekR * 1.18
    );
    chGrad.addColorStop(0, "rgba(232, 132, 108, 0.36)");
    chGrad.addColorStop(0.55, "rgba(214, 118, 92, 0.16)");
    chGrad.addColorStop(1, "rgba(214, 118, 92, 0.0)");
    ctx.fillStyle = chGrad;
    ctx.beginPath();
    ctx.ellipse(cx + s * fw * 0.29, cheekY, cheekR * 1.18, cheekR * 0.85, (s * -14 * Math.PI) / 180, 0, Math.PI * 2);
    ctx.fill();
  }

  // Soft Menton Chin highlight & Labiomental Sulcus Valley
  const chinY = cy - anat.chin_y * pxPerMm + jawExtraDropPx;
  const mouthYBase =
    cy - (pose.isArticulated ? anat.mouth_y + 0.6 : anat.mouth_y - state.jaw_drop * 2.2) * pxPerMm;
  const sulcusY = (mouthYBase + chinY) * 0.53;
  ctx.fillStyle = "rgba(108, 56, 35, 0.26)";
  ctx.beginPath();
  ctx.ellipse(cx, sulcusY, fw * 0.12, fh * 0.022, 0, 0, Math.PI * 2);
  ctx.fill();
  const chinHighlight = ctx.createRadialGradient(cx, chinY - fh * 0.02, 2, cx, chinY - fh * 0.01, fw * 0.14);
  chinHighlight.addColorStop(0, "rgba(255, 232, 214, 0.34)");
  chinHighlight.addColorStop(1, "rgba(255, 232, 214, 0.0)");
  ctx.fillStyle = chinHighlight;
  ctx.beginPath();
  ctx.ellipse(cx, chinY - fh * 0.015, fw * 0.14, fh * 0.06, 0, 0, Math.PI * 2);
  ctx.fill();

  // 6. Front Temple-Wrapped Volumetric Hair & Natural Hairline
  if (state.hair_style && state.hair_style !== "none") {
    const hairTopY = cy - fh * 0.53;
    const hairlineY = cy - fh * 0.33;
    const templeBotY = earY - earH * 0.05;
    const hairFrontGrad = ctx.createLinearGradient(cx, hairTopY, cx, templeBotY);
    hairFrontGrad.addColorStop(0, "#334155");
    hairFrontGrad.addColorStop(0.45, "#1e293b");
    hairFrontGrad.addColorStop(1, "#0f172a");
    ctx.fillStyle = hairFrontGrad;

    ctx.beginPath();
    // Left temple sideburn tip -> outer left cranium -> crown top -> outer right cranium -> right temple sideburn tip
    ctx.moveTo(cx - fw * 0.465, templeBotY);
    ctx.bezierCurveTo(
      cx - fw * 0.54,
      cy - fh * 0.26,
      cx - fw * 0.44,
      hairTopY,
      cx,
      hairTopY - (state.hair_style === "spiky_crest" ? fh * 0.05 : 0)
    );
    ctx.bezierCurveTo(
      cx + fw * 0.44,
      hairTopY,
      cx + fw * 0.54,
      cy - fh * 0.26,
      cx + fw * 0.465,
      templeBotY
    );
    // Inner temple & frontal hairline arch back to left sideburn
    ctx.bezierCurveTo(
      cx + fw * 0.43,
      cy - fh * 0.23,
      cx + fw * 0.38,
      hairlineY + fh * 0.02,
      cx + fw * 0.24,
      hairlineY
    );
    if (state.hair_style === "parted_waves") {
      ctx.bezierCurveTo(
        cx + fw * 0.08,
        hairlineY + fh * 0.04,
        cx - fw * 0.12,
        hairlineY - fh * 0.03,
        cx - fw * 0.26,
        hairlineY + fh * 0.01
      );
    } else {
      ctx.bezierCurveTo(
        cx + fw * 0.08,
        hairlineY + fh * 0.018,
        cx - fw * 0.08,
        hairlineY + fh * 0.018,
        cx - fw * 0.24,
        hairlineY
      );
    }
    ctx.bezierCurveTo(
      cx - fw * 0.38,
      hairlineY + fh * 0.02,
      cx - fw * 0.43,
      cy - fh * 0.23,
      cx - fw * 0.465,
      templeBotY
    );
    ctx.closePath();
    ctx.fill();

    // Subtle sculpted hair strand highlights
    ctx.strokeStyle = "rgba(148, 163, 184, 0.25)";
    ctx.lineWidth = 1.4;
    ctx.lineCap = "round";
    for (let i = -5; i <= 5; i++) {
      const sx0 = cx + i * fw * 0.068;
      ctx.beginPath();
      ctx.moveTo(sx0, hairlineY - fh * 0.01);
      ctx.quadraticCurveTo(sx0 + i * 2.5, hairTopY + fh * 0.07, sx0 * 0.92 + cx * 0.08, hairTopY + fh * 0.02);
      ctx.stroke();
    }
  }

  // 7. Lifelike Almond-Hooded Human Eyes & Feathered 3-Segment Eyebrows
  const interocular = anat.interocular * pxPerMm;
  for (const s of [-1, 1]) {
    const ex = cx + s * (interocular * 0.5 + eyeW * 0.5);

    if (pose.isArticulated && pose.part !== "assembly") {
      // Bare mechanical Part [A] / print_plate view: show recessed socket & 12-tooth rotary ratchet axle post
      ctx.fillStyle = "#1e293b";
      ctx.beginPath();
      ctx.arc(ex, eyeY, eyeRotorR + 2.0, 0, Math.PI * 2);
      ctx.fill();
      drawRatchetAxleSvg(ex, eyeY, 3.4 * pxPerMm);
    } else {
      // Both Static and Articulated Assembly views render natural almond-hooded human eyes!
      drawNaturalHumanEye(ex, eyeY, eyeW, s, pose, pose.isArticulated);
    }

    // Tapered Anatomical Eyebrow with feathered brow-hair texture
    const bhOffset = state.expr_preset === "skeptical" && s === -1 ? eyeW * 0.20 : 0;
    const archPx = state.brow_arch * eyeW * 0.22;
    const browInX = ex - s * eyeW * 0.54;
    const browInY = browY + bhOffset + state.brow_furrow * eyeW * 0.22;
    const browPeakX = ex + s * eyeW * 0.18;
    const browPeakY = browY + bhOffset - eyeW * 0.20 - archPx;
    const browOutX = ex + s * eyeW * 0.62;
    const browOutY = browY + bhOffset - state.brow_furrow * eyeW * 0.06 + eyeW * 0.06;

    const browGrad = ctx.createLinearGradient(browInX, browInY, browOutX, browOutY);
    browGrad.addColorStop(0, "rgba(30, 36, 48, 0.86)");
    browGrad.addColorStop(0.55, "rgba(23, 28, 38, 0.95)");
    browGrad.addColorStop(1, "rgba(30, 36, 48, 0.55)");
    ctx.fillStyle = browGrad;
    ctx.beginPath();
    ctx.moveTo(browInX, browInY + eyeW * 0.05);
    ctx.quadraticCurveTo(browPeakX, browPeakY - eyeW * 0.08, browOutX, browOutY);
    ctx.quadraticCurveTo(browPeakX, browPeakY + eyeW * 0.07, browInX, browInY - eyeW * 0.05);
    ctx.closePath();
    ctx.fill();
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

  // 8. Sculpted 3D Nose (Dorsal Bridge, Rounded Pronasale Tip, Alar Wings, Nostrils & Philtrum)
  const nw = fw * 0.195 * state.nose_width;
  const noseBaseY = cy - anat.nose_base_y * pxPerMm;
  const tipY = noseBaseY - (anat.face_width * 0.032 + state.nose_tip_tilt * 3.0) * pxPerMm;
  const curveX = state.nose_bridge_curve * nw * 0.20;

  // Soft Nasolabial Smile Folds (from alar wings around oral commissures)
  if (state.mouth_smile > -0.2) {
    const foldAlpha = 0.14 + Math.max(0, state.mouth_smile) * 0.22;
    ctx.strokeStyle = `rgba(115, 58, 34, ${foldAlpha.toFixed(2)})`;
    ctx.lineWidth = 1.6;
    ctx.lineCap = "round";
    for (const s of [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(cx + s * nw * 0.48, noseBaseY - nw * 0.06);
      ctx.quadraticCurveTo(
        cx + s * (mw * 0.56 + 4),
        (noseBaseY + mouthYBase) * 0.52,
        cx + s * (mw * 0.54 + 2),
        mouthYBase + 4
      );
      ctx.stroke();
    }
  }

  // Philtrum columns & central philtral dimple
  const philtrumGrad = ctx.createLinearGradient(cx - nw * 0.16, noseBaseY, cx + nw * 0.16, noseBaseY);
  philtrumGrad.addColorStop(0, "rgba(255, 232, 214, 0.35)");
  philtrumGrad.addColorStop(0.5, "rgba(115, 58, 34, 0.24)");
  philtrumGrad.addColorStop(1, "rgba(255, 232, 214, 0.35)");
  ctx.fillStyle = philtrumGrad;
  ctx.fillRect(cx - nw * 0.14, noseBaseY, nw * 0.28, Math.max(4, (mouthYBase - noseBaseY) * 0.58));

  // Lateral nasal wall soft shadows (left & right sides of the nasal bridge)
  for (const s of [-1, 1]) {
    const sideGrad = ctx.createLinearGradient(cx + curveX, (eyeY + tipY) * 0.5, cx + s * nw * 0.52, noseBaseY);
    sideGrad.addColorStop(0, "rgba(134, 78, 50, 0.05)");
    sideGrad.addColorStop(0.7, s === 1 ? "rgba(112, 58, 34, 0.34)" : "rgba(128, 70, 44, 0.22)");
    sideGrad.addColorStop(1, "rgba(112, 58, 34, 0.0)");
    ctx.fillStyle = sideGrad;
    ctx.beginPath();
    ctx.moveTo(cx, eyeY - fw * 0.01);
    ctx.quadraticCurveTo(cx + curveX + s * nw * 0.18, (eyeY + tipY) * 0.52, cx + s * nw * 0.48, noseBaseY - nw * 0.04);
    ctx.quadraticCurveTo(cx + s * nw * 0.20, noseBaseY + nw * 0.05, cx, tipY + nw * 0.14);
    ctx.closePath();
    ctx.fill();

    // Rounded Alar Nostril Wings
    const alarGrad = ctx.createRadialGradient(
      cx + s * nw * 0.33,
      noseBaseY - nw * 0.10,
      1,
      cx + s * nw * 0.34,
      noseBaseY - nw * 0.08,
      nw * 0.20
    );
    alarGrad.addColorStop(0, "#eab696");
    alarGrad.addColorStop(0.75, "#c5835e");
    alarGrad.addColorStop(1, "rgba(148, 88, 58, 0.0)");
    ctx.fillStyle = alarGrad;
    ctx.beginPath();
    ctx.arc(cx + s * nw * 0.34, noseBaseY - nw * 0.08, nw * 0.19, 0, Math.PI * 2);
    ctx.fill();
  }

  // Nasal Dorsum Bridge & Pronasale Rounded Tip Highlight
  const bridgeGrad = ctx.createLinearGradient(cx, eyeY, cx + curveX, tipY);
  bridgeGrad.addColorStop(0, "rgba(255, 236, 222, 0.25)");
  bridgeGrad.addColorStop(0.65, "rgba(255, 240, 228, 0.52)");
  bridgeGrad.addColorStop(1, "rgba(255, 240, 228, 0.65)");
  ctx.strokeStyle = bridgeGrad;
  ctx.lineWidth = Math.max(3.5, nw * 0.22);
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(cx, eyeY + fw * 0.01);
  ctx.quadraticCurveTo(cx + curveX * 0.8, (eyeY + tipY) * 0.52, cx + curveX * 0.4, tipY);
  ctx.stroke();

  const tipGrad = ctx.createRadialGradient(
    cx + curveX * 0.35 - nw * 0.04,
    tipY - nw * 0.02,
    1,
    cx + curveX * 0.35,
    tipY,
    nw * 0.22
  );
  tipGrad.addColorStop(0, "rgba(255, 243, 232, 0.72)");
  tipGrad.addColorStop(0.6, "rgba(235, 178, 146, 0.35)");
  tipGrad.addColorStop(1, "rgba(194, 128, 92, 0.0)");
  ctx.fillStyle = tipGrad;
  ctx.beginPath();
  ctx.arc(cx + curveX * 0.35, tipY, nw * 0.22, 0, Math.PI * 2);
  ctx.fill();

  // Softly shaded oblique Nostrils (Nares) flanking the central columella
  ctx.fillStyle = "#3d1e12";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.ellipse(cx + s * nw * 0.24, noseBaseY - nw * 0.02, nw * 0.10, nw * 0.055, s * 0.38, 0, Math.PI * 2);
    ctx.fill();
  }

  // 9. Beard & Mustache
  if (state.beard_style && state.beard_style !== "none") {
    ctx.fillStyle = state.beard_style === "stubble" ? "rgba(30, 41, 59, 0.32)" : "rgba(23, 29, 40, 0.90)";
    if (["goatee", "full_beard", "stubble"].includes(state.beard_style)) {
      const bw = state.beard_style === "goatee" ? fw * 0.20 : fw * 0.43 * anat.jaw_taper;
      const dropPx = state.beard_style === "stubble" ? 0 : state.beard_length * fh * 0.10;
      ctx.beginPath();
      ctx.ellipse(cx, cy + fh * 0.35 + dropPx * 0.5, bw, fh * 0.17 + dropPx * 0.5, 0, 0, Math.PI);
      ctx.fill();
    }
    if (["chevron_mustache", "handlebar_mustache", "full_beard", "goatee"].includes(state.beard_style)) {
      const my = (noseBaseY + mouthYBase) * 0.48;
      const curlDy = state.beard_style === "handlebar_mustache" ? -(state.mustache_curl * 16 + 3) : 5;
      ctx.strokeStyle = "#1e2430";
      ctx.lineWidth = Math.max(4.5, fw * 0.046);
      ctx.lineCap = "round";
      for (const s of [-1, 1]) {
        ctx.beginPath();
        ctx.moveTo(cx + s * 2, my - 1);
        ctx.bezierCurveTo(cx + s * mw * 0.2, my - 6, cx + s * mw * 0.36, my + 5, cx + s * mw * 0.54, my + curlDy);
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
    drawSculptedMouthAndTongue(cx, mouthYBase, mw, lipT, state.mouth_smile, 0.5, 0);
  } else {
    // Lifelike connected upper & lower lips, curved dental arches, and protruding 3D tongue!
    drawSculptedMouthAndTongue(cx, mouthYBase, mw, lipT, state.mouth_smile, openH, tongueOut);
  }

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

// Allow URL query parameters (e.g. ?tongue_protrusion=0.75&mouth_openness=0.45&sim=1) to pre-configure the studio
if (typeof window !== "undefined" && window.location.search) {
  const params = new URLSearchParams(window.location.search);
  for (const id of SLIDER_IDS) {
    if (params.has(id)) {
      state[id] = Number(params.get(id));
      if (FACS_SLIDER_IDS.has(id)) state.expr_preset = "custom";
    }
  }
  for (const id of SELECT_IDS) {
    if (params.has(id)) {
      state[id] = params.get(id);
    }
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
        pupil_gaze_x,
        pupil_gaze_y,
        brow_height,
        brow_arch,
        brow_furrow,
        mouth_smile,
        mouth_openness,
        jaw_drop,
        tongue_protrusion,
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
        tongue_protrusion: tongue_protrusion ?? 0,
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
      const tonguePct = Math.round((targetFace.expression.tongue_protrusion || 0) * 100);
      speakerTelemetryEl.innerHTML =
        `<div><strong>Active Target: Speaker #${targetFace.index + 1}</strong> · ` +
        `Shape <code>${targetFace.anatomy.face_shape}</code> · ` +
        `Expression <code>${targetFace.expression.detected_preset}</code> · ` +
        `Mouth Open <code>${Math.round(targetFace.expression.mouth_openness * 100)}%</code> · ` +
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

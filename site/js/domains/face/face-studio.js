import {
  FACE_EXPRESSION_PRESETS,
  buildCraniumContourPts,
  computeFaceAnatomySpec,
  defaultFaceState,
  generateFaceReliefTriangles,
} from "./face-domain.js";
import {
  DEFAULT_HUMAN_FACE_SCAD_TEMPLATE,
  buildFaceFilename,
  generateFaceScadSource,
} from "./face-scad-generator.js";
import { trianglesToSingleColor3mf } from "../wasm-lab/threemf-reverse-engineer.js";

const state = defaultFaceState();
let baseScadCode = DEFAULT_HUMAN_FACE_SCAD_TEMPLATE;

const canvas = document.getElementById("faceCanvas");
const ctx = canvas.getContext("2d");
const statusEl = document.getElementById("faceStatus");

const SLIDER_IDS = [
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

function drawFacePreview() {
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  const anat = computeFaceAnatomySpec(state);
  const pxPerMm = 3.0;
  const cx = w * 0.5;
  const cy = h * 0.48;
  const fw = anat.face_width * pxPerMm;
  const fh = anat.face_height * pxPerMm;

  ctx.save();

  // 1. Backing Plaque Medallion or Sculpted Bust Shoulder Plinth
  const padMm = state.form_factor === "relief_plaque" ? 5.2 : 3.2;
  const backPts = buildCraniumContourPts(anat, padMm, 12);
  ctx.fillStyle = "#334155";
  tracePolygonPath(backPts, cx, cy, pxPerMm);
  ctx.fill();

  if (state.form_factor === "sculpted_bust") {
    ctx.fillStyle = "#1e293b";
    ctx.beginPath();
    ctx.ellipse(cx, cy + fh * 0.58, fw * 0.48, fh * 0.16, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#d97706";
    ctx.fillRect(cx - fw * 0.19, cy + fh * 0.34, fw * 0.38, fh * 0.22);
  }

  // 2. Pinna Ears (Helix, Concha Bowl & Tragus)
  const earSpanMm = (anat.brow_y - anat.nose_base_y) * 0.98 * state.ear_size;
  const earH = earSpanMm * pxPerMm;
  const earW = earH * 0.48 * (0.72 + state.ear_protrusion * 0.55);
  const earY = cy - ((anat.brow_y + anat.nose_base_y) * 0.5) * pxPerMm;
  for (const s of [-1, 1]) {
    const earX = cx + s * (fw * 0.485 + earW * 0.18);
    ctx.save();
    ctx.translate(earX, earY);
    ctx.rotate((s * 7 * Math.PI) / 180);
    ctx.fillStyle = "#e5b887";
    ctx.beginPath();
    ctx.ellipse(0, 0, earW * 0.52, earH * 0.5, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#c6925d";
    ctx.beginPath();
    ctx.ellipse(-s * earW * 0.06, -earH * 0.04, earW * 0.28, earH * 0.26, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  // 3. C1-Continuous Cubic Bezier Cranium
  const craniumPts = buildCraniumContourPts(anat, 0.0, 12);
  ctx.fillStyle = "#f59e0b";
  tracePolygonPath(craniumPts, cx, cy, pxPerMm);
  ctx.fill();

  // 4. Zygomatic Cheek Apples (AU6) & Chin Boss
  const smilePos = Math.max(0, state.mouth_smile);
  const cheekY = cy - ((anat.eye_y + anat.nose_base_y) * 0.45 + smilePos * 2.2) * pxPerMm;
  const cheekR = fw * (0.13 + state.cheek_puff * 0.025 + smilePos * 0.015);
  ctx.fillStyle = "rgba(249, 115, 22, 0.35)";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.ellipse(cx + s * fw * 0.30, cheekY, cheekR * 1.15, cheekR * 0.82, 0, 0, Math.PI * 2);
    ctx.fill();
  }

  // 5. Crown Hair
  if (state.hair_style && state.hair_style !== "none") {
    ctx.fillStyle = "#1e293b";
    ctx.beginPath();
    ctx.ellipse(cx, cy - fh * 0.30, fw * 0.51, fh * 0.25, 0, Math.PI, Math.PI * 2);
    ctx.fill();
  }

  // 6. Almond Palpebral Fissure Eyes, Clipped Iris/Pupil, Catchlight & Eyelids
  const eyeW = anat.eye_w * pxPerMm;
  const interocular = anat.interocular * pxPerMm;
  const eyeY = cy - anat.eye_y * pxPerMm;
  const browY = cy - (anat.brow_y + state.brow_height * anat.eye_w * 0.34) * pxPerMm;

  for (const s of [-1, 1]) {
    const ex = cx + s * (interocular * 0.5 + eyeW * 0.5);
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
      ctx.fillStyle = "#1e293b";
      ctx.beginPath();
      ctx.arc(gx, gy, eyeW * 0.108 * state.iris_size, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#f8fafc";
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

    // 3-Segment Eyebrow
    const bhOffset = state.expr_preset === "skeptical" && s === -1 ? eyeW * 0.22 : 0;
    const archPx = state.brow_arch * eyeW * 0.24;
    ctx.strokeStyle = "#1e293b";
    ctx.lineWidth = Math.max(3.5, eyeW * 0.16);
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

  // 7. Nasal Pyramid, Alar Wings & Nostrils
  const nw = fw * 0.195 * state.nose_width;
  const noseBaseY = cy - anat.nose_base_y * pxPerMm;
  const tipY = noseBaseY - (anat.face_width * 0.03 + state.nose_tip_tilt * 3.0) * pxPerMm;
  const curveX = state.nose_bridge_curve * nw * 0.20;
  ctx.fillStyle = "#d97706";
  ctx.beginPath();
  ctx.moveTo(cx, eyeY - fw * 0.02);
  ctx.quadraticCurveTo(cx + curveX + nw * 0.22, (eyeY + tipY) * 0.5, cx + nw * 0.48, noseBaseY);
  ctx.quadraticCurveTo(cx, tipY + nw * 0.22, cx - nw * 0.48, noseBaseY);
  ctx.quadraticCurveTo(cx + curveX - nw * 0.22, (eyeY + tipY) * 0.5, cx, eyeY - fw * 0.02);
  ctx.closePath();
  ctx.fill();

  ctx.fillStyle = "#1e293b";
  for (const s of [-1, 1]) {
    ctx.beginPath();
    ctx.ellipse(cx + s * nw * 0.29, noseBaseY - nw * 0.03, nw * 0.11, nw * 0.07, s * 0.4, 0, Math.PI * 2);
    ctx.fill();
  }

  // 8. Beard & Mustache
  const mouthY = cy - (anat.mouth_y - state.jaw_drop * 2.6) * pxPerMm;
  const mw = fw * (0.37 + 0.05 * Math.max(0, state.mouth_smile));
  if (state.beard_style && state.beard_style !== "none") {
    ctx.fillStyle = "rgba(30, 41, 59, 0.90)";
    if (["goatee", "full_beard", "stubble"].includes(state.beard_style)) {
      const bw = state.beard_style === "goatee" ? fw * 0.22 : fw * 0.44 * anat.jaw_taper;
      const dropPx = state.beard_style === "stubble" ? 0 : state.beard_length * fh * 0.11;
      ctx.beginPath();
      ctx.ellipse(cx, cy + fh * 0.36 + dropPx * 0.5, bw, fh * 0.18 + dropPx * 0.5, 0, 0, Math.PI * 2);
      ctx.fill();
    }
    if (["chevron_mustache", "handlebar_mustache", "full_beard", "goatee"].includes(state.beard_style)) {
      const my = (noseBaseY + mouthY) * 0.5;
      const curlDy = state.beard_style === "handlebar_mustache" ? -(state.mustache_curl * 18 + 4) : 6;
      ctx.strokeStyle = "#1e293b";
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

  // 9. Cupid's-Bow Upper Lip, Lower Lip, Oral Cavity, Teeth & Tongue
  const cornerY = mouthY - state.mouth_smile * mw * 0.20;
  const openH = (state.mouth_openness * 0.24 + state.jaw_drop * 0.14) * mw;
  const lipT = Math.max(3, fw * 0.035 * state.lip_fullness);

  if (openH > 3) {
    ctx.fillStyle = "#1e293b";
    ctx.beginPath();
    ctx.moveTo(cx - mw * 0.5, cornerY);
    ctx.quadraticCurveTo(cx, mouthY - openH * 0.45, cx + mw * 0.5, cornerY);
    ctx.quadraticCurveTo(cx, mouthY + openH * 0.65, cx - mw * 0.5, cornerY);
    ctx.closePath();
    ctx.fill();

    // Upper teeth band
    ctx.fillStyle = "#f8fafc";
    ctx.fillRect(cx - mw * 0.28, mouthY - openH * 0.32, mw * 0.56, Math.max(3, openH * 0.25));
  }

  ctx.strokeStyle = "#dc2626";
  ctx.lineWidth = lipT;
  ctx.lineCap = "round";
  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.5, cornerY);
  ctx.bezierCurveTo(cx - mw * 0.2, mouthY - openH * 0.45 - lipT * 0.6, cx - mw * 0.08, mouthY - openH * 0.45 - lipT * 0.9, cx, mouthY - openH * 0.45 - lipT * 0.3);
  ctx.bezierCurveTo(cx + mw * 0.08, mouthY - openH * 0.45 - lipT * 0.9, cx + mw * 0.2, mouthY - openH * 0.45 - lipT * 0.6, cx + mw * 0.5, cornerY);
  ctx.stroke();

  ctx.beginPath();
  ctx.moveTo(cx - mw * 0.5, cornerY);
  ctx.quadraticCurveTo(cx, mouthY + openH * 0.65 + lipT * 0.5, cx + mw * 0.5, cornerY);
  ctx.stroke();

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

document.getElementById("downloadScadBtn").addEventListener("click", () => {
  const scad = generateFaceScadSource(baseScadCode, state);
  const filename = buildFaceFilename(state, "scad");
  downloadBlob(scad, filename, "text/plain;charset=utf-8");
  statusEl.textContent = `Downloaded ${filename}`;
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

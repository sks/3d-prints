/**
 * Webcam 3D Facial Feature Recognition & Active-Speaker ("Who Is Talking") Controller
 * (site/js/domains/face/face-webcam-tracker.js)
 *
 * Powered by two established browser JS libraries loaded via ES Module importmap / jsDelivr CDN:
 *   1. `@mediapipe/tasks-vision` (`FilesetResolver`, `FaceLandmarker`, `DrawingUtils`):
 *      - Real-time 478 3D canonical facial landmarks for up to 4 faces (`numFaces: 4`)
 *      - 52 pre-computed ARKit / FACS blendshapes (`outputFaceBlendshapes: true`)
 *      - 4x4 3D rigid head transformation matrices (`outputFacialTransformationMatrices: true`)
 *      - Built-in canvas mesh wireframe drawing (`DrawingUtils` + `FaceLandmarker.FACE_LANDMARKS_*`)
 *   2. `hark` (`https://cdn.jsdelivr.net/npm/hark@1.2.3/+esm`):
 *      - WebRTC / Web Audio microphone voice-activity detection (`speaking`, `stopped_speaking`, `volume_change`)
 *
 * Also includes a 1-click "Simulate 2 Speakers" synthetic stream so users without a camera
 * can test multi-face active-speaker switching and 3D bust fitting immediately.
 */

import { ActiveSpeakerTracker } from "./face-domain.js";

const MEDIAPIPE_ESM_URL =
  "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.18/vision_bundle.mjs";
const MEDIAPIPE_WASM_ROOT =
  "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@0.10.18/wasm";
const MEDIAPIPE_FACE_MODEL_URL =
  "https://storage.googleapis.com/mediapipe-models/face_landmarker/face_landmarker/float16/1/face_landmarker.task";
const HARK_ESM_URL = "https://cdn.jsdelivr.net/npm/hark@1.2.3/+esm";

/**
 * Generate a 478-landmark canonical 3D face array for synthetic multi-speaker demo or testing.
 */
export function buildSynthetic478Landmarks({
  centerX = 0.5,
  centerY = 0.5,
  width = 0.24,
  height = 0.31,
  templeRatio = 0.92,
  jawRatio = 0.75,
  chinRatio = 0.45,
  noseWidthRatio = 0.255,
  noseLenRatio = 0.31,
  lipFullRatio = 0.26,
  mouthOpen = 0.15,
  mouthShiftX = 0.0,
  mouthAsym = 0.0,
  jawShiftX = 0.0,
  eyeTiltDeg = 4.0,
  earSizeRatio = 0.295,
  earFlareRatio = 0.08,
  headRollDeg = 0.0,
  headYawDeg = 0.0,
  headPitchDeg = 0.0,
} = {}) {
  const pts = Array.from({ length: 478 }, (_, idx) => {
    const angle = (idx / 478) * Math.PI * 2;
    return {
      x: centerX + Math.cos(angle) * width * 0.35,
      y: centerY + Math.sin(angle) * height * 0.35,
      z: 0.0,
    };
  });

  // Key anatomical landmarks used by extractAnatomyFromLandmarks
  pts[10] = { x: centerX, y: centerY - height * 0.5, z: -0.01 }; // Trichion
  pts[152] = { x: centerX + jawShiftX * width * 0.085, y: centerY + height * 0.5 + mouthOpen * 0.03, z: -0.01 }; // Menton
  pts[234] = { x: centerX - width * 0.5, y: centerY, z: 0.0 }; // Left zygoma
  pts[454] = { x: centerX + width * 0.5, y: centerY, z: 0.0 }; // Right zygoma
  pts[54] = { x: centerX - width * 0.5 * templeRatio, y: centerY - height * 0.26, z: 0.0 };
  pts[284] = { x: centerX + width * 0.5 * templeRatio, y: centerY - height * 0.26, z: 0.0 };
  pts[172] = { x: centerX - width * 0.5 * jawRatio, y: centerY + height * 0.28, z: 0.0 };
  pts[397] = { x: centerX + width * 0.5 * jawRatio, y: centerY + height * 0.28, z: 0.0 };
  // Periauricular ear attachment landmarks (127/356 supra-auricular top, 93/323 mid-ear, 132/361 lobule root)
  const earHalfH = height * earSizeRatio * 0.5;
  pts[127] = { x: centerX - width * (0.48 + earFlareRatio * 0.5), y: centerY - earHalfH, z: 0.01 };
  pts[132] = { x: centerX - width * (0.47 + earFlareRatio * 0.5), y: centerY + earHalfH, z: 0.01 };
  pts[93] = { x: centerX - width * (0.50 + earFlareRatio), y: centerY + earHalfH * 0.35, z: 0.01 };
  pts[356] = { x: centerX + width * (0.48 + earFlareRatio * 0.5), y: centerY - earHalfH, z: 0.01 };
  pts[361] = { x: centerX + width * (0.47 + earFlareRatio * 0.5), y: centerY + earHalfH, z: 0.01 };
  pts[323] = { x: centerX + width * (0.50 + earFlareRatio), y: centerY + earHalfH * 0.35, z: 0.01 };
  const chinW = width * jawRatio * chinRatio;
  pts[149] = { x: centerX - chinW * 0.5, y: centerY + height * 0.44, z: -0.01 };
  pts[378] = { x: centerX + chinW * 0.5, y: centerY + height * 0.44, z: -0.01 };

  // Nasal pyramid landmarks
  const nw = width * noseWidthRatio;
  const nl = height * noseLenRatio;
  pts[168] = { x: centerX, y: centerY - height * 0.14, z: -0.03 }; // Nasion
  pts[6] = { x: centerX, y: centerY - height * 0.14 + nl * 0.45, z: -0.045 }; // Rhinion
  pts[197] = pts[6];
  pts[1] = { x: centerX, y: centerY - height * 0.14 + nl * 0.86, z: -0.06 }; // Pronasale tip
  pts[2] = { x: centerX, y: centerY - height * 0.14 + nl, z: -0.035 }; // Subnasale
  pts[129] = { x: centerX - nw * 0.5, y: centerY - height * 0.14 + nl * 0.92, z: -0.025 };
  pts[358] = { x: centerX + nw * 0.5, y: centerY - height * 0.14 + nl * 0.92, z: -0.025 };

  // Mouth & vermilion landmarks (supports lateral lip shift `mouthShiftX` and corner tilt `mouthAsym`)
  const mw = width * 0.42;
  const lipH = mw * lipFullRatio;
  const my = centerY + height * 0.24;
  const mShift = mouthShiftX * width * 0.085;
  const cTilt = mouthAsym * mw * 0.18;
  pts[61] = { x: centerX - mw * 0.5 + mShift, y: my + cTilt, z: -0.02 };
  pts[291] = { x: centerX + mw * 0.5 + mShift, y: my - cTilt, z: -0.02 };
  pts[13] = { x: centerX + mShift * 0.75, y: my - mouthOpen * 0.018, z: -0.03 };
  pts[14] = { x: centerX + mShift * 0.75, y: my + mouthOpen * 0.028, z: -0.03 };
  pts[0] = { x: centerX + mShift * 0.65, y: pts[13].y - lipH * 0.48, z: -0.032 };
  pts[17] = { x: centerX + mShift * 0.80, y: pts[14].y + lipH * 0.52, z: -0.032 };

  // Eyes & iris landmarks
  const eyeW = width * 0.22;
  const tiltDy = Math.tan((eyeTiltDeg * Math.PI) / 180) * eyeW;
  const ey = centerY - height * 0.12;
  pts[133] = { x: centerX - width * 0.11, y: ey, z: -0.02 };
  pts[33] = { x: centerX - width * 0.11 - eyeW, y: ey - tiltDy, z: -0.01 };
  pts[362] = { x: centerX + width * 0.11, y: ey, z: -0.02 };
  pts[263] = { x: centerX + width * 0.11 + eyeW, y: ey - tiltDy, z: -0.01 };
  pts[469] = { x: centerX - width * 0.22 - eyeW * 0.21, y: ey, z: -0.025 };
  pts[471] = { x: centerX - width * 0.22 + eyeW * 0.21, y: ey, z: -0.025 };

  // Apply optional 3D head pose tilt (`headRollDeg`, `headYawDeg`, `headPitchDeg`) around (centerX, centerY)
  if (Math.abs(headRollDeg) > 1e-3 || Math.abs(headYawDeg) > 1e-3 || Math.abs(headPitchDeg) > 1e-3) {
    const rollR = (headRollDeg * Math.PI) / 180;
    const cosR = Math.cos(rollR);
    const sinR = Math.sin(rollR);
    const yawFrac = (headYawDeg / 40) * 0.14;
    const pitchFrac = (headPitchDeg / 30) * 0.10;
    for (let i = 0; i < pts.length; i++) {
      const p = pts[i];
      const depthBoost = p.z < -0.025 ? 1.35 : 0.65;
      const dx0 = p.x - centerX - yawFrac * width * depthBoost;
      const dy0 = p.y - centerY - pitchFrac * height * depthBoost;
      pts[i] = {
        x: centerX + dx0 * cosR - dy0 * sinR,
        y: centerY + dx0 * sinR + dy0 * cosR,
        z: p.z + (dx0 / Math.max(1e-4, width)) * yawFrac * 0.08 - (dy0 / Math.max(1e-4, height)) * pitchFrac * 0.06,
      };
    }
  }

  return pts;
}

export class FaceWebcamController {
  constructor({
    videoEl,
    overlayCanvasEl,
    onFrameResult = () => {},
    onStatusChange = () => {},
  } = {}) {
    this.videoEl = videoEl;
    this.overlayCanvasEl = overlayCanvasEl;
    this.overlayCtx = overlayCanvasEl ? overlayCanvasEl.getContext("2d") : null;
    this.onFrameResult = onFrameResult;
    this.onStatusChange = onStatusChange;

    this.speakerTracker = new ActiveSpeakerTracker();
    this.faceLandmarker = null;
    this.FaceLandmarkerClass = null;
    this.drawingUtils = null;
    this.mediaStream = null;
    this.harkEvents = null;
    this.audioSpeaking = false;
    this.audioLevel = 0.0;
    this.audioDb = -100;

    this.running = false;
    this.simulatedMode = false;
    this.frozen = false;
    this.rafId = null;
    this.lastVideoTime = -1;
    this.simStartMs = 0;

    // 16x16 offscreen canvas for real-time inner-mouth/lower-lip tongue chromaticity detection
    this.tongueProbeCanvas = typeof document !== "undefined" ? document.createElement("canvas") : null;
    if (this.tongueProbeCanvas) {
      this.tongueProbeCanvas.width = 16;
      this.tongueProbeCanvas.height = 16;
      this.tongueProbeCtx = this.tongueProbeCanvas.getContext("2d", { willReadFrequently: true });
    } else {
      this.tongueProbeCtx = null;
    }

    // 96x72 offscreen canvas for real-time photometric detection of scalp hair, hair length, ear length/protrusion & facial hair
    this.appearanceProbeCanvas = typeof document !== "undefined" ? document.createElement("canvas") : null;
    if (this.appearanceProbeCanvas) {
      this.appearanceProbeCanvas.width = 96;
      this.appearanceProbeCanvas.height = 72;
      this.appearanceProbeCtx = this.appearanceProbeCanvas.getContext("2d", { willReadFrequently: true });
    } else {
      this.appearanceProbeCtx = null;
    }
  }

  /**
   * Self-calibrated skin-referenced photometric analysis of the live video frame around a detected face.
   * Extracts:
   *  - `hair_style` ("none", "short_crop", "parted_waves", "curly_crown", "spiky_crest")
   *  - `hair_length` (0.10..1.40 — crown height + lateral side-lock drape past temples/ears)
   *  - `ear_size` (0.65..1.45 — vertical pinna ear height relative to brow-to-subnasale canon)
   *  - `ear_protrusion` (0.10..1.00 — lateral ear helix projection past bizygomatic cheek border)
   *  - `beard_style` ("none", "stubble", "goatee", "full_beard", "handlebar_mustache", "chevron_mustache")
   *  - `beard_length` (0.10..1.00) & `mustache_curl` (0.00..1.00)
   */
  estimateVisualAppearance(landmarks, frameData = null) {
    if (!Array.isArray(landmarks) || landmarks.length < 400) return null;
    let data = frameData;
    const pw = 96;
    const ph = 72;
    if (!data) {
      if (!this.videoEl || !this.appearanceProbeCtx) return null;
      try {
        this.appearanceProbeCtx.drawImage(this.videoEl, 0, 0, pw, ph);
        data = this.appearanceProbeCtx.getImageData(0, 0, pw, ph).data;
      } catch (_) {
        return null;
      }
    }
    if (!data) return null;

    const getPixel = (nx, ny) => {
      if (nx < 0.005 || nx > 0.995 || ny < 0.005 || ny > 0.995) return null;
      const x = Math.max(0, Math.min(pw - 1, Math.round(nx * (pw - 1))));
      const y = Math.max(0, Math.min(ph - 1, Math.round(ny * (ph - 1))));
      const idx = (y * pw + x) * 4;
      const r = data[idx];
      const g = data[idx + 1];
      const b = data[idx + 2];
      const lum = 0.299 * r + 0.587 * g + 0.114 * b;
      return { r, g, b, lum, rg: r - g, rb: r - b };
    };

    const sampleBoxStats = (nx0, ny0, nx1, ny1, stepX = 5, stepY = 5) => {
      const xLo = Math.min(nx0, nx1);
      const xHi = Math.max(nx0, nx1);
      const yLo = Math.min(ny0, ny1);
      const yHi = Math.max(ny0, ny1);
      let rSum = 0, gSum = 0, bSum = 0, lumSum = 0, rgSum = 0, count = 0;
      const pixels = [];
      for (let i = 0; i < stepX; i++) {
        const nx = xLo + ((i + 0.5) / stepX) * (xHi - xLo);
        for (let j = 0; j < stepY; j++) {
          const ny = yLo + ((j + 0.5) / stepY) * (yHi - yLo);
          const p = getPixel(nx, ny);
          if (p) {
            rSum += p.r;
            gSum += p.g;
            bSum += p.b;
            lumSum += p.lum;
            rgSum += p.rg;
            count++;
            pixels.push(p);
          }
        }
      }
      if (count === 0) return null;
      return {
        r: rSum / count,
        g: gSum / count,
        b: bSum / count,
        lum: lumSum / count,
        rg: rgSum / count,
        count,
        pixels,
      };
    };

    // 1. Personal Clean Skin Baseline strictly from beard-free, hairline-free mid-cheekbones (101, 116, 330, 345) & nasal bridge (6, 197)
    const skinPts = [
      landmarks[101],
      landmarks[116],
      landmarks[330],
      landmarks[345],
      landmarks[6],
      landmarks[197],
    ].filter(Boolean);
    if (skinPts.length === 0 && landmarks[9]) skinPts.push(landmarks[9]);
    let sR = 0, sG = 0, sB = 0, sLum = 0, sCount = 0;
    for (const sp of skinPts) {
      const patch = sampleBoxStats(sp.x - 0.015, sp.y - 0.015, sp.x + 0.015, sp.y + 0.015, 3, 3);
      if (patch) {
        sR += patch.r;
        sG += patch.g;
        sB += patch.b;
        sLum += patch.lum;
        sCount++;
      }
    }
    if (sCount === 0) return null;
    const skinR = sR / sCount;
    const skinG = sG / sCount;
    const skinB = sB / sCount;
    const skinLum = Math.max(25, sLum / sCount);
    const skinRG = skinR - skinG;

    const pTop = landmarks[10]; // Forehead trichion
    const pMenton = landmarks[152]; // Chin bottom
    const pCheekL = landmarks[234];
    const pCheekR = landmarks[454];
    const minCheekX = Math.min(pCheekL.x, pCheekR.x);
    const maxCheekX = Math.max(pCheekL.x, pCheekR.x);
    const cx = (minCheekX + maxCheekX) * 0.5;
    const wFace = Math.max(0.06, maxCheekX - minCheekX);
    const hFace = Math.max(0.08, pMenton.y - pTop.y);

    // 2. Room Background Baseline from top-left/top-right frame corners + wall directly above the head crown
    const bgLeft = sampleBoxStats(0.01, 0.01, 0.14, 0.14, 4, 4);
    const bgRight = sampleBoxStats(0.86, 0.01, 0.99, 0.14, 4, 4);
    const upperWallTop = Math.max(0.01, pTop.y - hFace * 0.72);
    const upperWallBot = Math.max(0.04, pTop.y - hFace * 0.52);
    const upperWallBg =
      upperWallBot > upperWallTop + 0.015
        ? sampleBoxStats(cx - wFace * 0.28, upperWallTop, cx + wFace * 0.28, upperWallBot, 5, 3)
        : bgLeft || bgRight;
    const refWallLum = upperWallBg ? upperWallBg.lum : Math.max(bgLeft?.lum ?? 0, bgRight?.lum ?? 0, skinLum);

    const isBackgroundPixel = (p) => {
      if (!p) return true;
      // Never discard a dark hair pixel as background if it is distinctly darker than skin or the upper wall behind the head
      if (p.lum < skinLum * 0.78 || p.lum < refWallLum - 20) return false;
      for (const bg of [upperWallBg, bgLeft, bgRight]) {
        if (!bg) continue;
        const d = Math.abs(p.r - bg.r) + Math.abs(p.g - bg.g) + Math.abs(p.b - bg.b);
        if (d < 34 && Math.abs(p.lum - bg.lum) < 15) return true;
      }
      return false;
    };

    const isSkinPixel = (p, tolScale = 1.0) => {
      if (!p) return false;
      const d = Math.abs(p.r - skinR) + Math.abs(p.g - skinG) + Math.abs(p.b - skinB);
      const rgDiff = Math.abs(p.rg - skinRG);
      const lumRatio = p.lum / skinLum;
      return d < 46 * tolScale && rgDiff < 14 * tolScale && lumRatio > 0.62 && lumRatio < 1.26;
    };

    const isHairPixel = (p) => {
      if (!p || isBackgroundPixel(p)) return false;
      // 1. Hair darker than facial skin
      if (p.lum < skinLum * 0.84) return true;
      // 2. Backlit / overhead-lit hair silhouette darker than the wall behind the head and distinct from warm cheek skin
      if (p.lum < refWallLum - 18 && !isSkinPixel(p, 0.95)) return true;
      // 3. Brown/black/ash/grey hair reflects less red-over-green hemoglobin warmth than cheek skin (`skinRG - p.rg > 10`)
      if (skinRG - p.rg > 10 && p.lum < Math.max(skinLum * 1.22, refWallLum - 12)) return true;
      if (!isSkinPixel(p, 0.90) && Math.abs(p.rg - skinRG) > 13) return true;
      return false;
    };

    // 3. Lateral Pinna Ear Scan (Ear Length `ear_size` & Lateral Flare `ear_protrusion`)
    const yBrow = Math.min(landmarks[70]?.y ?? pTop.y + hFace * 0.24, landmarks[300]?.y ?? pTop.y + hFace * 0.24);
    const yMouth = Math.max(landmarks[61]?.y ?? pTop.y + hFace * 0.72, landmarks[291]?.y ?? pTop.y + hFace * 0.72);
    const yEarTop = yBrow - hFace * 0.05;
    const yEarBot = yMouth + hFace * 0.03;
    const nSlices = 14;

    const scanEarSide = (sideSign) => {
      // sideSign = -1 scans left of minCheekX; +1 scans right of maxCheekX
      const baseX = sideSign < 0 ? minCheekX : maxCheekX;
      let activeSlices = 0;
      let firstSlice = -1;
      let lastSlice = -1;
      let maxFlareFrac = 0;
      for (let k = 0; k < nSlices; k++) {
        const ny = yEarTop + ((k + 0.5) / nSlices) * (yEarBot - yEarTop);
        let sliceMaxStep = 0;
        for (let step = 1; step <= 8; step++) {
          const flareFrac = (step / 8) * 0.22;
          const nx = baseX + sideSign * wFace * flareFrac;
          const p = getPixel(nx, ny);
          if (p && !isBackgroundPixel(p) && isSkinPixel(p, 1.18)) {
            sliceMaxStep = flareFrac;
          }
        }
        if (sliceMaxStep > 0.025) {
          activeSlices++;
          if (firstSlice < 0) firstSlice = k;
          lastSlice = k;
          if (sliceMaxStep > maxFlareFrac) maxFlareFrac = sliceMaxStep;
        }
      }
      const spanFrac =
        firstSlice >= 0 && lastSlice >= firstSlice
          ? ((lastSlice - firstSlice + 1) / nSlices) * 0.65 + (activeSlices / nSlices) * 0.35
          : 0.52;
      return { spanFrac, maxFlareFrac };
    };

    const earL = scanEarSide(-1);
    const earR = scanEarSide(1);
    const bestEarSpan = Math.max(earL.spanFrac, earR.spanFrac);
    const bestEarFlare = Math.max(earL.maxFlareFrac, earR.maxFlareFrac);
    const ear_size = Number(Math.min(1.45, Math.max(0.65, 0.66 + bestEarSpan * 0.72)).toFixed(2));
    const ear_protrusion = Number(Math.min(1.0, Math.max(0.15, 0.18 + (bestEarFlare / 0.20) * 0.78)).toFixed(2));

    // 4. Scalp Hair Style (`hair_style`) & Hair Length / Volume (`hair_length`)
    const countHairRatio = (stats) => {
      if (!stats || stats.count === 0) return { hairRatio: 0, skinRatio: 0, contrast: 0 };
      let hC = 0, sC = 0;
      for (const p of stats.pixels) {
        if (isHairPixel(p)) hC++;
        else if (isSkinPixel(p, 1.0)) sC++;
      }
      const refLum = Math.max(skinLum, refWallLum * 0.88);
      const lumDrop = Math.max(0, (refLum - stats.lum) / Math.max(25, refLum));
      const rgDrop = Math.max(0, (skinRG - stats.rg) / 36);
      return {
        hairRatio: hC / stats.count,
        skinRatio: sC / stats.count,
        contrast: lumDrop * 0.55 + rgDrop * 0.45,
      };
    };

    // Note: MediaPipe landmark 10 (`pTop`) sits inside the upper forehead (~0.08..0.12*hFace below the hairline).
    // Sample the forehead fringe (pTop.y - 0.08*hFace .. pTop.y + 0.12*hFace), lower crown (-0.30.. -0.06*hFace), and upper crown (-0.52.. -0.26*hFace).
    const fringeStats = countHairRatio(
      sampleBoxStats(cx - wFace * 0.30, pTop.y - hFace * 0.08, cx + wFace * 0.30, pTop.y + hFace * 0.12, 6, 4)
    );
    const lowCrownStats = countHairRatio(
      sampleBoxStats(cx - wFace * 0.38, pTop.y - hFace * 0.30, cx + wFace * 0.38, pTop.y - hFace * 0.05, 7, 5)
    );
    const highCrownStats = countHairRatio(
      sampleBoxStats(cx - wFace * 0.32, pTop.y - hFace * 0.52, cx + wFace * 0.32, pTop.y - hFace * 0.26, 6, 4)
    );
    const haloLStats = countHairRatio(
      sampleBoxStats(minCheekX - wFace * 0.26, pTop.y - hFace * 0.28, minCheekX + wFace * 0.04, pTop.y + hFace * 0.12, 4, 5)
    );
    const haloRStats = countHairRatio(
      sampleBoxStats(maxCheekX - wFace * 0.04, pTop.y - hFace * 0.28, maxCheekX + wFace * 0.26, pTop.y + hFace * 0.12, 4, 5)
    );
    const haloHair = (haloLStats.hairRatio + haloRStats.hairRatio) * 0.5;

    // Scan vertical crown silhouette extent above pTop.y (-0.04*hFace up to -0.48*hFace)
    let crownActiveRows = 0;
    let highestCrownFrac = 0.0;
    const nCrownRows = 10;
    for (let rIdx = 0; rIdx < nCrownRows; rIdx++) {
      const fracAbove = 0.04 + (rIdx / (nCrownRows - 1)) * 0.44;
      const ny = pTop.y - hFace * fracAbove;
      if (ny < 0.01) continue;
      let rowHair = 0;
      const nCols = 5;
      for (let cIdx = 0; cIdx < nCols; cIdx++) {
        const nx = cx + ((cIdx / (nCols - 1)) - 0.5) * wFace * 0.56;
        const p = getPixel(nx, ny);
        if (isHairPixel(p)) rowHair++;
      }
      if (rowHair >= 2) {
        crownActiveRows++;
        highestCrownFrac = fracAbove;
      }
    }

    // Measure lateral temple/side-lock hair drape depth from temple down to lower jaw
    let sideDrapeSlices = 0;
    const nDrape = 10;
    for (let k = 0; k < nDrape; k++) {
      const ny = pTop.y + hFace * (0.02 + (k / nDrape) * 0.85);
      const pL1 = getPixel(minCheekX - wFace * 0.04, ny);
      const pL2 = getPixel(minCheekX - wFace * 0.13, ny);
      const pR1 = getPixel(maxCheekX + wFace * 0.04, ny);
      const pR2 = getPixel(maxCheekX + wFace * 0.13, ny);
      const leftHasHair = isHairPixel(pL1) || isHairPixel(pL2);
      const rightHasHair = isHairPixel(pR1) || isHairPixel(pR2);
      if (leftHasHair || rightHasHair) sideDrapeSlices++;
    }
    const sideDrapeRatio = sideDrapeSlices / nDrape;
    const effectiveHairScore = Math.max(
      lowCrownStats.hairRatio,
      highCrownStats.hairRatio,
      fringeStats.hairRatio,
      lowCrownStats.contrast,
      highestCrownFrac * 1.15
    );

    let hair_style = "short_crop";
    let hair_length = 0.55;
    if (
      lowCrownStats.skinRatio > 0.68 &&
      effectiveHairScore < 0.16 &&
      haloHair < 0.16 &&
      highestCrownFrac < 0.18
    ) {
      hair_style = "none";
      hair_length = 0.10;
    } else {
      hair_length = Number(
        Math.min(
          1.40,
          Math.max(
            0.30,
            0.28 +
              Math.max(lowCrownStats.hairRatio, lowCrownStats.contrast) * 0.28 +
              Math.max(highCrownStats.hairRatio, highestCrownFrac) * 0.36 +
              sideDrapeRatio * 0.36 +
              haloHair * 0.20
          )
        ).toFixed(2)
      );
      if (haloHair > 0.46 && (highCrownStats.hairRatio > 0.38 || lowCrownStats.hairRatio > 0.52)) {
        hair_style = "curly_crown";
      } else if (highCrownStats.hairRatio > 0.48 && haloHair < 0.26 && highestCrownFrac > 0.36) {
        hair_style = "spiky_crest";
      } else if (fringeStats.hairRatio > 0.34 || sideDrapeRatio > 0.45 || highestCrownFrac > 0.26) {
        hair_style = "parted_waves";
      } else {
        hair_style = "short_crop";
      }
    }

    // 5. Lower-Face Mustache & Beard Photometric Detection (`beard_style`, `beard_length`, `mustache_curl`)
    const pSubnasale = landmarks[2];
    const pUpperLip = landmarks[0];
    const pLowerLip = landmarks[17];
    const pMouthL = landmarks[61];
    const pMouthR = landmarks[291];
    const mMinX = Math.min(pMouthL.x, pMouthR.x);
    const mMaxX = Math.max(pMouthL.x, pMouthR.x);
    const mwNorm = Math.max(0.03, mMaxX - mMinX);

    const hairContrastScore = (stats) => {
      if (!stats || stats.count === 0) return 0;
      const lumDrop = Math.max(0, (skinLum - stats.lum) / skinLum);
      const rgDrop = Math.max(0, (skinRG - stats.rg) / 48) * 0.28;
      let darkRatio = 0;
      for (const p of stats.pixels) {
        if (p.lum < skinLum * 0.77) darkRatio += 1;
      }
      darkRatio /= stats.count;
      return lumDrop * 0.58 + darkRatio * 0.32 + rgDrop;
    };

    const mustStats = sampleBoxStats(
      mMinX + mwNorm * 0.12,
      pSubnasale.y + hFace * 0.01,
      mMaxX - mwNorm * 0.12,
      pUpperLip.y - hFace * 0.005,
      5,
      3
    );
    const wingLStats = sampleBoxStats(
      mMinX - mwNorm * 0.26,
      pSubnasale.y + hFace * 0.02,
      mMinX + mwNorm * 0.04,
      pMouthL.y + hFace * 0.03,
      3,
      3
    );
    const wingRStats = sampleBoxStats(
      mMaxX - mwNorm * 0.04,
      pSubnasale.y + hFace * 0.02,
      mMaxX + mwNorm * 0.26,
      pMouthR.y + hFace * 0.03,
      3,
      3
    );
    const chinStats = sampleBoxStats(
      mMinX + mwNorm * 0.05,
      pLowerLip.y + hFace * 0.025,
      mMaxX - mwNorm * 0.05,
      pMenton.y - hFace * 0.005,
      5,
      4
    );
    const jawLStats = sampleBoxStats(
      minCheekX + wFace * 0.06,
      pMouthL.y - hFace * 0.02,
      mMinX - mwNorm * 0.05,
      pMenton.y - hFace * 0.05,
      4,
      4
    );
    const jawRStats = sampleBoxStats(
      mMaxX + mwNorm * 0.05,
      pMouthR.y - hFace * 0.02,
      maxCheekX - wFace * 0.06,
      pMenton.y - hFace * 0.05,
      4,
      4
    );
    const subChinStats = sampleBoxStats(
      mMinX,
      pMenton.y + hFace * 0.01,
      mMaxX,
      pMenton.y + hFace * 0.16,
      5,
      4
    );

    const mustC = hairContrastScore(mustStats);
    const wingC = (hairContrastScore(wingLStats) + hairContrastScore(wingRStats)) * 0.5;
    const chinC = hairContrastScore(chinStats);
    const jawC = (hairContrastScore(jawLStats) + hairContrastScore(jawRStats)) * 0.5;
    const subChinC = hairContrastScore(subChinStats);

    let beard_style = "none";
    let beard_length = 0.50;
    let mustache_curl = 0.20;

    if (chinC > 0.17 && jawC > 0.15) {
      beard_style = "full_beard";
      beard_length = Number(Math.min(1.0, Math.max(0.25, 0.30 + chinC * 0.75 + subChinC * 0.45)).toFixed(2));
      mustache_curl = Number(Math.min(1.0, Math.max(0.15, wingC * 1.1)).toFixed(2));
    } else if (chinC > 0.17 && jawC <= 0.15) {
      beard_style = "goatee";
      beard_length = Number(Math.min(1.0, Math.max(0.20, 0.25 + chinC * 0.65 + subChinC * 0.40)).toFixed(2));
      mustache_curl = Number(Math.min(1.0, Math.max(0.15, wingC * 1.0)).toFixed(2));
    } else if (mustC > 0.18 && chinC < 0.14) {
      beard_style = wingC > 0.18 ? "handlebar_mustache" : "chevron_mustache";
      mustache_curl = Number(Math.min(1.0, Math.max(0.15, 0.15 + wingC * 1.25)).toFixed(2));
    } else if (Math.max(chinC, jawC) > 0.11) {
      beard_style = "stubble";
      beard_length = 0.20;
    }

    return {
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
   * Estimate visual tongue protrusion (0..1) from the live webcam video frame + 478 landmarks.
   * MediaPipe's base `face_landmarker.task` often reports `tongueOut = 0` on browser delegates;
   * sampling the lower oral cavity & lower-lip region (landmarks 13..17..18 between mouth corners 78..308)
   * detects the warm pink/crimson tongue dorsum & protruding tip reliably whenever the mouth is open.
   */
  estimateVisualTongueProtrusion(landmarks, blendshapeCategories = null) {
    if (!this.videoEl || !this.tongueProbeCtx || !Array.isArray(landmarks) || landmarks.length < 400) {
      return 0;
    }
    const vw = this.videoEl.videoWidth || 640;
    const vh = this.videoEl.videoHeight || 480;
    if (vw < 32 || vh < 32) return 0;

    const pUpperInner = landmarks[13];
    const pLowerInner = landmarks[14];
    const pLowerOuter = landmarks[17];
    const pChinTop = landmarks[18] || landmarks[152];
    const pLeftCorner = landmarks[78] || landmarks[61];
    const pRightCorner = landmarks[308] || landmarks[291];
    const pNoseBase = landmarks[2];
    const pMenton = landmarks[152];
    if (!pUpperInner || !pLowerInner || !pLowerOuter || !pLeftCorner || !pRightCorner) return 0;

    const mouthW = Math.max(1e-4, Math.hypot(pRightCorner.x - pLeftCorner.x, pRightCorner.y - pLeftCorner.y));
    const innerOpen = Math.max(0, pLowerInner.y - pUpperInner.y);
    const mar = innerOpen / mouthW;
    if (mar < 0.11) return 0; // Mouth closed — tongue cannot protrude

    // Geometric lower-lip / chin downward stretch ratio when sticking tongue out over lower lip
    const lowerFaceH = Math.max(1e-4, (pMenton?.y || 0.8) - (pNoseBase?.y || 0.5));
    const lowerVermilionSpan = Math.max(0, (pChinTop?.y || pLowerOuter.y) - pUpperInner.y) / lowerFaceH;

    // Sample a 16x16 ROI covering the lower half of the open oral cavity + lower lip (where a protruding tongue sits)
    const cx = (pLeftCorner.x + pRightCorner.x) * 0.5;
    const roiW = Math.max(12, mouthW * vw * 0.46);
    const roiTopY = (pUpperInner.y * 0.35 + pLowerInner.y * 0.65) * vh;
    const roiBotY = (pLowerOuter.y * 0.75 + (pChinTop?.y || pLowerOuter.y) * 0.25) * vh;
    const roiH = Math.max(10, roiBotY - roiTopY + innerOpen * vh * 0.55);
    const sx = Math.max(0, Math.min(vw - roiW, cx * vw - roiW * 0.5));
    const sy = Math.max(0, Math.min(vh - roiH, roiTopY));

    try {
      this.tongueProbeCtx.drawImage(this.videoEl, sx, sy, roiW, roiH, 0, 0, 16, 16);
      const img = this.tongueProbeCtx.getImageData(0, 0, 16, 16).data;
      let pinkPixels = 0;
      let darkCavityPixels = 0;
      let totalValid = 0;
      let redExcessSum = 0;

      for (let idx = 0; idx < img.length; idx += 4) {
        const r = img[idx];
        const g = img[idx + 1];
        const b = img[idx + 2];
        const lum = 0.299 * r + 0.587 * g + 0.114 * b;
        totalValid++;

        if (lum < 38) {
          darkCavityPixels++;
          continue;
        }
        // Exclude bright white teeth (high G and B, low R-G difference)
        const isTeeth = lum > 155 && r - g < 22 && Math.abs(g - b) < 22;
        if (isTeeth) continue;

        // Warm pink/crimson lingual mucosa chromaticity signature:
        const rgDiff = r - g;
        const rbDiff = r - b;
        const rgRatio = r / Math.max(1, g);
        if (r > 72 && rgDiff > 18 && rbDiff > 14 && rgRatio > 1.21 && lum < 235) {
          pinkPixels++;
          redExcessSum += Math.min(1, (rgDiff - 14) / 48);
        }
      }

      if (totalValid === 0) return 0;
      const pinkFillRatio = pinkPixels / totalValid;
      const darkRatio = darkCavityPixels / totalValid;
      const avgRedness = pinkPixels > 0 ? redExcessSum / pinkPixels : 0;

      // When mouth is open normally, the inner cavity has high darkRatio; when tongue fills & protrudes over lower lip,
      // pinkFillRatio is high (> 0.34), darkRatio drops, and mar / lowerVermilionSpan are elevated.
      if (pinkFillRatio < 0.30) return 0;
      const openFactor = Math.min(1, Math.max(0, (mar - 0.11) / 0.24));
      const fillFactor = Math.min(1, Math.max(0, (pinkFillRatio - 0.28) / 0.44));
      const nonCavityBonus = darkRatio < 0.28 ? 0.18 : 0.0;
      const stretchBonus = lowerVermilionSpan > 0.36 ? Math.min(0.22, (lowerVermilionSpan - 0.36) * 1.1) : 0.0;

      const score = Math.min(
        1.0,
        openFactor * (fillFactor * 0.72 + avgRedness * 0.28) + nonCavityBonus + stretchBonus
      );
      return Number(score.toFixed(2));
    } catch (_) {
      return 0;
    }
  }

  async ensureMediaPipeLoaded() {
    if (this.faceLandmarker) return this.faceLandmarker;
    this.onStatusChange("Loading @mediapipe/tasks-vision FaceLandmarker WASM & 52-blendshape model...");

    let mpVision = null;
    try {
      mpVision = await import("@mediapipe/tasks-vision");
    } catch (_) {
      mpVision = await import(MEDIAPIPE_ESM_URL);
    }

    const { FilesetResolver, FaceLandmarker, DrawingUtils } = mpVision;
    this.FaceLandmarkerClass = FaceLandmarker;
    if (this.overlayCtx && DrawingUtils) {
      this.drawingUtils = new DrawingUtils(this.overlayCtx);
    }

    const filesetResolver = await FilesetResolver.forVisionTasks(MEDIAPIPE_WASM_ROOT);
    try {
      this.faceLandmarker = await FaceLandmarker.createFromOptions(filesetResolver, {
        baseOptions: {
          modelAssetPath: MEDIAPIPE_FACE_MODEL_URL,
          delegate: "GPU",
        },
        runningMode: "VIDEO",
        numFaces: 4,
        outputFaceBlendshapes: true,
        outputFacialTransformationMatrices: true,
      });
    } catch (_) {
      // Fallback to CPU delegate if WebGL GPU delegate is unavailable
      this.faceLandmarker = await FaceLandmarker.createFromOptions(filesetResolver, {
        baseOptions: {
          modelAssetPath: MEDIAPIPE_FACE_MODEL_URL,
          delegate: "CPU",
        },
        runningMode: "VIDEO",
        numFaces: 4,
        outputFaceBlendshapes: true,
        outputFacialTransformationMatrices: true,
      });
    }
    return this.faceLandmarker;
  }

  async attachHarkVoiceDetector(stream) {
    if (!stream || !stream.getAudioTracks || stream.getAudioTracks().length === 0) {
      this.audioSpeaking = true;
      this.audioLevel = 0.5;
      return;
    }
    try {
      let harkMod = null;
      try {
        harkMod = await import("hark");
      } catch (_) {
        harkMod = await import(HARK_ESM_URL);
      }
      const harkFn = harkMod.default || harkMod;
      if (typeof harkFn === "function") {
        this.harkEvents = harkFn(stream, { interval: 55, threshold: -56, play: false });
        this.harkEvents.on("speaking", () => {
          this.audioSpeaking = true;
        });
        this.harkEvents.on("stopped_speaking", () => {
          this.audioSpeaking = false;
        });
        this.harkEvents.on("volume_change", (db) => {
          this.audioDb = Number(db) || -100;
          this.audioLevel = Math.max(0, Math.min(1, (this.audioDb + 75) / 55));
        });
      }
    } catch (_) {
      // Graceful fallback if hark CDN is blocked: treat visual lip velocity as authoritative
      this.audioSpeaking = true;
      this.audioLevel = 0.6;
    }
  }

  async startWebcam() {
    this.stop();
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
      this.onStatusChange("Webcam API unavailable in this browser — launching 2-Speaker Simulator.");
      return this.startSimulatedSpeakers();
    }

    await this.ensureMediaPipeLoaded();

    this.onStatusChange("Requesting webcam & microphone permissions...");
    let stream = null;
    try {
      stream = await navigator.mediaDevices.getUserMedia({
        video: { width: { ideal: 640 }, height: { ideal: 480 }, facingMode: "user" },
        audio: true,
      });
    } catch (_) {
      // Retry video-only if user declined microphone permission
      stream = await navigator.mediaDevices.getUserMedia({
        video: { width: { ideal: 640 }, height: { ideal: 480 }, facingMode: "user" },
        audio: false,
      });
    }

    this.mediaStream = stream;
    await this.attachHarkVoiceDetector(stream);

    if (this.videoEl) {
      this.videoEl.srcObject = stream;
      this.videoEl.muted = true;
      await this.videoEl.play();
    }

    this.speakerTracker.reset();
    this.running = true;
    this.simulatedMode = false;
    this.frozen = false;
    this.onStatusChange("Live Webcam + MediaPipe 478-Landmark & Hark Active-Speaker tracking active.");
    this.loopWebcam();
  }

  startSimulatedSpeakers() {
    this.stop();
    this.speakerTracker.reset();
    this.running = true;
    this.simulatedMode = true;
    this.frozen = false;
    this.simStartMs = performance.now();
    this.onStatusChange("Simulated 2-Speaker Demo active — Speaker #1 and Speaker #2 alternate talking every 3.5s.");
    this.loopSimulated();
  }

  toggleFreeze() {
    this.frozen = !this.frozen;
    return this.frozen;
  }

  stop() {
    this.running = false;
    this.simulatedMode = false;
    if (this.rafId) {
      cancelAnimationFrame(this.rafId);
      this.rafId = null;
    }
    if (this.harkEvents && typeof this.harkEvents.stop === "function") {
      this.harkEvents.stop();
      this.harkEvents = null;
    }
    if (this.mediaStream) {
      for (const track of this.mediaStream.getTracks()) {
        track.stop();
      }
      this.mediaStream = null;
    }
    if (this.videoEl) {
      this.videoEl.srcObject = null;
    }
  }

  loopWebcam() {
    if (!this.running || this.simulatedMode) return;
    if (this.videoEl && this.videoEl.readyState >= 2 && this.faceLandmarker) {
      const nowMs = performance.now();
      if (this.videoEl.currentTime !== this.lastVideoTime) {
        this.lastVideoTime = this.videoEl.currentTime;
        const detections = this.faceLandmarker.detectForVideo(this.videoEl, nowMs);
        const rawLandmarks = detections.faceLandmarks || [];
        const rawBlendshapes = detections.faceBlendshapes || [];

        // Fuse MediaPipe's `tongueOut` blendshape with live mouth-ROI visual tongue protrusion detection
        const enrichedBlendshapes = rawLandmarks.map((lm, idx) => {
          const bsEntry = rawBlendshapes[idx];
          const categories = Array.isArray(bsEntry?.categories)
            ? bsEntry.categories.map((c) => ({ ...c }))
            : [];
          const visualTongue = this.estimateVisualTongueProtrusion(lm, categories);
          const existingIdx = categories.findIndex((c) => c.categoryName === "tongueOut");
          if (existingIdx >= 0) {
            categories[existingIdx].score = Math.max(Number(categories[existingIdx].score) || 0, visualTongue);
          } else {
            categories.push({ categoryName: "tongueOut", score: visualTongue });
          }
          return { categories };
        });

        // Capture one 96x72 frame buffer for photometric hair, beard, and ear silhouette extraction across all detected faces
        let frameData = null;
        if (this.videoEl && this.appearanceProbeCtx && rawLandmarks.length > 0) {
          try {
            this.appearanceProbeCtx.drawImage(this.videoEl, 0, 0, 96, 72);
            frameData = this.appearanceProbeCtx.getImageData(0, 0, 96, 72).data;
          } catch (_) {
            frameData = null;
          }
        }
        const visualAppearances = rawLandmarks.map((lm) => this.estimateVisualAppearance(lm, frameData));
        const vw = this.videoEl.videoWidth || 640;
        const vh = this.videoEl.videoHeight || 480;
        const videoAspect = vw / Math.max(1, vh);

        const result = this.speakerTracker.update({
          faceLandmarks: rawLandmarks,
          faceBlendshapes: enrichedBlendshapes,
          facialTransformationMatrices: detections.facialTransformationMatrices || [],
          visualAppearances,
          videoAspect,
          mirrorX: true,
          audioSpeaking: this.audioSpeaking,
          audioLevel: this.audioLevel,
          timestampMs: nowMs,
        });
        this.drawOverlay(rawLandmarks, result, false);
        if (!this.frozen) {
          this.onFrameResult({
            ...result,
            audioSpeaking: this.audioSpeaking,
            audioLevel: this.audioLevel,
            simulated: false,
          });
        }
      }
    }
    this.rafId = requestAnimationFrame(() => this.loopWebcam());
  }

  loopSimulated() {
    if (!this.running || !this.simulatedMode) return;
    const nowMs = performance.now();
    const tSec = (nowMs - this.simStartMs) / 1000;
    // Speaker #1 talks for 0..3.5s, Speaker #2 talks for 3.5..7.0s
    const cycle = tSec % 7.0;
    const spk1Talking = cycle < 3.5;
    const talkWave = Math.abs(Math.sin(tSec * 11.5)) * (0.45 + 0.35 * Math.sin(tSec * 5.2));

    const mouth1 = spk1Talking ? talkWave : 0.02;
    const mouth2 = !spk1Talking ? talkWave : 0.02;

    const lm1 = buildSynthetic478Landmarks({
      centerX: 0.28,
      centerY: 0.52,
      width: 0.22,
      height: 0.30,
      templeRatio: 0.80,
      jawRatio: 0.68,
      chinRatio: 0.42,
      noseWidthRatio: 0.24,
      lipFullRatio: 0.28,
      mouthOpen: mouth1,
      eyeTiltDeg: 6.0,
      earSizeRatio: 0.30,
      earFlareRatio: 0.08,
      headRollDeg: spk1Talking ? Math.sin(tSec * 1.9) * 11.5 : 3.0,
      headYawDeg: spk1Talking ? Math.cos(tSec * 1.4) * 13.0 : -4.0,
      headPitchDeg: spk1Talking ? Math.sin(tSec * 2.5) * 7.5 : 0.0,
    });
    const lm2 = buildSynthetic478Landmarks({
      centerX: 0.72,
      centerY: 0.52,
      width: 0.24,
      height: 0.28,
      templeRatio: 0.95,
      jawRatio: 0.89,
      chinRatio: 0.60,
      noseWidthRatio: 0.29,
      lipFullRatio: 0.23,
      mouthOpen: mouth2,
      eyeTiltDeg: -3.0,
      earSizeRatio: 0.35,
      earFlareRatio: 0.12,
      headRollDeg: !spk1Talking ? Math.sin(tSec * 1.7) * -10.5 : -2.5,
      headYawDeg: !spk1Talking ? Math.sin(tSec * 1.3) * 14.0 : 5.0,
      headPitchDeg: !spk1Talking ? Math.cos(tSec * 2.1) * 6.5 : 0.0,
    });
    const simVisualAppearances = [
      {
        ear_size: 0.96,
        ear_protrusion: 0.46,
        hair_style: "parted_waves",
        hair_length: 0.82,
        beard_style: "none",
        beard_length: 0.3,
        mustache_curl: 0.2,
      },
      {
        ear_size: 1.18,
        ear_protrusion: 0.68,
        hair_style: "curly_crown",
        hair_length: 0.95,
        beard_style: "full_beard",
        beard_length: 0.72,
        mustache_curl: 0.45,
      },
    ];

    const spk1Tongue = spk1Talking ? Math.max(0, Math.sin(tSec * 2.2) * 0.78) : 0;
    const bs1 = {
      categories: [
        { categoryName: "jawOpen", score: Math.max(mouth1, spk1Tongue * 0.55) },
        { categoryName: "tongueOut", score: spk1Tongue },
        { categoryName: "mouthFunnel", score: mouth1 * 0.55 },
        { categoryName: "mouthSmileLeft", score: 0.72 },
        { categoryName: "mouthSmileRight", score: 0.72 },
        { categoryName: "browInnerUp", score: spk1Talking ? 0.35 : 0.1 },
        { categoryName: "browOuterUpLeft", score: 0.42 },
        { categoryName: "browOuterUpRight", score: 0.42 },
        { categoryName: "cheekPuff", score: 0.35 },
        { categoryName: "eyeLookOutRight", score: Math.max(0, Math.sin(tSec * 1.8) * 0.4) },
        { categoryName: "eyeLookInLeft", score: Math.max(0, Math.sin(tSec * 1.8) * 0.4) },
      ],
    };
    const bs2 = {
      categories: [
        { categoryName: "jawOpen", score: mouth2 },
        { categoryName: "mouthFunnel", score: mouth2 * 0.65 },
        { categoryName: "mouthSmileLeft", score: 0.15 },
        { categoryName: "mouthSmileRight", score: 0.15 },
        { categoryName: "browDownLeft", score: !spk1Talking ? 0.52 : 0.2 },
        { categoryName: "browDownRight", score: !spk1Talking ? 0.52 : 0.2 },
        { categoryName: "eyeWideLeft", score: !spk1Talking ? 0.35 : 0.05 },
        { categoryName: "eyeWideRight", score: !spk1Talking ? 0.35 : 0.05 },
        { categoryName: "eyeLookOutLeft", score: Math.max(0, -Math.sin(tSec * 1.5) * 0.45) },
        { categoryName: "eyeLookInRight", score: Math.max(0, -Math.sin(tSec * 1.5) * 0.45) },
      ],
    };

    this.audioSpeaking = talkWave > 0.12;
    this.audioLevel = Math.min(1, talkWave * 1.25);

    const result = this.speakerTracker.update({
      faceLandmarks: [lm1, lm2],
      faceBlendshapes: [bs1, bs2],
      visualAppearances: simVisualAppearances,
      audioSpeaking: this.audioSpeaking,
      audioLevel: this.audioLevel,
      timestampMs: nowMs,
    });

    this.drawOverlay([lm1, lm2], result, true);
    if (!this.frozen) {
      this.onFrameResult({
        ...result,
        audioSpeaking: this.audioSpeaking,
        audioLevel: this.audioLevel,
        simulated: true,
      });
    }

    this.rafId = requestAnimationFrame(() => this.loopSimulated());
  }

  drawOverlay(faceLandmarksList, trackerResult, isSimulated = false) {
    if (!this.overlayCtx || !this.overlayCanvasEl) return;
    const ctx = this.overlayCtx;
    const w = this.overlayCanvasEl.width;
    const h = this.overlayCanvasEl.height;
    ctx.clearRect(0, 0, w, h);

    if (isSimulated) {
      ctx.fillStyle = "#0f172a";
      ctx.fillRect(0, 0, w, h);
    }

    const FL = this.FaceLandmarkerClass;
    for (let i = 0; i < faceLandmarksList.length; i++) {
      const rawLm = faceLandmarksList[i];
      // Mirror X coordinates when drawing over the horizontally mirrored live `#webcamVideo` (`transform: scaleX(-1)`)
      const lm =
        !isSimulated && Array.isArray(rawLm)
          ? rawLm.map((p) => ({ ...p, x: 1.0 - p.x }))
          : rawLm;
      const fInfo = trackerResult.faces[i];
      const isActive = i === trackerResult.activeSpeakerIndex;

      // Use MediaPipe's built-in DrawingUtils when loaded, otherwise render key anatomical contours
      if (this.drawingUtils && FL && !isSimulated) {
        this.drawingUtils.drawConnectors(lm, FL.FACE_LANDMARKS_TESSELATION, {
          color: isActive ? "rgba(45, 212, 191, 0.28)" : "rgba(148, 163, 184, 0.16)",
          lineWidth: 0.7,
        });
        this.drawingUtils.drawConnectors(lm, FL.FACE_LANDMARKS_LIPS, {
          color: isActive ? "#f43f5e" : "#94a3b8",
          lineWidth: 2.0,
        });
        this.drawingUtils.drawConnectors(lm, FL.FACE_LANDMARKS_LEFT_EYE, {
          color: "#38bdf8",
          lineWidth: 1.4,
        });
        this.drawingUtils.drawConnectors(lm, FL.FACE_LANDMARKS_RIGHT_EYE, {
          color: "#38bdf8",
          lineWidth: 1.4,
        });
        this.drawingUtils.drawConnectors(lm, FL.FACE_LANDMARKS_FACE_OVAL, {
          color: isActive ? "#2dd4bf" : "#64748b",
          lineWidth: isActive ? 2.2 : 1.2,
        });
      } else if (lm && lm.length >= 468) {
        // Synthetic / fallback contour rendering
        const cx = lm[1].x * w;
        const cy = lm[1].y * h;
        const rx = Math.abs(lm[454].x - lm[234].x) * w * 0.5;
        const ry = Math.abs(lm[152].y - lm[10].y) * h * 0.5;
        ctx.strokeStyle = isActive ? "#2dd4bf" : "#475569";
        ctx.lineWidth = isActive ? 2.5 : 1.5;
        ctx.beginPath();
        ctx.ellipse(cx, (lm[10].y + lm[152].y) * 0.5 * h, rx, ry, 0, 0, Math.PI * 2);
        ctx.stroke();

        // Eyes
        ctx.fillStyle = "#38bdf8";
        for (const [aIdx, bIdx] of [[33, 133], [362, 263]]) {
          const ex = ((lm[aIdx].x + lm[bIdx].x) * 0.5) * w;
          const ey = ((lm[aIdx].y + lm[bIdx].y) * 0.5) * h;
          ctx.beginPath();
          ctx.arc(ex, ey, 5, 0, Math.PI * 2);
          ctx.fill();
        }
        // Animated mouth aperture
        const mx = ((lm[61].x + lm[291].x) * 0.5) * w;
        const my = ((lm[13].y + lm[14].y) * 0.5) * h;
        const mw = Math.abs(lm[291].x - lm[61].x) * w * 0.5;
        const mh = Math.max(2, Math.abs(lm[14].y - lm[13].y) * h * 1.4);
        ctx.strokeStyle = isActive ? "#f43f5e" : "#94a3b8";
        ctx.lineWidth = 2.5;
        ctx.beginPath();
        ctx.ellipse(mx, my, mw, mh, 0, 0, Math.PI * 2);
        ctx.stroke();
      }

      if (fInfo && fInfo.bbox) {
        const minX = isSimulated ? fInfo.bbox.minX : 1.0 - fInfo.bbox.maxX;
        const maxX = isSimulated ? fInfo.bbox.maxX : 1.0 - fInfo.bbox.minX;
        const bx = minX * w;
        const by = fInfo.bbox.minY * h;
        const bw = (maxX - minX) * w;
        const bh = (fInfo.bbox.maxY - fInfo.bbox.minY) * h;

        ctx.strokeStyle = isActive ? "#10b981" : "#64748b";
        ctx.lineWidth = isActive ? 2.4 : 1.2;
        ctx.strokeRect(bx - 4, by - 4, bw + 8, bh + 8);

        const tonguePct = Math.round((fInfo.expression?.tongue_protrusion || 0) * 100);
        const tongueSuffix = tonguePct >= 15 ? ` · 👅 ${tonguePct}%` : "";
        const anat = fInfo.anatomy || {};
        ctx.fillStyle = isActive ? "rgba(16, 185, 129, 0.92)" : "rgba(30, 41, 59, 0.85)";
        const tagText = isActive
          ? `🗣️ Speaker #${i + 1} (${anat.face_shape}, ${fInfo.expression.detected_preset}${tongueSuffix})`
          : `Face #${i + 1} (${anat.face_shape}${tongueSuffix})`;
        ctx.font = "bold 11px system-ui, sans-serif";
        const tw = ctx.measureText(tagText).width + 10;
        const labelX = Math.max(4, Math.min(w - tw - 4, bx - 4));
        ctx.fillRect(labelX, Math.max(2, by - 22), tw, 18);
        ctx.fillStyle = "#ffffff";
        ctx.fillText(tagText, labelX + 5, Math.max(15, by - 9));

        if (isActive) {
          const hRoll = Number(fInfo.expression?.head_roll ?? 0).toFixed(0);
          const hYaw = Number(fInfo.expression?.head_yaw ?? 0).toFixed(0);
          const subTag = `Hair: ${anat.hair_style || "short_crop"} (${Number(anat.hair_length ?? 0.55).toFixed(2)}) · Tilt: ${hRoll}°/${hYaw}° · Beard: ${anat.beard_style || "none"}`;
          ctx.font = "10px system-ui, sans-serif";
          const stw = ctx.measureText(subTag).width + 10;
          const subX = Math.max(4, Math.min(w - stw - 4, bx - 4));
          const subY = Math.min(h - 18, by + bh + 6);
          ctx.fillStyle = "rgba(15, 23, 42, 0.88)";
          ctx.fillRect(subX, subY, stw, 16);
          ctx.fillStyle = "#a7f3d0";
          ctx.fillText(subTag, subX + 5, subY + 11.5);
        }
      }
    }
  }
}

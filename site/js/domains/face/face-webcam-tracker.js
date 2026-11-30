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
  eyeTiltDeg = 4.0,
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
  pts[152] = { x: centerX, y: centerY + height * 0.5 + mouthOpen * 0.03, z: -0.01 }; // Menton
  pts[234] = { x: centerX - width * 0.5, y: centerY, z: 0.0 }; // Left zygoma
  pts[454] = { x: centerX + width * 0.5, y: centerY, z: 0.0 }; // Right zygoma
  pts[54] = { x: centerX - width * 0.5 * templeRatio, y: centerY - height * 0.26, z: 0.0 };
  pts[284] = { x: centerX + width * 0.5 * templeRatio, y: centerY - height * 0.26, z: 0.0 };
  pts[172] = { x: centerX - width * 0.5 * jawRatio, y: centerY + height * 0.28, z: 0.0 };
  pts[397] = { x: centerX + width * 0.5 * jawRatio, y: centerY + height * 0.28, z: 0.0 };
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

  // Mouth & vermilion landmarks
  const mw = width * 0.42;
  const lipH = mw * lipFullRatio;
  const my = centerY + height * 0.24;
  pts[61] = { x: centerX - mw * 0.5, y: my, z: -0.02 };
  pts[291] = { x: centerX + mw * 0.5, y: my, z: -0.02 };
  pts[13] = { x: centerX, y: my - mouthOpen * 0.018, z: -0.03 };
  pts[14] = { x: centerX, y: my + mouthOpen * 0.028, z: -0.03 };
  pts[0] = { x: centerX, y: pts[13].y - lipH * 0.48, z: -0.032 };
  pts[17] = { x: centerX, y: pts[14].y + lipH * 0.52, z: -0.032 };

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

        const result = this.speakerTracker.update({
          faceLandmarks: rawLandmarks,
          faceBlendshapes: enrichedBlendshapes,
          facialTransformationMatrices: detections.facialTransformationMatrices || [],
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
    });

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
        ctx.fillStyle = isActive ? "rgba(16, 185, 129, 0.92)" : "rgba(30, 41, 59, 0.85)";
        const tagText = isActive
          ? `🗣️ Speaker #${i + 1} (${fInfo.anatomy.face_shape}, ${fInfo.expression.detected_preset}${tongueSuffix})`
          : `Face #${i + 1} (${fInfo.anatomy.face_shape}${tongueSuffix})`;
        ctx.font = "bold 11px system-ui, sans-serif";
        const tw = ctx.measureText(tagText).width + 10;
        const labelX = Math.max(4, Math.min(w - tw - 4, bx - 4));
        ctx.fillRect(labelX, Math.max(2, by - 22), tw, 18);
        ctx.fillStyle = "#ffffff";
        ctx.fillText(tagText, labelX + 5, Math.max(15, by - 9));
      }
    }
  }
}

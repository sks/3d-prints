/**
 * Planetary Kinetic Two-Word Sign Domain Model & Service (Pure Domain Logic).
 *
 * Encapsulates word-pair option normalization, export target validation,
 * and the 5.2-second hold-and-ease-in-out planetary sweep waveform.
 */

import {
  buildKineticAssemblyRig,
  buildKineticSlots,
  computeKineticTransforms,
  generateKineticExportMesh,
} from "../../kinetic-builder.js";
import { buildKineticFilename, generateCustomKineticScadSource } from "../../scad-generator.js";

export {
  buildKineticAssemblyRig,
  buildKineticSlots,
  computeKineticTransforms,
  generateKineticExportMesh,
  buildKineticFilename,
  generateCustomKineticScadSource,
};

export const KINETIC_EXPORT_PARTS = [
  "assembly",
  "base_frame",
  "gear_left",
  "gear_right",
  "sun_gear",
  "planet_1to1",
  "planet_3to2",
  "letter_1",
  "letter_2",
  "letter_3",
  "letter_4",
];

export const KINETIC_CYCLE_SECONDS = 5.2;

export function clampKineticAngle(deg) {
  return Math.max(0, Math.min(180, Number(deg) || 0));
}

export function normalizeKineticOptions(raw = {}) {
  return {
    word1: String(raw.word1 ?? "OPEN").trim() || "OPEN",
    word2: String(raw.word2 ?? "CLOSED").trim() || "CLOSED",
    exportPart: raw.exportPart || "letters_plate",
    letterSize: Number(raw.letterSize ?? 45),
    letterThickness: Number(raw.letterThickness ?? 6.6),
    turnAngle: clampKineticAngle(raw.turnAngle ?? 0),
  };
}

function easeInOutQuad(u) {
  return u < 0.5 ? 2 * u * u : 1 - Math.pow(-2 * u + 2, 2) / 2;
}

/**
 * Evaluate the 5.2-second planetary kinetic animation cycle:
 * - 0.0s .. 0.7s: hold at 0° (Word 1)
 * - 0.7s .. 2.6s: smooth ease-in-out sweep 0° -> 180°
 * - 2.6s .. 3.3s: hold at 180° (Word 2)
 * - 3.3s .. 5.2s: smooth ease-in-out sweep 180° -> 0°
 */
export function evaluateKineticSweepCycle(clockSeconds) {
  const t = ((Number(clockSeconds) % KINETIC_CYCLE_SECONDS) + KINETIC_CYCLE_SECONDS) % KINETIC_CYCLE_SECONDS;
  if (t < 0.7) {
    return 0;
  }
  if (t < 2.6) {
    const u = (t - 0.7) / 1.9;
    return 180 * easeInOutQuad(u);
  }
  if (t < 3.3) {
    return 180;
  }
  const u = (t - 3.3) / 1.9;
  return 180 * (1 - easeInOutQuad(u));
}

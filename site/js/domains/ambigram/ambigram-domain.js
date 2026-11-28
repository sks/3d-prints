/**
 * Ambigram Studio Domain Model & Service (Pure Domain Logic).
 *
 * Normalizes custom ambigram parameters, computes optical reading camera
 * presets for each 3D ambigram mode, and coordinates mesh + .scad generation.
 */

import { buildCalligraphicSegmentsMm, generateCalligraphicCandidates } from "../../glyphs.js";
import { generateAmbigramMesh } from "../../mesh-builder.js";
import { buildSafeFilename, generateCustomScadSource } from "../../scad-generator.js";

export {
  buildCalligraphicSegmentsMm,
  generateCalligraphicCandidates,
  generateAmbigramMesh,
  generateCustomScadSource,
  buildSafeFilename,
};

export const AMBIGRAM_MODES = [
  "calligraphic_180",
  "dual_view_3d",
  "rotational_180",
  "lenticular_180",
];

export const CORE_PATTERNS = [
  "honeycomb",
  "isogrid",
  "ortho_rib",
  "diamond_truss",
  "radial_web",
  "solid",
];

export function isCalligraphicAmbigramMode(mode) {
  return mode === "calligraphic_180";
}

export function normalizeAmbigramOptions(raw = {}, selectedCandidate = null) {
  const mode = AMBIGRAM_MODES.includes(raw.ambigramMode) ? raw.ambigramMode : "calligraphic_180";
  const corePattern = CORE_PATTERNS.includes(raw.corePattern) ? raw.corePattern : "isogrid";
  const isCal = isCalligraphicAmbigramMode(mode);
  return {
    text1: String(raw.text1 ?? "").trim() || "AMBIGRAM",
    text2: String(raw.text2 ?? "").trim(),
    ambigramMode: mode,
    corePattern,
    calligraphicStyle: raw.calligraphicStyle || "gothic",
    calligraphicForm: raw.calligraphicForm || "plaque",
    calligraphicRelief: Number(raw.calligraphicRelief ?? 2.8),
    fontFamily: raw.fontFamily || "Arial",
    letterHeight: Number(raw.letterHeight ?? 22),
    letterWidth: Number(raw.letterWidth ?? 16),
    letterSpacing: Number(raw.letterSpacing ?? 2.4),
    baseHeight: Number(raw.baseHeight ?? 3.6),
    baseMargin: Number(raw.baseMargin ?? 4.0),
    baseCornerRadius: Number(raw.baseCornerRadius ?? 4.0),
    baseChamfer: Number(raw.baseChamfer ?? 1.0),
    ridgePitch: Number(raw.ridgePitch ?? 2.2),
    plan1: isCal && selectedCandidate ? selectedCandidate.plan1 : [],
    plan2: isCal && selectedCandidate ? selectedCandidate.plan2 : [],
  };
}

export function opticalPresetsForCustomMode(opts) {
  if (opts.ambigramMode === "calligraphic_180") {
    if (opts.calligraphicForm === "upright_framed") {
      return [
        { label: "Read Upright (0°)", azimuth_deg: 0, elevation_deg: 6, orthographic: true },
        { label: "Back View (180°)", azimuth_deg: 180, elevation_deg: 6, orthographic: true },
      ];
    }
    return [
      { label: "Read Upright (0°)", azimuth_deg: 0, elevation_deg: 88, orthographic: true },
      { label: "Spin 180°", azimuth_deg: 180, elevation_deg: 88, orthographic: true },
    ];
  }
  if (opts.ambigramMode === "dual_view_3d") {
    return [
      { label: `Read "${opts.text1}" (-45°)`, azimuth_deg: -45, elevation_deg: 8, orthographic: true },
      {
        label: `Read "${opts.text2 || opts.text1}" (+45°)`,
        azimuth_deg: 45,
        elevation_deg: 8,
        orthographic: true,
      },
    ];
  }
  return [
    { label: `Desk View "${opts.text1}" (0°)`, azimuth_deg: 0, elevation_deg: 45, orthographic: false },
    {
      label: `Spin 180° "${opts.text2 || opts.text1}"`,
      azimuth_deg: 180,
      elevation_deg: 45,
      orthographic: false,
    },
  ];
}

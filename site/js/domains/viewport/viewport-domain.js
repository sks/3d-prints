/**
 * 3D CAD Viewport Domain Model (Pure Domain Logic).
 *
 * Defines Bambu Lab filament material presets, Z-section clipping math,
 * and spherical/orthographic camera preset calculations without WebGL or DOM coupling.
 */

export const MATERIALS = {
  gold: { color: 0xd4af37, metalness: 0.58, roughness: 0.27, name: "Gold Silk PLA" },
  silver: { color: 0xdce2ea, metalness: 0.62, roughness: 0.25, name: "Silver Silk PLA" },
  teal: { color: 0x2dd4bf, metalness: 0.14, roughness: 0.42, name: "Engineering Teal PLA" },
  charcoal: { color: 0x475569, metalness: 0.08, roughness: 0.62, name: "Bambu Matte Charcoal" },
  terracotta: { color: 0xe07a5f, metalness: 0.1, roughness: 0.52, name: "Terracotta Matte PLA" },
};

export function resolveMaterialKey(matKey) {
  return MATERIALS[matKey] ? matKey : "teal";
}

export function resolveMaterialPreset(matKey) {
  return MATERIALS[resolveMaterialKey(matKey)];
}

export function computeClippingCutY(sectionPercent, modelHeightY) {
  const pct = Math.max(0, Math.min(100, Number(sectionPercent) || 100));
  return (pct / 100) * Math.max(Number(modelHeightY) || 1, 1) + 0.05;
}

export function computeCameraPose(preset, { sizeY = 80, maxDim = 100 } = {}) {
  const target = [0, Math.max(sizeY * 0.42, 6), 0];
  const dist = Math.max(maxDim * 1.95, 55);

  let offset = [dist * 0.72, dist * 0.56, dist * 0.72];
  let orthographic = null;

  if (preset === "front") {
    offset = [0, dist * 0.14, dist * 1.2];
  } else if (preset === "back") {
    offset = [0, dist * 0.14, -dist * 1.2];
  } else if (preset === "right") {
    offset = [dist * 1.2, dist * 0.14, 0];
  } else if (preset === "left") {
    offset = [-dist * 1.2, dist * 0.14, 0];
  } else if (preset === "top") {
    offset = [0, dist * 1.35, 0.01];
  } else if (preset === "bottom") {
    offset = [0, -dist * 1.35, 0.01];
  } else if (typeof preset === "object" && preset !== null) {
    // OpenSCAD azimuth: 0 = front (+Z in Three), +45 = front-right (+X, +Z), 180 = back (-Z)
    const az = ((preset.azimuth_deg ?? 0) * Math.PI) / 180;
    const el = ((preset.elevation_deg ?? 35) * Math.PI) / 180;
    const horiz = dist * 1.22 * Math.cos(el);
    offset = [horiz * Math.sin(az), dist * 1.22 * Math.sin(el), horiz * Math.cos(az)];
    if (typeof preset.orthographic === "boolean") {
      orthographic = preset.orthographic;
    }
  }

  return {
    target,
    offset,
    position: [target[0] + offset[0], target[1] + offset[1], target[2] + offset[2]],
    orthographic,
  };
}

/**
 * Core Analytics Transport & Normalization Layer (Google Tag Manager / GA4 dataLayer).
 *
 * Keeps `window.dataLayer` interaction isolated from domain and UI logic.
 * Safe in both browser and headless Node.js test environments.
 */

export const ANALYTICS_EVENTS = Object.freeze({
  VIRTUAL_PAGE_VIEW: "virtual_page_view",
  MODEL_VIEW: "model_view",
  GUIDE_VIEW: "guide_view",
  FILE_DOWNLOAD: "file_download",
  MODEL_DOWNLOAD: "model_download",
  CODE_COPY: "code_copy",
  SHARE_CLICK: "share_click",
  PRINT_GUIDE: "print_guide",
  SEARCH_ZERO_RESULTS: "search_zero_results",
  FILTER_RESET_AFTER_FRICTION: "filter_reset_after_friction",
  MESH_LOAD_COMPLETE: "mesh_load_complete",
  MESH_LOAD_SLOW: "mesh_load_slow",
  MESH_LOAD_ERROR: "mesh_load_error",
  MESH_LOAD_ABANDONED: "mesh_load_abandoned",
  GENERATOR_PREVIEW: "generator_preview",
  GENERATOR_FRICTION: "generator_friction",
  GUIDE_UTILITY_FN_LOOKUP: "guide_utility_fn_lookup",
  GLOSSARY_TERM_LOOKUP: "glossary_term_lookup",
  SCROLL_DEPTH: "scroll_depth",
});

const TRACKABLE_EXTENSIONS = new Set([
  "stl",
  "3mf",
  "zip",
  "scad",
  "md",
  "svg",
  "step",
  "stp",
  "obj",
  "json",
  "pdf",
]);

export function inferFileExtension(urlOrFilename) {
  if (!urlOrFilename) return "";
  const raw = String(urlOrFilename).split("#")[0].split("?")[0].trim();
  const base = raw.split("/").pop() || "";
  if (base.toLowerCase().endsWith("_all_3mf.zip")) {
    return "3mf_zip";
  }
  const dotIdx = base.lastIndexOf(".");
  if (dotIdx <= 0 || dotIdx === base.length - 1) return "";
  return base.slice(dotIdx + 1).toLowerCase();
}

export function extractFilename(urlOrFilename) {
  if (!urlOrFilename) return "";
  const raw = String(urlOrFilename).split("#")[0].split("?")[0].trim();
  return raw.split("/").pop() || raw;
}

export function isTrackableDownloadUrl(urlOrFilename) {
  const ext = inferFileExtension(urlOrFilename);
  if (ext === "3mf_zip") return true;
  return TRACKABLE_EXTENSIONS.has(ext);
}

export function sanitizeAnalyticsParams(params = {}) {
  const clean = {};
  if (!params || typeof params !== "object") return clean;

  for (const [key, value] of Object.entries(params)) {
    if (value === undefined || value === null || value === "") continue;
    if (Array.isArray(value)) {
      if (value.length > 0) {
        clean[key] = value.map((v) => String(v)).join(",");
      }
    } else if (typeof value === "boolean" || typeof value === "number") {
      if (Number.isFinite(value) || typeof value === "boolean") {
        clean[key] = value;
      }
    } else if (typeof value === "string") {
      clean[key] = value.length > 300 ? value.slice(0, 300) : value;
    }
  }
  return clean;
}

export function resolvePageContext(targetWindow = undefined, targetDocument = undefined) {
  const win = targetWindow ?? (typeof window !== "undefined" ? window : null);
  const doc = targetDocument ?? (typeof document !== "undefined" ? document : null);
  const loc = win?.location || {};
  const pageKind =
    doc?.documentElement?.getAttribute?.("data-page-kind") ||
    doc?.body?.getAttribute?.("data-page-kind") ||
    "studio-catalog";

  return {
    page_kind: pageKind,
    page_path: loc.pathname || "/",
    page_hash: loc.hash || "",
  };
}

export function pushAnalyticsEvent(eventName, params = {}, { targetWindow, targetDocument } = {}) {
  if (!eventName) return null;
  const win = targetWindow ?? (typeof window !== "undefined" ? window : null);
  const context = resolvePageContext(win, targetDocument);
  const payload = {
    event: String(eventName),
    ...sanitizeAnalyticsParams({
      ...context,
      ...params,
    }),
  };

  if (win) {
    if (!Array.isArray(win.dataLayer)) {
      win.dataLayer = [];
    }
    win.dataLayer.push(payload);
  }
  return payload;
}

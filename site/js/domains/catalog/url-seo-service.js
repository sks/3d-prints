/**
 * URL Hash Routing & SEO Metadata Domain Service.
 *
 * Synchronizes active model/variant/tab selection with `#model=...&variant=...&tab=...`
 * deep links and updates document title, OpenGraph, and Twitter Card metadata.
 */

export const VALID_TABS = ["viewer", "gallery", "source"];

export function isValidTab(tabId) {
  return VALID_TABS.includes(tabId);
}

export function parseInitialHash(hashStr = typeof window !== "undefined" ? window.location.hash : "") {
  const raw = String(hashStr || "").replace(/^#/, "");
  const params = new URLSearchParams(raw);
  return {
    model: params.get("model"),
    variant: params.get("variant"),
    tab: params.get("tab"),
  };
}

export function buildRouteHash({ modelId, variantId, tabId }) {
  if (!modelId || !variantId) return "";
  const params = new URLSearchParams({
    model: modelId,
    variant: variantId,
    tab: isValidTab(tabId) ? tabId : "viewer",
  });
  return `#${params.toString()}`;
}

export function syncUrlHash({ activeModel, activeVariant, activeTab }) {
  if (!activeModel || !activeVariant || typeof history === "undefined") return;
  const hash = buildRouteHash({
    modelId: activeModel.id,
    variantId: activeVariant.id,
    tabId: activeTab,
  });
  if (hash) {
    history.replaceState(null, "", hash);
  }
}

export function buildSeoMetadata(model, variant) {
  if (!model) return null;
  const varSuffix = variant && variant.id !== "default" ? ` (${variant.label})` : "";
  const fullTitle = `${model.title}${varSuffix} — Free Parametric OpenSCAD, .STL & .3MF | 3D Prints Studio`;
  const description =
    model.description ||
    `Download print-ready parametric OpenSCAD (.scad), watertight .STL, and multi-color .3MF files for ${model.title}, validated for Bambu Lab FDM 3D printers.`;
  return {
    title: fullTitle,
    description,
  };
}

export function updateDocumentSeo(model, variant, doc = typeof document !== "undefined" ? document : null) {
  const meta = buildSeoMetadata(model, variant);
  if (!meta || !doc) return;

  doc.title = meta.title;
  const setMeta = (id, attr, val) => {
    const el = doc.getElementById(id);
    if (el && val) el.setAttribute(attr, val);
  };
  setMeta("metaDescription", "content", meta.description);
  setMeta("ogTitle", "content", meta.title);
  setMeta("ogDescription", "content", meta.description);
  setMeta("twitterTitle", "content", meta.title);
  setMeta("twitterDescription", "content", meta.description);
}

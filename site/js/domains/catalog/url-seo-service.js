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

export function buildSeoMetadata(
  model,
  variant,
  siteUrl = "https://productionnotes.dev/3d-prints/"
) {
  if (!model) return null;
  const base = String(siteUrl || "https://productionnotes.dev/3d-prints/").replace(/\/?$/, "/");
  const varSuffix = variant && variant.id !== "default" ? ` (${variant.label})` : "";
  const fullTitle = `${model.title}${varSuffix} — Free Parametric OpenSCAD, .STL & .3MF | 3D Prints Studio`;
  const description =
    model.description ||
    `Download print-ready parametric OpenSCAD (.scad), watertight .STL, and multi-color .3MF files for ${model.title}, validated for Bambu Lab FDM 3D printers.`;
  const canonicalUrl = `${base}models/${model.id}.html`;
  const heroRel = variant?.hero_png || model.hero_png;
  const imageUrl = heroRel
    ? `${base}${heroRel}`
    : `${base}assets/png/golden_snitch/assembly/iso_front_right.png`;
  return {
    title: fullTitle,
    description,
    canonicalUrl,
    imageUrl,
  };
}

export function updateDocumentSeo(
  model,
  variant,
  doc = typeof document !== "undefined" ? document : null,
  siteUrl = "https://productionnotes.dev/3d-prints/"
) {
  const meta = buildSeoMetadata(model, variant, siteUrl);
  if (!meta || !doc) return;

  doc.title = meta.title;
  const setMeta = (id, attr, val) => {
    const el = doc.getElementById?.(id);
    if (el && val) el.setAttribute(attr, val);
  };
  setMeta("metaDescription", "content", meta.description);
  setMeta("canonicalLink", "href", meta.canonicalUrl);
  setMeta("ogTitle", "content", meta.title);
  setMeta("ogDescription", "content", meta.description);
  setMeta("ogUrl", "content", meta.canonicalUrl);
  setMeta("ogImage", "content", meta.imageUrl);
  setMeta("twitterTitle", "content", meta.title);
  setMeta("twitterDescription", "content", meta.description);
  setMeta("twitterImage", "content", meta.imageUrl);
}

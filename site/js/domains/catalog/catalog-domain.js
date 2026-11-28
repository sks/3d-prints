/**
 * Catalog & DFM Telemetry Domain Model (Pure Domain Logic).
 *
 * Encapsulates business rules for classifying 3D OpenSCAD models, filtering
 * and navigating the catalog, resolving model variants, building download
 * action descriptors, and computing Bambu Lab DFM printability telemetry.
 * Zero DOM or Three.js dependencies.
 */

import {
  boundedDamerauLevenshtein,
  fuzzySearchModels,
  getOrCreateModelSearchIndex,
  scoreModelFuzzyMatch,
} from "./fuzzy-search.js";

export {
  boundedDamerauLevenshtein,
  fuzzySearchModels,
  getOrCreateModelSearchIndex,
  scoreModelFuzzyMatch,
};

export const COLLECTION_DEFINITIONS = {
  featured: {
    id: "featured",
    label: "✦ Featured Generators & Boxes",
    matchPath: () => false,
  },
  decor: {
    id: "decor",
    label: "🛠 Engineering Room Decor (35)",
    matchPath: (sp) => sp.includes("engineering_room_decor/"),
  },
  gadgets: {
    id: "gadgets",
    label: "🖖 Star Trek Everyday Gadgets (50)",
    matchPath: (sp) => sp.includes("startrek_gadgets/"),
  },
  gta6: {
    id: "gta6",
    label: "🌴 GTA 6 & PS5 Game Room Gadgets (24)",
    matchPath: (sp) => sp.includes("gta6_equipment/"),
  },
  retro: {
    id: "retro",
    label: "🕹 90s & 2000s Retro & Tobikage Fidgets (16)",
    matchPath: (sp) => sp.includes("retro_90s_2000s_fidgets/"),
  },
};

export function getModelCategory(model) {
  const sp = String(model?.source_path || "").toLowerCase();
  for (const def of Object.values(COLLECTION_DEFINITIONS)) {
    if (def.id !== "featured" && def.matchPath(sp)) {
      return def.id;
    }
  }
  return "featured";
}

export function filterCatalogModels(models = [], { category = "all", query = "" } = {}) {
  const categoryFiltered =
    category && category !== "all"
      ? models.filter((m) => getModelCategory(m) === category)
      : models;
  return fuzzySearchModels(categoryFiltered, query);
}

export function warmCatalogSearchIndex(models = []) {
  for (const model of models) {
    getOrCreateModelSearchIndex(model);
  }
}

export function groupModelsByCategory(models = []) {
  const groups = {};
  for (const def of Object.values(COLLECTION_DEFINITIONS)) {
    groups[def.id] = { label: def.label, items: [] };
  }
  for (const model of models) {
    const cat = getModelCategory(model);
    (groups[cat] || groups.featured).items.push(model);
  }
  return Object.values(groups).filter((g) => g.items.length > 0);
}

export function findModelById(catalog, modelId) {
  const models = catalog?.models || [];
  if (!models.length) return null;
  if (!modelId) return models[0];
  return models.find((m) => m.id === modelId) || null;
}

export function resolveVariant(model, preferredVariantId = null) {
  const variants = model?.variants || [];
  if (!variants.length) return null;
  if (preferredVariantId) {
    const match = variants.find((v) => v.id === preferredVariantId);
    if (match) return match;
  }
  return variants[0];
}

export function findAdjacentModel(models = [], activeModelId = null, delta = 1) {
  if (!models.length) return null;
  const curIdx = models.findIndex((m) => m.id === activeModelId);
  const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + models.length) % models.length;
  return models[nextIdx];
}

export function formatModelUpdatedBadge(model) {
  if (!model?.updated_iso) return "";
  const dateStr = new Date(model.updated_iso).toLocaleDateString(undefined, {
    year: "numeric",
    month: "short",
    day: "numeric",
  });
  const sha = model.commit_sha ? ` · ${model.commit_sha}` : "";
  return `Updated ${dateStr}${sha}`;
}

export function buildVariantDownloadSpecs(model, variant) {
  if (!model || !variant) return [];
  const specs = [];

  if (model.page_url) {
    specs.push({
      kind: "page",
      className: "btn btn-ghost",
      href: model.page_url,
      download: false,
      title: "Open dedicated static model specification & download page",
      label: "Model Page ↗",
    });
  }

  if (variant.threemf_zip_url) {
    const zkb = variant.threemf_zip_size_kb ? ` (${variant.threemf_zip_size_kb} KB)` : "";
    specs.push({
      kind: "threemf_zip",
      className: "btn btn-primary",
      href: variant.threemf_zip_url,
      download: true,
      title: "Download all single-color .3MF files + README.md Bambu Studio import & assembly instructions in one ZIP",
      label: `📦 All .3MF + Guide (.ZIP)${zkb}`,
    });
  }

  if (variant.threemf_guide_url) {
    specs.push({
      kind: "threemf_guide",
      className: "btn btn-secondary",
      href: variant.threemf_guide_url,
      download: true,
      title: "Download Markdown Bambu Studio import & assembly guide",
      label: "📄 Guide (.MD)",
    });
  }

  if (model.scad_url) {
    specs.push({
      kind: "scad",
      className: "btn btn-secondary",
      href: model.scad_url,
      download: true,
      title: "Download parametric OpenSCAD source file",
      label: "↓ .SCAD",
    });
  }

  if (variant.stl_url) {
    const kb = variant.stl_size_kb ? ` (${variant.stl_size_kb} KB)` : "";
    specs.push({
      kind: "stl",
      className: "btn btn-secondary",
      href: variant.stl_url,
      download: true,
      title: "Download watertight binary .STL mesh",
      label: `↓ .STL${kb}`,
    });
  }

  if (variant.threemf_url) {
    specs.push({
      kind: "threemf_single",
      className: "btn btn-secondary",
      href: variant.threemf_url,
      download: true,
      title: "Download complete 1-color .3MF plate (single filament, no Prime Tower)",
      label: "↓ .3MF (1-Color Full)",
    });
  }

  if (Array.isArray(variant.color_threemfs) && variant.color_threemfs.length > 0) {
    for (const c of variant.color_threemfs) {
      specs.push({
        kind: "threemf_color",
        className: "btn btn-secondary",
        href: c.url,
        download: true,
        title: `Download ${c.label} single-color layer (.3MF)`,
        label: `↓ .3MF (${c.label})`,
        swatchHex: c.hex,
      });
    }
  }

  return specs;
}

export function buildDfmMetricBoxes(variant) {
  const m = variant?.metrics;
  if (!m) return null;
  const val = variant?.validation;
  const [sx, sy, sz] = m.size_mm || [0, 0, 0];
  const minZ = m.bbox_min ? m.bbox_min[2] : 0;

  return [
    ["Watertight 2-Manifold", m.is_watertight ? "Yes (0 open edges)" : "No"],
    ["Connected Shells", String(m.shells ?? "—")],
    ["Dimensions (X×Y×Z)", `${sx.toFixed(1)} × ${sy.toFixed(1)} × ${sz.toFixed(1)} mm`],
    ["Min Z (Bed Plane)", `${minZ >= 0 ? "+" : ""}${minZ.toFixed(2)} mm`],
    ["1st-Layer Bed Area", `${(m.bed_area_mm2 ?? 0).toFixed(0)} mm²`],
    ["Volume", `${(m.volume_cm3 ?? 0).toFixed(2)} cm³`],
    ["Triangles", (m.tris ?? 0).toLocaleString()],
    ["Supports Guidance", val?.supports_hint || (variant.is_assembly ? "Visual pose only" : "Auto")],
  ];
}

export function resolveDfmAdvisoryNote(variant) {
  if (!variant?.metrics) return { kind: "empty", text: "" };
  if (variant.is_assembly) {
    return {
      kind: "assembly",
      html: 'Note: <code>part="assembly"</code> poses all components in assembled 3D space for visual inspection. Select individual part tabs above to download Z=0 print-oriented STLs/3MFs.',
    };
  }
  const issues = variant.validation?.dfm_issues || [];
  if (issues.length > 0) {
    return {
      kind: "advisory",
      issues,
    };
  }
  return {
    kind: "passed",
    text: "All Bambu Lab FDM checks passed: watertight 2-manifold mesh resting flat on Z = 0 within the 256 × 256 × 256 mm build volume.",
  };
}

export function buildHudSpecViewModel(metrics, validation = null, isAssembly = false) {
  if (!metrics) return null;
  const [sx, sy, sz] = metrics.size_mm || [0, 0, 0];
  const trisText = (metrics.tris || 0).toLocaleString();
  const sizeText = `${sx.toFixed(1)} × ${sy.toFixed(1)} × ${sz.toFixed(1)} mm`;

  let statusChip = null;
  if (metrics.customLabel) {
    statusChip = { prefix: "Local File", value: metrics.customLabel };
  } else if (isAssembly) {
    statusChip = { prefix: "Mode", value: "Posed Visual Assembly" };
  } else if (validation) {
    statusChip = {
      prefix: "DFM",
      value: validation.dfm_ok ? "Watertight · Z=0 Print-Ready" : "Manifold OK · Check DFM Notes",
    };
  }

  return {
    sizeText,
    trisText,
    statusChip,
  };
}

export function groupCustomizerParams(params = []) {
  const grouped = new Map();
  for (const p of params) {
    const groupName = p.group || "Parameters";
    if (!grouped.has(groupName)) grouped.set(groupName, []);
    grouped.get(groupName).push(p);
  }
  return Array.from(grouped.entries()).map(([group, items]) => ({ group, items }));
}

export const DEFAULT_SITE_URL = "https://productionnotes.dev/3d-prints/";

export function buildSocialShareSpecs(model, variant = null, siteUrl = DEFAULT_SITE_URL) {
  if (!model) return null;
  const base = String(siteUrl || DEFAULT_SITE_URL).replace(/\/?$/, "/");
  const shareUrl = `${base}models/${encodeURIComponent(model.id)}.html`;
  const varSuffix = variant && variant.id !== "default" ? ` (${variant.label})` : "";
  const shareTitle = `${model.title}${varSuffix} — Free Parametric OpenSCAD (.scad), .STL & Multi-Color .3MF`;
  const shareText = `${model.title}${varSuffix} — Free parametric OpenSCAD (.scad), watertight .STL & multi-color .3MF for Bambu Lab 3D printers`;

  const encUrl = encodeURIComponent(shareUrl);
  const encTitle = encodeURIComponent(shareTitle);
  const encText = encodeURIComponent(shareText);
  const encCombined = encodeURIComponent(`${shareText} ${shareUrl}`);

  return {
    shareUrl,
    shareTitle,
    shareText,
    platforms: [
      {
        id: "x",
        label: "𝕏 Post",
        title: "Share on X (Twitter) with 1 click",
        href: `https://x.com/intent/tweet?text=${encText}&url=${encUrl}`,
      },
      {
        id: "reddit",
        label: "Reddit",
        title: "Share to Reddit (r/3Dprinting, r/BambuLab, r/openscad)",
        href: `https://www.reddit.com/submit?url=${encUrl}&title=${encTitle}`,
      },
      {
        id: "bluesky",
        label: "Bluesky",
        title: "Share on Bluesky with 1 click",
        href: `https://bsky.app/intent/compose?text=${encCombined}`,
      },
      {
        id: "linkedin",
        label: "LinkedIn",
        title: "Share on LinkedIn with 1 click",
        href: `https://www.linkedin.com/sharing/share-offsite/?url=${encUrl}`,
      },
      {
        id: "whatsapp",
        label: "WhatsApp",
        title: "Share via WhatsApp with 1 click",
        href: `https://api.whatsapp.com/send?text=${encCombined}`,
      },
      {
        id: "hackernews",
        label: "HN",
        title: "Submit to Hacker News with 1 click",
        href: `https://news.ycombinator.com/submitlink?u=${encUrl}&t=${encTitle}`,
      },
    ],
  };
}

export function extractOpticalShowcasePair(previews = []) {
  const opticalAngles = previews.filter(
    (p) => p.angle.startsWith("ambigram_") || p.angle.startsWith("kinetic_state_")
  );
  if (opticalAngles.length < 2) return null;
  const isKinetic = opticalAngles[0].angle.startsWith("kinetic_");
  return {
    title: isKinetic
      ? "Kinematic Word 1 (0°) ↔ Word 2 (180°) Verification Renders"
      : "Optical Dual-Angle Verification Renders",
    items: opticalAngles,
  };
}

export function rebaseCatalogAssetUrls(catalog, basePrefix = "") {
  if (!catalog || !basePrefix) return catalog;
  const prefix = basePrefix.endsWith("/") ? basePrefix : `${basePrefix}/`;
  const rebaseUrl = (u) => {
    if (!u || typeof u !== "string") return u;
    if (/^(https?:|data:|blob:|\/|\.\.?\/)/.test(u)) return u;
    return `${prefix}${u}`;
  };
  for (const m of catalog.models || []) {
    m.page_url = rebaseUrl(m.page_url);
    m.scad_url = rebaseUrl(m.scad_url);
    m.hero_png = rebaseUrl(m.hero_png);
    for (const v of m.variants || []) {
      v.stl_url = rebaseUrl(v.stl_url);
      v.threemf_url = rebaseUrl(v.threemf_url);
      v.threemf_zip_url = rebaseUrl(v.threemf_zip_url);
      v.threemf_guide_url = rebaseUrl(v.threemf_guide_url);
      v.hero_png = rebaseUrl(v.hero_png);
      for (const c of v.color_threemfs || []) {
        c.url = rebaseUrl(c.url);
      }
      for (const p of v.previews || []) {
        p.url = rebaseUrl(p.url);
      }
    }
  }
  return catalog;
}

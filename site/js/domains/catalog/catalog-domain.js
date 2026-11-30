/**
 * Catalog & DFM Telemetry Domain Model (Pure Domain Logic).
 *
 * Encapsulates business rules for classifying 3D OpenSCAD models, filtering
 * and navigating the catalog, resolving model variants, building download
 * action descriptors, and computing Bambu Lab DFM printability telemetry.
 * Zero DOM or Three.js dependencies.
 */

import {
  fuzzySearchModels,
  getOrCreateModelSearchIndex,
  scoreModelFuzzyMatch,
} from "./fuzzy-search.js";

export {
  fuzzySearchModels,
  getOrCreateModelSearchIndex,
  scoreModelFuzzyMatch,
};

const FEATURED_SINGLETON_DIRS = new Set(["ambigram", "golden_snitch", "kinetic_sign"]);

export const COLLECTION_DEFINITIONS = {
  featured: {
    id: "featured",
    chipLabel: "Featured",
    label: "✦ Featured Generators & Boxes",
    matchPath: () => false,
  },
  seasonal: {
    id: "seasonal",
    chipLabel: "Seasons",
    label: "🌦 Four Seasons, Celebrations & Celestial (20)",
    matchPath: (sp) => sp.includes("seasonal_collection/"),
  },
  biomimetic: {
    id: "biomimetic",
    chipLabel: "Biomimetic",
    label: "🌿 Biomimetic Gielis & Nature Fidgets (6)",
    matchPath: (sp) => sp.includes("biomimetic_nature_fidgets/"),
  },
  command_bay: {
    id: "command_bay",
    chipLabel: "Command Bay",
    label: "🛸 Engineering Command Bay & Battlestation (12)",
    matchPath: (sp) => sp.includes("engineering_command_bay/"),
  },
  animals: {
    id: "animals",
    chipLabel: "Animal Faces",
    label: "🦁 National Animal & Flag Relief Faces (5)",
    matchPath: (sp) => sp.includes("national_animal_faces/"),
  },
  retro: {
    id: "retro",
    chipLabel: "90s/2000s",
    label: "🕹 90s & 2000s Retro & Tobikage Fidgets (16)",
    matchPath: (sp) => sp.includes("retro_90s_2000s_fidgets/"),
  },
  gta6: {
    id: "gta6",
    chipLabel: "GTA 6",
    label: "🌴 GTA 6 & PS5 Game Room Gadgets (24)",
    matchPath: (sp) => sp.includes("gta6_equipment/"),
  },
  decor: {
    id: "decor",
    chipLabel: "Room Decor",
    label: "🛠 Engineering Room Decor (35)",
    matchPath: (sp) => sp.includes("engineering_room_decor/"),
  },
  gadgets: {
    id: "gadgets",
    chipLabel: "Gadgets",
    label: "🖖 Star Trek Everyday Gadgets (50)",
    matchPath: (sp) => sp.includes("startrek_gadgets/"),
  },
};

export function getModelCategory(model) {
  const sp = String(model?.source_path || "").toLowerCase();
  for (const def of Object.values(COLLECTION_DEFINITIONS)) {
    if (def.id !== "featured" && def.matchPath(sp)) {
      return def.id;
    }
  }
  if (model?.collection_id && model.collection_id !== "featured") {
    return String(model.collection_id).toLowerCase();
  }
  const mDir = sp.replace(/^\/+/, "").match(/^models\/([^/]+)\/[^/]+\.scad$/);
  if (mDir && !FEATURED_SINGLETON_DIRS.has(mDir[1])) {
    return mDir[1];
  }
  return "featured";
}

function formatAutoSectionLabel(sectionId, model = null) {
  if (model?.collection_label) return model.collection_label;
  return sectionId
    .split(/[_-]+/)
    .filter(Boolean)
    .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
    .join(" ");
}

export function getCatalogCollections(models = []) {
  const groups = {};
  for (const def of Object.values(COLLECTION_DEFINITIONS)) {
    groups[def.id] = {
      id: def.id,
      chipLabel: def.chipLabel || def.id,
      label: def.label,
      items: [],
    };
  }
  for (const model of models) {
    const cat = getModelCategory(model);
    if (!groups[cat]) {
      const human = formatAutoSectionLabel(cat, model);
      groups[cat] = {
        id: cat,
        chipLabel: human.length > 18 ? human.slice(0, 18).trim() : human,
        label: `📦 ${human}`,
        items: [],
      };
    }
    groups[cat].items.push(model);
  }
  return Object.values(groups);
}

export const MECHANISM_DEFINITIONS = {
  rotary: { id: "rotary", shortLabel: "⚙ Rotary", label: "⚙ Rotary / Ratchet Dial" },
  slider: { id: "slider", shortLabel: "↔ Slider", label: "↔ Captive Dovetail Slider" },
  magnetic: { id: "magnetic", shortLabel: "🧲 Mag", label: "🧲 Neodymium Magnetic" },
  compliant: { id: "compliant", shortLabel: "〰 Spring", label: "〰 Compliant Spring / Jaw" },
  wled: { id: "wled", shortLabel: "💡 WLED", label: "💡 WLED / Diffuser" },
  cherry_mx: { id: "cherry_mx", shortLabel: "⌨ MX", label: "⌨ Cherry MX Switch" },
  sprue: { id: "sprue", shortLabel: "✂ Sprue", label: "✂ Breakaway Print Sprue" },
};

export const UTILITY_DEFINITIONS = {
  ps5_gaming: { id: "ps5_gaming", shortLabel: "🎮 PS5/Game", label: "🎮 PS5 & Game Room" },
  asmr_fidget: { id: "asmr_fidget", shortLabel: "🔊 ASMR", label: "🔊 ASMR & Tactile Fidget" },
  desk_cable: { id: "desk_cable", shortLabel: "🔌 Desk/Cable", label: "🔌 Cable, Phone & MagSafe" },
  wall_wled: { id: "wall_wled", shortLabel: "🖼 Wall/WLED", label: "🖼 Wall Mount & WLED Decor" },
  tools_hardware: { id: "tools_hardware", shortLabel: "🔧 Tools/Bits", label: "🔧 Maker Tools & Storage" },
  home_everyday: { id: "home_everyday", shortLabel: "🏠 Everyday", label: "🏠 Home, Coaster & Planter" },
};

export const SORT_DEFINITIONS = {
  newest: { id: "newest", label: "Newest Updated First" },
  title_asc: { id: "title_asc", label: "Title (A → Z)" },
  size_asc: { id: "size_asc", label: "Compact Footprint First" },
  colors_desc: { id: "colors_desc", label: "Most Filament Colors" },
  tris_desc: { id: "tris_desc", label: "Highest Mesh Detail (Triangles)" },
};

const _facetCache = new WeakMap();

export function deriveModelFacets(model) {
  if (!model || typeof model !== "object") {
    return {
      category: "featured",
      categoryLabel: COLLECTION_DEFINITIONS.featured.label,
      createdBy: "sabith + Copilot",
      creators: ["sabith", "Copilot"],
      mechanisms: [],
      utilities: [],
      colorCount: 1,
      colors: [],
      sizeMm: [0, 0, 0],
      volumeCm3: 0,
      tris: 0,
    };
  }
  const cached = _facetCache.get(model);
  if (cached) return cached;

  const category = getModelCategory(model);
  const categoryDef = COLLECTION_DEFINITIONS[category];
  const categoryLabel = categoryDef ? categoryDef.label : formatAutoSectionLabel(category, model);

  const createdBy = String(model.created_by || model.author_name || "sabith + Copilot").trim();
  const rawCreators = Array.isArray(model.creators) && model.creators.length
    ? model.creators
    : createdBy.split(/\s*\+\s*|\s*,\s*/).filter(Boolean);
  const creators = Array.from(new Set([createdBy, ...rawCreators]));

  const code = String(model.scad_code || "");
  const blob = `${model.id || ""} ${model.title || ""} ${model.description || ""} ${model.source_path || ""}`.toLowerCase();

  let mechanisms = Array.isArray(model.mechanisms) ? [...model.mechanisms] : [];
  if (!mechanisms.length) {
    if (
      /(?:st|mech)_rotary_axle_post|(?:st|mech)_ratchet_wheel_2d|(?:st|mech)_internal_ratchet_2d|(?:st|mech)_click_pawl_2d|(?:st|mech)_rotary_ratchet_socket|mech_rotary_click_dial_|turn_angle/.test(code) ||
      /rotary|ratchet|dial|wheel|carousel|gyro|planetary/.test(blob)
    ) {
      mechanisms.push("rotary");
    }
    if (
      /(?:st|mech)_dovetail_rail_pair|(?:st|mech)_dovetail_shutter_plate|mech_captive_slider_pair|shutter_y|slider_y/.test(code) ||
      /slider|dovetail|fader|throttle|shutter|caliper/.test(blob)
    ) {
      mechanisms.push("slider");
    }
    if (/(?:st|mnt)_mag_pocket_|mnt_magsafe_/.test(code) || /magnet|magsafe/.test(blob)) {
      mechanisms.push("magnetic");
    }
    if (
      /(?:st|mech)_s_spring_2d|(?:st|mnt)_pass_through_cable_jaw_2d|tape_core_d/.test(code) ||
      /compliant|c-clip|s-spring|cord jaw|cable jaw|clip/.test(blob)
    ) {
      mechanisms.push("compliant");
    }
    if (/(?:er|io)_led_strip_channel|io_diffuser_window|(?:ER|CLR)_DIFFUSER_WHITE/.test(code) || /wled|diffuser/.test(blob)) {
      mechanisms.push("wled");
    }
    if (/(?:er|io)_cherry_mx_socket|io_cherry_mx_cluster_mount|key_pitch/.test(code) || /cherry mx|macro/.test(blob)) {
      mechanisms.push("cherry_mx");
    }
    if (/(?:st|mech)_breakaway_sprue|mech_rotary_click_dial_pair|mech_captive_slider_pair|sprue_from_x|part\s*=\s*"assembly"/.test(code)) {
      mechanisms.push("sprue");
    }
  }

  let utilities = Array.isArray(model.utilities) ? [...model.utilities] : [];
  if (!utilities.length) {
    if (/ps5|dualsense|pulse 3d|blu-ray|game room|game disc|controller|headset|headphone|stream|wanted level/.test(blob)) {
      utilities.push("ps5_gaming");
    }
    if (
      /fidget|asmr|clicker|clicky|gyro|spinner|throttle|tobikage|retro_90s/.test(blob) ||
      mechanisms.includes("rotary") ||
      mechanisms.includes("slider")
    ) {
      utilities.push("asmr_fidget");
    }
    if (/cable|cord|magsafe|phone|tablet|padd|usb|sd|ssd|raspberry pi|mac mini|webcam|monitor/.test(blob)) {
      utilities.push("desk_cable");
    }
    if (/er_keyhole_thru/.test(code) || mechanisms.includes("wled") || /wall|sconce|plaque|beacon|tile|lamp|ambigram|kinetic/.test(blob)) {
      utilities.push("wall_wled");
    }
    if (/hex bit|screwdriver|caliper|battery|scraper|tape|solder|nozzle|screw|tray|parts|pry bar/.test(blob)) {
      utilities.push("tools_hardware");
    }
    if (/coaster|planter|bottle opener|card|wallet|airtag|eyeglass|pen|pill|soap|coin|key|keepsake|snitch/.test(blob)) {
      utilities.push("home_everyday");
    }
    if (!utilities.length) {
      utilities.push("home_everyday");
    }
  }

  const variants = Array.isArray(model.variants) ? model.variants : [];
  const primaryVar = variants.find((v) => !v.is_assembly) || variants[0] || {};
  const colors = Array.isArray(primaryVar.color_threemfs) ? primaryVar.color_threemfs : [];
  const colorCount = Number(model.color_count) || Math.max(1, colors.length);
  const metrics = primaryVar.metrics || {};
  const sizeMm = Array.isArray(metrics.size_mm) && metrics.size_mm.length === 3 ? metrics.size_mm : [0, 0, 0];
  const volumeCm3 = Number(metrics.volume_cm3) || 0;
  const tris = Number(metrics.tris) || 0;

  const facets = {
    category,
    categoryLabel,
    createdBy,
    creators,
    mechanisms,
    utilities,
    colorCount,
    colors,
    sizeMm,
    volumeCm3,
    tris,
  };
  _facetCache.set(model, facets);
  return facets;
}

export function extractCatalogFilterOptions(models = []) {
  const creatorCounts = new Map();
  const mechanismCounts = new Map();
  const utilityCounts = new Map();

  for (const m of models) {
    const f = deriveModelFacets(m);
    for (const c of f.creators) {
      creatorCounts.set(c, (creatorCounts.get(c) || 0) + 1);
    }
    for (const mech of f.mechanisms) {
      mechanismCounts.set(mech, (mechanismCounts.get(mech) || 0) + 1);
    }
    for (const util of f.utilities) {
      utilityCounts.set(util, (utilityCounts.get(util) || 0) + 1);
    }
  }

  const creators = Array.from(creatorCounts.entries())
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .map(([id, count]) => ({ id, label: `${id} (${count})`, count }));

  const mechanisms = Object.values(MECHANISM_DEFINITIONS).map((def) => ({
    ...def,
    count: mechanismCounts.get(def.id) || 0,
  }));

  const utilities = Object.values(UTILITY_DEFINITIONS).map((def) => ({
    ...def,
    count: utilityCounts.get(def.id) || 0,
  }));

  return {
    collections: getCatalogCollections(models),
    creators,
    mechanisms,
    utilities,
  };
}

export function filterCatalogModels(
  models = [],
  {
    category = "all",
    createdBy = "all",
    mechanism = "all",
    utility = "all",
    sortBy = "newest",
    query = "",
  } = {}
) {
  const facetFiltered = models.filter((m) => {
    const f = deriveModelFacets(m);
    if (category && category !== "all" && f.category !== category) {
      return false;
    }
    if (createdBy && createdBy !== "all") {
      const target = String(createdBy).toLowerCase();
      const hasCreator = f.creators.some((c) => c.toLowerCase() === target) || f.createdBy.toLowerCase().includes(target);
      if (!hasCreator) return false;
    }
    if (mechanism && mechanism !== "all" && !f.mechanisms.includes(mechanism)) {
      return false;
    }
    if (utility && utility !== "all" && !f.utilities.includes(utility)) {
      return false;
    }
    return true;
  });

  const searched = fuzzySearchModels(facetFiltered, query);
  const hasSearchQuery = String(query || "").trim().length > 0;
  if (hasSearchQuery && (!sortBy || sortBy === "newest")) {
    return searched;
  }

  const sorted = [...searched];
  if (sortBy === "title_asc") {
    sorted.sort((a, b) => String(a.title || "").localeCompare(String(b.title || "")));
  } else if (sortBy === "size_asc") {
    sorted.sort((a, b) => {
      const fa = deriveModelFacets(a).sizeMm;
      const fb = deriveModelFacets(b).sizeMm;
      const areaA = (fa[0] || 999) * (fa[1] || 999);
      const areaB = (fb[0] || 999) * (fb[1] || 999);
      return areaA - areaB || String(a.id || "").localeCompare(String(b.id || ""));
    });
  } else if (sortBy === "colors_desc") {
    sorted.sort((a, b) => {
      const ca = deriveModelFacets(a).colorCount;
      const cb = deriveModelFacets(b).colorCount;
      return cb - ca || String(a.id || "").localeCompare(String(b.id || ""));
    });
  } else if (sortBy === "tris_desc") {
    sorted.sort((a, b) => {
      const ta = deriveModelFacets(a).tris;
      const tb = deriveModelFacets(b).tris;
      return tb - ta || String(a.id || "").localeCompare(String(b.id || ""));
    });
  } else if (!hasSearchQuery && sortBy === "newest") {
    sorted.sort((a, b) => (Number(b.updated_timestamp) || 0) - (Number(a.updated_timestamp) || 0));
  }

  return sorted;
}

const _HEADER_STORY_PREFIXES = [
  ["Real-Life Hook:", "tagline"],
  ["Problem Solved:", "problem_solved"],
  ["How to Use at Home:", "how_to_use"],
  ["What Fits:", "what_fits"],
  ["Best Spot at Home:", "best_room"],
];

export function resolveModelRealLifeStory(model) {
  if (!model || typeof model !== "object") return null;
  if (
    model.real_life_story &&
    typeof model.real_life_story === "object" &&
    model.real_life_story.tagline &&
    model.real_life_story.problem_solved
  ) {
    return model.real_life_story;
  }

  const parsed = {};
  const scadCode = String(model.scad_code || "");
  if (scadCode) {
    let started = false;
    for (const rawLine of scadCode.split(/\r?\n/)) {
      const stripped = rawLine.trim();
      if (!stripped) {
        if (started) break;
        continue;
      }
      if (!stripped.startsWith("//")) break;
      started = true;
      const body = stripped.slice(2).trim();
      for (const [prefix, key] of _HEADER_STORY_PREFIXES) {
        if (body.startsWith(prefix)) {
          const val = body.slice(prefix.length).trim();
          if (val) parsed[key] = val;
          break;
        }
      }
    }
  }

  const f = deriveModelFacets(model);
  const utilLabels = f.utilities.map((id) => UTILITY_DEFINITIONS[id]?.label || id).filter(Boolean);
  const mechLabels = f.mechanisms.map((id) => MECHANISM_DEFINITIONS[id]?.label || id).filter(Boolean);
  const title = model.title || String(model.id || "3D Design").replaceAll("_", " ");
  const utilText = utilLabels.slice(0, 2).join(" & ") || "everyday home & desk organization";
  const mechText = mechLabels.slice(0, 2).join(" + ") || "support-free print-and-snap mechanics";

  return {
    tagline:
      parsed.tagline ||
      `Upgrade your home or desk with ${title}—combining ${utilText} with ${mechText}.`,
    problem_solved:
      parsed.problem_solved ||
      `Replaces static, single-purpose desk clutter with a tactile, functional 3D print engineered for ${utilText}.`,
    how_to_use:
      parsed.how_to_use ||
      "Print flat on Z = 0 on your Bambu Lab build plate with zero supports, snip any 0.4 mm first-layer breakaway tabs, and snap the moving parts into place.",
    what_fits:
      parsed.what_fits ||
      `${utilText} + optional 8×3 mm neodymium base magnets.`,
    best_room: parsed.best_room || "Home Office Desk, Maker Workbench & Living Room",
  };
}

export function buildModelCardMeta(model) {
  const f = deriveModelFacets(model);
  const story = resolveModelRealLifeStory(model);
  const [sx, sy, sz] = f.sizeMm;
  const sizeLabel = sx > 0 ? `${Math.round(sx)}×${Math.round(sy)}×${Math.round(sz)} mm` : null;
  const mechBadges = f.mechanisms
    .slice(0, 3)
    .map((id) => MECHANISM_DEFINITIONS[id]?.shortLabel)
    .filter(Boolean);
  const utilBadges = f.utilities
    .slice(0, 1)
    .map((id) => UTILITY_DEFINITIONS[id]?.shortLabel)
    .filter(Boolean);

  return {
    createdBy: f.createdBy,
    colorCount: f.colorCount,
    colors: f.colors.slice(0, 5),
    sizeLabel,
    badges: [...utilBadges, ...mechBadges].slice(0, 3),
    realLifeTagline: story?.tagline || "",
    bestRoom: story?.best_room || "",
  };
}

export function buildActiveModelMetaPills(model) {
  if (!model) return [];
  const f = deriveModelFacets(model);
  const pills = [
    {
      kind: "category",
      filterKey: "category",
      filterVal: f.category,
      label: COLLECTION_DEFINITIONS[f.category]?.chipLabel || f.categoryLabel,
      title: `Filter catalog by ${f.categoryLabel}`,
    },
    {
      kind: "creator",
      filterKey: "createdBy",
      filterVal: f.createdBy,
      label: `👤 ${f.createdBy}`,
      title: `Filter catalog by creator: ${f.createdBy}`,
    },
  ];

  for (const uid of f.utilities.slice(0, 2)) {
    const def = UTILITY_DEFINITIONS[uid];
    if (def) {
      pills.push({
        kind: "utility",
        filterKey: "utility",
        filterVal: uid,
        label: def.shortLabel,
        title: `Filter catalog by use case: ${def.label}`,
      });
    }
  }

  for (const mid of f.mechanisms.slice(0, 3)) {
    const def = MECHANISM_DEFINITIONS[mid];
    if (def) {
      pills.push({
        kind: "mechanism",
        filterKey: "mechanism",
        filterVal: mid,
        label: def.shortLabel,
        title: `Filter catalog by mechanism: ${def.label}`,
      });
    }
  }

  const [sx, sy, sz] = f.sizeMm;
  if (sx > 0) {
    const volStr = f.volumeCm3 > 0 ? ` · ${f.volumeCm3.toFixed(1)} cm³` : "";
    pills.push({
      kind: "info",
      label: `📐 ${sx.toFixed(1)} × ${sy.toFixed(1)} × ${sz.toFixed(1)} mm${volStr}`,
      title: "Verified Bambu Lab Z=0 print bounding box and volume",
    });
  }

  if (f.colorCount > 0) {
    pills.push({
      kind: "colors",
      label: `🎨 ${f.colorCount} Filament Color${f.colorCount === 1 ? "" : "s"}`,
      colors: f.colors,
      title: f.colors.map((c) => `${c.label} (${c.hex})`).join(", ") || "Single filament color",
    });
  }

  return pills;
}

export function warmCatalogSearchIndex(models = []) {
  getOrCreateModelSearchIndex(models);
}

export function groupModelsByCategory(models = []) {
  return getCatalogCollections(models).filter((g) => g.items.length > 0);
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

  if (variant.plate_threemf_url) {
    const pCount = variant.plate_part_count || "All";
    const pKb = variant.plate_threemf_size_kb ? ` (${variant.plate_threemf_size_kb} KB)` : "";
    specs.push({
      kind: "threemf_plate",
      className: "btn btn-secondary",
      href: variant.plate_threemf_url,
      download: true,
      title: `Download single combined .3MF build plate containing all ${pCount} independent parts arranged on Z = 0`,
      label: `↓ .3MF (All ${pCount} Parts Plate)${pKb}`,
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
      v.plate_threemf_url = rebaseUrl(v.plate_threemf_url);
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

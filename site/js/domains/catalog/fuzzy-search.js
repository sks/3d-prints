/**
 * Composable Fuzzy Search Adapter for the Catalog Domain powered by CDN `fuse.js`.
 *
 * Uses `Fuse` (`https://cdn.jsdelivr.net/npm/fuse.js@7.1.0/dist/fuse.mjs` via
 * the `<script type="importmap">`) with weighted keys across title, id,
 * source_path, variant labels, description, and customizer parameters, cached
 * per model list via `WeakMap`.
 */

import Fuse from "fuse.js";

const FUSE_INSTANCE_CACHE = new WeakMap();

export const FUSE_SEARCH_OPTIONS = {
  includeScore: true,
  shouldSort: true,
  threshold: 0.42,
  ignoreLocation: true,
  minMatchCharLength: 2,
  keys: [
    { name: "title", weight: 0.42 },
    { name: "id", weight: 0.2 },
    { name: "source_path", weight: 0.12 },
    { name: "_acronym", weight: 0.08 },
    { name: "real_life_story.tagline", weight: 0.06 },
    { name: "real_life_story.problem_solved", weight: 0.04 },
    { name: "real_life_story.what_fits", weight: 0.04 },
    { name: "real_life_story.best_room", weight: 0.02 },
    { name: "variants.label", weight: 0.01 },
    { name: "description", weight: 0.01 },
  ],
};

function computeTitleAcronym(title) {
  return String(title || "")
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter(Boolean)
    .map((w) => w[0])
    .join("");
}

export function getOrCreateModelSearchIndex(models) {
  if (!Array.isArray(models)) return null;
  let fuse = FUSE_INSTANCE_CACHE.get(models);
  if (!fuse) {
    for (const m of models) {
      if (m && typeof m === "object" && !m._acronym) {
        m._acronym = computeTitleAcronym(m.title);
      }
    }
    fuse = new Fuse(models, FUSE_SEARCH_OPTIONS);
    FUSE_INSTANCE_CACHE.set(models, fuse);
  }
  return fuse;
}

export function scoreModelFuzzyMatch(model, rawQuery) {
  const q = String(rawQuery || "").trim();
  if (!q) return 1.0;
  const results = fuzzySearchModels([model], q);
  return results.length > 0 ? 1.0 : 0.0;
}

export function fuzzySearchModels(models = [], query = "") {
  const q = String(query || "").trim();
  if (!q) return [...models];
  const fuse = getOrCreateModelSearchIndex(models);
  if (!fuse) return [...models];

  // For multi-word queries with typos (e.g. "kientic sgn", "univrsal trnslator"),
  // combine scores across individual words so Fuse matches even when both words have typos.
  const tokens = q.split(/\s+/).filter(Boolean);
  if (tokens.length <= 1) {
    return fuse.search(q).map((r) => r.item);
  }

  const scoreMap = new Map();
  const hitCount = new Map();
  for (const token of tokens) {
    for (const res of fuse.search(token)) {
      const prev = scoreMap.get(res.item) ?? 0;
      scoreMap.set(res.item, prev + (1 - (res.score ?? 0.5)));
      hitCount.set(res.item, (hitCount.get(res.item) ?? 0) + 1);
    }
  }

  const minHits = tokens.length <= 2 ? tokens.length : Math.ceil(tokens.length * 0.75);
  return [...scoreMap.entries()]
    .filter(([item]) => (hitCount.get(item) ?? 0) >= minHits)
    .sort((a, b) => b[1] - a[1])
    .map(([item]) => item);
}

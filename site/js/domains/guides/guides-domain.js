/**
 * Guides & Technical Glossary Domain Service (Pure Domain Logic).
 *
 * Provides pure functions for filtering/searching the 7 self-paced 3D-printing
 * blog guides and 52 technical glossary terms, grouping guides by learning track,
 * linking inline glossary terms inside rendered blog HTML, and computing reading progress.
 */

import {
  BLOG_GUIDES,
  GLOSSARY_CATEGORIES,
  GLOSSARY_TERMS,
  GUIDE_TRACKS,
  UTILITY_FUNCTION_ANNOTATIONS,
} from "./guides-data.js";

export {
  GUIDE_TRACKS,
  GLOSSARY_CATEGORIES,
  GLOSSARY_TERMS,
  BLOG_GUIDES,
  UTILITY_FUNCTION_ANNOTATIONS,
};

export function findGuideBySlug(slug, guides = BLOG_GUIDES) {
  const list = Array.isArray(guides) && guides.length ? guides : BLOG_GUIDES;
  if (!slug) return list[0] || null;
  const norm = String(slug).trim().toLowerCase();
  return (
    list.find(
      (g) =>
        g.slug.toLowerCase() === norm ||
        g.slug.toLowerCase().startsWith(norm) ||
        String(g.number) === norm
    ) ||
    list[0] ||
    null
  );
}

export function findAdjacentGuide(slug, delta = 1, guides = BLOG_GUIDES) {
  const list = Array.isArray(guides) && guides.length ? guides : BLOG_GUIDES;
  if (!list.length) return null;
  const cur = findGuideBySlug(slug, list);
  const idx = list.findIndex((g) => g.slug === cur?.slug);
  const nextIdx = idx === -1 ? 0 : (idx + delta + list.length) % list.length;
  return list[nextIdx];
}

export function groupGuidesByTrack(guides = BLOG_GUIDES, tracks = GUIDE_TRACKS) {
  const list = Array.isArray(guides) && guides.length ? guides : BLOG_GUIDES;
  return tracks.map((track) => ({
    ...track,
    guides: list.filter((g) => g.track_id === track.id),
  }));
}

export function findGlossaryTermById(termId, terms = GLOSSARY_TERMS) {
  const list = Array.isArray(terms) && terms.length ? terms : GLOSSARY_TERMS;
  if (!termId) return list[0] || null;
  const norm = String(termId).trim().toLowerCase();
  return (
    list.find(
      (t) =>
        t.id.toLowerCase() === norm ||
        t.term.toLowerCase() === norm ||
        (t.aliases || []).some((a) => a.toLowerCase() === norm)
    ) || null
  );
}

export function filterGlossaryTerms(
  terms = GLOSSARY_TERMS,
  { category = "all", query = "" } = {}
) {
  const list = Array.isArray(terms) && terms.length ? terms : GLOSSARY_TERMS;
  const cat = String(category || "all").toLowerCase();
  const q = String(query || "").trim().toLowerCase();

  return list.filter((t) => {
    if (cat !== "all" && t.category !== cat) return false;
    if (!q) return true;
    const hay = [
      t.id,
      t.term,
      ...(t.aliases || []),
      t.short_def,
      t.eli5,
      t.technical_explanation,
      t.scad_primitive,
      ...(t.example_models || []),
    ]
      .join(" ")
      .toLowerCase();
    return hay.includes(q);
  });
}

export function computeReadingProgress(readSlugs = [], guides = BLOG_GUIDES) {
  const list = Array.isArray(guides) && guides.length ? guides : BLOG_GUIDES;
  const readSet = new Set(Array.isArray(readSlugs) ? readSlugs : []);
  const completed = list.filter((g) => readSet.has(g.slug)).length;
  const total = list.length;
  const percent = total > 0 ? Math.round((completed / total) * 100) : 0;
  const totalMinutes = list.reduce((acc, g) => acc + (g.reading_minutes || 8), 0);
  return {
    completed,
    total,
    percent,
    totalMinutes,
  };
}

export function extractLeadingIdentifier(rawText) {
  const s = String(rawText ?? "")
    .replace(/&quot;|&#34;|&amp;|&lt;|&gt;/g, " ")
    .trim();
  const m = s.match(/^([A-Za-z_][A-Za-z0-9_]*)/);
  return m ? m[1] : "";
}

export function findUtilityFunctionByName(
  rawName,
  functions = UTILITY_FUNCTION_ANNOTATIONS
) {
  const list =
    Array.isArray(functions) && functions.length
      ? functions
      : UTILITY_FUNCTION_ANNOTATIONS;
  const ident = extractLeadingIdentifier(rawName) || String(rawName ?? "").trim();
  if (!ident) return null;
  const low = ident.toLowerCase();
  return (
    list.find(
      (f) => f.id.toLowerCase() === low || f.name.toLowerCase() === low
    ) || null
  );
}

export function findUtilityFunctionsInMarkdown(
  markdownText,
  functions = UTILITY_FUNCTION_ANNOTATIONS
) {
  const list =
    Array.isArray(functions) && functions.length
      ? functions
      : UTILITY_FUNCTION_ANNOTATIONS;
  const text = String(markdownText || "");
  if (!text) return [];
  const found = [];
  for (const fn of list) {
    const re = new RegExp(`\\b${fn.name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}\\b`);
    if (re.test(text)) {
      found.push(fn);
    }
  }
  return found;
}

export function slugifyHeading(text) {
  return (
    "sec-" +
    String(text || "")
      .toLowerCase()
      .replace(/`[^`]*`/g, (m) => m.slice(1, -1))
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
      .slice(0, 64)
  );
}

export function extractGuideTableOfContents(markdownText) {
  const lines = String(markdownText || "").replace(/\r\n/g, "\n").split("\n");
  const toc = [];
  let inFence = false;
  for (const line of lines) {
    const trimmed = line.trim();
    if (trimmed.startsWith("```")) {
      inFence = !inFence;
      continue;
    }
    if (inFence) continue;
    const m = trimmed.match(/^(#{2,3})\s+(.+)$/);
    if (m) {
      const level = m[1].length;
      const cleanTitle = m[2]
        .replace(/`([^`]+)`/g, "$1")
        .replace(/\*\*([^*]+)\*\*/g, "$1")
        .trim();
      toc.push({
        level,
        title: cleanTitle,
        id: slugifyHeading(cleanTitle),
      });
    }
  }
  return toc;
}

export function annotateUtilityFunctionsInHtml(
  htmlString,
  functions = UTILITY_FUNCTION_ANNOTATIONS
) {
  const src = String(htmlString || "");
  if (!src) return "";

  // Preserve <pre>...</pre> blocks untouched while upgrading inline <code>...</code> references
  const preBlocks = [];
  const masked = src.replace(/<pre\b[^>]*>[\s\S]*?<\/pre>/gi, (match) => {
    const token = `__PRE_BLOCK_${preBlocks.length}__`;
    preBlocks.push(match);
    return token;
  });

  // Also add deterministic anchor IDs to <h2> and <h3> headings for TOC navigation & SEO
  const withHeadings = masked.replace(
    /<(h[23])([^>]*)>([\s\S]*?)<\/\1>/gi,
    (full, tag, attrs, inner) => {
      if (/\bid\s*=/.test(attrs)) return full;
      const plain = inner.replace(/<[^>]+>/g, "").trim();
      const id = slugifyHeading(plain);
      return `<${tag}${attrs} id="${id}">${inner}</${tag}>`;
    }
  );

  const annotated = withHeadings.replace(
    /<code([^>]*)>([^<]+)<\/code>/gi,
    (full, attrs, codeInner) => {
      const fn = findUtilityFunctionByName(codeInner, functions);
      if (!fn) return full;
      const safeId = fn.id.replace(/"/g, "&quot;");
      const safeLib = String(fn.library || "").replace(/"/g, "&quot;");
      const safeSum = String(fn.short_summary || "").replace(/"/g, "&quot;");
      const safeEli5 = String(fn.eli5 || "").replace(/"/g, "&quot;");
      return (
        `<span class="fn-annotation-chip" tabindex="0" role="button" aria-haspopup="dialog" ` +
        `data-fn-id="${safeId}" title="${safeId} (${safeLib}): ${safeSum}${safeEli5 ? ` | ELI5: ${safeEli5}` : ""} — Click or press Enter for full utility reference">` +
        `<code${attrs}>${codeInner}</code>` +
        `<span class="fn-annotation-badge" aria-hidden="true">𝑓(x)</span>` +
        `</span>`
      );
    }
  );

  return annotated.replace(/__PRE_BLOCK_(\d+)__/g, (_, idx) => preBlocks[Number(idx)] || "");
}


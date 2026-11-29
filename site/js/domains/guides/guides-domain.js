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

function cleanHeadingPlainText(rawText) {
  return String(rawText || "")
    .replace(/<[^>]+>/g, "")
    .replaceAll("&amp;", "&")
    .replaceAll("&lt;", "<")
    .replaceAll("&gt;", ">")
    .replaceAll("&quot;", '"')
    .replaceAll("&#39;", "'")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/\*\*([^*]+)\*\*/g, "$1")
    .trim();
}

export function extractGuideTableOfContents(markdownText) {
  const stripped = String(markdownText || "").replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n+/, "");
  const lines = stripped.replace(/\r\n/g, "\n").split("\n");
  const toc = [];
  let inFence = false;
  let detailsDepth = 0;

  const pushTocItem = (level, rawTitle) => {
    const cleanTitle = cleanHeadingPlainText(rawTitle);
    if (!cleanTitle) return;
    const id = slugifyHeading(cleanTitle);
    if (toc.length && toc[toc.length - 1].id === id) return;
    toc.push({
      level,
      title: cleanTitle,
      id,
    });
  };

  for (const line of lines) {
    const trimmed = line.trim();
    if (trimmed.startsWith("```")) {
      inFence = !inFence;
      continue;
    }
    if (inFence) continue;

    if (/^<details\b/i.test(trimmed)) {
      detailsDepth += 1;
      continue;
    }
    if (/^<\/details>/i.test(trimmed)) {
      detailsDepth = Math.max(0, detailsDepth - 1);
      continue;
    }

    const sumMatch = trimmed.match(/^<summary\b([^>]*)>([\s\S]*?)<\/summary>$/i);
    if (sumMatch) {
      const attrs = sumMatch[1] || "";
      const inner = sumMatch[2] || "";
      const isSub = /guide-subsection-summary/i.test(attrs) || detailsDepth >= 2;
      pushTocItem(isSub ? 3 : 2, inner);
      continue;
    }

    const m = trimmed.match(/^(#{2,3})\s+(.+)$/);
    if (m) {
      pushTocItem(m[1].length, m[2]);
    }
  }
  return toc;
}

export function escapeAttr(val) {
  return String(val ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll('"', "&quot;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}

export function buildUtilityAnnotationDataAttrs(fn) {
  if (!fn) return "";
  const modelsStr = Array.isArray(fn.example_models) ? fn.example_models.join(",") : "";
  return [
    `data-component="utility-annotation"`,
    `data-fn-id="${escapeAttr(fn.id)}"`,
    `data-fn-name="${escapeAttr(fn.name || fn.id)}"`,
    `data-fn-kind="${escapeAttr(fn.kind || "OpenSCAD Utility")}"`,
    `data-fn-library="${escapeAttr(fn.library || "")}"`,
    `data-fn-prefix="${escapeAttr(fn.prefix_meaning || "")}"`,
    `data-fn-signature="${escapeAttr(fn.signature || "")}"`,
    `data-fn-summary="${escapeAttr(fn.short_summary || "")}"`,
    `data-fn-eli5="${escapeAttr(fn.eli5 || "")}"`,
    modelsStr ? `data-fn-models="${escapeAttr(modelsStr)}"` : "",
  ]
    .filter(Boolean)
    .join(" ");
}

export function buildGuideDataAttrs(guide) {
  if (!guide) return "";
  const modelsStr = Array.isArray(guide.example_models)
    ? guide.example_models.join(",")
    : Array.isArray(guide.exampleModels)
      ? guide.exampleModels.map((m) => (typeof m === "string" ? m : m.id)).join(",")
      : "";
  const termsStr = Array.isArray(guide.glossary_ids)
    ? guide.glossary_ids.join(",")
    : Array.isArray(guide.glossaryTerms)
      ? guide.glossaryTerms.join(",")
      : "";
  return [
    `data-component="blog-guide"`,
    `data-guide-slug="${escapeAttr(guide.slug)}"`,
    `data-guide-number="${escapeAttr(guide.number ?? guide.order ?? "")}"`,
    `data-guide-track="${escapeAttr(guide.track_id ?? guide.track ?? "")}"`,
    `data-guide-level="${escapeAttr(guide.level ?? guide.trackLabel ?? "")}"`,
    `data-guide-reading-minutes="${escapeAttr(guide.reading_minutes ?? guide.readingTimeMin ?? 8)}"`,
    guide.doc_path || guide.source_path
      ? `data-guide-doc-path="${escapeAttr(guide.doc_path || guide.source_path)}"`
      : "",
    modelsStr ? `data-guide-models="${escapeAttr(modelsStr)}"` : "",
    termsStr ? `data-guide-terms="${escapeAttr(termsStr)}"` : "",
  ]
    .filter(Boolean)
    .join(" ");
}

export function buildGlossaryTermDataAttrs(term) {
  if (!term) return "";
  const modelsStr = Array.isArray(term.example_models)
    ? term.example_models.join(",")
    : Array.isArray(term.exampleModels)
      ? term.exampleModels.join(",")
      : "";
  return [
    `data-component="glossary-term"`,
    `data-term-id="${escapeAttr(term.id)}"`,
    `data-term-name="${escapeAttr(term.term || term.id)}"`,
    `data-term-category="${escapeAttr(term.category || "")}"`,
    `data-term-level="${escapeAttr(term.level || term.categoryLabel || "")}"`,
    `data-term-short="${escapeAttr(term.short_def || term.shortDef || "")}"`,
    `data-term-eli5="${escapeAttr(term.eli5 || "")}"`,
    term.scad_primitive || term.openscadHint
      ? `data-term-scad="${escapeAttr(term.scad_primitive || term.openscadHint)}"`
      : "",
    modelsStr ? `data-term-models="${escapeAttr(modelsStr)}"` : "",
  ]
    .filter(Boolean)
    .join(" ");
}

export function resolveUtilityAnnotationFromDataset(
  fnIdOrEl,
  functions = UTILITY_FUNCTION_ANNOTATIONS
) {
  if (!fnIdOrEl) return null;
  if (typeof fnIdOrEl === "string") {
    return findUtilityFunctionByName(fnIdOrEl, functions);
  }
  const ds = fnIdOrEl.dataset || fnIdOrEl;
  const getAttr = (camel, kebab) =>
    ds?.[camel] ||
    (typeof fnIdOrEl.getAttribute === "function" ? fnIdOrEl.getAttribute(kebab) : "") ||
    "";

  const fnId = getAttr("fnId", "data-fn-id") || getAttr("fnName", "data-fn-name");
  const base = fnId ? findUtilityFunctionByName(fnId, functions) : null;
  const modelsRaw = getAttr("fnModels", "data-fn-models");
  const parsedModels = modelsRaw
    ? modelsRaw.split(",").map((s) => s.trim()).filter(Boolean)
    : base?.example_models || [];

  if (!base && !fnId) return null;

  return {
    ...(base || {}),
    id: fnId || base?.id || "",
    name: getAttr("fnName", "data-fn-name") || base?.name || fnId,
    kind: getAttr("fnKind", "data-fn-kind") || base?.kind || "OpenSCAD Utility",
    library: getAttr("fnLibrary", "data-fn-library") || base?.library || "lib/fdm_std.scad",
    prefix_meaning:
      getAttr("fnPrefix", "data-fn-prefix") || base?.prefix_meaning || "",
    signature:
      getAttr("fnSignature", "data-fn-signature") || base?.signature || `${fnId}()`,
    short_summary:
      getAttr("fnSummary", "data-fn-summary") || base?.short_summary || "",
    eli5: getAttr("fnEli5", "data-fn-eli5") || base?.eli5 || "",
    detailed_explanation:
      getAttr("fnDetail", "data-fn-detail") ||
      base?.detailed_explanation ||
      getAttr("fnSummary", "data-fn-summary") ||
      "",
    code_example:
      getAttr("fnCode", "data-fn-code") || base?.code_example || "",
    parameters: base?.parameters || [],
    example_models: parsedModels,
  };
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

  // Add deterministic anchor IDs and declarative data-section-* attributes to <h2> and <h3> headings
  const withHeadings = masked
    .replace(
      /<(h([23]))([^>]*)>([\s\S]*?)<\/\1>/gi,
      (full, tag, levelNum, attrs, inner) => {
        if (/\bid\s*=/.test(attrs)) return full;
        const plain = cleanHeadingPlainText(inner);
        const id = slugifyHeading(plain);
        return `<${tag}${attrs} id="${id}" data-section-id="${id}" data-section-level="${levelNum}" data-section-title="${escapeAttr(plain)}">${inner}</${tag}>`;
      }
    )
    .replace(
      /<summary([^>]*)>([\s\S]*?)<\/summary>/gi,
      (full, attrs, inner) => {
        if (/\bid\s*=/.test(attrs)) return full;
        const plain = cleanHeadingPlainText(inner);
        if (!plain) return full;
        const id = slugifyHeading(plain);
        const levelNum = /guide-subsection-summary/i.test(attrs) ? "3" : "2";
        return `<summary${attrs} id="${id}" data-section-id="${id}" data-section-level="${levelNum}" data-section-title="${escapeAttr(plain)}">${inner}</summary>`;
      }
    );

  // Add declarative data-component and section indices to collapsible <details> blocks + Reading Pace toolbar
  let topSectionIdx = 0;
  const totalTopSections = (
    withHeadings.match(/<details\b[^>]*class="[^"]*guide-section-details[^"]*"[^>]*>/gi) || []
  ).length;

  const withCollapsibleMeta = withHeadings
    .replace(
      /<details\b([^>]*class="[^"]*guide-section-details[^"]*"[^>]*)>/gi,
      (full, attrs) => {
        topSectionIdx += 1;
        const hasComp = /\bdata-component\s*=/.test(attrs);
        const extraAttrs = hasComp
          ? ""
          : ` data-component="guide-collapsible-section" data-section-index="${topSectionIdx}" data-section-total="${totalTopSections}"`;
        const detailsTag = `<details${attrs}${extraAttrs}>`;
        if (topSectionIdx === 1 && !withHeadings.includes('data-component="guide-pace-toolbar"')) {
          const toolbarHtml =
            `<div class="guide-pace-toolbar" data-component="guide-pace-toolbar" data-total-sections="${totalTopSections}">` +
            `<div class="guide-pace-status">` +
            `<span class="guide-pace-badge">📖 Self-Paced Guide</span>` +
            `<span class="guide-pace-count" data-pace-count="true">1 of ${totalTopSections} sections expanded</span>` +
            `<span class="muted-small">— expand sections one at a time as you read</span>` +
            `</div>` +
            `<div class="guide-pace-actions">` +
            `<button type="button" class="btn btn-secondary guide-pace-btn" data-pace-action="step-first" title="Focus on Section 1 and collapse later sections">🎯 Pace 1-by-1</button>` +
            `<button type="button" class="btn btn-secondary guide-pace-btn" data-pace-action="expand-all" title="Expand all sections and subsections at once">▾ Expand All</button>` +
            `<button type="button" class="btn btn-secondary guide-pace-btn" data-pace-action="collapse-all" title="Collapse all sections into a compact outline">▸ Collapse All</button>` +
            `</div>` +
            `</div>`;
          return `${toolbarHtml}\n${detailsTag}`;
        }
        return detailsTag;
      }
    )
    .replace(
      /<details\b([^>]*class="[^"]*guide-subsection-details[^"]*"[^>]*)>/gi,
      (full, attrs) => {
        if (/\bdata-component\s*=/.test(attrs)) return full;
        return `<details${attrs} data-component="guide-collapsible-subsection">`;
      }
    );

  const annotated = withCollapsibleMeta.replace(
    /<code([^>]*)>([^<]+)<\/code>/gi,
    (full, attrs, codeInner) => {
      const fn = findUtilityFunctionByName(codeInner, functions);
      if (!fn) return full;
      const dataAttrs = buildUtilityAnnotationDataAttrs(fn);
      const safeId = escapeAttr(fn.id);
      const safeLib = escapeAttr(fn.library || "");
      const safeSum = escapeAttr(fn.short_summary || "");
      const safeEli5 = escapeAttr(fn.eli5 || "");
      return (
        `<span class="fn-annotation-chip" tabindex="0" role="button" aria-haspopup="dialog" ` +
        `${dataAttrs} title="${safeId} (${safeLib}): ${safeSum}${safeEli5 ? ` | ELI5: ${safeEli5}` : ""} — Click or press Enter for full utility reference">` +
        `<code${attrs}>${codeInner}</code>` +
        `<span class="fn-annotation-badge" aria-hidden="true">𝑓(x)</span>` +
        `</span>`
      );
    }
  );

  return annotated.replace(/__PRE_BLOCK_(\d+)__/g, (_, idx) => preBlocks[Number(idx)] || "");
}

/**
 * Open any collapsible <details> ancestor(s) containing the target section ID and scroll into view.
 */
export function openGuideSectionById(
  containerEl,
  targetId,
  { onAfterToggle, scroll = true } = {}
) {
  if (!targetId) return null;
  const doc =
    containerEl?.ownerDocument ||
    (typeof document !== "undefined" ? document : null);
  const targetEl =
    doc?.getElementById?.(targetId) ||
    containerEl?.querySelector?.(`[data-section-id="${targetId}"]`) ||
    null;
  if (!targetEl) return null;

  let cur = targetEl;
  const openedDetails = [];
  while (cur && cur !== containerEl) {
    if (cur.tagName?.toUpperCase?.() === "DETAILS" && !cur.open) {
      cur.open = true;
      openedDetails.push(cur);
    }
    cur = cur.parentElement || cur.parentNode || null;
  }
  for (const d of openedDetails) {
    if (typeof onAfterToggle === "function") {
      onAfterToggle(d);
    }
  }
  if (scroll) {
    targetEl.scrollIntoView?.({ behavior: "smooth", block: "start" });
  }
  return targetEl;
}

/**
 * Hydrate collapsible guide sections (<details class="guide-section-details">),
 * bind the Reading Pace toolbar buttons ("Pace 1-by-1", "Expand All", "Collapse All"),
 * append "Continue to Next Section →" buttons at the bottom of each section,
 * and refresh Mermaid/Canvas layouts whenever a collapsed section is opened.
 */
export function mountCollapsibleGuideSections(
  containerEl,
  { onAfterToggle } = {}
) {
  if (!containerEl || typeof containerEl.querySelectorAll !== "function") return 0;

  const topDetails = Array.from(
    containerEl.querySelectorAll("details.guide-section-details")
  );
  if (!topDetails.length) return 0;

  const allDetails = Array.from(
    containerEl.querySelectorAll(
      "details.guide-section-details, details.guide-subsection-details"
    )
  );
  const countEl = containerEl.querySelector?.("[data-pace-count]") || null;
  const doc =
    containerEl.ownerDocument ||
    (typeof document !== "undefined" ? document : null);

  const updatePaceCounter = () => {
    if (!countEl) return;
    const openCount = topDetails.filter((d) => Boolean(d.open)).length;
    countEl.textContent = `${openCount} of ${topDetails.length} sections expanded`;
  };

  // Append a "Continue to Next Section →" button at the end of each section (except the last)
  topDetails.forEach((detailsEl, idx) => {
    if (idx >= topDetails.length - 1) return;
    if (detailsEl.querySelector?.('[data-component="guide-section-step-footer"]')) return;
    const nextDetails = topDetails[idx + 1];
    const nextSummary = nextDetails?.querySelector?.("summary");
    const nextTitle =
      nextSummary?.getAttribute?.("data-section-title") ||
      cleanHeadingPlainText(nextSummary?.textContent || `Section ${idx + 2}`);
    const shortNext =
      nextTitle.length > 68 ? `${nextTitle.slice(0, 65)}…` : nextTitle;

    if (doc && typeof doc.createElement === "function" && typeof detailsEl.appendChild === "function") {
      const footer = doc.createElement("div");
      footer.className = "guide-section-step-footer";
      footer.setAttribute("data-component", "guide-section-step-footer");
      footer.innerHTML =
        `<span class="muted-small">Finished Section ${idx + 1} of ${topDetails.length}?</span>` +
        `<button type="button" class="btn btn-primary guide-next-section-btn" data-open-next-section="${idx + 1}">` +
        `Continue to ${escapeAttr(shortNext)} →` +
        `</button>`;
      detailsEl.appendChild(footer);
    }
  });

  for (const btn of containerEl.querySelectorAll("[data-open-next-section]")) {
    btn.addEventListener?.("click", (e) => {
      e.preventDefault?.();
      const nextIdx = Number(
        btn.dataset?.openNextSection ?? btn.getAttribute?.("data-open-next-section")
      );
      const nextDetails = topDetails[nextIdx];
      if (!nextDetails) return;
      nextDetails.open = true;
      updatePaceCounter();
      if (typeof onAfterToggle === "function") {
        onAfterToggle(nextDetails);
      }
      nextDetails.scrollIntoView?.({ behavior: "smooth", block: "start" });
    });
  }

  for (const btn of containerEl.querySelectorAll("[data-pace-action]")) {
    btn.addEventListener?.("click", (e) => {
      e.preventDefault?.();
      const action =
        btn.dataset?.paceAction || btn.getAttribute?.("data-pace-action") || "";
      if (action === "expand-all") {
        for (const d of allDetails) {
          const wasClosed = !d.open;
          d.open = true;
          if (wasClosed && typeof onAfterToggle === "function") {
            onAfterToggle(d);
          }
        }
      } else if (action === "collapse-all") {
        for (const d of topDetails) {
          d.open = false;
        }
      } else if (action === "step-first") {
        topDetails.forEach((d, idx) => {
          d.open = idx === 0;
        });
        if (topDetails[0] && typeof onAfterToggle === "function") {
          onAfterToggle(topDetails[0]);
        }
      }
      updatePaceCounter();
    });
  }

  for (const d of allDetails) {
    d.addEventListener?.("toggle", () => {
      updatePaceCounter();
      if (d.open && typeof onAfterToggle === "function") {
        onAfterToggle(d);
      }
    });
  }

  updatePaceCounter();
  return topDetails.length;
}



/**
 * Composable Markdown-to-HTML renderer powered by CDN `marked` (GFM) and
 * `dompurify`, styled with `github-markdown-css`, and enhanced with inline
 * filament hex-color swatch dots (`#RRGGBB`).
 */

import { marked } from "marked";
import DOMPurify from "dompurify";

const HEX_CODE_TAG_RE = /<code>(#[0-9A-Fa-f]{6})<\/code>/g;
const YAML_FRONTMATTER_RE = /^---\r?\n[\s\S]*?\r?\n---\r?\n+/;
const MERMAID_PRE_RE =
  /<pre(?:\s+class="md-code-block")?(?:\s+data-lang="mermaid")?>\s*<code(?:\s+class="language-mermaid")?>([\s\S]*?)<\/code>\s*<\/pre>/gi;
const CONTRAPTION_SIM_PRE_RE =
  /<pre(?:\s+class="md-code-block")?(?:\s+data-lang="contraption-sim")?>\s*<code(?:\s+class="language-contraption-sim")?>([\s\S]*?)<\/code>\s*<\/pre>/gi;

export function stripYamlFrontmatter(markdownText) {
  return String(markdownText || "").replace(YAML_FRONTMATTER_RE, "");
}
const ORGANIC_LAB_PRE_RE =
  /<pre(?:\s+class="md-code-block")?(?:\s+data-lang="organic-lab")?>\s*<code(?:\s+class="language-organic-lab")?>([\s\S]*?)<\/code>\s*<\/pre>/gi;
const WASTAGE_LAB_PRE_RE =
  /<pre(?:\s+class="md-code-block")?(?:\s+data-lang="wastage-lab")?>\s*<code(?:\s+class="language-wastage-lab")?>([\s\S]*?)<\/code>\s*<\/pre>/gi;

function unescapeHtmlEntities(str) {
  return String(str || "")
    .replaceAll("&lt;", "<")
    .replaceAll("&gt;", ">")
    .replaceAll("&quot;", '"')
    .replaceAll("&#39;", "'")
    .replaceAll("&amp;", "&");
}

function escapeAttrValue(str) {
  return String(str || "")
    .replaceAll("&", "&amp;")
    .replaceAll('"', "&quot;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}

export function decorateHexColorChips(html) {
  return String(html || "").replace(
    HEX_CODE_TAG_RE,
    (_, hex) =>
      `<span class="md-color-chip" data-component="color-chip" data-color-hex="${hex.toUpperCase()}"><span class="md-color-dot" style="background:${hex.toUpperCase()}"></span><code>${hex.toUpperCase()}</code></span>`
  );
}

/**
 * Sanitize Mermaid v11 flowchart/diagram source so quoted node labels never
 * trigger Mermaid v11's "Unsupported markdown: list" error or render literal "\n".
 */
export function sanitizeMermaidSource(rawGraph) {
  return String(rawGraph || "")
    .replace(/\\n/g, "<br/>")
    .replace(/<->/g, "↔")
    .replace(/(["']|<br\s*\/?>)\s*(\d+)\.\s+/gi, "$1($2) ")
    .replace(/(["']|<br\s*\/?>)\s*[+*]\s+/gi, "$1• ")
    .replace(/(["']|<br\s*\/?>)\s*-\s+(?=[A-Za-z0-9])/gi, "$1• ");
}

const LATEX_SYMBOL_MAP = [
  [/\\left\s*([()[\]|])/g, "$1"],
  [/\\right\s*([()[\]|])/g, "$1"],
  [/\\lceil/g, "⌈"],
  [/\\rceil/g, "⌉"],
  [/\\lfloor/g, "⌊"],
  [/\\rfloor/g, "⌋"],
  [/\\text\{([^{}]*)\}/g, "$1"],
  [/\\mathrm\{([^{}]*)\}/g, "$1"],
  [/\\mathbf\{([^{}]*)\}/g, "<strong>$1</strong>"],
  [/\\sqrt\{([^{}]*)\}/g, "√($1)"],
  [/\\frac\{([^{}]*)\}\{([^{}]*)\}/g, "($1) / ($2)"],
  [/\\frac\{([^{}]*)\}\{([^{}]*)\}/g, "($1) / ($2)"],
  [/\^\\circ/g, "°"],
  [/\^\{\\circ\}/g, "°"],
  [/\\circ/g, "°"],
  [/\\rho/g, "ρ"],
  [/\\theta/g, "θ"],
  [/\\varphi/g, "φ"],
  [/\\phi/g, "φ"],
  [/\\pi/g, "π"],
  [/\\sigma/g, "σ"],
  [/\\tau/g, "τ"],
  [/\\nu/g, "ν"],
  [/\\kappa/g, "κ"],
  [/\\alpha/g, "α"],
  [/\\beta/g, "β"],
  [/\\gamma/g, "γ"],
  [/\\Delta/g, "Δ"],
  [/\\cdot/g, "·"],
  [/\\times/g, "×"],
  [/\\leq?/g, "≤"],
  [/\\geq?/g, "≥"],
  [/\\approx/g, "≈"],
  [/\\propto/g, "∝"],
  [/\\to/g, "→"],
  [/\\pm/g, "±"],
  [/\\quad/g, "   "],
  [/\\,/g, " "],
  [/\\(cos|sin|tan|cosh|sinh|exp|ln|log|max|min)\b/g, "$1"],
  [/\^\{([^{}]+)\}/g, "<sup>$1</sup>"],
  [/\^([0-9a-zA-Z+-])/g, "<sup>$1</sup>"],
  [/_\{([^{}]+)\}/g, "<sub>$1</sub>"],
  [/_([0-9a-zA-Zθρφ])/g, "<sub>$1</sub>"],
];

export function formatLatexMathToHtml(tex) {
  let out = String(tex || "").trim();
  for (const [re, rep] of LATEX_SYMBOL_MAP) {
    out = out.replace(re, rep);
  }
  return out;
}

let cachedKatex = null;

function renderKatexOrFallback(rawTex, displayMode = false) {
  const tex = String(rawTex || "").trim();
  if (cachedKatex && typeof cachedKatex.renderToString === "function") {
    try {
      return cachedKatex.renderToString(tex, {
        displayMode: Boolean(displayMode),
        throwOnError: false,
        strict: false,
        output: "htmlAndMathml",
      });
    } catch {
      // Fall back to clean Unicode math below
    }
  }
  const fallback = formatLatexMathToHtml(tex);
  return displayMode ? `<code>${fallback}</code>` : fallback;
}

export function decorateMathExpressions(html) {
  const src = String(html || "");
  if (!src || !src.includes("$")) return src;
  const protectedBlocks = [];
  const masked = src.replace(
    /<(pre|code|script|style)\b[^>]*>[\s\S]*?<\/\1>/gi,
    (m) => {
      const token = `__MATH_SKIP_${protectedBlocks.length}__`;
      protectedBlocks.push(m);
      return token;
    }
  );
  const withDisplay = masked.replace(/\$\$([\s\S]+?)\$\$/g, (_, expr) => {
    const rawTex = unescapeHtmlEntities(expr).trim();
    const isRendered = Boolean(cachedKatex && typeof cachedKatex.renderToString === "function");
    return (
      `<div class="md-math-block" data-component="math-block" data-math-display="true" data-math-rendered="${isRendered}" data-math-tex="${escapeAttrValue(rawTex)}">` +
      `${renderKatexOrFallback(rawTex, true)}` +
      `</div>`
    );
  });
  const withInline = withDisplay.replace(
    /(^|[^$\\])\$([^$\n<>]+?)\$/g,
    (full, prefix, expr) => {
      if (/^\d/.test(expr.trim())) return full;
      const rawTex = unescapeHtmlEntities(expr).trim();
      const isRendered = Boolean(cachedKatex && typeof cachedKatex.renderToString === "function");
      return (
        `${prefix}<span class="md-math-inline" data-component="math-inline" data-math-display="false" data-math-rendered="${isRendered}" data-math-tex="${escapeAttrValue(rawTex)}">` +
        `${renderKatexOrFallback(rawTex, false)}` +
        `</span>`
      );
    }
  );
  return withInline.replace(
    /__MATH_SKIP_(\d+)__/g,
    (_, idx) => protectedBlocks[Number(idx)] || ""
  );
}

/**
 * Extract $$...$$ and $...$ math expressions before marked.parse() so CommonMark
 * never mangles LaTeX underscores (e.g. n_1, n_2) into <em> tags or strips \left|.
 */
function extractPreMarkdownMathTokens(markdownSrc) {
  const codeProtections = [];
  const mathTokens = [];

  // 1. Temporarily mask fenced code blocks and inline code spans
  const codeMasked = String(markdownSrc || "")
    .replace(/```[\s\S]*?```/g, (m) => {
      const tok = `@@CODE_FENCE_${codeProtections.length}@@`;
      codeProtections.push(m);
      return tok;
    })
    .replace(/`[^`\n]+`/g, (m) => {
      const tok = `@@CODE_FENCE_${codeProtections.length}@@`;
      codeProtections.push(m);
      return tok;
    });

  // 2. Extract display math $$...$$ and inline math $...$
  const displayExtracted = codeMasked.replace(/\$\$([\s\S]+?)\$\$/g, (_, expr) => {
    const idx = mathTokens.length;
    mathTokens.push({ rawTex: String(expr || "").trim(), displayMode: true });
    return `@@MATH_TOKEN_${idx}@@`;
  });

  const inlineExtracted = displayExtracted.replace(
    /(^|[^$\\])\$([^$\n]+?)\$/g,
    (full, prefix, expr) => {
      if (/^\d/.test(expr.trim())) return full;
      const idx = mathTokens.length;
      mathTokens.push({ rawTex: String(expr || "").trim(), displayMode: false });
      return `${prefix}@@MATH_TOKEN_${idx}@@`;
    }
  );

  // 3. Restore fenced and inline code blocks for marked.parse()
  const restoredForMarked = inlineExtracted.replace(
    /@@CODE_FENCE_(\d+)@@/g,
    (_, idx) => codeProtections[Number(idx)] || ""
  );

  return { restoredForMarked, mathTokens };
}

function restoreMathTokensInHtml(html, mathTokens) {
  if (!mathTokens || !mathTokens.length) return html;
  return String(html || "").replace(/@@MATH_TOKEN_(\d+)@@/g, (_, idx) => {
    const item = mathTokens[Number(idx)];
    if (!item) return "";
    const isRendered = Boolean(cachedKatex && typeof cachedKatex.renderToString === "function");
    const safeAttr = escapeAttrValue(item.rawTex);
    const body = renderKatexOrFallback(item.rawTex, item.displayMode);
    if (item.displayMode) {
      return `<div class="md-math-block" data-component="math-block" data-math-display="true" data-math-rendered="${isRendered}" data-math-tex="${safeAttr}">${body}</div>`;
    }
    return `<span class="md-math-inline" data-component="math-inline" data-math-display="false" data-math-rendered="${isRendered}" data-math-tex="${safeAttr}">${body}</span>`;
  });
}

export function decorateMermaidBlocks(html) {
  let idx = 0;
  return String(html || "").replace(MERMAID_PRE_RE, (full, innerCode) => {
    const isMermaid =
      /language-mermaid/i.test(full) || /data-lang="mermaid"/i.test(full);
    if (!isMermaid) return full;
    idx += 1;
    const rawGraph = sanitizeMermaidSource(unescapeHtmlEntities(innerCode).trim());
    const safeAttr = escapeAttrValue(rawGraph);
    const safeInner = escapeAttrValue(rawGraph);
    return (
      `<div class="mermaid-diagram-card" data-component="mermaid-diagram" data-diagram-idx="${idx}" data-diagram-rendered="false" data-mermaid-source="${safeAttr}">` +
      `<div class="mermaid-diagram-header" data-component="mermaid-header"><span class="designer-kicker">◈ Interactive Architecture &amp; Engineering Diagram #${idx}</span><span class="mono-tag">Mermaid SVG</span></div>` +
      `<pre class="mermaid" data-mermaid-graph="true">${safeInner}</pre>` +
      `</div>`
    );
  });
}

export function decorateOrganicLabBlocks(html) {
  return String(html || "").replace(ORGANIC_LAB_PRE_RE, (full, innerCode) => {
    const isLab =
      /language-organic-lab/i.test(full) || /data-lang="organic-lab"/i.test(full);
    if (!isLab) return full;
    const raw = unescapeHtmlEntities(innerCode).trim();
    const m = raw.match(/lab\s*:\s*([A-Za-z0-9_-]+)/i);
    const labId = m ? m[1].trim() : raw.split(/\s+/)[0] || "morph-vs-boxy";
    const safeId = escapeAttrValue(labId);
    return (
      `<div class="organic-lab-card" data-component="organic-lab" data-lab-id="${safeId}" data-lab-mounted="false">` +
      `<div class="organic-lab-header"><span class="designer-kicker">🌿 Interactive Natural Curves &amp; Math Playground (${safeId})</span></div>` +
      `</div>`
    );
  });
}

export function decorateWastageLabBlocks(html) {
  return String(html || "").replace(WASTAGE_LAB_PRE_RE, (full, innerCode) => {
    const isLab =
      /language-wastage-lab/i.test(full) || /data-lang="wastage-lab"/i.test(full);
    if (!isLab) return full;
    const raw = unescapeHtmlEntities(innerCode).trim();
    const m = raw.match(/lab\s*:\s*([A-Za-z0-9_-]+)/i);
    const labId = m ? m[1].trim() : raw.split(/\s+/)[0] || "scad-3mf-auditor";
    const safeId = escapeAttrValue(labId);
    return (
      `<div class="wastage-lab-card" data-component="wastage-lab" data-lab-id="${safeId}" data-lab-mounted="false">` +
      `<div class="wastage-lab-header"><span class="designer-kicker">🧪 Loading Interactive .SCAD / .3MF Filament Wastage Analyzer…</span></div>` +
      `</div>`
    );
  });
}

export function decorateContraptionSimBlocks(html) {
  let idx = 0;
  return String(html || "").replace(CONTRAPTION_SIM_PRE_RE, (full, innerCode) => {
    const isSim =
      /language-contraption-sim/i.test(full) || /data-lang="contraption-sim"/i.test(full);
    if (!isSim) return full;
    idx += 1;
    const rawJson = unescapeHtmlEntities(innerCode).trim() || "{}";
    const safeCfg = escapeAttrValue(rawJson);
    return (
      `<div class="contraption-sim-card" data-component="contraption-sim" data-sim-idx="${idx}" data-sim-rendered="false" data-sim-config="${safeCfg}">` +
      `<div class="contraption-sim-header"><span class="designer-kicker">⚙ Loading Interactive 3D + Hydraulic X-Ray Contraption Simulator…</span></div>` +
      `</div>`
    );
  });
}

export function renderMarkdownToHtml(markdownText) {
  const src = stripYamlFrontmatter(markdownText).trim();
  if (!src) return "";
  const { restoredForMarked, mathTokens } = extractPreMarkdownMathTokens(src);
  const rawHtml = marked.parse(restoredForMarked, { gfm: true, breaks: false });
  const safeHtml =
    typeof DOMPurify?.sanitize === "function" ? DOMPurify.sanitize(rawHtml) : rawHtml;
  const decorated = decorateMathExpressions(
    decorateContraptionSimBlocks(
      decorateWastageLabBlocks(
        decorateOrganicLabBlocks(decorateMermaidBlocks(decorateHexColorChips(safeHtml)))
      )
    )
  );
  return restoreMathTokensInHtml(decorated, mathTokens);
}

const KATEX_CSS_URL = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css";
const KATEX_ESM_URL = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.mjs";

function ensureKatexStylesheet(doc) {
  if (!doc || !doc.head || typeof doc.createElement !== "function") return;
  if (doc.querySelector?.('link[href*="katex"]')) return;
  const link = doc.createElement("link");
  link.rel = "stylesheet";
  link.href = KATEX_CSS_URL;
  link.crossOrigin = "anonymous";
  doc.head.appendChild(link);
}

async function loadKatexModule() {
  if (cachedKatex) return cachedKatex;
  if (typeof globalThis !== "undefined" && globalThis.katex) {
    cachedKatex = globalThis.katex;
    return cachedKatex;
  }
  try {
    const mod = await import("katex");
    cachedKatex = mod.default || mod.katex || mod;
    return cachedKatex;
  } catch {
    try {
      const mod = await import(KATEX_ESM_URL);
      cachedKatex = mod.default || mod.katex || mod;
      return cachedKatex;
    } catch {
      return null;
    }
  }
}

export async function renderMathEquations(
  container = typeof document !== "undefined" ? document : null
) {
  if (!container || typeof container.querySelectorAll !== "function") return 0;
  const nodes = Array.from(
    container.querySelectorAll(
      '[data-component="math-block"], [data-component="math-inline"]'
    )
  );
  if (!nodes.length) return 0;

  const doc =
    container.ownerDocument ||
    (typeof document !== "undefined" ? document : null);
  ensureKatexStylesheet(doc);

  const katex = await loadKatexModule();
  if (!katex || typeof katex.renderToString !== "function") return 0;

  let renderedCount = 0;
  for (const node of nodes) {
    const rawTex = (
      node.dataset?.mathTex ||
      node.getAttribute?.("data-math-tex") ||
      node.textContent ||
      ""
    ).trim();
    if (!rawTex) continue;
    const isDisplay =
      (node.dataset?.mathDisplay || node.getAttribute?.("data-math-display")) === "true" ||
      node.getAttribute?.("data-component") === "math-block";
    try {
      node.innerHTML = katex.renderToString(rawTex, {
        displayMode: isDisplay,
        throwOnError: false,
        strict: false,
        output: "htmlAndMathml",
      });
      node.setAttribute?.("data-math-rendered", "true");
      renderedCount += 1;
    } catch {
      // Keep fallback math HTML intact
    }
  }
  return renderedCount;
}

let cachedMermaid = null;

async function loadMermaidModule() {
  if (cachedMermaid) return cachedMermaid;
  if (typeof globalThis !== "undefined" && globalThis.mermaid) {
    cachedMermaid = globalThis.mermaid;
    return cachedMermaid;
  }
  try {
    const mod = await import("mermaid");
    cachedMermaid = mod.default || mod.mermaid || mod;
    return cachedMermaid;
  } catch {
    try {
      const mod = await import(
        "https://cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.esm.min.mjs"
      );
      cachedMermaid = mod.default || mod.mermaid || mod;
      return cachedMermaid;
    } catch {
      return null;
    }
  }
}

export async function renderMermaidDiagrams(
  container = typeof document !== "undefined" ? document : null,
  theme = null
) {
  if (!container || typeof container.querySelectorAll !== "function") return 0;
  const cards = Array.from(
    container.querySelectorAll('[data-component="mermaid-diagram"]')
  );
  if (!cards.length) return 0;

  const doc =
    container.ownerDocument ||
    (typeof document !== "undefined" ? document : null);
  const resolvedTheme =
    theme ||
    doc?.documentElement?.getAttribute?.("data-theme") ||
    doc?.body?.getAttribute?.("data-theme") ||
    "dark";
  const mermaidTheme = resolvedTheme === "light" ? "default" : "dark";

  const mermaid = await loadMermaidModule();
  if (!mermaid) return 0;

  try {
    mermaid.initialize?.({
      startOnLoad: false,
      theme: mermaidTheme,
      securityLevel: "loose",
      fontFamily:
        'Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
    });

    const nodes = [];
    for (const card of cards) {
      const rawSource =
        card.dataset?.mermaidSource ||
        card.getAttribute?.("data-mermaid-source") ||
        "";
      const source = sanitizeMermaidSource(rawSource);
      const pre =
        card.querySelector?.("pre.mermaid") ||
        card.querySelector?.("[data-mermaid-graph]");
      if (pre && source) {
        pre.removeAttribute?.("data-processed");
        pre.textContent = source;
        nodes.push(pre);
      }
      card.setAttribute?.("data-diagram-rendered", "true");
      card.setAttribute?.("data-diagram-theme", mermaidTheme);
    }

    if (nodes.length && typeof mermaid.run === "function") {
      await mermaid.run({ nodes });
    }
    return cards.length;
  } catch {
    return 0;
  }
}


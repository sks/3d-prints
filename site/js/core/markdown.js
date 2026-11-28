/**
 * Composable Markdown-to-HTML renderer powered by CDN `marked` (GFM) and
 * `dompurify`, styled with `github-markdown-css`, and enhanced with inline
 * filament hex-color swatch dots (`#RRGGBB`).
 */

import { marked } from "marked";
import DOMPurify from "dompurify";

const HEX_CODE_TAG_RE = /<code>(#[0-9A-Fa-f]{6})<\/code>/g;
const MERMAID_PRE_RE =
  /<pre(?:\s+class="md-code-block")?(?:\s+data-lang="mermaid")?>\s*<code(?:\s+class="language-mermaid")?>([\s\S]*?)<\/code>\s*<\/pre>/gi;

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

export function decorateMermaidBlocks(html) {
  let idx = 0;
  return String(html || "").replace(MERMAID_PRE_RE, (full, innerCode) => {
    const isMermaid =
      /language-mermaid/i.test(full) || /data-lang="mermaid"/i.test(full);
    if (!isMermaid) return full;
    idx += 1;
    const rawGraph = unescapeHtmlEntities(innerCode).trim();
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

export function renderMarkdownToHtml(markdownText) {
  const src = String(markdownText || "").trim();
  if (!src) return "";
  const rawHtml = marked.parse(src, { gfm: true, breaks: false });
  const safeHtml =
    typeof DOMPurify?.sanitize === "function" ? DOMPurify.sanitize(rawHtml) : rawHtml;
  return decorateMermaidBlocks(decorateHexColorChips(safeHtml));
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
      const source =
        card.dataset?.mermaidSource ||
        card.getAttribute?.("data-mermaid-source") ||
        "";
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


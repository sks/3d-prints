/**
 * Composable Markdown-to-HTML renderer powered by CDN `marked` (GFM) and
 * `dompurify`, styled with `github-markdown-css`, and enhanced with inline
 * filament hex-color swatch dots (`#RRGGBB`).
 */

import { marked } from "marked";
import DOMPurify from "dompurify";

const HEX_CODE_TAG_RE = /<code>(#[0-9A-Fa-f]{6})<\/code>/g;

export function decorateHexColorChips(html) {
  return String(html || "").replace(
    HEX_CODE_TAG_RE,
    (_, hex) =>
      `<span class="md-color-chip"><span class="md-color-dot" style="background:${hex.toUpperCase()}"></span><code>${hex.toUpperCase()}</code></span>`
  );
}

export function renderMarkdownToHtml(markdownText) {
  const src = String(markdownText || "").trim();
  if (!src) return "";
  const rawHtml = marked.parse(src, { gfm: true, breaks: false });
  const safeHtml =
    typeof DOMPurify?.sanitize === "function" ? DOMPurify.sanitize(rawHtml) : rawHtml;
  return decorateHexColorChips(safeHtml);
}

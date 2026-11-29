/**
 * Guides & Interactive Technical Glossary UI Controller.
 *
 * Renders the self-paced 3D-printing blog curriculum, technical Markdown articles
 * with clickable glossary chips and 1-click "Open in 3D Viewer" model launchers,
 * and the searchable 52-term 3D-printing & OpenSCAD engineering glossary.
 */

import { escapeHtml } from "../../core/dom.js";
import {
  renderMarkdownToHtml,
  renderMathEquations,
  renderMermaidDiagrams,
} from "../../core/markdown.js";
import { renderContraptionSimulators } from "./contraption-animator.js";
import { mountOrganicMathLabs } from "./organic-math-interactive.js";
import { mountWastageAnalyzerLabs } from "./wastage-analyzer-interactive.js";
import {
  BLOG_GUIDES,
  GLOSSARY_CATEGORIES,
  GLOSSARY_TERMS,
  UTILITY_FUNCTION_ANNOTATIONS,
  annotateUtilityFunctionsInHtml,
  buildGlossaryTermDataAttrs,
  buildGuideDataAttrs,
  buildUtilityAnnotationDataAttrs,
  computeReadingProgress,
  extractGuideTableOfContents,
  filterGlossaryTerms,
  findAdjacentGuide,
  findGlossaryTermById,
  findGuideBySlug,
  findUtilityFunctionByName,
  findUtilityFunctionsInMarkdown,
  groupGuidesByTrack,
  mountCollapsibleGuideSections,
  openGuideSectionById,
  resolveUtilityAnnotationFromDataset,
} from "./guides-domain.js";

const STORAGE_KEY_READ_GUIDES = "3d_prints_read_guides_v1";

function loadReadGuidesFromStorage() {
  try {
    if (typeof localStorage === "undefined") return [];
    const raw = localStorage.getItem(STORAGE_KEY_READ_GUIDES);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function saveReadGuidesToStorage(slugs) {
  try {
    if (typeof localStorage !== "undefined") {
      localStorage.setItem(STORAGE_KEY_READ_GUIDES, JSON.stringify(slugs));
    }
  } catch {
    // Ignore storage quota errors in private browsing
  }
}

export function createGuidesController({
  dom,
  store,
  onSelectModelById,
  onOpenGuidesTab,
  onCloseGuidesTab,
  onSyncUrl,
  onSyncHash,
}) {
  let activeGuideSlug = BLOG_GUIDES[0]?.slug || "";
  let activeGlossaryCategory = "all";
  let glossaryQuery = "";
  let selectedGlossaryId = GLOSSARY_TERMS[0]?.id || "fdm";
  let readSlugs = loadReadGuidesFromStorage();

  function renderProgressHeader() {
    if (!dom.guidesProgressSummary) return;
    const prog = computeReadingProgress(readSlugs, BLOG_GUIDES);
    dom.guidesProgressSummary.innerHTML = `
      <span class="pill-ok">${prog.completed} / ${prog.total} Guides Read (${prog.percent}%)</span>
      <span class="muted-small">· ~${prog.totalMinutes} min self-paced curriculum · ${GLOSSARY_TERMS.length} technical glossary terms</span>
    `;
  }

  function renderGuidesTrackSidebar() {
    if (!dom.guidesTrackList) return;
    const tracks = groupGuidesByTrack(BLOG_GUIDES);
    const readSet = new Set(readSlugs);

    dom.guidesTrackList.innerHTML = tracks
      .map(
        (track) => `
        <div class="guide-track-group" data-component="guide-track" data-track-id="${escapeHtml(track.id)}" data-track-badge="${escapeHtml(track.badge)}">
          <div class="guide-track-header">
            <span class="guide-track-title">${escapeHtml(track.label)}</span>
            <span class="badge">${escapeHtml(track.badge)}</span>
          </div>
          <p class="guide-track-desc muted-small">${escapeHtml(track.description)}</p>
          <div class="guide-cards-col">
            ${track.guides
              .map((g) => {
                const isActive = g.slug === activeGuideSlug;
                const isRead = readSet.has(g.slug);
                return `
                  <button
                    type="button"
                    class="guide-nav-card ${isActive ? "active" : ""} ${isRead ? "is-read" : ""}"
                    ${buildGuideDataAttrs(g)}
                    data-guide-active="${String(isActive)}"
                    data-guide-read="${String(isRead)}"
                  >
                    <div class="guide-nav-top">
                      <span class="guide-num-pill">Guide #${g.number}</span>
                      <span class="guide-level-tag">${escapeHtml(g.level)} · ${g.reading_minutes} min</span>
                      ${isRead ? '<span class="guide-read-check" title="Completed">✓ Read</span>' : ""}
                    </div>
                    <strong class="guide-nav-title">${escapeHtml(g.title)}</strong>
                  </button>
                `;
              })
              .join("")}
          </div>
        </div>
      `
      )
      .join("");

    for (const btn of dom.guidesTrackList.querySelectorAll("[data-guide-slug]")) {
      btn.addEventListener("click", () => {
        const slug = btn.dataset?.guideSlug || btn.getAttribute?.("data-guide-slug");
        if (slug) selectGuide(slug);
      });
    }
  }

  function renderActiveGuideArticle() {
    const guide = findGuideBySlug(activeGuideSlug, BLOG_GUIDES);
    if (!guide || !dom.guideArticleBody) return;

    const isRead = readSlugs.includes(guide.slug);
    const prevGuide = findAdjacentGuide(guide.slug, -1, BLOG_GUIDES);
    const nextGuide = findAdjacentGuide(guide.slug, 1, BLOG_GUIDES);

    if (dom.guideActiveKicker) {
      dom.guideActiveKicker.textContent = `Guide #${guide.number} of ${BLOG_GUIDES.length} · ${guide.level} · ~${guide.reading_minutes} min read`;
    }
    if (dom.guideActiveTitle) {
      dom.guideActiveTitle.textContent = guide.title;
    }
    if (dom.guideActiveSubtitle) {
      dom.guideActiveSubtitle.textContent = guide.subtitle;
    }
    if (dom.guideMarkReadBtn) {
      dom.guideMarkReadBtn.textContent = isRead ? "✓ Completed (Mark Unread)" : "✓ Mark Guide as Read";
    }
    if (dom.guideStandaloneLink) {
      dom.guideStandaloneLink.href = `./guides/${guide.slug}.html`;
      dom.guideStandaloneLink.setAttribute?.("data-guide-slug", guide.slug);
      dom.guideStandaloneLink.title = `Open standalone SEO blog page: guides/${guide.slug}.html`;
    }

    dom.guideArticleBody.setAttribute?.("data-component", "blog-guide-article");
    dom.guideArticleBody.setAttribute?.("data-guide-slug", guide.slug);
    dom.guideArticleBody.setAttribute?.("data-guide-number", String(guide.number));
    dom.guideArticleBody.setAttribute?.("data-guide-track", guide.track_id || "");
    dom.guideArticleBody.setAttribute?.("data-guide-level", guide.level || "");
    dom.guideArticleBody.setAttribute?.("data-guide-reading-minutes", String(guide.reading_minutes || 8));
    dom.guideArticleBody.setAttribute?.("data-guide-doc-path", guide.doc_path || "");

    // Render linked example models bar so starters can jump straight to the 3D CAD viewer
    if (dom.guideExampleModelsBar) {
      const examples = guide.example_models || [];
      dom.guideExampleModelsBar.innerHTML = examples.length
        ? `<span class="muted-small">Real-World 3D Examples:</span>` +
          examples
            .map(
              (mId) => `
              <button
                type="button"
                class="preset-chip guide-model-launch-chip"
                data-launch-model="${escapeHtml(mId)}"
                title="Load ${escapeHtml(mId)} in the interactive 3D CAD viewer"
              >
                ▶ Inspect <code>${escapeHtml(mId)}</code> in 3D
              </button>
            `
            )
            .join("")
        : "";

      for (const chip of dom.guideExampleModelsBar.querySelectorAll("[data-launch-model]")) {
        chip.addEventListener("click", () => {
          const mId = chip.dataset?.launchModel || chip.getAttribute?.("data-launch-model");
          if (mId && typeof onSelectModelById === "function") {
            onSelectModelById(mId);
          }
        });
      }
    }

    // Render clickable glossary term pills referenced in this guide
    if (dom.guideGlossaryPillsBar) {
      const termObjs = (guide.glossary_ids || [])
        .map((id) => findGlossaryTermById(id, GLOSSARY_TERMS))
        .filter(Boolean);

      dom.guideGlossaryPillsBar.innerHTML = termObjs.length
        ? `<span class="muted-small">Key Terms in This Guide (click to lookup in Glossary):</span>` +
          termObjs
            .map(
              (t) => `
              <button
                type="button"
                class="preset-chip guide-term-chip ${t.id === selectedGlossaryId ? "active" : ""}"
                data-lookup-term="${escapeHtml(t.id)}"
                ${buildGlossaryTermDataAttrs(t)}
              >
                📖 ${escapeHtml(t.term)}
              </button>
            `
            )
            .join("")
        : "";

      for (const chip of dom.guideGlossaryPillsBar.querySelectorAll("[data-lookup-term]")) {
        chip.addEventListener("click", () => {
          const tId = chip.dataset?.lookupTerm || chip.getAttribute?.("data-lookup-term");
          if (tId) selectGlossaryTerm(tId, { scrollIntoView: true });
        });
      }
    }

    // Render Table of Contents (TOC) jump links for SEO & fast navigation
    if (dom.guideTocBar) {
      const toc = extractGuideTableOfContents(guide.markdown);
      const h2Items = toc.filter((item) => item.level === 2);
      dom.guideTocBar.innerHTML = h2Items.length
        ? `<span class="muted-small">Table of Contents:</span>` +
          h2Items
            .map(
              (item) =>
                `<a class="preset-chip guide-toc-link" href="#${escapeHtml(item.id)}" data-toc-id="${escapeHtml(item.id)}">${escapeHtml(item.title)}</a>`
            )
            .join("")
        : "";

      for (const link of dom.guideTocBar.querySelectorAll("[data-toc-id]")) {
        link.addEventListener("click", (e) => {
          e.preventDefault();
          const targetId = link.dataset?.tocId || link.getAttribute?.("data-toc-id");
          openGuideSectionById(dom.guideArticleBody, targetId, {
            onAfterToggle: (detailsEl) => {
              renderMermaidDiagrams(detailsEl);
              renderMathEquations(detailsEl);
              if (typeof window !== "undefined") {
                window.dispatchEvent(new Event("resize"));
              }
            },
          });
        });
      }
    }

    // Render Utility Functions referenced in this guide (hover/focus for helper popover, click/Enter for modal)
    if (dom.guideUtilityFnsBar) {
      const usedFns = findUtilityFunctionsInMarkdown(guide.markdown, UTILITY_FUNCTION_ANNOTATIONS);
      dom.guideUtilityFnsBar.innerHTML = usedFns.length
        ? `<span class="muted-small">𝑓(x) Utility Functions in This Guide (hover/Tab for helper, click/Enter for modal):</span>` +
          usedFns
            .map(
              (fn) => `
              <span
                class="fn-annotation-chip"
                tabindex="0"
                role="button"
                aria-haspopup="dialog"
                ${buildUtilityAnnotationDataAttrs(fn)}
                title="${escapeHtml(fn.name)} (${escapeHtml(fn.library)}): ${escapeHtml(fn.short_summary)}"
              >
                <code>${escapeHtml(fn.name)}</code>
                <span class="fn-annotation-badge" aria-hidden="true">𝑓(x)</span>
              </span>
            `
            )
            .join("")
        : "";
    }

    const rawHtml = renderMarkdownToHtml(guide.markdown);
    dom.guideArticleBody.innerHTML = annotateUtilityFunctionsInHtml(
      rawHtml,
      UTILITY_FUNCTION_ANNOTATIONS
    );

    bindAnnotationChipsInContainer(dom.guideUtilityFnsBar);
    bindAnnotationChipsInContainer(dom.guideArticleBody);
    mountCollapsibleGuideSections(dom.guideArticleBody, {
      onAfterToggle: (detailsEl) => {
        renderMermaidDiagrams(detailsEl);
        renderMathEquations(detailsEl);
        if (typeof window !== "undefined") {
          window.dispatchEvent(new Event("resize"));
        }
      },
    });
    renderMermaidDiagrams(dom.guideArticleBody);
    renderMathEquations(dom.guideArticleBody);
    renderContraptionSimulators(dom.guideArticleBody);
    mountOrganicMathLabs(dom.guideArticleBody, { onSelectModelById });
    mountWastageAnalyzerLabs(dom.guideArticleBody);

    if (dom.guidePrevBtn && prevGuide) {
      dom.guidePrevBtn.textContent = `← Guide #${prevGuide.number}: ${prevGuide.title.split(":")[0]}`;
      dom.guidePrevBtn.dataset.targetSlug = prevGuide.slug;
    }
    if (dom.guideNextBtn && nextGuide) {
      dom.guideNextBtn.textContent = `Guide #${nextGuide.number}: ${nextGuide.title.split(":")[0]} →`;
      dom.guideNextBtn.dataset.targetSlug = nextGuide.slug;
    }
  }

  let activePopoverFnId = null;
  let popoverHideTimer = null;

  function clearPopoverHideTimer() {
    if (popoverHideTimer) {
      clearTimeout(popoverHideTimer);
      popoverHideTimer = null;
    }
  }

  function scheduleHideUtilityPopover(delayMs = 180) {
    clearPopoverHideTimer();
    popoverHideTimer = setTimeout(() => {
      hideUtilityPopover();
    }, delayMs);
  }

  function hideUtilityPopover() {
    clearPopoverHideTimer();
    activePopoverFnId = null;
    if (!dom.fnHelperPopover) return;
    dom.fnHelperPopover.classList.add("hidden");
    dom.fnHelperPopover.setAttribute?.("aria-hidden", "true");
    dom.fnHelperPopover.setAttribute?.("data-popover-state", "closed");
  }

  function showUtilityPopover(fnIdOrEl, anchorEl) {
    const fn = resolveUtilityAnnotationFromDataset(fnIdOrEl, UTILITY_FUNCTION_ANNOTATIONS);
    if (!fn || !dom.fnHelperPopover) return;
    clearPopoverHideTimer();
    activePopoverFnId = fn.id;
    dom.fnHelperPopover.setAttribute?.("data-popover-state", "open");
    dom.fnHelperPopover.setAttribute?.("data-active-fn-id", fn.id);
    dom.fnHelperPopover.setAttribute?.("data-active-fn-library", fn.library || "");

    dom.fnHelperPopover.innerHTML = `
      <div class="fn-popover-header">
        <div>
          <span class="designer-kicker">𝑓(x) ${escapeHtml(fn.kind)}</span>
          <div class="fn-popover-title"><code>${escapeHtml(fn.name)}</code></div>
        </div>
        <span class="mono-tag">${escapeHtml(fn.library)}</span>
      </div>
      <div class="fn-popover-prefix"><strong>Prefix:</strong> ${escapeHtml(fn.prefix_meaning)}</div>
      <pre class="fn-popover-sig"><code>${escapeHtml(fn.signature)}</code></pre>
      <p class="fn-popover-summary">${escapeHtml(fn.short_summary)}</p>
      ${
        fn.eli5
          ? `<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I'm 5):</strong> ${escapeHtml(fn.eli5)}</div>`
          : ""
      }
      <div class="fn-popover-footer">
        <button type="button" class="btn btn-primary fn-popover-modal-btn" data-open-fn-modal="${escapeHtml(fn.id)}">
          📖 Open Full Parameter &amp; Code Reference Modal (Enter)
        </button>
      </div>
    `;

    dom.fnHelperPopover.classList.remove("hidden");
    dom.fnHelperPopover.setAttribute?.("aria-hidden", "false");

    if (anchorEl && typeof anchorEl.getBoundingClientRect === "function" && typeof window !== "undefined") {
      const rect = anchorEl.getBoundingClientRect();
      const vw = window.innerWidth || 1280;
      const vh = window.innerHeight || 800;
      const popW = Math.min(440, vw - 24);
      let left = Math.max(12, Math.min(rect.left, vw - popW - 12));
      let top = rect.bottom + 8;
      if (top + 240 > vh && rect.top > 250) {
        top = Math.max(12, rect.top - 235);
      }
      if (dom.fnHelperPopover.style) {
        dom.fnHelperPopover.style.left = `${Math.round(left)}px`;
        dom.fnHelperPopover.style.top = `${Math.round(top)}px`;
      }
    }

    for (const btn of dom.fnHelperPopover.querySelectorAll?.("[data-open-fn-modal]") || []) {
      btn.addEventListener("click", () => {
        openUtilityFunctionModal(fn.id);
      });
    }
  }

  function openUtilityFunctionModal(fnIdOrEl) {
    const fn = resolveUtilityAnnotationFromDataset(fnIdOrEl, UTILITY_FUNCTION_ANNOTATIONS);
    if (!fn || !dom.utilityFnDialog) return;
    hideUtilityPopover();
    dom.utilityFnDialog.setAttribute?.("data-active-fn-id", fn.id);
    dom.utilityFnDialog.setAttribute?.("data-active-fn-library", fn.library || "");

    if (dom.utilityFnModalTitle) {
      dom.utilityFnModalTitle.textContent = `𝑓(x) ${fn.name} — ${fn.kind}`;
    }
    if (dom.utilityFnModalBody) {
      const paramsRows = (fn.parameters || [])
        .map(
          (p) => `
          <tr>
            <td class="param-name"><code>${escapeHtml(p.name)}</code></td>
            <td class="param-default"><code>${escapeHtml(p.default_val)}</code></td>
            <td>${escapeHtml(p.purpose)}</td>
          </tr>
        `
        )
        .join("");

      const modelButtons = (fn.example_models || [])
        .map(
          (mId) => `
          <button
            type="button"
            class="btn btn-secondary"
            data-modal-launch-model="${escapeHtml(mId)}"
          >
            ▶ Inspect <code>${escapeHtml(mId)}</code> in 3D Viewer
          </button>
        `
        )
        .join("");

      dom.utilityFnModalBody.innerHTML = `
        <div class="fn-modal-meta-grid">
          <div class="metric-box">
            <div class="m-label">Library Source File</div>
            <div class="m-val"><code>${escapeHtml(fn.library)}</code></div>
          </div>
          <div class="metric-box">
            <div class="m-label">Prefix &amp; Naming Convention</div>
            <div class="m-val">${escapeHtml(fn.prefix_meaning)}</div>
          </div>
        </div>

        <div class="fn-modal-section">
          <h4>Function / Module Signature</h4>
          <pre class="md-code-block"><code>${escapeHtml(fn.signature)}</code></pre>
        </div>

        <div class="fn-modal-section">
          <h4>What It Does &amp; Why It Exists</h4>
          ${
            fn.eli5
              ? `<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I'm 5):</strong> ${escapeHtml(fn.eli5)}</div>`
              : ""
          }
          <p class="fn-modal-lead"><strong>Technical Summary:</strong> ${escapeHtml(fn.short_summary)}</p>
          <p class="fn-modal-detail">${escapeHtml(fn.detailed_explanation)}</p>
        </div>

        ${
          paramsRows
            ? `<div class="fn-modal-section">
                <h4>Parameters &amp; Calibrated Defaults</h4>
                <div class="md-table-wrap">
                  <table class="md-table">
                    <thead>
                      <tr>
                        <th>Parameter</th>
                        <th>Default / Value</th>
                        <th>Engineering Purpose</th>
                      </tr>
                    </thead>
                    <tbody>${paramsRows}</tbody>
                  </table>
                </div>
              </div>`
            : ""
        }

        ${
          fn.code_example
            ? `<div class="fn-modal-section">
                <h4>Usage Example</h4>
                <pre class="md-code-block"><code>${escapeHtml(fn.code_example)}</code></pre>
              </div>`
            : ""
        }

        ${
          modelButtons
            ? `<div class="fn-modal-section">
                <h4>Real-World Catalog Models Using <code>${escapeHtml(fn.name)}</code></h4>
                <div class="download-group">${modelButtons}</div>
              </div>`
            : ""
        }
      `;

      for (const btn of dom.utilityFnModalBody.querySelectorAll?.("[data-modal-launch-model]") || []) {
        btn.addEventListener("click", () => {
          const mId = btn.dataset?.modalLaunchModel || btn.getAttribute?.("data-modal-launch-model");
          dom.utilityFnDialog?.close?.();
          if (mId && typeof onSelectModelById === "function") {
            onSelectModelById(mId);
          }
        });
      }
    }

    if (!dom.utilityFnDialog.open) {
      dom.utilityFnDialog.showModal?.();
    }
  }

  function bindAnnotationChipsInContainer(containerEl) {
    if (!containerEl || typeof containerEl.querySelectorAll !== "function") return;
    for (const chip of containerEl.querySelectorAll(".fn-annotation-chip[data-fn-id]")) {
      const fnId = chip.dataset?.fnId || chip.getAttribute?.("data-fn-id");
      if (!fnId) continue;

      chip.addEventListener("mouseenter", () => {
        showUtilityPopover(chip, chip);
      });
      chip.addEventListener("mouseleave", () => {
        scheduleHideUtilityPopover(200);
      });
      chip.addEventListener("focus", () => {
        showUtilityPopover(chip, chip);
      });
      chip.addEventListener("blur", () => {
        scheduleHideUtilityPopover(180);
      });
      chip.addEventListener("click", (e) => {
        e.preventDefault();
        e.stopPropagation?.();
        openUtilityFunctionModal(chip);
      });
      chip.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          e.stopPropagation?.();
          openUtilityFunctionModal(chip);
        } else if (e.key === "Escape") {
          hideUtilityPopover();
        }
      });
    }
  }

  function renderGlossaryCategoryChips() {
    if (!dom.glossaryCategoryBar) return;
    dom.glossaryCategoryBar.innerHTML = GLOSSARY_CATEGORIES.map(
      (cat) => `
        <button
          type="button"
          class="cat-chip ${cat.id === activeGlossaryCategory ? "active" : ""}"
          data-glossary-cat="${escapeHtml(cat.id)}"
        >
          ${escapeHtml(cat.label)}
        </button>
      `
    ).join("");

    for (const btn of dom.glossaryCategoryBar.querySelectorAll("[data-glossary-cat]")) {
      btn.addEventListener("click", () => {
        activeGlossaryCategory = btn.dataset?.glossaryCat || "all";
        renderGlossaryCategoryChips();
        renderGlossaryList();
      });
    }
  }

  function renderSelectedGlossaryDetail(termObj) {
    if (!dom.glossaryDetailCard || !termObj) return;
    const catLabel =
      GLOSSARY_CATEGORIES.find((c) => c.id === termObj.category)?.label || termObj.category;
    const examples = termObj.example_models || [];

    dom.glossaryDetailCard.setAttribute?.("data-component", "glossary-inspector");
    dom.glossaryDetailCard.setAttribute?.("data-term-id", termObj.id);
    dom.glossaryDetailCard.setAttribute?.("data-term-category", termObj.category || "");
    dom.glossaryDetailCard.setAttribute?.("data-term-level", termObj.level || "");

    dom.glossaryDetailCard.innerHTML = `
      <div class="glossary-detail-header">
        <div>
          <span class="designer-kicker">📖 Technical Glossary Inspector · ${escapeHtml(catLabel)}</span>
          <h4 class="glossary-detail-title">${escapeHtml(termObj.term)}</h4>
        </div>
        <span class="badge">${escapeHtml(termObj.level)}</span>
      </div>
      <p class="glossary-short-def"><strong>Technical Summary:</strong> ${escapeHtml(termObj.short_def)}</p>
      ${
        termObj.eli5
          ? `<div class="fn-eli5-box"><strong>💡 ELI5 (Explain Like I'm 5):</strong> ${escapeHtml(termObj.eli5)}</div>`
          : ""
      }
      <p class="glossary-tech-exp">${escapeHtml(termObj.technical_explanation)}</p>
      ${
        termObj.scad_primitive
          ? `<div class="glossary-code-row"><span class="muted-small">OpenSCAD / DFM Standard:</span> ${annotateUtilityFunctionsInHtml(
              `<code>${escapeHtml(termObj.scad_primitive)}</code>`,
              UTILITY_FUNCTION_ANNOTATIONS
            )}</div>`
          : ""
      }
      ${
        examples.length
          ? `<div class="glossary-examples-row">
              <span class="muted-small">See in 3D:</span>
              ${examples
                .map(
                  (mId) => `
                  <button
                    type="button"
                    class="preset-chip guide-model-launch-chip"
                    data-launch-model="${escapeHtml(mId)}"
                  >
                    ▶ <code>${escapeHtml(mId)}</code>
                  </button>
                `
                )
                .join("")}
            </div>`
          : ""
      }
    `;

    bindAnnotationChipsInContainer(dom.glossaryDetailCard);

    for (const chip of dom.glossaryDetailCard.querySelectorAll("[data-launch-model]")) {
      chip.addEventListener("click", () => {
        const mId = chip.dataset?.launchModel || chip.getAttribute?.("data-launch-model");
        if (mId && typeof onSelectModelById === "function") {
          onSelectModelById(mId);
        }
      });
    }
  }

  function renderGlossaryList() {
    if (!dom.glossaryListContainer) return;
    const filtered = filterGlossaryTerms(GLOSSARY_TERMS, {
      category: activeGlossaryCategory,
      query: glossaryQuery,
    });

    if (dom.glossaryCountBadge) {
      dom.glossaryCountBadge.textContent = `${filtered.length}`;
    }

    const activeTerm =
      findGlossaryTermById(selectedGlossaryId, filtered) ||
      filtered[0] ||
      findGlossaryTermById(selectedGlossaryId, GLOSSARY_TERMS);
    if (activeTerm) {
      renderSelectedGlossaryDetail(activeTerm);
    }

    if (!filtered.length) {
      dom.glossaryListContainer.innerHTML = `<div class="empty-state">No glossary terms match "${escapeHtml(
        glossaryQuery
      )}".</div>`;
      return;
    }

    dom.glossaryListContainer.innerHTML = filtered
      .map((t) => {
        const isSel = t.id === activeTerm?.id;
        return `
          <button
            type="button"
            class="glossary-item-card ${isSel ? "active" : ""}"
            ${buildGlossaryTermDataAttrs(t)}
            data-term-selected="${String(isSel)}"
          >
            <div class="glossary-item-top">
              <strong>${escapeHtml(t.term)}</strong>
              <span class="guide-level-tag">${escapeHtml(t.level)}</span>
            </div>
            <p class="muted-small">${escapeHtml(t.short_def)}</p>
          </button>
        `;
      })
      .join("");

    for (const item of dom.glossaryListContainer.querySelectorAll("[data-term-id]")) {
      item.addEventListener("click", () => {
        const tId = item.dataset?.termId || item.getAttribute?.("data-term-id");
        if (tId) selectGlossaryTerm(tId);
      });
    }
  }

  function selectGuide(slug) {
    const found = findGuideBySlug(slug, BLOG_GUIDES);
    if (!found) return;
    activeGuideSlug = found.slug;
    store?.setState?.({ activeGuideSlug, activeGlossaryTermId: selectedGlossaryId });
    store?.emit?.("telemetry:guide_view", { guide: found, source: "guides_studio" });
    renderGuidesTrackSidebar();
    renderActiveGuideArticle();
    onSyncHash?.({ guideSlug: activeGuideSlug, termId: selectedGlossaryId });
    onSyncUrl?.();
  }

  function selectGlossaryTerm(termId, { scrollIntoView = false } = {}) {
    const found = findGlossaryTermById(termId, GLOSSARY_TERMS);
    if (!found) return;
    selectedGlossaryId = found.id;
    store?.setState?.({ activeGuideSlug, activeGlossaryTermId: selectedGlossaryId });
    store?.emit?.("telemetry:glossary_lookup", {
      termId: found.id,
      category: found.category,
      source: "guides_studio",
    });
    if (activeGlossaryCategory !== "all" && activeGlossaryCategory !== found.category) {
      activeGlossaryCategory = "all";
      renderGlossaryCategoryChips();
    }
    renderGlossaryList();
    renderActiveGuideArticle();
    if (scrollIntoView) {
      dom.glossaryDetailCard?.scrollIntoView?.({ behavior: "smooth", block: "nearest" });
    }
    onSyncHash?.({ guideSlug: activeGuideSlug, termId: selectedGlossaryId });
    onSyncUrl?.();
  }

  function toggleMarkActiveGuideRead() {
    if (!activeGuideSlug) return;
    if (readSlugs.includes(activeGuideSlug)) {
      readSlugs = readSlugs.filter((s) => s !== activeGuideSlug);
    } else {
      readSlugs = [...readSlugs, activeGuideSlug];
    }
    saveReadGuidesToStorage(readSlugs);
    renderProgressHeader();
    renderGuidesTrackSidebar();
    renderActiveGuideArticle();
  }

  function bindEvents() {
    dom.openGuidesJumpBtn?.addEventListener("click", (e) => {
      // If openGuidesJumpBtn is an <a href="./guides/">, let the browser navigate directly to /guides/
      if (dom.openGuidesJumpBtn?.tagName === "A" && dom.openGuidesJumpBtn?.getAttribute?.("href")) {
        return;
      }
      e?.preventDefault?.();
      onOpenGuidesTab?.();
    });

    dom.glossarySearchInput?.addEventListener("input", () => {
      glossaryQuery = dom.glossarySearchInput.value || "";
      renderGlossaryList();
    });

    dom.guideMarkReadBtn?.addEventListener("click", () => {
      toggleMarkActiveGuideRead();
    });

    dom.guideBackToViewerBtn?.addEventListener("click", () => {
      onCloseGuidesTab?.();
    });

    dom.guideCopyLinkBtn?.addEventListener("click", async () => {
      const siteBase =
        store?.getState?.()?.catalog?.site_url ||
        (typeof window !== "undefined" && window.location
          ? `${window.location.origin}${window.location.pathname}`
          : "https://productionnotes.dev/3d-prints/");
      const cleanBase = String(siteBase).replace(/index\.html$/, "").replace(/\/?$/, "/");
      const directUrl = `${cleanBase}guides/${activeGuideSlug}.html`;
      try {
        if (typeof navigator !== "undefined" && navigator.clipboard) {
          await navigator.clipboard.writeText(directUrl);
        }
      } catch {
        // Ignore clipboard permission errors
      }
      if (dom.guideCopyLinkBtn) {
        const orig = dom.guideCopyLinkBtn.textContent;
        dom.guideCopyLinkBtn.textContent = "✓ Blog Link Copied!";
        setTimeout(() => {
          dom.guideCopyLinkBtn.textContent = orig;
        }, 1500);
      }
    });

    dom.guidePrevBtn?.addEventListener("click", () => {
      const target = dom.guidePrevBtn.dataset?.targetSlug;
      if (target) selectGuide(target);
    });

    dom.guideNextBtn?.addEventListener("click", () => {
      const target = dom.guideNextBtn.dataset?.targetSlug;
      if (target) selectGuide(target);
    });

    dom.fnHelperPopover?.addEventListener("mouseenter", () => {
      clearPopoverHideTimer();
    });
    dom.fnHelperPopover?.addEventListener("mouseleave", () => {
      scheduleHideUtilityPopover(160);
    });

    dom.utilityFnModalCloseBtn?.addEventListener("click", () => {
      dom.utilityFnDialog?.close?.();
    });
    dom.utilityFnDialog?.addEventListener("click", (e) => {
      if (e.target === dom.utilityFnDialog) {
        dom.utilityFnDialog.close?.();
      }
    });
  }

  function init({ initialGuideSlug = null, initialTermId = null } = {}) {
    if (initialGuideSlug) {
      const g = findGuideBySlug(initialGuideSlug, BLOG_GUIDES);
      if (g) activeGuideSlug = g.slug;
    }
    if (initialTermId) {
      const t = findGlossaryTermById(initialTermId, GLOSSARY_TERMS);
      if (t) selectedGlossaryId = t.id;
    }
    renderProgressHeader();
    renderGuidesTrackSidebar();
    renderGlossaryCategoryChips();
    renderGlossaryList();
    renderActiveGuideArticle();
  }

  return {
    init,
    bindEvents,
    selectGuide,
    selectGlossaryTerm,
    showUtilityPopover,
    hideUtilityPopover,
    openUtilityFunctionModal,
    getActiveGuideSlug: () => activeGuideSlug,
    getSelectedGlossaryId: () => selectedGlossaryId,
    getActivePopoverFnId: () => activePopoverFnId,
  };
}

/**
 * DDD OpenSCAD Component & Vitamin Explorer UI Controller.
 *
 * Renders filterable cards for reusable OpenSCAD bounded-context modules
 * (`lib/domains/*.scad`) and sourced hardware Value Objects (`vit_spec`),
 * with 1-click snippet copying (`Z = 0 Drop-In` vs. `BOSL2 attach()`) and
 * direct jump links to catalog models built with each component.
 */

import { escapeHtml } from "../../core/dom.js";
import {
  COMPONENT_DOMAINS,
  DEFAULT_DOMAIN_COMPONENTS,
  filterDomainComponents,
  normalizeComponentsPayload,
  resolveComponentSnippet,
} from "./components-domain.js";

export function createComponentsController({
  dom,
  onSelectModelById,
}) {
  let allComponents = normalizeComponentsPayload({ components: DEFAULT_DOMAIN_COMPONENTS });
  let activeDomain = "all";
  let searchQuery = "";
  let apiMode = "z0"; // "z0" | "bosl2"

  function setPayload(payload) {
    allComponents = normalizeComponentsPayload(payload);
    render();
  }

  function renderDomainChips() {
    if (!dom.componentsDomainBar) return;
    dom.componentsDomainBar.innerHTML = COMPONENT_DOMAINS.map((d) => {
      const count =
        d.id === "all"
          ? allComponents.length
          : allComponents.filter((c) => c.domain === d.id).length;
      const activeCls = d.id === activeDomain ? " active" : "";
      return `<button type="button" class="cat-chip${activeCls}" data-comp-domain="${escapeHtml(d.id)}">${escapeHtml(d.label)} <span class="tab-count">${count}</span></button>`;
    }).join("");

    dom.componentsDomainBar.querySelectorAll?.("[data-comp-domain]")?.forEach((btn) => {
      btn.addEventListener("click", () => {
        activeDomain = btn.dataset.compDomain || "all";
        render();
      });
    });
  }

  function renderCards() {
    const filtered = filterDomainComponents(allComponents, {
      domain: activeDomain,
      query: searchQuery,
    });

    if (dom.componentsCountBadge) {
      dom.componentsCountBadge.textContent = String(allComponents.length);
    }

    if (dom.componentsApiModeBtn) {
      dom.componentsApiModeBtn.textContent =
        apiMode === "bosl2"
          ? "🔗 API Style: BOSL2 attach()"
          : "⬇ API Style: Z = 0 Drop-In";
    }

    if (!dom.componentsGrid) return;

    if (!filtered.length) {
      dom.componentsGrid.innerHTML = `<div class="card"><p class="muted-small">No reusable OpenSCAD components matched "${escapeHtml(searchQuery)}".</p></div>`;
      return;
    }

    dom.componentsGrid.innerHTML = filtered
      .map((comp, idx) => {
        const snippet = resolveComponentSnippet(comp, apiMode);
        const aliasHtml = comp.legacy_alias
          ? `<span class="comp-alias-pill" title="100% backward-compatible facade alias">Facade: <code>${escapeHtml(comp.legacy_alias)}</code></span>`
          : "";
        const specHtml = comp.spec_badge
          ? `<span class="pill-ok">${escapeHtml(comp.spec_badge)}</span>`
          : "";
        const modelsList = (comp.used_by_models || []).slice(0, 5);
        const extraCount = Math.max(0, (comp.used_by_models || []).length - modelsList.length);
        const modelsHtml = modelsList.length
          ? `<div class="comp-models-strip">
              <span class="muted-small">Used in:</span>
              ${modelsList
                .map(
                  (m) =>
                    `<button type="button" class="share-pill" data-comp-model="${escapeHtml(m.id)}" title="Inspect ${escapeHtml(m.title)} in 3D Viewer">↗ ${escapeHtml(m.id)}</button>`
                )
                .join("")}
              ${extraCount > 0 ? `<span class="muted-small">+${extraCount} more</span>` : ""}
            </div>`
          : "";

        return `
          <article class="card comp-card" data-component-id="${escapeHtml(comp.id)}">
            <div class="comp-card-header">
              <div>
                <div class="comp-badge-row">
                  <span class="designer-kicker">${escapeHtml(comp.domain)}</span>
                  ${specHtml}
                  ${aliasHtml}
                </div>
                <h3 class="comp-title"><code>${escapeHtml(comp.id)}</code></h3>
                <span class="muted-small">${escapeHtml(comp.source_path)}</span>
              </div>
              <button type="button" class="btn btn-secondary comp-copy-btn" data-comp-copy-idx="${idx}">
                📋 Copy .SCAD
              </button>
            </div>
            <p class="comp-summary">${escapeHtml(comp.summary)}</p>
            <pre class="scad-pre comp-scad-pre"><code>${escapeHtml(snippet)}</code></pre>
            ${modelsHtml}
          </article>
        `;
      })
      .join("");

    dom.componentsGrid.querySelectorAll?.("[data-comp-copy-idx]")?.forEach((btn) => {
      btn.addEventListener("click", async () => {
        const comp = filtered[Number(btn.dataset.compCopyIdx)];
        if (!comp) return;
        const text = resolveComponentSnippet(comp, apiMode);
        if (typeof navigator !== "undefined" && navigator.clipboard) {
          await navigator.clipboard.writeText(text);
        }
        const orig = btn.textContent;
        btn.textContent = "✓ Copied!";
        setTimeout(() => {
          btn.textContent = orig;
        }, 1400);
      });
    });

    dom.componentsGrid.querySelectorAll?.("[data-comp-model]")?.forEach((btn) => {
      btn.addEventListener("click", () => {
        const modelId = btn.dataset.compModel;
        if (modelId && typeof onSelectModelById === "function") {
          onSelectModelById(modelId);
        }
      });
    });
  }

  function render() {
    renderDomainChips();
    renderCards();
  }

  function bindEvents() {
    dom.componentsSearchInput?.addEventListener("input", (e) => {
      searchQuery = e.target.value || "";
      renderCards();
    });
    dom.componentsApiModeBtn?.addEventListener("click", () => {
      apiMode = apiMode === "z0" ? "bosl2" : "z0";
      renderCards();
    });
  }

  function init(payload = null) {
    if (payload) {
      allComponents = normalizeComponentsPayload(payload);
    }
    bindEvents();
    render();
  }

  return {
    init,
    setPayload,
    render,
    getComponents: () => allComponents,
  };
}

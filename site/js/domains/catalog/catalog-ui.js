/**
 * Composable Catalog, Workspace & DFM Telemetry UI Controller.
 *
 * Renders the catalog sidebar, mobile navigation drawer, model hero bar,
 * variant selector pills, download action bar, multi-angle PNG filmstrip
 * and gallery, Lightbox modal, and DFM / OpenSCAD source tabs.
 */

import {
  applyTheme,
  bindCopyButton,
  escapeHtml,
  resolveInitialTheme,
  toggleTheme,
} from "../../core/dom.js";
import { renderMarkdownToHtml, renderMermaidDiagrams } from "../../core/markdown.js";
import {
  MECHANISM_DEFINITIONS,
  UTILITY_DEFINITIONS,
  buildActiveModelMetaPills,
  buildDfmMetricBoxes,
  buildHudSpecViewModel,
  buildModelCardMeta,
  buildSocialShareSpecs,
  buildVariantDownloadSpecs,
  extractCatalogFilterOptions,
  extractOpticalShowcasePair,
  filterCatalogModels,
  findAdjacentModel,
  findModelById,
  formatModelUpdatedBadge,
  getCatalogCollections,
  groupCustomizerParams,
  groupModelsByCategory,
  resolveDfmAdvisoryNote,
  resolveModelRealLifeStory,
  warmCatalogSearchIndex,
} from "./catalog-domain.js";
import { isValidTab } from "./url-seo-service.js";

export function createCatalogController({
  dom,
  store,
  onSelectModel,
  onSelectVariant,
  onSelectOpticalPreset,
  onSelectTab,
  onViewportShortcut,
  onLiveCompileCustomizer,
}) {
  let currentLightboxIndex = 0;
  function setMobileSidebarOpen(open) {
    const isOpen = Boolean(open);
    store.setState({ sidebarOpen: isOpen });
    if (dom.catalogSidebar) {
      dom.catalogSidebar.classList.toggle("is-open", isOpen);
    }
    if (dom.sidebarBackdrop) {
      dom.sidebarBackdrop.classList.toggle("hidden", !isOpen);
    }
    if (dom.mobileMenuBtn) {
      dom.mobileMenuBtn.setAttribute("aria-expanded", String(isOpen));
    }
    document.body.classList.toggle("drawer-open", isOpen);
  }

  function populateMobileModelSelect() {
    const { catalog, activeModel } = store.getState();
    if (!dom.mobileModelSelect || !catalog?.models) return;
    warmCatalogSearchIndex(catalog.models);
    const groups = groupModelsByCategory(catalog.models);

    let html = "";
    for (const group of groups) {
      html += `<optgroup label="${escapeHtml(group.label)}">`;
      for (const m of group.items) {
        const sel = activeModel?.id === m.id ? " selected" : "";
        html += `<option value="${escapeHtml(m.id)}"${sel}>${escapeHtml(m.title)}</option>`;
      }
      html += `</optgroup>`;
    }
    dom.mobileModelSelect.innerHTML = html;
    if (activeModel) {
      dom.mobileModelSelect.value = activeModel.id;
    }
    if (dom.mobileMenuCount) {
      dom.mobileMenuCount.textContent = `Models (${catalog.models.length})`;
    }
  }

  function stepAdjacentModel(delta, { focusCard = false } = {}) {
    const { filteredModels, catalog, activeModel } = store.getState();
    const list = filteredModels?.length ? filteredModels : catalog?.models || [];
    const nextModel = findAdjacentModel(list, activeModel?.id, delta);
    if (nextModel) {
      onSelectModel(nextModel);
      const activeBtn = dom.modelList?.querySelector?.(`.model-card[data-model-id="${nextModel.id}"]`);
      activeBtn?.scrollIntoView?.({ block: "nearest", behavior: "smooth" });
      if (focusCard) {
        activeBtn?.focus?.();
      }
    }
  }

  function setCategoryFilter(catId = "all") {
    const normalized = catId || "all";
    store.setState({ activeCategory: normalized });
    dom.categoryFilterBar?.querySelectorAll(".cat-chip").forEach((el) => {
      el.classList.toggle("active", (el.dataset.cat || "all") === normalized);
    });
    if (dom.filterCategorySelect && dom.filterCategorySelect.value !== normalized) {
      dom.filterCategorySelect.value = normalized;
    }
    renderSidebar(dom.modelSearch?.value || "");
  }

  function applyFilterPatch(patch = {}) {
    store.setState(patch);
    const st = store.getState();
    if ("activeCategory" in patch) {
      const cat = st.activeCategory || "all";
      dom.categoryFilterBar?.querySelectorAll(".cat-chip").forEach((el) => {
        el.classList.toggle("active", (el.dataset.cat || "all") === cat);
      });
      if (dom.filterCategorySelect) dom.filterCategorySelect.value = cat;
    }
    if ("activeCreator" in patch && dom.filterCreatorSelect) {
      dom.filterCreatorSelect.value = st.activeCreator || "all";
    }
    if ("activeMechanism" in patch && dom.filterMechanismSelect) {
      dom.filterMechanismSelect.value = st.activeMechanism || "all";
    }
    if ("activeUtility" in patch && dom.filterUtilitySelect) {
      dom.filterUtilitySelect.value = st.activeUtility || "all";
    }
    if ("activeSort" in patch && dom.filterSortSelect) {
      dom.filterSortSelect.value = st.activeSort || "newest";
    }
    renderSidebar(dom.modelSearch?.value || "");
  }

  function resetAllFilters() {
    if (dom.modelSearch) {
      dom.modelSearch.value = "";
    }
    applyFilterPatch({
      activeCategory: "all",
      activeCreator: "all",
      activeMechanism: "all",
      activeUtility: "all",
      activeSort: "newest",
    });
  }

  function bindCategoryChipEvents() {
    dom.categoryFilterBar?.querySelectorAll(".cat-chip").forEach((chip) => {
      if (chip.dataset?.boundClick === "1") return;
      if (chip.dataset) chip.dataset.boundClick = "1";
      chip.addEventListener("click", () => {
        setCategoryFilter(chip.dataset.cat || "all");
      });
    });
  }

  function syncCategoryFilterChips(catalog) {
    if (!dom.categoryFilterBar || !catalog?.models) return;
    const existingCats = new Set();
    dom.categoryFilterBar.querySelectorAll(".cat-chip").forEach((el) => {
      if (el.dataset?.cat) existingCats.add(el.dataset.cat);
    });
    const options = extractCatalogFilterOptions(catalog.models);
    for (const col of options.collections) {
      if (col.items.length > 0 && !existingCats.has(col.id)) {
        if (typeof dom.categoryFilterBar.insertAdjacentHTML === "function") {
          dom.categoryFilterBar.insertAdjacentHTML(
            "beforeend",
            `<button class="cat-chip" data-cat="${escapeHtml(col.id)}" type="button">${escapeHtml(col.chipLabel)}</button>`
          );
        }
        existingCats.add(col.id);
      }
    }
    bindCategoryChipEvents();

    if (dom.filterCategorySelect) {
      const curCat = store.getState().activeCategory || "all";
      dom.filterCategorySelect.innerHTML = [
        `<option value="all">All Categories (${catalog.models.length})</option>`,
        ...options.collections
          .filter((c) => c.items.length > 0)
          .map((c) => `<option value="${escapeHtml(c.id)}">${escapeHtml(c.label)}</option>`),
      ].join("");
      dom.filterCategorySelect.value = curCat;
    }

    if (dom.filterCreatorSelect) {
      const curCreator = store.getState().activeCreator || "all";
      dom.filterCreatorSelect.innerHTML = [
        `<option value="all">All Creators (${catalog.models.length})</option>`,
        ...options.creators.map((c) => `<option value="${escapeHtml(c.id)}">👤 ${escapeHtml(c.label)}</option>`),
      ].join("");
      dom.filterCreatorSelect.value = curCreator;
    }

    if (dom.filterMechanismSelect) {
      const curMech = store.getState().activeMechanism || "all";
      dom.filterMechanismSelect.innerHTML = [
        `<option value="all">All Mechanisms</option>`,
        ...options.mechanisms
          .filter((m) => m.count > 0)
          .map((m) => `<option value="${escapeHtml(m.id)}">${escapeHtml(m.label)} (${m.count})</option>`),
      ].join("");
      dom.filterMechanismSelect.value = curMech;
    }

    if (dom.filterUtilitySelect) {
      const curUtil = store.getState().activeUtility || "all";
      dom.filterUtilitySelect.innerHTML = [
        `<option value="all">All Use Cases</option>`,
        ...options.utilities
          .filter((u) => u.count > 0)
          .map((u) => `<option value="${escapeHtml(u.id)}">${escapeHtml(u.label)} (${u.count})</option>`),
      ].join("");
      dom.filterUtilitySelect.value = curUtil;
    }
  }

  function renderHeaderStats(catalog) {
    if (dom.headerStats && catalog) {
      dom.headerStats.innerHTML = `
        <span class="stat-pill" title="OpenSCAD ${escapeHtml(catalog.openscad_version)} · ${catalog.total_variants} print-ready variants"><strong>${catalog.total_models}</strong> Models · <strong>${catalog.total_variants}</strong> Variants</span>
      `;
    }
    if (dom.modelSearch && catalog?.total_models) {
      dom.modelSearch.placeholder = `Search ${catalog.total_models} .scad models or parts… (/ or ⌘K)`;
    }
    if (dom.repoLink && catalog?.repo_url) {
      dom.repoLink.href = catalog.repo_url;
      dom.repoLink.classList.remove("hidden");
    }
    syncCategoryFilterChips(catalog);
  }

  function renderActiveFiltersSummary(filterText, filteredCount, totalCount) {
    if (!dom.activeFiltersBar || !dom.activeFiltersSummary) return;
    const {
      activeCategory = "all",
      activeCreator = "all",
      activeMechanism = "all",
      activeUtility = "all",
      activeSort = "newest",
    } = store.getState();

    const activeParts = [];
    if (activeCategory !== "all") activeParts.push(`cat:${activeCategory}`);
    if (activeCreator !== "all") activeParts.push(`by:${activeCreator}`);
    if (activeMechanism !== "all") {
      activeParts.push(MECHANISM_DEFINITIONS[activeMechanism]?.shortLabel || activeMechanism);
    }
    if (activeUtility !== "all") {
      activeParts.push(UTILITY_DEFINITIONS[activeUtility]?.shortLabel || activeUtility);
    }
    if (String(filterText || "").trim()) {
      activeParts.push(`"${String(filterText).trim()}"`);
    }

    const hasActiveFilter = activeParts.length > 0 || activeSort !== "newest";
    dom.activeFiltersBar.classList.toggle("hidden", !hasActiveFilter);
    if (hasActiveFilter) {
      const detail = activeParts.length ? ` · ${activeParts.join(" + ")}` : "";
      dom.activeFiltersSummary.textContent = `Showing ${filteredCount} of ${totalCount}${detail}`;
    }
  }

  function renderSidebar(filterText = "") {
    const {
      catalog,
      activeCategory = "all",
      activeCreator = "all",
      activeMechanism = "all",
      activeUtility = "all",
      activeSort = "newest",
      activeModel,
    } = store.getState();
    if (!catalog?.models) return;

    const models = filterCatalogModels(catalog.models, {
      category: activeCategory,
      createdBy: activeCreator,
      mechanism: activeMechanism,
      utility: activeUtility,
      sortBy: activeSort,
      query: filterText,
    });

    store.setState({ filteredModels: models });
    if (dom.modelCountBadge) {
      dom.modelCountBadge.textContent = String(models.length);
    }
    renderActiveFiltersSummary(filterText, models.length, catalog.models.length);
    if (!dom.modelList) return;

    if (!models.length) {
      dom.modelList.innerHTML = `
        <div class="empty-filter-state">
          <p class="muted-small">No models match the selected filters.</p>
          <button type="button" class="btn btn-secondary" data-empty-reset="1">✕ Reset All Filters</button>
        </div>
      `;
      dom.modelList.querySelector?.("[data-empty-reset]")?.addEventListener("click", resetAllFilters);
      return;
    }

    dom.modelList.innerHTML = models
      .map((m) => {
        const active = activeModel?.id === m.id ? "active" : "";
        const thumb = m.hero_png
          ? `<img class="model-thumb" src="${escapeHtml(m.hero_png)}" alt="${escapeHtml(m.title)}" loading="lazy" />`
          : `<div class="model-thumb"></div>`;
        const dfmBadge = m.dfm_ready
          ? `<span class="pill-ok">Print-Ready</span>`
          : `<span class="pill-warn">DFM Advisory</span>`;
        const meta = buildModelCardMeta(m);
        const colorDots = meta.colors
          .map(
            (c) =>
              `<span class="mini-color-dot" style="background:${escapeHtml(c.hex)}" title="${escapeHtml(c.label)}"></span>`
          )
          .join("");
        const colorBadge =
          meta.colorCount > 1
            ? `<span class="pill-neutral pill-colors" title="${meta.colorCount} filament color layers">${colorDots}${meta.colorCount}c</span>`
            : `<span class="pill-neutral">${m.variants.length} view${m.variants.length === 1 ? "" : "s"}</span>`;
        const sizeBadge = meta.sizeLabel
          ? `<span class="pill-neutral" title="Bounding box dimensions">${escapeHtml(meta.sizeLabel)}</span>`
          : "";
        const featureBadge = meta.badges[0]
          ? `<span class="pill-feature">${escapeHtml(meta.badges[0])}</span>`
          : "";
        const hookHtml = meta.realLifeTagline
          ? `<div class="model-card-sub" style="color:var(--text-muted);font-family:var(--font-sans);font-size:0.74rem;line-height:1.34;margin:0.2rem 0 0.28rem;white-space:normal;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">${escapeHtml(meta.realLifeTagline)}</div>`
          : "";

        return `
          <button class="model-card ${active}" data-model-id="${escapeHtml(m.id)}" role="listitem" title="${escapeHtml(m.title)} (${escapeHtml(m.source_path)})">
            ${thumb}
            <div class="model-card-body">
              <h3 class="model-card-title">${escapeHtml(m.title)}</h3>
              ${hookHtml}
              <div class="model-card-tags">
                ${dfmBadge}
                ${colorBadge}
                ${sizeBadge || featureBadge}
              </div>
            </div>
          </button>
        `;
      })
      .join("");

    dom.modelList.querySelectorAll(".model-card").forEach((btn) => {
      btn.addEventListener("click", () => {
        const model = findModelById(catalog, btn.dataset.modelId);
        if (model) {
          onSelectModel(model);
          setMobileSidebarOpen(false);
          if (window.innerWidth <= 960) {
            window.scrollTo({ top: 0, behavior: "smooth" });
          }
        }
      });
    });
  }

  function renderModelMetaStrip(model) {
    if (!dom.activeModelMetaStrip || !model) return;
    const pills = buildActiveModelMetaPills(model);
    dom.activeModelMetaStrip.innerHTML = pills
      .map((p) => {
        const dotsHtml = Array.isArray(p.colors)
          ? p.colors
              .slice(0, 6)
              .map(
                (c) =>
                  `<span class="mini-color-dot" style="background:${escapeHtml(c.hex)}" title="${escapeHtml(c.label)}"></span>`
              )
              .join("")
          : "";
        if (p.filterKey && p.filterVal) {
          return `<button type="button" class="meta-filter-pill" data-filter-key="${escapeHtml(p.filterKey)}" data-filter-val="${escapeHtml(p.filterVal)}" title="${escapeHtml(p.title || "")}">${dotsHtml}${escapeHtml(p.label)}</button>`;
        }
        return `<span class="meta-info-pill" title="${escapeHtml(p.title || "")}">${dotsHtml}${escapeHtml(p.label)}</span>`;
      })
      .join("");

    dom.activeModelMetaStrip.querySelectorAll?.(".meta-filter-pill").forEach((btn) => {
      btn.addEventListener("click", () => {
        const key = btn.dataset.filterKey;
        const val = btn.dataset.filterVal;
        if (key === "category") setCategoryFilter(val);
        else if (key === "createdBy") applyFilterPatch({ activeCreator: val });
        else if (key === "mechanism") applyFilterPatch({ activeMechanism: val });
        else if (key === "utility") applyFilterPatch({ activeUtility: val });
      });
    });
  }

  function renderRealLifePitch(model) {
    if (!dom.realLifePitchCard) return;
    const story = resolveModelRealLifeStory(model);
    if (!story) {
      dom.realLifePitchCard.classList.add("hidden");
      dom.realLifePitchCard.innerHTML = "";
      return;
    }
    dom.realLifePitchCard.classList.remove("hidden");
    dom.realLifePitchCard.innerHTML = `
      <div class="pitch-card-header">
        <h3 class="pitch-card-title">🏠 Why You'll Love Printing &amp; Keeping It at Home</h3>
        <div class="pitch-card-badges">
          <a class="pitch-blog-pill" href="./guides/15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves.html" title="Play with the interactive math &amp; 3D curves behind our organic seasonal designs">🌿 Natural Curves &amp; Math →</a>
          <span class="pitch-room-pill">📍 ${escapeHtml(story.best_room)}</span>
        </div>
      </div>
      <p class="pitch-card-tagline">✨ ${escapeHtml(story.tagline)}</p>
      <div class="pitch-bento-grid">
        <div class="pitch-bento-box pitch-bento-box--problem">
          <div class="pitch-bento-label">🎯 Everyday Problem It Solves</div>
          <div class="pitch-bento-text">${escapeHtml(story.problem_solved)}</div>
        </div>
        <div class="pitch-bento-box pitch-bento-box--usage">
          <div class="pitch-bento-label">🏠 How to Use It in Real Life</div>
          <div class="pitch-bento-text">${escapeHtml(story.how_to_use)}</div>
        </div>
        <div class="pitch-bento-box pitch-bento-box--fits">
          <div class="pitch-bento-label">🧰 What Fits Inside</div>
          <div class="pitch-bento-text">${escapeHtml(story.what_fits)}</div>
        </div>
      </div>
    `;
  }

  function renderModelOverview(model) {
    if (!model) return;
    if (dom.mobileModelSelect) {
      dom.mobileModelSelect.value = model.id;
    }
    const story = resolveModelRealLifeStory(model);
    if (dom.activeModelCollectionCrumb) {
      dom.activeModelCollectionCrumb.textContent = model.collection_label || "Parametric OpenSCAD Collection";
    }
    if (dom.activeModelTitle) dom.activeModelTitle.textContent = model.title;
    if (dom.activeModelHook) {
      dom.activeModelHook.textContent = story?.tagline ? `✨ ${story.tagline}` : "";
    }
    if (dom.activeModelPath) dom.activeModelPath.textContent = model.source_path;
    if (dom.activeModelUpdated) dom.activeModelUpdated.textContent = formatModelUpdatedBadge(model);
    if (dom.activeModelDesc) dom.activeModelDesc.textContent = model.description || "";
    if (dom.sourceCodeFilename) dom.sourceCodeFilename.textContent = model.source_path;
    if (dom.scadCodeBlock) dom.scadCodeBlock.textContent = model.scad_code || "// Source unavailable";
    renderModelMetaStrip(model);
    renderRealLifePitch(model);
    renderCustomizerParams(model.customizer_params || []);
  }

  function renderVariantBar(model, activeVariant) {
    if (!dom.variantBar || !model) return;
    dom.variantBar.innerHTML = model.variants
      .map((v) => {
        const cls = v.id === activeVariant?.id ? "variant-pill active" : "variant-pill";
        return `<button class="${cls}" data-variant-id="${escapeHtml(v.id)}">${escapeHtml(v.label)}</button>`;
      })
      .join("");

    dom.variantBar.querySelectorAll(".variant-pill").forEach((btn) => {
      btn.addEventListener("click", () => {
        const found = model.variants.find((v) => v.id === btn.dataset.variantId);
        if (found) onSelectVariant(found);
      });
    });
  }

  function renderSocialShareBar(model, variant) {
    if (!dom.shareActions || !model) return;
    const siteUrl = store.getState().catalog?.site_url || "https://productionnotes.dev/3d-prints/";
    const share = buildSocialShareSpecs(model, variant, siteUrl);
    if (!share) return;

    const platformLinksHtml = share.platforms
      .map(
        (p) =>
          `<a class="share-pill" href="${escapeHtml(p.href)}" target="_blank" rel="noopener noreferrer" data-share-platform="${escapeHtml(p.id)}" title="${escapeHtml(p.title)}">${escapeHtml(p.label)}</a>`
      )
      .join("");

    const canNativeShare = typeof navigator !== "undefined" && typeof navigator.share === "function";
    const nativeBtnHtml = canNativeShare
      ? `<button type="button" class="share-pill" data-share-native="true" title="Open native OS / mobile share sheet">📤 Share</button>`
      : "";

    dom.shareActions.innerHTML = `
      <span class="share-label">Share:</span>
      ${platformLinksHtml}
      <button type="button" class="share-pill" data-share-copy="true" title="Copy direct model link to clipboard">🔗 Copy Link</button>
      ${nativeBtnHtml}
    `;

    const copyBtn = dom.shareActions.querySelector?.("[data-share-copy]");
    if (copyBtn) {
      copyBtn.addEventListener("click", async () => {
        if (typeof navigator !== "undefined" && navigator.clipboard) {
          await navigator.clipboard.writeText(share.shareUrl);
        }
        const orig = copyBtn.textContent;
        copyBtn.textContent = "✓ Link Copied!";
        setTimeout(() => {
          copyBtn.textContent = orig;
        }, 1500);
      });
    }

    const nativeBtn = dom.shareActions.querySelector?.("[data-share-native]");
    if (nativeBtn) {
      nativeBtn.addEventListener("click", async () => {
        try {
          await navigator.share({
            title: share.shareTitle,
            text: share.shareText,
            url: share.shareUrl,
          });
        } catch {
          // User cancelled native share sheet
        }
      });
    }
  }

  function renderDownloadActions(model, variant) {
    renderSocialShareBar(model, variant);
    if (!dom.downloadActions) return;
    const specs = buildVariantDownloadSpecs(model, variant);
    const renderBtn = (spec) => {
      const dlAttr = spec.download ? " download" : "";
      const titleAttr = spec.title ? ` title="${escapeHtml(spec.title)}"` : "";
      const kindAttr = spec.kind ? ` data-dl-kind="${escapeHtml(spec.kind)}"` : "";
      const swatchHtml = spec.swatchHex
        ? `<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:${escapeHtml(spec.swatchHex)};margin-right:5px;vertical-align:middle;border:1px solid rgba(148,163,184,0.45)"></span>`
        : "";
      return `<a class="${spec.className}" href="${escapeHtml(spec.href)}"${dlAttr}${titleAttr}${kindAttr}>${swatchHtml}${escapeHtml(spec.label)}</a>`;
    };

    const primarySpecs = specs.filter((s) => s.kind !== "threemf_color");
    const colorSpecs = specs.filter((s) => s.kind === "threemf_color");
    let html = primarySpecs.map(renderBtn).join("");

    if (colorSpecs.length === 1) {
      html += renderBtn(colorSpecs[0]);
    } else if (colorSpecs.length > 1) {
      const dots = colorSpecs
        .slice(0, 6)
        .map(
          (c) =>
            `<span class="mini-color-dot" style="background:${escapeHtml(c.swatchHex || "#94a3b8")}"></span>`
        )
        .join("");
      html += `
        <details class="dl-color-dropdown">
          <summary class="btn btn-secondary" title="Download individual single-color .3MF layer files for Bambu Studio / AMS">
            ${dots} <span>${colorSpecs.length} Color .3MFs ▾</span>
          </summary>
          <div class="dl-color-dropdown-menu">
            ${colorSpecs.map(renderBtn).join("")}
          </div>
        </details>
      `;
    }

    dom.downloadActions.innerHTML = html;

    const scadLink = dom.downloadActions.querySelector?.('[data-dl-kind="scad"]');
    if (scadLink && model?.id === "ambigram" && dom.downloadCustomScadBtn) {
      scadLink.addEventListener("click", (e) => {
        e.preventDefault();
        dom.downloadCustomScadBtn.click();
      });
    } else if (scadLink && model?.id === "kinetic_sign" && dom.kinDownloadScadBtn) {
      scadLink.addEventListener("click", (e) => {
        e.preventDefault();
        dom.kinDownloadScadBtn.click();
      });
    }

    if (dom.printGuideBlock) {
      const rawGuideMd =
        variant?.threemf_guide_md ||
        "# Bambu Studio .3MF Print & Assembly Guide\n\nNo 3MF guide available for this target.";
      dom.printGuideBlock.innerHTML = renderMarkdownToHtml(rawGuideMd);
    }
    if (dom.downloadZipGuideBtn) {
      if (variant?.threemf_zip_url) {
        dom.downloadZipGuideBtn.href = variant.threemf_zip_url;
        dom.downloadZipGuideBtn.classList.remove("hidden");
      } else {
        dom.downloadZipGuideBtn.classList.add("hidden");
      }
    }
  }

  function renderOpticalPresetBar(presets = []) {
    if (!dom.opticalBar) return;
    if (presets.length > 0) {
      dom.opticalBar.classList.remove("hidden");
      dom.opticalBar.innerHTML = presets
        .map(
          (p, idx) =>
            `<button class="cam-btn" data-opt-idx="${idx}" title="Snap 3D camera to optical reading angle">${escapeHtml(p.label)}</button>`
        )
        .join("");
      dom.opticalBar.querySelectorAll(".cam-btn").forEach((btn) => {
        btn.addEventListener("click", () => {
          const preset = presets[Number(btn.dataset.optIdx)];
          if (preset && typeof onSelectOpticalPreset === "function") {
            onSelectOpticalPreset(preset);
          }
        });
      });
    } else {
      dom.opticalBar.classList.add("hidden");
      dom.opticalBar.innerHTML = "";
    }
  }

  function openLightbox(url, caption) {
    if (!url || !dom.lightboxDialog) return;
    const { activeModel, activeVariant } = store.getState();
    const previews = activeVariant?.previews || [];
    const foundIdx = previews.findIndex((p) => p.url === url);
    currentLightboxIndex = foundIdx >= 0 ? foundIdx : 0;
    dom.lightboxImg.src = url;
    const countSuffix = previews.length > 1 ? ` [${currentLightboxIndex + 1}/${previews.length}]` : "";
    dom.lightboxCaption.textContent = `${activeModel?.title || ""} — ${activeVariant?.label || ""} (${caption})${countSuffix}`;
    if (!dom.lightboxDialog.open) {
      dom.lightboxDialog.showModal();
    }
  }

  function stepLightboxAngle(delta = 1) {
    const { activeVariant } = store.getState();
    const previews = activeVariant?.previews || [];
    if (!previews.length || !dom.lightboxDialog?.open) return;
    currentLightboxIndex = (currentLightboxIndex + delta + previews.length) % previews.length;
    const nextPreview = previews[currentLightboxIndex];
    if (nextPreview) {
      openLightbox(nextPreview.url, nextPreview.label);
    }
  }

  function toggleShortcutsDialog(forceOpen = null) {
    if (!dom.shortcutsDialog) return;
    const isOpen = Boolean(dom.shortcutsDialog.open);
    const shouldOpen = forceOpen === null ? !isOpen : Boolean(forceOpen);
    if (shouldOpen && !isOpen) {
      dom.shortcutsDialog.showModal?.();
    } else if (!shouldOpen && isOpen) {
      dom.shortcutsDialog.close?.();
    }
  }

  function cycleCategoryFilter(delta = 1) {
    const chips = Array.from(dom.categoryFilterBar?.querySelectorAll?.(".cat-chip") || []);
    if (!chips.length) return;
    const curCat = store.getState().activeCategory || "all";
    const curIdx = chips.findIndex((c) => (c.dataset.cat || "all") === curCat);
    const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + chips.length) % chips.length;
    const nextChip = chips[nextIdx];
    if (nextChip) {
      setCategoryFilter(nextChip.dataset.cat || "all");
    }
  }

  function cycleActiveVariant(delta = 1) {
    const { activeModel, activeVariant } = store.getState();
    const variants = activeModel?.variants || [];
    if (variants.length <= 1) return;
    const curIdx = variants.findIndex((v) => v.id === activeVariant?.id);
    const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + variants.length) % variants.length;
    onSelectVariant(variants[nextIdx]);
  }

  function renderPngViews(variant) {
    const previews = variant?.previews || [];
    if (dom.pngCountBadge) {
      dom.pngCountBadge.textContent = String(previews.length);
    }

    if (dom.pngFilmstrip) {
      dom.pngFilmstrip.innerHTML = previews
        .map(
          (p) => `
          <button class="png-thumb-btn" data-url="${escapeHtml(p.url)}" data-label="${escapeHtml(p.label)}">
            <img src="${escapeHtml(p.url)}" alt="${escapeHtml(p.label)}" loading="lazy" />
            <span>${escapeHtml(p.label)}</span>
          </button>
        `
        )
        .join("");
    }

    const showcasePair = extractOpticalShowcasePair(previews);
    if (dom.opticalPairShowcase) {
      if (showcasePair) {
        dom.opticalPairShowcase.classList.remove("hidden");
        dom.opticalPairShowcase.innerHTML = `
          <h3>${escapeHtml(showcasePair.title)}</h3>
          <div class="optical-pair-grid">
            ${showcasePair.items
              .map(
                (p) => `
              <div class="gallery-card" data-url="${escapeHtml(p.url)}" data-label="${escapeHtml(p.label)}">
                <img src="${escapeHtml(p.url)}" alt="${escapeHtml(p.label)}" loading="lazy" />
                <div class="gallery-card-label">
                  <span>${escapeHtml(p.label)}</span>
                  <span>Zoom ↗</span>
                </div>
              </div>
            `
              )
              .join("")}
          </div>
        `;
      } else {
        dom.opticalPairShowcase.classList.add("hidden");
        dom.opticalPairShowcase.innerHTML = "";
      }
    }

    if (dom.pngGalleryGrid) {
      dom.pngGalleryGrid.innerHTML = previews
        .map(
          (p) => `
          <div class="gallery-card" data-url="${escapeHtml(p.url)}" data-label="${escapeHtml(p.label)}">
            <img src="${escapeHtml(p.url)}" alt="${escapeHtml(p.label)}" loading="lazy" />
            <div class="gallery-card-label">
              <span>${escapeHtml(p.label)}</span>
              <span class="muted-small">${escapeHtml(p.angle)}.png</span>
            </div>
          </div>
        `
        )
        .join("");
    }

    document.querySelectorAll(".png-thumb-btn, .gallery-card").forEach((el) => {
      el.addEventListener("click", () => openLightbox(el.dataset.url, el.dataset.label));
    });
  }

  function renderDfmSpecs(variant) {
    if (!dom.dfmMetricsPanel || !dom.dfmNotesPanel) return;
    const boxes = buildDfmMetricBoxes(variant);
    if (!boxes) {
      dom.dfmMetricsPanel.innerHTML = `<p class="muted-small">Metrics unavailable for this target.</p>`;
      dom.dfmNotesPanel.innerHTML = "";
      return;
    }

    dom.dfmMetricsPanel.innerHTML = boxes
      .map(
        ([label, value]) => `
        <div class="metric-box">
          <div class="m-label">${escapeHtml(label)}</div>
          <div class="m-val">${escapeHtml(value)}</div>
        </div>
      `
      )
      .join("");

    const note = resolveDfmAdvisoryNote(variant);
    if (note.kind === "assembly") {
      dom.dfmNotesPanel.innerHTML = note.html;
    } else if (note.kind === "advisory") {
      dom.dfmNotesPanel.innerHTML = `DFM Advisories: ${note.issues.map(escapeHtml).join(" · ")}`;
    } else {
      dom.dfmNotesPanel.innerHTML = escapeHtml(note.text);
    }
  }

  function renderCustomizerInputControl(p) {
    const rawDef = String(p.default ?? "").trim();
    const unqDef = rawDef.replace(/^"|"$/g, "");
    const opts = String(p.options ?? "").trim().replace(/^\[|\]$/g, "");
    const rangeParts = opts ? opts.split(":").map((s) => Number(s.trim())) : [];

    if (
      (rangeParts.length === 2 || rangeParts.length === 3) &&
      rangeParts.every((n) => Number.isFinite(n)) &&
      Number.isFinite(Number(unqDef))
    ) {
      const min = rangeParts[0];
      const max = rangeParts.length === 3 ? rangeParts[2] : rangeParts[1];
      const step = rangeParts.length === 3 ? rangeParts[1] : 1;
      return `<div style="display:flex;align-items:center;gap:0.4rem">
        <input type="range" min="${min}" max="${max}" step="${step}" value="${escapeHtml(unqDef)}" data-customizer-param="${escapeHtml(p.name)}" class="contraption-range-input" style="max-width:120px" />
        <code data-customizer-val="${escapeHtml(p.name)}">${escapeHtml(unqDef)}</code>
      </div>`;
    }
    if (opts && (opts.includes(",") || opts.includes('"'))) {
      const choices = opts
        .split(",")
        .map((c) => c.trim().replace(/^"|"$/g, "").split(":")[0].trim())
        .filter(Boolean);
      if (choices.length) {
        return `<select class="filter-select" data-customizer-param="${escapeHtml(p.name)}" style="max-width:155px">
          ${choices
            .map(
              (c) =>
                `<option value="${escapeHtml(c)}"${c === unqDef ? " selected" : ""}>${escapeHtml(c)}</option>`
            )
            .join("")}
        </select>`;
      }
    }
    return `<input type="text" value="${escapeHtml(unqDef)}" data-customizer-param="${escapeHtml(p.name)}" class="search-input" style="max-width:110px;padding:0.2rem 0.4rem;font-family:var(--font-mono);font-size:0.74rem" />`;
  }

  function renderCustomizerParams(params) {
    if (!dom.customizerPanel) return;
    const activeModel = store.getState().activeModel;
    const labHref = activeModel?.id
      ? `./3mf-lab.html?model=${encodeURIComponent(activeModel.id)}`
      : "./3mf-lab.html";
    if (!params?.length) {
      dom.customizerPanel.innerHTML = `
        <p class="muted-small">No Customizer parameters declared.</p>
        <a class="btn btn-secondary" href="${escapeHtml(labHref)}" style="margin-top:0.45rem;display:inline-flex">🔬 Open in 3MF &amp; Wastage Lab ↗</a>
      `;
      return;
    }
    const groups = groupCustomizerParams(params);
    dom.customizerPanel.innerHTML =
      `<div class="wasm-inline-bar" style="display:flex;flex-wrap:wrap;gap:0.45rem;align-items:center;margin-bottom:0.65rem">
        <button type="button" class="btn btn-primary" data-action="wasm-live-compile" title="Lazy-load OpenSCAD 2026 Manifold WASM in a Web Worker (cached in IndexedDB) and compile your slider tweaks!">
          ⚡ Live Compile Customizer (WASM)
        </button>
        <a class="btn btn-secondary" href="${escapeHtml(labHref)}" title="Edit full OpenSCAD source with Undo/Redo &amp; Filament Wastage Doctor">
          🔬 Edit in 3MF &amp; Wastage Lab ↗
        </a>
        <span class="muted-small" data-role="wasm-compile-status"></span>
      </div>` +
      groups
        .map(
          ({ group, items }) => `
        <div>
          <div class="param-group-title">${escapeHtml(group)}</div>
          <table class="param-table">
            <tbody>
              ${items
                .map(
                  (p) => `
                <tr>
                  <td class="param-name">${escapeHtml(p.name)}</td>
                  <td class="param-default">${renderCustomizerInputControl(p)}</td>
                  <td>${escapeHtml(p.description)}${p.options ? ` <code>${escapeHtml(p.options)}</code>` : ""}</td>
                </tr>
              `
                )
                .join("")}
            </tbody>
          </table>
        </div>
      `
        )
        .join("");

    for (const rng of dom.customizerPanel.querySelectorAll?.('input[type="range"][data-customizer-param]') || []) {
      rng.addEventListener("input", () => {
        const pName = rng.getAttribute("data-customizer-param");
        const valEl = dom.customizerPanel.querySelector?.(`[data-customizer-val="${pName}"]`);
        if (valEl) valEl.textContent = rng.value;
      });
    }

    const compileBtn = dom.customizerPanel.querySelector?.('[data-action="wasm-live-compile"]');
    const statusEl = dom.customizerPanel.querySelector?.('[data-role="wasm-compile-status"]');
    compileBtn?.addEventListener("click", () => {
      if (typeof onLiveCompileCustomizer !== "function") return;
      const defines = {};
      for (const inp of dom.customizerPanel.querySelectorAll?.("[data-customizer-param]") || []) {
        const key = inp.getAttribute("data-customizer-param");
        if (key) defines[key] = inp.value;
      }
      onLiveCompileCustomizer({ defines, statusEl, compileBtn });
    });
  }

  function renderHudSpecs(metrics, validation = null, isAssembly = false) {
    if (!dom.hudSpecs) return;
    const vm = buildHudSpecViewModel(metrics, validation, isAssembly);
    if (!vm) {
      dom.hudSpecs.innerHTML = "";
      return;
    }
    const statusChipHtml = vm.statusChip
      ? `<div class="hud-chip">${escapeHtml(vm.statusChip.prefix)}: <strong>${escapeHtml(vm.statusChip.value)}</strong></div>`
      : "";

    dom.hudSpecs.innerHTML = `
      <div class="hud-chip">Size: <strong>${escapeHtml(vm.sizeText)}</strong></div>
      <div class="hud-chip">Mesh: <strong>${escapeHtml(vm.trisText)} tris</strong></div>
      ${statusChipHtml}
    `;
  }

  function applyActiveTabUi(tabId) {
    if (!isValidTab(tabId)) return;
    store.setState({ activeTab: tabId });
    const isGuidesMode = tabId === "guides";
    document.body?.classList?.toggle?.("guides-mode-active", isGuidesMode);
    document.body?.setAttribute?.("data-active-tab", tabId);
    document.documentElement?.setAttribute?.("data-active-tab", tabId);
    if (dom.openGuidesJumpBtn) {
      dom.openGuidesJumpBtn.classList?.toggle?.("btn-primary", isGuidesMode);
      dom.openGuidesJumpBtn.classList?.toggle?.("btn-secondary", !isGuidesMode);
      dom.openGuidesJumpBtn.setAttribute?.("aria-pressed", String(isGuidesMode));
    }
    document.querySelectorAll(".mode-tab").forEach((btn) => {
      const active = btn.dataset.tab === tabId;
      btn.classList.toggle("active", active);
      btn.setAttribute("aria-selected", String(active));
    });
    document.querySelectorAll(".tab-panel").forEach((panel) => {
      panel.classList.toggle("active", panel.id === `tab-${tabId}`);
    });
  }

  function bindEvents() {
    dom.modelSearch?.addEventListener("input", (e) => renderSidebar(e.target.value));

    dom.modelSearch?.addEventListener("keydown", (e) => {
      if (e.key === "ArrowDown") {
        e.preventDefault();
        const firstCard = dom.modelList?.querySelector?.(".model-card.active") || dom.modelList?.querySelector?.(".model-card");
        firstCard?.focus?.();
      } else if (e.key === "Enter") {
        const { filteredModels } = store.getState();
        if (filteredModels?.length) {
          e.preventDefault();
          onSelectModel(filteredModels[0]);
          setMobileSidebarOpen(false);
        }
      } else if (e.key === "Escape") {
        if (dom.modelSearch.value) {
          e.preventDefault();
          dom.modelSearch.value = "";
          renderSidebar("");
        } else {
          dom.modelSearch.blur?.();
        }
      }
    });

    dom.filterCategorySelect?.addEventListener("change", (e) => {
      setCategoryFilter(e.target.value || "all");
    });

    dom.filterCreatorSelect?.addEventListener("change", (e) => {
      applyFilterPatch({ activeCreator: e.target.value || "all" });
    });

    dom.filterMechanismSelect?.addEventListener("change", (e) => {
      applyFilterPatch({ activeMechanism: e.target.value || "all" });
    });

    dom.filterUtilitySelect?.addEventListener("change", (e) => {
      applyFilterPatch({ activeUtility: e.target.value || "all" });
    });

    dom.filterSortSelect?.addEventListener("change", (e) => {
      applyFilterPatch({ activeSort: e.target.value || "newest" });
    });

    dom.resetFiltersBtn?.addEventListener("click", () => resetAllFilters());

    applyTheme(resolveInitialTheme());
    dom.themeToggleBtn?.addEventListener("click", () => {
      const nextTheme = toggleTheme();
      renderMermaidDiagrams(dom.guideArticleBody, nextTheme);
    });

    dom.openShortcutsBtn?.addEventListener("click", () => toggleShortcutsDialog(true));
    dom.shortcutsCloseBtn?.addEventListener("click", () => toggleShortcutsDialog(false));
    dom.shortcutsDialog?.addEventListener("click", (e) => {
      if (e.target === dom.shortcutsDialog) toggleShortcutsDialog(false);
    });

    document.addEventListener("click", (e) => {
      const target = e.target;
      document.querySelectorAll?.("details.topbar-dropdown[open], details.dl-color-dropdown[open]").forEach((det) => {
        if (!det.contains?.(target) || target?.closest?.(".topbar-dropdown-menu .btn, .dl-color-dropdown-menu .btn")) {
          det.removeAttribute?.("open");
        }
      });
    });

    dom.categoryFilterBar?.addEventListener("keydown", (e) => {
      if (e.key !== "ArrowRight" && e.key !== "ArrowLeft") return;
      const chips = Array.from(dom.categoryFilterBar.querySelectorAll(".cat-chip"));
      if (!chips.length) return;
      e.preventDefault();
      const delta = e.key === "ArrowRight" ? 1 : -1;
      const curIdx = chips.indexOf(document.activeElement);
      const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + chips.length) % chips.length;
      const nextChip = chips[nextIdx];
      nextChip?.focus?.();
      nextChip?.click?.();
    });

    dom.modelList?.addEventListener("keydown", (e) => {
      const cards = Array.from(dom.modelList.querySelectorAll(".model-card"));
      if (!cards.length) return;
      const curIdx = cards.indexOf(document.activeElement);
      if (e.key === "ArrowDown" || e.key === "ArrowUp") {
        e.preventDefault();
        const delta = e.key === "ArrowDown" ? 1 : -1;
        const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + cards.length) % cards.length;
        cards[nextIdx]?.focus?.();
        cards[nextIdx]?.click?.();
      } else if (e.key === "Home") {
        e.preventDefault();
        cards[0]?.focus?.();
        cards[0]?.click?.();
      } else if (e.key === "End") {
        e.preventDefault();
        cards[cards.length - 1]?.focus?.();
        cards[cards.length - 1]?.click?.();
      }
    });

    dom.mobileMenuBtn?.addEventListener("click", () => {
      const nextOpen = !store.getState().sidebarOpen;
      setMobileSidebarOpen(nextOpen);
      if (nextOpen) {
        setTimeout(() => dom.modelSearch?.focus(), 80);
      }
    });

    dom.mobileBrowseDrawerBtn?.addEventListener("click", () => {
      setMobileSidebarOpen(true);
      setTimeout(() => dom.modelSearch?.focus(), 80);
    });

    dom.closeSidebarBtn?.addEventListener("click", () => setMobileSidebarOpen(false));
    dom.sidebarBackdrop?.addEventListener("click", () => setMobileSidebarOpen(false));

    document.addEventListener("keydown", (e) => {
      if (dom.lightboxDialog?.open) {
        if (e.key === "ArrowRight") {
          e.preventDefault();
          stepLightboxAngle(1);
          return;
        }
        if (e.key === "ArrowLeft") {
          e.preventDefault();
          stepLightboxAngle(-1);
          return;
        }
      }

      if (e.key === "Escape" && store.getState().sidebarOpen) {
        setMobileSidebarOpen(false);
        return;
      }

      const isCmdK = (e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k";
      const tag = e.target?.tagName;
      const inEditable = tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT" || e.target?.isContentEditable;
      if (isCmdK || (e.key === "/" && !inEditable)) {
        e.preventDefault();
        dom.modelSearch?.focus();
        dom.modelSearch?.select?.();
        return;
      }

      if (inEditable || e.metaKey || e.ctrlKey || e.altKey) return;

      if (e.key === "?") {
        e.preventDefault();
        toggleShortcutsDialog();
        return;
      }
      if (e.key === "j" || e.key === "]") {
        e.preventDefault();
        stepAdjacentModel(1);
        return;
      }
      if (e.key === "k" || e.key === "[") {
        e.preventDefault();
        stepAdjacentModel(-1);
        return;
      }
      if (e.key === "1") {
        e.preventDefault();
        onSelectTab("viewer");
        return;
      }
      if (e.key === "2") {
        e.preventDefault();
        onSelectTab("gallery");
        return;
      }
      if (e.key === "3") {
        e.preventDefault();
        onSelectTab("source");
        return;
      }
      if (e.key === "4") {
        e.preventDefault();
        onSelectTab("guides");
        return;
      }
      if (e.key === "t") {
        e.preventDefault();
        const nextTheme = toggleTheme();
        renderMermaidDiagrams(dom.guideArticleBody, nextTheme);
        return;
      }
      if (e.key === "v") {
        e.preventDefault();
        cycleActiveVariant(1);
        return;
      }
      if (e.key === "c") {
        e.preventDefault();
        cycleCategoryFilter(1);
        return;
      }
      if (e.key === "R" && e.shiftKey) {
        e.preventDefault();
        resetAllFilters();
        return;
      }
      if (typeof onViewportShortcut === "function") {
        onViewportShortcut(e);
      }
    });

    bindCategoryChipEvents();

    dom.mobileModelSelect?.addEventListener("change", (e) => {
      const found = findModelById(store.getState().catalog, e.target.value);
      if (found) {
        onSelectModel(found);
        setMobileSidebarOpen(false);
      }
    });

    dom.prevModelBtn?.addEventListener("click", () => stepAdjacentModel(-1));
    dom.nextModelBtn?.addEventListener("click", () => stepAdjacentModel(1));

    document.querySelectorAll(".mode-tab").forEach((btn) => {
      btn.addEventListener("click", () => onSelectTab(btn.dataset.tab));
    });

    dom.openAllPngsBtn?.addEventListener("click", () => onSelectTab("gallery"));

    bindCopyButton(
      dom.copyGuideBtn,
      () => {
        return store.getState().activeVariant?.threemf_guide_md || dom.printGuideBlock?.textContent;
      },
      { contentType: "print_guide_md" }
    );

    dom.printGuideBtn?.addEventListener("click", () => {
      if (typeof window !== "undefined" && typeof window.print === "function") {
        window.print();
      }
    });

    bindCopyButton(
      dom.copyScadBtn,
      () => {
        return dom.scadCodeBlock?.textContent || store.getState().activeModel?.scad_code;
      },
      { contentType: "scad_source" }
    );

    dom.lightboxPrevBtn?.addEventListener("click", () => stepLightboxAngle(-1));
    dom.lightboxNextBtn?.addEventListener("click", () => stepLightboxAngle(1));
    dom.lightboxClose?.addEventListener("click", () => dom.lightboxDialog?.close());
    dom.lightboxDialog?.addEventListener("click", (e) => {
      if (e.target === dom.lightboxDialog) dom.lightboxDialog.close();
    });
  }

  return {
    setMobileSidebarOpen,
    populateMobileModelSelect,
    stepAdjacentModel,
    setCategoryFilter,
    applyFilterPatch,
    resetAllFilters,
    renderHeaderStats,
    renderSidebar,
    renderModelOverview,
    renderVariantBar,
    renderDownloadActions,
    renderOpticalPresetBar,
    renderPngViews,
    renderDfmSpecs,
    renderCustomizerParams,
    renderHudSpecs,
    openLightbox,
    stepLightboxAngle,
    toggleShortcutsDialog,
    applyActiveTabUi,
    bindEvents,
  };
}

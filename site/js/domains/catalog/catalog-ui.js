/**
 * Composable Catalog, Workspace & DFM Telemetry UI Controller.
 *
 * Renders the catalog sidebar, mobile navigation drawer, model hero bar,
 * variant selector pills, download action bar, multi-angle PNG filmstrip
 * and gallery, Lightbox modal, and DFM / OpenSCAD source tabs.
 */

import { bindCopyButton, escapeHtml } from "../../core/dom.js";
import {
  buildDfmMetricBoxes,
  buildHudSpecViewModel,
  buildSocialShareSpecs,
  buildVariantDownloadSpecs,
  extractOpticalShowcasePair,
  filterCatalogModels,
  findAdjacentModel,
  findModelById,
  formatModelUpdatedBadge,
  groupCustomizerParams,
  groupModelsByCategory,
  resolveDfmAdvisoryNote,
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
}) {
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

  function stepAdjacentModel(delta) {
    const { filteredModels, catalog, activeModel } = store.getState();
    const list = filteredModels?.length ? filteredModels : catalog?.models || [];
    const nextModel = findAdjacentModel(list, activeModel?.id, delta);
    if (nextModel) {
      onSelectModel(nextModel);
    }
  }

  function renderHeaderStats(catalog) {
    if (dom.headerStats && catalog) {
      dom.headerStats.innerHTML = `
        <span class="stat-pill"><strong>${catalog.total_models}</strong> Models</span>
        <span class="stat-pill"><strong>${catalog.total_variants}</strong> Variants</span>
        <span class="stat-pill">OpenSCAD <strong>${escapeHtml(catalog.openscad_version)}</strong></span>
      `;
    }
    if (dom.modelSearch && catalog?.total_models) {
      dom.modelSearch.placeholder = `Search ${catalog.total_models} .scad models or parts…`;
    }
    if (dom.repoLink && catalog?.repo_url) {
      dom.repoLink.href = catalog.repo_url;
      dom.repoLink.classList.remove("hidden");
    }
  }

  function renderSidebar(filterText = "") {
    const { catalog, activeCategory, activeModel } = store.getState();
    if (!catalog?.models) return;

    const models = filterCatalogModels(catalog.models, {
      category: activeCategory,
      query: filterText,
    });

    store.setState({ filteredModels: models });
    if (dom.modelCountBadge) {
      dom.modelCountBadge.textContent = String(models.length);
    }
    if (!dom.modelList) return;

    dom.modelList.innerHTML = models
      .map((m) => {
        const active = activeModel?.id === m.id ? "active" : "";
        const thumb = m.hero_png
          ? `<img class="model-thumb" src="${escapeHtml(m.hero_png)}" alt="${escapeHtml(m.title)}" loading="lazy" />`
          : `<div class="model-thumb"></div>`;
        const dfmBadge = m.dfm_ready
          ? `<span class="pill-ok">Print-Ready</span>`
          : `<span class="pill-warn">DFM Advisory</span>`;
        return `
          <button class="model-card ${active}" data-model-id="${escapeHtml(m.id)}" role="listitem">
            ${thumb}
            <div>
              <h3 class="model-card-title">${escapeHtml(m.title)}</h3>
              <div class="model-card-sub">${escapeHtml(m.source_path)}</div>
              <div class="model-card-tags">
                ${dfmBadge}
                <span class="pill-neutral">${m.variants.length} view${m.variants.length === 1 ? "" : "s"}</span>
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

  function renderModelOverview(model) {
    if (!model) return;
    if (dom.mobileModelSelect) {
      dom.mobileModelSelect.value = model.id;
    }
    if (dom.activeModelTitle) dom.activeModelTitle.textContent = model.title;
    if (dom.activeModelPath) dom.activeModelPath.textContent = model.source_path;
    if (dom.activeModelUpdated) dom.activeModelUpdated.textContent = formatModelUpdatedBadge(model);
    if (dom.activeModelDesc) dom.activeModelDesc.textContent = model.description || "";
    if (dom.sourceCodeFilename) dom.sourceCodeFilename.textContent = model.source_path;
    if (dom.scadCodeBlock) dom.scadCodeBlock.textContent = model.scad_code || "// Source unavailable";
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
    dom.downloadActions.innerHTML = specs
      .map((spec) => {
        const dlAttr = spec.download ? " download" : "";
        const titleAttr = spec.title ? ` title="${escapeHtml(spec.title)}"` : "";
        const swatchHtml = spec.swatchHex
          ? `<span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:${escapeHtml(spec.swatchHex)};margin-right:5px;vertical-align:middle;border:1px solid rgba(255,255,255,0.35)"></span>`
          : "";
        return `<a class="${spec.className}" href="${escapeHtml(spec.href)}"${dlAttr}${titleAttr}>${swatchHtml}${escapeHtml(spec.label)}</a>`;
      })
      .join("");

    if (dom.printGuideBlock) {
      dom.printGuideBlock.textContent =
        variant?.threemf_guide_md ||
        "# Bambu Studio .3MF Print & Assembly Guide\n\nNo 3MF guide available for this target.";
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
    dom.lightboxImg.src = url;
    dom.lightboxCaption.textContent = `${activeModel?.title || ""} — ${activeVariant?.label || ""} (${caption})`;
    dom.lightboxDialog.showModal();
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

  function renderCustomizerParams(params) {
    if (!dom.customizerPanel) return;
    if (!params?.length) {
      dom.customizerPanel.innerHTML = `<p class="muted-small">No Customizer parameters declared.</p>`;
      return;
    }
    const groups = groupCustomizerParams(params);
    dom.customizerPanel.innerHTML = groups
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
                  <td class="param-default">${escapeHtml(p.default)}</td>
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
      }
    });

    dom.categoryFilterBar?.querySelectorAll(".cat-chip").forEach((chip) => {
      chip.addEventListener("click", () => {
        store.setState({ activeCategory: chip.dataset.cat || "all" });
        dom.categoryFilterBar.querySelectorAll(".cat-chip").forEach((el) => {
          el.classList.toggle("active", el === chip);
        });
        renderSidebar(dom.modelSearch?.value || "");
      });
    });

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

    bindCopyButton(dom.copyGuideBtn, () => {
      return dom.printGuideBlock?.textContent || store.getState().activeVariant?.threemf_guide_md;
    });

    bindCopyButton(dom.copyScadBtn, () => {
      return dom.scadCodeBlock?.textContent || store.getState().activeModel?.scad_code;
    });

    dom.lightboxClose?.addEventListener("click", () => dom.lightboxDialog?.close());
    dom.lightboxDialog?.addEventListener("click", (e) => {
      if (e.target === dom.lightboxDialog) dom.lightboxDialog.close();
    });
  }

  return {
    setMobileSidebarOpen,
    populateMobileModelSelect,
    stepAdjacentModel,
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
    applyActiveTabUi,
    bindEvents,
  };
}

/**
 * 3D Prints Studio — Application Composition Root (Domain-Driven Design).
 *
 * Composes the bounded domain contexts:
 *   - Core (`./js/core/`): Reactive state store & DOM registry/bindings
 *   - Catalog Domain (`./js/domains/catalog/`): Model catalog, DFM telemetry, URL routing & SEO
 *   - Viewport Domain (`./js/domains/viewport/`): Three.js 3D CAD viewer & Bambu 256mm build plate
 *   - Ambigram Studio Domain (`./js/domains/ambigram/`): Custom 3D ambigram solver & mesh/SCAD exporter
 *   - Kinetic Sign Studio Domain (`./js/domains/kinetic/`): Planetary gear solver & 60-FPS kinematic rig
 *   - Guides & Glossary Domain (`./js/domains/guides/`): Self-paced 3D printing blog guides & technical lookup glossary
 */

import { queryDomRegistry } from "./js/core/dom.js?v=20261129c";
import { createStore } from "./js/core/store.js?v=20261129c";
import { createAmbigramStudio } from "./js/domains/ambigram/ambigram-studio.js?v=20261129c";
import { createAnalyticsSubscriber } from "./js/domains/analytics/analytics-subscriber.js?v=20261129c";
import {
  findModelById,
  rebaseCatalogAssetUrls,
  resolveVariant,
} from "./js/domains/catalog/catalog-domain.js?v=20261129c";
import { createCatalogController } from "./js/domains/catalog/catalog-ui.js?v=20261129c";
import {
  isValidTab,
  parseInitialHash,
  syncUrlHash,
  updateDocumentSeo,
  updateGuideDocumentSeo,
} from "./js/domains/catalog/url-seo-service.js?v=20261129c";
import { findGuideBySlug } from "./js/domains/guides/guides-domain.js";
import { createGuidesController } from "./js/domains/guides/guides-ui.js";
import { createComponentsController } from "./js/domains/components/components-ui.js";
import { createKineticStudio } from "./js/domains/kinetic/kinetic-studio.js";
import { createSvgStudio } from "./js/domains/svg/svg-studio.js";
import { createCadViewport } from "./js/domains/viewport/cad-viewport.js";
import { registerWebMcpTools } from "./js/webmcp.js";

const INITIAL_STATE = {
  catalog: null,
  activeModel: null,
  activeVariant: null,
  activeTab: "viewer",
  activeGuideSlug: null,
  activeGlossaryTermId: null,
  activeCategory: "all",
  activeCreator: "all",
  activeMechanism: "all",
  activeUtility: "all",
  activeSort: "newest",
  filteredModels: [],
  sidebarOpen: false,
  activeMaterial: "gold",
  isOrtho: false,
  modelBounds: { size: { x: 80, y: 80, z: 80 }, maxDim: 100, heightY: 80 },
  calCandidates: [],
  selectedCandidateIdx: 0,
  allFlipped180: false,
  customStlBuffer: null,
  customScadCode: null,
  customOpts: null,
  kineticRigData: null,
  kineticTurnAngle: 0,
  kineticPlaying: false,
  kineticAnimClock: 0,
  kineticLastTs: 0,
};

const MATERIAL_ORDER = ["gold", "silver", "teal", "charcoal", "terracotta"];

const dom = queryDomRegistry();
const store = createStore(INITIAL_STATE);

function handleViewportKeyboardShortcut(e) {
  const { activeTab, activeMaterial, activeModel, activeVariant } = store.getState();
  if (activeTab !== "viewer") return;
  const key = e.key;
  if (key === "f" || key === "0") {
    e.preventDefault();
    viewport.flyCameraTo("iso");
  } else if (key === "o") {
    e.preventDefault();
    dom.orthoToggleBtn?.click?.();
  } else if (key === "w" && dom.toggleWireframe) {
    e.preventDefault();
    dom.toggleWireframe.checked = !dom.toggleWireframe.checked;
    dom.toggleWireframe.dispatchEvent?.(new Event("change"));
  } else if (key === "b" && dom.toggleBed) {
    e.preventDefault();
    dom.toggleBed.checked = !dom.toggleBed.checked;
    dom.toggleBed.dispatchEvent?.(new Event("change"));
  } else if (key === "d" && dom.toggleBbox) {
    e.preventDefault();
    dom.toggleBbox.checked = !dom.toggleBbox.checked;
    dom.toggleBbox.dispatchEvent?.(new Event("change"));
  } else if (key === " " || key === "p") {
    e.preventDefault();
    if (activeModel?.id === "kinetic_sign" && activeVariant?.id === "assembly" && dom.kinPlayBtn) {
      dom.kinPlayBtn.click?.();
    } else if (dom.toggleAutorotate) {
      dom.toggleAutorotate.checked = !dom.toggleAutorotate.checked;
      dom.toggleAutorotate.dispatchEvent?.(new Event("change"));
    }
  } else if (key === "m") {
    e.preventDefault();
    const curIdx = MATERIAL_ORDER.indexOf(activeMaterial);
    const nextMat = MATERIAL_ORDER[(curIdx + 1) % MATERIAL_ORDER.length];
    viewport.setActiveMaterial(nextMat);
  } else if ((key === "-" || key === "_" || key === "=" || key === "+") && dom.sectionSlider) {
    e.preventDefault();
    const delta = key === "-" || key === "_" ? -5 : 5;
    const cur = Number(dom.sectionSlider.value ?? 100);
    const next = Math.max(2, Math.min(100, cur + delta));
    dom.sectionSlider.value = String(next);
    dom.sectionSlider.dispatchEvent?.(new Event("input"));
  }
}

let lazyWasmWorker = null;

async function handleLiveCompileCustomizer({ defines, statusEl, compileBtn }) {
  const { activeModel } = store.getState();
  if (!activeModel) return;
  try {
    if (compileBtn) compileBtn.disabled = true;
    if (statusEl) statusEl.textContent = "Starting OpenSCAD WASM Worker…";

    let scadCode = activeModel.scad_code || "";
    if (!scadCode && activeModel.scad_url) {
      const resp = await fetch(activeModel.scad_url);
      if (resp.ok) scadCode = await resp.text();
    }
    if (!scadCode) throw new Error("No .scad source found for this model.");

    if (!lazyWasmWorker) {
      const { createOpenScadWorkerClient } = await import("./js/domains/wasm-lab/worker-client.js");
      lazyWasmWorker = createOpenScadWorkerClient({
        libsZipUrl: "./assets/openscad-libs.zip",
        onStatus: ({ detail }) => {
          if (statusEl && detail) statusEl.textContent = detail;
        },
      });
    }

    const res = await lazyWasmWorker.compileScad({ scadCode, defines });
    if (res?.superseded) return;

    viewport.loadStlBuffer(
      res.stlBuffer,
      `${activeModel.id} · ${res.analysis.plaGrams}g PLA (${res.elapsedMs}ms WASM)`
    );
    setActiveTab("viewer");
    if (statusEl) {
      statusEl.textContent = `✓ Compiled in ${res.elapsedMs} ms (${res.analysis.plaGrams} g PLA · ${res.analysis.volumeCm3} cm³)`;
    }
  } catch (err) {
    if (statusEl) statusEl.textContent = `⚠ ${err?.message || err}`;
  } finally {
    if (compileBtn) compileBtn.disabled = false;
  }
}

const catalogController = createCatalogController({
  dom,
  store,
  onSelectModel: (model, preferredVariantId = null) => selectModel(model, preferredVariantId),
  onSelectVariant: (variant) => selectVariant(variant),
  onSelectOpticalPreset: (preset) => viewport.flyCameraTo(preset),
  onSelectTab: (tabId) => setActiveTab(tabId),
  onViewportShortcut: (e) => handleViewportKeyboardShortcut(e),
  onLiveCompileCustomizer: (args) => handleLiveCompileCustomizer(args),
});

const viewport = createCadViewport({
  dom,
  store,
  onHudSpecs: (metrics, validation, isAssembly) =>
    catalogController.renderHudSpecs(metrics, validation, isAssembly),
  onBeforeClearScene: () => kineticStudio?.stopAnimation(),
});

const ambigramStudio = createAmbigramStudio({
  dom,
  store,
  viewport,
  onOpenAmbigramModel: () => {
    setMobileSidebarOpen(false);
    const ambModel = findModelById(store.getState().catalog, "ambigram");
    if (ambModel) selectModel(ambModel, "calligraphic_180");
    setActiveTab("viewer");
  },
  onUpdateOpticalPresets: (presets) => catalogController.renderOpticalPresetBar(presets),
});

const kineticStudio = createKineticStudio({
  dom,
  store,
  viewport,
  onOpenKineticModel: () => {
    setMobileSidebarOpen(false);
    const kinModel = findModelById(store.getState().catalog, "kinetic_sign");
    if (kinModel) selectModel(kinModel, "assembly");
    setActiveTab("viewer");
  },
  onHudSpecs: (metrics) => catalogController.renderHudSpecs(metrics),
});

const svgStudio = createSvgStudio({
  viewport,
  store,
  setStatus: (msg) => {
    if (dom.viewerStatus) dom.viewerStatus.textContent = msg;
  },
});

createAnalyticsSubscriber({
  store,
  dom,
});

const guidesController = createGuidesController({
  dom,
  store,
  onSelectModelById: (modelId) => {
    setMobileSidebarOpen(false);
    const target = findModelById(store.getState().catalog, modelId);
    if (target) {
      selectModel(target);
      setActiveTab("viewer");
    }
  },
  onOpenGuidesTab: () => {
    setMobileSidebarOpen(false);
    navigateToGuidesPage();
  },
  onCloseGuidesTab: () => {
    setActiveTab("viewer");
  },
  onSyncUrl: () => {
    const state = store.getState();
    if (state.activeTab === "guides") {
      const guide = findGuideBySlug(guidesController.getActiveGuideSlug());
      if (guide) updateGuideDocumentSeo(guide);
    }
    syncUrlHash(state);
  },
});

const componentsController = createComponentsController({
  dom,
  onSelectModelById: (modelId) => {
    setMobileSidebarOpen(false);
    const target = findModelById(store.getState().catalog, modelId);
    if (target) {
      selectModel(target);
      setActiveTab("viewer");
    }
  },
});

function navigateToGuidesPage(guideSlug = null, termId = null) {
  if (typeof window !== "undefined" && window.location && "href" in window.location) {
    const params = new URLSearchParams();
    if (guideSlug) params.set("guide", guideSlug);
    if (termId) params.set("term", termId);
    const hashSuffix = params.toString() ? `#${params.toString()}` : "";
    window.location.href = `./guides/${hashSuffix}`;
    return true;
  }
  return false;
}

function setMobileSidebarOpen(open) {
  catalogController.setMobileSidebarOpen(open);
}

function populateMobileModelSelect() {
  catalogController.populateMobileModelSelect();
}

function setActiveTab(tabId) {
  if (!isValidTab(tabId)) return;
  if (tabId === "guides" && navigateToGuidesPage(guidesController.getActiveGuideSlug())) {
    return;
  }
  catalogController.applyActiveTabUi(tabId);
  if (tabId === "viewer") {
    requestAnimationFrame(() => viewport.onResize());
  }
  const state = store.getState();
  if (tabId === "guides") {
    const guide = findGuideBySlug(guidesController.getActiveGuideSlug());
    if (guide) updateGuideDocumentSeo(guide);
    if (typeof window !== "undefined" && typeof window.scrollTo === "function") {
      window.scrollTo({ top: 0, behavior: "smooth" });
    }
  } else if (state.activeModel) {
    updateDocumentSeo(state.activeModel, state.activeVariant);
  }
  syncUrlHash(state);
}

function selectModel(model, preferredVariantId = null) {
  if (!model) return;
  store.setState({ activeModel: model });
  const variant = resolveVariant(model, preferredVariantId);

  catalogController.renderSidebar(dom.modelSearch?.value || "");
  catalogController.renderModelOverview(model);
  ambigramStudio.syncForActiveModel(model);
  kineticStudio.syncForActiveModel(model);

  if (variant) {
    selectVariant(variant);
  }
}

function selectVariant(variant) {
  const { activeModel } = store.getState();
  if (!activeModel || !variant) return;
  store.setState({ activeVariant: variant });

  viewport.setActiveMaterial(variant.material || "teal", { rebuildMesh: false });
  ambigramStudio.syncForActiveVariant(activeModel, variant);
  kineticStudio.syncForActiveVariant(activeModel, variant);
  viewport.resetSectionAndProjection();

  catalogController.renderVariantBar(activeModel, variant);
  catalogController.renderDownloadActions(activeModel, variant);
  catalogController.renderOpticalPresetBar(variant.optical_presets || []);
  catalogController.renderPngViews(variant);
  catalogController.renderDfmSpecs(variant);

  updateDocumentSeo(activeModel, variant);

  if (activeModel.id === "kinetic_sign" && variant.id === "assembly") {
    kineticStudio.rebuildCustomKinetic3D({ autoPlay: false });
  } else {
    viewport.loadVariantMesh(variant);
  }

  syncUrlHash(store.getState());
}

function bindHashRouter() {
  window.addEventListener("hashchange", () => {
    const { catalog, activeModel, activeVariant, activeTab } = store.getState();
    if (!catalog) return;
    const route = parseInitialHash();
    const targetModel = findModelById(catalog, route.model);
    if (targetModel && targetModel.id !== activeModel?.id) {
      selectModel(targetModel, route.variant);
    } else if (targetModel && route.variant && route.variant !== activeVariant?.id) {
      const targetVariant = resolveVariant(targetModel, route.variant);
      if (targetVariant) selectVariant(targetVariant);
    }
    if (route.tab && isValidTab(route.tab) && route.tab !== activeTab) {
      setActiveTab(route.tab);
    }
    if (route.guide) {
      guidesController.selectGuide(route.guide);
    }
    if (route.term) {
      guidesController.selectGlossaryTerm(route.term);
    }
  });
}

function bindApplicationEvents() {
  catalogController.bindEvents();
  viewport.bindEvents({
    onActivateViewerTab: () => setActiveTab("viewer"),
  });
  ambigramStudio.bindEvents();
  kineticStudio.bindEvents();
  svgStudio.bindEvents();
  guidesController.bindEvents();
  bindHashRouter();
}

async function loadCatalogJson() {
  const candidates = [
    { url: "./data/catalog.json", basePrefix: "" },
    { url: "../build/site/data/catalog.json", basePrefix: "../build/site/" },
  ];
  for (const candidate of candidates) {
    try {
      const res = await fetch(candidate.url);
      if (res.ok) {
        const data = await res.json();
        return rebaseCatalogAssetUrls(data, candidate.basePrefix);
      }
    } catch {
      // Try next fallback candidate
    }
  }
  return null;
}

async function loadComponentsJson() {
  const candidates = ["./data/components.json", "../build/site/data/components.json"];
  for (const url of candidates) {
    try {
      const res = await fetch(url);
      if (res.ok) {
        const data = await res.json();
        if (Array.isArray(data?.components)) return data;
      }
    } catch {
      // Ignore optional components.json load errors
    }
  }
  return null;
}

async function boot() {
  bindApplicationEvents();

  const initialHash = parseInitialHash();
  if (initialHash.tab === "guides" && navigateToGuidesPage(initialHash.guide, initialHash.term)) {
    return;
  }
  guidesController.init({
    initialGuideSlug: initialHash.guide,
    initialTermId: initialHash.term,
  });
  componentsController.init();
  loadComponentsJson().then((payload) => {
    if (payload) componentsController.setPayload(payload);
  });
  if (initialHash.tab && isValidTab(initialHash.tab)) {
    catalogController.applyActiveTabUi(initialHash.tab);
  }

  const catalog = await loadCatalogJson();
  if (!catalog) {
    if (dom.activeModelTitle) {
      dom.activeModelTitle.textContent = "Failed to load catalog.json";
    }
    return;
  }

  store.setState({ catalog });

  viewport.init(catalog.printer_bed_mm || [256, 256, 256]);
  catalogController.renderHeaderStats(catalog);

  const hash = parseInitialHash();
  const initialModel = findModelById(catalog, hash.model) || catalog.models[0];

  populateMobileModelSelect();

  if (initialModel) {
    selectModel(initialModel, hash.variant);
    if (hash.tab && isValidTab(hash.tab)) {
      setActiveTab(hash.tab);
    }
  } else {
    catalogController.renderSidebar();
  }

  registerWebMcpTools({
    store,
    selectModel: (modelId, variantName) => {
      const m = findModelById(store.getState().catalog, modelId);
      if (m) selectModel(m, variantName || null);
    },
    selectGuide: (slug) => guidesController.selectGuide(slug),
    setActiveTab,
  });
}

boot();

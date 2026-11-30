/**
 * Shared DOM utilities, safe HTML escaping, browser file downloads,
 * composable input bindings, and the application DOM element registry.
 */

export function escapeHtml(str) {
  return String(str ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

let domTelemetryObserver = null;

export function registerDomTelemetryObserver(observerFn) {
  domTelemetryObserver = typeof observerFn === "function" ? observerFn : null;
  return () => {
    if (domTelemetryObserver === observerFn) {
      domTelemetryObserver = null;
    }
  };
}

export function triggerBlobDownload(blob, filename, meta = {}) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1500);
  if (domTelemetryObserver) {
    domTelemetryObserver({
      type: "blob_download",
      filename,
      sizeBytes: blob?.size ?? 0,
      ...meta,
    });
  }
}

export function bindCopyButton(
  buttonEl,
  getText,
  { copiedLabel = "Copied!", durationMs = 1500, contentType = null } = {}
) {
  if (!buttonEl) return;
  buttonEl.addEventListener("click", async () => {
    const text = typeof getText === "function" ? getText() : getText;
    if (!text) return;
    await navigator.clipboard.writeText(text);
    const originalLabel = buttonEl.textContent;
    buttonEl.textContent = copiedLabel;
    setTimeout(() => {
      buttonEl.textContent = originalLabel;
    }, durationMs);
    if (domTelemetryObserver) {
      domTelemetryObserver({
        type: "code_copy",
        contentType: contentType || buttonEl.id || "clipboard_copy",
      });
    }
  });
}

export function bindRangeSlider(inputEl, labelEl, { suffix = "", onInput } = {}) {
  if (!inputEl) return;
  inputEl.addEventListener("input", () => {
    if (labelEl) {
      labelEl.textContent = `${inputEl.value}${suffix}`;
    }
    if (typeof onInput === "function") {
      onInput(Number(inputEl.value), inputEl.value);
    }
  });
}

const DOM_ELEMENT_IDS = [
  // Header & Global Actions
  "headerStats",
  "repoLink",
  "localStlInput",
  "themeToggleBtn",
  "openGuidesJumpBtn",
  "openKineticJumpBtn",
  "openDesignerJumpBtn",
  "openShortcutsBtn",
  "shortcutsDialog",
  "shortcutsCloseBtn",

  // Catalog Sidebar & Mobile Navigation
  "mobileMenuBtn",
  "mobileMenuCount",
  "sidebarBackdrop",
  "catalogSidebar",
  "closeSidebarBtn",
  "categoryFilterBar",
  "catalogFilterControls",
  "filterCategorySelect",
  "filterCreatorSelect",
  "filterMechanismSelect",
  "filterUtilitySelect",
  "filterSortSelect",
  "activeFiltersBar",
  "activeFiltersSummary",
  "resetFiltersBtn",
  "prevModelBtn",
  "nextModelBtn",
  "mobileModelSelect",
  "mobileBrowseDrawerBtn",
  "modelCountBadge",
  "modelSearch",
  "modelList",

  // Active Model Hero & Variant Controls
  "activeModelCollectionCrumb",
  "activeModelTitle",
  "activeModelHook",
  "activeModelPath",
  "activeModelUpdated",
  "activeModelMetaStrip",
  "activeModelDesc",
  "realLifePitchCard",
  "shareActions",
  "downloadActions",
  "variantBar",
  "pngCountBadge",

  // 3D CAD Viewport & HUD Controls
  "viewerShell",
  "canvasContainer",
  "viewerLoading",
  "hudSpecs",
  "opticalBar",
  "orthoToggleBtn",
  "materialSwatches",
  "toggleBed",
  "toggleBbox",
  "toggleWireframe",
  "toggleAutorotate",
  "sectionSlider",
  "sectionValue",
  "assemblyAnimBar",
  "asmPartCountTag",
  "asmPlayBtn",
  "asmPrintPlateBtn",
  "asmExplodedBtn",
  "asmAssembledBtn",
  "asmStageBadge",
  "asmProgressSlider",
  "asmProgressVal",

  // PNG Filmstrip, Gallery & Lightbox
  "pngFilmstrip",
  "openAllPngsBtn",
  "opticalPairShowcase",
  "pngGalleryGrid",
  "lightboxDialog",
  "lightboxImg",
  "lightboxCaption",
  "lightboxPrevBtn",
  "lightboxNextBtn",
  "lightboxClose",

  // DFM Telemetry, Print Guide & OpenSCAD Source Panels
  "dfmMetricsPanel",
  "dfmNotesPanel",
  "customizerPanel",
  "printGuideCard",
  "printGuideBlock",
  "downloadZipGuideBtn",
  "printGuideBtn",
  "copyGuideBtn",
  "sourceCodeFilename",
  "scadCodeBlock",
  "copyScadBtn",

  // Ambigram Studio Controls
  "ambigramDesignerCard",
  "designerStatusTag",
  "designerBuildBtn",
  "downloadCustomScadBtn",
  "downloadCustomStlBtn",
  "desText1",
  "desText2",
  "desMode",
  "desCalStyle",
  "desCalForm",
  "desFontFamily",
  "desLetterH",
  "desLetterHVal",
  "desBaseH",
  "desBaseHVal",
  "desRelief",
  "desReliefVal",
  "desLetterW",
  "desLetterWVal",
  "calCandidatesSection",
  "calCandidatesLabel",
  "calCandidatesStrip",
  "spinAllCandidatesBtn",

  // Planetary Kinetic Sign Studio Controls
  "kineticDesignerCard",
  "kineticStatusTag",
  "kineticBuildBtn",
  "downloadKineticScadBtn",
  "downloadKineticStlBtn",
  "kinWord1",
  "kinWord2",
  "kinExportPart",
  "kinTileD",
  "kinTileDVal",
  "kinRelief",
  "kinReliefVal",
  "kinPlayBtn",
  "kinSnap0Btn",
  "kinSnap180Btn",
  "kinTopCamBtn",
  "kinAngleSlider",
  "kinAngleVal",
  "kinSlotsStrip",

  // 3D Printing Guides & Technical Glossary Studio Controls
  "guidesProgressSummary",
  "guidesTrackList",
  "guideActiveKicker",
  "guideActiveTitle",
  "guideActiveSubtitle",
  "guideMarkReadBtn",
  "guideStandaloneLink",
  "guideCopyLinkBtn",
  "guideBackToViewerBtn",
  "guideTocBar",
  "guideExampleModelsBar",
  "guideUtilityFnsBar",
  "guideGlossaryPillsBar",
  "guideArticleBody",
  "guidePrevBtn",
  "guideNextBtn",
  "glossaryCountBadge",
  "glossarySearchInput",
  "glossaryCategoryBar",
  "glossaryDetailCard",
  "glossaryListContainer",
  "fnHelperPopover",
  "utilityFnDialog",
  "utilityFnModalTitle",
  "utilityFnModalBody",
  "utilityFnModalCloseBtn",

  // DDD CAD Components & Vitamins Explorer Controls
  "componentsCountBadge",
  "componentsSearchInput",
  "componentsDomainBar",
  "componentsApiModeBtn",
  "componentsGrid",
];

const THEME_STORAGE_KEY = "3d_prints_theme_v1";

export const GH_MARKDOWN_CSS_URLS = {
  dark: "https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-dark.min.css",
  light: "https://cdn.jsdelivr.net/npm/github-markdown-css@5.8.1/github-markdown-light.min.css",
};

export function resolveInitialTheme() {
  try {
    if (typeof localStorage !== "undefined") {
      const saved = localStorage.getItem(THEME_STORAGE_KEY);
      if (saved === "light" || saved === "dark") return saved;
    }
  } catch {
    // Ignore storage errors
  }
  return "dark";
}

export function applyTheme(theme = "dark", doc = typeof document !== "undefined" ? document : null) {
  const normalized = theme === "light" ? "light" : "dark";
  try {
    if (typeof localStorage !== "undefined") {
      localStorage.setItem(THEME_STORAGE_KEY, normalized);
    }
  } catch {
    // Ignore storage errors
  }
  if (doc) {
    doc.documentElement?.setAttribute?.("data-theme", normalized);
    doc.body?.setAttribute?.("data-theme", normalized);
    const ghCssLink = doc.getElementById?.("ghMarkdownCss");
    if (ghCssLink) {
      const targetHref = GH_MARKDOWN_CSS_URLS[normalized];
      if (ghCssLink.getAttribute?.("href") !== targetHref) {
        ghCssLink.setAttribute?.("href", targetHref);
      }
      ghCssLink.href = targetHref;
    }
    for (const btnId of ["themeToggleBtn", "staticThemeToggleBtn"]) {
      const btn = doc.getElementById?.(btnId);
      if (btn) {
        btn.textContent = normalized === "light" ? "🌙 Dark Theme" : "☀️ Light Theme";
        btn.setAttribute?.("aria-pressed", String(normalized === "light"));
        btn.setAttribute?.(
          "title",
          normalized === "light"
            ? "Switch to Dark Theme (shortcut: t)"
            : "Switch to Light Theme (shortcut: t)"
        );
      }
    }
  }
  return normalized;
}

export function toggleTheme(doc = typeof document !== "undefined" ? document : null) {
  const cur =
    doc?.documentElement?.getAttribute?.("data-theme") ||
    doc?.body?.getAttribute?.("data-theme") ||
    resolveInitialTheme();
  return applyTheme(cur === "light" ? "dark" : "light", doc);
}

export function queryDomRegistry(doc = document) {
  const registry = {};
  for (const id of DOM_ELEMENT_IDS) {
    registry[id] = doc.getElementById(id);
  }
  return registry;
}

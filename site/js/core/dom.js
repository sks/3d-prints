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

export function triggerBlobDownload(blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1500);
}

export function bindCopyButton(buttonEl, getText, { copiedLabel = "Copied!", durationMs = 1500 } = {}) {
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
  "activeModelTitle",
  "activeModelPath",
  "activeModelUpdated",
  "activeModelMetaStrip",
  "activeModelDesc",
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
];

export function queryDomRegistry(doc = document) {
  const registry = {};
  for (const id of DOM_ELEMENT_IDS) {
    registry[id] = doc.getElementById(id);
  }
  return registry;
}

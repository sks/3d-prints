import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { register } from "node:module";

register("./cdn-loader.mjs", import.meta.url);

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(__dirname, "../../..");

const { createStore } = await import("../../../site/js/core/store.js");
const { applyTheme, toggleTheme } = await import("../../../site/js/core/dom.js");
const { renderMarkdownToHtml, renderMathEquations, renderMermaidDiagrams } = await import(
  "../../../site/js/core/markdown.js"
);
const {
  getCatalogCollections,
  getModelCategory,
  deriveModelFacets,
  extractCatalogFilterOptions,
  filterCatalogModels,
  findAdjacentModel,
  buildModelCardMeta,
  buildActiveModelMetaPills,
  buildSocialShareSpecs,
  buildVariantDownloadSpecs,
  buildDfmMetricBoxes,
  extractOpticalShowcasePair,
  rebaseCatalogAssetUrls,
  resolveModelRealLifeStory,
} = await import("../../../site/js/domains/catalog/catalog-domain.js");
const {
  parseInitialHash,
  buildRouteHash,
  buildSeoMetadata,
} = await import("../../../site/js/domains/catalog/url-seo-service.js");
const {
  resolveMaterialKey,
  computeClippingCutY,
  computeCameraPose,
} = await import("../../../site/js/domains/viewport/viewport-domain.js");
const {
  normalizeAmbigramOptions,
  opticalPresetsForCustomMode,
} = await import("../../../site/js/domains/ambigram/ambigram-domain.js");
const {
  normalizeKineticOptions,
  evaluateKineticSweepCycle,
} = await import("../../../site/js/domains/kinetic/kinetic-domain.js");

// 1. Reactive Store & Event Bus
const store = createStore({ count: 1, activeTab: "viewer" });
let observed = 0;
const unsub = store.subscribe((next) => {
  observed = next.count;
});
store.setState({ count: 2 });
assert.equal(observed, 2);
unsub();

// 2. Catalog Domain & Typo-Tolerant Fuzzy Search
const models = [
  {
    id: "ambigram",
    title: "3D Ambigram Generator",
    description: "Rotational optical text",
    source_path: "models/ambigram/ambigram.scad",
    variants: [{ id: "default", label: "Calligraphic 180" }],
  },
  {
    id: "kinetic_sign",
    title: "Planetary Kinetic Two-Word Sign",
    description: "Rotating gears",
    source_path: "models/kinetic_sign/kinetic_sign.scad",
    variants: [{ id: "assembly", label: "Posed Assembly" }],
  },
  {
    id: "er01",
    title: "LCARS Wall Frame",
    description: "Backlit room plaque",
    source_path: "models/engineering_room_decor/er01.scad",
    variants: [{ id: "default", label: "Default" }],
  },
  {
    id: "st01",
    title: "Combadge Magnetic Dock",
    description: "Starfleet charger stand",
    source_path: "models/startrek_gadgets/st01.scad",
    variants: [{ id: "default", label: "Default" }],
  },
  {
    id: "st07",
    title: "Universal Translator Pen Dock",
    description: "Helical desktop silo",
    source_path: "models/startrek_gadgets/st07.scad",
    variants: [{ id: "default", label: "Default" }],
  },
  {
    id: "rf11",
    title: "Tobikage Cybertron Shuriken Gyro",
    description: "Ninja Senshi Tobikage shuriken bit dock",
    source_path: "models/retro_90s_2000s_fidgets/rf11.scad",
    variants: [{ id: "default", label: "Default" }],
  },
];
assert.equal(getModelCategory(models[0]), "featured");
assert.equal(getModelCategory(models[2]), "decor");
assert.equal(getModelCategory(models[3]), "gadgets");
assert.equal(getModelCategory(models[5]), "retro");
// Auto-discover any new models/<section_dir>/<file>.scad section folder without manual config:
const autoSectionModel = { id: "am01", title: "Mecha Dock", source_path: "models/anime_mecha/am01.scad", variants: [] };
assert.equal(getModelCategory(autoSectionModel), "anime_mecha");
assert.ok(
  getCatalogCollections([...models, autoSectionModel]).some((c) => c.id === "anime_mecha" && c.items.length === 1)
);
const seasonalModel = {
  id: "sp01",
  title: "Vernal Blooming Iris Planter",
  source_path: "models/seasonal_collection/sp01_vernal_blooming_iris_planter.scad",
  variants: [],
};
assert.equal(getModelCategory(seasonalModel), "seasonal");
assert.ok(getCatalogCollections([...models, seasonalModel]).some((c) => c.id === "seasonal" && c.items.length === 1));
const rebased = rebaseCatalogAssetUrls(
  {
    models: [
      {
        page_url: "models/rf01.html",
        scad_url: "assets/scad/rf01.scad",
        hero_png: "assets/png/rf01.png",
        variants: [{ stl_url: "assets/stl/rf01.stl", previews: [{ url: "assets/png/rf01.png" }] }],
      },
    ],
  },
  "../build/site/"
);
assert.equal(rebased.models[0].variants[0].stl_url, "../build/site/assets/stl/rf01.stl");
// Verify built catalog (if a full catalog build is present) has every data-cat chip in site/index.html populated with >= 1 model
const builtCatalogPath = path.join(repoRoot, "build/site/data/catalog.json");
if (fs.existsSync(builtCatalogPath)) {
  const builtCat = JSON.parse(fs.readFileSync(builtCatalogPath, "utf8"));
  const indexHtml = fs.readFileSync(path.join(repoRoot, "site/index.html"), "utf8");
  const chipCats = [...indexHtml.matchAll(/data-cat="([^"]+)"/g)].map((m) => m[1]).filter((c) => c !== "all");
  if ((builtCat.models || []).length >= chipCats.length) {
    for (const catId of chipCats) {
      const matched = filterCatalogModels(builtCat.models, { category: catId });
      assert.ok(
        matched.length >= 1,
        `Category chip data-cat="${catId}" returned 0 models in build/site/data/catalog.json. Run: make site-section SCAD_FILES=models/<section_dir>`
      );
    }
  }
}
assert.equal(filterCatalogModels(models, { category: "gadgets" }).length, 2);
assert.equal(filterCatalogModels(models, { category: "retro" }).length, 1);
assert.equal(filterCatalogModels(models, { category: "retro" })[0].id, "rf11");
assert.equal(filterCatalogModels(models, { query: "combadge" })[0].id, "st01");
// Fuzzy typo & adjacent-transposition tolerance:
assert.equal(filterCatalogModels(models, { query: "amibgram" })[0].id, "ambigram");
assert.equal(filterCatalogModels(models, { query: "kientic sgn" })[0].id, "kinetic_sign");
assert.equal(filterCatalogModels(models, { query: "combdge" })[0].id, "st01");
assert.equal(filterCatalogModels(models, { query: "univrsal trnslator" })[0].id, "st07");
assert.equal(filterCatalogModels(models, { query: "lcars wal frme" })[0].id, "er01");
assert.equal(filterCatalogModels(models, { query: "utpd" })[0].id, "st07");
assert.equal(findAdjacentModel(models, "ambigram", -1).id, "rf11");

// Multi-facet filtering (category, createdBy, mechanism, utility, sortBy) & rich metadata pills
const facetedModels = [
  {
    id: "gt17_dualsense",
    title: "PS5 DualSense Controller Dock",
    description: "PS5 controller stand with rotary dial",
    source_path: "models/gta6_equipment/gt17_dualsense.scad",
    scad_code:
      "st_rotary_axle_post(6.2, 4.4, 6.4, 6.0); st_mag_pocket_bottom(8.28, 3.2); st_breakaway_sprue([0,0],[10,0]);",
    created_by: "sabith + Copilot",
    creators: ["sabith", "Copilot"],
    color_count: 5,
    updated_timestamp: 200,
    variants: [
      { id: "default", label: "Default", metrics: { size_mm: [146, 86, 51], volume_cm3: 42.1, tris: 4686 } },
    ],
  },
  {
    id: "er23_macro",
    title: "Cherry MX Macro Console",
    description: "6-key macro pad with WLED",
    source_path: "models/engineering_room_decor/er23_macro.scad",
    scad_code: "er_cherry_mx_socket(); er_led_strip_channel();",
    created_by: "sabith",
    creators: ["sabith"],
    color_count: 4,
    updated_timestamp: 100,
    variants: [{ id: "default", label: "Default", metrics: { size_mm: [80, 60, 20], volume_cm3: 18.0, tris: 2100 } }],
  },
];
const gtFacets = deriveModelFacets(facetedModels[0]);
assert.equal(gtFacets.category, "gta6");
assert.equal(gtFacets.createdBy, "sabith + Copilot");
assert.ok(gtFacets.mechanisms.includes("rotary"));
assert.ok(gtFacets.mechanisms.includes("magnetic"));
assert.ok(gtFacets.utilities.includes("ps5_gaming"));
const filterOpts = extractCatalogFilterOptions(facetedModels);
assert.ok(filterOpts.creators.some((c) => c.id === "sabith" && c.count === 2));
assert.ok(filterOpts.creators.some((c) => c.id === "Copilot" && c.count === 1));
assert.equal(filterCatalogModels(facetedModels, { createdBy: "Copilot" }).length, 1);
assert.equal(filterCatalogModels(facetedModels, { mechanism: "cherry_mx" })[0].id, "er23_macro");
assert.equal(filterCatalogModels(facetedModels, { utility: "ps5_gaming" })[0].id, "gt17_dualsense");
assert.equal(filterCatalogModels(facetedModels, { sortBy: "size_asc" })[0].id, "er23_macro");
assert.equal(filterCatalogModels(facetedModels, { sortBy: "colors_desc" })[0].id, "gt17_dualsense");
assert.equal(filterCatalogModels(facetedModels, { sortBy: "tris_desc" })[0].id, "gt17_dualsense");
assert.equal(buildModelCardMeta(facetedModels[0]).createdBy, "sabith + Copilot");
assert.ok(buildActiveModelMetaPills(facetedModels[0]).some((p) => p.kind === "creator"));
const colocatedJsStory = resolveModelRealLifeStory({
  id: "sp01_vernal_blooming_iris_planter",
  title: "Vernal Blooming Iris Planter",
  scad_code: [
    "// SP01: Vernal Blooming Iris Planter",
    "// Real-Life Hook: Never kill a desk herb again.",
    "// Problem Solved: Houseplants die of thirst or root rot.",
    "// How to Use at Home: Pour water down the side sight-tube.",
    "// What Fits: Desk herbs and buoyant PLA float.",
    "// Best Spot at Home: Sunny Kitchen Windowsill",
  ].join("\n"),
});
assert.equal(colocatedJsStory.tagline, "Never kill a desk herb again.");
assert.equal(colocatedJsStory.best_room, "Sunny Kitchen Windowsill");

const shareSpecs = buildSocialShareSpecs(models[0]);
assert.equal(shareSpecs.shareUrl, "https://productionnotes.dev/3d-prints/models/ambigram.html");
assert.equal(shareSpecs.platforms.length, 6);
assert.ok(shareSpecs.platforms.some((p) => p.id === "x" && p.href.includes("x.com/intent/tweet")));
assert.ok(shareSpecs.platforms.some((p) => p.id === "reddit" && p.href.includes("reddit.com/submit")));

const dlSpecs = buildVariantDownloadSpecs(
  { page_url: "models/st01.html", scad_url: "assets/scad/st01.scad" },
  {
    threemf_zip_url: "assets/3mf/st01.zip",
    threemf_zip_size_kb: 42.5,
    stl_url: "assets/stl/st01.stl",
    threemf_url: "assets/3mf/st01.3mf",
    plate_threemf_url: "assets/3mf/st01_all_parts_plate.3mf",
    plate_part_count: 6,
    color_threemfs: [{ label: "LCARS Gold", hex: "#f59e0b", url: "assets/3mf/gold.3mf" }],
  }
);
assert.equal(dlSpecs[0].kind, "page");
assert.equal(dlSpecs[1].kind, "threemf_zip");
assert.ok(dlSpecs.some((s) => s.kind === "threemf_plate" && s.label.includes("All 6 Parts Plate")));
assert.equal(dlSpecs.at(-1).kind, "threemf_color");

const dfmBoxes = buildDfmMetricBoxes({
  metrics: {
    is_watertight: true,
    shells: 1,
    size_mm: [40, 50, 20],
    bbox_min: [0, 0, 0],
    bed_area_mm2: 800,
    volume_cm3: 12.3,
    tris: 240,
  },
});
assert.equal(dfmBoxes.length, 8);
assert.equal(
  extractOpticalShowcasePair([
    { angle: "kinetic_state_0", label: "0 deg", url: "a.png" },
    { angle: "kinetic_state_180", label: "180 deg", url: "b.png" },
  ]).items.length,
  2
);

// 3. URL & SEO Service
const parsed = parseInitialHash("#model=kinetic_sign&variant=assembly&tab=source");
assert.equal(parsed.model, "kinetic_sign");
assert.equal(
  buildRouteHash({ modelId: "ambigram", variantId: "default", tabId: "viewer" }),
  "#model=ambigram&variant=default&tab=viewer"
);
assert.ok(buildSeoMetadata(models[0], { id: "default", label: "Default" }).title.includes("3D Ambigram"));

// 4. Viewport & Assembly Animation Domain
assert.equal(resolveMaterialKey("unknown"), "teal");
assert.equal(resolveMaterialKey("gold"), "gold");
assert.ok(computeClippingCutY(50, 100) > 50);
const camPose = computeCameraPose(
  { azimuth_deg: 0, elevation_deg: 88, orthographic: true },
  { sizeY: 40, maxDim: 100 }
);
assert.equal(camPose.orthographic, true);

const {
  canAnimateModelAssembly,
  extractScadAssemblyTargets,
  evaluateAssemblyTimeline,
  splitMeshIntoAssemblyParts,
} = await import("../../../site/js/domains/viewport/assembly-animator.js");
const sampleSprueModel = {
  id: "ce01_diwali_lotus_diya",
  scad_code:
    "mandala_d = 98.0; r_out = mandala_d * 0.5; base_h = 5.8; rotor_r = 40.5; rotor_cx = 97.5; st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0); st_breakaway_sprue([47.5, 0], [58.5, 0], 2.4, 1.0);",
};
assert.equal(canAnimateModelAssembly(sampleSprueModel), true);
assert.equal(canAnimateModelAssembly(sampleSprueModel, { id: "part_b_spitting_doll" }), false);
const extractedAsm = extractScadAssemblyTargets(sampleSprueModel.scad_code);
assert.equal(extractedAsm.sprues.length, 1);
assert.equal(extractedAsm.targets.length, 1);
assert.equal(extractedAsm.targets[0].kind, "rotary");
assert.equal(extractedAsm.targets[0].z, 5.8);
const timeline0 = evaluateAssemblyTimeline(
  [{ id: "part_2", kind: "rotary", fromScad: [97.5, 0, 0], toScad: [0, 0, 5.8], liftHeightMm: 24, rpm: 20 }],
  0,
  0
);
assert.equal(timeline0.sprueVisible, true);
assert.equal(timeline0.poses[0].scadPos[0], 97.5);
const timeline100 = evaluateAssemblyTimeline(
  [{ id: "part_2", kind: "rotary", fromScad: [97.5, 0, 0], toScad: [0, 0, 5.8], liftHeightMm: 24, rpm: 20 }],
  100,
  1.5
);
assert.equal(timeline100.sprueVisible, false);
assert.equal(timeline100.poses[0].scadPos[0], 0);
assert.equal(timeline100.poses[0].scadPos[2], 5.8);
assert.ok(timeline100.poses[0].rotZDeg > 0);

// Verify Perunthachan 6-part print_plate STL assembly rig & coupled cam-cliff / bayonet / whip-slap timeline
const pbsdPlateStlPath = path.join(
  repoRoot,
  "build/site/assets/stl/perunthachan_bridge_spitting_doll/perunthachan_bridge_spitting_doll_print_plate.stl"
);
if (fs.existsSync(pbsdPlateStlPath)) {
  const pbsdScadCode = fs.readFileSync(
    path.join(repoRoot, "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad"),
    "utf8"
  );
  const stlBuf = fs.readFileSync(pbsdPlateStlPath);
  const triCount = stlBuf.readUInt32LE(80);
  const stlPos = new Float32Array(triCount * 9);
  let off = 84;
  for (let t = 0; t < triCount; t++) {
    off += 12;
    for (let k = 0; k < 9; k++) {
      stlPos[t * 9 + k] = stlBuf.readFloatLE(off);
      off += 4;
    }
    off += 2;
  }
  const pbsdRig = splitMeshIntoAssemblyParts(stlPos, pbsdScadCode);
  assert.equal(pbsdRig.canAnimate, true);
  assert.equal(pbsdRig.isPerunthachan, true);
  assert.equal(pbsdRig.partCount, 6);
  assert.equal(pbsdRig.movingParts.length, 5);
  assert.ok(pbsdRig.movingParts.every((mp) => !(mp.toScad[0] === 0 && mp.toScad[1] === 0)));

  const evCocked = evaluateAssemblyTimeline(pbsdRig.movingParts, 86, 0);
  const poseRockerCocked = evCocked.poses.find((p) => p.id === "part_e_cam_rocker");
  const poseSpitterCocked = evCocked.poses.find((p) => p.id === "part_b_spitting_doll");
  assert.ok(poseRockerCocked.tiltXDeg < -20, `Expected Rocker [E] cocked <-20 deg, got ${poseRockerCocked.tiltXDeg}`);
  assert.ok(poseSpitterCocked.scadPos[2] > 11.0, `Expected Spitter [B] lifted >11 mm, got ${poseSpitterCocked.scadPos[2]}`);

  const evSnap = evaluateAssemblyTimeline(pbsdRig.movingParts, 90, 0);
  const poseWhipSnap = evSnap.poses.find((p) => p.id === "part_f_whip_arm");
  assert.equal(evSnap.waterJet?.active, true);
  assert.ok(poseWhipSnap.rotZDeg >= 175, `Expected Whip Arm [F] flung forward >=175 deg, got ${poseWhipSnap.rotZDeg}`);
}

// 5. Ambigram & Kinetic Domains
const ambOpts = normalizeAmbigramOptions({ text1: "dream", text2: "magic", ambigramMode: "dual_view_3d" });
assert.equal(opticalPresetsForCustomMode(ambOpts).length, 2);
const kinOpts = normalizeKineticOptions({ word1: "open", word2: "closed", turnAngle: 250 });
assert.equal(kinOpts.turnAngle, 180);
assert.equal(evaluateKineticSweepCycle(0.3), 0);
assert.equal(evaluateKineticSweepCycle(2.9), 180);

// 6. Runtime UI Controller Execution Test (prevents ReferenceError in selectModel/selectVariant)
const { createCatalogController } = await import("../../../site/js/domains/catalog/catalog-ui.js");
globalThis.document = {
  body: { classList: { toggle() {} } },
  querySelectorAll() {
    return [];
  },
  addEventListener() {},
};
const makeEl = () => ({
  innerHTML: "",
  textContent: "",
  value: "",
  href: "",
  src: "",
  dataset: {},
  classList: { toggle() {}, add() {}, remove() {} },
  setAttribute() {},
  addEventListener() {},
  querySelectorAll() {
    return [];
  },
  showModal() {},
  close() {},
});
const mockDom = new Proxy({}, { get: (t, k) => (t[k] ||= makeEl()) });
const uiStore = createStore({
  catalog: {
    total_models: 3,
    total_variants: 3,
    openscad_version: "2026.10",
    repo_url: "https://github.com/sks/3d-prints",
    models: [
      {
        id: "st01",
        title: "Combadge Dock",
        description: "Test description",
        source_path: "models/startrek_gadgets/st01.scad",
        scad_code: "cube(10);",
        customizer_params: [{ group: "Dimensions", name: "width", default: "50", description: "Width mm" }],
        variants: [
          {
            id: "default",
            label: "Default",
            stl_url: "assets/stl/st01.stl",
            threemf_zip_url: "assets/3mf/st01.zip",
            threemf_guide_md: "# Guide",
            previews: [{ angle: "iso", label: "Iso", url: "assets/png/iso.png" }],
            metrics: {
              is_watertight: true,
              shells: 1,
              size_mm: [40, 50, 20],
              bbox_min: [0, 0, 0],
              bed_area_mm2: 800,
              volume_cm3: 12.3,
              tris: 240,
            },
            validation: { dfm_ok: true, supports_hint: "None" },
          },
        ],
      },
    ],
  },
  activeModel: null,
  activeVariant: null,
  activeCategory: "all",
  activeTab: "viewer",
  sidebarOpen: false,
});
const controller = createCatalogController({
  dom: mockDom,
  store: uiStore,
  onSelectModel: () => {},
  onSelectVariant: () => {},
  onSelectOpticalPreset: () => {},
  onSelectTab: () => {},
});
const testModel = uiStore.getState().catalog.models[0];
const testVariant = testModel.variants[0];
uiStore.setState({ activeModel: testModel, activeVariant: testVariant });
controller.renderHeaderStats(uiStore.getState().catalog);
controller.populateMobileModelSelect();
controller.renderSidebar("");
controller.renderModelOverview(testModel);
controller.renderVariantBar(testModel, testVariant);
controller.renderDownloadActions(testModel, testVariant);
controller.renderOpticalPresetBar([{ label: "0 deg", azimuth_deg: 0, elevation_deg: 45 }]);
controller.renderPngViews(testVariant);
controller.renderDfmSpecs(testVariant);
controller.renderHudSpecs(testVariant.metrics, testVariant.validation, false);
controller.setMobileSidebarOpen(true);
controller.applyActiveTabUi("source");
assert.ok(mockDom.customizerPanel.innerHTML.includes("Dimensions"));
assert.ok(mockDom.dfmMetricsPanel.innerHTML.includes("Watertight"));
assert.ok(mockDom.downloadActions.innerHTML.includes(".ZIP"));
assert.ok(mockDom.shareActions.innerHTML.includes("x.com/intent/tweet"));
assert.ok(mockDom.shareActions.innerHTML.includes("reddit.com/submit"));
assert.ok(mockDom.printGuideBlock.innerHTML.includes("<h1>Guide</h1>"));

const mockThemeDoc = {
  attrs: {},
  documentElement: {
    setAttribute(k, v) {
      mockThemeDoc.attrs[k] = v;
    },
    getAttribute(k) {
      return mockThemeDoc.attrs[k];
    },
  },
  body: {
    setAttribute() {},
    getAttribute() {
      return mockThemeDoc.attrs["data-theme"];
    },
  },
  getElementById() {
    return mockDom.themeToggleBtn;
  },
};
assert.equal(applyTheme("light", mockThemeDoc), "light");
assert.equal(mockThemeDoc.attrs["data-theme"], "light");
assert.equal(toggleTheme(mockThemeDoc), "dark");
assert.equal(mockThemeDoc.attrs["data-theme"], "dark");

const sampleMdHtml = renderMarkdownToHtml(
  "# Guide Title\n\n> **Model ID**: `gt01`\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\n| File | Hex |\n| :--- | :---: |\n| `hull.3mf` | `#1E293B` |\n\n- Sub item"
);
assert.ok(sampleMdHtml.includes("<table>"));
assert.ok(sampleMdHtml.includes('class="md-color-dot"'));
assert.ok(sampleMdHtml.includes('data-component="color-chip"'));
assert.ok(sampleMdHtml.includes('data-component="mermaid-diagram"'));
assert.ok(sampleMdHtml.includes('data-mermaid-source="flowchart LR'));
assert.ok(sampleMdHtml.includes("<blockquote>"));
assert.ok(sampleMdHtml.includes("<ul>"));
const mockPreEl = {
  textContent: "",
  innerHTML: "",
  removeAttribute() {},
};
const mockMermaidCard = {
  attrs: { "data-mermaid-source": "flowchart LR\n  A --> B" },
  dataset: { mermaidSource: "flowchart LR\n  A --> B" },
  getAttribute(k) {
    return this.attrs[k];
  },
  setAttribute(k, v) {
    this.attrs[k] = v;
  },
  querySelector() {
    return mockPreEl;
  },
};
const renderedCount = await renderMermaidDiagrams(
  {
    querySelectorAll() {
      return [mockMermaidCard];
    },
  },
  "light"
);
assert.equal(renderedCount, 1);
assert.equal(mockMermaidCard.attrs["data-diagram-rendered"], "true");
assert.equal(mockMermaidCard.attrs["data-diagram-theme"], "default");
assert.ok(mockPreEl.innerHTML.includes('data-mermaid-svg="true"'));

const mathMdHtml = renderMarkdownToHtml(
  "Gielis formula:\n\n$$\\rho(\\theta) = R \\cdot \\left(\\frac{m \\cdot \\theta}{4}\\right)^{-1/n_1}$$\n\nInline $r_0 \\cdot e^{b\\theta}$"
);
assert.ok(mathMdHtml.includes('data-component="math-block"'));
assert.ok(mathMdHtml.includes('data-component="math-inline"'));
assert.ok(!mathMdHtml.includes("<em>"));
const mockMathBlockEl = {
  attrs: { "data-component": "math-block", "data-math-display": "true", "data-math-tex": "\\rho(\\theta) = R" },
  dataset: { mathDisplay: "true", mathTex: "\\rho(\\theta) = R" },
  innerHTML: "",
  getAttribute(k) {
    return this.attrs[k];
  },
  setAttribute(k, v) {
    this.attrs[k] = v;
  },
};
const mathRenderedCount = await renderMathEquations({
  querySelectorAll() {
    return [mockMathBlockEl];
  },
});
assert.equal(mathRenderedCount, 1);
assert.equal(mockMathBlockEl.attrs["data-math-rendered"], "true");
assert.ok(mockMathBlockEl.innerHTML.includes('class="katex"'));

// Verify Interactive Natural Curves & Math Playgrounds (organic-math-interactive.js)
const {
  evalSuperformulaRadius,
  sampleSuperformulaPoints,
  evalDeCasteljauLevels,
  sampleBezierPetalOutline,
  sampleLogarithmicSpiralRibbon,
  sampleCatenaryArchProfile,
  buildOrganicVesselMeshGeometry,
  samplePhyllotaxisPoints,
  computePhyllotaxisPackingScore,
  sampleTuringCoralMaze,
  sampleCymaticWaveField,
  explainPointMath,
  NATURE_FIDGET_CATALOG_CARDS,
  NATURE_FIDGET_RECIPE_TEMPLATES,
} = await import("../../../site/js/domains/guides/organic-math-interactive.js");

const sfExplain = explainPointMath("superformula", { r: 36, m: 5, n1: 0.72, n2: 1.7, thetaDeg: 72 });
assert.ok(sfExplain.rho > 0 && sfExplain.reason.includes("Lobe Peak"));
const bzExplain = explainPointMath("bezier", { t: 0.5, point: { x: 6, y: 15 } });
assert.ok(Math.abs(bzExplain.w0 + bzExplain.w1 + bzExplain.w2 + bzExplain.w3 - 1.0) < 1e-6);
const spExplain = explainPointMath("spiral", { rStart: 2.2, growth: 0.17, thetaDeg: 360, maxAng: 540 });
assert.ok(spExplain.rLog > 2.2 && spExplain.rTape > spExplain.rLog);
const phyExplain = explainPointMath("phyllotaxis", { index: 21, count: 42, divergenceDeg: 137.508, rMax: 31 });
assert.ok(phyExplain.reason.includes("Seed #21"));

// When n1=n2=n3=2, Gielis Superformula collapses to a constant circle of radius r
assert.ok(Math.abs(evalSuperformulaRadius(37, { r: 30, m: 4, n1: 2, n2: 2, n3: 2 }) - 30) < 1e-6);
const sfPts = sampleSuperformulaPoints({ r: 36, m: 8, n1: 3.5, n2: 5, n3: 5, steps: 64 });
assert.equal(sfPts.length, 64);

const phyPts = samplePhyllotaxisPoints({ count: 34, rMax: 100, divergenceDeg: 137.508 });
assert.equal(phyPts.length, 34);
const goldenScore = computePhyllotaxisPackingScore({ count: 42, rMax: 115, divergenceDeg: 137.508 });
const spokeScore = computePhyllotaxisPackingScore({ count: 42, rMax: 115, divergenceDeg: 90.0 });
assert.ok(goldenScore.score > spokeScore.score);

const coralPaths = sampleTuringCoralMaze({ w: 300, d: 160, freq: 3, bands: 4 });
assert.equal(coralPaths.length, 4);
const cymaticCells = sampleCymaticWaveField({ r: 100, nRadial: 3, mAngular: 6, rings: 8, sectors: 16 });
assert.equal(cymaticCells.length, 128);
assert.ok(NATURE_FIDGET_CATALOG_CARDS.length >= 10);
assert.ok(
  NATURE_FIDGET_RECIPE_TEMPLATES.starfish_wheel
    .buildScad({ theme: "biophilic", m: 5, teeth: 18, r: 34 })
    .includes("include <../../lib/domains/std_domains.scad>")
);

const dc = evalDeCasteljauLevels(0.5, { x: 0, y: 0 }, { x: 10, y: 10 }, { x: 10, y: 20 }, { x: 0, y: 30 });
assert.ok(dc.point.x > 5 && Math.abs(dc.point.y - 15) < 1e-6);
const petal = sampleBezierPetalOutline({ len: 30, w: 14, sway: 4, tipPinch: 0.24, steps: 20 });
assert.ok(petal.polygon.length > 30);

const spiral = sampleLogarithmicSpiralRibbon({ rStart: 1.6, growth: 0.17, maxAng: 540, steps: 40 });
assert.ok(spiral.rEndLog > spiral.rStart * 3);
assert.equal(spiral.logPoints.length, 41);

const arch = sampleCatenaryArchProfile({ w: 52, hRect: 8, crownRatio: 0.54 });
assert.ok(arch.maxCatenaryOverhangDeg <= 46.5);
assert.ok(arch.maxCircleOverhangDeg > 80);

const vessel3d = buildOrganicVesselMeshGeometry({ kind: "gourd", r: 26, h: 36, lobes: 8 });
assert.ok(vessel3d.triangleCount > 500);
assert.ok(vessel3d.scadSnippet.includes("dom_organic_ribbed_vessel_3d"));

const labMdHtml = renderMarkdownToHtml("```organic-lab\nlab: superformula\n```");
assert.ok(labMdHtml.includes('data-component="organic-lab"'));
assert.ok(labMdHtml.includes('data-lab-id="superformula"'));
const workshopLabHtml = renderMarkdownToHtml("```organic-lab\nlab: biomimetic-fidget-workshop\n```");
assert.ok(workshopLabHtml.includes('data-lab-id="biomimetic-fidget-workshop"'));

// Verify Interactive .SCAD / .3MF Filament Wastage Analyzer (Guide #18)
const {
  analyzeScadWastage,
  analyzeMeshFileWastage,
  formatAuditReportMarkdown,
  SAMPLE_BLOATED_SCAD,
  SAMPLE_OPTIMIZED_SCAD,
} = await import("../../../site/js/domains/guides/wastage-analyzer-interactive.js");
const { buildSampleBloated3mfBytes } = await import(
  "../../../site/js/domains/wasm-lab/threemf-reverse-engineer.js"
);

const wasteMdHtml = renderMarkdownToHtml("```wastage-lab\nlab: scad-3mf-auditor\n```");
assert.ok(wasteMdHtml.includes('data-component="wastage-lab"'));
assert.ok(wasteMdHtml.includes('data-lab-id="scad-3mf-auditor"'));

const bloatedScadAudit = analyzeScadWastage(SAMPLE_BLOATED_SCAD, "bloated.scad");
assert.ok(bloatedScadAudit.score < 55, `Expected low score for bloated scad, got ${bloatedScadAudit.score}`);
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "thick_wall_var"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "full_slab_magnet_floor"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "missing_structural_core"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "bosl2_use_trap"));

const optScadAudit = analyzeScadWastage(SAMPLE_OPTIMIZED_SCAD, "optimized.scad");
assert.ok(optScadAudit.score >= 90, `Expected Grade A/A+ for optimized scad, got ${optScadAudit.score}`);
assert.equal(optScadAudit.hasCoreCutter, true);
assert.equal(optScadAudit.hasShapeWall, true);
assert.equal(optScadAudit.hasLocalizedMagBoss, true);

const sample3mfBytes = await buildSampleBloated3mfBytes();
const sample3mfBuf = sample3mfBytes.buffer.slice(
  sample3mfBytes.byteOffset,
  sample3mfBytes.byteOffset + sample3mfBytes.byteLength
);
const meshAudit = await analyzeMeshFileWastage(sample3mfBuf, "bloated.3mf");
assert.equal(meshAudit.kind, "mesh");
assert.ok(meshAudit.volumeCm3 > 10);
assert.ok(meshAudit.meanThicknessMm > 4.0);
assert.equal(meshAudit.zProfile.bins.length, 24);
assert.ok(meshAudit.estSavePct >= 15);
assert.ok(formatAuditReportMarkdown(meshAudit).includes("Filament Wastage Audit Report"));

// Verify Perunthachan 6-Part ([A]->[E]->[B]->[F]->[C]->[D]) Contraption Simulator & Guide #14 Physics Docs
const {
  SETUP_STAGES,
  CONTRAPTION_STAGES,
  computeContraptionKinematics,
  computeSetupAssemblyState,
} = await import("../../../site/js/domains/guides/contraption-animator.js");
const { BLOG_GUIDES } = await import("../../../site/js/domains/guides/guides-data.js");

assert.equal(SETUP_STAGES.length, 4);
assert.equal(CONTRAPTION_STAGES.length, 4);
const setupStart = computeSetupAssemblyState(0.0, { wetMode: true });
const setupDone = computeSetupAssemblyState(1.0, { wetMode: true });
assert.equal(setupStart.posE[2], 0);
assert.equal(setupDone.posE[2], 18);
assert.equal(setupDone.posB[2], 6.8);
assert.equal(setupDone.posC[2], 22.85);
assert.equal(setupDone.waterFill, 1);

const kinCocked = computeContraptionKinematics(0.42, { wetMode: true });
const kinSnap = computeContraptionKinematics(0.56, { wetMode: true });
assert.ok(kinCocked.rockerDeg > 18 && kinCocked.dollZ > 10.2 && kinCocked.whipRotDeg < -10);
assert.ok(kinSnap.gaugeKpa > 100 && kinSnap.jetVelocityMs > 7.5 && kinSnap.whipRotDeg > 20 && kinSnap.slapContact);

const guide14 = BLOG_GUIDES.find((g) => g.number === 14);
assert.ok(guide14, "Expected Guide #14 in BLOG_GUIDES");
for (const token of [
  "Young–Laplace",
  "Clanet & Lasheras",
  "Couette–Poiseuille",
  "Saint-Venant Torsion",
  "Euler–Lagrange Double-Pendulum",
  "[A → E → B → F → C → D]",
  "Aithihyamala",
  "K.C. Velayudhan",
  "Thachu Shastra",
  "part_f_whip_arm",
]) {
  assert.ok(guide14.markdown.includes(token), `Guide #14 markdown missing expected token: ${token}`);
}

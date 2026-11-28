import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { STLLoader } from "three/addons/loaders/STLLoader.js";
import { RoomEnvironment } from "three/addons/environments/RoomEnvironment.js";
import { buildCalligraphicSegmentsMm, generateCalligraphicCandidates } from "./js/glyphs.js";
import {
  buildKineticAssemblyRig,
  buildKineticSlots,
  computeKineticTransforms,
  generateKineticExportMesh,
} from "./js/kinetic-builder.js";
import { generateAmbigramMesh } from "./js/mesh-builder.js";
import {
  buildKineticFilename,
  buildSafeFilename,
  generateCustomKineticScadSource,
  generateCustomScadSource,
} from "./js/scad-generator.js";

const MATERIALS = {
  gold: { color: 0xd4af37, metalness: 0.58, roughness: 0.27, name: "Gold Silk PLA" },
  silver: { color: 0xdce2ea, metalness: 0.62, roughness: 0.25, name: "Silver Silk PLA" },
  teal: { color: 0x2dd4bf, metalness: 0.14, roughness: 0.42, name: "Engineering Teal PLA" },
  charcoal: { color: 0x475569, metalness: 0.08, roughness: 0.62, name: "Bambu Matte Charcoal" },
  terracotta: { color: 0xe07a5f, metalness: 0.1, roughness: 0.52, name: "Terracotta Matte PLA" },
};

const state = {
  catalog: null,
  activeModel: null,
  activeVariant: null,
  activeTab: "viewer",
  activeCategory: "all",
  filteredModels: [],
  sidebarOpen: false,
  activeMaterial: "gold",
  isOrtho: false,
  modelBounds: { size: new THREE.Vector3(80, 80, 80), maxDim: 100, heightY: 80 },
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

// Three.js objects
let renderer, scene, perspCamera, orthoCamera, activeCamera, controls;
let stlLoader;
let bedGroup, meshGroup, currentMesh, currentKineticGroup, bboxHelper;
let clipPlane;
let cameraTween = null;

const dom = {
  headerStats: document.getElementById("headerStats"),
  repoLink: document.getElementById("repoLink"),
  localStlInput: document.getElementById("localStlInput"),
  mobileMenuBtn: document.getElementById("mobileMenuBtn"),
  mobileMenuCount: document.getElementById("mobileMenuCount"),
  sidebarBackdrop: document.getElementById("sidebarBackdrop"),
  catalogSidebar: document.getElementById("catalogSidebar"),
  closeSidebarBtn: document.getElementById("closeSidebarBtn"),
  categoryFilterBar: document.getElementById("categoryFilterBar"),
  prevModelBtn: document.getElementById("prevModelBtn"),
  nextModelBtn: document.getElementById("nextModelBtn"),
  mobileModelSelect: document.getElementById("mobileModelSelect"),
  mobileBrowseDrawerBtn: document.getElementById("mobileBrowseDrawerBtn"),
  modelCountBadge: document.getElementById("modelCountBadge"),
  modelSearch: document.getElementById("modelSearch"),
  modelList: document.getElementById("modelList"),
  activeModelTitle: document.getElementById("activeModelTitle"),
  activeModelPath: document.getElementById("activeModelPath"),
  activeModelUpdated: document.getElementById("activeModelUpdated"),
  activeModelDesc: document.getElementById("activeModelDesc"),
  downloadActions: document.getElementById("downloadActions"),
  variantBar: document.getElementById("variantBar"),
  pngCountBadge: document.getElementById("pngCountBadge"),
  viewerShell: document.getElementById("viewerShell"),
  canvasContainer: document.getElementById("canvasContainer"),
  viewerLoading: document.getElementById("viewerLoading"),
  hudSpecs: document.getElementById("hudSpecs"),
  opticalBar: document.getElementById("opticalBar"),
  orthoToggleBtn: document.getElementById("orthoToggleBtn"),
  materialSwatches: document.getElementById("materialSwatches"),
  toggleBed: document.getElementById("toggleBed"),
  toggleBbox: document.getElementById("toggleBbox"),
  toggleWireframe: document.getElementById("toggleWireframe"),
  toggleAutorotate: document.getElementById("toggleAutorotate"),
  sectionSlider: document.getElementById("sectionSlider"),
  sectionValue: document.getElementById("sectionValue"),
  pngFilmstrip: document.getElementById("pngFilmstrip"),
  openAllPngsBtn: document.getElementById("openAllPngsBtn"),
  opticalPairShowcase: document.getElementById("opticalPairShowcase"),
  pngGalleryGrid: document.getElementById("pngGalleryGrid"),
  dfmMetricsPanel: document.getElementById("dfmMetricsPanel"),
  dfmNotesPanel: document.getElementById("dfmNotesPanel"),
  customizerPanel: document.getElementById("customizerPanel"),
  sourceCodeFilename: document.getElementById("sourceCodeFilename"),
  scadCodeBlock: document.getElementById("scadCodeBlock"),
  copyScadBtn: document.getElementById("copyScadBtn"),
  lightboxDialog: document.getElementById("lightboxDialog"),
  lightboxImg: document.getElementById("lightboxImg"),
  lightboxCaption: document.getElementById("lightboxCaption"),
  lightboxClose: document.getElementById("lightboxClose"),
  openDesignerJumpBtn: document.getElementById("openDesignerJumpBtn"),
  ambigramDesignerCard: document.getElementById("ambigramDesignerCard"),
  designerStatusTag: document.getElementById("designerStatusTag"),
  designerBuildBtn: document.getElementById("designerBuildBtn"),
  downloadCustomScadBtn: document.getElementById("downloadCustomScadBtn"),
  downloadCustomStlBtn: document.getElementById("downloadCustomStlBtn"),
  desText1: document.getElementById("desText1"),
  desText2: document.getElementById("desText2"),
  desMode: document.getElementById("desMode"),
  desCalStyle: document.getElementById("desCalStyle"),
  desCalForm: document.getElementById("desCalForm"),
  desFontFamily: document.getElementById("desFontFamily"),
  desLetterH: document.getElementById("desLetterH"),
  desLetterHVal: document.getElementById("desLetterHVal"),
  desBaseH: document.getElementById("desBaseH"),
  desBaseHVal: document.getElementById("desBaseHVal"),
  desRelief: document.getElementById("desRelief"),
  desReliefVal: document.getElementById("desReliefVal"),
  desLetterW: document.getElementById("desLetterW"),
  desLetterWVal: document.getElementById("desLetterWVal"),
  calCandidatesSection: document.getElementById("calCandidatesSection"),
  calCandidatesLabel: document.getElementById("calCandidatesLabel"),
  calCandidatesStrip: document.getElementById("calCandidatesStrip"),
  spinAllCandidatesBtn: document.getElementById("spinAllCandidatesBtn"),
  openKineticJumpBtn: document.getElementById("openKineticJumpBtn"),
  kineticDesignerCard: document.getElementById("kineticDesignerCard"),
  kineticStatusTag: document.getElementById("kineticStatusTag"),
  kineticBuildBtn: document.getElementById("kineticBuildBtn"),
  downloadKineticScadBtn: document.getElementById("downloadKineticScadBtn"),
  downloadKineticStlBtn: document.getElementById("downloadKineticStlBtn"),
  kinWord1: document.getElementById("kinWord1"),
  kinWord2: document.getElementById("kinWord2"),
  kinExportPart: document.getElementById("kinExportPart"),
  kinTileD: document.getElementById("kinTileD"),
  kinTileDVal: document.getElementById("kinTileDVal"),
  kinRelief: document.getElementById("kinRelief"),
  kinReliefVal: document.getElementById("kinReliefVal"),
  kinPlayBtn: document.getElementById("kinPlayBtn"),
  kinSnap0Btn: document.getElementById("kinSnap0Btn"),
  kinSnap180Btn: document.getElementById("kinSnap180Btn"),
  kinTopCamBtn: document.getElementById("kinTopCamBtn"),
  kinAngleSlider: document.getElementById("kinAngleSlider"),
  kinAngleVal: document.getElementById("kinAngleVal"),
  kinSlotsStrip: document.getElementById("kinSlotsStrip"),
};

function escapeHtml(str) {
  return String(str ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function initThreeViewer(bedSizeMm = [256, 256, 256]) {
  const width = dom.canvasContainer.clientWidth || 900;
  const height = dom.canvasContainer.clientHeight || 540;

  renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, powerPreference: "high-performance" });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
  renderer.setSize(width, height);
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.08;
  renderer.localClippingEnabled = true;
  dom.canvasContainer.appendChild(renderer.domElement);

  scene = new THREE.Scene();

  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
  pmrem.dispose();

  const hemiLight = new THREE.HemisphereLight(0xf8fafc, 0x1e293b, 0.55);
  scene.add(hemiLight);

  const keyLight = new THREE.DirectionalLight(0xffffff, 1.15);
  keyLight.position.set(160, 260, 180);
  scene.add(keyLight);

  const rimLight = new THREE.DirectionalLight(0x93c5fd, 0.55);
  rimLight.position.set(-180, 140, -160);
  scene.add(rimLight);

  perspCamera = new THREE.PerspectiveCamera(38, width / height, 0.5, 4000);
  perspCamera.position.set(170, 135, 170);

  const frustum = 180;
  const aspect = width / height;
  orthoCamera = new THREE.OrthographicCamera(
    (-frustum * aspect) / 2,
    (frustum * aspect) / 2,
    frustum / 2,
    -frustum / 2,
    -2000,
    4000
  );
  orthoCamera.position.copy(perspCamera.position);

  activeCamera = perspCamera;

  controls = new OrbitControls(activeCamera, renderer.domElement);
  controls.enableDamping = true;
  controls.dampingFactor = 0.07;
  controls.target.set(0, 35, 0);
  controls.maxDistance = 1500;
  controls.minDistance = 12;

  clipPlane = new THREE.Plane(new THREE.Vector3(0, -1, 0), 1000);

  bedGroup = createBambuBuildPlate(bedSizeMm[0] || 256, bedSizeMm[1] || 256);
  scene.add(bedGroup);

  meshGroup = new THREE.Group();
  scene.add(meshGroup);

  stlLoader = new STLLoader();

  const resizeObserver = new ResizeObserver(() => onResize());
  resizeObserver.observe(dom.canvasContainer);

  renderer.setAnimationLoop((now) => {
    if (state.kineticPlaying && currentKineticGroup && state.kineticRigData) {
      const dt = state.kineticLastTs ? Math.min(0.06, (now - state.kineticLastTs) / 1000) : 0.016;
      state.kineticLastTs = now;
      // Full cycle = 5.2s (0.7s hold at 0°, 1.9s sweep to 180°, 0.7s hold at 180°, 1.9s sweep to 0°)
      state.kineticAnimClock = (state.kineticAnimClock + dt) % 5.2;
      const t = state.kineticAnimClock;
      let deg = 0;
      if (t < 0.7) {
        deg = 0;
      } else if (t < 2.6) {
        const u = (t - 0.7) / 1.9;
        deg = 180 * (u < 0.5 ? 2 * u * u : 1 - Math.pow(-2 * u + 2, 2) / 2);
      } else if (t < 3.3) {
        deg = 180;
      } else {
        const u = (t - 3.3) / 1.9;
        deg = 180 * (1 - (u < 0.5 ? 2 * u * u : 1 - Math.pow(-2 * u + 2, 2) / 2));
      }
      setKineticTurnAngle(deg, { fromLoop: true });
    } else {
      state.kineticLastTs = now;
    }

    if (cameraTween) {
      const t = Math.min(1, (performance.now() - cameraTween.start) / cameraTween.duration);
      const ease = 1 - Math.pow(1 - t, 3);
      activeCamera.position.lerpVectors(cameraTween.fromPos, cameraTween.toPos, ease);
      controls.target.lerpVectors(cameraTween.fromTarget, cameraTween.toTarget, ease);
      if (activeCamera.isOrthographicCamera && cameraTween.toZoom) {
        activeCamera.zoom = THREE.MathUtils.lerp(cameraTween.fromZoom, cameraTween.toZoom, ease);
        activeCamera.updateProjectionMatrix();
      }
      if (t >= 1) cameraTween = null;
    }
    controls.update();
    renderer.render(scene, activeCamera);
  });
}

function createBambuBuildPlate(bedX = 256, bedY = 256) {
  const group = new THREE.Group();

  // Textured PEI plate surface slightly below Y=0 to prevent z-fighting with Z=0 bottom faces
  const plateGeo = new THREE.BoxGeometry(bedX, 1.4, bedY);
  const plateMat = new THREE.MeshStandardMaterial({
    color: 0x161e2e,
    roughness: 0.85,
    metalness: 0.15,
  });
  const plate = new THREE.Mesh(plateGeo, plateMat);
  plate.position.set(0, -0.75, 0);
  group.add(plate);

  // Front alignment lip (+Z in Three.js == -Y front edge in OpenSCAD)
  const tabGeo = new THREE.BoxGeometry(64, 1.4, 10);
  const tab = new THREE.Mesh(tabGeo, plateMat);
  tab.position.set(0, -0.75, bedY / 2 + 5);
  group.add(tab);

  const grid = new THREE.GridHelper(bedX, 16, 0x2dd4bf, 0x26354d);
  grid.position.y = -0.03;
  if (Array.isArray(grid.material)) {
    grid.material.forEach((m) => {
      m.transparent = true;
      m.opacity = 0.45;
    });
  } else {
    grid.material.transparent = true;
    grid.material.opacity = 0.45;
  }
  group.add(grid);

  // OpenSCAD CAD Axis Triad at front-left corner of plate: +X Red (right), +Y Green (back -> -Z), +Z Blue (up -> +Y)
  const origin = new THREE.Vector3(-bedX / 2 + 8, 0.2, bedY / 2 - 8);
  const axisLen = 22;
  group.add(new THREE.ArrowHelper(new THREE.Vector3(1, 0, 0), origin, axisLen, 0xef4444, 4, 2.5));
  group.add(new THREE.ArrowHelper(new THREE.Vector3(0, 0, -1), origin, axisLen, 0x22c55e, 4, 2.5));
  group.add(new THREE.ArrowHelper(new THREE.Vector3(0, 1, 0), origin, axisLen, 0x3b82f6, 4, 2.5));

  return group;
}

function onResize() {
  if (!renderer || !dom.canvasContainer) return;
  const w = dom.canvasContainer.clientWidth;
  const h = dom.canvasContainer.clientHeight;
  if (w === 0 || h === 0) return;

  renderer.setSize(w, h);
  perspCamera.aspect = w / h;
  perspCamera.updateProjectionMatrix();

  const frustum = Math.max(state.modelBounds.maxDim * 1.65, 90);
  const aspect = w / h;
  orthoCamera.left = (-frustum * aspect) / 2;
  orthoCamera.right = (frustum * aspect) / 2;
  orthoCamera.top = frustum / 2;
  orthoCamera.bottom = -frustum / 2;
  orthoCamera.updateProjectionMatrix();
}

function setProjectionMode(useOrtho) {
  if (state.isOrtho === useOrtho) return;
  const prevCam = activeCamera;
  state.isOrtho = useOrtho;
  activeCamera = useOrtho ? orthoCamera : perspCamera;
  activeCamera.position.copy(prevCam.position);
  activeCamera.up.set(0, 1, 0);

  if (useOrtho) {
    onResize();
    orthoCamera.zoom = 1.0;
    orthoCamera.updateProjectionMatrix();
  }

  controls.object = activeCamera;
  controls.update();
  dom.orthoToggleBtn.classList.toggle("active", useOrtho);
}

function buildMeshMaterial() {
  const preset = MATERIALS[state.activeMaterial] || MATERIALS.teal;
  const pct = Number(dom.sectionSlider.value);
  return new THREE.MeshStandardMaterial({
    color: preset.color,
    metalness: preset.metalness,
    roughness: preset.roughness,
    wireframe: dom.toggleWireframe.checked,
    side: pct < 100 ? THREE.DoubleSide : THREE.FrontSide,
    clippingPlanes: pct < 100 ? [clipPlane] : [],
    clipShadows: true,
  });
}

function clearSceneModelObjects() {
  if (currentMesh) {
    meshGroup.remove(currentMesh);
    currentMesh.geometry.dispose();
    currentMesh.material.dispose();
    currentMesh = null;
  }
  if (currentKineticGroup) {
    meshGroup.remove(currentKineticGroup);
    currentKineticGroup.traverse((obj) => {
      if (obj.isMesh) {
        obj.geometry?.dispose();
        obj.material?.dispose();
      }
    });
    currentKineticGroup = null;
  }
  if (bboxHelper) {
    scene.remove(bboxHelper);
    bboxHelper.dispose?.();
    bboxHelper = null;
  }
}

function applyGeometryToScene(geometry, labelMeta = null) {
  state.kineticPlaying = false;
  if (dom.kinPlayBtn) dom.kinPlayBtn.textContent = "▶ Animate 0° ↔ 180°";
  clearSceneModelObjects();

  geometry.computeVertexNormals();
  geometry.computeBoundingBox();

  // Rotate from OpenSCAD Z-up (X right, Y back, Z up) to Three.js Y-up (X right, Y up, Z front = -Y_scad)
  // Proper right-handed rotation Rx(-90 deg): (x, y, z) -> (x, z, -y); preserves winding & text orientation!
  geometry.rotateX(-Math.PI / 2);
  geometry.computeBoundingBox();

  const box = geometry.boundingBox;
  const center = new THREE.Vector3();
  const size = new THREE.Vector3();
  box.getCenter(center);
  box.getSize(size);

  // Center X/Z horizontally on build plate; keep exact Z=0 bed contact (lift only if min_y < -0.05)
  const liftY = box.min.y < -0.05 ? -box.min.y : 0;
  geometry.translate(-center.x, liftY, -center.z);
  geometry.computeBoundingBox();

  const finalBox = geometry.boundingBox;
  finalBox.getSize(size);
  const maxDim = Math.max(size.x, size.y, size.z, 10);
  state.modelBounds = { size, maxDim, heightY: finalBox.max.y };

  currentMesh = new THREE.Mesh(geometry, buildMeshMaterial());
  meshGroup.add(currentMesh);

  bboxHelper = new THREE.Box3Helper(finalBox, 0x2dd4bf);
  bboxHelper.visible = dom.toggleBbox.checked;
  scene.add(bboxHelper);

  updateClippingPlane();
  onResize();
  flyCameraTo("iso", { immediate: false });

  if (labelMeta) {
    const triCount = Math.round(geometry.attributes.position.count / 3);
    renderHudSpecs({
      size_mm: [size.x, size.z, size.y],
      tris: triCount,
      customLabel: labelMeta,
    });
  }
}

function loadVariantMesh(variant) {
  if (!variant?.stl_url) {
    dom.viewerLoading.textContent = "No 3D STL mesh available for this variant.";
    dom.viewerLoading.classList.remove("hidden");
    return;
  }

  dom.viewerLoading.textContent = "Loading 3D mesh…";
  dom.viewerLoading.classList.remove("hidden");

  stlLoader.load(
    variant.stl_url,
    (geometry) => {
      dom.viewerLoading.classList.add("hidden");
      applyGeometryToScene(geometry);
      renderHudSpecs(variant.metrics, variant.validation, variant.is_assembly);
    },
    undefined,
    (err) => {
      console.error("Failed to load STL:", err);
      dom.viewerLoading.textContent = "Could not load STL mesh.";
    }
  );
}

function flyCameraTo(preset, opts = {}) {
  const { size, maxDim } = state.modelBounds;
  const target = new THREE.Vector3(0, Math.max(size.y * 0.42, 6), 0);
  const dist = Math.max(maxDim * 1.95, 55);

  let offset = new THREE.Vector3(dist * 0.72, dist * 0.56, dist * 0.72);
  if (preset === "front") offset.set(0, dist * 0.14, dist * 1.2);
  else if (preset === "back") offset.set(0, dist * 0.14, -dist * 1.2);
  else if (preset === "right") offset.set(dist * 1.2, dist * 0.14, 0);
  else if (preset === "left") offset.set(-dist * 1.2, dist * 0.14, 0);
  else if (preset === "top") offset.set(0, dist * 1.35, 0.01);
  else if (preset === "bottom") offset.set(0, -dist * 1.35, 0.01);
  else if (typeof preset === "object" && preset !== null) {
    // OpenSCAD azimuth: 0 = front (+Z in Three), +45 = front-right (+X, +Z), 180 = back (-Z)
    const az = THREE.MathUtils.degToRad(preset.azimuth_deg ?? 0);
    const el = THREE.MathUtils.degToRad(preset.elevation_deg ?? 35);
    const horiz = dist * 1.22 * Math.cos(el);
    offset.set(horiz * Math.sin(az), dist * 1.22 * Math.sin(el), horiz * Math.cos(az));
    if (typeof preset.orthographic === "boolean") {
      setProjectionMode(preset.orthographic);
    }
  }

  const toPos = target.clone().add(offset);
  if (opts.immediate) {
    activeCamera.position.copy(toPos);
    controls.target.copy(target);
    controls.update();
    return;
  }

  cameraTween = {
    start: performance.now(),
    duration: 420,
    fromPos: activeCamera.position.clone(),
    toPos,
    fromTarget: controls.target.clone(),
    toTarget: target,
    fromZoom: activeCamera.zoom,
    toZoom: 1.05,
  };
}

function updateClippingPlane() {
  const pct = Number(dom.sectionSlider.value);
  dom.sectionValue.textContent = `${pct}%`;
  const cutY = (pct / 100) * Math.max(state.modelBounds.heightY, 1) + 0.05;
  clipPlane.constant = cutY;
  if (currentMesh) {
    currentMesh.material.dispose();
    currentMesh.material = buildMeshMaterial();
  }
  if (currentKineticGroup) {
    currentKineticGroup.traverse((obj) => {
      if (obj.isMesh && obj.material) {
        obj.material.clippingPlanes = pct < 100 ? [clipPlane] : [];
        obj.material.side = pct < 100 ? THREE.DoubleSide : THREE.FrontSide;
        obj.material.needsUpdate = true;
      }
    });
  }
}

function renderHudSpecs(metrics, validation = null, isAssembly = false) {
  if (!metrics) {
    dom.hudSpecs.innerHTML = "";
    return;
  }
  const [sx, sy, sz] = metrics.size_mm || [0, 0, 0];
  const tris = (metrics.tris || 0).toLocaleString();
  let statusChip = "";
  if (metrics.customLabel) {
    statusChip = `<div class="hud-chip">Local File: <strong>${escapeHtml(metrics.customLabel)}</strong></div>`;
  } else if (isAssembly) {
    statusChip = `<div class="hud-chip">Mode: <strong>Posed Visual Assembly</strong></div>`;
  } else if (validation) {
    const label = validation.dfm_ok ? "Watertight · Z=0 Print-Ready" : "Manifold OK · Check DFM Notes";
    statusChip = `<div class="hud-chip">DFM: <strong>${label}</strong></div>`;
  }

  dom.hudSpecs.innerHTML = `
    <div class="hud-chip">Size: <strong>${sx.toFixed(1)} × ${sy.toFixed(1)} × ${sz.toFixed(1)} mm</strong></div>
    <div class="hud-chip">Mesh: <strong>${tris} tris</strong></div>
    ${statusChip}
  `;
}

function getModelCategory(model) {
  const sp = (model?.source_path || "").toLowerCase();
  if (sp.includes("engineering_room_decor/")) return "decor";
  if (sp.includes("startrek_gadgets/")) return "gadgets";
  return "featured";
}

function setMobileSidebarOpen(open) {
  state.sidebarOpen = Boolean(open);
  if (dom.catalogSidebar) {
    dom.catalogSidebar.classList.toggle("is-open", state.sidebarOpen);
  }
  if (dom.sidebarBackdrop) {
    dom.sidebarBackdrop.classList.toggle("hidden", !state.sidebarOpen);
  }
  if (dom.mobileMenuBtn) {
    dom.mobileMenuBtn.setAttribute("aria-expanded", String(state.sidebarOpen));
  }
  document.body.classList.toggle("drawer-open", state.sidebarOpen);
}

function populateMobileModelSelect() {
  if (!dom.mobileModelSelect || !state.catalog?.models) return;
  const groups = {
    featured: { label: "✦ Featured Generators & Boxes", items: [] },
    decor: { label: "🛠 Engineering Room Decor (35)", items: [] },
    gadgets: { label: "🖖 Star Trek Everyday Gadgets (50)", items: [] },
  };
  for (const m of state.catalog.models) {
    const cat = getModelCategory(m);
    groups[cat].items.push(m);
  }

  let html = "";
  for (const group of Object.values(groups)) {
    if (!group.items.length) continue;
    html += `<optgroup label="${escapeHtml(group.label)}">`;
    for (const m of group.items) {
      const sel = state.activeModel?.id === m.id ? " selected" : "";
      html += `<option value="${escapeHtml(m.id)}"${sel}>${escapeHtml(m.title)}</option>`;
    }
    html += `</optgroup>`;
  }
  dom.mobileModelSelect.innerHTML = html;
  if (state.activeModel) {
    dom.mobileModelSelect.value = state.activeModel.id;
  }
  if (dom.mobileMenuCount) {
    dom.mobileMenuCount.textContent = `Models (${state.catalog.models.length})`;
  }
}

function stepAdjacentModel(delta) {
  const list = state.filteredModels?.length ? state.filteredModels : state.catalog?.models || [];
  if (!list.length) return;
  const curIdx = list.findIndex((m) => m.id === state.activeModel?.id);
  const nextIdx = curIdx === -1 ? 0 : (curIdx + delta + list.length) % list.length;
  selectModel(list[nextIdx]);
}

function renderSidebar(filterText = "") {
  const q = filterText.trim().toLowerCase();
  const models = state.catalog.models.filter((m) => {
    if (state.activeCategory !== "all" && getModelCategory(m) !== state.activeCategory) {
      return false;
    }
    if (!q) return true;
    return (
      m.title.toLowerCase().includes(q) ||
      m.source_path.toLowerCase().includes(q) ||
      m.variants.some((v) => v.label.toLowerCase().includes(q))
    );
  });

  state.filteredModels = models;
  dom.modelCountBadge.textContent = String(models.length);
  dom.modelList.innerHTML = models
    .map((m) => {
      const active = state.activeModel?.id === m.id ? "active" : "";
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
      const model = state.catalog.models.find((x) => x.id === btn.dataset.modelId);
      if (model) {
        selectModel(model);
        setMobileSidebarOpen(false);
        if (window.innerWidth <= 960) {
          window.scrollTo({ top: 0, behavior: "smooth" });
        }
      }
    });
  });
}

function selectModel(model, preferredVariantId = null) {
  state.activeModel = model;
  const variant =
    model.variants.find((v) => v.id === preferredVariantId) || model.variants[0] || null;
  renderSidebar(dom.modelSearch.value);
  if (dom.mobileModelSelect) {
    dom.mobileModelSelect.value = model.id;
  }

  dom.activeModelTitle.textContent = model.title;
  dom.activeModelPath.textContent = model.source_path;
  if (model.updated_iso) {
    const dateStr = new Date(model.updated_iso).toLocaleDateString(undefined, {
      year: "numeric",
      month: "short",
      day: "numeric",
    });
    const sha = model.commit_sha ? ` · ${model.commit_sha}` : "";
    dom.activeModelUpdated.textContent = `Updated ${dateStr}${sha}`;
  } else {
    dom.activeModelUpdated.textContent = "";
  }
  dom.activeModelDesc.textContent = model.description || "";

  dom.sourceCodeFilename.textContent = model.source_path;
  dom.scadCodeBlock.textContent = model.scad_code || "// Source unavailable";
  renderCustomizerParams(model.customizer_params || []);

  // Show interactive Designer card matching the active project
  if (dom.ambigramDesignerCard) {
    const isAmbigram = model.id === "ambigram";
    dom.ambigramDesignerCard.classList.toggle("hidden", !isAmbigram);
    if (isAmbigram) {
      refreshCalligraphicCandidateStrip({ autoSelectFirst: true });
    }
  }
  if (dom.kineticDesignerCard) {
    const isKinetic = model.id === "kinetic_sign";
    dom.kineticDesignerCard.classList.toggle("hidden", !isKinetic);
    if (!isKinetic) {
      state.kineticPlaying = false;
    } else {
      renderKineticSlotsSummary();
    }
  }

  if (variant) {
    selectVariant(variant);
  }
}

function selectVariant(variant) {
  state.activeVariant = variant;
  setActiveMaterial(variant.material || "teal", { rebuildMesh: false });

  if (state.activeModel?.id === "ambigram" && dom.desMode) {
    const validModes = ["calligraphic_180", "dual_view_3d", "rotational_180", "lenticular_180"];
    if (validModes.includes(variant.id)) {
      dom.desMode.value = variant.id;
      syncDesignerFieldVisibility();
    }
  }
  if (state.activeModel?.id === "kinetic_sign" && dom.kinExportPart) {
    const validParts = [
      "assembly",
      "base_frame",
      "gear_left",
      "gear_right",
      "sun_gear",
      "planet_1to1",
      "planet_3to2",
      "letter_1",
      "letter_2",
      "letter_3",
      "letter_4",
    ];
    if (validParts.includes(variant.id) && variant.id !== "assembly") {
      dom.kinExportPart.value = variant.id;
    }
  }

  // Reset cross-section slider when switching parts
  dom.sectionSlider.value = "100";
  dom.sectionValue.textContent = "100%";
  setProjectionMode(false);

  // Render variant pills
  dom.variantBar.innerHTML = state.activeModel.variants
    .map((v) => {
      const cls = v.id === variant.id ? "variant-pill active" : "variant-pill";
      return `<button class="${cls}" data-variant-id="${escapeHtml(v.id)}">${escapeHtml(v.label)}</button>`;
    })
    .join("");

  dom.variantBar.querySelectorAll(".variant-pill").forEach((btn) => {
    btn.addEventListener("click", () => {
      const found = state.activeModel.variants.find((v) => v.id === btn.dataset.variantId);
      if (found) selectVariant(found);
    });
  });

  // Render download buttons
  const dl = [];
  if (state.activeModel.page_url) {
    dl.push(
      `<a class="btn btn-ghost" href="${escapeHtml(state.activeModel.page_url)}" title="Open dedicated static model specification &amp; download page">Model Page ↗</a>`
    );
  }
  if (state.activeModel.scad_url) {
    dl.push(
      `<a class="btn btn-secondary" href="${escapeHtml(state.activeModel.scad_url)}" download>↓ .SCAD</a>`
    );
  }
  if (variant.stl_url) {
    const kb = variant.stl_size_kb ? ` (${variant.stl_size_kb} KB)` : "";
    dl.push(
      `<a class="btn btn-primary" href="${escapeHtml(variant.stl_url)}" download>↓ .STL${escapeHtml(kb)}</a>`
    );
  }
  if (variant.threemf_url) {
    dl.push(
      `<a class="btn btn-secondary" href="${escapeHtml(variant.threemf_url)}" download>↓ .3MF (All)</a>`
    );
  }
  if (Array.isArray(variant.color_threemfs) && variant.color_threemfs.length > 0) {
    for (const c of variant.color_threemfs) {
      dl.push(
        `<a class="btn btn-secondary" href="${escapeHtml(c.url)}" download title="Download ${escapeHtml(c.label)} color layer (.3MF)"><span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:${escapeHtml(c.hex)};margin-right:5px;vertical-align:middle;border:1px solid rgba(255,255,255,0.35)"></span>↓ .3MF (${escapeHtml(c.label)})</a>`
      );
    }
  }
  dom.downloadActions.innerHTML = dl.join("");

  // Optical Ambigram camera buttons in 3D viewer
  const presets = variant.optical_presets || [];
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
        if (preset) flyCameraTo(preset);
      });
    });
  } else {
    dom.opticalBar.classList.add("hidden");
    dom.opticalBar.innerHTML = "";
  }

  // Update PNG filmstrip + gallery + DFM metrics
  renderPngViews(variant);
  renderDfmSpecs(variant);
  updateDocumentSeo(state.activeModel, variant);
  if (state.activeModel?.id === "kinetic_sign" && variant.id === "assembly") {
    rebuildCustomKinetic3D({ autoPlay: false });
  } else {
    loadVariantMesh(variant);
  }
  syncUrlHash();
}

function syncUrlHash() {

function renderPngViews(variant) {
  const previews = variant.previews || [];
  dom.pngCountBadge.textContent = String(previews.length);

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

  // Optical / Kinematic dual-state highlight banner if ambigram or kinetic state views exist
  const opticalAngles = previews.filter(
    (p) => p.angle.startsWith("ambigram_") || p.angle.startsWith("kinetic_state_")
  );
  if (opticalAngles.length >= 2) {
    dom.opticalPairShowcase.classList.remove("hidden");
    const bannerTitle = opticalAngles[0].angle.startsWith("kinetic_")
      ? "Kinematic Word 1 (0°) ↔ Word 2 (180°) Verification Renders"
      : "Optical Dual-Angle Verification Renders";
    dom.opticalPairShowcase.innerHTML = `
      <h3>${bannerTitle}</h3>
      <div class="optical-pair-grid">
        ${opticalAngles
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

  document.querySelectorAll(".png-thumb-btn, .gallery-card").forEach((el) => {
    el.addEventListener("click", () => openLightbox(el.dataset.url, el.dataset.label));
  });
}

function renderDfmSpecs(variant) {
  const m = variant.metrics;
  const val = variant.validation;
  if (!m) {
    dom.dfmMetricsPanel.innerHTML = `<p class="muted-small">Metrics unavailable for this target.</p>`;
    dom.dfmNotesPanel.innerHTML = "";
    return;
  }

  const [sx, sy, sz] = m.size_mm || [0, 0, 0];
  const minZ = m.bbox_min ? m.bbox_min[2] : 0;
  const boxes = [
    ["Watertight 2-Manifold", m.is_watertight ? "Yes (0 open edges)" : "No"],
    ["Connected Shells", String(m.shells ?? "—")],
    ["Dimensions (X×Y×Z)", `${sx.toFixed(1)} × ${sy.toFixed(1)} × ${sz.toFixed(1)} mm`],
    ["Min Z (Bed Plane)", `${minZ >= 0 ? "+" : ""}${minZ.toFixed(2)} mm`],
    ["1st-Layer Bed Area", `${(m.bed_area_mm2 ?? 0).toFixed(0)} mm²`],
    ["Volume", `${(m.volume_cm3 ?? 0).toFixed(2)} cm³`],
    ["Triangles", (m.tris ?? 0).toLocaleString()],
    ["Supports Guidance", val?.supports_hint || (variant.is_assembly ? "Visual pose only" : "Auto")],
  ];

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

  if (variant.is_assembly) {
    dom.dfmNotesPanel.innerHTML =
      "Note: <code>part=\"assembly\"</code> poses all components in assembled 3D space for visual inspection. Select individual part tabs above to download Z=0 print-oriented STLs/3MFs.";
  } else if (val?.dfm_issues?.length) {
    dom.dfmNotesPanel.innerHTML = `DFM Advisories: ${val.dfm_issues.map(escapeHtml).join(" · ")}`;
  } else {
    dom.dfmNotesPanel.innerHTML =
      "All Bambu Lab FDM checks passed: watertight 2-manifold mesh resting flat on Z = 0 within the 256 × 256 × 256 mm build volume.";
  }
}

function renderCustomizerParams(params) {
  if (!params.length) {
    dom.customizerPanel.innerHTML = `<p class="muted-small">No Customizer parameters declared.</p>`;
    return;
  }
  const grouped = new Map();
  for (const p of params) {
    if (!grouped.has(p.group)) grouped.set(p.group, []);
    grouped.get(p.group).push(p);
  }

  let html = "";
  for (const [group, items] of grouped.entries()) {
    html += `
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
    `;
  }
  dom.customizerPanel.innerHTML = html;
}

function setActiveMaterial(matKey, { rebuildMesh = true } = {}) {
  state.activeMaterial = MATERIALS[matKey] ? matKey : "teal";
  dom.materialSwatches.querySelectorAll(".swatch").forEach((btn) => {
    btn.classList.toggle("active", btn.dataset.mat === state.activeMaterial);
  });
  if (rebuildMesh && currentMesh) {
    currentMesh.material.dispose();
    currentMesh.material = buildMeshMaterial();
  }
}

function setActiveTab(tabId) {
  state.activeTab = tabId;
  document.querySelectorAll(".mode-tab").forEach((btn) => {
    const active = btn.dataset.tab === tabId;
    btn.classList.toggle("active", active);
    btn.setAttribute("aria-selected", String(active));
  });
  document.querySelectorAll(".tab-panel").forEach((panel) => {
    panel.classList.toggle("active", panel.id === `tab-${tabId}`);
  });
  if (tabId === "viewer") {
    requestAnimationFrame(() => onResize());
  }
  syncUrlHash();
}

function openLightbox(url, caption) {
  if (!url) return;
  dom.lightboxImg.src = url;
  dom.lightboxCaption.textContent = `${state.activeModel?.title || ""} — ${state.activeVariant?.label || ""} (${caption})`;
  dom.lightboxDialog.showModal();
}

function updateDocumentSeo(model, variant) {
  if (!model) return;
  const varSuffix = variant && variant.id !== "default" ? ` (${variant.label})` : "";
  const fullTitle = `${model.title}${varSuffix} — Free Parametric OpenSCAD, .STL & .3MF | 3D Prints Studio`;
  document.title = fullTitle;

  const desc =
    model.description ||
    `Download print-ready parametric OpenSCAD (.scad), watertight .STL, and multi-color .3MF files for ${model.title}, validated for Bambu Lab FDM 3D printers.`;

  const setMeta = (id, attr, val) => {
    const el = document.getElementById(id);
    if (el && val) el.setAttribute(attr, val);
  };
  setMeta("metaDescription", "content", desc);
  setMeta("ogTitle", "content", fullTitle);
  setMeta("ogDescription", "content", desc);
  setMeta("twitterTitle", "content", fullTitle);
  setMeta("twitterDescription", "content", desc);
}
  if (!state.activeModel || !state.activeVariant) return;
  const params = new URLSearchParams({
    model: state.activeModel.id,
    variant: state.activeVariant.id,
    tab: state.activeTab,
  });
  history.replaceState(null, "", `#${params.toString()}`);
}

function parseInitialHash() {
  const raw = window.location.hash.replace(/^#/, "");
  const params = new URLSearchParams(raw);
  return {
    model: params.get("model"),
    variant: params.get("variant"),
    tab: params.get("tab"),
  };
}

function bindUiEvents() {
  dom.modelSearch.addEventListener("input", (e) => renderSidebar(e.target.value));

  dom.mobileMenuBtn?.addEventListener("click", () => {
    setMobileSidebarOpen(!state.sidebarOpen);
    if (state.sidebarOpen) {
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
    if (e.key === "Escape" && state.sidebarOpen) {
      setMobileSidebarOpen(false);
    }
  });

  dom.categoryFilterBar?.querySelectorAll(".cat-chip").forEach((chip) => {
    chip.addEventListener("click", () => {
      state.activeCategory = chip.dataset.cat || "all";
      dom.categoryFilterBar.querySelectorAll(".cat-chip").forEach((el) => {
        el.classList.toggle("active", el === chip);
      });
      renderSidebar(dom.modelSearch.value);
    });
  });

  dom.mobileModelSelect?.addEventListener("change", (e) => {
    const found = state.catalog?.models.find((m) => m.id === e.target.value);
    if (found) {
      selectModel(found);
      setMobileSidebarOpen(false);
    }
  });

  dom.prevModelBtn?.addEventListener("click", () => stepAdjacentModel(-1));
  dom.nextModelBtn?.addEventListener("click", () => stepAdjacentModel(1));

  window.addEventListener("hashchange", () => {
    if (!state.catalog) return;
    const h = parseInitialHash();
    const targetModel = state.catalog.models.find((m) => m.id === h.model);
    if (targetModel && targetModel.id !== state.activeModel?.id) {
      selectModel(targetModel, h.variant);
    } else if (targetModel && h.variant && h.variant !== state.activeVariant?.id) {
      const v = targetModel.variants.find((x) => x.id === h.variant);
      if (v) selectVariant(v);
    }
    if (h.tab && ["viewer", "gallery", "source"].includes(h.tab) && h.tab !== state.activeTab) {
      setActiveTab(h.tab);
    }
  });

  document.querySelectorAll(".mode-tab").forEach((btn) => {
    btn.addEventListener("click", () => setActiveTab(btn.dataset.tab));
  });

  dom.openAllPngsBtn.addEventListener("click", () => setActiveTab("gallery"));

  document.querySelectorAll("[data-cam]").forEach((btn) => {
    btn.addEventListener("click", () => flyCameraTo(btn.dataset.cam));
  });

  dom.orthoToggleBtn.addEventListener("click", () => setProjectionMode(!state.isOrtho));

  dom.materialSwatches.querySelectorAll(".swatch").forEach((btn) => {
    btn.addEventListener("click", () => setActiveMaterial(btn.dataset.mat));
  });

  dom.toggleBed.addEventListener("change", () => {
    if (bedGroup) bedGroup.visible = dom.toggleBed.checked;
  });

  dom.toggleBbox.addEventListener("change", () => {
    if (bboxHelper) bboxHelper.visible = dom.toggleBbox.checked;
  });

  dom.toggleWireframe.addEventListener("change", () => {
    if (currentMesh) currentMesh.material.wireframe = dom.toggleWireframe.checked;
    if (currentKineticGroup) {
      currentKineticGroup.traverse((obj) => {
        if (obj.isMesh && obj.material) obj.material.wireframe = dom.toggleWireframe.checked;
      });
    }
  });

  dom.toggleAutorotate.addEventListener("change", () => {
    if (controls) controls.autoRotate = dom.toggleAutorotate.checked;
  });

  dom.sectionSlider.addEventListener("input", () => updateClippingPlane());

  dom.copyScadBtn.addEventListener("click", async () => {
    const codeToCopy = dom.scadCodeBlock.textContent || state.activeModel?.scad_code;
    if (!codeToCopy) return;
    await navigator.clipboard.writeText(codeToCopy);
    const orig = dom.copyScadBtn.textContent;
    dom.copyScadBtn.textContent = "Copied!";
    setTimeout(() => {
      dom.copyScadBtn.textContent = orig;
    }, 1500);
  });

  dom.lightboxClose.addEventListener("click", () => dom.lightboxDialog.close());
  dom.lightboxDialog.addEventListener("click", (e) => {
    if (e.target === dom.lightboxDialog) dom.lightboxDialog.close();
  });

  // Local .STL upload or drag-and-drop support
  const handleLocalFile = async (file) => {
    if (!file) return;
    setActiveTab("viewer");
    dom.viewerLoading.textContent = `Parsing ${file.name}…`;
    dom.viewerLoading.classList.remove("hidden");
    const buf = await file.arrayBuffer();
    const geometry = stlLoader.parse(buf);
    dom.viewerLoading.classList.add("hidden");
    applyGeometryToScene(geometry, file.name);
  };

  dom.localStlInput.addEventListener("change", (e) => handleLocalFile(e.target.files?.[0]));

  dom.viewerShell.addEventListener("dragover", (e) => e.preventDefault());
  dom.viewerShell.addEventListener("drop", (e) => {
    e.preventDefault();
    const file = e.dataTransfer?.files?.[0];
    if (file && file.name.toLowerCase().endsWith(".stl")) {
      handleLocalFile(file);
    }
  });

  bindAmbigramDesignerEvents();
  bindKineticDesignerEvents();
}

function triggerBlobDownload(blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1500);
}

function syncDesignerFieldVisibility() {
  if (!dom.desMode) return;
  const isCal = dom.desMode.value === "calligraphic_180";
  document.querySelectorAll(".cal-only-field").forEach((el) => el.classList.toggle("hidden", !isCal));
  document.querySelectorAll(".font-only-field").forEach((el) => el.classList.toggle("hidden", isCal));
  if (dom.calCandidatesSection) {
    dom.calCandidatesSection.classList.toggle("hidden", !isCal);
  }
}

function drawCandidate2DCanvas(canvas, plan1, plan2, style = "gothic") {
  const ctx = canvas.getContext("2d");
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  const { spanX, spanY, segments } = buildCalligraphicSegmentsMm(plan1, plan2, 10, 0.33);
  const scale = Math.min((w - 22) / Math.max(spanX, 10), (h - 14) / Math.max(spanY, 10));

  ctx.save();
  ctx.translate(w / 2, h / 2);
  ctx.scale(scale, -scale); // +Y up in glyph space
  ctx.strokeStyle = "#f0c654";
  ctx.fillStyle = "#f0c654";
  ctx.lineCap = style === "rounded" ? "round" : "square";
  ctx.lineJoin = style === "rounded" ? "round" : "miter";

  for (const seg of segments) {
    ctx.lineWidth = seg.width;
    ctx.beginPath();
    ctx.moveTo(seg.x1, seg.y1);
    ctx.lineTo(seg.x2, seg.y2);
    ctx.stroke();
  }
  ctx.restore();
}

function refreshCalligraphicCandidateStrip({ autoSelectFirst = false } = {}) {
  if (!dom.calCandidatesStrip) return;
  const w1 = dom.desText1.value.trim() || "AMBIGRAM";
  const w2 = dom.desText2.value.trim();
  const cands = generateCalligraphicCandidates(w1, w2, 12);
  state.calCandidates = cands;
  if (autoSelectFirst || state.selectedCandidateIdx >= cands.length) {
    state.selectedCandidateIdx = 0;
  }

  if (cands.length === 0) {
    dom.calCandidatesStrip.innerHTML = `
      <div class="cal-empty-msg">
        "${escapeHtml(w1)}" and "${escapeHtml(w2)}" have non-overlapping stem counts for flat calligraphic pairing.
        Switch mode to <strong>Dual-View 90° 3D</strong>, <strong>180° Table-Spin 3D</strong>, or <strong>Lenticular 180°</strong> (which support any word lengths!).
      </div>
    `;
    return;
  }

  dom.calCandidatesStrip.innerHTML = cands
    .map((c, idx) => {
      const active = idx === state.selectedCandidateIdx ? "active" : "";
      const rot = state.allFlipped180 ? "transform: rotate(180deg);" : "";
      return `
        <div class="cal-cand-card ${active}" data-cand-idx="${idx}">
          <canvas class="cal-cand-canvas" width="360" height="126" data-angle="${state.allFlipped180 ? 180 : 0}" style="${rot}"></canvas>
          <div class="cal-cand-meta">
            <span>#${idx + 1} · ${c.stems} stems</span>
            <button type="button" class="cal-spin-mini" data-spin-idx="${idx}" title="Rotate this 2D preview 180 degrees">↻ 180°</button>
          </div>
        </div>
      `;
    })
    .join("");

  const canvases = dom.calCandidatesStrip.querySelectorAll(".cal-cand-canvas");
  cands.forEach((c, idx) => {
    if (canvases[idx]) {
      drawCandidate2DCanvas(canvases[idx], c.plan1, c.plan2, dom.desCalStyle.value);
    }
  });

  dom.calCandidatesStrip.querySelectorAll(".cal-cand-card").forEach((card) => {
    card.addEventListener("click", (e) => {
      if (e.target.closest(".cal-spin-mini")) return;
      state.selectedCandidateIdx = Number(card.dataset.candIdx);
      dom.calCandidatesStrip.querySelectorAll(".cal-cand-card").forEach((el, i) => {
        el.classList.toggle("active", i === state.selectedCandidateIdx);
      });
      rebuildCustomAmbigram3D();
    });
  });

  dom.calCandidatesStrip.querySelectorAll(".cal-spin-mini").forEach((btn) => {
    btn.addEventListener("click", (e) => {
      e.stopPropagation();
      const card = btn.closest(".cal-cand-card");
      const canvas = card?.querySelector(".cal-cand-canvas");
      if (!canvas) return;
      const nextAngle = Number(canvas.dataset.angle || 0) + 180;
      canvas.dataset.angle = String(nextAngle);
      canvas.style.transform = `rotate(${nextAngle}deg)`;
    });
  });
}

function collectDesignerOptions() {
  const mode = dom.desMode.value;
  const cand = state.calCandidates[state.selectedCandidateIdx] || null;
  return {
    text1: dom.desText1.value.trim() || "AMBIGRAM",
    text2: dom.desText2.value.trim(),
    ambigramMode: mode,
    calligraphicStyle: dom.desCalStyle.value,
    calligraphicForm: dom.desCalForm.value,
    calligraphicRelief: Number(dom.desRelief.value),
    fontFamily: dom.desFontFamily.value,
    letterHeight: Number(dom.desLetterH.value),
    letterWidth: Number(dom.desLetterW.value),
    letterSpacing: 2.4,
    baseHeight: Number(dom.desBaseH.value),
    baseMargin: 4.0,
    baseCornerRadius: 4.0,
    baseChamfer: 1.0,
    ridgePitch: 2.2,
    plan1: mode === "calligraphic_180" && cand ? cand.plan1 : [],
    plan2: mode === "calligraphic_180" && cand ? cand.plan2 : [],
  };
}

function opticalPresetsForCustomMode(opts) {
  if (opts.ambigramMode === "calligraphic_180") {
    if (opts.calligraphicForm === "upright_framed") {
      return [
        { label: "Read Upright (0°)", azimuth_deg: 0, elevation_deg: 6, orthographic: true },
        { label: "Back View (180°)", azimuth_deg: 180, elevation_deg: 6, orthographic: true },
      ];
    }
    return [
      { label: "Read Upright (0°)", azimuth_deg: 0, elevation_deg: 88, orthographic: true },
      { label: "Spin 180°", azimuth_deg: 180, elevation_deg: 88, orthographic: true },
    ];
  }
  if (opts.ambigramMode === "dual_view_3d") {
    return [
      { label: `Read "${opts.text1}" (-45°)`, azimuth_deg: -45, elevation_deg: 8, orthographic: true },
      { label: `Read "${opts.text2 || opts.text1}" (+45°)`, azimuth_deg: 45, elevation_deg: 8, orthographic: true },
    ];
  }
  return [
    { label: `Desk View "${opts.text1}" (0°)`, azimuth_deg: 0, elevation_deg: 45, orthographic: false },
    { label: `Spin 180° "${opts.text2 || opts.text1}"`, azimuth_deg: 180, elevation_deg: 45, orthographic: false },
  ];
}

function rebuildCustomAmbigram3D() {
  if (!state.activeModel || state.activeModel.id !== "ambigram") return;
  const opts = collectDesignerOptions();
  if (opts.ambigramMode === "calligraphic_180" && state.calCandidates.length === 0) {
    return;
  }

  dom.designerStatusTag.textContent = "Generating 3D mesh…";
  dom.viewerLoading.textContent = "Generating custom 3D ambigram mesh…";
  dom.viewerLoading.classList.remove("hidden");

  requestAnimationFrame(() => {
    const t0 = performance.now();
    const result = generateAmbigramMesh(opts);
    const dtMs = Math.round(performance.now() - t0);

    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute("position", new THREE.BufferAttribute(result.positions, 3));
    dom.viewerLoading.classList.add("hidden");

    const pairLabel = opts.text2 ? `${opts.text1} ↔ ${opts.text2}` : opts.text1;
    applyGeometryToScene(geometry, `${pairLabel} (${opts.ambigramMode})`);

    state.customStlBuffer = result.stlBuffer;
    state.customOpts = opts;
    state.customScadCode = generateCustomScadSource(state.activeModel.scad_code, opts);
    dom.scadCodeBlock.textContent = state.customScadCode;

    const kb = (result.stlBuffer.byteLength / 1024).toFixed(0);
    dom.designerStatusTag.textContent = `Ready · ${result.tris.toLocaleString()} tris (${kb} KB) in ${dtMs}ms`;
    dom.downloadCustomStlBtn.textContent = `↓ Download .STL (${kb} KB)`;

    // Update optical reading buttons for the live custom mesh
    const presets = opticalPresetsForCustomMode(opts);
    dom.opticalBar.classList.remove("hidden");
    dom.opticalBar.innerHTML = presets
      .map((p, idx) => `<button class="cam-btn" data-opt-idx="${idx}">${escapeHtml(p.label)}</button>`)
      .join("");
    dom.opticalBar.querySelectorAll(".cam-btn").forEach((btn) => {
      btn.addEventListener("click", () => flyCameraTo(presets[Number(btn.dataset.optIdx)]));
    });
  });
}

function bindAmbigramDesignerEvents() {
  if (!dom.ambigramDesignerCard) return;
  syncDesignerFieldVisibility();

  let debounceTimer = null;
  const scheduleRebuild = (refreshCands = false, resetIdx = false) => {
    if (refreshCands && dom.desMode.value === "calligraphic_180") {
      refreshCalligraphicCandidateStrip({ autoSelectFirst: resetIdx });
    }
    clearTimeout(debounceTimer);
    debounceTimer = setTimeout(() => rebuildCustomAmbigram3D(), 220);
  };

  dom.openDesignerJumpBtn?.addEventListener("click", () => {
    setMobileSidebarOpen(false);
    const ambModel = state.catalog?.models.find((m) => m.id === "ambigram");
    if (ambModel) selectModel(ambModel, "calligraphic_180");
    setActiveTab("viewer");
    dom.ambigramDesignerCard.scrollIntoView({ behavior: "smooth", block: "nearest" });
    dom.desText1.focus();
  });

  dom.desText1.addEventListener("input", () => scheduleRebuild(true, true));
  dom.desText2.addEventListener("input", () => scheduleRebuild(true, true));

  dom.desMode.addEventListener("change", () => {
    syncDesignerFieldVisibility();
    scheduleRebuild(true, false);
  });

  dom.desCalStyle.addEventListener("change", () => scheduleRebuild(true, false));
  dom.desCalForm.addEventListener("change", () => scheduleRebuild(false, false));
  dom.desFontFamily.addEventListener("change", () => scheduleRebuild(false, false));

  const bindRange = (input, labelEl, suffix = "") => {
    input.addEventListener("input", () => {
      labelEl.textContent = `${input.value}${suffix}`;
      scheduleRebuild(false, false);
    });
  };
  bindRange(dom.desLetterH, dom.desLetterHVal);
  bindRange(dom.desBaseH, dom.desBaseHVal);
  bindRange(dom.desRelief, dom.desReliefVal);
  bindRange(dom.desLetterW, dom.desLetterWVal);

  dom.designerBuildBtn.addEventListener("click", () => rebuildCustomAmbigram3D());

  dom.spinAllCandidatesBtn.addEventListener("click", () => {
    state.allFlipped180 = !state.allFlipped180;
    dom.calCandidatesStrip.querySelectorAll(".cal-cand-canvas").forEach((c) => {
      const next = state.allFlipped180 ? 180 : 0;
      c.dataset.angle = String(next);
      c.style.transform = `rotate(${next}deg)`;
    });
  });

  dom.ambigramDesignerCard.querySelectorAll(".preset-chip").forEach((chip) => {
    chip.addEventListener("click", () => {
      dom.desText1.value = chip.dataset.w1 || "AMBIGRAM";
      dom.desText2.value = chip.dataset.w2 || "";
      dom.desMode.value = chip.dataset.mode || "calligraphic_180";
      syncDesignerFieldVisibility();
      refreshCalligraphicCandidateStrip({ autoSelectFirst: true });
      rebuildCustomAmbigram3D();
    });
  });

  dom.downloadCustomStlBtn.addEventListener("click", () => {
    if (!state.customStlBuffer) {
      const opts = collectDesignerOptions();
      const built = generateAmbigramMesh(opts);
      state.customStlBuffer = built.stlBuffer;
      state.customOpts = opts;
      state.customScadCode = generateCustomScadSource(state.activeModel?.scad_code || "", opts);
    }
    const fname = buildSafeFilename(state.customOpts || collectDesignerOptions(), "stl");
    triggerBlobDownload(new Blob([state.customStlBuffer], { type: "model/stl" }), fname);
  });

  dom.downloadCustomScadBtn.addEventListener("click", () => {
    const opts = state.customOpts || collectDesignerOptions();
    const scadText = generateCustomScadSource(state.activeModel?.scad_code || "", opts);
    const fname = buildSafeFilename(opts, "scad");
    triggerBlobDownload(new Blob([scadText], { type: "text/plain;charset=utf-8" }), fname);
  });
}

// ============================================================================
// INTERACTIVE PLANETARY KINETIC TWO-WORD SIGN BUILDER & 60-FPS RIG
// ============================================================================

function collectKineticOptions() {
  return {
    word1: (dom.kinWord1?.value || "OPEN").trim() || "OPEN",
    word2: (dom.kinWord2?.value || "CLOSED").trim() || "CLOSED",
    exportPart: dom.kinExportPart?.value || "letters_plate",
    letterSize: Number(dom.kinTileD?.value ?? 45),
    letterThickness: Number(dom.kinRelief?.value ?? 6.6),
    turnAngle: Number(dom.kinAngleSlider?.value ?? 0),
  };
}

function renderKineticSlotsSummary() {
  if (!dom.kinSlotsStrip) return;
  const opts = collectKineticOptions();
  const slots = buildKineticSlots(opts.word1, opts.word2);
  dom.kinSlotsStrip.innerHTML = slots
    .map(
      (s, i) => `
      <div class="kinetic-slot-pill">
        <div>
          <div class="muted-small">Letter ${i + 1} (${s.side === "L" ? "Left Gear" : "Right Gear"})</div>
          <div class="kinetic-slot-pair">"${escapeHtml(s.chunk0.toUpperCase())}" ↔ "${escapeHtml(s.chunk180.toUpperCase())}"</div>
        </div>
        <span class="kinetic-slot-mode">${escapeHtml(s.modeLabel)}</span>
      </div>
    `
    )
    .join("");
}

function makePartMeshZUp(posArray, hexColor, roughness = 0.42, metalness = 0.16) {
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(posArray, 3));
  geo.computeVertexNormals();
  const mat = new THREE.MeshStandardMaterial({
    color: hexColor,
    roughness,
    metalness,
    clippingPlanes: Number(dom.sectionSlider?.value ?? 100) < 100 ? [clipPlane] : [],
  });
  return new THREE.Mesh(geo, mat);
}

/**
 * Dual-tone vertex-colored mesh for free-standing 3D letters:
 * recessed rear socket/web (z <= 2.35 mm) is dark slate (#334155),
 * while the proud front 3D letter (z > 2.35 mm) is crisp ivory-white (#f8fafc)!
 */
function makeSculptedLetterMesh(posArray) {
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(posArray, 3));
  const colors = new Float32Array(posArray.length);
  const cDark = [0.2, 0.255, 0.333];
  const cWhite = [0.973, 0.98, 0.988];

  for (let i = 0; i < posArray.length; i += 9) {
    const zMax = Math.max(posArray[i + 2], posArray[i + 5], posArray[i + 8]);
    const c = zMax <= 2.35 ? cDark : cWhite;
    for (let k = 0; k < 3; k++) {
      colors[i + k * 3] = c[0];
      colors[i + k * 3 + 1] = c[1];
      colors[i + k * 3 + 2] = c[2];
    }
  }
  geo.setAttribute("color", new THREE.BufferAttribute(colors, 3));
  geo.computeVertexNormals();
  const mat = new THREE.MeshStandardMaterial({
    vertexColors: true,
    roughness: 0.34,
    metalness: 0.08,
    clippingPlanes: Number(dom.sectionSlider?.value ?? 100) < 100 ? [clipPlane] : [],
  });
  return new THREE.Mesh(geo, mat);
}

function setKineticTurnAngle(deg, { fromLoop = false } = {}) {
  const clamped = Math.max(0, Math.min(180, Number(deg) || 0));
  state.kineticTurnAngle = clamped;
  if (!fromLoop) {
    state.kineticPlaying = false;
    if (dom.kinPlayBtn) dom.kinPlayBtn.textContent = "▶ Animate 0° ↔ 180°";
  }
  if (dom.kinAngleSlider) dom.kinAngleSlider.value = String(Math.round(clamped));
  if (dom.kinAngleVal) dom.kinAngleVal.textContent = `${Math.round(clamped)}°`;

  if (!currentKineticGroup || !state.kineticRigData) return;
  const { rig, refs } = state.kineticRigData;
  const pose = computeKineticTransforms(rig.slots, clamped);

  refs.gearL.rotation.z = THREE.MathUtils.degToRad(pose.angL);
  refs.gearR.rotation.z = THREE.MathUtils.degToRad(pose.angR);

  rig.slots.forEach((_, i) => {
    const sp = pose.slotPoses[i];
    const rad = THREE.MathUtils.degToRad(sp.tileRot);
    if (refs.planets[i]) {
      refs.planets[i].position.set(sp.wx, sp.wy, sp.zPlanet);
      refs.planets[i].rotation.z = rad;
    }
    refs.tiles[i].position.set(sp.wx, sp.wy, sp.zTile);
    refs.tiles[i].rotation.z = rad;
  });
}

function rebuildCustomKinetic3D({ autoPlay = false, snapTopView = false } = {}) {
  if (!state.activeModel || state.activeModel.id !== "kinetic_sign") return;
  const opts = collectKineticOptions();
  renderKineticSlotsSummary();

  if (dom.kineticStatusTag) dom.kineticStatusTag.textContent = "Building planetary gear rig…";
  dom.viewerLoading.textContent = "Building custom planetary kinetic sign…";
  dom.viewerLoading.classList.remove("hidden");

  requestAnimationFrame(() => {
    const t0 = performance.now();
    const rig = buildKineticAssemblyRig(opts);
    const dtMs = Math.round(performance.now() - t0);
    dom.viewerLoading.classList.add("hidden");

    clearSceneModelObjects();

    // Stand upright on the Three.js Y=0 Bambu build plate facing forward (+Z)!
    // Mechanism local coordinates have +X right, +Y up (feet at y = -63), +Z forward!
    const group = new THREE.Group();
    group.position.set(0, 63.0, -13.5);

    const baseMesh = makePartMeshZUp(rig.base.positions, 0x334155, 0.6, 0.15);
    group.add(baseMesh);

    const zCarrier = 6.5;
    const zSun = zCarrier + 4.8;

    const sunL = makePartMeshZUp(rig.sun.positions, 0xeab308, 0.3, 0.45);
    sunL.position.set(-50, 0, zSun + 7.6);
    sunL.rotation.x = Math.PI;
    group.add(sunL);

    const sunR = makePartMeshZUp(rig.sun.positions, 0xeab308, 0.3, 0.45);
    sunR.position.set(50, 0, zSun + 7.6);
    sunR.rotation.x = Math.PI;
    group.add(sunR);

    const gearL = makePartMeshZUp(rig.gearL.positions, 0x0d9488, 0.42, 0.16);
    gearL.position.set(-50, 0, zCarrier);
    group.add(gearL);

    const gearR = makePartMeshZUp(rig.gearR.positions, 0x0284c7, 0.42, 0.16);
    gearR.position.set(50, 0, zCarrier);
    group.add(gearR);

    const planetRefs = [];
    const tileRefs = [];
    let totalTris = rig.base.tris + rig.sun.tris * 2 + rig.gearL.tris + rig.gearR.tris;

    rig.slots.forEach((s, i) => {
      if (s.mode === "planet_1to1" && rig.planet1to1) {
        const pm = makePartMeshZUp(rig.planet1to1.positions, 0xf43f5e, 0.38, 0.2);
        group.add(pm);
        planetRefs.push(pm);
        totalTris += rig.planet1to1.tris;
      } else if (s.mode === "planet_3to2" && rig.planet3to2) {
        const pm = makePartMeshZUp(rig.planet3to2.positions, 0xa855f7, 0.38, 0.2);
        group.add(pm);
        planetRefs.push(pm);
        totalTris += rig.planet3to2.tris;
      } else {
        planetRefs.push(null);
      }

      const tm = makeSculptedLetterMesh(rig.tiles[i].positions);
      group.add(tm);
      tileRefs.push(tm);
      totalTris += rig.tiles[i].tris;
    });

    currentKineticGroup = group;
    meshGroup.add(group);

    state.kineticRigData = {
      rig,
      refs: { gearL, gearR, planets: planetRefs, tiles: tileRefs },
    };

    const size = new THREE.Vector3(204, 115, 30);
    state.modelBounds = { size, maxDim: 204, heightY: 115 };

    const box = new THREE.Box3(new THREE.Vector3(-102, 0, -16), new THREE.Vector3(102, 115, 16));
    bboxHelper = new THREE.Box3Helper(box, 0x2dd4bf);
    bboxHelper.visible = dom.toggleBbox.checked;
    scene.add(bboxHelper);

    setKineticTurnAngle(opts.turnAngle, { fromLoop: true });
    state.kineticPlaying = autoPlay;
    if (dom.kinPlayBtn) {
      dom.kinPlayBtn.textContent = autoPlay ? "⏸ Pause Gear Spin" : "▶ Animate 0° ↔ 180°";
    }

    const customScad = generateCustomKineticScadSource(state.activeModel.scad_code || "", opts);
    dom.scadCodeBlock.textContent = customScad;

    if (dom.kineticStatusTag) {
      dom.kineticStatusTag.textContent = `Ready · ${totalTris.toLocaleString()} tris in ${dtMs}ms`;
    }

    renderHudSpecs({
      size_mm: [203.4, 30.0, 114.8],
      tris: totalTris,
      customLabel: `${opts.word1.toUpperCase()} ↔ ${opts.word2.toUpperCase()} (Upright Rig)`,
    });

    onResize();
    if (snapTopView) {
      flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
    } else {
      flyCameraTo({ azimuth_deg: 16, elevation_deg: 14, orthographic: false });
    }
  });
}

function bindKineticDesignerEvents() {
  if (!dom.kineticDesignerCard) return;

  let debounceTimer = null;
  const scheduleKineticRebuild = () => {
    renderKineticSlotsSummary();
    clearTimeout(debounceTimer);
    debounceTimer = setTimeout(() => rebuildCustomKinetic3D({ autoPlay: state.kineticPlaying }), 240);
  };

  dom.openKineticJumpBtn?.addEventListener("click", () => {
    setMobileSidebarOpen(false);
    const kinModel = state.catalog?.models.find((m) => m.id === "kinetic_sign");
    if (kinModel) selectModel(kinModel, "assembly");
    setActiveTab("viewer");
    dom.kineticDesignerCard.scrollIntoView({ behavior: "smooth", block: "nearest" });
    dom.kinWord1?.focus();
  });

  dom.kinWord1?.addEventListener("input", scheduleKineticRebuild);
  dom.kinWord2?.addEventListener("input", scheduleKineticRebuild);

  dom.kinTileD?.addEventListener("input", () => {
    dom.kinTileDVal.textContent = dom.kinTileD.value;
    scheduleKineticRebuild();
  });

  dom.kinRelief?.addEventListener("input", () => {
    dom.kinReliefVal.textContent = dom.kinRelief.value;
    scheduleKineticRebuild();
  });

  dom.kineticBuildBtn?.addEventListener("click", () => rebuildCustomKinetic3D({ autoPlay: false }));

  dom.kinAngleSlider?.addEventListener("input", () => {
    setKineticTurnAngle(Number(dom.kinAngleSlider.value));
  });

  dom.kinPlayBtn?.addEventListener("click", () => {
    if (!currentKineticGroup) {
      rebuildCustomKinetic3D({ autoPlay: true });
      return;
    }
    state.kineticPlaying = !state.kineticPlaying;
    state.kineticLastTs = performance.now();
    dom.kinPlayBtn.textContent = state.kineticPlaying ? "⏸ Pause Gear Spin" : "▶ Animate 0° ↔ 180°";
  });

  dom.kinSnap0Btn?.addEventListener("click", () => {
    if (!currentKineticGroup) rebuildCustomKinetic3D({ autoPlay: false, snapTopView: true });
    setKineticTurnAngle(0);
    flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
  });

  dom.kinSnap180Btn?.addEventListener("click", () => {
    if (!currentKineticGroup) rebuildCustomKinetic3D({ autoPlay: false, snapTopView: true });
    setKineticTurnAngle(180);
    flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
  });

  dom.kinTopCamBtn?.addEventListener("click", () => {
    flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
  });

  dom.kineticDesignerCard.querySelectorAll(".kinetic-preset-chip").forEach((chip) => {
    chip.addEventListener("click", () => {
      dom.kinWord1.value = chip.dataset.kw1 || "OPEN";
      dom.kinWord2.value = chip.dataset.kw2 || "CLOSED";
      setKineticTurnAngle(0);
      rebuildCustomKinetic3D({ autoPlay: true, snapTopView: true });
    });
  });

  dom.downloadKineticStlBtn?.addEventListener("click", () => {
    const opts = collectKineticOptions();
    const prevLabel = dom.downloadKineticStlBtn.textContent;
    dom.downloadKineticStlBtn.textContent = "Generating .STL…";
    requestAnimationFrame(() => {
      const built = generateKineticExportMesh(opts.exportPart, opts);
      const fname = buildKineticFilename(opts, "stl");
      triggerBlobDownload(new Blob([built.stlBuffer], { type: "model/stl" }), fname);
      const kb = (built.stlBuffer.byteLength / 1024).toFixed(0);
      dom.downloadKineticStlBtn.textContent = `↓ Download .STL (${kb} KB)`;
      setTimeout(() => {
        dom.downloadKineticStlBtn.textContent = prevLabel;
      }, 2500);
    });
  });

  dom.downloadKineticScadBtn?.addEventListener("click", () => {
    const opts = collectKineticOptions();
    const scadText = generateCustomKineticScadSource(state.activeModel?.scad_code || "", opts);
    const fname = buildKineticFilename(opts, "scad");
    triggerBlobDownload(new Blob([scadText], { type: "text/plain;charset=utf-8" }), fname);
  });
}

async function boot() {
  bindUiEvents();

  const res = await fetch("./data/catalog.json");
  if (!res.ok) {
    dom.activeModelTitle.textContent = "Failed to load catalog.json";
    return;
  }
  const catalog = await res.json();
  state.catalog = catalog;

  initThreeViewer(catalog.printer_bed_mm || [256, 256, 256]);

  dom.headerStats.innerHTML = `
    <span class="stat-pill"><strong>${catalog.total_models}</strong> Models</span>
    <span class="stat-pill"><strong>${catalog.total_variants}</strong> Variants</span>
    <span class="stat-pill">OpenSCAD <strong>${escapeHtml(catalog.openscad_version)}</strong></span>
  `;

  if (catalog.repo_url) {
    dom.repoLink.href = catalog.repo_url;
    dom.repoLink.classList.remove("hidden");
  }

  const hash = parseInitialHash();
  const initialModel =
    catalog.models.find((m) => m.id === hash.model) || catalog.models[0];

  populateMobileModelSelect();

  if (initialModel) {
    selectModel(initialModel, hash.variant);
    if (hash.tab && ["viewer", "gallery", "source"].includes(hash.tab)) {
      setActiveTab(hash.tab);
    }
  } else {
    renderSidebar();
  }
}

boot();

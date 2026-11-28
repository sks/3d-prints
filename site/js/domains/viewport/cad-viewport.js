/**
 * Composable 3D CAD Viewport Controller (Three.js Adapter).
 *
 * Manages the WebGL renderer, Bambu Lab 256×256 mm build plate, perspective and
 * orthographic cameras, Z-section clipping plane, STL mesh loading, and an
 * extensible frame ticker pipeline for animated multi-part assemblies.
 */

import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { STLLoader } from "three/addons/loaders/STLLoader.js";
import { RoomEnvironment } from "three/addons/environments/RoomEnvironment.js";
import {
  computeCameraPose,
  computeClippingCutY,
  resolveMaterialKey,
  resolveMaterialPreset,
} from "./viewport-domain.js";

export function createBambuBuildPlate(bedX = 256, bedY = 256) {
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

export function createCadViewport({ dom, store, onHudSpecs, onBeforeClearScene }) {
  let renderer = null;
  let scene = null;
  let perspCamera = null;
  let orthoCamera = null;
  let activeCamera = null;
  let controls = null;
  let stlLoader = null;
  let bedGroup = null;
  let meshGroup = null;
  let currentMesh = null;
  let currentAssemblyGroup = null;
  let bboxHelper = null;
  let clipPlane = null;
  let cameraTween = null;

  const frameTickers = new Map();

  function registerFrameTicker(id, tickFn) {
    frameTickers.set(id, tickFn);
    return () => frameTickers.delete(id);
  }

  function unregisterFrameTicker(id) {
    frameTickers.delete(id);
  }

  function getClipPlanesForCurrentSlider() {
    const pct = Number(dom.sectionSlider?.value ?? 100);
    return pct < 100 && clipPlane ? [clipPlane] : [];
  }

  function buildMeshMaterial() {
    const { activeMaterial } = store.getState();
    const preset = resolveMaterialPreset(activeMaterial);
    const pct = Number(dom.sectionSlider?.value ?? 100);
    return new THREE.MeshStandardMaterial({
      color: preset.color,
      metalness: preset.metalness,
      roughness: preset.roughness,
      wireframe: Boolean(dom.toggleWireframe?.checked),
      side: pct < 100 ? THREE.DoubleSide : THREE.FrontSide,
      clippingPlanes: getClipPlanesForCurrentSlider(),
      clipShadows: true,
    });
  }

  function init(bedSizeMm = [256, 256, 256]) {
    const width = dom.canvasContainer.clientWidth || 900;
    const height = dom.canvasContainer.clientHeight || 540;

    renderer = new THREE.WebGLRenderer({
      antialias: true,
      alpha: true,
      powerPreference: "high-performance",
    });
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
      for (const tickFn of frameTickers.values()) {
        tickFn(now);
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

  function onResize() {
    if (!renderer || !dom.canvasContainer) return;
    const w = dom.canvasContainer.clientWidth;
    const h = dom.canvasContainer.clientHeight;
    if (w === 0 || h === 0) return;

    renderer.setSize(w, h);
    perspCamera.aspect = w / h;
    perspCamera.updateProjectionMatrix();

    const { modelBounds } = store.getState();
    const frustum = Math.max((modelBounds?.maxDim || 100) * 1.65, 90);
    const aspect = w / h;
    orthoCamera.left = (-frustum * aspect) / 2;
    orthoCamera.right = (frustum * aspect) / 2;
    orthoCamera.top = frustum / 2;
    orthoCamera.bottom = -frustum / 2;
    orthoCamera.updateProjectionMatrix();
  }

  function setProjectionMode(useOrtho) {
    const { isOrtho } = store.getState();
    if (isOrtho === useOrtho || !activeCamera) return;
    const prevCam = activeCamera;
    store.setState({ isOrtho: useOrtho });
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
    dom.orthoToggleBtn?.classList.toggle("active", useOrtho);
  }

  function clearSceneModelObjects() {
    if (typeof onBeforeClearScene === "function") {
      onBeforeClearScene();
    }
    if (currentMesh && meshGroup) {
      meshGroup.remove(currentMesh);
      currentMesh.geometry?.dispose();
      currentMesh.material?.dispose();
      currentMesh = null;
    }
    if (currentAssemblyGroup && meshGroup) {
      meshGroup.remove(currentAssemblyGroup);
      currentAssemblyGroup.traverse((obj) => {
        if (obj.isMesh) {
          obj.geometry?.dispose();
          obj.material?.dispose();
        }
      });
      currentAssemblyGroup = null;
    }
    if (bboxHelper && scene) {
      scene.remove(bboxHelper);
      bboxHelper.dispose?.();
      bboxHelper = null;
    }
  }

  function applyGeometryToScene(geometry, labelMeta = null) {
    clearSceneModelObjects();

    geometry.computeVertexNormals();
    geometry.computeBoundingBox();

    // Rotate from OpenSCAD Z-up (X right, Y back, Z up) to Three.js Y-up (X right, Y up, Z front = -Y_scad)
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
    store.setState({
      modelBounds: { size, maxDim, heightY: finalBox.max.y },
    });

    currentMesh = new THREE.Mesh(geometry, buildMeshMaterial());
    meshGroup.add(currentMesh);

    bboxHelper = new THREE.Box3Helper(finalBox, 0x2dd4bf);
    bboxHelper.visible = Boolean(dom.toggleBbox?.checked);
    scene.add(bboxHelper);

    updateClippingPlane();
    onResize();
    flyCameraTo("iso", { immediate: false });

    if (labelMeta && typeof onHudSpecs === "function") {
      const triCount = Math.round(geometry.attributes.position.count / 3);
      onHudSpecs({
        size_mm: [size.x, size.z, size.y],
        tris: triCount,
        customLabel: labelMeta,
      });
    }
  }

  function mountAssemblyGroup(group, { sizeVec, maxDim, heightY, boxMin, boxMax }) {
    clearSceneModelObjects();

    currentAssemblyGroup = group;
    meshGroup.add(group);

    const size = new THREE.Vector3(...sizeVec);
    store.setState({
      modelBounds: { size, maxDim, heightY },
    });

    const box = new THREE.Box3(new THREE.Vector3(...boxMin), new THREE.Vector3(...boxMax));
    bboxHelper = new THREE.Box3Helper(box, 0x2dd4bf);
    bboxHelper.visible = Boolean(dom.toggleBbox?.checked);
    scene.add(bboxHelper);
  }

  function getAssemblyGroup() {
    return currentAssemblyGroup;
  }

  function loadVariantMesh(variant) {
    if (!variant?.stl_url) {
      if (dom.viewerLoading) {
        dom.viewerLoading.textContent = "No 3D STL mesh available for this variant.";
        dom.viewerLoading.classList.remove("hidden");
      }
      return;
    }

    if (dom.viewerLoading) {
      dom.viewerLoading.textContent = "Loading 3D mesh…";
      dom.viewerLoading.classList.remove("hidden");
    }

    stlLoader.load(
      variant.stl_url,
      (geometry) => {
        dom.viewerLoading?.classList.add("hidden");
        applyGeometryToScene(geometry);
        if (typeof onHudSpecs === "function") {
          onHudSpecs(variant.metrics, variant.validation, variant.is_assembly);
        }
      },
      undefined,
      (err) => {
        console.error("Failed to load STL:", err);
        if (dom.viewerLoading) {
          dom.viewerLoading.textContent = "Could not load STL mesh.";
        }
      }
    );
  }

  async function loadLocalStlFile(file, { onActivateViewerTab } = {}) {
    if (!file || !stlLoader) return;
    if (typeof onActivateViewerTab === "function") {
      onActivateViewerTab();
    }
    if (dom.viewerLoading) {
      dom.viewerLoading.textContent = `Parsing ${file.name}…`;
      dom.viewerLoading.classList.remove("hidden");
    }
    const buf = await file.arrayBuffer();
    const geometry = stlLoader.parse(buf);
    dom.viewerLoading?.classList.add("hidden");
    applyGeometryToScene(geometry, file.name);
  }

  function flyCameraTo(preset, opts = {}) {
    if (!activeCamera || !controls) return;
    const { modelBounds } = store.getState();
    const pose = computeCameraPose(preset, {
      sizeY: modelBounds?.size?.y ?? 80,
      maxDim: modelBounds?.maxDim ?? 100,
    });

    if (typeof pose.orthographic === "boolean") {
      setProjectionMode(pose.orthographic);
    }

    const target = new THREE.Vector3(...pose.target);
    const toPos = new THREE.Vector3(...pose.position);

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
    if (!clipPlane) return;
    const pct = Number(dom.sectionSlider?.value ?? 100);
    if (dom.sectionValue) {
      dom.sectionValue.textContent = `${pct}%`;
    }
    const { modelBounds } = store.getState();
    clipPlane.constant = computeClippingCutY(pct, modelBounds?.heightY ?? 1);

    if (currentMesh) {
      currentMesh.material.dispose();
      currentMesh.material = buildMeshMaterial();
    }
    if (currentAssemblyGroup) {
      currentAssemblyGroup.traverse((obj) => {
        if (obj.isMesh && obj.material) {
          obj.material.clippingPlanes = pct < 100 ? [clipPlane] : [];
          obj.material.side = pct < 100 ? THREE.DoubleSide : THREE.FrontSide;
          obj.material.needsUpdate = true;
        }
      });
    }
  }

  function setActiveMaterial(matKey, { rebuildMesh = true } = {}) {
    const resolvedKey = resolveMaterialKey(matKey);
    store.setState({ activeMaterial: resolvedKey });
    dom.materialSwatches?.querySelectorAll(".swatch").forEach((btn) => {
      btn.classList.toggle("active", btn.dataset.mat === resolvedKey);
    });
    if (rebuildMesh && currentMesh) {
      currentMesh.material.dispose();
      currentMesh.material = buildMeshMaterial();
    }
  }

  function resetSectionAndProjection() {
    if (dom.sectionSlider) dom.sectionSlider.value = "100";
    if (dom.sectionValue) dom.sectionValue.textContent = "100%";
    setProjectionMode(false);
  }

  function bindEvents({ onActivateViewerTab } = {}) {
    document.querySelectorAll("[data-cam]").forEach((btn) => {
      btn.addEventListener("click", () => flyCameraTo(btn.dataset.cam));
    });

    dom.orthoToggleBtn?.addEventListener("click", () => {
      setProjectionMode(!store.getState().isOrtho);
    });

    dom.materialSwatches?.querySelectorAll(".swatch").forEach((btn) => {
      btn.addEventListener("click", () => setActiveMaterial(btn.dataset.mat));
    });

    dom.toggleBed?.addEventListener("change", () => {
      if (bedGroup) bedGroup.visible = dom.toggleBed.checked;
    });

    dom.toggleBbox?.addEventListener("change", () => {
      if (bboxHelper) bboxHelper.visible = dom.toggleBbox.checked;
    });

    dom.toggleWireframe?.addEventListener("change", () => {
      const wf = dom.toggleWireframe.checked;
      if (currentMesh) currentMesh.material.wireframe = wf;
      if (currentAssemblyGroup) {
        currentAssemblyGroup.traverse((obj) => {
          if (obj.isMesh && obj.material) obj.material.wireframe = wf;
        });
      }
    });

    dom.toggleAutorotate?.addEventListener("change", () => {
      if (controls) controls.autoRotate = dom.toggleAutorotate.checked;
    });

    dom.sectionSlider?.addEventListener("input", () => updateClippingPlane());

    dom.localStlInput?.addEventListener("change", (e) => {
      loadLocalStlFile(e.target.files?.[0], { onActivateViewerTab });
    });

    dom.viewerShell?.addEventListener("dragover", (e) => e.preventDefault());
    dom.viewerShell?.addEventListener("drop", (e) => {
      e.preventDefault();
      const file = e.dataTransfer?.files?.[0];
      if (file && file.name.toLowerCase().endsWith(".stl")) {
        loadLocalStlFile(file, { onActivateViewerTab });
      }
    });
  }

  return {
    init,
    onResize,
    setProjectionMode,
    resetSectionAndProjection,
    clearSceneModelObjects,
    applyGeometryToScene,
    mountAssemblyGroup,
    getAssemblyGroup,
    getClipPlanesForCurrentSlider,
    loadVariantMesh,
    loadLocalStlFile,
    flyCameraTo,
    updateClippingPlane,
    setActiveMaterial,
    registerFrameTicker,
    unregisterFrameTicker,
    bindEvents,
  };
}

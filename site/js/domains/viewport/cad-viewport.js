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
import {
  canAnimateModelAssembly,
  evaluateAssemblyTimeline,
  splitMeshIntoAssemblyParts,
} from "./assembly-animator.js";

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
  let assemblyRigState = null;
  let activeMeshLoad = null;
  let meshLoadSeq = 0;

  const MOVING_PART_ACCENT_COLORS = [0xf59e0b, 0x22d3ee, 0xf97316, 0xa855f7, 0x10b981];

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
    stopAssemblyAnimation();
    assemblyRigState = null;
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

  function buildAccentMaterial(colorHex, { roughness = 0.32, metalness = 0.45 } = {}) {
    const pct = Number(dom.sectionSlider?.value ?? 100);
    return new THREE.MeshStandardMaterial({
      color: colorHex,
      metalness,
      roughness,
      wireframe: Boolean(dom.toggleWireframe?.checked),
      side: pct < 100 ? THREE.DoubleSide : THREE.FrontSide,
      clippingPlanes: getClipPlanesForCurrentSlider(),
      clipShadows: true,
    });
  }

  function buildBufferGeoFromScadPositions(scadPosArray, translateThree = null) {
    const geo = new THREE.BufferGeometry();
    geo.setAttribute("position", new THREE.BufferAttribute(new Float32Array(scadPosArray), 3));
    geo.rotateX(-Math.PI / 2);
    if (translateThree) {
      geo.translate(translateThree[0], translateThree[1], translateThree[2]);
    }
    geo.computeVertexNormals();
    geo.computeBoundingBox();
    return geo;
  }

  function syncAssemblyBarUi() {
    if (!dom.assemblyAnimBar) return;
    if (!assemblyRigState || !assemblyRigState.canAnimate) {
      dom.assemblyAnimBar.classList.add("hidden");
      return;
    }
    dom.assemblyAnimBar.classList.remove("hidden");
    const { partCount, progressPct, playing, stageLabel } = assemblyRigState;
    if (dom.asmPartCountTag) {
      dom.asmPartCountTag.textContent = `✂ Sprue → 🔧 ${partCount}-Part Snap-Fit`;
    }
    if (dom.asmPlayBtn) {
      dom.asmPlayBtn.textContent = playing ? "⏸ Pause Assembly" : "🎬 Animate Final Assembly";
    }
    if (dom.asmProgressSlider) {
      dom.asmProgressSlider.value = String(Math.round(progressPct));
    }
    if (dom.asmProgressVal) {
      dom.asmProgressVal.textContent = `${Math.round(progressPct)}%`;
    }
    if (dom.asmStageBadge) {
      dom.asmStageBadge.textContent = stageLabel || "1. Print Plate (Z=0)";
    }
  }

  function applyAssemblyPose(progressPct, clockSec = 0) {
    if (!assemblyRigState || !assemblyRigState.canAnimate) return;
    assemblyRigState.progressPct = progressPct;
    const evalState = evaluateAssemblyTimeline(assemblyRigState.movingParts, progressPct, clockSec);
    assemblyRigState.stageLabel = evalState.stageLabel;

    if (assemblyRigState.sprueMesh) {
      assemblyRigState.sprueMesh.visible = evalState.sprueVisible;
    }

    const { scadCenterX, scadCenterY, liftY } = assemblyRigState;
    for (let i = 0; i < evalState.poses.length; i++) {
      const pose = evalState.poses[i];
      const mesh = assemblyRigState.movingMeshes[i];
      if (!mesh) continue;
      const [sx, sy, sz] = pose.scadPos;
      mesh.position.set(sx - scadCenterX, sz + liftY, -(sy - scadCenterY));
      mesh.rotation.set(
        THREE.MathUtils.degToRad(pose.tiltXDeg || 0),
        THREE.MathUtils.degToRad(pose.rotZDeg || 0),
        0
      );
    }

    // Animate 3D parabolic water-jet stream droplets if present (Perunthachan Bridge Automaton)
    if (Array.isArray(assemblyRigState.waterDroplets)) {
      const wj = evalState.waterJet;
      const activeJet = Boolean(wj?.active && wj.intensity > 0.05);
      const [sx, sy, sz] = wj?.fromScad || [-14.0, -1.1, 40.2];
      const [ex, ey, ez] = wj?.toScad || [0.0, 13.7, 27.6];
      const nDrops = assemblyRigState.waterDroplets.length;
      for (let di = 0; di < nDrops; di++) {
        const dMesh = assemblyRigState.waterDroplets[di];
        if (!dMesh) continue;
        if (!activeJet) {
          dMesh.visible = false;
          continue;
        }
        dMesh.visible = true;
        const u = ((di / nDrops) + clockSec * 2.5) % 1;
        const arcLift = 4 * u * (1 - u) * 9.5 * wj.intensity;
        const wx = sx + (ex - sx) * u;
        const wy = sy + (ey - sy) * u;
        const wz = sz + (ez - sz) * u + arcLift;
        dMesh.position.set(wx - scadCenterX, wz + liftY, -(wy - scadCenterY));
        const sc = 0.65 + 0.55 * Math.sin(u * Math.PI) * wj.intensity;
        dMesh.scale.setScalar(sc);
      }
    }

    syncAssemblyBarUi();
  }

  function stopAssemblyAnimation() {
    unregisterFrameTicker("assembly-animator");
    if (assemblyRigState) {
      assemblyRigState.playing = false;
      syncAssemblyBarUi();
    }
  }

  function startAssemblyAnimation({ fromProgress = null } = {}) {
    if (!assemblyRigState || !assemblyRigState.canAnimate) return;
    if (fromProgress !== null) {
      assemblyRigState.progressPct = fromProgress;
    } else if (assemblyRigState.progressPct >= 99) {
      assemblyRigState.progressPct = 0;
    }
    assemblyRigState.playing = true;
    assemblyRigState.lastTickMs = performance.now();
    syncAssemblyBarUi();

    registerFrameTicker("assembly-animator", (nowMs) => {
      if (!assemblyRigState || !assemblyRigState.playing) return;
      const dtSec = Math.min(0.1, Math.max(0.001, (nowMs - (assemblyRigState.lastTickMs || nowMs)) / 1000));
      assemblyRigState.lastTickMs = nowMs;
      assemblyRigState.clockSec = (assemblyRigState.clockSec || 0) + dtSec;

      // Advance progress from 0 -> 100 over ~6.2 seconds, then hold at 100% for 6.0s of live motion before looping
      if (assemblyRigState.progressPct < 100) {
        const nextPct = Math.min(100, assemblyRigState.progressPct + dtSec * 16);
        if (nextPct >= 100) {
          assemblyRigState.holdAt100StartSec = assemblyRigState.clockSec;
        }
        applyAssemblyPose(nextPct, assemblyRigState.clockSec);
      } else {
        const heldSec = assemblyRigState.clockSec - (assemblyRigState.holdAt100StartSec || assemblyRigState.clockSec);
        if (heldSec > 6.0) {
          assemblyRigState.progressPct = 0;
          applyAssemblyPose(0, assemblyRigState.clockSec);
        } else {
          applyAssemblyPose(100, assemblyRigState.clockSec);
        }
      }
    });
  }

  function setAssemblyStageProgress(targetPct, { keepLiveMotion = false } = {}) {
    if (!assemblyRigState || !assemblyRigState.canAnimate) return;
    if (!keepLiveMotion) {
      stopAssemblyAnimation();
      applyAssemblyPose(targetPct, assemblyRigState.clockSec || 0);
    } else {
      assemblyRigState.progressPct = targetPct;
      assemblyRigState.playing = true;
      assemblyRigState.lastTickMs = performance.now();
      assemblyRigState.holdAt100StartSec = -1e6;
      registerFrameTicker("assembly-animator", (nowMs) => {
        if (!assemblyRigState || !assemblyRigState.playing) return;
        const dtSec = Math.min(0.1, Math.max(0.001, (nowMs - (assemblyRigState.lastTickMs || nowMs)) / 1000));
        assemblyRigState.lastTickMs = nowMs;
        assemblyRigState.clockSec = (assemblyRigState.clockSec || 0) + dtSec;
        applyAssemblyPose(100, assemblyRigState.clockSec);
      });
      applyAssemblyPose(targetPct, assemblyRigState.clockSec || 0);
    }
  }

  function applyGeometryToScene(
    geometry,
    labelMeta = null,
    scadCode = null,
    { initialAssemblyProgress = 0, autoPlayLiveMotion = false } = {}
  ) {
    clearSceneModelObjects();

    const rawPosAttr = geometry.attributes?.position;
    const rawScadPositions =
      scadCode && rawPosAttr?.array ? new Float32Array(rawPosAttr.array) : null;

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

    const scadCenterX = center.x;
    const scadCenterY = -center.z;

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

    const rig =
      rawScadPositions && canAnimateModelAssembly({ scad_code: scadCode })
        ? splitMeshIntoAssemblyParts(rawScadPositions, scadCode)
        : null;

    if (rig && rig.canAnimate) {
      const group = new THREE.Group();
      const statorGeo = buildBufferGeoFromScadPositions(rig.statorPositions, [
        -scadCenterX,
        liftY,
        scadCenterY,
      ]);
      const statorMesh = new THREE.Mesh(statorGeo, buildMeshMaterial());
      statorMesh.userData.isStator = true;
      group.add(statorMesh);

      let sprueMesh = null;
      if (rig.spruePositions.length > 0) {
        const sprueGeo = buildBufferGeoFromScadPositions(rig.spruePositions, [
          -scadCenterX,
          liftY,
          scadCenterY,
        ]);
        sprueMesh = new THREE.Mesh(
          sprueGeo,
          buildAccentMaterial(0x64748b, { roughness: 0.7, metalness: 0.15 })
        );
        group.add(sprueMesh);
      }

      const movingMeshes = rig.movingParts.map((part, idx) => {
        const partGeo = buildBufferGeoFromScadPositions(part.localPositions, [0, 0, 0]);
        const accentHex =
          part.colorHex ?? MOVING_PART_ACCENT_COLORS[idx % MOVING_PART_ACCENT_COLORS.length];
        const partMesh = new THREE.Mesh(partGeo, buildAccentMaterial(accentHex));
        group.add(partMesh);
        return partMesh;
      });

      let waterDroplets = null;
      if (rig.isPerunthachan) {
        const dropGeo = new THREE.SphereGeometry(1.15, 10, 10);
        const dropMat = buildAccentMaterial(0x38bdf8, { roughness: 0.15, metalness: 0.1 });
        waterDroplets = Array.from({ length: 12 }, () => {
          const dm = new THREE.Mesh(dropGeo, dropMat);
          dm.visible = false;
          group.add(dm);
          return dm;
        });
      }

      currentAssemblyGroup = group;
      meshGroup.add(group);

      assemblyRigState = {
        canAnimate: true,
        partCount: rig.partCount,
        movingParts: rig.movingParts,
        statorMesh,
        sprueMesh,
        movingMeshes,
        waterDroplets,
        scadCenterX,
        scadCenterY,
        liftY,
        progressPct: initialAssemblyProgress,
        clockSec: 0,
        playing: false,
        stageLabel:
          initialAssemblyProgress >= 100
            ? "3. Final Assembly + Live Motion"
            : "1. Print Plate (Z=0)",
      };
      if (autoPlayLiveMotion && initialAssemblyProgress >= 100) {
        setAssemblyStageProgress(100, { keepLiveMotion: true });
      } else {
        applyAssemblyPose(initialAssemblyProgress, 0);
      }
    } else {
      currentMesh = new THREE.Mesh(geometry, buildMeshMaterial());
      meshGroup.add(currentMesh);
      syncAssemblyBarUi();
    }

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
    if (activeMeshLoad && !activeMeshLoad.settled) {
      activeMeshLoad.settled = true;
      const waitMs = performance.now() - activeMeshLoad.startMs;
      store?.emit?.("telemetry:mesh_load", {
        model: activeMeshLoad.model,
        variant: activeMeshLoad.variant,
        stlUrl: activeMeshLoad.stlUrl,
        durationMs: waitMs,
        status: "abandoned",
      });
    }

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

    const activeModelNow = store.getState().activeModel;
    const isAssemblyVariant = Boolean(variant.id === "assembly" || variant.is_assembly);
    const printPlateVariant =
      isAssemblyVariant && canAnimateModelAssembly(activeModelNow, variant)
        ? activeModelNow?.variants?.find((v) => v.id === "print_plate" && v.stl_url)
        : null;
    const stlUrlToLoad = printPlateVariant ? printPlateVariant.stl_url : variant.stl_url;

    const loadContext = {
      token: ++meshLoadSeq,
      model: activeModelNow,
      variant,
      stlUrl: stlUrlToLoad,
      startMs: performance.now(),
      settled: false,
    };
    activeMeshLoad = loadContext;

    stlLoader.load(
      stlUrlToLoad,
      (geometry) => {
        if (loadContext.settled) return;
        loadContext.settled = true;
        const durationMs = performance.now() - loadContext.startMs;
        dom.viewerLoading?.classList.add("hidden");
        const { activeModel } = store.getState();
        const scadCode =
          canAnimateModelAssembly(activeModel, variant) ? activeModel?.scad_code || null : null;
        applyGeometryToScene(geometry, null, scadCode, {
          initialAssemblyProgress: printPlateVariant ? 100 : 0,
          autoPlayLiveMotion: Boolean(printPlateVariant),
        });
        if (typeof onHudSpecs === "function") {
          onHudSpecs(variant.metrics, variant.validation, variant.is_assembly);
        }
        store?.emit?.("telemetry:mesh_load", {
          model: loadContext.model || activeModel,
          variant,
          stlUrl: stlUrlToLoad,
          durationMs,
          status: "ok",
        });
      },
      undefined,
      (err) => {
        if (loadContext.settled) return;
        loadContext.settled = true;
        const durationMs = performance.now() - loadContext.startMs;
        console.error("Failed to load STL:", err);
        if (dom.viewerLoading) {
          dom.viewerLoading.textContent = "Could not load STL mesh.";
        }
        store?.emit?.("telemetry:mesh_load", {
          model: loadContext.model || store.getState().activeModel,
          variant,
          stlUrl: variant.stl_url,
          durationMs,
          status: "error",
          errorMessage: String(err?.message || err || "STL load failed"),
        });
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

  function loadStlBuffer(arrayBuffer, labelMeta = "Live WASM Render") {
    if (!arrayBuffer || !stlLoader) return;
    const geometry = stlLoader.parse(arrayBuffer);
    dom.viewerLoading?.classList.add("hidden");
    applyGeometryToScene(geometry, labelMeta);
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
    if (rebuildMesh && assemblyRigState?.statorMesh) {
      assemblyRigState.statorMesh.material.dispose();
      assemblyRigState.statorMesh.material = buildMeshMaterial();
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

    dom.asmPlayBtn?.addEventListener("click", () => {
      if (!assemblyRigState?.canAnimate) return;
      if (assemblyRigState.playing) {
        stopAssemblyAnimation();
      } else {
        startAssemblyAnimation();
      }
    });

    dom.asmPrintPlateBtn?.addEventListener("click", () => {
      setAssemblyStageProgress(0, { keepLiveMotion: false });
    });

    dom.asmExplodedBtn?.addEventListener("click", () => {
      setAssemblyStageProgress(45, { keepLiveMotion: false });
    });

    dom.asmAssembledBtn?.addEventListener("click", () => {
      setAssemblyStageProgress(100, { keepLiveMotion: true });
    });

    dom.asmProgressSlider?.addEventListener("input", () => {
      const pct = Number(dom.asmProgressSlider.value ?? 0);
      setAssemblyStageProgress(pct, { keepLiveMotion: pct >= 98 });
    });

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
    loadStlBuffer,
    flyCameraTo,
    updateClippingPlane,
    setActiveMaterial,
    registerFrameTicker,
    unregisterFrameTicker,
    bindEvents,
  };
}

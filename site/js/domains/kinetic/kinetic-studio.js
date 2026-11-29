/**
 * Composable Planetary Kinetic Two-Word Sign Studio & 60-FPS Gear Rig Controller.
 *
 * Builds the multi-part Three.js planetary gear assembly, registers a frame
 * ticker with the 3D viewport for 60-FPS kinematic rotation, and handles
 * custom .STL / .SCAD part downloads.
 */

import * as THREE from "three";
import { bindRangeSlider, escapeHtml, triggerBlobDownload } from "../../core/dom.js";
import {
  KINETIC_CYCLE_SECONDS,
  KINETIC_EXPORT_PARTS,
  buildKineticAssemblyRig,
  buildKineticFilename,
  buildKineticSlots,
  clampKineticAngle,
  computeKineticTransforms,
  evaluateKineticSweepCycle,
  generateCustomKineticScadSource,
  generateKineticExportMesh,
  normalizeKineticOptions,
} from "./kinetic-domain.js";

export function createKineticStudio({
  dom,
  store,
  viewport,
  onOpenKineticModel,
  onHudSpecs,
}) {
  function collectKineticOptions() {
    return normalizeKineticOptions({
      word1: dom.kinWord1?.value,
      word2: dom.kinWord2?.value,
      exportPart: dom.kinExportPart?.value,
      letterSize: dom.kinTileD?.value,
      letterThickness: dom.kinRelief?.value,
      turnAngle: dom.kinAngleSlider?.value,
    });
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
      clippingPlanes: viewport.getClipPlanesForCurrentSlider(),
    });
    return new THREE.Mesh(geo, mat);
  }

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
      clippingPlanes: viewport.getClipPlanesForCurrentSlider(),
    });
    return new THREE.Mesh(geo, mat);
  }

  function stopAnimation() {
    store.setState({ kineticPlaying: false });
    if (dom.kinPlayBtn) {
      dom.kinPlayBtn.textContent = "▶ Animate 0° ↔ 180°";
    }
  }

  function setKineticTurnAngle(deg, { fromLoop = false } = {}) {
    const clamped = clampKineticAngle(deg);
    if (!fromLoop) {
      stopAnimation();
    }
    store.setState({ kineticTurnAngle: clamped });
    if (dom.kinAngleSlider) dom.kinAngleSlider.value = String(Math.round(clamped));
    if (dom.kinAngleVal) dom.kinAngleVal.textContent = `${Math.round(clamped)}°`;

    const { kineticRigData } = store.getState();
    if (!viewport.getAssemblyGroup() || !kineticRigData) return;

    const { rig, refs } = kineticRigData;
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

  function tickKineticAnimation(now) {
    const { kineticPlaying, kineticRigData, kineticLastTs, kineticAnimClock } = store.getState();
    if (kineticPlaying && viewport.getAssemblyGroup() && kineticRigData) {
      const dt = kineticLastTs ? Math.min(0.06, (now - kineticLastTs) / 1000) : 0.016;
      const nextClock = (kineticAnimClock + dt) % KINETIC_CYCLE_SECONDS;
      store.setState({ kineticLastTs: now, kineticAnimClock: nextClock });
      const deg = evaluateKineticSweepCycle(nextClock);
      setKineticTurnAngle(deg, { fromLoop: true });
    } else {
      store.setState({ kineticLastTs: now });
    }
  }

  function rebuildCustomKinetic3D({ autoPlay = false, snapTopView = false } = {}) {
    const { activeModel } = store.getState();
    if (!activeModel || activeModel.id !== "kinetic_sign") return;
    const opts = collectKineticOptions();
    renderKineticSlotsSummary();

    if (dom.kineticStatusTag) dom.kineticStatusTag.textContent = "Building planetary gear rig…";
    if (dom.viewerLoading) {
      dom.viewerLoading.textContent = "Building custom planetary kinetic sign…";
      dom.viewerLoading.classList.remove("hidden");
    }

    requestAnimationFrame(() => {
      const t0 = performance.now();
      const rig = buildKineticAssemblyRig(opts);
      const dtMs = Math.round(performance.now() - t0);
      dom.viewerLoading?.classList.add("hidden");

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

      viewport.mountAssemblyGroup(group, {
        sizeVec: [204, 115, 30],
        maxDim: 204,
        heightY: 115,
        boxMin: [-102, 0, -16],
        boxMax: [102, 115, 16],
      });

      store.setState({
        kineticRigData: {
          rig,
          refs: { gearL, gearR, planets: planetRefs, tiles: tileRefs },
        },
      });

      setKineticTurnAngle(opts.turnAngle, { fromLoop: true });
      store.setState({ kineticPlaying: autoPlay });
      if (dom.kinPlayBtn) {
        dom.kinPlayBtn.textContent = autoPlay ? "⏸ Pause Gear Spin" : "▶ Animate 0° ↔ 180°";
      }

      const customScad = generateCustomKineticScadSource(activeModel.scad_code || "", opts);
      if (dom.scadCodeBlock) {
        dom.scadCodeBlock.textContent = customScad;
      }

      if (dom.kineticStatusTag) {
        dom.kineticStatusTag.textContent = `Ready · ${totalTris.toLocaleString()} tris in ${dtMs}ms`;
      }

      if (typeof onHudSpecs === "function") {
        onHudSpecs({
          size_mm: [203.4, 30.0, 114.8],
          tris: totalTris,
          customLabel: `${opts.word1.toUpperCase()} ↔ ${opts.word2.toUpperCase()} (Upright Rig)`,
        });
      }

      viewport.onResize();
      if (snapTopView) {
        viewport.flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
      } else {
        viewport.flyCameraTo({ azimuth_deg: 16, elevation_deg: 14, orthographic: false });
      }
      store?.emit?.("telemetry:generator", {
        generatorKind: "kinetic_sign",
        action: "preview_built",
        status: "ok",
        durationMs: dtMs,
        tris: totalTris,
      });
    });
  }

  function syncForActiveModel(model) {
    if (!dom.kineticDesignerCard) return;
    const isKinetic = model?.id === "kinetic_sign";
    dom.kineticDesignerCard.classList.toggle("hidden", !isKinetic);
    if (!isKinetic) {
      stopAnimation();
    } else {
      renderKineticSlotsSummary();
    }
  }

  function syncForActiveVariant(model, variant) {
    if (model?.id === "kinetic_sign" && dom.kinExportPart && variant) {
      if (KINETIC_EXPORT_PARTS.includes(variant.id) && variant.id !== "assembly") {
        dom.kinExportPart.value = variant.id;
      }
    }
  }

  function bindEvents() {
    viewport.registerFrameTicker("kinetic-gear-rig", tickKineticAnimation);
    if (!dom.kineticDesignerCard) return;

    let debounceTimer = null;
    const scheduleKineticRebuild = () => {
      renderKineticSlotsSummary();
      clearTimeout(debounceTimer);
      debounceTimer = setTimeout(
        () => rebuildCustomKinetic3D({ autoPlay: store.getState().kineticPlaying }),
        240
      );
    };

    dom.openKineticJumpBtn?.addEventListener("click", () => {
      if (typeof onOpenKineticModel === "function") {
        onOpenKineticModel();
      }
      dom.kineticDesignerCard.scrollIntoView({ behavior: "smooth", block: "nearest" });
      dom.kinWord1?.focus();
    });

    dom.kinWord1?.addEventListener("input", scheduleKineticRebuild);
    dom.kinWord2?.addEventListener("input", scheduleKineticRebuild);

    bindRangeSlider(dom.kinTileD, dom.kinTileDVal, {
      onInput: () => scheduleKineticRebuild(),
    });
    bindRangeSlider(dom.kinRelief, dom.kinReliefVal, {
      onInput: () => scheduleKineticRebuild(),
    });

    dom.kineticBuildBtn?.addEventListener("click", () => rebuildCustomKinetic3D({ autoPlay: false }));

    dom.kinAngleSlider?.addEventListener("input", () => {
      setKineticTurnAngle(Number(dom.kinAngleSlider.value));
    });

    dom.kinPlayBtn?.addEventListener("click", () => {
      if (!viewport.getAssemblyGroup()) {
        rebuildCustomKinetic3D({ autoPlay: true });
        return;
      }
      const nextPlaying = !store.getState().kineticPlaying;
      store.setState({ kineticPlaying: nextPlaying, kineticLastTs: performance.now() });
      dom.kinPlayBtn.textContent = nextPlaying ? "⏸ Pause Gear Spin" : "▶ Animate 0° ↔ 180°";
    });

    dom.kinSnap0Btn?.addEventListener("click", () => {
      if (!viewport.getAssemblyGroup()) rebuildCustomKinetic3D({ autoPlay: false, snapTopView: true });
      setKineticTurnAngle(0);
      viewport.flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
    });

    dom.kinSnap180Btn?.addEventListener("click", () => {
      if (!viewport.getAssemblyGroup()) rebuildCustomKinetic3D({ autoPlay: false, snapTopView: true });
      setKineticTurnAngle(180);
      viewport.flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
    });

    dom.kinTopCamBtn?.addEventListener("click", () => {
      viewport.flyCameraTo({ azimuth_deg: 0, elevation_deg: 8, orthographic: true });
    });

    dom.kineticDesignerCard.querySelectorAll(".kinetic-preset-chip").forEach((chip) => {
      chip.addEventListener("click", () => {
        if (dom.kinWord1) dom.kinWord1.value = chip.dataset.kw1 || "OPEN";
        if (dom.kinWord2) dom.kinWord2.value = chip.dataset.kw2 || "CLOSED";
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
        triggerBlobDownload(new Blob([built.stlBuffer], { type: "model/stl" }), fname, {
          generatorKind: "kinetic_sign",
          format: "stl",
        });
        const kb = (built.stlBuffer.byteLength / 1024).toFixed(0);
        dom.downloadKineticStlBtn.textContent = `↓ Download .STL (${kb} KB)`;
        setTimeout(() => {
          dom.downloadKineticStlBtn.textContent = prevLabel;
        }, 2500);
      });
    });

    dom.downloadKineticScadBtn?.addEventListener("click", () => {
      const opts = collectKineticOptions();
      const { activeModel } = store.getState();
      const scadText = generateCustomKineticScadSource(activeModel?.scad_code || "", opts);
      const fname = buildKineticFilename(opts, "scad");
      triggerBlobDownload(new Blob([scadText], { type: "text/plain;charset=utf-8" }), fname, {
        generatorKind: "kinetic_sign",
        format: "scad",
      });
    });
  }

  return {
    collectKineticOptions,
    renderKineticSlotsSummary,
    stopAnimation,
    setKineticTurnAngle,
    rebuildCustomKinetic3D,
    syncForActiveModel,
    syncForActiveVariant,
    bindEvents,
  };
}

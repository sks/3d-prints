/**
 * Standalone `.3MF` Reverse-Engineer, OpenSCAD WASM Editor & Filament Wastage Lab
 * Controller (`3mf-lab-app.js`).
 *
 * Keeps heavy WASM + `.3MF` buffers isolated in a Dedicated Web Worker and persisted
 * in IndexedDB so neither this workbench nor any blog page ever freezes.
 */

import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { STLLoader } from "three/addons/loaders/STLLoader.js";
import { applyTheme, escapeHtml, resolveInitialTheme, toggleTheme } from "./core/dom.js";
import { createBambuBuildPlate } from "./domains/viewport/cad-viewport.js";
import {
  canRedo,
  canUndo,
  createHistoryStack,
  getCurrentSnapshot,
  jumpToSnapshot,
  parseCustomizerParamsFromScad,
  pushSnapshot,
  redoSnapshot,
  undoSnapshot,
  updateScadParameterValue,
} from "./domains/wasm-lab/history-stack.js";
import { clearLabSession, loadLabSession, saveLabSession } from "./domains/wasm-lab/idb-store.js";
import {
  applyWastageSuggestion,
  diagnoseWastageAndSuggestFixes,
  synthesizeEditableScad,
} from "./domains/wasm-lab/threemf-reverse-engineer.js";
import { createOpenScadWorkerClient } from "./domains/wasm-lab/worker-client.js";

applyTheme(resolveInitialTheme(), document);
document.getElementById("themeToggleBtn")?.addEventListener("click", () => {
  toggleTheme(document);
});

const el = {
  workerBadge: document.getElementById("labWorkerBadge"),
  dropzone: document.getElementById("labDropzone"),
  fileInput: document.getElementById("labFileInput"),
  trySampleBtn: document.getElementById("labTrySampleBtn"),
  catalogSelect: document.getElementById("labCatalogSelect"),
  undoBtn: document.getElementById("labUndoBtn"),
  redoBtn: document.getElementById("labRedoBtn"),
  resetBtn: document.getElementById("labResetBtn"),
  progressBanner: document.getElementById("labProgressBanner"),
  progressText: document.getElementById("labProgressText"),
  activeFileTitle: document.getElementById("labActiveFileTitle"),
  compileBtn: document.getElementById("labCompileBtn"),
  synthModeBar: document.getElementById("labSynthModeBar"),
  customizerList: document.getElementById("labCustomizerList"),
  scadTextarea: document.getElementById("labScadTextarea"),
  historyCount: document.getElementById("labHistoryCount"),
  historyStrip: document.getElementById("labHistoryStrip"),
  consolePre: document.getElementById("labConsolePre"),
  viewportHost: document.getElementById("labViewportHost"),
  sectionRange: document.getElementById("labSectionRange"),
  sectionVal: document.getElementById("labSectionVal"),
  wireframeToggle: document.getElementById("labWireframeToggle"),
  exportStlBtn: document.getElementById("labExportStlBtn"),
  export3mfBtn: document.getElementById("labExport3mfBtn"),
  exportScadBtn: document.getElementById("labExportScadBtn"),
  applyAllFixesBtn: document.getElementById("labApplyAllFixesBtn"),
  savingsBanner: document.getElementById("labSavingsBanner"),
  metricsGrid: document.getElementById("labMetricsGrid"),
  suggestionsBadge: document.getElementById("labSuggestionsBadge"),
  suggestionsList: document.getElementById("labSuggestionsList"),
};

let baselineAnalysis = null;
let currentAnalysis = null;
let currentSuggestions = [];
let currentStlBuffer = null;
let uploadedBaseStlBuffer = null;
let activeFileName = "model.3mf";
let activeSynthMode = "mesh_surgery";
let isUploadedMeshProject = false;
let historyStack = createHistoryStack();
let catalogModels = [];

function setBusyStatus(busy, text = "") {
  if (el.progressBanner) {
    el.progressBanner.classList.toggle("hidden", !busy);
  }
  if (el.progressText && text) {
    el.progressText.textContent = text;
  }
  if (el.workerBadge) {
    el.workerBadge.textContent = busy ? `⚙ ${text.slice(0, 42)}…` : "⚡ Worker Idle · IndexedDB Saved";
  }
}

const workerClient = createOpenScadWorkerClient({
  libsZipUrl: "./assets/openscad-libs.zip",
  onStatus: ({ detail }) => {
    if (detail) setBusyStatus(true, detail);
  },
});

// --- Three.js 3D Bambu Build-Plate Viewport ---
function createLabViewport(hostEl) {
  let renderer = null;
  try {
    renderer = new THREE.WebGLRenderer({ antialias: true });
  } catch {
    hostEl.innerHTML =
      '<div class="contraption-3d-fallback muted-small">WebGL unavailable in this browser; 3D mesh metrics and WASM exports remain fully operational.</div>';
    return {
      loadStlBuffer() {},
      setCameraPreset() {},
      setSectionPct() {},
      setWireframe() {},
    };
  }

  const w = Math.max(300, hostEl.clientWidth || 540);
  const h = Math.max(340, hostEl.clientHeight || 420);
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(w, h);
  renderer.localClippingEnabled = true;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  hostEl.innerHTML = "";
  hostEl.appendChild(renderer.domElement);

  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x090e17);

  // Y-up Three.js world (matching createBambuBuildPlate: OpenSCAD Z -> Three.js +Y, OpenSCAD Y -> Three.js -Z)
  const camera = new THREE.PerspectiveCamera(38, w / h, 1, 1400);
  camera.position.set(150, 125, 165);

  const controls = new OrbitControls(camera, renderer.domElement);
  controls.target.set(0, 14, 0);
  controls.enableDamping = true;
  controls.dampingFactor = 0.08;
  controls.update();

  scene.add(new THREE.HemisphereLight(0xf1f5f9, 0x0f172a, 1.1));
  const dir1 = new THREE.DirectionalLight(0xffffff, 1.35);
  dir1.position.set(120, 200, 140);
  scene.add(dir1);
  const dir2 = new THREE.DirectionalLight(0x2dd4bf, 0.55);
  dir2.position.set(-130, -90, -110);
  scene.add(dir2);

  const plate = createBambuBuildPlate(256, 256);
  scene.add(plate);

  const clipPlane = new THREE.Plane(new THREE.Vector3(0, -1, 0), 500);
  const meshMat = new THREE.MeshStandardMaterial({
    color: 0x2dd4bf,
    roughness: 0.36,
    metalness: 0.14,
    side: THREE.DoubleSide,
    clippingPlanes: [clipPlane],
  });

  const stlLoader = new STLLoader();
  let activeMesh = null;
  let maxModelHeight = 40;

  const animate = () => {
    requestAnimationFrame(animate);
    controls.update();
    renderer.render(scene, camera);
  };
  requestAnimationFrame(animate);

  window.addEventListener("resize", () => {
    if (!hostEl.isConnected) return;
    const nw = Math.max(280, hostEl.clientWidth || w);
    const nh = Math.max(300, hostEl.clientHeight || h);
    camera.aspect = nw / nh;
    camera.updateProjectionMatrix();
    renderer.setSize(nw, nh);
  });

  return {
    loadStlBuffer(arrayBuffer) {
      if (!arrayBuffer) return;
      const geom = stlLoader.parse(arrayBuffer);
      // Convert OpenSCAD Z-up -> Three.js Y-up
      geom.rotateX(-Math.PI / 2);
      geom.computeVertexNormals();
      geom.computeBoundingBox();

      if (activeMesh) {
        scene.remove(activeMesh);
        activeMesh.geometry.dispose();
      }
      activeMesh = new THREE.Mesh(geom, meshMat);
      scene.add(activeMesh);

      const bb = geom.boundingBox;
      if (bb) {
        maxModelHeight = Math.max(4, bb.max.y - Math.min(0, bb.min.y));
        const cx = (bb.min.x + bb.max.x) * 0.5;
        const cy = (bb.min.y + bb.max.y) * 0.5;
        const cz = (bb.min.z + bb.max.z) * 0.5;
        controls.target.set(cx, Math.max(6, cy), cz);
      }
    },
    setCameraPreset(preset) {
      const span = Math.max(70, maxModelHeight * 2.6);
      if (preset === "front") camera.position.set(0, maxModelHeight * 0.6, span * 1.45);
      else if (preset === "top") camera.position.set(0, span * 1.65, 0.01);
      else if (preset === "bottom") camera.position.set(0, -span * 1.35, span * 0.45);
      else camera.position.set(span * 1.05, span * 0.9, span * 1.15);
      controls.update();
    },
    setSectionPct(pct) {
      if (pct >= 100) {
        clipPlane.constant = 2000;
      } else {
        clipPlane.constant = Math.max(0.4, (pct / 100) * maxModelHeight);
      }
    },
    setWireframe(enabled) {
      meshMat.wireframe = Boolean(enabled);
    },
  };
}

const viewport = createLabViewport(el.viewportHost);

// --- UI Rendering ---
function renderSavingsAndMetrics() {
  if (!currentAnalysis) return;
  const cur = currentAnalysis;
  const base = baselineAnalysis || cur;
  const deltaGrams = +(cur.plaGrams - base.plaGrams).toFixed(1);
  const deltaPct =
    base.plaGrams > 0 ? +(((cur.plaGrams - base.plaGrams) / base.plaGrams) * 100).toFixed(1) : 0;
  const savedCost = +((base.plaGrams - cur.plaGrams) * 0.022).toFixed(2);

  if (el.savingsBanner) {
    if (deltaGrams < -0.2) {
      el.savingsBanner.innerHTML = `
        <div class="wasm-savings-highlight">
          <div>
            <span class="pill-ok">🎉 Filament Saved: ${deltaGrams} g PLA (${deltaPct}%)</span>
            <strong style="margin-left:0.45rem">Saves ~$${savedCost.toFixed(2)} per print</strong>
          </div>
          <div class="muted-small">
            Baseline: <code>${base.plaGrams} g</code> (${base.volumeCm3} cm³) → Current: <strong><code>${cur.plaGrams} g</code> (${cur.volumeCm3} cm³)</strong>
          </div>
        </div>
      `;
    } else {
      el.savingsBanner.innerHTML = `
        <div style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:0.4rem;align-items:center">
          <div><strong>Current Filament:</strong> <code>${cur.plaGrams} g PLA</code> (${cur.volumeCm3} cm³ · ~$${cur.estCostUsd.toFixed(2)})</div>
          ${
            cur.estimatedRecoverableGrams >= 2.0
              ? `<span class="badge" style="background:rgba(245,158,11,0.18);color:#fbbf24">⚡ Up to ~${cur.estimatedRecoverableGrams} g recoverable below</span>`
              : `<span class="pill-ok">✓ Lean Structural Profile</span>`
          }
        </div>
      `;
    }
  }

  if (el.metricsGrid) {
    const items = [
      ["PLA Mass", `${cur.plaGrams} g`],
      ["Volume", `${cur.volumeCm3} cm³`],
      ["Size (X×Y×Z)", `${cur.sizeMm[0]}×${cur.sizeMm[1]}×${cur.sizeMm[2]} mm`],
      ["Watertight", cur.isWatertight ? "✓ Yes (0 leaks)" : `⚠ ${cur.openEdges} open`],
      ["Connected Shells", `${cur.shells}`],
      ["Build Plate Z", `${cur.minZ >= 0 ? "+" : ""}${cur.minZ} mm`],
      ["Steep Overhang", `${cur.steepOverhangMm2} mm²`],
      ["Wastage Score", `${cur.wastageScore} / 100`],
    ];
    el.metricsGrid.innerHTML = items
      .map(
        ([label, val]) => `
        <div class="metric-box">
          <div class="m-label">${escapeHtml(label)}</div>
          <div class="m-val">${escapeHtml(val)}</div>
        </div>
      `
      )
      .join("");
  }

  if (el.suggestionsBadge) {
    el.suggestionsBadge.textContent = String(currentSuggestions.length);
  }
  const actionable = currentSuggestions.filter((s) => s.id !== "normalize_3mf_color");
  if (el.applyAllFixesBtn) {
    el.applyAllFixesBtn.classList.toggle("hidden", actionable.length === 0);
  }

  if (el.suggestionsList) {
    if (!currentSuggestions.length) {
      el.suggestionsList.innerHTML =
        '<div class="pill-ok" style="display:inline-block">✓ Zero filament wastage or DFM issues detected! Ready to export &amp; slice.</div>';
    } else {
      el.suggestionsList.innerHTML = currentSuggestions
        .map(
          (s) => `
          <div class="wasm-suggestion-card" data-sug-severity="${escapeHtml(s.severity)}">
            <div class="wasm-sug-top">
              <strong>${escapeHtml(s.title)}</strong>
              <span class="pill-ok">-${s.estimatedSavingsGrams} g (~${s.estimatedSavingsPct}%)</span>
            </div>
            <p class="muted-small" style="margin:0.3rem 0 0.5rem">${escapeHtml(s.why)}</p>
            ${
              s.id === "normalize_3mf_color"
                ? `<button type="button" class="btn btn-secondary wasm-sug-btn" data-export-clean-3mf="true">⬇ Export Clean 1-Color .3MF Now</button>`
                : `<button type="button" class="btn btn-primary wasm-sug-btn" data-apply-sug="${escapeHtml(s.id)}">✨ Apply Fix (${escapeHtml(s.fixLabel)}) &amp; Compile</button>`
            }
          </div>
        `
        )
        .join("");

      for (const btn of el.suggestionsList.querySelectorAll("[data-apply-sug]")) {
        btn.addEventListener("click", () => {
          const sugId = btn.getAttribute("data-apply-sug");
          if (sugId) handleApplySuggestion(sugId);
        });
      }
      for (const btn of el.suggestionsList.querySelectorAll("[data-export-clean-3mf]")) {
        btn.addEventListener("click", () => triggerClean3mfDownload());
      }
    }
  }
}

function renderCustomizerControls(scadCode) {
  if (!el.customizerList) return;
  const params = parseCustomizerParamsFromScad(scadCode);
  if (!params.length) {
    el.customizerList.innerHTML =
      '<p class="muted-small">No top-level Customizer parameters found before <code>/* [Hidden] */</code>; edit the OpenSCAD source directly below.</p>';
    return;
  }

  el.customizerList.innerHTML = params
    .map((p) => {
      let inputHtml = "";
      if (p.control === "select" && p.enumOptions) {
        inputHtml = `<select class="filter-select" data-param-name="${escapeHtml(p.name)}" data-param-type="${escapeHtml(p.valueType)}">
          ${p.enumOptions
            .map(
              (o) =>
                `<option value="${escapeHtml(o.value)}" ${String(p.value) === String(o.value) ? "selected" : ""}>${escapeHtml(o.label)}</option>`
            )
            .join("")}
        </select>`;
      } else if (p.control === "boolean") {
        inputHtml = `<input type="checkbox" data-param-name="${escapeHtml(p.name)}" data-param-type="boolean" ${p.value ? "checked" : ""} />`;
      } else if (p.control === "range") {
        inputHtml = `
          <div class="wasm-range-wrap">
            <input type="range" min="${p.min}" max="${p.max}" step="${p.step}" value="${p.value}" data-param-name="${escapeHtml(p.name)}" data-param-type="number" class="contraption-range-input" />
            <code class="wasm-param-val" data-param-readout="${escapeHtml(p.name)}">${p.value}</code>
          </div>
        `;
      } else {
        inputHtml = `<input type="${p.valueType === "number" ? "number" : "text"}" value="${escapeHtml(String(p.value))}" data-param-name="${escapeHtml(p.name)}" data-param-type="${escapeHtml(p.valueType)}" class="search-input" style="max-width:120px;padding:0.25rem 0.45rem" />`;
      }

      return `
        <div class="wasm-param-row">
          <div class="wasm-param-meta">
            <code>${escapeHtml(p.name)}</code>
            <span class="muted-small">${escapeHtml(p.description)}</span>
          </div>
          <div class="wasm-param-ctrl">${inputHtml}</div>
        </div>
      `;
    })
    .join("");

  for (const ctrl of el.customizerList.querySelectorAll("[data-param-name]")) {
    const pName = ctrl.getAttribute("data-param-name");
    const pType = ctrl.getAttribute("data-param-type");

    if (ctrl.type === "range") {
      ctrl.addEventListener("input", () => {
        const ro = el.customizerList.querySelector(`[data-param-readout="${pName}"]`);
        if (ro) ro.textContent = ctrl.value;
      });
    }

    ctrl.addEventListener("change", () => {
      const rawVal = ctrl.type === "checkbox" ? ctrl.checked : ctrl.value;
      const updatedScad = updateScadParameterValue(
        el.scadTextarea.value,
        pName,
        rawVal,
        pType
      );
      commitScadEditAndCompile(updatedScad, `Set ${pName} = ${rawVal}`);
    });
  }
}

function renderHistoryTimeline() {
  if (el.undoBtn) el.undoBtn.disabled = !canUndo(historyStack);
  if (el.redoBtn) el.redoBtn.disabled = !canRedo(historyStack);
  if (el.historyCount) el.historyCount.textContent = `${historyStack.entries.length}`;
  if (!el.historyStrip) return;

  el.historyStrip.innerHTML = historyStack.entries
    .map(
      (item, idx) => `
      <button
        type="button"
        class="preset-chip ${idx === historyStack.index ? "active" : ""}"
        data-hist-idx="${idx}"
        title="Jump to step #${idx + 1}: ${escapeHtml(item.label || "Edit")}"
      >
        #${idx + 1} ${escapeHtml((item.label || "Edit").slice(0, 34))}${item.plaGrams ? ` (${item.plaGrams}g)` : ""}
      </button>
    `
    )
    .join("");

  for (const chip of el.historyStrip.querySelectorAll("[data-hist-idx]")) {
    chip.addEventListener("click", () => {
      const idx = Number(chip.getAttribute("data-hist-idx"));
      historyStack = jumpToSnapshot(historyStack, idx);
      restoreFromActiveSnapshot();
    });
  }
}

async function persistSessionToIdb() {
  await saveLabSession("active", {
    activeFileName,
    activeSynthMode,
    isUploadedMeshProject,
    baselineAnalysis,
    currentAnalysis,
    uploadedBaseStlBuffer,
    historyStack,
  });
}

function enableExports(enabled) {
  if (el.exportStlBtn) el.exportStlBtn.disabled = !enabled;
  if (el.export3mfBtn) el.export3mfBtn.disabled = !enabled;
  if (el.exportScadBtn) el.exportScadBtn.disabled = !enabled;
}

async function compileCurrentScad(scadCode, historyLabel = null) {
  setBusyStatus(true, "Compiling OpenSCAD (Manifold WASM)…");
  try {
    const res = await workerClient.compileScad({
      scadCode,
      uploadedStlBytes: isUploadedMeshProject ? uploadedBaseStlBuffer : null,
    });
    if (res?.superseded) return;

    currentStlBuffer = res.stlBuffer;
    currentAnalysis = res.analysis;
    currentSuggestions = res.suggestions;
    if (!baselineAnalysis) baselineAnalysis = res.analysis;

    viewport.loadStlBuffer(res.stlBuffer);
    enableExports(true);

    if (historyLabel) {
      historyStack = pushSnapshot(historyStack, {
        scadCode,
        label: historyLabel,
        plaGrams: res.analysis.plaGrams,
      });
    } else {
      // Attach latest gram count to current snapshot
      historyStack = pushSnapshot(historyStack, {
        scadCode,
        label: getCurrentSnapshot(historyStack)?.label || "Compiled",
        plaGrams: res.analysis.plaGrams,
      });
    }

    if (el.consolePre) {
      el.consolePre.textContent =
        `✓ Compiled in ${res.elapsedMs} ms (Manifold WASM) · ${res.analysis.triCount.toLocaleString()} tris · ${res.analysis.volumeCm3} cm³\n` +
        (res.logs?.length ? res.logs.join("\n") : "Status: NoError (0 warnings)");
    }

    renderSavingsAndMetrics();
    renderHistoryTimeline();
    await persistSessionToIdb();
  } catch (err) {
    if (el.consolePre) {
      el.consolePre.textContent = String(err?.message || err);
    }
  } finally {
    setBusyStatus(false);
  }
}

function commitScadEditAndCompile(nextScad, label) {
  if (el.scadTextarea) el.scadTextarea.value = nextScad;
  renderCustomizerControls(nextScad);
  historyStack = pushSnapshot(historyStack, { scadCode: nextScad, label });
  renderHistoryTimeline();
  compileCurrentScad(nextScad, null);
}

function restoreFromActiveSnapshot() {
  const snap = getCurrentSnapshot(historyStack);
  if (!snap) return;
  if (el.scadTextarea) el.scadTextarea.value = snap.scadCode;
  renderCustomizerControls(snap.scadCode);
  renderHistoryTimeline();
  compileCurrentScad(snap.scadCode, null);
}

function handleApplySuggestion(suggestionId) {
  if (!currentAnalysis || !el.scadTextarea) return;
  const { scadCode, appliedLabels } = applyWastageSuggestion(
    el.scadTextarea.value,
    suggestionId,
    currentAnalysis
  );
  if (!appliedLabels.length) return;
  commitScadEditAndCompile(scadCode, `Auto-Fix: ${appliedLabels.join(" + ")}`);
}

async function handleUploadedFile(file, { useSampleBloated = false } = {}) {
  try {
    if (!useSampleBloated && file && file.name.toLowerCase().endsWith(".scad")) {
      const text = await file.text();
      activeFileName = file.name;
      isUploadedMeshProject = false;
      uploadedBaseStlBuffer = null;
      baselineAnalysis = null;
      el.synthModeBar?.classList.add("hidden");
      if (el.activeFileTitle) el.activeFileTitle.textContent = file.name;
      if (el.scadTextarea) el.scadTextarea.value = text;
      renderCustomizerControls(text);
      historyStack = createHistoryStack({ scadCode: text, label: `Opened ${file.name}` });
      renderHistoryTimeline();
      await compileCurrentScad(text, null);
      return;
    }

    setBusyStatus(true, "Reverse-engineering mesh in Web Worker…");
    const buf = useSampleBloated ? null : await file.arrayBuffer();
    const res = await workerClient.analyzeUpload({
      fileBuffer: buf,
      fileName: useSampleBloated ? "heavy_solid_desk_pedestal.3mf" : file.name,
      scadMode: activeSynthMode,
      useSampleBloated,
    });

    activeFileName = res.fileName;
    isUploadedMeshProject = true;
    uploadedBaseStlBuffer = res.stlBuffer.slice(0);
    currentStlBuffer = res.stlBuffer;
    baselineAnalysis = res.analysis;
    currentAnalysis = res.analysis;
    currentSuggestions = res.suggestions;

    el.synthModeBar?.classList.remove("hidden");
    if (el.activeFileTitle) {
      el.activeFileTitle.textContent = `${res.fileName} (${res.analysis.sizeMm.join("×")} mm)`;
    }
    if (el.scadTextarea) el.scadTextarea.value = res.scadCode;

    viewport.loadStlBuffer(res.stlBuffer);
    viewport.setCameraPreset("iso");
    enableExports(true);

    historyStack = createHistoryStack({
      scadCode: res.scadCode,
      label: `Uploaded ${res.fileName}`,
      plaGrams: res.analysis.plaGrams,
    });

    if (el.consolePre) {
      el.consolePre.textContent =
        `✓ Reverse-engineered '${res.fileName}' in ${res.elapsedMs} ms\n` +
        `Objects: ${(res.objectNames || []).join(", ") || "1"} | Colors: ${(res.uniqueColorHexes || []).join(", ") || "Monochrome"}\n` +
        `Initial Volume: ${res.analysis.volumeCm3} cm³ (${res.analysis.plaGrams} g PLA)`;
    }

    renderCustomizerControls(res.scadCode);
    renderSavingsAndMetrics();
    renderHistoryTimeline();
    await persistSessionToIdb();
  } catch (err) {
    if (el.consolePre) el.consolePre.textContent = `Upload Error: ${err?.message || err}`;
  } finally {
    setBusyStatus(false);
  }
}

function downloadBlob(bytesOrText, filename, mimeType) {
  const blob = new Blob([bytesOrText], { type: mimeType });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1500);
}

async function triggerClean3mfDownload() {
  if (!currentStlBuffer) return;
  const stem = activeFileName.replace(/\.(3mf|stl|scad)$/i, "");
  setBusyStatus(true, "Building normalized 1-color .3MF…");
  try {
    const res = await workerClient.exportClean3mf({
      stlBuffer: currentStlBuffer,
      objectName: `${stem}_optimized`,
    });
    downloadBlob(res.threemfBuffer, `${stem}_optimized_clean.3mf`, "model/3mf");
  } finally {
    setBusyStatus(false);
  }
}

// --- Event Bindings ---
el.dropzone?.addEventListener("click", () => el.fileInput?.click());
el.dropzone?.addEventListener("keydown", (e) => {
  if (e.key === "Enter" || e.key === " ") {
    e.preventDefault();
    el.fileInput?.click();
  }
});
el.dropzone?.addEventListener("dragover", (e) => {
  e.preventDefault();
  el.dropzone.classList.add("drag-over");
});
el.dropzone?.addEventListener("dragleave", () => {
  el.dropzone.classList.remove("drag-over");
});
el.dropzone?.addEventListener("drop", (e) => {
  e.preventDefault();
  el.dropzone.classList.remove("drag-over");
  const file = e.dataTransfer?.files?.[0];
  if (file) handleUploadedFile(file);
});
el.fileInput?.addEventListener("change", () => {
  const file = el.fileInput.files?.[0];
  if (file) handleUploadedFile(file);
});

el.trySampleBtn?.addEventListener("click", () => {
  handleUploadedFile(null, { useSampleBloated: true });
});

for (const btn of el.synthModeBar?.querySelectorAll("[data-synth-mode]") || []) {
  btn.addEventListener("click", () => {
    const nextMode = btn.getAttribute("data-synth-mode");
    if (!nextMode || !baselineAnalysis) return;
    activeSynthMode = nextMode;
    for (const b of el.synthModeBar.querySelectorAll("[data-synth-mode]")) {
      b.classList.toggle("active", b === btn);
    }
    const nextScad = synthesizeEditableScad(baselineAnalysis, {
      mode: activeSynthMode,
      fileName: activeFileName,
    });
    currentSuggestions = diagnoseWastageAndSuggestFixes(baselineAnalysis, nextScad);
    commitScadEditAndCompile(
      nextScad,
      nextMode === "parametric_shell" ? "Switched to Pure Parametric Shell" : "Switched to Direct Mesh Surgery"
    );
  });
}

el.compileBtn?.addEventListener("click", () => {
  if (!el.scadTextarea?.value.trim()) return;
  commitScadEditAndCompile(el.scadTextarea.value, "Manual .SCAD Compile");
});

el.scadTextarea?.addEventListener("keydown", (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key === "Enter") {
    e.preventDefault();
    commitScadEditAndCompile(el.scadTextarea.value, "Manual .SCAD Compile");
  }
});

el.undoBtn?.addEventListener("click", () => {
  if (!canUndo(historyStack)) return;
  historyStack = undoSnapshot(historyStack);
  restoreFromActiveSnapshot();
});

el.redoBtn?.addEventListener("click", () => {
  if (!canRedo(historyStack)) return;
  historyStack = redoSnapshot(historyStack);
  restoreFromActiveSnapshot();
});

el.resetBtn?.addEventListener("click", async () => {
  if (historyStack.entries.length > 0) {
    historyStack = jumpToSnapshot(historyStack, 0);
    restoreFromActiveSnapshot();
  } else {
    await clearLabSession("active");
  }
});

document.addEventListener("keydown", (e) => {
  const tag = e.target?.tagName;
  if (tag === "TEXTAREA" || tag === "INPUT") return;
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z" && !e.shiftKey) {
    if (canUndo(historyStack)) {
      e.preventDefault();
      historyStack = undoSnapshot(historyStack);
      restoreFromActiveSnapshot();
    }
  } else if (
    ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "y") ||
    ((e.ctrlKey || e.metaKey) && e.shiftKey && e.key.toLowerCase() === "z")
  ) {
    if (canRedo(historyStack)) {
      e.preventDefault();
      historyStack = redoSnapshot(historyStack);
      restoreFromActiveSnapshot();
    }
  }
});

el.applyAllFixesBtn?.addEventListener("click", () => {
  handleApplySuggestion("all");
});

for (const camBtn of document.querySelectorAll("[data-lab-cam]")) {
  camBtn.addEventListener("click", () => {
    const preset = camBtn.getAttribute("data-lab-cam");
    viewport.setCameraPreset(preset);
    if (preset === "bottom") {
      // Reset section slice to 100% when inspecting underside Z=0 cells
      if (el.sectionRange) el.sectionRange.value = "100";
      if (el.sectionVal) el.sectionVal.textContent = "100%";
      viewport.setSectionPct(100);
    }
  });
}

el.sectionRange?.addEventListener("input", () => {
  const pct = Number(el.sectionRange.value);
  if (el.sectionVal) el.sectionVal.textContent = `${pct}%`;
  viewport.setSectionPct(pct);
});

el.wireframeToggle?.addEventListener("change", () => {
  viewport.setWireframe(el.wireframeToggle.checked);
});

el.exportStlBtn?.addEventListener("click", () => {
  if (!currentStlBuffer) return;
  const stem = activeFileName.replace(/\.(3mf|stl|scad)$/i, "");
  downloadBlob(currentStlBuffer, `${stem}_optimized.stl`, "model/stl");
});

el.export3mfBtn?.addEventListener("click", () => triggerClean3mfDownload());

el.exportScadBtn?.addEventListener("click", () => {
  if (!el.scadTextarea?.value) return;
  const stem = activeFileName.replace(/\.(3mf|stl|scad)$/i, "");
  downloadBlob(el.scadTextarea.value, `${stem}_parametric.scad`, "application/x-openscad");
});

async function loadCatalogModelIntoLab(modelObj) {
  if (!modelObj) return;
  activeFileName = `${modelObj.id}.scad`;
  isUploadedMeshProject = false;
  uploadedBaseStlBuffer = null;
  baselineAnalysis = null;
  el.synthModeBar?.classList.add("hidden");
  if (el.activeFileTitle) el.activeFileTitle.textContent = modelObj.title || modelObj.id;

  let scad = modelObj.scad_code || "";
  if (!scad && modelObj.scad_url) {
    const resp = await fetch(modelObj.scad_url);
    if (resp.ok) scad = await resp.text();
  }
  if (!scad) return;

  if (el.scadTextarea) el.scadTextarea.value = scad;
  renderCustomizerControls(scad);
  historyStack = createHistoryStack({ scadCode: scad, label: `Loaded ${modelObj.id}` });
  renderHistoryTimeline();

  // Immediately preview pre-built STL while WASM initializes or waits for user edits
  const primaryVar =
    (modelObj.variants || []).find((v) => !v.is_assembly) || (modelObj.variants || [])[0];
  if (primaryVar?.stl_url) {
    try {
      const stlResp = await fetch(primaryVar.stl_url);
      if (stlResp.ok) {
        const buf = await stlResp.arrayBuffer();
        currentStlBuffer = buf;
        viewport.loadStlBuffer(buf);
        viewport.setCameraPreset("iso");
        enableExports(true);
      }
    } catch {
      // Ignore prebuilt preview failure; user can compile via WASM
    }
  }
  await compileCurrentScad(scad, null);
}

// --- Bootstrap: Restore IndexedDB Session, `?model=<id>` Deep-Link, or Ready Demo ---
(async function initLab() {
  const params = new URLSearchParams(window.location.search);
  const requestedModelId = params.get("model");

  try {
    const resp = await fetch("./data/catalog.json");
    if (resp.ok) {
      const cat = await resp.json();
      catalogModels = cat.models || [];
      if (el.catalogSelect) {
        el.catalogSelect.innerHTML =
          '<option value="">📂 Or pick a Catalog Model (172)…</option>' +
          catalogModels
            .map((m) => `<option value="${escapeHtml(m.id)}">${escapeHtml(m.title)}</option>`)
            .join("");
        el.catalogSelect.addEventListener("change", () => {
          const found = catalogModels.find((m) => m.id === el.catalogSelect.value);
          if (found) loadCatalogModelIntoLab(found);
        });
      }
    }
  } catch {
    // Catalog optional on standalone deployments
  }

  if (requestedModelId && catalogModels.length) {
    const found = catalogModels.find((m) => m.id === requestedModelId);
    if (found) {
      if (el.catalogSelect) el.catalogSelect.value = found.id;
      await loadCatalogModelIntoLab(found);
      return;
    }
  }

  // Restore previous session from IndexedDB if available
  const saved = await loadLabSession("active");
  if (saved?.historyStack?.entries?.length) {
    activeFileName = saved.activeFileName || "restored.3mf";
    activeSynthMode = saved.activeSynthMode || "mesh_surgery";
    isUploadedMeshProject = Boolean(saved.isUploadedMeshProject);
    baselineAnalysis = saved.baselineAnalysis || null;
    currentAnalysis = saved.currentAnalysis || null;
    uploadedBaseStlBuffer = saved.uploadedBaseStlBuffer || null;
    historyStack = saved.historyStack;

    if (isUploadedMeshProject) {
      el.synthModeBar?.classList.remove("hidden");
      if (uploadedBaseStlBuffer) {
        currentStlBuffer = uploadedBaseStlBuffer;
        viewport.loadStlBuffer(uploadedBaseStlBuffer);
        enableExports(true);
      }
    }
    if (el.activeFileTitle) el.activeFileTitle.textContent = `${activeFileName} (Restored from IndexedDB)`;
    const snap = getCurrentSnapshot(historyStack);
    if (snap && el.scadTextarea) {
      el.scadTextarea.value = snap.scadCode;
      renderCustomizerControls(snap.scadCode);
      if (currentAnalysis) {
        currentSuggestions = diagnoseWastageAndSuggestFixes(currentAnalysis, snap.scadCode);
        renderSavingsAndMetrics();
      }
    }
    renderHistoryTimeline();
    return;
  }

  // First-time visitor: auto-load the sample bloated .3MF analysis (instant, <20 ms, zero WASM download until user clicks Fix/Compile!)
  await handleUploadedFile(null, { useSampleBloated: true });
})();

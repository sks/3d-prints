/**
 * Standalone 3MF → OpenSCAD converter page controller (`3mf-to-openscad-app.js`).
 *
 * Everything happens in the browser: the .3MF bytes are read with FileReader,
 * unpacked and converted by `threemf-to-scad.js`, previewed on a 2D canvas,
 * and downloaded as a `.scad` Blob. There is no backend and no upload.
 */

import {
  applyTheme,
  bindCopyButton,
  escapeHtml,
  resolveInitialTheme,
  toggleTheme,
  triggerBlobDownload,
} from "./core/dom.js";
import {
  buildSample3mfBytes,
  convert3mfToScad,
} from "./domains/wasm-lab/threemf-to-scad.js";

applyTheme(resolveInitialTheme(), document);
document.getElementById("themeToggleBtn")?.addEventListener("click", () => {
  toggleTheme(document);
});

const el = {
  dropzone: document.getElementById("convDropzone"),
  fileInput: document.getElementById("convFileInput"),
  sampleBtn: document.getElementById("convSampleBtn"),
  precision: document.getElementById("convPrecision"),
  style: document.getElementById("convStyle"),
  colors: document.getElementById("convColors"),
  dropToBed: document.getElementById("convDropToBed"),
  centerXY: document.getElementById("convCenterXY"),
  convertBtn: document.getElementById("convConvertBtn"),
  error: document.getElementById("convError"),
  warnings: document.getElementById("convWarnings"),
  progress: document.getElementById("convProgress"),
  progressText: document.getElementById("convProgressText"),
  stats: document.getElementById("convStats"),
  unitBadge: document.getElementById("convUnitBadge"),
  preview: document.getElementById("convPreview"),
  previewHint: document.getElementById("convPreviewHint"),
  scad: document.getElementById("convScad"),
  copyBtn: document.getElementById("convCopyBtn"),
  downloadBtn: document.getElementById("convDownloadBtn"),
};

let pendingBytes = null;
let pendingFileName = "model.3mf";
let currentScad = "";
let currentFileName = "model";
let currentPreview = null;
let busy = false;

function formatBytes(bytes) {
  if (!Number.isFinite(bytes) || bytes <= 0) return "0 B";
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

function formatMm(value) {
  const rounded = Math.round(value * 100) / 100;
  return Number.isInteger(rounded) ? String(rounded) : rounded.toFixed(2);
}

function showError(message) {
  el.error.textContent = message;
  el.error.hidden = false;
}

function hideError() {
  el.error.hidden = true;
  el.error.textContent = "";
}

function showWarnings(warnings) {
  if (!warnings || warnings.length === 0) {
    el.warnings.hidden = true;
    el.warnings.textContent = "";
    return;
  }
  el.warnings.textContent = `⚠ ${warnings.join(" ")}`;
  el.warnings.hidden = false;
}

function setBusy(isBusy, message = "") {
  busy = isBusy;
  el.progress.hidden = !isBusy;
  if (message) el.progressText.textContent = message;
  el.convertBtn.disabled = isBusy;
  el.sampleBtn.disabled = isBusy;
  el.convertBtn.textContent = isBusy ? "⏳ Converting…" : "⚡ Convert to OpenSCAD";
}

function nextFrame() {
  return new Promise((resolve) => requestAnimationFrame(() => resolve()));
}

function renderStats(stats) {
  const size = stats.boundingBox?.size;
  const items = [
    ["Objects", String(stats.objects)],
    ["Instances", String(stats.instances)],
    ["Triangles", stats.triangles.toLocaleString()],
    ["Vertices", stats.vertices.toLocaleString()],
    ["Materials", String(stats.materials)],
    ["Colours", String(stats.colors)],
    [
      "Size (X×Y×Z)",
      size ? `${formatMm(size[0])}×${formatMm(size[1])}×${formatMm(size[2])} mm` : "—",
    ],
    [
      "Shapes",
      Object.entries(stats.shapes || {})
        .map(([kind, count]) => `${count} ${kind}`)
        .join(" · ") || "—",
    ],
    ["Source .3MF", formatBytes(stats.sourceBytes)],
    ["Generated .scad", formatBytes(stats.scadBytes)],
  ];
  if (stats.degenerateTriangles > 0) {
    items.push(["Degenerate tris", `⚠ ${stats.degenerateTriangles.toLocaleString()}`]);
  }
  el.stats.innerHTML = items
    .map(
      ([label, value]) => `
      <div class="metric-box">
        <div class="m-label">${escapeHtml(label)}</div>
        <div class="m-val">${escapeHtml(value)}</div>
      </div>
    `
    )
    .join("");
  el.unitBadge.textContent =
    stats.unitScale === 1 ? "mm" : `× ${formatMm(stats.unitScale)} to mm`;
}

function drawPreview(preview) {
  currentPreview = preview;
  const canvas = el.preview;
  const wrap = canvas.parentElement;
  const width = Math.max(1, Math.round(wrap.clientWidth || 320));
  const height = 260;
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.round(width * dpr);
  canvas.height = Math.round(height * dpr);
  canvas.style.height = `${height}px`;

  const ctx = canvas.getContext("2d");
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.clearRect(0, 0, width, height);

  if (!preview || preview.triangleCount === 0) {
    el.previewHint.textContent = "No triangles available for preview.";
    return;
  }

  const positions = preview.positions;
  let minX = Infinity;
  let minY = Infinity;
  let minZ = Infinity;
  let maxX = -Infinity;
  let maxY = -Infinity;
  let maxZ = -Infinity;
  for (let i = 0; i < positions.length; i += 3) {
    const x = positions[i];
    const y = positions[i + 1];
    const z = positions[i + 2];
    if (x < minX) minX = x;
    if (x > maxX) maxX = x;
    if (y < minY) minY = y;
    if (y > maxY) maxY = y;
    if (z < minZ) minZ = z;
    if (z > maxZ) maxZ = z;
  }

  // Classic isometric projection: X/Y spread horizontally, Z rises vertically.
  const cosA = Math.cos(Math.PI / 6);
  const sinA = Math.sin(Math.PI / 6);
  const project = (x, y, z) => [(x - y) * cosA, (x + y) * sinA - z];

  const corners = [
    project(minX, minY, minZ),
    project(maxX, maxY, maxZ),
    project(minX, maxY, minZ),
    project(maxX, minY, maxZ),
  ];
  let projMinX = Infinity;
  let projMaxX = -Infinity;
  let projMinY = Infinity;
  let projMaxY = -Infinity;
  for (const [px, py] of corners) {
    if (px < projMinX) projMinX = px;
    if (px > projMaxX) projMaxX = px;
    if (py < projMinY) projMinY = py;
    if (py > projMaxY) projMaxY = py;
  }
  const spanX = Math.max(1e-6, projMaxX - projMinX);
  const spanY = Math.max(1e-6, projMaxY - projMinY);
  const padding = 18;
  const scale = Math.min((width - padding * 2) / spanX, (height - padding * 2) / spanY);
  const offsetX = (width - spanX * scale) / 2 - projMinX * scale;
  const offsetY = (height - spanY * scale) / 2 - projMinY * scale;

  const toScreen = (x, y, z) => {
    const [px, py] = project(x, y, z);
    return [px * scale + offsetX, py * scale + offsetY];
  };

  const colors = preview.colors;
  const triCount = preview.triangleCount;
  const projected = new Float32Array(triCount * 6);
  const depths = new Float32Array(triCount);
  const shades = new Float32Array(triCount);
  const lightX = 0.4;
  const lightY = -0.5;
  const lightZ = 0.75;
  const lightLength = Math.hypot(lightX, lightY, lightZ);
  for (let t = 0; t < triCount; t += 1) {
    const p = t * 9;
    const [x0, y0] = toScreen(positions[p], positions[p + 1], positions[p + 2]);
    const [x1, y1] = toScreen(positions[p + 3], positions[p + 4], positions[p + 5]);
    const [x2, y2] = toScreen(positions[p + 6], positions[p + 7], positions[p + 8]);
    projected[t * 6] = x0;
    projected[t * 6 + 1] = y0;
    projected[t * 6 + 2] = x1;
    projected[t * 6 + 3] = y1;
    projected[t * 6 + 4] = x2;
    projected[t * 6 + 5] = y2;
    depths[t] =
      positions[p] +
      positions[p + 1] +
      positions[p + 2] +
      positions[p + 3] +
      positions[p + 4] +
      positions[p + 5] +
      positions[p + 6] +
      positions[p + 7] +
      positions[p + 8];

    const ax = positions[p + 3] - positions[p];
    const ay = positions[p + 4] - positions[p + 1];
    const az = positions[p + 5] - positions[p + 2];
    const bx = positions[p + 6] - positions[p];
    const by = positions[p + 7] - positions[p + 1];
    const bz = positions[p + 8] - positions[p + 2];
    let nx = ay * bz - az * by;
    let ny = az * bx - ax * bz;
    let nz = ax * by - ay * bx;
    const normalLength = Math.hypot(nx, ny, nz) || 1;
    nx /= normalLength;
    ny /= normalLength;
    nz /= normalLength;
    const lambert = (nx * lightX + ny * lightY + nz * lightZ) / lightLength;
    shades[t] = 0.58 + 0.42 * Math.max(0, lambert);
  }

  // Painter's algorithm: draw far triangles first so nearer faces win.
  const order = Array.from({ length: triCount }, (_, index) => index).sort(
    (a, b) => depths[a] - depths[b]
  );
  ctx.lineWidth = 0.45;
  ctx.lineJoin = "round";
  for (const t of order) {
    const c = t * 4;
    const shade = shades[t];
    const r = Math.round(colors[c] * 255 * shade);
    const g = Math.round(colors[c + 1] * 255 * shade);
    const b = Math.round(colors[c + 2] * 255 * shade);
    const p = t * 6;
    ctx.fillStyle = `rgba(${r}, ${g}, ${b}, 0.95)`;
    ctx.strokeStyle = `rgba(${Math.round(r * 0.55)}, ${Math.round(g * 0.55)}, ${Math.round(b * 0.55)}, 0.9)`;
    ctx.beginPath();
    ctx.moveTo(projected[p], projected[p + 1]);
    ctx.lineTo(projected[p + 2], projected[p + 3]);
    ctx.lineTo(projected[p + 4], projected[p + 5]);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();
  }

  el.previewHint.textContent = preview.sampled
    ? `Preview of ${preview.triangleCount.toLocaleString()} sampled triangles (mesh has ${preview.sourceTriangles.toLocaleString()}).`
    : `Preview of ${preview.triangleCount.toLocaleString()} triangles.`;
}

async function runConversion() {
  if (busy) return;
  if (!pendingBytes) {
    showError("Choose a .3MF file (or load the sample) before converting.");
    return;
  }
  hideError();
  showWarnings([]);
  setBusy(true, "Unpacking .3MF and resolving components…");
  await nextFrame();
  try {
    const result = await convert3mfToScad(pendingBytes, {
      fileName: pendingFileName,
      precision: Number(el.precision.value),
      style: el.style?.value || "readable",
      includeColors: el.colors.checked,
      dropToBed: el.dropToBed.checked,
      centerXY: el.centerXY.checked,
    });
    currentScad = result.scad;
    currentFileName = pendingFileName.replace(/\.3mf$/i, "");
    el.scad.textContent = result.scad;
    renderStats(result.stats);
    drawPreview(result.preview);
    showWarnings(result.warnings);
    el.downloadBtn.disabled = false;
    el.copyBtn.disabled = false;
    setBusy(false);
  } catch (error) {
    setBusy(false);
    showError(error?.message ? `Conversion failed: ${error.message}` : "Conversion failed: unknown error.");
  }
}

async function handleFile(file) {
  if (!file) return;
  if (!/\.3mf$/i.test(file.name)) {
    showError(`'${file.name}' is not a .3MF file. Please choose a .3MF package.`);
    return;
  }
  try {
    pendingFileName = file.name;
    pendingBytes = new Uint8Array(await file.arrayBuffer());
    await runConversion();
  } catch (error) {
    showError(`Could not read '${file.name}': ${error.message}`);
  }
}

async function loadSample() {
  try {
    pendingBytes = await buildSample3mfBytes();
    pendingFileName = "sample.3mf";
    await runConversion();
  } catch (error) {
    showError(`Could not build the sample .3MF: ${error.message}`);
  }
}

el.convertBtn.addEventListener("click", () => runConversion());
el.sampleBtn.addEventListener("click", () => loadSample());
el.downloadBtn.addEventListener("click", () => {
  if (!currentScad) return;
  const base = currentFileName || "model";
  triggerBlobDownload(
    new Blob([currentScad], { type: "text/x-openscad" }),
    `${base}.scad`,
    { contentType: "3mf_to_scad" }
  );
});
bindCopyButton(el.copyBtn, () => currentScad, {
  copiedLabel: "Copied!",
  contentType: "3mf_to_scad",
});

el.dropzone.addEventListener("click", () => el.fileInput.click());
el.dropzone.addEventListener("keydown", (event) => {
  if (event.key === "Enter" || event.key === " ") {
    event.preventDefault();
    el.fileInput.click();
  }
});
["dragenter", "dragover"].forEach((eventName) => {
  el.dropzone.addEventListener(eventName, (event) => {
    event.preventDefault();
    el.dropzone.classList.add("drag-over");
  });
});
["dragleave", "drop"].forEach((eventName) => {
  el.dropzone.addEventListener(eventName, (event) => {
    event.preventDefault();
    el.dropzone.classList.remove("drag-over");
  });
});
el.dropzone.addEventListener("drop", (event) => {
  const file = event.dataTransfer?.files?.[0];
  handleFile(file);
});
el.fileInput.addEventListener("change", () => {
  const file = el.fileInput.files?.[0];
  el.fileInput.value = "";
  handleFile(file);
});

let resizeFrame = 0;
window.addEventListener("resize", () => {
  if (resizeFrame) cancelAnimationFrame(resizeFrame);
  resizeFrame = requestAnimationFrame(() => {
    if (currentPreview) drawPreview(currentPreview);
  });
});

el.downloadBtn.disabled = true;
el.copyBtn.disabled = true;

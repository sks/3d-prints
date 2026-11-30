/**
 * Dedicated ES Module Web Worker for OpenSCAD WASM (Manifold) Compilation &
 * `.3MF` / `.STL` Reverse-Engineering (`openscad-worker.js`).
 *
 * Runs 100% off the main thread so the UI never freezes, caching the ~11 MB
 * `openscad.wasm` binary and ~1.3 MB `openscad-libs.zip` bundle in IndexedDB.
 */

import { getCachedBinary, setCachedBinary } from "./idb-store.js";
import { unzipArchive } from "./zip-lite.js";
import {
  analyzeMeshWastageAndDfm,
  buildSampleBloated3mfBytes,
  buildSampleOrganicSphereTriangles,
  compressMeshTriangles,
  diagnoseWastageAndSuggestFixes,
  parseStlBytesToTriangles,
  parseUploadedMeshBuffer,
  repairAndCleanMesh,
  synthesizeEditableScad,
  trianglesToBinaryStl,
  trianglesToSingleColor3mf,
} from "./threemf-reverse-engineer.js";

const WASM_PKG_VERSION = "2026.7.26-build.1";
const LIBS_BUNDLE_VERSION = "2026.11.29-v1";
const CDN_BASES = [
  `https://cdn.jsdelivr.net/npm/@kreijstal/openscad-wasm@${WASM_PKG_VERSION}`,
  `https://unpkg.com/@kreijstal/openscad-wasm@${WASM_PKG_VERSION}`,
];

let cachedOpenScadFactory = null;
let cachedWasmBytes = null;
let cachedLibMap = null; // Map<relPath, Uint8Array>
let originalSourceStlBytes = null; // Non-destructive immutable copy of initial uploaded mesh
let activeUploadedStlBytes = null; // Uint8Array written to /work/uploaded_mesh.stl (may be QEM-compressed)

function postStatus(jobId, stage, detail = "") {
  self.postMessage({
    type: "STATUS",
    jobId,
    stage,
    detail,
  });
}

async function fetchWithFallback(urls) {
  let lastErr = null;
  for (const url of urls) {
    try {
      const resp = await fetch(url);
      if (resp.ok) {
        return await resp.arrayBuffer();
      }
      lastErr = new Error(`HTTP ${resp.status} from ${url}`);
    } catch (err) {
      lastErr = err;
    }
  }
  throw lastErr || new Error("Network fetch failed.");
}

async function ensureOpenScadRuntime(jobId, libsZipUrl) {
  if (!cachedOpenScadFactory) {
    postStatus(jobId, "loading_js", "Loading OpenSCAD 2026 Manifold JS glue…");
    let mod = null;
    let lastErr = null;
    for (const base of CDN_BASES) {
      try {
        mod = await import(`${base}/openscad.js`);
        break;
      } catch (err) {
        lastErr = err;
      }
    }
    if (!mod?.default) {
      throw lastErr || new Error("Unable to import @kreijstal/openscad-wasm openscad.js from CDN.");
    }
    cachedOpenScadFactory = mod.default;
  }

  if (!cachedWasmBytes) {
    const fromIdb = await getCachedBinary("openscad_wasm_bin", WASM_PKG_VERSION);
    if (fromIdb) {
      cachedWasmBytes = fromIdb instanceof Uint8Array ? fromIdb : new Uint8Array(fromIdb);
      postStatus(jobId, "wasm_cached", "Loaded OpenSCAD Manifold WASM from IndexedDB cache.");
    } else {
      postStatus(
        jobId,
        "downloading_wasm",
        "Downloading OpenSCAD 2026 Manifold WASM (~11 MB, cached in IndexedDB after first run)…"
      );
      const buf = await fetchWithFallback(CDN_BASES.map((b) => `${b}/openscad.wasm`));
      cachedWasmBytes = new Uint8Array(buf);
      await setCachedBinary("openscad_wasm_bin", WASM_PKG_VERSION, cachedWasmBytes);
    }
  }

  if (!cachedLibMap && libsZipUrl) {
    let zipBytes = await getCachedBinary("openscad_libs_zip", LIBS_BUNDLE_VERSION);
    if (!zipBytes) {
      postStatus(jobId, "downloading_libs", "Loading BOSL2 + std_domains.scad library bundle…");
      try {
        const resp = await fetch(libsZipUrl);
        if (resp.ok) {
          zipBytes = new Uint8Array(await resp.arrayBuffer());
          await setCachedBinary("openscad_libs_zip", LIBS_BUNDLE_VERSION, zipBytes);
        }
      } catch {
        // Proceed without repo libs if offline/missing
      }
    }
    if (zipBytes) {
      cachedLibMap = await unzipArchive(zipBytes);
    } else {
      cachedLibMap = new Map();
    }
  }
}

function mkdirp(FS, dirPath) {
  const parts = dirPath.split("/").filter(Boolean);
  let cur = "";
  for (const part of parts) {
    cur += `/${part}`;
    try {
      FS.mkdir(cur);
    } catch {
      // Directory already exists
    }
  }
}

function writeFsFile(FS, fullPath, content) {
  const slashIdx = fullPath.lastIndexOf("/");
  if (slashIdx > 0) {
    mkdirp(FS, fullPath.slice(0, slashIdx));
  }
  FS.writeFile(fullPath, content);
}

function formatDefineArg(key, val) {
  if (typeof val === "boolean") return `${key}=${val ? "true" : "false"}`;
  if (typeof val === "number" && Number.isFinite(val)) return `${key}=${val}`;
  const s = String(val);
  if (/^-?\d+(\.\d+)?$/.test(s) || s === "true" || s === "false") {
    return `${key}=${s}`;
  }
  return `${key}="${s.replace(/\\/g, "\\\\").replace(/"/g, '\\"')}"`;
}

async function handleCompileScad(msg) {
  const { jobId, scadCode, defines = {}, libsZipUrl, uploadedStlBytes } = msg;
  const t0 = performance.now();

  if (uploadedStlBytes) {
    activeUploadedStlBytes =
      uploadedStlBytes instanceof Uint8Array
        ? uploadedStlBytes
        : new Uint8Array(uploadedStlBytes);
  }

  await ensureOpenScadRuntime(jobId, libsZipUrl);
  postStatus(jobId, "compiling", "Running OpenSCAD Manifold CSG compiler in Web Worker…");

  const stdout = [];
  const stderr = [];

  // Copy wasmBinary header slice view safely so Emscripten never mutates our cached Uint8Array
  const instance = await cachedOpenScadFactory({
    noInitialRun: true,
    wasmBinary: cachedWasmBytes,
    locateFile: (path) => `${CDN_BASES[0]}/${path}`,
    preRun: [
      (mod) => {
        if (mod.ENV) {
          mod.ENV.OPENSCADPATH = "/libraries";
        }
      },
    ],
    print: (txt) => stdout.push(String(txt)),
    printErr: (txt) => stderr.push(String(txt)),
  });

  const { FS } = instance;
  mkdirp(FS, "/libraries");
  mkdirp(FS, "/repo/lib");
  mkdirp(FS, "/repo/models/lab");
  mkdirp(FS, "/work");

  if (cachedLibMap) {
    for (const [relPath, fileBytes] of cachedLibMap.entries()) {
      writeFsFile(FS, `/libraries/${relPath}`, fileBytes);
      writeFsFile(FS, `/repo/lib/${relPath}`, fileBytes);
    }
  }

  if (activeUploadedStlBytes) {
    writeFsFile(FS, "/work/uploaded_mesh.stl", activeUploadedStlBytes);
  }

  writeFsFile(FS, "/repo/models/lab/active.scad", String(scadCode || ""));

  const args = [
    "/repo/models/lab/active.scad",
    "--backend",
    "Manifold",
    "-o",
    "/work/out.stl",
  ];
  for (const [k, v] of Object.entries(defines || {})) {
    if (v !== undefined && v !== null && k) {
      args.push("-D", formatDefineArg(k, v));
    }
  }

  let exitCode = 0;
  try {
    exitCode = instance.callMain(args);
  } catch (err) {
    if (typeof err?.status === "number") {
      exitCode = err.status;
    } else {
      stderr.push(String(err?.message || err));
      exitCode = 1;
    }
  }

  let outStl;
  try {
    outStl = FS.readFile("/work/out.stl");
  } catch {
    outStl = null;
  }

  if (exitCode !== 0 || !outStl || outStl.byteLength <= 84) {
    throw new Error(
      `OpenSCAD compile failed (exit ${exitCode}):\n${stderr.slice(-18).join("\n") || "Empty mesh output."}`
    );
  }

  const tris = parseStlBytesToTriangles(outStl);
  const analysis = analyzeMeshWastageAndDfm(tris);
  const suggestions = diagnoseWastageAndSuggestFixes(analysis, scadCode);
  const elapsedMs = Math.round(performance.now() - t0);

  // Copy into a standalone ArrayBuffer for zero-copy Transferable transfer back to UI
  const transferableStl = outStl.slice().buffer;

  self.postMessage(
    {
      type: "COMPILE_RESULT",
      jobId,
      stlBuffer: transferableStl,
      analysis,
      suggestions,
      elapsedMs,
      logs: [...stdout, ...stderr].slice(-40),
    },
    [transferableStl]
  );
}

async function handleAnalyzeUpload(msg) {
  const {
    jobId,
    fileBuffer,
    fileName,
    scadMode = "mesh_surgery",
    useSampleBloated = false,
    useSampleOrganicSphere = false,
  } = msg;
  const t0 = performance.now();
  postStatus(
    jobId,
    "parsing_3mf",
    `Unpacking & reverse-engineering '${
      useSampleOrganicSphere
        ? "high_poly_organic_dome.stl"
        : fileName || "sample_bloated.3mf"
    }'…`
  );

  let rawBuf = fileBuffer;
  let effectiveName = fileName;
  if (useSampleOrganicSphere) {
    const sphereTris = buildSampleOrganicSphereTriangles({
      radiusMm: 32,
      latSegments: 36,
      lonSegments: 64,
      includeFloatingSpeck: true,
    });
    rawBuf = trianglesToBinaryStl(sphereTris, "High_Poly_Organic_Sculpt").buffer;
    effectiveName = "high_poly_organic_dome.stl";
  } else if (useSampleBloated) {
    rawBuf = await buildSampleBloated3mfBytes();
    effectiveName = "heavy_solid_desk_pedestal.3mf";
  }

  const parsed = await parseUploadedMeshBuffer(rawBuf, effectiveName);
  originalSourceStlBytes = parsed.stlBytes.slice();
  activeUploadedStlBytes = parsed.stlBytes;

  const analysis = analyzeMeshWastageAndDfm(parsed.triangles, parsed);
  const scadCode = synthesizeEditableScad(analysis, {
    mode: scadMode,
    fileName: effectiveName,
  });
  const suggestions = diagnoseWastageAndSuggestFixes(analysis, scadCode);
  const elapsedMs = Math.round(performance.now() - t0);

  const transferableStl = parsed.stlBytes.slice().buffer;
  self.postMessage(
    {
      type: "ANALYZE_RESULT",
      jobId,
      fileName: effectiveName,
      format: parsed.format,
      sourceByteLength: parsed.sourceByteLength || parsed.stlBytes.byteLength,
      unitDetection: parsed.unitDetection,
      objectNames: parsed.objectNames,
      uniqueColorHexes: parsed.uniqueColorHexes || [],
      stlBuffer: transferableStl,
      analysis,
      scadCode,
      suggestions,
      elapsedMs,
    },
    [transferableStl]
  );
}

async function handleCompressAndRepairMesh(msg) {
  const {
    jobId,
    sourceStlBuffer = null,
    fileName = "model.stl",
    scadMode = "mesh_surgery",
    currentScadCode = "",
    compressionOptions = {},
    hygieneOptions = {},
  } = msg;
  const t0 = performance.now();
  postStatus(jobId, "compressing_mesh", "Running QEM Mesh Simplifier & Hygiene Repair in Web Worker…");

  const baseBytes = sourceStlBuffer
    ? new Uint8Array(sourceStlBuffer)
    : originalSourceStlBytes || activeUploadedStlBytes;
  if (!baseBytes || baseBytes.byteLength <= 84) {
    throw new Error("No uploaded source mesh available in Worker to compress.");
  }

  const rawTris = parseStlBytesToTriangles(baseBytes);

  // Step 1: Mesh Hygiene & Unit Scale Repair (always starting from original source mesh!)
  const { triangles: cleanedTris, report: hygieneReport } = repairAndCleanMesh(rawTris, {
    unitScale: hygieneOptions.unitScale ?? 1.0,
    removeFloatingSpecks: hygieneOptions.removeFloatingSpecks ?? true,
    minShellVolumeRatio: hygieneOptions.minShellVolumeRatio ?? 0.01,
    fixInvertedNormals: hygieneOptions.fixInvertedNormals ?? true,
    snapToBedZ0: hygieneOptions.snapToBedZ0 ?? false,
  });

  // Step 2: DFM-Aware Quadric Error Metric (QEM) Surface Simplification
  const { triangles: compressedTris, metrics: compressionMetrics } = compressMeshTriangles(
    cleanedTris,
    {
      ...compressionOptions,
      sourceByteLength: baseBytes.byteLength,
    }
  );
  // Keep original input triangle count from before speck/degenerate cleanup in metrics
  compressionMetrics.rawInputTris = hygieneReport.inputTris;

  const outStlBytes = trianglesToBinaryStl(compressedTris, fileName);
  activeUploadedStlBytes = outStlBytes;

  // Measure real DEFLATE-compressed .3MF byte length when triangle count <= 60,000
  if (compressionMetrics.compressedTris <= 60000) {
    const sample3mf = await trianglesToSingleColor3mf(compressedTris, {
      objectName: fileName.replace(/\.(stl|3mf|obj|ply)$/i, ""),
    });
    compressionMetrics.actual3mfBytes = sample3mf.byteLength;
    compressionMetrics.estimated3mfBytes = sample3mf.byteLength;
  }

  const analysis = analyzeMeshWastageAndDfm(compressedTris);
  const unitScaleChanged = Math.abs((hygieneOptions.unitScale ?? 1.0) - 1.0) > 1e-4;
  const scadCode =
    unitScaleChanged || !currentScadCode
      ? synthesizeEditableScad(analysis, { mode: scadMode, fileName })
      : currentScadCode;
  const suggestions = diagnoseWastageAndSuggestFixes(analysis, scadCode);
  const elapsedMs = Math.round(performance.now() - t0);

  const transferableStl = outStlBytes.slice().buffer;
  self.postMessage(
    {
      type: "COMPRESS_MESH_RESULT",
      jobId,
      stlBuffer: transferableStl,
      analysis,
      compressionMetrics,
      hygieneReport,
      scadCode,
      suggestions,
      elapsedMs,
    },
    [transferableStl]
  );
}

async function handleExportClean3mf(msg) {
  const { jobId, stlBuffer, objectName, colorName, colorHex } = msg;
  postStatus(jobId, "packaging_3mf", "Packaging normalized 1-color .3MF archive…");
  const tris = parseStlBytesToTriangles(stlBuffer);
  const threemfBytes = await trianglesToSingleColor3mf(tris, {
    objectName,
    colorName,
    colorHex,
  });
  const transferable3mf = threemfBytes.slice().buffer;
  self.postMessage(
    {
      type: "EXPORT_3MF_RESULT",
      jobId,
      threemfBuffer: transferable3mf,
    },
    [transferable3mf]
  );
}

self.addEventListener("message", async (event) => {
  const msg = event.data || {};
  const { jobId, type } = msg;
  try {
    if (type === "ANALYZE_UPLOAD") {
      await handleAnalyzeUpload(msg);
    } else if (type === "COMPRESS_MESH") {
      await handleCompressAndRepairMesh(msg);
    } else if (type === "COMPILE_SCAD") {
      await handleCompileScad(msg);
    } else if (type === "EXPORT_CLEAN_3MF") {
      await handleExportClean3mf(msg);
    }
  } catch (err) {
    self.postMessage({
      type: "ERROR",
      jobId,
      error: String(err?.message || err || "Worker execution error"),
    });
  }
});

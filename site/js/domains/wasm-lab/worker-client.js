/**
 * Lazy-Loaded Main-Thread Client for `openscad-worker.js` (`worker-client.js`).
 *
 * - Spawns the Web Worker ONLY on first call (zero load on blog/catalog pages!).
 * - Uses Transferable `ArrayBuffer`s where appropriate to avoid main-thread GC stalls.
 * - Coalesces rapid `compileScad` calls so slider dragging never queues stale renders.
 */

export function createOpenScadWorkerClient({
  libsZipUrl = "./assets/openscad-libs.zip",
  onStatus = null,
} = {}) {
  let worker = null;
  let seq = 0;
  const pending = new Map();
  let compileInFlight = false;
  let queuedCompile = null;

  function ensureWorker() {
    if (worker) return worker;
    worker = new Worker(new URL("./openscad-worker.js", import.meta.url), {
      type: "module",
    });
    worker.addEventListener("message", (event) => {
      const data = event.data || {};
      if (data.type === "STATUS") {
        onStatus?.(data);
        return;
      }
      const entry = pending.get(data.jobId);
      if (!entry) return;
      pending.delete(data.jobId);

      if (entry.isCompile) {
        compileInFlight = false;
        flushQueuedCompile();
      }

      if (data.type === "ERROR") {
        entry.reject(new Error(data.error || "Worker error"));
      } else {
        entry.resolve(data);
      }
    });
    worker.addEventListener("error", (err) => {
      for (const [, entry] of pending.entries()) {
        entry.reject(new Error(err?.message || "OpenSCAD Worker crashed"));
      }
      pending.clear();
      compileInFlight = false;
    });
    return worker;
  }

  function sendJob(type, payload, transfer = [], isCompile = false) {
    const w = ensureWorker();
    const jobId = `job_${++seq}`;
    return new Promise((resolve, reject) => {
      pending.set(jobId, { resolve, reject, isCompile });
      w.postMessage({ ...payload, jobId, type }, transfer);
    });
  }

  function flushQueuedCompile() {
    if (compileInFlight || !queuedCompile) return;
    const next = queuedCompile;
    queuedCompile = null;
    compileInFlight = true;
    sendJob("COMPILE_SCAD", next.payload, [], true).then(next.resolve, next.reject);
  }

  return {
    analyzeUpload({
      fileBuffer = null,
      fileName = "upload.3mf",
      scadMode = "mesh_surgery",
      useSampleBloated = false,
      useSampleOrganicSphere = false,
    } = {}) {
      const transfer = [];
      let bufToSend = null;
      if (fileBuffer) {
        bufToSend = fileBuffer instanceof ArrayBuffer ? fileBuffer.slice(0) : fileBuffer.buffer.slice(0);
        transfer.push(bufToSend);
      }
      return sendJob(
        "ANALYZE_UPLOAD",
        { fileBuffer: bufToSend, fileName, scadMode, useSampleBloated, useSampleOrganicSphere },
        transfer
      );
    },

    compressAndRepairMesh({
      sourceStlBuffer = null,
      fileName = "model.stl",
      scadMode = "mesh_surgery",
      currentScadCode = "",
      compressionOptions = {},
      hygieneOptions = {},
    } = {}) {
      const transfer = [];
      let bufToSend = null;
      if (sourceStlBuffer) {
        bufToSend =
          sourceStlBuffer instanceof ArrayBuffer
            ? sourceStlBuffer.slice(0)
            : sourceStlBuffer.buffer.slice(0);
        transfer.push(bufToSend);
      }
      return sendJob(
        "COMPRESS_MESH",
        {
          sourceStlBuffer: bufToSend,
          fileName,
          scadMode,
          currentScadCode,
          compressionOptions,
          hygieneOptions,
        },
        transfer
      );
    },

    compileScad({ scadCode, defines = {}, uploadedStlBytes = null } = {}) {
      const payload = {
        scadCode,
        defines,
        libsZipUrl,
        uploadedStlBytes,
      };
      if (compileInFlight) {
        // Supersede any older queued compile so only the latest slider value runs next
        if (queuedCompile) {
          queuedCompile.resolve({ superseded: true });
        }
        return new Promise((resolve, reject) => {
          queuedCompile = { payload, resolve, reject };
        });
      }
      compileInFlight = true;
      return sendJob("COMPILE_SCAD", payload, [], true);
    },

    exportClean3mf({ stlBuffer, objectName = "Optimized_Part", colorName = "PLA Charcoal", colorHex = "#1E293B" } = {}) {
      const copy = stlBuffer instanceof ArrayBuffer ? stlBuffer.slice(0) : stlBuffer.buffer.slice(0);
      return sendJob(
        "EXPORT_CLEAN_3MF",
        { stlBuffer: copy, objectName, colorName, colorHex },
        [copy]
      );
    },

    terminate() {
      if (worker) {
        worker.terminate();
        worker = null;
      }
      pending.clear();
      compileInFlight = false;
      queuedCompile = null;
    },
  };
}

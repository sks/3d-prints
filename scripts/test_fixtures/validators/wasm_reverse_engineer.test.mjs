import assert from "node:assert/strict";
import fs from "node:fs";
import { unzipArchive, zipArchive } from "../../../site/js/domains/wasm-lab/zip-lite.js";
import {
  getCachedBinary,
  setCachedBinary,
  saveLabSession,
  loadLabSession,
} from "../../../site/js/domains/wasm-lab/idb-store.js";
import {
  createHistoryStack,
  pushSnapshot,
  undoSnapshot,
  redoSnapshot,
  jumpToSnapshot,
  getCurrentSnapshot,
  parseCustomizerParamsFromScad,
} from "../../../site/js/domains/wasm-lab/history-stack.js";
import {
  buildSampleBloated3mfBytes,
  buildSampleOrganicSphereTriangles,
  compressMeshTriangles,
  parseUploadedMeshBuffer,
  repairAndCleanMesh,
  analyzeMeshWastageAndDfm,
  synthesizeEditableScad,
  diagnoseWastageAndSuggestFixes,
  applyWastageSuggestion,
  trianglesToSingleColor3mf,
} from "../../../site/js/domains/wasm-lab/threemf-reverse-engineer.js";
import { runToleranceBenchmarkSweep } from "../../../site/js/domains/guides/wastage-analyzer-interactive.js";

const [libsZipPath, beforeScadPath, afterScadPath] = process.argv.slice(2);

// 1. Verify openscad-libs.zip unpacks cleanly via worker-safe zip-lite.js
const libEntries = await unzipArchive(fs.readFileSync(libsZipPath));
assert.equal(libEntries.has("fdm_std.scad"), true);
assert.equal(libEntries.has("domains/std_domains.scad"), true);
assert.equal(libEntries.has("BOSL2/std.scad"), true);

const rtZip = await zipArchive({ "hello.txt": "world" });
const rtMap = await unzipArchive(rtZip);
assert.equal(new TextDecoder().decode(rtMap.get("hello.txt")), "world");

// 2. Verify IndexedDB fallback persistence
await setCachedBinary("test_bin", "v1", new Uint8Array([1, 2, 3]));
assert.equal((await getCachedBinary("test_bin", "v1")).length, 3);
assert.equal(await getCachedBinary("test_bin", "v2"), null);
await saveLabSession("active", { activeFileName: "demo.3mf" });
assert.equal((await loadLabSession("active")).activeFileName, "demo.3mf");

// 3. Reverse-engineer bloated .3MF, test Undo/Redo, and generate before/after .SCAD
const bloated = await buildSampleBloated3mfBytes();
const parsed = await parseUploadedMeshBuffer(bloated, "bloated_pedestal.3mf");
assert.equal(parsed.hasOpenScadColorBleed, true);
const stats = analyzeMeshWastageAndDfm(parsed.triangles, parsed);
assert.equal(stats.isWatertight, true);
assert.equal(stats.shells, 1);
assert.ok(stats.plaGrams > 180);

const beforeCode = synthesizeEditableScad(stats, { mode: "parametric_shell", fileName: "bloated_pedestal.3mf" });
assert.ok(parseCustomizerParamsFromScad(beforeCode).length >= 6);
const suggestions = diagnoseWastageAndSuggestFixes(stats, beforeCode);
assert.ok(suggestions.some((s) => s.id === "enable_vaulted_core"));
assert.ok(suggestions.some((s) => s.id === "slim_arachne_walls"));
assert.ok(suggestions.some((s) => s.id === "localize_magnet_floor"));

let hist = createHistoryStack({ scadCode: beforeCode, label: "Initial" });
const fixed = applyWastageSuggestion(beforeCode, "all", stats);
hist = pushSnapshot(hist, { scadCode: fixed.scadCode, label: "Auto-Fix All" });
assert.equal(hist.index, 1);
hist = undoSnapshot(hist);
assert.equal(getCurrentSnapshot(hist).scadCode, beforeCode);
hist = redoSnapshot(hist);
assert.equal(getCurrentSnapshot(hist).scadCode, fixed.scadCode);
hist = jumpToSnapshot(hist, 0);
assert.equal(hist.index, 0);

const clean3mf = await trianglesToSingleColor3mf(parsed.triangles, { objectName: "Cleaned" });
const cleanParsed = await parseUploadedMeshBuffer(clean3mf, "cleaned.3mf");
assert.equal(cleanParsed.hasOpenScadColorBleed, false);

// 4. Verify .OBJ and .PLY parsers + Meter/Inch unit auto-detection
const objText = [
  "v 0 0 0",
  "v 0.04 0 0",
  "v 0.04 0.04 0",
  "v 0 0.04 0",
  "v 0.02 0.02 0.05",
  "f 1 3 2",
  "f 1 4 3",
  "f 1 2 5",
  "f 2 3 5",
  "f 3 4 5",
  "f 4 1 5",
].join("\n");
const objParsed = await parseUploadedMeshBuffer(new TextEncoder().encode(objText), "tiny_pyramid.obj");
assert.equal(objParsed.format, "obj");
assert.equal(objParsed.triangles.length, 6 * 9);
assert.equal(objParsed.unitDetection.suspectedUnit, "meter");
assert.equal(objParsed.unitDetection.recommendedScale, 1000);

const plyText = [
  "ply",
  "format ascii 1.0",
  "element vertex 4",
  "property float x",
  "property float y",
  "property float z",
  "element face 4",
  "property list uchar int vertex_indices",
  "end_header",
  "0 0 0",
  "10 0 0",
  "0 10 0",
  "0 0 10",
  "3 0 2 1",
  "3 0 1 3",
  "3 1 2 3",
  "3 2 0 3",
].join("\n");
const plyParsed = await parseUploadedMeshBuffer(new TextEncoder().encode(plyText), "tetra.ply");
assert.equal(plyParsed.format, "ply");
assert.equal(plyParsed.triangles.length, 4 * 9);

// 5. Verify Mesh Hygiene (<1% floating speck removal) & DFM-aware QEM Mesh Compressor
const sphereWithSpeck = buildSampleOrganicSphereTriangles({
  radiusMm: 28,
  latSegments: 24,
  lonSegments: 40,
  includeFloatingSpeck: true,
});
const beforeHygieneStats = analyzeMeshWastageAndDfm(sphereWithSpeck);
assert.equal(beforeHygieneStats.shells, 2);

const { triangles: cleanedSphere, report: hygieneRep } = repairAndCleanMesh(sphereWithSpeck, {
  removeFloatingSpecks: true,
  fixInvertedNormals: true,
});
assert.equal(hygieneRep.floatingSpecksRemoved, 1);
assert.equal(hygieneRep.shellsAfter, 1);

const qemRes = compressMeshTriangles(cleanedSphere, {
  mode: "triangles",
  targetRatio: 0.35,
  tolerancePct: 0.25,
  lockBedFloor: true,
  lockBoundaries: true,
  lockSharpCreases: true,
});
assert.ok(qemRes.metrics.compressedTris < qemRes.metrics.originalTris * 0.65);
assert.ok(qemRes.metrics.reductionPct > 35);
const qemStats = analyzeMeshWastageAndDfm(qemRes.triangles);
assert.equal(qemStats.isWatertight, true);
assert.equal(qemStats.shells, 1);
assert.ok(Math.abs(qemStats.minZ) <= 0.02, `Expected Z=0 bed floor locked, got minZ=${qemStats.minZ}`);

// Verify DEFLATE .3MF is >= 3x smaller in bytes than Binary .STL for the exact same compressed triangles
const qem3mfBytes = await trianglesToSingleColor3mf(qemRes.triangles, { objectName: "Compressed_Sphere" });
assert.ok(
  qem3mfBytes.byteLength * 3.0 < qemRes.metrics.compressedStlBytes,
  `Expected DEFLATE .3MF (${qem3mfBytes.byteLength} B) to be >3x smaller than Binary .STL (${qemRes.metrics.compressedStlBytes} B)`
);

// Verify "By file size" mode: lossless when target MB already fits, and decimates when target MB is smaller
const losslessFit = compressMeshTriangles(cleanedSphere, {
  mode: "file_size",
  targetSizeMb: 5.0,
  targetFormat: "stl",
});
assert.equal(losslessFit.metrics.losslessBinaryFit, true);
assert.equal(losslessFit.metrics.compressedTris, losslessFit.metrics.originalTris);

const tightSizeFit = compressMeshTriangles(cleanedSphere, {
  mode: "file_size",
  targetSizeMb: 0.04, // 40 KB -> max ~798 triangles
  targetFormat: "stl",
});
assert.ok(tightSizeFit.metrics.compressedStlBytes <= 40000);

// Verify 4-tolerance benchmark sweep (0.01% keeps more triangles than 5.0%)
const sweepRows = runToleranceBenchmarkSweep(cleanedSphere, { targetRatio: 0.02 });
assert.equal(sweepRows.length, 4);
assert.ok(sweepRows[0].compressedTris > sweepRows[3].compressedTris);

fs.writeFileSync(beforeScadPath, beforeCode.replace("../../lib/", ""));
fs.writeFileSync(afterScadPath, fixed.scadCode.replace("../../lib/", ""));

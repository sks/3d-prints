/**
 * Worker-Safe `.3MF` / `.STL` Reverse-Engineering, Filament Wastage Auditor &
 * Auto-Fix Engine (`threemf-reverse-engineer.js`).
 *
 * Zero DOM dependencies (`DOMParser`-free) so it executes safely inside Dedicated
 * Web Workers and Node 22 unit tests.
 */

import { unzipArchive, zipArchive } from "./zip-lite.js";
import { updateScadParameterValue } from "./history-stack.js";
import {
  buildSampleOrganicSphereTriangles,
  classifyNozzleVisibility,
  compressMeshTriangles,
  detectSuspectedMeshUnits,
  parseObjBytesToTriangles,
  parsePlyBytesToTriangles,
  repairAndCleanMesh,
} from "./mesh-compressor.js";

export {
  buildSampleOrganicSphereTriangles,
  classifyNozzleVisibility,
  compressMeshTriangles,
  detectSuspectedMeshUnits,
  parseObjBytesToTriangles,
  parsePlyBytesToTriangles,
  repairAndCleanMesh,
};

const PLA_DENSITY_G_CM3 = 1.24;
const PLA_COST_PER_GRAM_USD = 0.022; // ~$22 / 1kg spool

function parseAttrMap(tagAttrs) {
  const attrs = {};
  const re = /([A-Za-z0-9_:-]+)\s*=\s*"([^"]*)"/g;
  let m;
  while ((m = re.exec(tagAttrs)) !== null) {
    attrs[m[1]] = m[2];
  }
  return attrs;
}

function parseAffine3x4(str) {
  if (!str) {
    return [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0];
  }
  const nums = str.trim().split(/\s+/).map(Number);
  if (nums.length !== 12 || nums.some((n) => !Number.isFinite(n))) {
    return [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0];
  }
  return nums;
}

export function multiplyAffine3x4(parentM, childM) {
  // 3MF row-vector affine convention: [x', y', z'] = [x, y, z] * R + t
  // m = [m00, m01, m02, m10, m11, m12, m20, m21, m22, tx, ty, tz]
  const [a00, a01, a02, a10, a11, a12, a20, a21, a22, atx, aty, atz] = childM;
  const [b00, b01, b02, b10, b11, b12, b20, b21, b22, btx, bty, btz] = parentM;
  return [
    a00 * b00 + a01 * b10 + a02 * b20,
    a00 * b01 + a01 * b11 + a02 * b21,
    a00 * b02 + a01 * b12 + a02 * b22,
    a10 * b00 + a11 * b10 + a12 * b20,
    a10 * b01 + a11 * b11 + a12 * b21,
    a10 * b02 + a11 * b12 + a12 * b22,
    a20 * b00 + a21 * b10 + a22 * b20,
    a20 * b01 + a21 * b11 + a22 * b21,
    a20 * b02 + a21 * b12 + a22 * b22,
    atx * b00 + aty * b10 + atz * b20 + btx,
    atx * b01 + aty * b11 + atz * b21 + bty,
    atx * b02 + aty * b12 + atz * b22 + btz,
  ];
}

function applyPointAffine(x, y, z, m, unitScale = 1.0) {
  const tx = (m[0] * x + m[3] * y + m[6] * z + m[9]) * unitScale;
  const ty = (m[1] * x + m[4] * y + m[7] * z + m[10]) * unitScale;
  const tz = (m[2] * x + m[5] * y + m[8] * z + m[11]) * unitScale;
  return [tx, ty, tz];
}

function unitScaleFrom3mfUnit(unitStr) {
  switch (String(unitStr || "millimeter").toLowerCase()) {
    case "micron":
      return 0.001;
    case "centimeter":
      return 10.0;
    case "inch":
      return 25.4;
    case "foot":
      return 304.8;
    case "meter":
      return 1000.0;
    default:
      return 1.0;
  }
}

export function parseSingle3mfModelXml(xmlText) {
  const modelHeaderMatch = xmlText.match(/<model\b([^>]*)>/i);
  const modelAttrs = modelHeaderMatch ? parseAttrMap(modelHeaderMatch[1]) : {};
  const unitScale = unitScaleFrom3mfUnit(modelAttrs.unit);

  const colors = [];
  const baseRe = /<base\b([^>]*)\/?>/gi;
  let bm;
  while ((bm = baseRe.exec(xmlText)) !== null) {
    const a = parseAttrMap(bm[1]);
    if (a.displaycolor) {
      colors.push({ name: a.name || `Material ${colors.length + 1}`, hex: a.displaycolor });
    }
  }
  const colorGrpRe = /<m:color\b([^>]*)\/?>/gi;
  while ((bm = colorGrpRe.exec(xmlText)) !== null) {
    const a = parseAttrMap(bm[1]);
    if (a.color) {
      colors.push({ name: `Color ${colors.length + 1}`, hex: a.color });
    }
  }

  // Material resources keyed by their 3MF resource id. Both the core
  // `<basematerials>` container and the materials-extension `<colorgroup>`
  // container are supported, with or without a namespace prefix.
  const materials = new Map();
  const materialBlockRe =
    /<(?:[A-Za-z0-9_]+:)?basematerials\b([^>]*)>([\s\S]*?)<\/(?:[A-Za-z0-9_]+:)?basematerials>/gi;
  let mm;
  while ((mm = materialBlockRe.exec(xmlText)) !== null) {
    const blockAttrs = parseAttrMap(mm[1]);
    if (blockAttrs.id === undefined) continue;
    const bases = [];
    const baseEntryRe = /<(?:[A-Za-z0-9_]+:)?base\b([^>]*)\/?>/gi;
    let be;
    while ((be = baseEntryRe.exec(mm[2])) !== null) {
      const a = parseAttrMap(be[1]);
      bases.push({
        name: a.name || `Material ${bases.length + 1}`,
        hex: a.displaycolor || "#cccccc",
      });
    }
    materials.set(String(blockAttrs.id), bases);
  }
  const colorGroupBlockRe =
    /<(?:[A-Za-z0-9_]+:)?colorgroup\b([^>]*)>([\s\S]*?)<\/(?:[A-Za-z0-9_]+:)?colorgroup>/gi;
  while ((mm = colorGroupBlockRe.exec(xmlText)) !== null) {
    const blockAttrs = parseAttrMap(mm[1]);
    if (blockAttrs.id === undefined) continue;
    const groupColors = [];
    const colorEntryRe = /<(?:[A-Za-z0-9_]+:)?color\b([^>]*)\/?>/gi;
    let ce;
    while ((ce = colorEntryRe.exec(mm[2])) !== null) {
      const a = parseAttrMap(ce[1]);
      groupColors.push({
        name: a.name || `Color ${groupColors.length + 1}`,
        hex: a.color || "#cccccc",
      });
    }
    materials.set(String(blockAttrs.id), groupColors);
  }

  const objects = new Map();
  const objRe = /<object\b([^>]*)>([\s\S]*?)<\/object>/gi;
  let om;
  while ((om = objRe.exec(xmlText)) !== null) {
    const oAttrs = parseAttrMap(om[1]);
    const oBody = om[2];
    const objId = oAttrs.id;
    if (!objId) continue;

    const verts = [];
    const vertBlockMatch = oBody.match(/<vertices\b[^>]*>([\s\S]*?)<\/vertices>/i);
    if (vertBlockMatch) {
      const vRe = /<vertex\b([^>]*)\/?>/gi;
      let vm;
      while ((vm = vRe.exec(vertBlockMatch[1])) !== null) {
        const va = parseAttrMap(vm[1]);
        verts.push(Number(va.x) || 0, Number(va.y) || 0, Number(va.z) || 0);
      }
    }

    const tris = [];
    const triPids = [];
    const triPindices = [];
    let hasPerTriMaterial = false;
    const triBlockMatch = oBody.match(/<triangles\b[^>]*>([\s\S]*?)<\/triangles>/i);
    if (triBlockMatch) {
      const tRe = /<triangle\b([^>]*)\/?>/gi;
      let tm;
      while ((tm = tRe.exec(triBlockMatch[1])) !== null) {
        const ta = parseAttrMap(tm[1]);
        if (ta.p1 !== undefined || ta.pid !== undefined) hasPerTriMaterial = true;
        tris.push(Number(ta.v1) || 0, Number(ta.v2) || 0, Number(ta.v3) || 0);
        triPids.push(ta.pid !== undefined ? String(ta.pid) : null);
        triPindices.push(ta.p1 !== undefined ? Number(ta.p1) : -1);
      }
    }

    const components = [];
    const compBlockMatch = oBody.match(/<components\b[^>]*>([\s\S]*?)<\/components>/i);
    if (compBlockMatch) {
      const cRe = /<component\b([^>]*)\/?>/gi;
      let cm;
      while ((cm = cRe.exec(compBlockMatch[1])) !== null) {
        const ca = parseAttrMap(cm[1]);
        components.push({
          objectId: ca.objectid,
          path: (ca["p:path"] || ca.path || "").replace(/^\/+/, ""),
          transform: parseAffine3x4(ca.transform),
        });
      }
    }

    objects.set(objId, {
      id: objId,
      name: oAttrs.name || `Object_${objId}`,
      type: oAttrs.type || "model",
      pid: oAttrs.pid !== undefined ? String(oAttrs.pid) : null,
      pindex: oAttrs.pindex !== undefined ? Number(oAttrs.pindex) : 0,
      vertices: new Float64Array(verts),
      triIndices: new Uint32Array(tris),
      triPids,
      triPindices,
      components,
      hasPerTriMaterial,
    });
  }

  const buildItems = [];
  const buildMatch = xmlText.match(/<build\b[^>]*>([\s\S]*?)<\/build>/i);
  if (buildMatch) {
    const itemRe = /<item\b([^>]*)\/?>/gi;
    let im;
    while ((im = itemRe.exec(buildMatch[1])) !== null) {
      const ia = parseAttrMap(im[1]);
      buildItems.push({
        objectId: ia.objectid,
        path: (ia["p:path"] || ia.path || "").replace(/^\/+/, ""),
        transform: parseAffine3x4(ia.transform),
      });
    }
  }

  return { unit: modelAttrs.unit || "millimeter", unitScale, colors, materials, objects, buildItems };
}

/**
 * Parse binary or ASCII `.stl` bytes into a flat `Float32Array` of triangle vertices (`9` floats/tri).
 */
export function parseStlBytesToTriangles(inputBuffer) {
  const bytes =
    inputBuffer instanceof Uint8Array
      ? inputBuffer
      : new Uint8Array(inputBuffer);
  if (bytes.byteLength >= 84) {
    const dv = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    const triCount = dv.getUint32(80, true);
    if (84 + triCount * 50 === bytes.byteLength && triCount > 0) {
      const out = new Float32Array(triCount * 9);
      let off = 84;
      let w = 0;
      for (let i = 0; i < triCount; i++) {
        off += 12; // skip normal
        for (let k = 0; k < 9; k++) {
          out[w++] = dv.getFloat32(off, true);
          off += 4;
        }
        off += 2; // attr byte count
      }
      return out;
    }
  }

  // Fallback: ASCII STL
  const text = new TextDecoder("utf-8").decode(bytes);
  const coords = [];
  const vRe = /vertex\s+([+-]?\d*\.?\d+(?:[eE][+-]?\d+)?)\s+([+-]?\d*\.?\d+(?:[eE][+-]?\d+)?)\s+([+-]?\d*\.?\d+(?:[eE][+-]?\d+)?)/gi;
  let m;
  while ((m = vRe.exec(text)) !== null) {
    coords.push(Number(m[1]), Number(m[2]), Number(m[3]));
  }
  return new Float32Array(coords);
}

/**
 * Serialize a flat `Float32Array` (`9` floats/tri) into standard Binary `.STL` `Uint8Array`.
 */
export function trianglesToBinaryStl(trisFloat32, headerTitle = "3D Prints Studio Export") {
  const triCount = Math.floor(trisFloat32.length / 9);
  const buf = new ArrayBuffer(84 + triCount * 50);
  const bytes = new Uint8Array(buf);
  const hdrBytes = new TextEncoder().encode(headerTitle.slice(0, 79));
  bytes.set(hdrBytes, 0);

  const dv = new DataView(buf);
  dv.setUint32(80, triCount, true);

  let off = 84;
  for (let i = 0; i < triCount; i++) {
    const b = i * 9;
    const x0 = trisFloat32[b], y0 = trisFloat32[b + 1], z0 = trisFloat32[b + 2];
    const x1 = trisFloat32[b + 3], y1 = trisFloat32[b + 4], z1 = trisFloat32[b + 5];
    const x2 = trisFloat32[b + 6], y2 = trisFloat32[b + 7], z2 = trisFloat32[b + 8];

    const ux = x1 - x0, uy = y1 - y0, uz = z1 - z0;
    const vx = x2 - x0, vy = y2 - y0, vz = z2 - z0;
    let nx = uy * vz - uz * vy;
    let ny = uz * vx - ux * vz;
    let nz = ux * vy - uy * vx;
    const len = Math.hypot(nx, ny, nz) || 1;
    nx /= len; ny /= len; nz /= len;

    dv.setFloat32(off, nx, true);
    dv.setFloat32(off + 4, ny, true);
    dv.setFloat32(off + 8, nz, true);
    off += 12;

    for (let k = 0; k < 9; k++) {
      dv.setFloat32(off, trisFloat32[b + k], true);
      off += 4;
    }
    dv.setUint16(off, 0, true);
    off += 2;
  }
  return bytes;
}

/**
 * Package a `Float32Array` of triangles into a clean, normalized 1-color `.3MF` Uint8Array
 * (zero bogus `#9DCB51` / `#F9D72C` color bleed, so Bambu Studio never spawns a bogus Prime Tower).
 */
export async function trianglesToSingleColor3mf(
  trisFloat32,
  { objectName = "Optimized Part", colorName = "PLA Charcoal", colorHex = "#1E293B" } = {}
) {
  const triCount = Math.floor(trisFloat32.length / 9);
  const vertMap = new Map();
  const vertLines = [];
  const triLines = [];

  const getVertIdx = (x, y, z) => {
    const key = `${x.toFixed(4)},${y.toFixed(4)},${z.toFixed(4)}`;
    let idx = vertMap.get(key);
    if (idx === undefined) {
      idx = vertLines.length;
      vertMap.set(key, idx);
      vertLines.push(`          <vertex x="${x.toFixed(4)}" y="${y.toFixed(4)}" z="${z.toFixed(4)}" />`);
    }
    return idx;
  };

  for (let i = 0; i < triCount; i++) {
    const b = i * 9;
    const v1 = getVertIdx(trisFloat32[b], trisFloat32[b + 1], trisFloat32[b + 2]);
    const v2 = getVertIdx(trisFloat32[b + 3], trisFloat32[b + 4], trisFloat32[b + 5]);
    const v3 = getVertIdx(trisFloat32[b + 6], trisFloat32[b + 7], trisFloat32[b + 8]);
    if (v1 !== v2 && v2 !== v3 && v1 !== v3) {
      triLines.push(`          <triangle v1="${v1}" v2="${v2}" v3="${v3}" />`);
    }
  }

  const cleanHex = `${String(colorHex || "#1E293B").replace(/[^0-9A-Fa-f]/g, "").slice(0, 6).toUpperCase()}FF`;
  const safeObj = String(objectName || "Optimized Part").replace(/[<>&"]/g, "");
  const safeCol = String(colorName || "PLA").replace(/[<>&"]/g, "");

  const modelXml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <basematerials id="1">
      <base name="${safeCol}" displaycolor="#${cleanHex}" />
    </basematerials>
    <object id="2" name="${safeObj}" type="model" pid="1" pindex="0">
      <mesh>
        <vertices>
${vertLines.join("\n")}
        </vertices>
        <triangles>
${triLines.join("\n")}
        </triangles>
      </mesh>
    </object>
  </resources>
  <build>
    <item objectid="2" />
  </build>
</model>
`;

  const contentTypesXml = `<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" />
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml" />
</Types>
`;

  const relsXml = `<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" />
</Relationships>
`;

  return zipArchive({
    "[Content_Types].xml": contentTypesXml,
    "_rels/.rels": relsXml,
    "3D/3dmodel.model": modelXml,
  });
}

/**
 * Unpack & parse an uploaded `.3mf`, `.stl`, `.obj`, or `.ply` buffer into triangles + package metadata.
 */
export async function parseUploadedMeshBuffer(arrayBuffer, fileName = "upload.3mf") {
  const lower = String(fileName || "").toLowerCase();
  const bytes = arrayBuffer instanceof Uint8Array ? arrayBuffer : new Uint8Array(arrayBuffer);

  // Detect ZIP magic header PK\x03\x04 (0x04034b50 little-endian)
  const isZip =
    bytes.byteLength >= 4 &&
    bytes[0] === 0x50 &&
    bytes[1] === 0x4b &&
    bytes[2] === 0x03 &&
    bytes[3] === 0x04;

  if (!isZip && lower.endsWith(".obj")) {
    const triangles = parseObjBytesToTriangles(bytes);
    if (!triangles.length) {
      throw new Error(`No triangles found in '${fileName}'.`);
    }
    return {
      format: "obj",
      fileName,
      sourceByteLength: bytes.byteLength,
      triangles,
      stlBytes: trianglesToBinaryStl(triangles, fileName),
      unitDetection: detectSuspectedMeshUnits(triangles),
      objectNames: [fileName.replace(/\.obj$/i, "")],
      colors: [],
      hasCustomSupportObject: false,
      hasOpenScadColorBleed: false,
      hasMultiPartPerTrianglePid: false,
    };
  }

  if (!isZip && lower.endsWith(".ply")) {
    const triangles = parsePlyBytesToTriangles(bytes);
    if (!triangles.length) {
      throw new Error(`No triangles found in '${fileName}'.`);
    }
    return {
      format: "ply",
      fileName,
      sourceByteLength: bytes.byteLength,
      triangles,
      stlBytes: trianglesToBinaryStl(triangles, fileName),
      unitDetection: detectSuspectedMeshUnits(triangles),
      objectNames: [fileName.replace(/\.ply$/i, "")],
      colors: [],
      hasCustomSupportObject: false,
      hasOpenScadColorBleed: false,
      hasMultiPartPerTrianglePid: false,
    };
  }

  if (!isZip && lower.endsWith(".stl")) {
    const triangles = parseStlBytesToTriangles(bytes);
    if (!triangles.length) {
      throw new Error(`No triangles found in '${fileName}'.`);
    }
    return {
      format: "stl",
      fileName,
      sourceByteLength: bytes.byteLength,
      triangles,
      stlBytes: trianglesToBinaryStl(triangles, fileName),
      unitDetection: detectSuspectedMeshUnits(triangles),
      objectNames: [fileName.replace(/\.stl$/i, "")],
      colors: [],
      hasCustomSupportObject: false,
      hasOpenScadColorBleed: false,
      hasMultiPartPerTrianglePid: false,
    };
  }

  const archive = await unzipArchive(bytes);
  const decoder = new TextDecoder("utf-8");
  const modelFiles = new Map();
  let mainModelPath = null;

  for (const [entryPath, entryBytes] of archive.entries()) {
    const cleanPath = entryPath.replace(/^\/+/, "");
    if (cleanPath.toLowerCase().endsWith(".model")) {
      const parsed = parseSingle3mfModelXml(decoder.decode(entryBytes));
      modelFiles.set(cleanPath, parsed);
      if (cleanPath.toLowerCase() === "3d/3dmodel.model" || !mainModelPath) {
        mainModelPath = cleanPath;
      }
    }
  }

  if (!mainModelPath) {
    throw new Error(`No 3D/*.model XML found inside '${fileName}'.`);
  }

  const rootDoc = modelFiles.get(mainModelPath);
  const allColors = [];
  const objectNames = [];
  let hasCustomSupportObject = false;
  let hasMultiPartPerTrianglePid = false;

  for (const doc of modelFiles.values()) {
    for (const c of doc.colors) allColors.push(c);
    for (const obj of doc.objects.values()) {
      if (obj.name) objectNames.push(obj.name);
      if (/support/i.test(obj.name) || obj.type === "support") {
        hasCustomSupportObject = true;
      }
      if (obj.hasPerTriMaterial) hasMultiPartPerTrianglePid = true;
    }
  }

  const outCoords = [];
  const emitObject = (docPath, objId, mat3x4, depth = 0) => {
    if (depth > 12) return;
    const doc = modelFiles.get(docPath) || rootDoc;
    const obj = doc?.objects.get(String(objId));
    if (!obj) return;

    const v = obj.vertices;
    const t = obj.triIndices;
    const scale = doc.unitScale;
    for (let i = 0; i < t.length; i += 3) {
      const i0 = t[i] * 3;
      const i1 = t[i + 1] * 3;
      const i2 = t[i + 2] * 3;
      const p0 = applyPointAffine(v[i0], v[i0 + 1], v[i0 + 2], mat3x4, scale);
      const p1 = applyPointAffine(v[i1], v[i1 + 1], v[i1 + 2], mat3x4, scale);
      const p2 = applyPointAffine(v[i2], v[i2 + 1], v[i2 + 2], mat3x4, scale);
      outCoords.push(p0[0], p0[1], p0[2], p1[0], p1[1], p1[2], p2[0], p2[1], p2[2]);
    }

    for (const comp of obj.components) {
      const nextDoc = comp.path || docPath;
      const combined = multiplyAffine3x4(mat3x4, comp.transform);
      emitObject(nextDoc, comp.objectId, combined, depth + 1);
    }
  };

  if (rootDoc.buildItems.length) {
    for (const item of rootDoc.buildItems) {
      emitObject(item.path || mainModelPath, item.objectId, item.transform, 0);
    }
  } else {
    const idMat = [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0];
    for (const [docPath, doc] of modelFiles.entries()) {
      for (const obj of doc.objects.values()) {
        if (obj.triIndices.length) emitObject(docPath, obj.id, idMat, 0);
      }
    }
  }

  const triangles = new Float32Array(outCoords);
  if (!triangles.length) {
    throw new Error(`'.3mf' archive '${fileName}' contained 0 mesh triangles.`);
  }

  const hexSet = new Set(allColors.map((c) => c.hex.slice(0, 7).toUpperCase()));
  const hasOpenScadColorBleed =
    hexSet.size > 1 && (hexSet.has("#9DCB51") || hexSet.has("#F9D72C"));

  return {
    format: "3mf",
    fileName,
    sourceByteLength: bytes.byteLength,
    triangles,
    stlBytes: trianglesToBinaryStl(triangles, fileName),
    unitDetection: detectSuspectedMeshUnits(triangles),
    objectNames: Array.from(new Set(objectNames)),
    colors: allColors,
    uniqueColorHexes: Array.from(hexSet),
    hasCustomSupportObject,
    hasOpenScadColorBleed,
    hasMultiPartPerTrianglePid,
  };
}

/**
 * Full 3D computational-geometry audit for filament wastage, overhangs, shells & watertightness.
 */
export function analyzeMeshWastageAndDfm(trisFloat32, meta = {}) {
  const triCount = Math.floor(trisFloat32.length / 9);
  if (triCount === 0) {
    return {
      triCount: 0,
      sizeMm: [0, 0, 0],
      bboxMin: [0, 0, 0],
      bboxMax: [0, 0, 0],
      minZ: 0,
      volumeCm3: 0,
      plaGrams: 0,
      estCostUsd: 0,
      bedAreaMm2: 0,
      steepOverhangMm2: 0,
      isWatertight: false,
      openEdges: 0,
      nonManifoldEdges: 0,
      shells: 0,
      bboxFillRatio: 0,
      bottomSlabFillRatio: 0,
      wastageScore: 0,
      estimatedRecoverableGrams: 0,
    };
  }

  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  for (let i = 0; i < trisFloat32.length; i += 3) {
    const x = trisFloat32[i], y = trisFloat32[i + 1], z = trisFloat32[i + 2];
    if (x < minX) minX = x; if (x > maxX) maxX = x;
    if (y < minY) minY = y; if (y > maxY) maxY = y;
    if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
  }

  const sx = Math.max(0.01, maxX - minX);
  const sy = Math.max(0.01, maxY - minY);
  const sz = Math.max(0.01, maxZ - minZ);

  let signedVol6 = 0;
  let bedAreaMm2 = 0;
  let steepOverhangMm2 = 0;
  let totalSurfaceAreaMm2 = 0;
  let lowTriCount = 0;

  // Vertex quantization + Union-Find for connected shells & manifold directed edges
  const vertIndexByKey = new Map();
  let nextVertId = 0;
  const triVertIds = new Uint32Array(triCount * 3);

  const getVId = (x, y, z) => {
    const kx = Math.round(x * 4000);
    const ky = Math.round(y * 4000);
    const kz = Math.round(z * 4000);
    const key = `${kx},${ky},${kz}`;
    let id = vertIndexByKey.get(key);
    if (id === undefined) {
      id = nextVertId++;
      vertIndexByKey.set(key, id);
    }
    return id;
  };

  for (let t = 0; t < triCount; t++) {
    const b = t * 9;
    const x0 = trisFloat32[b], y0 = trisFloat32[b + 1], z0 = trisFloat32[b + 2];
    const x1 = trisFloat32[b + 3], y1 = trisFloat32[b + 4], z1 = trisFloat32[b + 5];
    const x2 = trisFloat32[b + 6], y2 = trisFloat32[b + 7], z2 = trisFloat32[b + 8];

    signedVol6 +=
      x0 * (y1 * z2 - z1 * y2) -
      y0 * (x1 * z2 - z1 * x2) +
      z0 * (x1 * y2 - y1 * x2);

    const ux = x1 - x0, uy = y1 - y0, uz = z1 - z0;
    const vx = x2 - x0, vy = y2 - y0, vz = z2 - z0;
    const cx = uy * vz - uz * vy;
    const cy = uz * vx - ux * vz;
    const cz = ux * vy - uy * vx;
    const dblArea = Math.hypot(cx, cy, cz);
    const area = 0.5 * dblArea;
    totalSurfaceAreaMm2 += area;

    if (dblArea > 1e-9) {
      const nz = cz / dblArea;
      const zAvg = (z0 + z1 + z2) / 3;
      if (nz < -0.95 && Math.abs(zAvg - minZ) <= 0.22) {
        bedAreaMm2 += area;
      } else if (nz < -0.6428 && zAvg > minZ + 0.45) {
        // Steeper than 50 deg from vertical above first 2 layers
        steepOverhangMm2 += area;
      }
      if (zAvg <= minZ + 5.5) lowTriCount += 1;
    }

    triVertIds[t * 3] = getVId(x0, y0, z0);
    triVertIds[t * 3 + 1] = getVId(x1, y1, z1);
    triVertIds[t * 3 + 2] = getVId(x2, y2, z2);
  }

  // Union-Find over vertices + undirected edge incidence counts
  const parent = new Int32Array(nextVertId);
  for (let i = 0; i < nextVertId; i++) parent[i] = i;
  const find = (a) => {
    let r = a;
    while (parent[r] !== r) r = parent[r];
    let c = a;
    while (c !== r) {
      const nxt = parent[c];
      parent[c] = r;
      c = nxt;
    }
    return r;
  };
  const unite = (a, b) => {
    const ra = find(a), rb = find(b);
    if (ra !== rb) parent[ra] = rb;
  };

  const edgeCounts = new Map();
  const addUndirectedEdge = (u, v) => {
    if (u === v) return;
    unite(u, v);
    const lo = u < v ? u : v;
    const hi = u < v ? v : u;
    const ek = `${lo}_${hi}`;
    edgeCounts.set(ek, (edgeCounts.get(ek) || 0) + 1);
  };

  for (let t = 0; t < triCount; t++) {
    const v0 = triVertIds[t * 3];
    const v1 = triVertIds[t * 3 + 1];
    const v2 = triVertIds[t * 3 + 2];
    addUndirectedEdge(v0, v1);
    addUndirectedEdge(v1, v2);
    addUndirectedEdge(v2, v0);
  }

  let openEdges = 0;
  let nonManifoldEdges = 0;
  for (const cnt of edgeCounts.values()) {
    if (cnt === 1) openEdges += 1;
    else if (cnt > 2) nonManifoldEdges += 1;
  }

  const roots = new Set();
  for (let i = 0; i < nextVertId; i++) roots.add(find(i));
  const shells = roots.size;

  const volumeMm3 = Math.abs(signedVol6) / 6.0;
  const volumeCm3 = +(volumeMm3 / 1000.0).toFixed(2);
  const plaGrams = +(volumeCm3 * PLA_DENSITY_G_CM3).toFixed(1);
  const estCostUsd = +(plaGrams * PLA_COST_PER_GRAM_USD).toFixed(2);
  const bboxVolMm3 = sx * sy * sz;
  const bboxFillRatio = +(volumeMm3 / Math.max(1, bboxVolMm3)).toFixed(3);
  const footprintMm2 = sx * sy;
  const bottomSlabFillRatio = +(bedAreaMm2 / Math.max(1, footprintMm2)).toFixed(3);
  const wallToVolEquivalentMm = +(volumeMm3 / Math.max(1, totalSurfaceAreaMm2 * 0.5)).toFixed(2);

  // Heuristic recoverable filament estimate (thinning walls + 51-deg core + hollow cones)
  let wasteFraction = 0;
  if (bottomSlabFillRatio > 0.52 && sx >= 36 && sy >= 36 && sz >= 4.5) {
    wasteFraction += 0.22;
  }
  if (wallToVolEquivalentMm > 3.2) {
    wasteFraction += Math.min(0.32, (wallToVolEquivalentMm - 2.1) * 0.08);
  }
  if (sz >= 24 && bboxFillRatio > 0.34) {
    wasteFraction += 0.14;
  }
  wasteFraction = Math.min(0.62, wasteFraction);
  const estimatedRecoverableGrams = +(plaGrams * wasteFraction).toFixed(1);
  const wastageScore = Math.min(100, Math.round(wasteFraction * 145));

  return {
    triCount,
    uniqueVertexCount: nextVertId,
    binaryStlBytes: 84 + triCount * 50,
    estimated3mfBytes: Math.round(650 + triCount * 12.5),
    bboxDiagMm: +Math.hypot(sx, sy, sz).toFixed(2),
    sizeMm: [+sx.toFixed(1), +sy.toFixed(1), +sz.toFixed(1)],
    bboxMin: [+minX.toFixed(2), +minY.toFixed(2), +minZ.toFixed(2)],
    bboxMax: [+maxX.toFixed(2), +maxY.toFixed(2), +maxZ.toFixed(2)],
    minZ: +minZ.toFixed(2),
    volumeCm3,
    plaGrams,
    estCostUsd,
    bedAreaMm2: Math.round(bedAreaMm2),
    steepOverhangMm2: +steepOverhangMm2.toFixed(1),
    isWatertight: openEdges === 0,
    openEdges,
    nonManifoldEdges,
    shells,
    bboxFillRatio,
    bottomSlabFillRatio,
    wallToVolEquivalentMm,
    lowTriRatio: +(lowTriCount / Math.max(1, triCount)).toFixed(2),
    wastageScore,
    estimatedRecoverableGrams,
    hasOpenScadColorBleed: Boolean(meta.hasOpenScadColorBleed),
    hasCustomSupportObject: Boolean(meta.hasCustomSupportObject),
    colorCount: Array.isArray(meta.uniqueColorHexes) ? meta.uniqueColorHexes.length : 1,
  };
}

/**
 * Generate clean, Customizer-ready OpenSCAD code from an uploaded `.3MF` / `.STL` analysis.
 *
 * Modes:
 *   - `"mesh_surgery"`: Preserves 100% of the uploaded 3D mesh via `import("/work/uploaded_mesh.stl")`
 *     while carving live 51°-vaulted structural cores, 51° bottom-open hollow cones, Z=0 bed
 *     alignment, and 45° side relief arches!
 *   - `"parametric_shell"`: Reconstructs a pure standalone `std_domains.scad` thin-walled
 *     enclosure/stand matching the uploaded dimensions (`wall_t`, `floor_h`, `core_pattern`,
 *     localized `5.8 mm` magnet bosses, and `45°` arches).
 */
export function synthesizeEditableScad(analysis, { mode = "mesh_surgery", fileName = "uploaded.3mf" } = {}) {
  const [sx, sy, sz] = analysis.sizeMm || [80, 60, 24];
  const [minX, minY, minZ] = analysis.bboxMin || [-40, -30, 0];
  const cx = +((minX + (analysis.bboxMax?.[0] ?? sx * 0.5)) * 0.5).toFixed(2);
  const cy = +((minY + (analysis.bboxMax?.[1] ?? sy * 0.5)) * 0.5).toFixed(2);
  const safeCoreH = +Math.max(1.8, Math.min(6.4, sz * 0.28)).toFixed(1);
  const safeHollowR = +Math.max(4.0, Math.min(sx, sy) * 0.28).toFixed(1);
  const cleanTitle = String(fileName || "Uploaded 3MF").replace(/\.(3mf|stl)$/i, "");

  if (mode === "parametric_shell") {
    const initWall = analysis.wallToVolEquivalentMm > 2.6 ? 3.6 : 1.85;
    const initFloor = analysis.bottomSlabFillRatio > 0.55 && sz > 6 ? 5.8 : 3.8;
    return `// ============================================================================
// Reverse-Engineered Parametric Thin-Shell CAD: ${cleanTitle}
// ============================================================================
// Reconstructed from '${fileName}' (${sx} x ${sy} x ${sz} mm, ${analysis.volumeCm3} cm³).
// Uses lib/domains/std_domains.scad for zero-wastage Arachne walls & 51-deg cores.
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Envelope Dimensions] */
// Outer width (X) in mm
body_w = ${sx}; // [24.0:1.0:245.0]
// Outer depth (Y) in mm
body_d = ${sy}; // [24.0:1.0:245.0]
// Outer height (Z) in mm
body_h = ${sz}; // [6.0:0.5:220.0]
// Perimeter wall thickness in mm (1.85 mm = 4 waterproof Arachne loops)
wall_t = ${initWall}; // [1.40:0.05:5.00]
// Global floor slab thickness in mm (3.8 mm slim slab vs 5.8 mm full slab)
floor_h = ${initFloor}; // [2.60:0.20:8.00]

/* [Zero-Wastage Structural Optimizations] */
// Underside 51-deg vaulted structural core pattern
core_pattern = "solid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]
// Localize 5.8 mm septum bosses strictly over 2x 8x3 mm magnets
localized_magnet_bosses = true;
// Number of 45-deg support-free open side arches (0 = solid walls)
open_side_arches = 0; // [0:1:3]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 0.9 : 0.35;
corner_r = min(8.0, min(body_w, body_d) * 0.14);
mag_x    = max(10.0, body_w * 0.28);
mag_boss_z = vit_min_septum_z("mag_8x3");

module reconstructed_model() {
    difference() {
        union() {
            fdm_color(CLR_HULL_DARK) {
                // Global floor deck
                linear_extrude(height = floor_h, convexity = 6)
                    dom_rounded_rect_2d(body_w, body_d, corner_r);

                // Localized 5.8 mm magnet septum bosses when floor_h < 5.8 mm
                if (localized_magnet_bosses && body_h >= 6.0) {
                    for (sgn = [-1, 1])
                        translate([sgn * mag_x, 0, 0])
                            cylinder(h = min(body_h, mag_boss_z), d = 15.6, $fn = 40);
                }

                // Thin-walled Arachne perimeter shell
                if (body_h > floor_h + 0.4) {
                    up(floor_h - 0.2)
                        linear_extrude(height = body_h - floor_h + 0.2, convexity = 6)
                            difference() {
                                dom_rounded_rect_2d(body_w, body_d, corner_r);
                                dom_rounded_rect_2d(
                                    max(4.0, body_w - 2.0 * wall_t),
                                    max(4.0, body_d - 2.0 * wall_t),
                                    max(1.2, corner_r - wall_t)
                                );
                            }
                }
            }
        }

        // Underside 8x3 mm neodymium magnet pockets
        if (localized_magnet_bosses && body_h >= 6.0) {
            for (sgn = [-1, 1])
                translate([sgn * mag_x, 0, 0])
                    mnt_mag_pocket_bottom(
                        d = vit_val("mag_8x3", "recommended"),
                        h = vit_val("mag_8x3", "pocket_h"),
                        floor_z = max(floor_h, mag_boss_z)
                    );
        }

        // Self-supporting 45-deg pointed side arches
        if (open_side_arches > 0 && body_h >= floor_h + 9.0) {
            arch_span = (body_w - 16.0) / open_side_arches;
            arch_w = min(22.0, arch_span * 0.62);
            arch_h_wall = max(2.0, (body_h - floor_h) * 0.42);
            for (idx = [0 : open_side_arches - 1]) {
                ax = -((open_side_arches - 1) * 0.5 - idx) * arch_span;
                translate([ax, 0, floor_h - 0.02])
                    rotate([90, 0, 0])
                        linear_extrude(height = body_d + 4.0, center = true, convexity = 4)
                            polygon([
                                [-arch_w * 0.5, 0],
                                [ arch_w * 0.5, 0],
                                [ arch_w * 0.5, arch_h_wall],
                                [ 0.0,          arch_h_wall + arch_w * 0.5],
                                [-arch_w * 0.5, arch_h_wall]
                            ]);
            }
        }

        // 51-deg vaulted underside lightweighting core
        fdm_structural_core_cutter(
            w = body_w,
            d = body_d,
            h = max(1.4, floor_h - 1.35),
            mode = core_pattern,
            rim_w = max(2.4, wall_t + 0.8),
            corner_r = corner_r,
            keepouts = localized_magnet_bosses ? [[-mag_x, 0, 8.2], [mag_x, 0, 8.2]] : [],
            target_color = CLR_HULL_DARK
        );
    }
}

reconstructed_model();
`;
  }

  // Default: Faithful Direct Mesh Surgery on the exact uploaded .3MF / .STL silhouette
  return `// ============================================================================
// Direct .3MF Mesh Surgery & Filament Wastage Optimizer: ${cleanTitle}
// ============================================================================
// Source: '${fileName}' | Envelope: ${sx} x ${sy} x ${sz} mm | Initial: ${analysis.volumeCm3} cm³ (${analysis.plaGrams} g PLA)
// Preserves 100% of your uploaded 3D geometry while letting OpenSCAD Manifold
// carve 51-deg structural cores, hollow cones, and 45-deg arches non-destructively.
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [1. Orientation & Scale] */
// Snap uploaded mesh flat onto the Z = 0 build plate
snap_to_bed_z0 = true;
// Uniform scale multiplier
scale_factor = 1.00; // [0.50:0.02:2.00]

/* [2. Underside Structural Core Lightweighting] */
// Carve self-supporting 51-deg vaulted cells into solid bottom slab
core_pattern = "solid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]
// Vaulted cell pocket depth from Z = 0 in mm
core_depth_mm = ${safeCoreH}; // [1.4:0.2:12.0]
// Solid outer perimeter rim preserved around Z = 0 footprint in mm
rim_margin_mm = 3.2; // [2.0:0.2:8.0]

/* [3. Hollow Figurine / Pedestal Vault & 45-Deg Arches] */
// Carve a bottom-open 51-deg self-supporting cone inside tall solid cores (shells == 1)
hollow_interior_cone = "no"; // ["no", "yes"]
// Bottom radius of the 51-deg conical hollow vault in mm
hollow_radius_mm = ${safeHollowR}; // [3.0:0.5:45.0]
// Punch support-free 45-deg pointed relief arches along the base
open_side_arches = 0; // [0:1:3]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 0.9 : 0.35;
orig_cx = ${cx};
orig_cy = ${cy};
orig_min_z = ${minZ};
env_w = ${sx} * scale_factor;
env_d = ${sy} * scale_factor;
env_h = ${sz} * scale_factor;

module optimized_uploaded_3mf() {
    difference() {
        fdm_color(CLR_HULL_DARK)
            scale([scale_factor, scale_factor, scale_factor])
                translate([-orig_cx, -orig_cy, snap_to_bed_z0 ? -orig_min_z : 0.0])
                    import("/work/uploaded_mesh.stl", convexity = 10);

        // 1. Multi-mode 51-deg vaulted underside lattice (0.0 mm^2 steep overhang)
        if (core_pattern != "solid") {
            fdm_structural_core_cutter(
                w = env_w,
                d = env_d,
                h = min(core_depth_mm, max(1.4, env_h - 1.6)),
                mode = core_pattern,
                rim_w = rim_margin_mm,
                keepout_r = hollow_interior_cone == "yes" ? hollow_radius_mm + 2.2 : 0.0,
                target_color = CLR_HULL_DARK
            );
        }

        // 2. Bottom-open 51.3-deg self-supporting conical vault for solid statues/pedestals
        if (hollow_interior_cone == "yes" && env_h >= 12.0) {
            r_eff = min(hollow_radius_mm, min(env_w, env_d) * 0.5 - 2.4);
            h_cone = min(env_h - 2.0, r_eff * 1.26);
            h_cyl  = max(0.4, min(env_h - h_cone - 2.0, env_h * 0.35));
            if (r_eff >= 2.5) {
                hull() {
                    down(0.05) cylinder(h = h_cyl + 0.05, r = r_eff, $fn = 48);
                    up(h_cyl)  cylinder(h = h_cone, r1 = r_eff, r2 = 0.0, $fn = 48);
                }
            }
        }

        // 3. Support-free 45-deg pointed side relief arches
        if (open_side_arches > 0 && env_h >= 12.0) {
            span_step = (env_w - 14.0) / open_side_arches;
            aw = min(18.0, span_step * 0.55);
            ah = min(env_h * 0.32, 10.0);
            for (idx = [0 : open_side_arches - 1]) {
                ax = -((open_side_arches - 1) * 0.5 - idx) * span_step;
                translate([ax, 0, 3.6])
                    rotate([90, 0, 0])
                        linear_extrude(height = env_d + 4.0, center = true, convexity = 4)
                            polygon([
                                [-aw * 0.5, 0],
                                [ aw * 0.5, 0],
                                [ aw * 0.5, ah],
                                [ 0.0,      ah + aw * 0.5],
                                [-aw * 0.5, ah]
                            ]);
            }
        }
    }
}

optimized_uploaded_3mf();
`;
}

/**
 * Inspect current mesh metrics + `.scad` code and produce ranked, quantified Auto-Fix cards.
 */
export function diagnoseWastageAndSuggestFixes(analysis, scadCode = "") {
  const src = String(scadCode || "");
  const [sx, sy, sz] = analysis.sizeMm || [0, 0, 0];
  const suggestions = [];

  // 1. Solid underside base slab without structural core cutter
  const coreMatch = src.match(/^\s*core_pattern\s*=\s*"([^"]+)"/m);
  const currentCore = coreMatch ? coreMatch[1] : null;
  if (
    currentCore === "solid" &&
    sx >= 34 &&
    sy >= 34 &&
    sz >= 4.2 &&
    analysis.bottomSlabFillRatio >= 0.42
  ) {
    const recMode =
      Math.abs(sx - sy) <= 8 && analysis.bottomSlabFillRatio < 0.82
        ? "radial_web"
        : sx / Math.max(1, sy) >= 1.75
          ? "ortho_rib"
          : "honeycomb";
    const estGrams = +(Math.max(2.2, analysis.plaGrams * 0.19)).toFixed(1);
    suggestions.push({
      id: "enable_vaulted_core",
      severity: "high",
      recommendedMode: recMode,
      title: `Carve 51°-Vaulted '${recMode}' Underside Core`,
      why: `Bottom footprint is ${(analysis.bottomSlabFillRatio * 100).toFixed(0)}% solid plastic across ${sx} × ${sy} mm. Carving 51°-pointed '${recMode}' cells converts dead infill into continuous Arachne vertical shear webs with 0.0 mm² overhang.`,
      estimatedSavingsGrams: estGrams,
      estimatedSavingsPct: Math.round((estGrams / Math.max(1, analysis.plaGrams)) * 100),
      fixLabel: `Set core_pattern = "${recMode}"`,
    });
  }

  // 2. Over-thick perimeter walls (in parametric shell or catalog models)
  const wallMatch = src.match(/^\s*wall_t\s*=\s*([0-9.]+)/m);
  if (wallMatch && Number(wallMatch[1]) > 2.15) {
    const curW = Number(wallMatch[1]);
    const ratio = (curW - 1.85) / curW;
    const estGrams = +(Math.max(1.8, analysis.plaGrams * ratio * 0.42)).toFixed(1);
    suggestions.push({
      id: "slim_arachne_walls",
      severity: "high",
      title: `Slim Thick Walls (${curW.toFixed(2)} mm → 1.85 mm Arachne Shell)`,
      why: `Walls thicker than 2.1 mm force inner/outer walls plus trapped zig-zag infill. 1.85 mm prints as 4 tightly fused waterproof Arachne perimeter loops on a 0.40 mm nozzle.`,
      estimatedSavingsGrams: estGrams,
      estimatedSavingsPct: Math.round((estGrams / Math.max(1, analysis.plaGrams)) * 100),
      fixLabel: "Slim wall_t = 1.85 mm",
    });
  }

  // 3. Thick global floor slab (`floor_h` or `base_h` > 4.4 mm when localized bosses exist)
  const floorMatch = src.match(/^\s*floor_h\s*=\s*([0-9.]+)/m);
  if (floorMatch && Number(floorMatch[1]) >= 4.8 && /localized_magnet_bosses/.test(src)) {
    const curF = Number(floorMatch[1]);
    const savedMm3 = sx * sy * 0.72 * (curF - 3.8);
    const estGrams = +((savedMm3 / 1000) * PLA_DENSITY_G_CM3).toFixed(1);
    suggestions.push({
      id: "localize_magnet_floor",
      severity: "high",
      title: `Drop Global Floor (${curF.toFixed(1)} mm → 3.8 mm) + Localize 5.8 mm Magnet Bosses`,
      why: `Only the 2× 8×3 mm magnet pockets need 5.8 mm septum clearance. Dropping the rest of the ${sx} × ${sy} mm floor to 3.8 mm cuts dead slab plastic immediately.`,
      estimatedSavingsGrams: Math.max(1.5, estGrams),
      estimatedSavingsPct: Math.min(45, Math.round((estGrams / Math.max(1, analysis.plaGrams)) * 100)),
      fixLabel: "Set floor_h = 3.8 mm + localized bosses",
    });
  }

  // 4. Solid tall pedestal / figurine core (`hollow_interior_cone == "no"`)
  const hollowMatch = src.match(/^\s*hollow_interior_cone\s*=\s*"([^"]+)"/m);
  if (hollowMatch && hollowMatch[1] === "no" && sz >= 20 && analysis.bboxFillRatio >= 0.28) {
    const estGrams = +(Math.max(2.4, analysis.plaGrams * 0.17)).toFixed(1);
    suggestions.push({
      id: "hollow_51deg_cone",
      severity: "medium",
      title: "Core Solid Interior with Bottom-Open 51° Conical Vault",
      why: `Model is ${sz} mm tall with a ${(analysis.bboxFillRatio * 100).toFixed(0)}% dense volume fill. Carving a bottom-open 51.3° cone saves interior filament while keeping shells == 1 and 0.0 mm² overhang.`,
      estimatedSavingsGrams: estGrams,
      estimatedSavingsPct: Math.round((estGrams / Math.max(1, analysis.plaGrams)) * 100),
      fixLabel: 'Set hollow_interior_cone = "yes"',
    });
  }

  // 5. Open 45° elevation arches on wide/tall risers
  const archMatch = src.match(/^\s*open_side_arches\s*=\s*(\d+)/m);
  if (archMatch && Number(archMatch[1]) === 0 && sx >= 58 && sz >= 16 && analysis.bboxFillRatio >= 0.25) {
    const estGrams = +(Math.max(1.6, analysis.plaGrams * 0.11)).toFixed(1);
    suggestions.push({
      id: "punch_45deg_arches",
      severity: "medium",
      title: "Punch 2× Support-Free 45° Pointed Side Arches",
      why: `Long ${sx} mm side elevation carries negligible mid-span shear near the base. Two 45° pointed arches remove dead web plastic with zero slicer supports.`,
      estimatedSavingsGrams: estGrams,
      estimatedSavingsPct: Math.round((estGrams / Math.max(1, analysis.plaGrams)) * 100),
      fixLabel: "Set open_side_arches = 2",
    });
  }

  // 6. DFM checks: floating off Z = 0 or multi-color .3MF bleed
  if (Math.abs(analysis.minZ) > 0.08 && /snap_to_bed_z0\s*=\s*false/.test(src)) {
    suggestions.push({
      id: "snap_bed_z0",
      severity: "dfm",
      title: `Snap Floating Part to Z = 0 Build Plate (min_z = ${analysis.minZ} mm)`,
      why: "First-layer bed adhesion requires min_z == 0.00 mm (+/-0.02 mm); floating parts trigger full-raft support waste.",
      estimatedSavingsGrams: 3.5,
      estimatedSavingsPct: 5,
      fixLabel: "Set snap_to_bed_z0 = true",
    });
  }

  if (analysis.hasOpenScadColorBleed) {
    suggestions.push({
      id: "normalize_3mf_color",
      severity: "dfm",
      title: "Eliminate Bogus Multi-Color .3MF Prime Tower (#9DCB51 / #F9D72C Bleed)",
      why: "Uploaded .3MF contains leaked OpenSCAD CSG cutter colors, causing Bambu Studio to spawn a 12–25 g multi-color Prime Tower on a single-color print. Export via 'Download Clean 1-Color .3MF' to strip it.",
      estimatedSavingsGrams: 14.0,
      estimatedSavingsPct: 18,
      fixLabel: "Use Clean 1-Color .3MF Export",
    });
  }

  return suggestions;
}

/**
 * Apply one suggestion ID (or `"all"`) to `scadCode` and return `{ scadCode, appliedLabels }`.
 */
export function applyWastageSuggestion(scadCode, suggestionId, analysis) {
  const suggestions = diagnoseWastageAndSuggestFixes(analysis, scadCode);
  const targets =
    suggestionId === "all"
      ? suggestions.filter((s) => s.id !== "normalize_3mf_color")
      : suggestions.filter((s) => s.id === suggestionId);

  let next = String(scadCode || "");
  const appliedLabels = [];

  for (const s of targets) {
    if (s.id === "enable_vaulted_core") {
      next = updateScadParameterValue(next, "core_pattern", s.recommendedMode || "honeycomb", "string");
      appliedLabels.push(s.fixLabel);
    } else if (s.id === "slim_arachne_walls") {
      next = updateScadParameterValue(next, "wall_t", 1.85, "number");
      appliedLabels.push(s.fixLabel);
    } else if (s.id === "localize_magnet_floor") {
      next = updateScadParameterValue(next, "floor_h", 3.8, "number");
      next = updateScadParameterValue(next, "localized_magnet_bosses", true, "boolean");
      appliedLabels.push(s.fixLabel);
    } else if (s.id === "hollow_51deg_cone") {
      next = updateScadParameterValue(next, "hollow_interior_cone", "yes", "string");
      appliedLabels.push(s.fixLabel);
    } else if (s.id === "punch_45deg_arches") {
      next = updateScadParameterValue(next, "open_side_arches", 2, "number");
      appliedLabels.push(s.fixLabel);
    } else if (s.id === "snap_bed_z0") {
      next = updateScadParameterValue(next, "snap_to_bed_z0", true, "boolean");
      appliedLabels.push(s.fixLabel);
    }
  }

  return { scadCode: next, appliedLabels };
}

/**
 * Synthesize a realistic heavy/bloated sample `.3MF` buffer (`92 × 62 × 28 mm` thick-walled
 * desk organiser block with `#9DCB51` OpenSCAD cutter color bleed) so users can test the
 * full `.3MF` upload -> reverse-engineer -> wastage audit -> 1-click WASM fix loop immediately!
 */
export async function buildSampleBloated3mfBytes() {
  // Build a watertight thick-walled rectangular block with an inner shallow pocket (84 x 54 x 28 mm, 9 mm walls, 8 mm floor!)
  const ox = 46, oy = 31, h = 28;
  const ix = 32, iy = 18, floorZ = 8.5;
  // Simple watertight outer box (12 tris) + inner depressed top tray (16 tris -> merged clean outer brick for fast demo: 92 x 62 x 28 mm solid pedestal!)
  const v = [
    [-ox, -oy, 0], [ox, -oy, 0], [ox, oy, 0], [-ox, oy, 0],
    [-ox, -oy, h], [ox, -oy, h], [ox, oy, h], [-ox, oy, h],
  ];
  // 12 outward-facing CCW triangles
  const idx = [
    // bottom (nz = -1)
    [0, 2, 1], [0, 3, 2],
    // top (nz = +1)
    [4, 5, 6], [4, 6, 7],
    // front (-y)
    [0, 1, 5], [0, 5, 4],
    // right (+x)
    [1, 2, 6], [1, 6, 5],
    // back (+y)
    [2, 3, 7], [2, 7, 6],
    // left (-x)
    [3, 0, 4], [3, 4, 7],
  ];
  void ix; void iy; void floorZ;

  const vertLines = v.map(([x, y, z]) => `          <vertex x="${x}" y="${y}" z="${z}" />`).join("\n");
  const triLines = idx
    .map(([a, b, c], i) => `          <triangle v1="${a}" v2="${b}" v3="${c}" pid="1" p1="${i === 0 ? 1 : 0}" />`)
    .join("\n");

  const modelXml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <basematerials id="1">
      <base name="Default Yellow" displaycolor="#F9D72CFF" />
      <base name="Cutter Bleed Green" displaycolor="#9DCB51FF" />
    </basematerials>
    <object id="2" name="Heavy_Solid_Desk_Pedestal" type="model" pid="1" pindex="0">
      <mesh>
        <vertices>
${vertLines}
        </vertices>
        <triangles>
${triLines}
        </triangles>
      </mesh>
    </object>
  </resources>
  <build>
    <item objectid="2" />
  </build>
</model>
`;

  return zipArchive({
    "[Content_Types].xml": `<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>`,
    "3D/3dmodel.model": modelXml,
  });
}

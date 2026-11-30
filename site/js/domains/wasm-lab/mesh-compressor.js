/**
 * Worker-Safe 3D Mesh Compressor (Quadric Error Metrics / QEM), Mesh Hygiene Auto-Repair,
 * and Multi-Format (`.OBJ`, `.PLY`) Importer (`mesh-compressor.js`).
 *
 * Designed after lessons learned from PrintNexus's 3D Model Compressor & STL Repair tools,
 * enhanced for 3D printing:
 *   1. Outcome-driven "By File Size (MB)" + "By Triangles (%)" + "By Physical Nozzle Tolerance (mm & %)"
 *   2. DFM-Aware QEM Edge Collapse: locks Z = Z_min build-plate floor, open boundaries,
 *      and sharp mechanical creases (>= 35 deg) while decimating smooth organic surfaces.
 *   3. Dual Format Byte Accounting: compares unindexed Binary .STL (50 B/tri) against
 *      indexed DEFLATE .3MF (~10-14 B/tri, 3-5x smaller for identical geometry).
 *   4. Automated Mesh Hygiene: Meter/Inch -> mm unit detection, <1% floating debris speck
 *      removal, degenerate/duplicate triangle pruning, and inverted shell normal repair.
 *
 * Zero DOM dependencies so it runs identically in Dedicated Web Workers and Node 22 tests.
 */

const QUANT_SCALE = 10000; // 0.0001 mm vertex welding grid

/**
 * Parse Wavefront `.OBJ` bytes/text into a flat `Float32Array` (`9` floats per triangle).
 * Supports triangle, quad, and N-gon faces (`f v1/vt1/vn1 ...`) plus relative negative indices.
 */
export function parseObjBytesToTriangles(inputBuffer) {
  const text =
    typeof inputBuffer === "string"
      ? inputBuffer
      : new TextDecoder("utf-8").decode(
          inputBuffer instanceof Uint8Array ? inputBuffer : new Uint8Array(inputBuffer)
        );

  const verts = []; // flat [x0, y0, z0, x1, y1, z1, ...]
  const tris = [];
  const lines = text.split(/\r?\n/);

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line || line.charCodeAt(0) === 35 /* '#' */) continue;

    if (line.startsWith("v ") || line.startsWith("v\t")) {
      const parts = line.split(/\s+/);
      if (parts.length >= 4) {
        verts.push(Number(parts[1]) || 0, Number(parts[2]) || 0, Number(parts[3]) || 0);
      }
    } else if (line.startsWith("f ") || line.startsWith("f\t")) {
      const parts = line.split(/\s+/);
      if (parts.length < 4) continue;
      const vCount = verts.length / 3;
      const faceIdx = [];
      for (let k = 1; k < parts.length; k++) {
        const tok = parts[k];
        if (!tok) continue;
        const slash = tok.indexOf("/");
        const rawIdx = Number(slash >= 0 ? tok.slice(0, slash) : tok);
        if (!Number.isFinite(rawIdx) || rawIdx === 0) continue;
        const resolved = rawIdx > 0 ? rawIdx - 1 : vCount + rawIdx;
        if (resolved >= 0 && resolved < vCount) {
          faceIdx.push(resolved);
        }
      }
      for (let k = 1; k + 1 < faceIdx.length; k++) {
        const i0 = faceIdx[0] * 3;
        const i1 = faceIdx[k] * 3;
        const i2 = faceIdx[k + 1] * 3;
        tris.push(
          verts[i0], verts[i0 + 1], verts[i0 + 2],
          verts[i1], verts[i1 + 1], verts[i1 + 2],
          verts[i2], verts[i2 + 1], verts[i2 + 2]
        );
      }
    }
  }

  return new Float32Array(tris);
}

/**
 * Parse ASCII or Binary Little-Endian Stanford `.PLY` bytes into a flat `Float32Array` (`9` floats/tri).
 */
export function parsePlyBytesToTriangles(inputBuffer) {
  const bytes =
    inputBuffer instanceof Uint8Array
      ? inputBuffer
      : new Uint8Array(inputBuffer);

  // Locate end_header\n
  const headerProbe = new TextDecoder("ascii").decode(bytes.subarray(0, Math.min(bytes.byteLength, 8192)));
  const endMatch = /end_header\r?\n/.exec(headerProbe);
  if (!endMatch) {
    throw new Error("Invalid .PLY file: missing 'end_header'.");
  }

  const headerText = headerProbe.slice(0, endMatch.index);
  const bodyOffset = endMatch.index + endMatch[0].length;
  const headerLines = headerText.split(/\r?\n/);

  let format = "ascii";
  let vertexCount = 0;
  let faceCount = 0;
  let currentElement = null;
  const vertexProps = [];

  const TYPE_BYTE_SIZE = {
    char: 1, int8: 1, uchar: 1, uint8: 1,
    short: 2, int16: 2, ushort: 2, uint16: 2,
    int: 4, int32: 4, uint: 4, uint32: 4,
    float: 4, float32: 4,
    double: 8, float64: 8,
  };

  for (const rawLine of headerLines) {
    const line = rawLine.trim();
    if (!line || line.startsWith("comment")) continue;
    const parts = line.split(/\s+/);
    if (parts[0] === "format") {
      format = parts[1] || "ascii";
    } else if (parts[0] === "element") {
      currentElement = parts[1];
      if (currentElement === "vertex") vertexCount = Number(parts[2]) || 0;
      else if (currentElement === "face") faceCount = Number(parts[2]) || 0;
    } else if (parts[0] === "property" && currentElement === "vertex" && parts[1] !== "list") {
      vertexProps.push({ type: parts[1], name: parts[2] });
    }
  }

  if (vertexCount <= 0 || faceCount <= 0) {
    return new Float32Array(0);
  }

  const verts = new Float32Array(vertexCount * 3);
  const tris = [];

  if (format === "ascii") {
    const bodyText = new TextDecoder("utf-8").decode(bytes.subarray(bodyOffset));
    const lines = bodyText.split(/\r?\n/);
    let lineCursor = 0;
    const xIdx = Math.max(0, vertexProps.findIndex((p) => p.name === "x"));
    const yIdx = Math.max(1, vertexProps.findIndex((p) => p.name === "y"));
    const zIdx = Math.max(2, vertexProps.findIndex((p) => p.name === "z"));

    let vRead = 0;
    while (vRead < vertexCount && lineCursor < lines.length) {
      const l = lines[lineCursor++].trim();
      if (!l) continue;
      const p = l.split(/\s+/);
      verts[vRead * 3] = Number(p[xIdx]) || 0;
      verts[vRead * 3 + 1] = Number(p[yIdx]) || 0;
      verts[vRead * 3 + 2] = Number(p[zIdx]) || 0;
      vRead++;
    }

    let fRead = 0;
    while (fRead < faceCount && lineCursor < lines.length) {
      const l = lines[lineCursor++].trim();
      if (!l) continue;
      const p = l.split(/\s+/);
      const n = Number(p[0]) || 0;
      if (n >= 3 && p.length >= n + 1) {
        const i0 = (Number(p[1]) || 0) * 3;
        for (let k = 1; k + 1 < n; k++) {
          const i1 = (Number(p[1 + k]) || 0) * 3;
          const i2 = (Number(p[2 + k]) || 0) * 3;
          tris.push(
            verts[i0], verts[i0 + 1], verts[i0 + 2],
            verts[i1], verts[i1 + 1], verts[i1 + 2],
            verts[i2], verts[i2 + 1], verts[i2 + 2]
          );
        }
      }
      fRead++;
    }
    return new Float32Array(tris);
  }

  if (format === "binary_little_endian") {
    const dv = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    let off = bodyOffset;
    const readScalar = (type) => {
      switch (type) {
        case "char": case "int8": { const v = dv.getInt8(off); off += 1; return v; }
        case "uchar": case "uint8": { const v = dv.getUint8(off); off += 1; return v; }
        case "short": case "int16": { const v = dv.getInt16(off, true); off += 2; return v; }
        case "ushort": case "uint16": { const v = dv.getUint16(off, true); off += 2; return v; }
        case "int": case "int32": { const v = dv.getInt32(off, true); off += 4; return v; }
        case "uint": case "uint32": { const v = dv.getUint32(off, true); off += 4; return v; }
        case "double": case "float64": { const v = dv.getFloat64(off, true); off += 8; return v; }
        default: { const v = dv.getFloat32(off, true); off += 4; return v; }
      }
    };

    for (let v = 0; v < vertexCount; v++) {
      let vx = 0, vy = 0, vz = 0;
      for (let p = 0; p < vertexProps.length; p++) {
        const prop = vertexProps[p];
        const val = readScalar(prop.type);
        if (prop.name === "x") vx = val;
        else if (prop.name === "y") vy = val;
        else if (prop.name === "z") vz = val;
      }
      verts[v * 3] = vx;
      verts[v * 3 + 1] = vy;
      verts[v * 3 + 2] = vz;
    }

    for (let f = 0; f < faceCount && off < bytes.byteLength; f++) {
      const n = dv.getUint8(off);
      off += 1;
      const idx = [];
      for (let k = 0; k < n; k++) {
        idx.push(dv.getInt32(off, true));
        off += 4;
      }
      if (n >= 3) {
        const i0 = idx[0] * 3;
        for (let k = 1; k + 1 < n; k++) {
          const i1 = idx[k] * 3;
          const i2 = idx[k + 1] * 3;
          tris.push(
            verts[i0], verts[i0 + 1], verts[i0 + 2],
            verts[i1], verts[i1 + 1], verts[i1 + 2],
            verts[i2], verts[i2 + 1], verts[i2 + 2]
          );
        }
      }
    }
    return new Float32Array(tris);
  }

  throw new Error(`Unsupported .PLY format '${format}'.`);
}

/**
 * Detect whether a model's bounding-box dimensions suggest meters or inches instead of millimeters.
 */
export function detectSuspectedMeshUnits(trisFloat32) {
  if (!trisFloat32 || trisFloat32.length < 9) {
    return { suspectedUnit: "millimeter", recommendedScale: 1.0, maxSpan: 0, size: [0, 0, 0] };
  }
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  for (let i = 0; i < trisFloat32.length; i += 3) {
    const x = trisFloat32[i], y = trisFloat32[i + 1], z = trisFloat32[i + 2];
    if (x < minX) minX = x; if (x > maxX) maxX = x;
    if (y < minY) minY = y; if (y > maxY) maxY = y;
    if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
  }
  const sx = Math.max(0, maxX - minX);
  const sy = Math.max(0, maxY - minY);
  const sz = Math.max(0, maxZ - minZ);
  const maxSpan = Math.max(sx, sy, sz);

  if (maxSpan > 0 && maxSpan <= 1.2) {
    return {
      suspectedUnit: "meter",
      recommendedScale: 1000.0,
      reason: `Max dimension is ${maxSpan.toFixed(3)} units (< 1.2 mm) — typical of GLB/Blender/AI meshes exported in meters.`,
      maxSpan,
      size: [sx, sy, sz],
    };
  }
  if (maxSpan > 1.2 && maxSpan <= 6.5) {
    return {
      suspectedUnit: "inch",
      recommendedScale: 25.4,
      reason: `Max dimension is ${maxSpan.toFixed(2)} units (≤ 6.5 mm) — often indicates an imperial inch export.`,
      maxSpan,
      size: [sx, sy, sz],
    };
  }
  return {
    suspectedUnit: "millimeter",
    recommendedScale: 1.0,
    reason: "Dimensions match standard millimeter (mm) 3D printing scale.",
    maxSpan,
    size: [sx, sy, sz],
  };
}

/**
 * Build indexed vertex + triangle representation from flat `Float32Array` (`9` floats/tri).
 */
function indexTriangleSoup(trisFloat32, quantScale = QUANT_SCALE) {
  const triCount = Math.floor(trisFloat32.length / 9);
  const vertMap = new Map();
  const coords = [];
  const triIndices = [];
  let degenerateRemoved = 0;
  let duplicatesRemoved = 0;

  const getVertId = (x, y, z) => {
    const kx = Math.round(x * quantScale);
    const ky = Math.round(y * quantScale);
    const kz = Math.round(z * quantScale);
    const key = `${kx},${ky},${kz}`;
    let id = vertMap.get(key);
    if (id === undefined) {
      id = coords.length / 3;
      vertMap.set(key, id);
      coords.push(x, y, z);
    }
    return id;
  };

  const seenTriKeys = new Set();

  for (let t = 0; t < triCount; t++) {
    const b = t * 9;
    const v0 = getVertId(trisFloat32[b], trisFloat32[b + 1], trisFloat32[b + 2]);
    const v1 = getVertId(trisFloat32[b + 3], trisFloat32[b + 4], trisFloat32[b + 5]);
    const v2 = getVertId(trisFloat32[b + 6], trisFloat32[b + 7], trisFloat32[b + 8]);

    if (v0 === v1 || v1 === v2 || v2 === v0) {
      degenerateRemoved++;
      continue;
    }

    // Check geometric area > 0 (collinear vertices)
    const x0 = coords[v0 * 3], y0 = coords[v0 * 3 + 1], z0 = coords[v0 * 3 + 2];
    const x1 = coords[v1 * 3], y1 = coords[v1 * 3 + 1], z1 = coords[v1 * 3 + 2];
    const x2 = coords[v2 * 3], y2 = coords[v2 * 3 + 1], z2 = coords[v2 * 3 + 2];
    const ux = x1 - x0, uy = y1 - y0, uz = z1 - z0;
    const vx = x2 - x0, vy = y2 - y0, vz = z2 - z0;
    const cx = uy * vz - uz * vy;
    const cy = uz * vx - ux * vz;
    const cz = ux * vy - uy * vx;
    if (cx * cx + cy * cy + cz * cz <= 1e-14) {
      degenerateRemoved++;
      continue;
    }

    // Deduplicate identical triangles (ignoring winding or same winding)
    const a = Math.min(v0, v1, v2);
    const c = Math.max(v0, v1, v2);
    const m = v0 + v1 + v2 - a - c;
    const tKey = `${a}_${m}_${c}`;
    if (seenTriKeys.has(tKey)) {
      duplicatesRemoved++;
      continue;
    }
    seenTriKeys.add(tKey);

    triIndices.push(v0, v1, v2);
  }

  return {
    vertices: new Float64Array(coords),
    triangles: new Int32Array(triIndices),
    degenerateRemoved,
    duplicatesRemoved,
  };
}

/**
 * Perform automated mesh hygiene & STL repair inspired by PrintNexus `/tools/stl-repair`:
 *   1. Optional unit scaling (`unitScale`, e.g., `1000` for m -> mm, `25.4` for in -> mm)
 *   2. Vertex welding & removal of zero-area degenerate + duplicate faces
 *   3. Consistent winding & inverted (inside-out) shell normal orientation
 *   4. Removal of disconnected floating debris specks (`< minShellVolumeRatio` of primary shell)
 */
export function repairAndCleanMesh(
  trisFloat32,
  {
    unitScale = 1.0,
    removeFloatingSpecks = true,
    minShellVolumeRatio = 0.01,
    fixInvertedNormals = true,
    snapToBedZ0 = false,
  } = {}
) {
  const inputTris = Math.floor((trisFloat32?.length || 0) / 9);
  if (inputTris === 0) {
    return {
      triangles: new Float32Array(0),
      report: {
        inputTris: 0,
        outputTris: 0,
        degenerateRemoved: 0,
        duplicatesRemoved: 0,
        flippedTrisFixed: 0,
        floatingSpecksRemoved: 0,
        floatingSpeckTrisRemoved: 0,
        shellsBefore: 0,
        shellsAfter: 0,
        unitScaleApplied: unitScale,
      },
    };
  }

  let scaledInput = trisFloat32;
  if (Number.isFinite(unitScale) && Math.abs(unitScale - 1.0) > 1e-6) {
    scaledInput = new Float32Array(trisFloat32.length);
    for (let i = 0; i < trisFloat32.length; i++) {
      scaledInput[i] = trisFloat32[i] * unitScale;
    }
  }

  const { vertices, triangles, degenerateRemoved, duplicatesRemoved } = indexTriangleSoup(scaledInput);
  const vCount = vertices.length / 3;
  const tCount = triangles.length / 3;

  if (tCount === 0) {
    return {
      triangles: new Float32Array(0),
      report: {
        inputTris,
        outputTris: 0,
        degenerateRemoved,
        duplicatesRemoved,
        flippedTrisFixed: 0,
        floatingSpecksRemoved: 0,
        floatingSpeckTrisRemoved: 0,
        shellsBefore: 0,
        shellsAfter: 0,
        unitScaleApplied: unitScale,
      },
    };
  }

  // Group triangles into connected shells via Union-Find on vertices
  const parent = new Int32Array(vCount);
  for (let i = 0; i < vCount; i++) parent[i] = i;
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

  for (let t = 0; t < tCount; t++) {
    const v0 = triangles[t * 3];
    const v1 = triangles[t * 3 + 1];
    const v2 = triangles[t * 3 + 2];
    unite(v0, v1);
    unite(v1, v2);
  }

  const shellsMap = new Map(); // rootId -> number[] (triangle indices)
  for (let t = 0; t < tCount; t++) {
    const root = find(triangles[t * 3]);
    let list = shellsMap.get(root);
    if (!list) {
      list = [];
      shellsMap.set(root, list);
    }
    list.push(t);
  }

  const shellsBefore = shellsMap.size;
  let flippedTrisFixed = 0;

  // Compute each shell's volume & surface area, and optionally orient normals consistently
  const shellRecords = [];
  for (const [root, triList] of shellsMap.entries()) {
    if (fixInvertedNormals && triList.length >= 2) {
      // Build undirected edge -> incident triangles within this shell
      const edgeAdj = new Map();
      for (let idx = 0; idx < triList.length; idx++) {
        const t = triList[idx];
        const tv = [triangles[t * 3], triangles[t * 3 + 1], triangles[t * 3 + 2]];
        for (let e = 0; e < 3; e++) {
          const u = tv[e];
          const v = tv[(e + 1) % 3];
          const lo = u < v ? u : v;
          const hi = u < v ? v : u;
          const key = `${lo}_${hi}`;
          let arr = edgeAdj.get(key);
          if (!arr) {
            arr = [];
            edgeAdj.set(key, arr);
          }
          arr.push({ t, dir: u < v ? 1 : -1 });
        }
      }

      // BFS across manifold edges (edges shared by exactly 2 triangles) to unify winding
      const visited = new Set();
      const flippedInBfs = new Set();
      for (const startT of triList) {
        if (visited.has(startT)) continue;
        visited.add(startT);
        const queue = [startT];
        while (queue.length > 0) {
          const curT = queue.pop();
          const isCurFlipped = flippedInBfs.has(curT);
          const tv = [triangles[curT * 3], triangles[curT * 3 + 1], triangles[curT * 3 + 2]];
          for (let e = 0; e < 3; e++) {
            const u = tv[e];
            const v = tv[(e + 1) % 3];
            const lo = u < v ? u : v;
            const hi = u < v ? v : u;
            const neighbors = edgeAdj.get(`${lo}_${hi}`);
            if (!neighbors || neighbors.length !== 2) continue;
            const curDir = (u < v ? 1 : -1) * (isCurFlipped ? -1 : 1);
            for (const nb of neighbors) {
              if (nb.t === curT || visited.has(nb.t)) continue;
              visited.add(nb.t);
              // In a consistently oriented manifold, shared edge directions must be opposite
              if (nb.dir === curDir) {
                flippedInBfs.add(nb.t);
              }
              queue.push(nb.t);
            }
          }
        }
      }

      for (const t of flippedInBfs) {
        const tmp = triangles[t * 3 + 1];
        triangles[t * 3 + 1] = triangles[t * 3 + 2];
        triangles[t * 3 + 2] = tmp;
        flippedTrisFixed++;
      }
    }

    let signedVol6 = 0;
    let area2 = 0;
    for (const t of triList) {
      const i0 = triangles[t * 3] * 3;
      const i1 = triangles[t * 3 + 1] * 3;
      const i2 = triangles[t * 3 + 2] * 3;
      const x0 = vertices[i0], y0 = vertices[i0 + 1], z0 = vertices[i0 + 2];
      const x1 = vertices[i1], y1 = vertices[i1 + 1], z1 = vertices[i1 + 2];
      const x2 = vertices[i2], y2 = vertices[i2 + 1], z2 = vertices[i2 + 2];

      signedVol6 +=
        x0 * (y1 * z2 - z1 * y2) -
        y0 * (x1 * z2 - z1 * x2) +
        z0 * (x1 * y2 - y1 * x2);

      const ux = x1 - x0, uy = y1 - y0, uz = z1 - z0;
      const vx = x2 - x0, vy = y2 - y0, vz = z2 - z0;
      area2 += Math.hypot(uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx);
    }

    // If the entire closed shell is inside-out (negative signed volume), flip its triangles
    if (fixInvertedNormals && signedVol6 < -1e-6) {
      for (const t of triList) {
        const tmp = triangles[t * 3 + 1];
        triangles[t * 3 + 1] = triangles[t * 3 + 2];
        triangles[t * 3 + 2] = tmp;
      }
      if (flippedTrisFixed === 0) {
        flippedTrisFixed += triList.length;
      }
      signedVol6 = -signedVol6;
    }

    shellRecords.push({
      root,
      triList,
      absVol6: Math.abs(signedVol6),
      area2,
    });
  }

  let maxShellVol6 = 0;
  let maxShellArea2 = 0;
  for (const s of shellRecords) {
    if (s.absVol6 > maxShellVol6) maxShellVol6 = s.absVol6;
    if (s.area2 > maxShellArea2) maxShellArea2 = s.area2;
  }

  const keptTris = [];
  let floatingSpecksRemoved = 0;
  let floatingSpeckTrisRemoved = 0;
  let shellsAfter = 0;

  for (const s of shellRecords) {
    const volRatio = maxShellVol6 > 0 ? s.absVol6 / maxShellVol6 : 1;
    const areaRatio = maxShellArea2 > 0 ? s.area2 / maxShellArea2 : 1;
    const isTinySpeck =
      removeFloatingSpecks &&
      shellRecords.length > 1 &&
      Math.max(volRatio, areaRatio) < minShellVolumeRatio;

    if (isTinySpeck) {
      floatingSpecksRemoved++;
      floatingSpeckTrisRemoved += s.triList.length;
      continue;
    }

    shellsAfter++;
    for (const t of s.triList) {
      keptTris.push(t);
    }
  }

  const out = new Float32Array(keptTris.length * 9);
  let minZ = Infinity;
  let w = 0;
  for (let k = 0; k < keptTris.length; k++) {
    const t = keptTris[k];
    for (let j = 0; j < 3; j++) {
      const vi = triangles[t * 3 + j] * 3;
      const x = vertices[vi];
      const y = vertices[vi + 1];
      const z = vertices[vi + 2];
      if (z < minZ) minZ = z;
      out[w++] = x;
      out[w++] = y;
      out[w++] = z;
    }
  }

  if (snapToBedZ0 && Number.isFinite(minZ) && Math.abs(minZ) > 1e-5) {
    for (let i = 2; i < out.length; i += 3) {
      out[i] -= minZ;
    }
  }

  return {
    triangles: out,
    report: {
      inputTris,
      outputTris: keptTris.length,
      degenerateRemoved,
      duplicatesRemoved,
      flippedTrisFixed,
      floatingSpecksRemoved,
      floatingSpeckTrisRemoved,
      shellsBefore,
      shellsAfter,
      unitScaleApplied: unitScale,
    },
  };
}

/**
 * Add a plane quadric `w * [a, b, c, d]^T [a, b, c, d]` into vertex `v`'s 10-element symmetric matrix.
 */
function addPlaneQuadric(Q, v, a, b, c, d, weight) {
  const off = v * 10;
  Q[off] += weight * a * a;
  Q[off + 1] += weight * a * b;
  Q[off + 2] += weight * a * c;
  Q[off + 3] += weight * a * d;
  Q[off + 4] += weight * b * b;
  Q[off + 5] += weight * b * c;
  Q[off + 6] += weight * b * d;
  Q[off + 7] += weight * c * c;
  Q[off + 8] += weight * c * d;
  Q[off + 9] += weight * d * d;
}

/**
 * Evaluate `[x, y, z, 1] * (Q_u + Q_v) * [x, y, z, 1]^T`.
 */
function evalCombinedQuadric(Q, u, v, x, y, z) {
  const uo = u * 10;
  const vo = v * 10;
  const q00 = Q[uo] + Q[vo];
  const q01 = Q[uo + 1] + Q[vo + 1];
  const q02 = Q[uo + 2] + Q[vo + 2];
  const q03 = Q[uo + 3] + Q[vo + 3];
  const q11 = Q[uo + 4] + Q[vo + 4];
  const q12 = Q[uo + 5] + Q[vo + 5];
  const q13 = Q[uo + 6] + Q[vo + 6];
  const q22 = Q[uo + 7] + Q[vo + 7];
  const q23 = Q[uo + 8] + Q[vo + 8];
  const q33 = Q[uo + 9] + Q[vo + 9];

  const val =
    q00 * x * x +
    2 * q01 * x * y +
    2 * q02 * x * z +
    2 * q03 * x +
    q11 * y * y +
    2 * q12 * y * z +
    2 * q13 * y +
    q22 * z * z +
    2 * q23 * z +
    q33;
  return Math.max(0, val);
}

/**
 * Classify how visible a given geometric surface deviation (`mm`) is on a standard 0.40 mm FDM nozzle.
 */
export function classifyNozzleVisibility(deviationMm, nozzleMm = 0.4) {
  const d = Number(deviationMm) || 0;
  if (d <= 0.0005) {
    return {
      tier: "lossless",
      badge: "Lossless (0.000 mm)",
      summary: "Zero geometric surface change — 100% original vertex accuracy.",
    };
  }
  if (d <= nozzleMm * 0.14) {
    return {
      tier: "invisible",
      badge: `Invisible to ${nozzleMm.toFixed(2)} mm Nozzle`,
      summary: `Deviation (${d.toFixed(3)} mm) is below XY stepper & melt-pool resolution (~${(nozzleMm * 0.14).toFixed(2)} mm). Printed part is indistinguishable from original.`,
    };
  }
  if (d <= nozzleMm * 0.35) {
    return {
      tier: "micro",
      badge: "Sub-Layer Micro-Smoothing",
      summary: `Deviation (${d.toFixed(3)} mm) is smaller than one ${nozzleMm.toFixed(2)} mm extrusion width; curved surfaces remain smooth after slicing.`,
    };
  }
  return {
    tier: "visible",
    badge: "Low-Poly Faceting Visible",
    summary: `Deviation (${d.toFixed(2)} mm) exceeds ${(nozzleMm * 0.35).toFixed(2)} mm; curved walls will show visible polygon facets.`,
  };
}

/**
 * DFM-Aware Quadric Error Metric (QEM) 3D Mesh Compressor.
 *
 * Supports:
 *   - `mode: "file_size"` (target `targetSizeMb` in MB, where `1 MB = 1,000,000 bytes`)
 *   - `mode: "triangles"` (target `targetRatio` 0.01..1.0 or `targetTriangles`, bounded by `toleranceMm` or `tolerancePct`)
 *   - `lockBoundaries`: preserves open mesh boundaries
 *   - `lockBedFloor`: preserves flat Z = Z_min first-layer bed adhesion vertices
 *   - `lockSharpCreases`: preserves sharp mechanical edges / screw holes (`>= creaseAngleDeg`)
 */
export function compressMeshTriangles(
  trisFloat32,
  {
    mode = "triangles", // "file_size" | "triangles"
    targetSizeMb = 10,
    targetFormat = "stl", // "stl" | "3mf"
    targetRatio = 0.5, // 0.01 .. 1.0
    targetTriangles = null,
    tolerancePct = 0.1, // 0.01% .. 5.0% of bbox diagonal (PrintNexus default = 0.1%)
    toleranceMm = null, // explicit physical tolerance in mm (overrides tolerancePct when provided)
    lockBoundaries = true,
    lockBedFloor = true,
    lockSharpCreases = true,
    creaseAngleDeg = 35,
    sourceByteLength = null,
  } = {}
) {
  const t0 = performance.now();
  const originalTris = Math.floor((trisFloat32?.length || 0) / 9);
  if (originalTris === 0) {
    return {
      triangles: new Float32Array(0),
      metrics: {
        originalTris: 0,
        compressedTris: 0,
        reductionPct: 0,
        originalStlBytes: 84,
        compressedStlBytes: 84,
        estimated3mfBytes: 420,
        bboxDiagMm: 0,
        effectiveToleranceMm: 0,
        effectiveTolerancePct: 0,
        maxDeviationMm: 0,
        rmsDeviationMm: 0,
        stoppedReason: "empty_mesh",
        elapsedMs: 0,
      },
    };
  }

  // Compute bounding box & diagonal
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  for (let i = 0; i < trisFloat32.length; i += 3) {
    const x = trisFloat32[i], y = trisFloat32[i + 1], z = trisFloat32[i + 2];
    if (x < minX) minX = x; if (x > maxX) maxX = x;
    if (y < minY) minY = y; if (y > maxY) maxY = y;
    if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
  }
  const sx = Math.max(0.001, maxX - minX);
  const sy = Math.max(0.001, maxY - minY);
  const sz = Math.max(0.001, maxZ - minZ);
  const bboxDiagMm = Math.hypot(sx, sy, sz);

  const originalStlBytes = 84 + originalTris * 50;
  const effectiveSourceBytes = sourceByteLength || originalStlBytes;

  // Resolve target triangle count & max surface deviation tolerance in mm
  let desiredTris = originalTris;
  let maxTolMm =
    typeof toleranceMm === "number" && Number.isFinite(toleranceMm) && toleranceMm > 0
      ? toleranceMm
      : Math.max(0.0005, (Math.max(0.005, Number(tolerancePct) || 0.1) / 100) * bboxDiagMm);

  if (mode === "file_size") {
    const targetBytes = Math.max(1024, Math.round((Number(targetSizeMb) || 10) * 1_000_000));
    const bytesPerTri = targetFormat === "3mf" ? 14 : 50;
    const headerBytes = targetFormat === "3mf" ? 650 : 84;
    desiredTris = Math.max(4, Math.floor((targetBytes - headerBytes) / bytesPerTri));

    // Just like PrintNexus: if the model already fits under the target byte budget as Binary STL/3MF,
    // keep 100% of triangles with zero geometric loss!
    if (desiredTris >= originalTris) {
      const elapsedMs = Math.round(performance.now() - t0);
      return {
        triangles: new Float32Array(trisFloat32),
        metrics: {
          originalTris,
          compressedTris: originalTris,
          reductionPct: 0,
          sourceBytes: effectiveSourceBytes,
          originalStlBytes,
          compressedStlBytes: originalStlBytes,
          estimated3mfBytes: Math.round(650 + originalTris * 12.5),
          bboxDiagMm: +bboxDiagMm.toFixed(2),
          effectiveToleranceMm: 0,
          effectiveTolerancePct: 0,
          maxDeviationMm: 0,
          rmsDeviationMm: 0,
          nozzleVisibility: classifyNozzleVisibility(0),
          losslessBinaryFit: true,
          stoppedReason: "lossless_binary_already_fits",
          elapsedMs,
        },
      };
    }
    // In "By file size" mode, allow sufficient geometric tolerance to reach the upload limit
    if (toleranceMm === null) {
      maxTolMm = Math.max(maxTolMm, bboxDiagMm * 0.05);
    }
  } else {
    if (typeof targetTriangles === "number" && Number.isFinite(targetTriangles) && targetTriangles > 0) {
      desiredTris = Math.max(4, Math.min(originalTris, Math.round(targetTriangles)));
    } else {
      const ratio = Math.max(0.01, Math.min(1.0, Number(targetRatio) || 0.5));
      desiredTris = Math.max(4, Math.round(originalTris * ratio));
    }
  }

  // Index vertices and triangles
  const { vertices, triangles } = indexTriangleSoup(trisFloat32);
  const vCount = vertices.length / 3;
  const tCount = triangles.length / 3;

  if (desiredTris >= tCount || tCount <= 4) {
    const elapsedMs = Math.round(performance.now() - t0);
    return {
      triangles: new Float32Array(trisFloat32),
      metrics: {
        originalTris,
        compressedTris: originalTris,
        reductionPct: 0,
        sourceBytes: effectiveSourceBytes,
        originalStlBytes,
        compressedStlBytes: originalStlBytes,
        estimated3mfBytes: Math.round(650 + originalTris * 12.5),
        bboxDiagMm: +bboxDiagMm.toFixed(2),
        effectiveToleranceMm: +maxTolMm.toFixed(4),
        effectiveTolerancePct: +((maxTolMm / bboxDiagMm) * 100).toFixed(4),
        maxDeviationMm: 0,
        rmsDeviationMm: 0,
        nozzleVisibility: classifyNozzleVisibility(0),
        losslessBinaryFit: true,
        stoppedReason: "reached_target_triangles",
        elapsedMs,
      },
    };
  }

  // Build vertex -> incident triangles adjacency, face normals, and quadrics
  const Q = new Float64Array(vCount * 10);
  const vertWeight = new Float64Array(vCount);
  const vertFlags = new Uint8Array(vCount); // bit 1 = boundary, bit 2 = Z=0 bed floor, bit 4 = sharp crease
  const vTris = Array.from({ length: vCount }, () => []);
  const triAlive = new Uint8Array(tCount);
  triAlive.fill(1);

  const faceNormals = new Float64Array(tCount * 3);
  const edgeMap = new Map(); // "lo_hi" -> { u, v, tris: number[] }

  for (let t = 0; t < tCount; t++) {
    const v0 = triangles[t * 3];
    const v1 = triangles[t * 3 + 1];
    const v2 = triangles[t * 3 + 2];
    vTris[v0].push(t);
    vTris[v1].push(t);
    vTris[v2].push(t);

    const x0 = vertices[v0 * 3], y0 = vertices[v0 * 3 + 1], z0 = vertices[v0 * 3 + 2];
    const x1 = vertices[v1 * 3], y1 = vertices[v1 * 3 + 1], z1 = vertices[v1 * 3 + 2];
    const x2 = vertices[v2 * 3], y2 = vertices[v2 * 3 + 1], z2 = vertices[v2 * 3 + 2];

    const ux = x1 - x0, uy = y1 - y0, uz = z1 - z0;
    const vx = x2 - x0, vy = y2 - y0, vz = z2 - z0;
    const cx = uy * vz - uz * vy;
    const cy = uz * vx - ux * vz;
    const cz = ux * vy - uy * vx;
    const dblArea = Math.hypot(cx, cy, cz);
    const area = Math.max(1e-12, 0.5 * dblArea);
    const nx = dblArea > 1e-12 ? cx / dblArea : 0;
    const ny = dblArea > 1e-12 ? cy / dblArea : 0;
    const nz = dblArea > 1e-12 ? cz / dblArea : 1;

    faceNormals[t * 3] = nx;
    faceNormals[t * 3 + 1] = ny;
    faceNormals[t * 3 + 2] = nz;

    const d = -(nx * x0 + ny * y0 + nz * z0);
    addPlaneQuadric(Q, v0, nx, ny, nz, d, area);
    addPlaneQuadric(Q, v1, nx, ny, nz, d, area);
    addPlaneQuadric(Q, v2, nx, ny, nz, d, area);
    vertWeight[v0] += area;
    vertWeight[v1] += area;
    vertWeight[v2] += area;

    // Flag Z = Z_min build-plate floor vertices
    if (lockBedFloor && nz < -0.94) {
      if (Math.abs(z0 - minZ) <= 0.08) vertFlags[v0] |= 2;
      if (Math.abs(z1 - minZ) <= 0.08) vertFlags[v1] |= 2;
      if (Math.abs(z2 - minZ) <= 0.08) vertFlags[v2] |= 2;
    }

    const tv = [v0, v1, v2];
    for (let e = 0; e < 3; e++) {
      const a = tv[e];
      const b = tv[(e + 1) % 3];
      const lo = a < b ? a : b;
      const hi = a < b ? b : a;
      const key = `${lo}_${hi}`;
      let rec = edgeMap.get(key);
      if (!rec) {
        rec = { u: lo, v: hi, tris: [] };
        edgeMap.set(key, rec);
      }
      rec.tris.push(t);
    }
  }

  const creaseCosThreshold = Math.cos((creaseAngleDeg * Math.PI) / 180);

  for (const rec of edgeMap.values()) {
    const { u, v, tris } = rec;
    if (tris.length === 1) {
      // Open boundary edge
      if (lockBoundaries) {
        vertFlags[u] |= 1;
        vertFlags[v] |= 1;
      }
    } else if (tris.length === 2 && lockSharpCreases) {
      const tA = tris[0];
      const tB = tris[1];
      const dot =
        faceNormals[tA * 3] * faceNormals[tB * 3] +
        faceNormals[tA * 3 + 1] * faceNormals[tB * 3 + 1] +
        faceNormals[tA * 3 + 2] * faceNormals[tB * 3 + 2];
      if (dot <= creaseCosThreshold) {
        vertFlags[u] |= 4;
        vertFlags[v] |= 4;
        // Add perpendicular ridge barrier plane along the crease edge
        const ex = vertices[v * 3] - vertices[u * 3];
        const ey = vertices[v * 3 + 1] - vertices[u * 3 + 1];
        const ez = vertices[v * 3 + 2] - vertices[u * 3 + 2];
        const eLen = Math.hypot(ex, ey, ez);
        if (eLen > 1e-9) {
          const bx = ey * faceNormals[tA * 3 + 2] - ez * faceNormals[tA * 3 + 1];
          const by = ez * faceNormals[tA * 3] - ex * faceNormals[tA * 3 + 2];
          const bz = ex * faceNormals[tA * 3 + 1] - ey * faceNormals[tA * 3];
          const bLen = Math.hypot(bx, by, bz) || 1;
          const pnx = bx / bLen, pny = by / bLen, pnz = bz / bLen;
          const pd = -(pnx * vertices[u * 3] + pny * vertices[u * 3 + 1] + pnz * vertices[u * 3 + 2]);
          const penalty = eLen * eLen * 4.0;
          addPlaneQuadric(Q, u, pnx, pny, pnz, pd, penalty);
          addPlaneQuadric(Q, v, pnx, pny, pnz, pd, penalty);
        }
      }
    }
  }

  // Vertex redirection table (union-find for collapsed vertices)
  const vRep = new Int32Array(vCount);
  for (let i = 0; i < vCount; i++) vRep[i] = i;
  const resolveV = (a) => {
    let r = a;
    while (vRep[r] !== r) r = vRep[r];
    let c = a;
    while (c !== r) {
      const nxt = vRep[c];
      vRep[c] = r;
      c = nxt;
    }
    return r;
  };

  // Evaluate optimal placement among {endpoint u, endpoint v, midpoint m} and return [errMm, px, py, pz]
  const evaluateEdgeCollapse = (u, v) => {
    const fu = vertFlags[u];
    const fv = vertFlags[v];
    // Never collapse an open boundary vertex onto an interior vertex if lockBoundaries is enabled
    if (lockBoundaries && ((fu & 1) !== 0 || (fv & 1) !== 0)) {
      return null;
    }

    const ux = vertices[u * 3], uy = vertices[u * 3 + 1], uz = vertices[u * 3 + 2];
    const vx = vertices[v * 3], vy = vertices[v * 3 + 1], vz = vertices[v * 3 + 2];

    const wSum = Math.max(1e-12, vertWeight[u] + vertWeight[v]);
    const errU = Math.sqrt(evalCombinedQuadric(Q, u, v, ux, uy, uz) / wSum);
    const errV = Math.sqrt(evalCombinedQuadric(Q, u, v, vx, vy, vz) / wSum);
    const mx = 0.5 * (ux + vx), my = 0.5 * (uy + vy), mz = 0.5 * (uz + vz);
    const errM = Math.sqrt(evalCombinedQuadric(Q, u, v, mx, my, mz) / wSum);

    let bestErr = errM;
    let px = mx, py = my, pz = mz;

    // If one vertex sits on the Z=0 build plate or a sharp crease and the other doesn't, snap to the locked feature
    if ((fu & 6) !== 0 && (fv & 6) === 0) {
      bestErr = errU;
      px = ux; py = uy; pz = uz;
    } else if ((fv & 6) !== 0 && (fu & 6) === 0) {
      bestErr = errV;
      px = vx; py = vy; pz = vz;
    } else {
      if (errU < bestErr) {
        bestErr = errU;
        px = ux; py = uy; pz = uz;
      }
      if (errV < bestErr) {
        bestErr = errV;
        px = vx; py = vy; pz = vz;
      }
    }

    if (lockBedFloor && ((fu & 2) !== 0 || (fv & 2) !== 0)) {
      pz = minZ;
    }

    // Small penalty for sharp creases so smooth interior faces always collapse first
    const effectiveErr = ((fu & 4) !== 0 && (fv & 4) !== 0) ? bestErr * 1.45 : bestErr;
    return { errMm: effectiveErr, rawErrMm: bestErr, px, py, pz };
  };

  // Topological 2-Manifold Link Condition (Dey-Edelsbrunner-Guha theorem):
  // Collapsing interior edge (u, v) preserves a watertight 2-manifold iff
  // Lk(u) ∩ Lk(v) == Lk(u, v) (exactly the 2 opposite apex vertices of the 2 shared faces).
  const satisfiesManifoldLinkCondition = (u, v) => {
    const neighborsU = new Set();
    const sharedApexes = new Set();
    const seenU = new Set();
    const listU = vTris[u];
    for (let i = 0; i < listU.length; i++) {
      const t = listU[i];
      if (!triAlive[t] || seenU.has(t)) continue;
      seenU.add(t);
      const a = resolveV(triangles[t * 3]);
      const b = resolveV(triangles[t * 3 + 1]);
      const c = resolveV(triangles[t * 3 + 2]);
      if (a === b || b === c || c === a) continue;
      if (a !== u) neighborsU.add(a);
      if (b !== u) neighborsU.add(b);
      if (c !== u) neighborsU.add(c);
      if (a === v || b === v || c === v) {
        const apex = a !== u && a !== v ? a : b !== u && b !== v ? b : c;
        sharedApexes.add(apex);
      }
    }

    if (sharedApexes.size !== 2) return false;

    const neighborsV = new Set();
    const seenV = new Set();
    const listV = vTris[v];
    for (let i = 0; i < listV.length; i++) {
      const t = listV[i];
      if (!triAlive[t] || seenV.has(t)) continue;
      seenV.add(t);
      const a = resolveV(triangles[t * 3]);
      const b = resolveV(triangles[t * 3 + 1]);
      const c = resolveV(triangles[t * 3 + 2]);
      if (a === b || b === c || c === a) continue;
      if (a !== v) neighborsV.add(a);
      if (b !== v) neighborsV.add(b);
      if (c !== v) neighborsV.add(c);
    }

    // Prevent collapsing the last edge of a 4-vertex tetrahedron into a flat degenerate 2-triangle fin
    if (neighborsU.size <= 3 && neighborsV.size <= 3) return false;

    for (const w of neighborsU) {
      if (w === v) continue;
      if (neighborsV.has(w) && !sharedApexes.has(w)) {
        return false;
      }
    }
    return true;
  };

  // Check if moving u and v to (px, py, pz) causes any surviving triangle to flip its normal
  const wouldFlipNormal = (u, v, px, py, pz) => {
    const checkList = (vertId) => {
      const list = vTris[vertId];
      for (let i = 0; i < list.length; i++) {
        const t = list[i];
        if (!triAlive[t]) continue;
        const a = resolveV(triangles[t * 3]);
        const b = resolveV(triangles[t * 3 + 1]);
        const c = resolveV(triangles[t * 3 + 2]);
        if (a === b || b === c || c === a) continue;
        // Skip the 2 triangles that contain both u and v (they will be removed by the collapse)
        if ((a === u || b === u || c === u) && (a === v || b === v || c === v)) continue;

        const ax = a === u || a === v ? px : vertices[a * 3];
        const ay = a === u || a === v ? py : vertices[a * 3 + 1];
        const az = a === u || a === v ? pz : vertices[a * 3 + 2];

        const bx = b === u || b === v ? px : vertices[b * 3];
        const by = b === u || b === v ? py : vertices[b * 3 + 1];
        const bz = b === u || b === v ? pz : vertices[b * 3 + 2];

        const cx = c === u || c === v ? px : vertices[c * 3];
        const cy = c === u || c === v ? py : vertices[c * 3 + 1];
        const cz = c === u || c === v ? pz : vertices[c * 3 + 2];

        const ux = bx - ax, uy = by - ay, uz = bz - az;
        const vx = cx - ax, vy = cy - ay, vz = cz - az;
        const nx = uy * vz - uz * vy;
        const ny = uz * vx - ux * vz;
        const nz = ux * vy - uy * vx;
        const len = Math.hypot(nx, ny, nz);
        if (len <= 1e-10) return true;

        const dot =
          (nx * faceNormals[t * 3] + ny * faceNormals[t * 3 + 1] + nz * faceNormals[t * 3 + 2]) / len;
        if (dot < 0.15) return true;
      }
      return false;
    };
    return checkList(u) || checkList(v);
  };

  let activeTris = tCount;
  let maxDeviationMm = 0;
  let sumSqDeviation = 0;
  let collapseCount = 0;
  let stoppedReason = "reached_target_triangles";

  // Iterative multi-pass QEM edge-collapse loop
  const maxPasses = 12;
  for (let pass = 0; pass < maxPasses && activeTris > desiredTris; pass++) {
    // Collect current unique alive edges
    const candidates = [];
    const seenEdge = new Set();

    for (let t = 0; t < tCount; t++) {
      if (!triAlive[t]) continue;
      const a = resolveV(triangles[t * 3]);
      const b = resolveV(triangles[t * 3 + 1]);
      const c = resolveV(triangles[t * 3 + 2]);
      if (a === b || b === c || c === a) {
        triAlive[t] = 0;
        activeTris--;
        continue;
      }
      triangles[t * 3] = a;
      triangles[t * 3 + 1] = b;
      triangles[t * 3 + 2] = c;

      const pairs = [
        [a, b],
        [b, c],
        [c, a],
      ];
      for (let e = 0; e < 3; e++) {
        const u = pairs[e][0];
        const v = pairs[e][1];
        const lo = u < v ? u : v;
        const hi = u < v ? v : u;
        const ek = lo * vCount + hi;
        if (seenEdge.has(ek)) continue;
        seenEdge.add(ek);
        const ev = evaluateEdgeCollapse(lo, hi);
        if (ev && ev.errMm <= maxTolMm) {
          candidates.push({ u: lo, v: hi, ...ev });
        }
      }
    }

    if (candidates.length === 0) {
      stoppedReason = "detail_tolerance_guard";
      break;
    }

    // Sort candidate edges by ascending quadric error
    candidates.sort((x, y) => x.errMm - y.errMm);

    let collapsedInPass = 0;
    const lockedInPass = new Uint8Array(vCount);

    for (let i = 0; i < candidates.length && activeTris > desiredTris; i++) {
      const cand = candidates[i];
      const u = resolveV(cand.u);
      const v = resolveV(cand.v);
      if (u === v) continue;
      if (lockedInPass[u] || lockedInPass[v]) continue;

      // Re-evaluate if either vertex was updated earlier
      const fresh = evaluateEdgeCollapse(u, v);
      if (!fresh || fresh.errMm > maxTolMm) continue;
      if (!satisfiesManifoldLinkCondition(u, v)) continue;
      if (wouldFlipNormal(u, v, fresh.px, fresh.py, fresh.pz)) continue;

      // Collapse v -> u
      vRep[v] = u;
      vertices[u * 3] = fresh.px;
      vertices[u * 3 + 1] = fresh.py;
      vertices[u * 3 + 2] = fresh.pz;

      const uo = u * 10;
      const vo = v * 10;
      for (let k = 0; k < 10; k++) {
        Q[uo + k] += Q[vo + k];
      }
      vertWeight[u] += vertWeight[v];
      vertFlags[u] |= vertFlags[v];

      // Merge incident triangle list & deactivate collapsed triangles
      const vList = vTris[v];
      for (let k = 0; k < vList.length; k++) {
        const t = vList[k];
        if (!triAlive[t]) continue;
        const a = resolveV(triangles[t * 3]);
        const b = resolveV(triangles[t * 3 + 1]);
        const c = resolveV(triangles[t * 3 + 2]);
        if (a === b || b === c || c === a) {
          triAlive[t] = 0;
          activeTris--;
        } else {
          triangles[t * 3] = a;
          triangles[t * 3 + 1] = b;
          triangles[t * 3 + 2] = c;
          vTris[u].push(t);
        }
      }
      vTris[v] = [];

      // Lock immediate 1-ring neighbors for the remainder of this fast independent-set pass
      const uList = vTris[u];
      for (let k = 0; k < uList.length; k++) {
        const t = uList[k];
        if (!triAlive[t]) continue;
        const a = resolveV(triangles[t * 3]);
        const b = resolveV(triangles[t * 3 + 1]);
        const c = resolveV(triangles[t * 3 + 2]);
        if (a === b || b === c || c === a) {
          triAlive[t] = 0;
          activeTris--;
          continue;
        }
        lockedInPass[a] = 1;
        lockedInPass[b] = 1;
        lockedInPass[c] = 1;
      }

      if (fresh.rawErrMm > maxDeviationMm) maxDeviationMm = fresh.rawErrMm;
      sumSqDeviation += fresh.rawErrMm * fresh.rawErrMm;
      collapseCount++;
      collapsedInPass++;
    }

    if (collapsedInPass === 0) {
      stoppedReason = "detail_tolerance_guard";
      break;
    }
  }

  // Emit surviving non-degenerate triangles
  const outCoords = [];
  for (let t = 0; t < tCount; t++) {
    if (!triAlive[t]) continue;
    const a = resolveV(triangles[t * 3]);
    const b = resolveV(triangles[t * 3 + 1]);
    const c = resolveV(triangles[t * 3 + 2]);
    if (a === b || b === c || c === a) continue;
    outCoords.push(
      vertices[a * 3], vertices[a * 3 + 1], vertices[a * 3 + 2],
      vertices[b * 3], vertices[b * 3 + 1], vertices[b * 3 + 2],
      vertices[c * 3], vertices[c * 3 + 1], vertices[c * 3 + 2]
    );
  }

  const outTris = new Float32Array(outCoords);
  const compressedTris = Math.floor(outTris.length / 9);
  const compressedStlBytes = 84 + compressedTris * 50;
  const estimated3mfBytes = Math.round(650 + compressedTris * 12.5);
  const rmsDeviationMm = collapseCount > 0 ? Math.sqrt(sumSqDeviation / collapseCount) : 0;
  const reductionPct =
    originalTris > 0 ? +(((originalTris - compressedTris) / originalTris) * 100).toFixed(1) : 0;

  if (mode === "file_size" && compressedTris <= desiredTris) {
    stoppedReason = "reached_target_file_size";
  }

  const elapsedMs = Math.round(performance.now() - t0);

  return {
    triangles: outTris,
    metrics: {
      originalTris,
      compressedTris,
      reductionPct,
      sourceBytes: effectiveSourceBytes,
      originalStlBytes,
      compressedStlBytes,
      estimated3mfBytes,
      bboxDiagMm: +bboxDiagMm.toFixed(2),
      effectiveToleranceMm: +maxTolMm.toFixed(4),
      effectiveTolerancePct: +((maxTolMm / bboxDiagMm) * 100).toFixed(4),
      maxDeviationMm: +maxDeviationMm.toFixed(4),
      rmsDeviationMm: +rmsDeviationMm.toFixed(4),
      nozzleVisibility: classifyNozzleVisibility(maxDeviationMm),
      losslessBinaryFit: false,
      stoppedReason,
      elapsedMs,
    },
  };
}

/**
 * Generate a dense triangulated UV-sphere / organic dome mesh (`Float32Array` of triangles)
 * sitting flat on `Z = 0` for testing QEM mesh decimation and interactive tolerance demos.
 */
export function buildSampleOrganicSphereTriangles({
  radiusMm = 30,
  latSegments = 36,
  lonSegments = 64,
  includeFloatingSpeck = false,
} = {}) {
  const tris = [];
  const ringPoint = (latIdx, lonIdx) => {
    const phi = (latIdx / latSegments) * Math.PI;
    const theta = (lonIdx / lonSegments) * 2 * Math.PI;
    const sinPhi = Math.sin(phi);
    const x = radiusMm * sinPhi * Math.cos(theta);
    const y = radiusMm * sinPhi * Math.sin(theta);
    // Flatten bottom slightly at Z=0 so it has a realistic Z=0 bed contact pad
    const rawZ = radiusMm * (1 - Math.cos(phi));
    const z = latIdx <= 2 ? 0 : rawZ;
    return [x, y, z];
  };

  for (let i = 0; i < latSegments; i++) {
    for (let j = 0; j < lonSegments; j++) {
      const jNext = (j + 1) % lonSegments;
      const p00 = ringPoint(i, j);
      const p01 = ringPoint(i, jNext);
      const p10 = ringPoint(i + 1, j);
      const p11 = ringPoint(i + 1, jNext);

      if (i < latSegments - 1) {
        tris.push(...p00, ...p11, ...p10);
      }
      if (i > 0) {
        tris.push(...p00, ...p01, ...p11);
      }
    }
  }

  if (includeFloatingSpeck) {
    // Add a tiny 0.4 mm floating tetrahedron speck at [80, 80, 50] (< 0.01% of main volume)
    const sx = 80, sy = 80, sz = 50, d = 0.4;
    const v0 = [sx, sy, sz];
    const v1 = [sx + d, sy, sz];
    const v2 = [sx, sy + d, sz];
    const v3 = [sx, sy, sz + d];
    tris.push(...v0, ...v2, ...v1);
    tris.push(...v0, ...v1, ...v3);
    tris.push(...v0, ...v3, ...v2);
    tris.push(...v1, ...v2, ...v3);
  }

  return new Float32Array(tris);
}

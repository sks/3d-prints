/**
 * Zero-dependency `.3MF` → OpenSCAD `polyhedron()` source converter
 * (`threemf-to-scad.js`).
 *
 * Reads the OPC/ZIP package, resolves 3MF `<build>` items, nested
 * `<components>`, affine transforms, units, and per-triangle material
 * indices, then emits a standalone `.scad` file made of `polyhedron()`
 * calls. Runs in the browser, Web Workers, and Node 22+ unit tests.
 *
 * Winding note: 3MF orders triangle vertices counter-clockwise when viewed
 * from outside, while OpenSCAD's `polyhedron()` expects clockwise when
 * viewed from outside. Every emitted face is therefore reversed.
 */

import { unzipArchive, zipArchive } from "./zip-lite.js";
import { multiplyAffine3x4, parseSingle3mfModelXml } from "./threemf-reverse-engineer.js";

const IDENTITY_AFFINE = [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0];
const MAX_COMPONENT_DEPTH = 32;

function clampPrecision(precision) {
  const n = Math.round(Number(precision));
  if (!Number.isFinite(n)) return 4;
  return Math.min(8, Math.max(0, n));
}

export function formatScadNumber(value, precision = 4) {
  if (!Number.isFinite(value)) return "0";
  const fixed = Number(value.toFixed(clampPrecision(precision)));
  return String(fixed === 0 ? 0 : fixed);
}

function sanitizeIdentifier(value, fallback = "object") {
  const cleaned = String(value ?? "")
    .replace(/[^A-Za-z0-9_]/g, "_")
    .replace(/^_+/, "");
  return cleaned || fallback;
}

function sanitizeCommentText(value) {
  return String(value ?? "")
    .replace(/\s+/g, " ")
    .replace(/\*\//g, "* /")
    .trim();
}

function escapeXmlText(value) {
  return String(value ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

/**
 * Convert a 3MF `displaycolor` (`#RGB`, `#RRGGBB`, or `#RRGGBBAA`) into an
 * OpenSCAD `color([r, g, b, a])` vector. Returns `null` for invalid input.
 */
export function hexToOpenScadColor(hex) {
  let digits = String(hex ?? "")
    .trim()
    .replace(/^#/, "");
  if (!/^[0-9a-fA-F]{3,8}$/.test(digits)) return null;
  if (digits.length === 3 || digits.length === 4) {
    digits = digits
      .split("")
      .map((ch) => ch + ch)
      .join("");
  }
  if (digits.length !== 6 && digits.length !== 8) return null;
  const r = parseInt(digits.slice(0, 2), 16) / 255;
  const g = parseInt(digits.slice(2, 4), 16) / 255;
  const b = parseInt(digits.slice(4, 6), 16) / 255;
  const a = digits.length === 8 ? parseInt(digits.slice(6, 8), 16) / 255 : 1;
  return [r, g, b, a];
}

function formatColorVector(rgba, precision) {
  return `[${rgba.map((c) => formatScadNumber(c, precision)).join(", ")}]`;
}

/**
 * Convert a 3MF row-vector affine matrix (12 numbers) into the 4x4
 * column-vector matrix OpenSCAD's `multmatrix()` expects.
 */
export function affineToOpenScadMatrix(m) {
  return [
    [m[0], m[3], m[6], m[9]],
    [m[1], m[4], m[7], m[10]],
    [m[2], m[5], m[8], m[11]],
    [0, 0, 0, 1],
  ];
}

function formatMatrix(m, precision) {
  const rows = affineToOpenScadMatrix(m).map(
    (row) => `    [${row.map((v) => formatScadNumber(v, precision)).join(", ")}]`
  );
  return `[\n${rows.join(",\n")}\n  ]`;
}

function applyAffineToPoint(x, y, z, m, scale = 1) {
  return [
    (m[0] * x + m[3] * y + m[6] * z + m[9]) * scale,
    (m[1] * x + m[4] * y + m[7] * z + m[10]) * scale,
    (m[2] * x + m[5] * y + m[8] * z + m[11]) * scale,
  ];
}

function resolveMaterial(doc, obj, triangleIndex) {
  const pid = obj.triPids?.[triangleIndex] ?? obj.pid ?? null;
  if (pid === null || pid === undefined) return null;
  const pindexRaw = obj.triPindices?.[triangleIndex];
  const pindex =
    pindexRaw !== undefined && pindexRaw !== null && pindexRaw >= 0 ? pindexRaw : obj.pindex ?? 0;
  const bases = doc.materials?.get(String(pid));
  if (!bases || bases.length === 0) return null;
  const entry = bases[pindex] || bases[0];
  if (!entry) return null;
  return { name: entry.name, hex: entry.hex };
}

function groupTrianglesByMaterial(doc, obj, includeColors) {
  const triangleCount = Math.floor(obj.triIndices.length / 3);
  const groups = new Map();
  for (let t = 0; t < triangleCount; t += 1) {
    let key = "default";
    let material = null;
    if (includeColors) {
      material = resolveMaterial(doc, obj, t);
      if (material) key = `${material.hex}|${material.name}`;
    }
    if (!groups.has(key)) groups.set(key, { material, faces: [] });
    const base = t * 3;
    // 3MF orders vertices counter-clockwise when viewed from outside, while
    // OpenSCAD's polyhedron expects clockwise-outside, so each face is reversed.
    groups.get(key).faces.push([
      obj.triIndices[base + 2],
      obj.triIndices[base + 1],
      obj.triIndices[base],
    ]);
  }
  return Array.from(groups.values());
}

function objectHasGeometry(obj) {
  return Boolean(obj && (obj.triIndices.length > 0 || obj.components.length > 0));
}

function collectReferencedObjects(docs) {
  const referenced = new Set();
  for (const [docPath, doc] of docs.entries()) {
    for (const obj of doc.objects.values()) {
      for (const comp of obj.components) {
        referenced.add(`${comp.path || docPath}::${comp.objectId}`);
      }
    }
  }
  return referenced;
}

function resolveRootObjects(docs) {
  const referenced = collectReferencedObjects(docs);
  const roots = [];
  for (const [docPath, doc] of docs.entries()) {
    for (const obj of doc.objects.values()) {
      if (!objectHasGeometry(obj)) continue;
      if (!referenced.has(`${docPath}::${obj.id}`)) roots.push({ docPath, objectId: obj.id });
    }
  }
  if (roots.length > 0) return roots;
  for (const [docPath, doc] of docs.entries()) {
    for (const obj of doc.objects.values()) {
      if (obj.triIndices.length > 0) roots.push({ docPath, objectId: obj.id });
    }
  }
  return roots;
}

function instantiateScene(docs, mainPath, warnings) {
  const instances = [];
  const buildItems = docs.get(mainPath)?.buildItems || [];
  const visit = (docPath, objectId, matrix, depth) => {
    if (depth > MAX_COMPONENT_DEPTH) {
      warnings.push("Stopped a component chain deeper than 32 levels (possible cycle).");
      return;
    }
    const doc = docs.get(docPath) || docs.get(mainPath);
    const obj = doc?.objects?.get(String(objectId));
    if (!obj) {
      warnings.push(`Skipped missing 3MF object id '${objectId}'.`);
      return;
    }
    instances.push({ docPath, objectId: String(objectId), matrix, object: obj, doc, depth });
    for (const comp of obj.components) {
      const nextPath = comp.path || docPath;
      visit(nextPath, comp.objectId, multiplyAffine3x4(matrix, comp.transform), depth + 1);
    }
  };

  if (buildItems.length > 0) {
    for (const item of buildItems) {
      visit(item.path || mainPath, item.objectId, item.transform, 0);
    }
    if (instances.length > 0) return instances;
  }
  for (const root of resolveRootObjects(docs)) {
    visit(root.docPath, root.objectId, IDENTITY_AFFINE, 0);
  }
  return instances;
}

function computeSceneBounds(instances) {
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  let hasPoints = false;
  for (const inst of instances) {
    const verts = inst.object.vertices;
    const scale = inst.doc.unitScale;
    for (let i = 0; i < verts.length; i += 3) {
      const p = applyAffineToPoint(verts[i], verts[i + 1], verts[i + 2], inst.matrix, scale);
      for (let axis = 0; axis < 3; axis += 1) {
        if (p[axis] < min[axis]) min[axis] = p[axis];
        if (p[axis] > max[axis]) max[axis] = p[axis];
      }
      hasPoints = true;
    }
  }
  if (!hasPoints) return null;
  return {
    min,
    max,
    size: [max[0] - min[0], max[1] - min[1], max[2] - min[2]],
  };
}

function buildPreviewMesh(instances, includeColors, maxTriangles) {
  const totalTriangles = instances.reduce(
    (sum, inst) => sum + Math.floor(inst.object.triIndices.length / 3),
    0
  );
  if (totalTriangles === 0) {
    return { positions: new Float32Array(0), colors: new Float32Array(0), triangleCount: 0, sourceTriangles: 0, sampled: false };
  }
  const stride = totalTriangles > maxTriangles ? Math.ceil(totalTriangles / maxTriangles) : 1;
  const positions = [];
  const colors = [];
  const defaultColor = [0.62, 0.71, 0.8, 1];
  for (const inst of instances) {
    if (positions.length / 9 >= maxTriangles) break;
    const obj = inst.object;
    const scale = inst.doc.unitScale;
    const triCount = Math.floor(obj.triIndices.length / 3);
    for (let t = 0; t < triCount; t += stride) {
      if (positions.length / 9 >= maxTriangles) break;
      const base = t * 3;
      for (let corner = 0; corner < 3; corner += 1) {
        const vi = obj.triIndices[base + corner] * 3;
        const p = applyAffineToPoint(
          obj.vertices[vi],
          obj.vertices[vi + 1],
          obj.vertices[vi + 2],
          inst.matrix,
          scale
        );
        positions.push(p[0], p[1], p[2]);
      }
      let rgba = defaultColor;
      if (includeColors) {
        const material = resolveMaterial(inst.doc, obj, t);
        const parsed = material ? hexToOpenScadColor(material.hex) : null;
        if (parsed) rgba = parsed;
      }
      colors.push(rgba[0], rgba[1], rgba[2], rgba[3]);
    }
  }
  return {
    positions: new Float32Array(positions),
    colors: new Float32Array(colors),
    triangleCount: positions.length / 9,
    sourceTriangles: totalTriangles,
    sampled: stride > 1,
  };
}

function buildModuleNames(docs) {
  const moduleNames = new Map();
  const used = new Set();
  for (const [docPath, doc] of docs.entries()) {
    for (const obj of doc.objects.values()) {
      let base = `object_${sanitizeIdentifier(obj.id)}`;
      if (used.has(base)) base = `${base}_${moduleNames.size + 1}`;
      used.add(base);
      moduleNames.set(`${docPath}::${obj.id}`, base);
    }
  }
  return moduleNames;
}

function emitObjectModule(docPath, doc, obj, moduleNames, options, warnings) {
  const moduleName = moduleNames.get(`${docPath}::${obj.id}`);
  const lines = [];
  const triangleCount = Math.floor(obj.triIndices.length / 3);
  const vertexCount = Math.floor(obj.vertices.length / 3);
  const label = sanitizeCommentText(obj.name || obj.id);
  lines.push(`// Object ${obj.id}: ${label} (${triangleCount} triangles, ${vertexCount} vertices)`);
  lines.push(`module ${moduleName}() {`);

  if (triangleCount > 0) {
    const pointsName = `pts_${moduleName}`;
    const pointLines = [];
    for (let i = 0; i < obj.vertices.length; i += 3) {
      pointLines.push(
        `  [${formatScadNumber(obj.vertices[i] * doc.unitScale, options.precision)}, ${formatScadNumber(
          obj.vertices[i + 1] * doc.unitScale,
          options.precision
        )}, ${formatScadNumber(obj.vertices[i + 2] * doc.unitScale, options.precision)}]`
      );
    }
    lines.push(`  // ${vertexCount} vertices in millimetres (3MF unit scale ${doc.unitScale}).`);
    lines.push(`  ${pointsName} = [`);
    lines.push(pointLines.join(",\n"));
    lines.push(`  ];`);

    const groups = groupTrianglesByMaterial(doc, obj, options.includeColors);
    for (const group of groups) {
      const color = group.material ? hexToOpenScadColor(group.material.hex) : null;
      const prefix = color ? `color(${formatColorVector(color, options.precision)}) ` : "";
      lines.push(`  ${prefix}polyhedron(`);
      lines.push(`    points = ${pointsName},`);
      lines.push(`    faces = [`);
      for (const face of group.faces) {
        lines.push(`      [${face[0]}, ${face[1]}, ${face[2]}],`);
      }
      lines.push(`    ],`);
      lines.push(`    convexity = 10`);
      lines.push(`  );`);
    }
  }

  for (const comp of obj.components) {
    const childName = moduleNames.get(`${comp.path || docPath}::${comp.objectId}`);
    if (!childName) {
      warnings.push(`Skipped component with missing object id '${comp.objectId}'.`);
      continue;
    }
    lines.push(`  multmatrix(${formatMatrix(comp.transform, options.precision)}) ${childName}();`);
  }

  lines.push(`}`);
  return lines;
}

function buildHeader({ fileName, stats, options, warnings }) {
  const lines = [];
  const border = "// ============================================================================ ";
  lines.push(border.trimEnd());
  lines.push(`// ${sanitizeCommentText(fileName).replace(/\.3mf$/i, "")}.scad — generated from 3MF by 3D Prints Studio`);
  lines.push(border.trimEnd());
  lines.push(`// Source: ${sanitizeCommentText(fileName)} (${stats.sourceBytes} bytes)`);
  lines.push(
    `// Mesh: ${stats.objects} objects, ${stats.triangles} triangles, ${stats.vertices} vertices, ${stats.materials} materials`
  );
  if (stats.boundingBox) {
    const { min, max, size } = stats.boundingBox;
    lines.push(
      `// Bounding box: X ${formatScadNumber(min[0], 3)}..${formatScadNumber(max[0], 3)} mm, Y ${formatScadNumber(
        min[1],
        3
      )}..${formatScadNumber(max[1], 3)} mm, Z ${formatScadNumber(min[2], 3)}..${formatScadNumber(
        max[2],
        3
      )} mm (${formatScadNumber(size[0], 2)} x ${formatScadNumber(size[1], 2)} x ${formatScadNumber(
        size[2],
        2
      )} mm)`
    );
  }
  lines.push(`// Unit scale: ${stats.unitScale} (3MF '${stats.unit}' -> OpenSCAD millimetres)`);
  lines.push(`//`);
  lines.push(`// This is a static triangle-mesh polyhedron, not a parametric model.`);
  lines.push(`// 3MF CCW-outside faces are reversed to OpenSCAD's clockwise-outside convention.`);
  if (options.dropToBed || options.centerXY) {
    lines.push(
      `// Placement: ${options.dropToBed ? "rests on Z = 0" : "original Z"}${
        options.centerXY ? ", centred on X/Y" : ""
      }.`
    );
  }
  if (warnings.length > 0) {
    lines.push(`//`);
    lines.push(`// Conversion notes:`);
    for (const warning of warnings.slice(0, 20)) {
      lines.push(`// - ${sanitizeCommentText(warning)}`);
    }
  }
  lines.push(border.trimEnd());
  lines.push(``);
  return lines;
}

/**
 * Convert a `.3mf` file (ArrayBuffer, Uint8Array, or Blob) into OpenSCAD source.
 *
 * @returns {Promise<{scad: string, stats: object, warnings: string[]}>}
 */
export async function convert3mfToScad(input, options = {}) {
  const opts = {
    fileName: "model.3mf",
    precision: 4,
    includeColors: true,
    dropToBed: true,
    centerXY: false,
    maxPreviewTriangles: 25000,
    ...options,
  };
  const warnings = [];
  let bytes;
  if (input instanceof Uint8Array) {
    bytes = input;
  } else if (input instanceof ArrayBuffer) {
    bytes = new Uint8Array(input);
  } else if (input && typeof input.arrayBuffer === "function") {
    bytes = new Uint8Array(await input.arrayBuffer());
  } else {
    throw new TypeError("convert3mfToScad expects an ArrayBuffer, Uint8Array, or Blob.");
  }

  const decoder = new TextDecoder("utf-8");
  const docs = new Map();
  let mainPath = null;

  let archiveEntries = null;
  try {
    archiveEntries = await unzipArchive(bytes);
  } catch (zipError) {
    // Some exporters write bare XML with a .3mf extension; accept that too.
    try {
      const parsed = parseSingle3mfModelXml(decoder.decode(bytes));
      docs.set("3D/3dmodel.model", parsed);
      mainPath = "3D/3dmodel.model";
    } catch {
      throw new Error(
        `Not a readable .3mf file: ${zipError.message}. Expected a ZIP/OPC package or 3MF model XML.`
      );
    }
  }

  if (archiveEntries) {
    for (const [entryPath, entryBytes] of archiveEntries.entries()) {
      const cleanPath = entryPath.replace(/^\/+/, "");
      if (!cleanPath.toLowerCase().endsWith(".model")) continue;
      const parsed = parseSingle3mfModelXml(decoder.decode(entryBytes));
      docs.set(cleanPath, parsed);
      if (cleanPath.toLowerCase() === "3d/3dmodel.model" || !mainPath) {
        mainPath = cleanPath;
      }
    }
  }

  if (!mainPath || docs.size === 0) {
    throw new Error("No 3D/*.model XML part found inside the .3mf package.");
  }

  const instances = instantiateScene(docs, mainPath, warnings);
  const uniqueObjects = new Map();
  for (const inst of instances) {
    uniqueObjects.set(`${inst.docPath}::${inst.objectId}`, inst.object);
  }
  let triangles = 0;
  let vertices = 0;
  let degenerateTriangles = 0;
  for (const obj of uniqueObjects.values()) {
    if (!objectHasGeometry(obj)) continue;
    triangles += Math.floor(obj.triIndices.length / 3);
    vertices += Math.floor(obj.vertices.length / 3);
    for (let i = 0; i < obj.triIndices.length; i += 3) {
      const a = obj.triIndices[i];
      const b = obj.triIndices[i + 1];
      const c = obj.triIndices[i + 2];
      if (a === b || b === c || a === c) degenerateTriangles += 1;
    }
  }
  if (degenerateTriangles > 0) {
    warnings.push(`${degenerateTriangles} zero-area (degenerate) triangles were emitted as-is.`);
  }
  if (triangles === 0) {
    throw new Error("The .3mf package contains no mesh triangles to convert.");
  }

  const materialCount = Array.from(docs.values()).reduce(
    (sum, doc) => sum + Array.from(doc.materials?.values() || []).reduce((n, bases) => n + bases.length, 0),
    0
  );
  const colorCount = new Set(
    Array.from(docs.values())
      .flatMap((doc) => Array.from(doc.materials?.values() || []))
      .flat()
      .map((entry) => String(entry.hex).toUpperCase())
  ).size;
  const boundingBox = computeSceneBounds(instances);
  const preview = buildPreviewMesh(instances, opts.includeColors, opts.maxPreviewTriangles);

  const moduleNames = buildModuleNames(docs);
  const bodyLines = [];
  for (const [docPath, doc] of docs.entries()) {
    for (const obj of doc.objects.values()) {
      if (!uniqueObjects.has(`${docPath}::${obj.id}`)) continue;
      if (!objectHasGeometry(obj)) continue;
      bodyLines.push(...emitObjectModule(docPath, doc, obj, moduleNames, opts, warnings));
      bodyLines.push(``);
    }
  }

  const topCalls = [];
  const rootInstances = instances.filter((inst) => inst.depth === 0);
  if (rootInstances.length > 0) {
    for (const inst of rootInstances) {
      const moduleName = moduleNames.get(`${inst.docPath}::${inst.objectId}`);
      if (!moduleName) continue;
      const isIdentity = inst.matrix.every((v, i) => v === IDENTITY_AFFINE[i]);
      topCalls.push(
        isIdentity
          ? `${moduleName}();`
          : `multmatrix(${formatMatrix(inst.matrix, opts.precision)}) ${moduleName}();`
      );
    }
  } else {
    for (const [docPath, doc] of docs.entries()) {
      for (const obj of doc.objects.values()) {
        if (!objectHasGeometry(obj)) continue;
        const moduleName = moduleNames.get(`${docPath}::${obj.id}`);
        if (moduleName) topCalls.push(`${moduleName}();`);
      }
    }
  }

  let placement = null;
  if (boundingBox) {
    const dx = opts.centerXY ? -(boundingBox.min[0] + boundingBox.max[0]) / 2 : 0;
    const dy = opts.centerXY ? -(boundingBox.min[1] + boundingBox.max[1]) / 2 : 0;
    const dz = opts.dropToBed ? -boundingBox.min[2] : 0;
    if (dx !== 0 || dy !== 0 || dz !== 0) placement = [dx, dy, dz];
  }

  const stats = {
    fileName: opts.fileName,
    sourceBytes: bytes.byteLength,
    scadBytes: 0,
    objects: uniqueObjects.size,
    instances: instances.length,
    triangles,
    vertices,
    materials: materialCount,
    colors: colorCount,
    unit: docs.get(mainPath)?.unit || "millimeter",
    unitScale: docs.get(mainPath)?.unitScale ?? 1,
    boundingBox,
    degenerateTriangles,
  };

  const header = buildHeader({ fileName: opts.fileName, stats, options: opts, warnings });
  const footer = [];
  footer.push(`// ----------------------------------------------------------------------------`);
  footer.push(`// End of generated mesh. Open this file in OpenSCAD 2024+ (Manifold recommended).`);
  footer.push(`// ----------------------------------------------------------------------------`);

  const scadParts = [...header, ...bodyLines];
  if (placement) {
    scadParts.push(`translate([`);
    scadParts.push(
      `  ${formatScadNumber(placement[0], opts.precision)}, ${formatScadNumber(
        placement[1],
        opts.precision
      )}, ${formatScadNumber(placement[2], opts.precision)}`
    );
    scadParts.push(`]) {`);
    scadParts.push(...topCalls.map((call) => `  ${call}`));
    scadParts.push(`}`);
  } else {
    scadParts.push(...topCalls);
  }
  scadParts.push(``);
  scadParts.push(...footer);
  scadParts.push(``);

  const scad = scadParts.join("\n");
  stats.scadBytes = new TextEncoder().encode(scad).byteLength;
  return { scad, stats, warnings, preview };
}

/**
 * Build a small two-colour 3MF with nested components and transforms, used by
 * the "Load sample" button and the Node unit tests.
 */
export async function buildSample3mfBytes() {
  const cubeVertices = [
    [0, 0, 0],
    [10, 0, 0],
    [10, 10, 0],
    [0, 10, 0],
    [0, 0, 10],
    [10, 0, 10],
    [10, 10, 10],
    [0, 10, 10],
  ];
  const cubeTriangles = [
    [0, 3, 2],
    [0, 2, 1],
    [4, 5, 6],
    [4, 6, 7],
    [0, 1, 5],
    [0, 5, 4],
    [1, 2, 6],
    [1, 6, 5],
    [2, 3, 7],
    [2, 7, 6],
    [3, 0, 4],
    [3, 4, 7],
  ];
  const vertexXml = cubeVertices
    .map((v) => `        <vertex x="${v[0]}" y="${v[1]}" z="${v[2]}" />`)
    .join("\n");
  const triangleXml = cubeTriangles
    .map((t) => `        <triangle v1="${t[0]}" v2="${t[1]}" v3="${t[2]}" />`)
    .join("\n");
  const smallVertices = cubeVertices.map((v) => [v[0] * 0.4, v[1] * 0.4, v[2] * 0.4]);
  const smallVertexXml = smallVertices
    .map((v) => `        <vertex x="${v[0]}" y="${v[1]}" z="${v[2]}" />`)
    .join("\n");

  const modelXml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <basematerials id="1">
      <base name="Coral Red" displaycolor="#E2574C" />
      <base name="Teal" displaycolor="#2DD4BF" />
    </basematerials>
    <object id="2" name="Sample Cube" type="model" pid="1" pindex="0">
      <mesh>
        <vertices>
${vertexXml}
        </vertices>
        <triangles>
${triangleXml}
        </triangles>
      </mesh>
    </object>
    <object id="3" name="Sample Knob" type="model" pid="1" pindex="1">
      <mesh>
        <vertices>
${smallVertexXml}
        </vertices>
        <triangles>
${triangleXml}
        </triangles>
      </mesh>
    </object>
    <object id="4" name="Sample Assembly" type="model">
      <components>
        <component objectid="2" transform="1 0 0 0 1 0 0 0 1 0 0 0" />
        <component objectid="3" transform="1 0 0 0 1 0 0 0 1 14 0 0" />
      </components>
    </object>
  </resources>
  <build>
    <item objectid="4" transform="1 0 0 0 1 0 0 0 1 0 0 5" />
  </build>
</model>`;

  return zipArchive({
    "[Content_Types].xml": `<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" />
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml" />
</Types>`,
    "_rels/.rels": `<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" />
</Relationships>`,
    "3D/3dmodel.model": modelXml,
  });
}

export { escapeXmlText };

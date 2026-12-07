import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import test from "node:test";

import { zipArchive } from "../../../site/js/domains/wasm-lab/zip-lite.js";
import {
  affineToOpenScadMatrix,
  buildSample3mfBytes,
  convert3mfToScad,
  formatScadNumber,
  hexToOpenScadColor,
} from "../../../site/js/domains/wasm-lab/threemf-to-scad.js";
import {
  classifyLoop2d,
  decomposeAffine,
  mergeCoplanarFaces,
} from "../../../site/js/domains/wasm-lab/mesh-to-scad-primitives.js";

const CONTENT_TYPES = `<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml" />
  <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml" />
</Types>`;

const RELS = `<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel" />
</Relationships>`;

function cubeMeshXml(scale = 1) {
  const v = (x, y, z) => `        <vertex x="${x * scale}" y="${y * scale}" z="${z * scale}" />`;
  const vertices = [
    v(0, 0, 0),
    v(10, 0, 0),
    v(10, 10, 0),
    v(0, 10, 0),
    v(0, 0, 10),
    v(10, 0, 10),
    v(10, 10, 10),
    v(0, 10, 10),
  ].join("\n");
  const triangles = [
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
  ]
    .map((t) => `        <triangle v1="${t[0]}" v2="${t[1]}" v3="${t[2]}" />`)
    .join("\n");
  return `      <mesh>
        <vertices>
${vertices}
        </vertices>
        <triangles>
${triangles}
        </triangles>
      </mesh>`;
}

async function make3mf(modelXml) {
  return zipArchive({
    "[Content_Types].xml": CONTENT_TYPES,
    "_rels/.rels": RELS,
    "3D/3dmodel.model": modelXml,
  });
}

function simpleModelXml({ unit = "millimeter", pid = "", pindex = "", triangleAttrs = "" } = {}) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<model unit="${unit}" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <object id="1" name="Cube" type="model" ${pid ? `pid="${pid}"` : ""} ${
    pindex ? `pindex="${pindex}"` : ""
  }>
${cubeMeshXml()}
    </object>
  </resources>
  <build>
    <item objectid="1" />
  </build>
</model>`;
}

test("hexToOpenScadColor parses 3MF display colours", () => {
  const coral = hexToOpenScadColor("#E2574C");
  assert.ok(Math.abs(coral[0] - 0xe2 / 255) < 1e-9);
  assert.ok(Math.abs(coral[1] - 0x57 / 255) < 1e-9);
  assert.ok(Math.abs(coral[2] - 0x4c / 255) < 1e-9);
  assert.equal(coral[3], 1);

  assert.deepEqual(hexToOpenScadColor("#F00"), [1, 0, 0, 1]);
  assert.deepEqual(hexToOpenScadColor("#00FF0080").slice(0, 3), [0, 1, 0]);
  assert.ok(Math.abs(hexToOpenScadColor("#00FF0080")[3] - 128 / 255) < 1e-9);
  assert.equal(hexToOpenScadColor("not-a-colour"), null);
});

test("affineToOpenScadMatrix transposes 3MF row-vector transforms", () => {
  const translated = affineToOpenScadMatrix([1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 20, 30]);
  assert.deepEqual(translated, [
    [1, 0, 0, 10],
    [0, 1, 0, 20],
    [0, 0, 1, 30],
    [0, 0, 0, 1],
  ]);

  const rotated = affineToOpenScadMatrix([0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0]);
  assert.deepEqual(rotated, [
    [0, -1, 0, 0],
    [1, 0, 0, 0],
    [0, 0, 1, 0],
    [0, 0, 0, 1],
  ]);
});

test("formatScadNumber rounds and normalises negative zero", () => {
  assert.equal(formatScadNumber(10.123456, 2), "10.12");
  assert.equal(formatScadNumber(-0.00001, 2), "0");
  assert.equal(formatScadNumber(1e-9, 4), "0");
});

test("sample 3MF converts objects, components, colours, and transforms", async () => {
  const bytes = await buildSample3mfBytes();
  const result = await convert3mfToScad(bytes, { fileName: "sample.3mf" });

  assert.equal(result.stats.objects, 3);
  assert.equal(result.stats.instances, 3);
  assert.equal(result.stats.triangles, 24);
  assert.equal(result.stats.vertices, 16);
  assert.equal(result.stats.materials, 2);
  assert.equal(result.stats.colors, 2);
  assert.deepEqual(result.stats.boundingBox.min, [0, 0, 5]);
  assert.deepEqual(result.stats.boundingBox.max, [18, 10, 15]);
  assert.deepEqual(result.warnings, []);

  // Object names become modules; cubes are recognised instead of polyhedra.
  assert.match(result.scad, /module sample_cube\(\) \{\n {2}color\(CORAL_RED\) cube\(\[10, 10, 10\]\);\n\}/);
  assert.match(result.scad, /module sample_knob\(\) \{\n {2}color\(TEAL\) cube\(\[4, 4, 4\]\);\n\}/);
  assert.match(result.scad, /module sample_assembly\(\)/);
  assert.match(result.scad, /CORAL_RED = "#E2574C"; \/\/ Coral Red/);
  assert.match(result.scad, /TEAL +\= "#2DD4BF"; \/\/ Teal/);
  assert.match(result.scad, /translate\(\[14, 0, 0\]\) sample_knob\(\);/);
  assert.doesNotMatch(result.scad, /polyhedron\(points|multmatrix\(/);
  assert.deepEqual(result.stats.shapes, { cube: 2 });
  assert.equal((result.scad.match(/sample_cube\(\);/g) || []).length, 1);
  assert.equal((result.scad.match(/sample_knob\(\);/g) || []).length, 1);
  assert.equal((result.scad.match(/sample_assembly\(\);/g) || []).length, 1);
  assert.ok(result.preview.triangleCount > 0);
  assert.equal(result.preview.sampled, false);
});

test("placement options control build-plate and X/Y translation", async () => {
  const bytes = await buildSample3mfBytes();

  // The build item sits at Z = 5; dropping to the bed cancels it out.
  const dropped = await convert3mfToScad(bytes, { dropToBed: true });
  assert.match(dropped.scad, /\nsample_assembly\(\);\n/);

  const untouched = await convert3mfToScad(bytes, { dropToBed: false });
  assert.match(untouched.scad, /\ntranslate\(\[0, 0, 5\]\) sample_assembly\(\);\n/);
  assert.deepEqual(untouched.stats.boundingBox.min, [0, 0, 5]);

  const centred = await convert3mfToScad(bytes, { dropToBed: true, centerXY: true });
  assert.match(centred.scad, /\ntranslate\(\[-9, -5, 0\]\) sample_assembly\(\);\n/);
});

test("colour suppression and precision are honoured", async () => {
  const bytes = await buildSample3mfBytes();
  const noColours = await convert3mfToScad(bytes, { includeColors: false });
  assert.doesNotMatch(noColours.scad, /color\(/);

  const raw = await convert3mfToScad(bytes, { precision: 1, style: "mesh" });
  assert.match(raw.scad, /\[10, 0, 0\]/);
  assert.match(raw.scad, /polyhedron\(points = sample_cube_points\(\), faces = sample_cube_faces\(\)/);
  assert.deepEqual(raw.stats.shapes, { polyhedron: 2 });
});

test("unit scale converts centimetres to OpenSCAD millimetres", async () => {
  const bytes = await make3mf(simpleModelXml({ unit: "centimeter" }));
  const result = await convert3mfToScad(bytes, { fileName: "cm.3mf" });
  assert.equal(result.stats.unitScale, 10);
  assert.equal(result.stats.unit, "centimeter");
  assert.match(result.scad, /cube\(\[100, 100, 100\]\)/);
});

test("objects without build items are instantiated as roots", async () => {
  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <object id="1" name="Loose Cube" type="model">
${cubeMeshXml()}
    </object>
  </resources>
</model>`;
  const result = await convert3mfToScad(await make3mf(xml), { fileName: "loose.3mf" });
  assert.equal(result.stats.triangles, 12);
  assert.match(result.scad, /module loose_cube\(\)/);
  assert.match(result.scad, /\nloose_cube\(\);\n/);
});

test("missing build-item objects produce a warning instead of crashing", async () => {
  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <object id="1" name="Cube" type="model">
${cubeMeshXml()}
    </object>
  </resources>
  <build>
    <item objectid="99" />
  </build>
</model>`;
  const result = await convert3mfToScad(await make3mf(xml), { fileName: "missing.3mf" });
  assert.ok(result.warnings.some((warning) => warning.includes("missing")));
  assert.equal(result.stats.triangles, 12);
});

test("bare 3MF model XML (not a ZIP) is accepted", async () => {
  const xml = simpleModelXml();
  const result = await convert3mfToScad(new TextEncoder().encode(xml), { fileName: "bare.3mf" });
  assert.equal(result.stats.triangles, 12);
  assert.match(result.scad, /module cube_part\(\)/, "built-in names are never shadowed");
});

test("build items can reference objects in a secondary .model part", async () => {
  const mainXml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <object id="1" name="Main Cube" type="model">
${cubeMeshXml()}
    </object>
  </resources>
  <build>
    <item objectid="2" path="/3D/other.model" />
  </build>
</model>`;
  const otherXml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
    <object id="2" name="Other Cube" type="model">
${cubeMeshXml()}
    </object>
  </resources>
</model>`;
  const bytes = await zipArchive({
    "[Content_Types].xml": CONTENT_TYPES,
    "_rels/.rels": RELS,
    "3D/3dmodel.model": mainXml,
    "3D/other.model": otherXml,
  });
  const result = await convert3mfToScad(bytes, { fileName: "multi.3mf" });
  assert.equal(result.stats.triangles, 12);
  assert.match(result.scad, /module other_cube\(\)/);
  assert.match(result.scad, /\nother_cube\(\);\n/);
});

test("per-triangle basematerials and colour groups map to OpenSCAD color()", async () => {
  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" xmlns:m="http://schemas.microsoft.com/3dmanufacturing/material/2015/02">
  <resources>
    <basematerials id="7">
      <base name="Coral" displaycolor="#E2574C" />
      <base name="Teal" displaycolor="#2DD4BF" />
    </basematerials>
    <m:colorgroup id="9">
      <m:color color="#00FF00" />
    </m:colorgroup>
    <object id="1" name="Cube" type="model" pid="7" pindex="0">
${cubeMeshXml()}
    </object>
    <object id="2" name="Green Cube" type="model" pid="9" pindex="0">
${cubeMeshXml()}
    </object>
  </resources>
  <build>
    <item objectid="1" />
    <item objectid="2" />
  </build>
</model>`;
  const result = await convert3mfToScad(await make3mf(xml), { fileName: "materials.3mf" });
  assert.equal(result.stats.materials, 3);
  assert.equal(result.stats.colors, 3);
  assert.match(result.scad, /CORAL += "#E2574C";/);
  assert.match(result.scad, /COLOR_1 += "#00FF00";/);
  assert.match(result.scad, /color\(CORAL\) cube/);
  assert.match(result.scad, /color\(COLOR_1\) cube/);
  assert.match(result.scad, /part = "all"; \/\/ \[all, cube_part, green_cube\]/);
});

test("preview sampling caps the number of preview triangles", async () => {
  const bytes = await buildSample3mfBytes();
  const result = await convert3mfToScad(bytes, { maxPreviewTriangles: 5 });
  assert.equal(result.preview.sampled, true);
  assert.ok(result.preview.triangleCount <= 5);
  assert.ok(result.preview.sourceTriangles > result.preview.triangleCount);
});

test("converter page is wired to the browser module with no backend calls", () => {
  const pageUrl = new URL("../../../site/3mf-to-openscad.html", import.meta.url);
  const appUrl = new URL("../../../site/js/3mf-to-openscad-app.js", import.meta.url);
  const html = readFileSync(pageUrl, "utf8");
  const app = readFileSync(appUrl, "utf8");

  assert.match(html, /src="\.\/js\/3mf-to-openscad-app\.js"/);
  assert.match(html, /id="convDropzone"/);
  assert.match(html, /id="convScad"/);
  assert.doesNotMatch(html, /fetch\(|XMLHttpRequest|\/api\//);
  assert.match(app, /convert3mfToScad/);
  assert.match(app, /triggerBlobDownload/);
  assert.doesNotMatch(app, /fetch\(|XMLHttpRequest|\/api\//);
});

// ---------------------------------------------------------------------------
// Shape recognition fixtures: solids described by convex polygon faces
// (counter-clockwise viewed from outside), fan-triangulated into 3MF meshes.
// ---------------------------------------------------------------------------

function meshFromFaces(faces) {
  const keys = new Map();
  const vertices = [];
  const triangles = [];
  const index = (p) => {
    const key = p.join(",");
    if (!keys.has(key)) {
      keys.set(key, vertices.length);
      vertices.push(p);
    }
    return keys.get(key);
  };
  for (const face of faces) {
    const ids = face.map(index);
    for (let i = 1; i + 1 < ids.length; i += 1) triangles.push([ids[0], ids[i], ids[i + 1]]);
  }
  return `      <mesh>
        <vertices>
${vertices.map((v) => `          <vertex x="${v[0]}" y="${v[1]}" z="${v[2]}" />`).join("\n")}
        </vertices>
        <triangles>
${triangles.map((t) => `          <triangle v1="${t[0]}" v2="${t[1]}" v3="${t[2]}" />`).join("\n")}
        </triangles>
      </mesh>`;
}

const at = (loop, z) => loop.map(([x, y]) => [x, y, z]);
const ngon = (cx, cy, r, n) =>
  Array.from({ length: n }, (_, i) => [
    Number((cx + r * Math.cos((2 * Math.PI * i) / n)).toFixed(6)),
    Number((cy + r * Math.sin((2 * Math.PI * i) / n)).toFixed(6)),
  ]);
const square = (x0, y0, x1, y1) => [
  [x0, y0],
  [x1, y0],
  [x1, y1],
  [x0, y1],
];

/** Side walls of a CCW loop between z0 and z1 (outward = right of travel). */
function walls(loop, z0, z1, inward = false) {
  return loop.map((p, i) => {
    const q = loop[(i + 1) % loop.length];
    const quad = [
      [p[0], p[1], z0],
      [q[0], q[1], z0],
      [q[0], q[1], z1],
      [p[0], p[1], z1],
    ];
    return inward ? quad.reverse() : quad;
  });
}

/** Flat ring between two aligned CCW loops; `up` faces +Z. */
function ring(outer, inner, z, up) {
  return outer.map((o, i) => {
    const o2 = outer[(i + 1) % outer.length];
    const i1 = inner[i];
    const i2 = inner[(i + 1) % inner.length];
    const quad = [
      [o[0], o[1], z],
      [o2[0], o2[1], z],
      [i2[0], i2[1], z],
      [i1[0], i1[1], z],
    ];
    return up ? quad : quad.reverse();
  });
}

function prismFaces(loop, z0, z1) {
  return [at(loop, z0).reverse(), at(loop, z1), ...walls(loop, z0, z1)];
}

const SHAPES = {
  // circle($fn = 24) prism → cylinder()
  peg: { faces: prismFaces(ngon(0, 0, 3, 24), 0, 5), volume: 0.5 * 24 * 9 * Math.sin((2 * Math.PI) / 24) * 5 },
  // square plate with a square hole → linear_extrude() of difference()
  washer: {
    faces: [
      ...ring(square(0, 0, 20, 20), square(6, 6, 14, 14), 2, true),
      ...ring(square(0, 0, 20, 20), square(6, 6, 14, 14), 0, false),
      ...walls(square(0, 0, 20, 20), 0, 2),
      ...walls(square(6, 6, 14, 14), 0, 2, true),
    ],
    volume: (400 - 64) * 2,
  },
  // 20 x 20 x 2 base with a 10 x 10 x 3 boss → stacked slabs
  boss: {
    faces: [
      at(square(0, 0, 20, 20), 0).reverse(),
      ...walls(square(0, 0, 20, 20), 0, 2),
      ...ring(square(0, 0, 20, 20), square(5, 5, 15, 15), 2, true),
      ...walls(square(5, 5, 15, 15), 2, 5),
      at(square(5, 5, 15, 15), 5),
    ],
    volume: 800 + 300,
  },
  // 16-gon cone → cylinder(r1, r2 = 0)
  spike: {
    faces: [
      at(ngon(0, 0, 4, 16), 0).reverse(),
      ...ngon(0, 0, 4, 16).map((p, i, loop) => {
        const q = loop[(i + 1) % loop.length];
        return [
          [p[0], p[1], 0],
          [q[0], q[1], 0],
          [0, 0, 6],
        ];
      }),
    ],
    volume: (6 / 3) * 0.5 * 16 * 16 * Math.sin((2 * Math.PI) / 16),
  },
  // hollow box: outer shell plus an inside-out inner shell → difference()
  hollow: {
    faces: [
      ...prismFaces(square(0, 0, 10, 10), 0, 10),
      ...prismFaces(square(2, 2, 8, 8), 2, 8).map((face) => face.slice().reverse()),
    ],
    volume: 1000 - 216,
  },
};

async function shapes3mf(names, transforms = {}) {
  const objects = names
    .map(
      (name, i) => `    <object id="${i + 1}" name="${name}" type="model">
${meshFromFaces(SHAPES[name].faces)}
    </object>`
    )
    .join("\n");
  const items = names
    .map((name, i) => `    <item objectid="${i + 1}" transform="${transforms[name] || `1 0 0 0 1 0 0 0 1 ${i * 40} 0 0`}" />`)
    .join("\n");
  return make3mf(`<?xml version="1.0" encoding="UTF-8"?>
<model unit="millimeter" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">
  <resources>
${objects}
  </resources>
  <build>
${items}
  </build>
</model>`);
}

test("regular-polygon prisms become cylinder()", async () => {
  const result = await convert3mfToScad(await shapes3mf(["peg"]), { dropToBed: false });
  assert.deepEqual(result.stats.shapes, { cylinder: 1 });
  assert.match(result.scad, /module peg\(\) \{\n {2}cylinder\(h = 5, r = 3, \$fn = 24\);\n\}/);
});

test("prisms with holes become linear_extrude() of a 2D difference()", async () => {
  const result = await convert3mfToScad(await shapes3mf(["washer"]), { dropToBed: false });
  assert.deepEqual(result.stats.shapes, { linear_extrude: 1 });
  assert.match(
    result.scad,
    /linear_extrude\(height = 2\)\n\s+difference\(\) \{\n\s+square\(\[20, 20\]\);\n\s+translate\(\[6, 6\]\) square\(\[8, 8\]\);/
  );
});

test("2.5D parts become stacked slabs", async () => {
  const result = await convert3mfToScad(await shapes3mf(["boss"]), { dropToBed: false });
  assert.deepEqual(result.stats.shapes, { cube: 2 });
  assert.match(result.scad, /\/\/ Z 0 → 2\n\s+cube\(\[20, 20, 2\]\);/);
  assert.match(result.scad, /\/\/ Z 2 → 5\n\s+translate\(\[5, 5, 2\]\) cube\(\[10, 10, 3\]\);/);
});

test("regular-polygon cones become cylinder(r1, r2)", async () => {
  const result = await convert3mfToScad(await shapes3mf(["spike"]), { dropToBed: false });
  assert.deepEqual(result.stats.shapes, { cone: 1 });
  assert.match(result.scad, /cylinder\(h = 6, r1 = 4, r2 = 0, \$fn = 16\);/);
});

test("inside-out inner shells become difference() cavities", async () => {
  const result = await convert3mfToScad(await shapes3mf(["hollow"]), { dropToBed: false });
  assert.deepEqual(result.stats.shapes, { cube: 2 });
  assert.match(result.scad, /difference\(\) \{\n\s+cube\(\[10, 10, 10\]\);\n\s+translate\(\[2, 2, 2\]\) cube\(\[6, 6, 6\]\);/);
});

test("build-item rotations are emitted as rotate() instead of multmatrix()", async () => {
  const bytes = await shapes3mf(["peg"], { peg: "0 1 0 -1 0 0 0 0 1 30 0 0" });
  const result = await convert3mfToScad(bytes, { dropToBed: false });
  assert.match(result.scad, /\ntranslate\(\[30, 0, 0\]\) rotate\(90\) peg\(\);\n/);
  assert.doesNotMatch(result.scad, /multmatrix/);
});

test("decomposeAffine splits rotation and scale and rejects shear", () => {
  assert.deepEqual(decomposeAffine([2, 0, 0, 0, 3, 0, 0, 0, 4, 1, 2, 3]), {
    translate: [1, 2, 3],
    rotate: [0, 0, 0],
    scale: [2, 3, 4],
  });
  const rotX = decomposeAffine([1, 0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0]);
  assert.deepEqual(rotX.rotate, [90, 0, 0]);
  assert.equal(decomposeAffine([1, 0, 0, 0.5, 1, 0, 0, 0, 1, 0, 0, 0]), null);
});

test("convex hulls of circles are recognised as hull() slots", () => {
  const pts = [];
  // Stadium: hull of two circle(r = 2, $fn = 20) at x = 0 and x = 10.
  for (let i = 0; i < 20; i += 1) {
    const a = (2 * Math.PI * i) / 20;
    const x = 2 * Math.cos(a);
    const y = 2 * Math.sin(a);
    if (x >= -1e-9) pts.push([10 + x, y]);
  }
  for (let i = 0; i < 20; i += 1) {
    const a = (2 * Math.PI * i) / 20;
    const x = 2 * Math.cos(a);
    const y = 2 * Math.sin(a);
    if (x <= 1e-9) pts.push([x, y]);
  }
  const ordered = pts.sort(
    (p, q) => Math.atan2(p[1], p[0] - 5) - Math.atan2(q[1], q[0] - 5)
  );
  const cls = classifyLoop2d(ordered, 1e-4);
  assert.equal(cls.shape, "hull");
  assert.equal(cls.circles.length, 2);
  for (const c of cls.circles) {
    assert.equal(c.r, 2);
    assert.equal(c.n, 20);
  }
});

test("coplanar triangles merge into polygon faces", () => {
  const points = [
    [0, 0, 0],
    [10, 0, 0],
    [10, 10, 0],
    [0, 10, 0],
  ];
  const faces = mergeCoplanarFaces(points, [
    [0, 1, 2],
    [0, 2, 3],
  ], 1e-6);
  assert.equal(faces.length, 1);
  assert.equal(faces[0].length, 4);
});

const openscadBin = process.env.OPENSCAD_BIN || "openscad";
const openscadProbe = spawnSync(openscadBin, ["--version"], { encoding: "utf8" });
const openscadAvailable = !openscadProbe.error && openscadProbe.status === 0;

test(
  "generated OpenSCAD compiles to a watertight mesh",
  { skip: openscadAvailable ? false : "OpenSCAD binary not available" },
  async () => {
    const bytes = await buildSample3mfBytes();
    const result = await convert3mfToScad(bytes, { fileName: "sample.3mf" });
    const dir = mkdtempSync(path.join(tmpdir(), "threemf-to-scad-"));
    try {
      const scadPath = path.join(dir, "sample.scad");
      const stlPath = path.join(dir, "sample.stl");
      writeFileSync(scadPath, result.scad, "utf8");
      const run = spawnSync(
        openscadBin,
        ["-o", stlPath, "--export-format", "binstl", scadPath],
        { encoding: "utf8" }
      );
      assert.equal(run.status, 0, `OpenSCAD failed: ${run.stderr}`);
      assert.ok(!run.stderr.includes("NotManifold"), `OpenSCAD warnings: ${run.stderr}`);

      const stl = await import("node:fs/promises").then((fs) => fs.readFile(stlPath));
      const triangleCount = stl.readUInt32LE(80);
      assert.equal(triangleCount, 24);
      let volume = 0;
      for (let i = 0; i < triangleCount; i += 1) {
        const offset = 84 + i * 50;
        const p0 = [stl.readFloatLE(offset + 12), stl.readFloatLE(offset + 16), stl.readFloatLE(offset + 20)];
        const p1 = [stl.readFloatLE(offset + 24), stl.readFloatLE(offset + 28), stl.readFloatLE(offset + 32)];
        const p2 = [stl.readFloatLE(offset + 36), stl.readFloatLE(offset + 40), stl.readFloatLE(offset + 44)];
        volume +=
          (p0[0] * (p1[1] * p2[2] - p1[2] * p2[1]) -
            p0[1] * (p1[0] * p2[2] - p1[2] * p2[0]) +
            p0[2] * (p1[0] * p2[1] - p1[1] * p2[0])) /
          6;
      }
      assert.ok(Math.abs(volume - 1064) < 1e-3, `unexpected volume ${volume}`);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  }
);

test(
  "recognised primitives compile to the same volume as the source mesh",
  { skip: openscadAvailable ? false : "OpenSCAD binary not available" },
  async () => {
    const names = Object.keys(SHAPES);
    const result = await convert3mfToScad(await shapes3mf(names), { fileName: "shapes.3mf" });
    const dir = mkdtempSync(path.join(tmpdir(), "threemf-shapes-"));
    try {
      const scadPath = path.join(dir, "shapes.scad");
      const stlPath = path.join(dir, "shapes.stl");
      writeFileSync(scadPath, result.scad, "utf8");
      const run = spawnSync(openscadBin, ["-o", stlPath, "--export-format", "binstl", scadPath], {
        encoding: "utf8",
      });
      assert.equal(run.status, 0, `OpenSCAD failed: ${run.stderr}`);
      assert.doesNotMatch(run.stderr, /WARNING|ERROR/);
      const stl = readFileSync(stlPath);
      let volume = 0;
      for (let i = 0; i < stl.readUInt32LE(80); i += 1) {
        const o = 84 + i * 50 + 12;
        const p = [0, 1, 2].map((k) => [0, 1, 2].map((a) => stl.readFloatLE(o + k * 12 + a * 4)));
        volume +=
          (p[0][0] * (p[1][1] * p[2][2] - p[1][2] * p[2][1]) -
            p[0][1] * (p[1][0] * p[2][2] - p[1][2] * p[2][0]) +
            p[0][2] * (p[1][0] * p[2][1] - p[1][1] * p[2][0])) /
          6;
      }
      const expected = names.reduce((sum, name) => sum + SHAPES[name].volume, 0);
      assert.ok(Math.abs(volume - expected) < expected * 1e-4, `volume ${volume} != ${expected}`);
    } finally {
      rmSync(dir, { recursive: true, force: true });
    }
  }
);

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

  assert.match(result.scad, /module object_2\(\)/);
  assert.match(result.scad, /module object_3\(\)/);
  assert.match(result.scad, /module object_4\(\)/);
  assert.match(result.scad, /color\(\[0\.8863, 0\.3412, 0\.298, 1\]\)/);
  assert.match(result.scad, /color\(\[0\.1765, 0\.8314, 0\.749, 1\]\)/);
  assert.match(result.scad, /multmatrix\(/);
  assert.match(result.scad, /translate\(\[/);
  assert.equal((result.scad.match(/object_2\(\);/g) || []).length, 1);
  assert.equal((result.scad.match(/object_3\(\);/g) || []).length, 1);
  assert.equal((result.scad.match(/object_4\(\);/g) || []).length, 1);
  assert.ok(result.preview.triangleCount > 0);
  assert.equal(result.preview.sampled, false);
});

test("placement options control build-plate and X/Y translation", async () => {
  const bytes = await buildSample3mfBytes();

  const untouched = await convert3mfToScad(bytes, { dropToBed: false });
  assert.doesNotMatch(untouched.scad, /translate\(\[\n/);
  assert.deepEqual(untouched.stats.boundingBox.min, [0, 0, 5]);

  const centred = await convert3mfToScad(bytes, { dropToBed: true, centerXY: true });
  assert.match(centred.scad, /translate\(\[\n {2}-9, -5, -5\n\]\) \{/);
});

test("colour suppression and precision are honoured", async () => {
  const bytes = await buildSample3mfBytes();
  const noColours = await convert3mfToScad(bytes, { includeColors: false });
  assert.doesNotMatch(noColours.scad, /color\(/);

  const coarse = await convert3mfToScad(bytes, { precision: 1 });
  assert.match(coarse.scad, /\[10, 0, 0\]/);
});

test("unit scale converts centimetres to OpenSCAD millimetres", async () => {
  const bytes = await make3mf(simpleModelXml({ unit: "centimeter" }));
  const result = await convert3mfToScad(bytes, { fileName: "cm.3mf" });
  assert.equal(result.stats.unitScale, 10);
  assert.equal(result.stats.unit, "centimeter");
  assert.match(result.scad, /\[100, 0, 0\]/);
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
  assert.match(result.scad, /module object_1\(\)/);
  assert.match(result.scad, /\nobject_1\(\);\n/);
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
  assert.match(result.scad, /module object_1\(\)/);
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
  assert.match(result.scad, /module object_2\(\)/);
  assert.match(result.scad, /\nobject_2\(\);\n/);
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
  assert.match(result.scad, /color\(\[0\.8863, 0\.3412, 0\.298, 1\]\)/);
  assert.match(result.scad, /color\(\[0, 1, 0, 1\]\)/);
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

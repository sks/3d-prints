/**
 * Generic 2D-SVG to 3D-Printable OpenSCAD & Binary STL Studio (Browser).
 * Mirrors scripts/svg_to_scad.py with live Three.js 3D relief preview & instant .STL / .SCAD download.
 */
import * as THREE from "three";
import { triggerBlobDownload } from "../../core/dom.js";

const SAMPLE_KAWAII_SVG = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200">
  <circle cx="52" cy="54" r="22" fill="#FF9933" stroke="#1E1E24" stroke-width="5"/>
  <circle cx="148" cy="54" r="22" fill="#FF9933" stroke="#1E1E24" stroke-width="5"/>
  <path d="M 38 106 C 38 56, 162 56, 162 106 C 162 154, 134 168, 100 168 C 66 168, 38 154, 38 106 Z" fill="#FF9933" stroke="#1E1E24" stroke-width="5"/>
  <circle cx="74" cy="104" r="13" fill="#1E1E24"/>
  <circle cx="78" cy="99" r="5" fill="#FFFFFF"/>
  <circle cx="126" cy="104" r="13" fill="#1E1E24"/>
  <circle cx="130" cy="99" r="5" fill="#FFFFFF"/>
  <ellipse cx="55" cy="120" rx="8" ry="4.5" fill="#FF5C8A"/>
  <ellipse cx="145" cy="120" rx="8" ry="4.5" fill="#FF5C8A"/>
  <polygon points="92,116 108,116 100,125" fill="#FF5C8A" stroke="#1E1E24" stroke-width="2.5"/>
</svg>`;

function parseSvgColor(raw) {
  if (!raw) return null;
  const c = raw.trim().toLowerCase();
  if (c === "none" || c === "transparent" || !c) return null;
  if (c === "black" || c === "#000000" || c === "#1e1e24") return "#1e293b";
  if (c === "white" || c === "#ffffff") return "#f8fafc";
  if (/^#[0-9a-f]{6}$/.test(c)) return c;
  return "#1e293b";
}

function sampleCubic(p0, p1, p2, p3, steps = 14) {
  const out = [];
  for (let i = 0; i <= steps; i++) {
    const t = i / steps;
    const mt = 1 - t;
    out.push([
      mt ** 3 * p0[0] + 3 * mt ** 2 * t * p1[0] + 3 * mt * t ** 2 * p2[0] + t ** 3 * p3[0],
      mt ** 3 * p0[1] + 3 * mt ** 2 * t * p1[1] + 3 * mt * t ** 2 * p2[1] + t ** 3 * p3[1],
    ]);
  }
  return out;
}

function sampleQuad(p0, p1, p2, steps = 10) {
  const out = [];
  for (let i = 0; i <= steps; i++) {
    const t = i / steps;
    const mt = 1 - t;
    out.push([
      mt ** 2 * p0[0] + 2 * mt * t * p1[0] + t ** 2 * p2[0],
      mt ** 2 * p0[1] + 2 * mt * t * p1[1] + t ** 2 * p2[1],
    ]);
  }
  return out;
}

function parsePathD(d) {
  const tokens = d.match(/[MmLlHhVvCcQqZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?/g) || [];
  let idx = 0;
  let cmd = "";
  let cur = [0, 0];
  let start = [0, 0];
  const pts = [];
  const next = () => parseFloat(tokens[idx++]);
  while (idx < tokens.length) {
    const tok = tokens[idx];
    if (/^[MmLlHhVvCcQqZz]$/.test(tok)) {
      cmd = tok;
      idx++;
      if (cmd === "Z" || cmd === "z") {
        cur = start;
        continue;
      }
    }
    if (cmd === "M") {
      cur = [next(), next()];
      start = cur;
      pts.push(cur);
      cmd = "L";
    } else if (cmd === "m") {
      cur = [cur[0] + next(), cur[1] + next()];
      start = cur;
      pts.push(cur);
      cmd = "l";
    } else if (cmd === "L") {
      cur = [next(), next()];
      pts.push(cur);
    } else if (cmd === "l") {
      cur = [cur[0] + next(), cur[1] + next()];
      pts.push(cur);
    } else if (cmd === "H") {
      cur = [next(), cur[1]];
      pts.push(cur);
    } else if (cmd === "h") {
      cur = [cur[0] + next(), cur[1]];
      pts.push(cur);
    } else if (cmd === "V") {
      cur = [cur[0], next()];
      pts.push(cur);
    } else if (cmd === "v") {
      cur = [cur[0], cur[1] + next()];
      pts.push(cur);
    } else if (cmd === "C") {
      const p1 = [next(), next()], p2 = [next(), next()], p3 = [next(), next()];
      pts.push(...sampleCubic(cur, p1, p2, p3).slice(1));
      cur = p3;
    } else if (cmd === "c") {
      const p1 = [cur[0] + next(), cur[1] + next()];
      const p2 = [cur[0] + next(), cur[1] + next()];
      const p3 = [cur[0] + next(), cur[1] + next()];
      pts.push(...sampleCubic(cur, p1, p2, p3).slice(1));
      cur = p3;
    } else if (cmd === "Q") {
      const p1 = [next(), next()], p2 = [next(), next()];
      pts.push(...sampleQuad(cur, p1, p2).slice(1));
      cur = p2;
    } else if (cmd === "q") {
      const p1 = [cur[0] + next(), cur[1] + next()];
      const p2 = [cur[0] + next(), cur[1] + next()];
      pts.push(...sampleQuad(cur, p1, p2).slice(1));
      cur = p2;
    } else {
      idx++;
    }
  }
  return pts;
}

export function parseSvgToShapes(svgText, scale = 0.44) {
  const doc = new DOMParser().parseFromString(svgText, "image/svg+xml");
  const root = doc.documentElement;
  if (!root || root.nodeName === "parsererror") return [];

  const vb = (root.getAttribute("viewBox") || "0 0 200 200").trim().split(/\s+/).map(Number);
  const cx = vb.length === 4 ? vb[0] + vb[2] * 0.5 : 100;
  const cy = vb.length === 4 ? vb[1] + vb[3] * 0.5 : 100;
  const toMm = (x, y) => [Number(((x - cx) * scale).toFixed(3)), Number(((cy - y) * scale).toFixed(3))];

  const shapes = [];
  function walk(node, inherited) {
    const attrs = { ...inherited };
    for (const k of ["fill", "stroke", "stroke-width"]) {
      if (node.hasAttribute?.(k)) attrs[k] = node.getAttribute(k);
    }
    const tag = node.localName;
    if (tag === "svg" || tag === "g") {
      for (const ch of node.children) walk(ch, attrs);
      return;
    }
    const fill = parseSvgColor(node.getAttribute("fill") ?? attrs.fill);
    if (!fill) return;
    let pts = [];
    if (tag === "circle") {
      const x0 = parseFloat(node.getAttribute("cx") || "0");
      const y0 = parseFloat(node.getAttribute("cy") || "0");
      const r = parseFloat(node.getAttribute("r") || "0");
      for (let i = 0; i < 32; i++) {
        const a = (2 * Math.PI * i) / 32;
        pts.push(toMm(x0 + r * Math.cos(a), y0 + r * Math.sin(a)));
      }
    } else if (tag === "ellipse") {
      const x0 = parseFloat(node.getAttribute("cx") || "0");
      const y0 = parseFloat(node.getAttribute("cy") || "0");
      const rx = parseFloat(node.getAttribute("rx") || "0");
      const ry = parseFloat(node.getAttribute("ry") || "0");
      for (let i = 0; i < 32; i++) {
        const a = (2 * Math.PI * i) / 32;
        pts.push(toMm(x0 + rx * Math.cos(a), y0 + ry * Math.sin(a)));
      }
    } else if (tag === "rect") {
      const x = parseFloat(node.getAttribute("x") || "0");
      const y = parseFloat(node.getAttribute("y") || "0");
      const w = parseFloat(node.getAttribute("width") || "0");
      const h = parseFloat(node.getAttribute("height") || "0");
      pts = [toMm(x, y), toMm(x + w, y), toMm(x + w, y + h), toMm(x, y + h)];
    } else if (tag === "polygon") {
      const nums = (node.getAttribute("points") || "").match(/[-+]?(?:\d+\.?\d*|\.\d+)/g)?.map(Number) || [];
      for (let i = 0; i + 1 < nums.length; i += 2) pts.push(toMm(nums[i], nums[i + 1]));
    } else if (tag === "path") {
      pts = parsePathD(node.getAttribute("d") || "").map(([x, y]) => toMm(x, y));
    }
    if (pts.length >= 3) {
      shapes.push({ color: fill, pts });
    }
  }
  walk(root, {});
  return shapes;
}

function buildBinaryStlFromGroup(group) {
  const tris = [];
  group.updateMatrixWorld(true);
  group.traverse((obj) => {
    if (!obj.isMesh || !obj.geometry) return;
    const geom = obj.geometry.index ? obj.geometry.toNonIndexed() : obj.geometry;
    const pos = geom.attributes.position;
    if (!pos) return;
    const m = obj.matrixWorld;
    for (let i = 0; i + 2 < pos.count; i += 3) {
      const a = new THREE.Vector3().fromBufferAttribute(pos, i).applyMatrix4(m);
      const b = new THREE.Vector3().fromBufferAttribute(pos, i + 1).applyMatrix4(m);
      const c = new THREE.Vector3().fromBufferAttribute(pos, i + 2).applyMatrix4(m);
      const n = new THREE.Vector3().subVectors(b, a).cross(new THREE.Vector3().subVectors(c, a)).normalize();
      tris.push([n, a, b, c]);
    }
  });
  const buf = new ArrayBuffer(84 + tris.length * 50);
  const dv = new DataView(buf);
  dv.setUint32(80, tris.length, true);
  let off = 84;
  for (const [n, a, b, c] of tris) {
    for (const v of [n, a, b, c]) {
      dv.setFloat32(off, v.x, true);
      dv.setFloat32(off + 4, v.y, true);
      dv.setFloat32(off + 8, v.z, true);
      off += 12;
    }
    dv.setUint16(off, 0, true);
    off += 2;
  }
  return new Blob([buf], { type: "application/octet-stream" });
}

function generateScadText(shapes, baseH, maxRelief) {
  const n = Math.max(1, shapes.length);
  const dz = (maxRelief - 1.4) / n;
  const layers = shapes
    .map((s, idx) => {
      const h = (1.4 + (idx + 1) * dz).toFixed(3);
      const ptsStr = "[" + s.pts.map(([x, y]) => `[${x.toFixed(3)}, ${y.toFixed(3)}]`).join(", ") + "]";
      return `    color("${s.color}") translate([0, 0, base_h - 0.2]) linear_extrude(height = ${h}) polygon(points = ${ptsStr});`;
    })
    .join("\n");
  return `// Generated in browser by 3D Prints Studio SVG-to-OpenSCAD Utility\nbase_h = ${baseH.toFixed(1)};\nmodule custom_svg_3d_plaque() {\n  union() {\n    color("#1e293b") linear_extrude(height = base_h) offset(r = 2.4, $fn = 24) hull() {\n      ${shapes.slice(0, 3).map((s) => `polygon(points = [${s.pts.map(([x, y]) => `[${x.toFixed(2)}, ${y.toFixed(2)}]`).join(", ")}]);`).join("\n      ")}\n    }\n${layers}\n  }\n}\ncustom_svg_3d_plaque();\n`;
}

export function createSvgStudio({ viewport, store = null, setStatus }) {
  let lastGroup = null;
  let lastShapes = [];

  function rebuild() {
    const svgInput = document.getElementById("svgStudioInput");
    const baseHInput = document.getElementById("svgBaseHInput");
    const reliefInput = document.getElementById("svgReliefInput");
    const scaleInput = document.getElementById("svgScaleInput");
    if (!svgInput) return;

    const baseH = parseFloat(baseHInput?.value || "7.2");
    const maxRelief = parseFloat(reliefInput?.value || "7.6");
    const scale = parseFloat(scaleInput?.value || "0.44");
    const shapes = parseSvgToShapes(svgInput.value || SAMPLE_KAWAII_SVG, scale);
    lastShapes = shapes;
    if (!shapes.length) {
      setStatus?.("No valid SVG shapes found. Paste an SVG with <path>, <circle>, <rect>, or <polygon>.");
      store?.emit?.("telemetry:generator", {
        generatorKind: "svg_relief",
        action: "svg_parse",
        status: "friction",
        frictionReason: "no_valid_svg_shapes",
      });
      return;
    }

    const group = new THREE.Group();
    const minX = Math.min(...shapes.flatMap((s) => s.pts.map((p) => p[0]))) - 3;
    const maxX = Math.max(...shapes.flatMap((s) => s.pts.map((p) => p[0]))) + 3;
    const minY = Math.min(...shapes.flatMap((s) => s.pts.map((p) => p[1]))) - 3;
    const maxY = Math.max(...shapes.flatMap((s) => s.pts.map((p) => p[1]))) + 3;
    const baseShape = new THREE.Shape();
    baseShape.moveTo(minX, minY);
    baseShape.lineTo(maxX, minY);
    baseShape.lineTo(maxX, maxY);
    baseShape.lineTo(minX, maxY);
    baseShape.closePath();
    const baseGeom = new THREE.ExtrudeGeometry(baseShape, { depth: baseH, bevelEnabled: false });
    const baseMesh = new THREE.Mesh(baseGeom, new THREE.MeshStandardMaterial({ color: "#1e293b", roughness: 0.55 }));
    group.add(baseMesh);

    const dz = (maxRelief - 1.4) / shapes.length;
    shapes.forEach((s, idx) => {
      const sh = new THREE.Shape();
      s.pts.forEach(([x, y], i) => (i === 0 ? sh.moveTo(x, y) : sh.lineTo(x, y)));
      sh.closePath();
      const depth = 1.4 + (idx + 1) * dz;
      const geom = new THREE.ExtrudeGeometry(sh, { depth, bevelEnabled: false });
      const mesh = new THREE.Mesh(geom, new THREE.MeshStandardMaterial({ color: s.color, roughness: 0.45 }));
      mesh.position.z = baseH - 0.1;
      group.add(mesh);
    });

    lastGroup = group;
    viewport.setCustomGroup?.(group, `SVG 3D Relief (${shapes.length} layers)`);
    setStatus?.(`SVG-to-3D ready (${shapes.length} stepped Z-relief layers, max Z=${(baseH + maxRelief).toFixed(1)} mm)`);
    store?.emit?.("telemetry:generator", {
      generatorKind: "svg_relief",
      action: "preview_built",
      status: "ok",
      metadata: { layer_count: shapes.length },
    });
  }

  function bindEvents() {
    const openBtn = document.getElementById("openSvgStudioBtn");
    const card = document.getElementById("svgStudioCard");
    const fileInput = document.getElementById("svgFileUploadInput");
    const buildBtn = document.getElementById("svgRebuildBtn");
    const dlStlBtn = document.getElementById("svgDownloadStlBtn");
    const dlScadBtn = document.getElementById("svgDownloadScadBtn");
    const svgInput = document.getElementById("svgStudioInput");
    if (svgInput && !svgInput.value.trim()) svgInput.value = SAMPLE_KAWAII_SVG;

    openBtn?.addEventListener("click", () => {
      card?.classList.remove("hidden");
      document.querySelector('.mode-tab[data-tab="viewer"]')?.click();
      rebuild();
    });
    buildBtn?.addEventListener("click", rebuild);
    fileInput?.addEventListener("change", async (e) => {
      const f = e.target?.files?.[0];
      if (!f || !svgInput) return;
      svgInput.value = await f.text();
      rebuild();
    });
    dlStlBtn?.addEventListener("click", () => {
      if (!lastGroup) rebuild();
      if (!lastGroup) return;
      const blob = buildBinaryStlFromGroup(lastGroup);
      triggerBlobDownload(blob, "custom_svg_3d_plaque.stl", {
        generatorKind: "svg_relief",
        format: "stl",
      });
    });
    dlScadBtn?.addEventListener("click", () => {
      if (!lastShapes.length) rebuild();
      const baseH = parseFloat(document.getElementById("svgBaseHInput")?.value || "7.2");
      const maxRelief = parseFloat(document.getElementById("svgReliefInput")?.value || "7.6");
      const scad = generateScadText(lastShapes, baseH, maxRelief);
      triggerBlobDownload(new Blob([scad], { type: "text/plain" }), "custom_svg_3d_plaque.scad", {
        generatorKind: "svg_relief",
        format: "scad",
      });
    });
  }

  return { bindEvents, rebuild };
}

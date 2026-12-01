import assert from "node:assert/strict";
import { register } from "node:module";

register("./cdn-loader.mjs", import.meta.url);

const elements = new Map();
const makeEl = (id = "") => ({
  id,
  innerHTML: "",
  textContent: "",
  value: "AMBIGRAM",
  checked: false,
  clientWidth: 900,
  clientHeight: 540,
  dataset: {},
  style: {},
  classList: { toggle() {}, add() {}, remove() {} },
  setAttribute() {},
  appendChild() {},
  addEventListener() {},
  querySelectorAll() {
    return [];
  },
  scrollIntoView() {},
  focus() {},
  showModal() {},
  close() {},
});

globalThis.document = {
  title: "",
  body: makeEl("body"),
  getElementById(id) {
    if (!elements.has(id)) elements.set(id, makeEl(id));
    return elements.get(id);
  },
  querySelectorAll() {
    return [];
  },
  addEventListener() {},
  createElement(tag) {
    const el = makeEl(tag);
    el.getContext = () => ({
      clearRect() {},
      save() {},
      restore() {},
      translate() {},
      scale() {},
      beginPath() {},
      moveTo() {},
      lineTo() {},
      stroke() {},
      fillText() {},
      getImageData: (x, y, w, h) => ({ data: new Uint8ClampedArray(w * h * 4) }),
    });
    return el;
  },
};
globalThis.window = {
  devicePixelRatio: 1,
  innerWidth: 1280,
  location: { hash: "#model=st01&variant=default&tab=viewer" },
  addEventListener() {},
  scrollTo() {},
};
globalThis.history = { replaceState() {} };
globalThis.ResizeObserver = class {
  observe() {}
};
globalThis.requestAnimationFrame = (fn) => fn();
globalThis.fetch = async () => ({
  ok: true,
  json: async () => ({
    total_models: 1,
    total_variants: 1,
    openscad_version: "2026.10",
    printer_bed_mm: [256, 256, 256],
    models: [
      {
        id: "st01",
        title: "Combadge Dock",
        description: "Test model",
        source_path: "models/startrek_gadgets/st01.scad",
        scad_code: "cube(10);",
        customizer_params: [{ group: "Main", name: "w", default: "10", description: "Width" }],
        variants: [
          {
            id: "default",
            label: "Default",
            stl_url: "assets/stl/st01.stl",
            previews: [{ angle: "iso", label: "Iso", url: "assets/png/iso.png" }],
            metrics: {
              is_watertight: true,
              shells: 1,
              size_mm: [10, 10, 10],
              bbox_min: [0, 0, 0],
              bed_area_mm2: 100,
              volume_cm3: 1,
              tris: 12,
            },
            validation: { dfm_ok: true, supports_hint: "None" },
          },
        ],
      },
    ],
  }),
});

await import("../../../site/app.js");
assert.equal(elements.get("activeModelTitle")?.textContent, "Combadge Dock");
assert.ok(elements.get("customizerPanel")?.innerHTML.includes("Main"));
assert.ok(Array.isArray(globalThis.window.dataLayer));
assert.ok(globalThis.window.dataLayer.some((e) => e.event === "virtual_page_view" && e.model_id === "st01"));
assert.ok(globalThis.window.dataLayer.some((e) => e.event === "model_view" && e.model_id === "st01"));

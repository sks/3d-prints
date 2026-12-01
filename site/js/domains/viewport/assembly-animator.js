/**
 * Final Assembly & Mechanism Animation Domain Model (Pure Domain Logic).
 *
 * Virtually snips 1st-layer breakaway print sprues (`st_breakaway_sprue`) on
 * multi-part Z=0 print-plate STL meshes, separates connected component shells
 * via linear-time Disjoint-Set clustering, extracts mating assembly targets
 * (split-fork rotary axles, captive 45-deg dovetail rails, buoyancy sight-tubes,
 * and tipping-bucket cradles) from the parametric OpenSCAD source, and evaluates
 * a 4-phase assembly & live-mechanism animation timeline:
 *   Phase 1 (0..15%)  : As-Printed on Z=0 Build Plate (1 Connected Shell + Sprue)
 *   Phase 2 (15..45%) : Snip Breakaway Sprue & Lift into Exploded Assembly View
 *   Phase 3 (45..75%) : Coaxial Alignment & Snap-Fit Seating onto Base Part A
 *   Phase 4 (75..100%): Final Assembled Product with Live Kinetic Motion
 *
 * Zero DOM or WebGL dependencies.
 */

export const ASSEMBLY_STAGE_PRESETS = {
  print_plate: { id: "print_plate", progress: 0, label: "1. Print Plate (Z=0)" },
  exploded: { id: "exploded", progress: 45, label: "2. Exploded View (Sprue Snipped)" },
  assembled: { id: "assembled", progress: 100, label: "3. Final Assembly + Live Motion" },
};

export function canAnimateModelAssembly(model, variant = null) {
  if (!model || typeof model !== "object") return false;
  if (model.id === "kinetic_sign" && variant?.id === "assembly") return false;
  if (model.id === "bf07_wood_venus_flytrap_iris_cam_box" && variant?.id === "assembly") return false;
  // Single replacement-part variants (e.g. part_a_bridge_basin, inner_cam_core) are 1-piece exports
  if (
    variant?.id &&
    variant.id !== "default" &&
    variant.id !== "print_plate" &&
    variant.id !== "assembly"
  ) {
    return false;
  }
  const code = String(model.scad_code || "");
  if (
    code.includes("st_breakaway_sprue(") ||
    code.includes("mech_breakaway_sprue(") ||
    code.includes("mech_rotary_click_dial_pair(") ||
    code.includes("mech_superformula_dial_pair(") ||
    code.includes("mech_captive_slider_pair(") ||
    code.includes("io_cherry_mx_keycap_bank_z0(") ||
    code.includes("dom_print_plate_sprue_row(")
  ) {
    return true;
  }
  if (Array.isArray(model.mechanisms) && model.mechanisms.includes("sprue")) return true;
  return false;
}

/**
 * Evaluate simple numeric OpenSCAD variables in dependency order so we can
 * resolve parametric coordinates like `r_out`, `base_h`, `vault_h`, `dial_xs`.
 */
export function buildScadNumericScope(scadCode = "") {
  const clean = String(scadCode || "").replace(/\/\/[^\n]*/g, "");
  const scope = { PI: Math.PI, eps: 0.02 };

  // Parse array/vector literals like `dial_xs = [-38.0, 0.0, 38.0];` or `dial_pos = [0.0, -dock_w * 0.5 - 4.0];`
  const arrays = {};
  const arrRe = /\b([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\[\s*([^\]]+)\s*\]\s*;/g;
  const vecAssigns = [];
  for (const m of clean.matchAll(arrRe)) {
    const rawItems = m[2].split(",").map((s) => s.trim());
    vecAssigns.push([m[1], rawItems]);
    const nums = rawItems.map((s) => Number(s)).filter((n) => Number.isFinite(n));
    if (nums.length === rawItems.length && nums.length > 0) {
      arrays[m[1]] = nums;
    }
  }

  const assignRe = /\b([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;[\]]+);/g;
  const assigns = [];
  for (const m of clean.matchAll(assignRe)) {
    assigns.push([m[1], m[2].trim()]);
  }

  function evalExpr(expr) {
    if (!expr) return null;
    const trimmed = expr.trim();
    if (/^[-+]?\d+(?:\.\d+)?$/.test(trimmed)) {
      return Number(trimmed);
    }
    let replaced = trimmed;
    for (const [k, v] of Object.entries(scope)) {
      if (k.includes("[")) {
        const escaped = k.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
        replaced = replaced.replace(new RegExp(`\\b${escaped}`, "g"), `(${v})`);
      } else {
        replaced = replaced.replace(new RegExp(`\\b${k}\\b`, "g"), `(${v})`);
      }
    }
    if (!/^[-+*/()\d.\s]+$/.test(replaced)) {
      return null;
    }
    try {
      const val = Function(`"use strict"; return (${replaced});`)();
      return typeof val === "number" && Number.isFinite(val) ? val : null;
    } catch {
      return null;
    }
  }

  for (let pass = 0; pass < 5; pass++) {
    let changed = false;
    for (const [name, rhs] of assigns) {
      if (name in scope) continue;
      const val = evalExpr(rhs);
      if (val !== null) {
        scope[name] = val;
        changed = true;
      }
    }
    for (const [name, rawItems] of vecAssigns) {
      for (let idx = 0; idx < rawItems.length; idx++) {
        const key = `${name}[${idx}]`;
        if (key in scope) continue;
        const val = evalExpr(rawItems[idx]);
        if (val !== null) {
          scope[key] = val;
          changed = true;
        }
      }
    }
    if (!changed) break;
  }

  return { scope, arrays, evalExpr };
}

/**
 * Parse `st_breakaway_sprue` segments and Part A mating targets from OpenSCAD code.
 */
export function extractScadAssemblyTargets(scadCode = "") {
  const code = String(scadCode || "").replace(/\/\/[^\n]*/g, "");
  const { scope, arrays, evalExpr } = buildScadNumericScope(code);

  const num = (expr, fallback = 0) => {
    const v = evalExpr(String(expr ?? ""));
    return v !== null ? v : fallback;
  };

  // 1. Parse st_breakaway_sprue / mech_breakaway_sprue([x1, y1], [x2, y2], w, h)
  const sprues = [];
  const argItem = "(?:[^,\\[\\]]|\\[[^\\]]*\\])+";
  const sprueRe = new RegExp(
    `(?:st|mech)_breakaway_sprue\\s*\\(\\s*(?:p1\\s*=\\s*)?\\[\\s*(${argItem})\\s*,\\s*(${argItem})\\s*\\]\\s*,\\s*(?:p2\\s*=\\s*)?\\[\\s*(${argItem})\\s*,\\s*(${argItem})\\s*\\](?:\\s*,\\s*(?:w\\s*=\\s*)?([^,)]+))?(?:\\s*,\\s*(?:h\\s*=\\s*)?([^)]+))?\\)`,
    "g"
  );
  for (const m of code.matchAll(sprueRe)) {
    const raw1 = String(m[1] ?? "");
    const raw2 = String(m[2] ?? "");
    const raw3 = String(m[3] ?? "");
    const raw4 = String(m[4] ?? "");
    const w = m[5] ? num(m[5], 2.4) : 2.4;
    const h = m[6] ? num(m[6], 1.0) : 1.0;
    const hasSy = /\bsy\b/.test(`${raw1},${raw2},${raw3},${raw4}`);
    const hasSx = /\bsx\b/.test(`${raw1},${raw2},${raw3},${raw4}`);
    const syList = hasSy ? [-1, 1] : [1];
    const sxList = hasSx ? [-1, 1] : [1];
    for (const syVal of syList) {
      for (const sxVal of sxList) {
        const sub = (s) =>
          s
            .replace(/\bsy\b/g, `(${syVal})`)
            .replace(/\bsx\b/g, `(${sxVal})`);
        const x1 = num(sub(raw1), 0);
        const y1 = num(sub(raw2), 0);
        const x2 = num(sub(raw3), 0);
        const y2 = num(sub(raw4), 0);
        sprues.push({ p1: [x1, y1], p2: [x2, y2], w: Math.max(1.8, w), h: Math.max(1.0, h) });
      }
    }
  }

  const targets = [];
  const printOrigins = [];

  // Collect explicit Z=0 print-plate part origins: translate([ox, oy, 0])
  const transZ0Re = /translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*(?:0|0\.0)\s*\]\s*\)/g;
  for (const m of code.matchAll(transZ0Re)) {
    const ox = num(m[1], NaN);
    const oy = num(m[2], NaN);
    if (Number.isFinite(ox) && Number.isFinite(oy) && Math.hypot(ox, oy) > 12.0) {
      printOrigins.push([ox, oy]);
    }
  }
  if (arrays.dial_xs && Number.isFinite(scope.rotor_y)) {
    for (const dx of arrays.dial_xs) {
      printOrigins.push([dx, scope.rotor_y]);
    }
  }

  // 2. Parse rotary axle posts: st_rotary_axle_post / mech_rotary_axle_post(base_z, post_r, post_h, ...)
  // Check if inside a loop over dial_xs (e.g. st22, au01)
  if (arrays.dial_xs && (code.includes("st_rotary_axle_post(") || code.includes("mech_rotary_axle_post("))) {
    const cyMatch = code.match(/\bcy\s*=\s*([^;]+);/);
    const cyVal = cyMatch ? num(cyMatch[1], -4.5) : -4.5;
    const baseZ = scope.base_h ?? 5.8;
    for (const dx of arrays.dial_xs) {
      targets.push({
        kind: "rotary",
        x: dx,
        y: cyVal,
        z: baseZ,
        rpm: 18,
      });
    }
  } else {
    // Match optional preceding translate([tx, ty, tz]) before st_rotary_axle_post / mech_rotary_axle_post(base_z, ...)
    const axleRe = new RegExp(
      `(?:translate\\s*\\(\\s*\\[\\s*(${argItem})\\s*,\\s*(${argItem})\\s*,\\s*(${argItem})\\s*\\]\\s*\\)\\s*)?(?:st|mech)_rotary_axle_post\\s*\\(\\s*([^,)]+)`,
      "g"
    );
    for (const m of code.matchAll(axleRe)) {
      const tx = m[1] !== undefined ? num(m[1], 0) : 0;
      const ty = m[2] !== undefined ? num(m[2], 0) : 0;
      const tz = m[3] !== undefined ? num(m[3], 0) : 0;
      const baseZArg = m[4].replace(/^base_z\s*=\s*/, "").trim();
      const baseZ = num(baseZArg, scope.base_h ?? 5.8);
      targets.push({
        kind: "rotary",
        x: tx,
        y: ty,
        z: tz + baseZ,
        rpm: 20,
      });
    }
  }

  // 3. Parse captive 45-deg dovetail rail pairs: st_dovetail_rail_pair / mech_dovetail_rail_pair(...)
  const railRe =
    /(?:translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]\s*\)\s*)?(?:st|mech)_dovetail_rail_pair\s*\(([\s\S]*?)\)/g;
  for (const m of code.matchAll(railRe)) {
    const tx = m[1] !== undefined ? num(m[1], 0) : 0;
    const ty = m[2] !== undefined ? num(m[2], 0) : 0;
    const tz = m[3] !== undefined ? num(m[3], 0) : 0;
    const body = m[4] || "";
    const bzMatch = body.match(/base_z\s*=\s*([^,)\s]+)/);
    const lenMatch = body.match(/len\s*=\s*([^,)\s]+)/);
    const baseZ = bzMatch ? num(bzMatch[1], scope.base_h ?? 5.8) : scope.base_h ?? 5.8;
    const railLen = lenMatch ? num(lenMatch[1], 60) : 60;
    targets.push({
      kind: "slider",
      x: tx,
      y: ty,
      z: tz + baseZ,
      travel: Math.min(20, Math.max(8, railLen * 0.22)),
    });
  }

  // 3b. Parse wave-cam rail mounts: st_wave_cam_rails_mount / mech_wave_cam_rails_mount(...)
  const waveRailRe =
    /(?:translate\s*\(\s*\[\s*([^,\]]+)\s*,\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]\s*\)\s*)?(?:st|mech)_wave_cam_rails_mount\s*\(([\s\S]*?)\)/g;
  for (const m of code.matchAll(waveRailRe)) {
    const tx = m[1] !== undefined ? num(m[1], 0) : 0;
    const ty = m[2] !== undefined ? num(m[2], 0) : 0;
    const tz = m[3] !== undefined ? num(m[3], 0) : 0;
    const body = m[4] || "";
    const tyMatch = body.match(/track_y\s*=\s*([^,)\s]+)/);
    const bzMatch = body.match(/base_z\s*=\s*([^,)\s]+)/);
    const lenMatch = body.match(/track_len\s*=\s*([^,)\s]+)/);
    const trackY = tyMatch ? num(tyMatch[1], 0) : 0;
    const baseZ = bzMatch ? num(bzMatch[1], scope.base_h ?? 5.8) : scope.base_h ?? 5.8;
    const trackLen = lenMatch ? num(lenMatch[1], 102) : 102;
    targets.push({
      kind: "slider",
      x: tx,
      y: ty + trackY,
      z: tz + baseZ,
      travel: Math.min(20, Math.max(8, trackLen * 0.16)),
    });
  }

  // 4. Parse Archimedes buoyancy float sight-tube (gauge_tube_d)
  if ("gauge_tube_d" in scope || code.includes("gauge_tube_d")) {
    const rOut = scope.r_out ?? (scope.pod_d ? scope.pod_d * 0.5 : 44.0);
    targets.push({
      kind: "float",
      x: rOut,
      y: 0,
      z: 6.0,
      stroke: 11.0,
    });
  }

  // 5. Parse tipping-bucket rocker chamber (bucket_l / sp02)
  if ("bucket_l" in scope || code.includes("bucket_cy")) {
    targets.push({
      kind: "rocker",
      x: 14.0,
      y: 0.0,
      z: (scope.base_h ?? 5.8) + 2.5,
      swingDeg: 16,
    });
  }

  // 6. Parse Tier-2 composite rotary dial pairs: mech_rotary_click_dial_pair / mech_superformula_dial_pair(...)
  const dialPairRe = /mech_(?:rotary_click|superformula)_dial_pair\s*\(([\s\S]*?)\)\s*;/g;
  for (const m of code.matchAll(dialPairRe)) {
    const body = m[1] || "";
    const dpMatch = body.match(/dial_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const rpMatch = body.match(/rotor_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const spMatch = body.match(/sprue_p1\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const bzMatch = body.match(/base_z\s*=\s*([^,)\s]+)/);
    const wrMatch = body.match(/wheel_r\s*=\s*([^,)\s]+)/);
    const dx = dpMatch ? num(dpMatch[1], 0) : 0;
    const dy = dpMatch ? num(dpMatch[2], 0) : 0;
    const rx = rpMatch ? num(rpMatch[1], 66) : 66;
    const ry = rpMatch ? num(rpMatch[2], 0) : 0;
    const sx = spMatch ? num(spMatch[1], 44) : 44;
    const sy = spMatch ? num(spMatch[2], 0) : 0;
    const baseZ = bzMatch ? num(bzMatch[1], scope.base_h ?? 6.2) : scope.base_h ?? 6.2;
    const wheelR = wrMatch ? num(wrMatch[1], 16) : 16;
    const dirX = rx - sx;
    const dirY = ry - sy;
    const dirLen = Math.max(0.001, Math.hypot(dirX, dirY));
    const p2x = rx - (dirX / dirLen) * (wheelR - 1.2);
    const p2y = ry - (dirY / dirLen) * (wheelR - 1.2);
    sprues.push({ p1: [sx, sy], p2: [p2x, p2y], w: 2.6, h: 1.0 });
    printOrigins.push([rx, ry]);
    targets.push({
      kind: "rotary",
      x: dx,
      y: dy,
      z: baseZ,
      rpm: 20,
    });
  }

  // 7. Parse Tier-2 composite captive slider pairs: mech_captive_slider_pair(...)
  const sliderPairRe = /mech_captive_slider_pair\s*\(([\s\S]*?)\)\s*;/g;
  for (const m of code.matchAll(sliderPairRe)) {
    const body = m[1] || "";
    const tpMatch = body.match(/track_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const shpMatch = body.match(/shutter_pos\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const spMatch = body.match(/sprue_p1\s*=\s*\[\s*([^,\]]+)\s*,\s*([^\]]+)\s*\]/);
    const bzMatch = body.match(/base_z\s*=\s*([^,)\s]+)/);
    const rlMatch = body.match(/rail_len\s*=\s*([^,)\s]+)/);
    const ryMatch = body.match(/rail_y\s*=\s*([^,)\s]+)/);
    const tx = tpMatch ? num(tpMatch[1], 0) : 0;
    const ty = tpMatch ? num(tpMatch[2], 0) : 0;
    const shx = shpMatch ? num(shpMatch[1], 0) : 0;
    const shy = shpMatch ? num(shpMatch[2], 44) : 44;
    const sx = spMatch ? num(spMatch[1], 0) : 0;
    const sy = spMatch ? num(spMatch[2], 24) : 24;
    const baseZ = bzMatch ? num(bzMatch[1], scope.base_h ?? 5.0) : scope.base_h ?? 5.0;
    const railLen = rlMatch ? num(rlMatch[1], 56) : 56;
    const railY = ryMatch ? num(ryMatch[1], 14) : 14;
    const shHalf = Math.max(6, railY - 2.5);
    const dirX = shx - sx;
    const dirY = shy - sy;
    const dirLen = Math.max(0.001, Math.hypot(dirX, dirY));
    const p2x = shx - (dirX / dirLen) * (shHalf - 1.0);
    const p2y = shy - (dirY / dirLen) * (shHalf - 1.0);
    sprues.push({ p1: [sx, sy], p2: [p2x, p2y], w: 2.6, h: 1.0 });
    printOrigins.push([shx, shy]);
    targets.push({
      kind: "slider",
      x: tx,
      y: ty,
      z: baseZ,
      travel: Math.min(20, Math.max(8, railLen * 0.22)),
    });
  }

  // 8. Parse Z=0 Cherry MX keycap bank sprues: io_cherry_mx_keycap_bank_z0(...)
  const keycapBankRe = /io_cherry_mx_keycap_bank_z0\s*\(([\s\S]*?)\)\s*;/g;
  for (const m of code.matchAll(keycapBankRe)) {
    const body = m[1] || "";
    const cntMatch = body.match(/count\s*=\s*([^,)\s]+)/);
    const cxMatch = body.match(/cap_x\s*=\s*([^,)\s]+)/);
    const syMatch = body.match(/start_y\s*=\s*([^,)\s]+)/);
    const pyMatch = body.match(/pitch_y\s*=\s*([^,)\s]+)/);
    const sfxMatch = body.match(/sprue_from_x\s*=\s*([^,)\s]+)/);
    if (sfxMatch) {
      const count = Math.max(1, Math.round(cntMatch ? num(cntMatch[1], 2) : 2));
      const capX = cxMatch ? num(cxMatch[1], 56) : 56;
      const startY = syMatch ? num(syMatch[1], 0) : 0;
      const pitchY = pyMatch ? num(pyMatch[1], 21) : 21;
      const sprueFromX = num(sfxMatch[1], 38);
      const sSign = capX >= sprueFromX ? -1 : 1;
      for (let i = 0; i < count; i++) {
        const cy = startY - i * pitchY;
        sprues.push({
          p1: [sprueFromX, cy],
          p2: [capX + sSign * 7.8, cy],
          w: 2.5,
          h: 1.0,
        });
      }
    }
  }

  return { sprues, targets, printOrigins, scope };
}

/**
 * Check if an OpenSCAD XY point (px, py) at height pz lies inside any
 * `st_breakaway_sprue` bridge corridor.
 */
function isPointInSprueCorridor(px, py, pz, sprues) {
  if (pz > 1.35) return false;
  for (const s of sprues) {
    const [x1, y1] = s.p1;
    const [x2, y2] = s.p2;
    const dx = x2 - x1;
    const dy = y2 - y1;
    const lenSq = dx * dx + dy * dy;
    if (lenSq < 1e-4) continue;
    const t = ((px - x1) * dx + (py - y1) * dy) / lenSq;
    if (t < -0.08 || t > 1.08) continue;
    const projX = x1 + t * dx;
    const projY = y1 + t * dy;
    const dist = Math.hypot(px - projX, py - projY);
    if (dist <= s.w * 0.85 + 0.6) {
      return true;
    }
  }
  return false;
}

/**
 * Split a flat triangle position array (in OpenSCAD coordinates: X right, Y back, Z up)
 * into { statorTris, sprueTris, movingParts } by snipping breakaway sprue triangles
 * and running Disjoint-Set connected-component clustering.
 */
export function splitMeshIntoAssemblyParts(scadPositions, scadCode = "") {
  const triCount = Math.floor((scadPositions?.length || 0) / 9);
  if (triCount === 0) {
    return { canAnimate: false, statorPositions: scadPositions, spruePositions: new Float32Array(0), movingParts: [] };
  }

  const { sprues, targets, printOrigins, scope } = extractScadAssemblyTargets(scadCode);

  const sprueMask = new Uint8Array(triCount);
  let sprueTriCount = 0;

  for (let t = 0; t < triCount; t++) {
    const b = t * 9;
    const z0 = scadPositions[b + 2];
    const z1 = scadPositions[b + 5];
    const z2 = scadPositions[b + 8];
    const maxZ = Math.max(z0, z1, z2);
    if (maxZ <= 1.35) {
      const cx = (scadPositions[b] + scadPositions[b + 3] + scadPositions[b + 6]) / 3;
      const cy = (scadPositions[b + 1] + scadPositions[b + 4] + scadPositions[b + 7]) / 3;
      if (sprues.length > 0 && isPointInSprueCorridor(cx, cy, maxZ, sprues)) {
        sprueMask[t] = 1;
        sprueTriCount++;
      }
    }
  }

  // Fallback corridor detection if sprues used local expressions not resolved by regex:
  // Any triangle with maxZ <= 1.15 whose vertices all lie at z <= 1.15 and within narrow bridge
  if (sprueTriCount === 0 && sprues.length === 0 && scadCode.includes("st_breakaway_sprue")) {
    for (let t = 0; t < triCount; t++) {
      const b = t * 9;
      const maxZ = Math.max(scadPositions[b + 2], scadPositions[b + 5], scadPositions[b + 8]);
      if (maxZ <= 1.08) {
        const minX = Math.min(scadPositions[b], scadPositions[b + 3], scadPositions[b + 6]);
        const maxX = Math.max(scadPositions[b], scadPositions[b + 3], scadPositions[b + 6]);
        const minY = Math.min(scadPositions[b + 1], scadPositions[b + 4], scadPositions[b + 7]);
        const maxY = Math.max(scadPositions[b + 1], scadPositions[b + 4], scadPositions[b + 7]);
        if (maxX - minX < 18 && maxY - minY < 18) {
          sprueMask[t] = 1;
          sprueTriCount++;
        }
      }
    }
  }

  // Disjoint-Set (Union-Find) over non-sprue triangles sharing 3D vertices
  const parent = new Int32Array(triCount);
  for (let i = 0; i < triCount; i++) parent[i] = i;

  function find(i) {
    let root = i;
    while (parent[root] !== root) root = parent[root];
    let cur = i;
    while (cur !== root) {
      const nxt = parent[cur];
      parent[cur] = root;
      cur = nxt;
    }
    return root;
  }

  function union(a, b) {
    const ra = find(a);
    const rb = find(b);
    if (ra !== rb) parent[rb] = ra;
  }

  const vertMap = new Map();
  for (let t = 0; t < triCount; t++) {
    if (sprueMask[t]) continue;
    const b = t * 9;
    for (let v = 0; v < 3; v++) {
      const vx = Math.round(scadPositions[b + v * 3] * 50);
      const vy = Math.round(scadPositions[b + v * 3 + 1] * 50);
      const vz = Math.round(scadPositions[b + v * 3 + 2] * 50);
      const key = `${vx},${vy},${vz}`;
      const prev = vertMap.get(key);
      if (prev !== undefined) {
        union(t, prev);
      } else {
        vertMap.set(key, t);
      }
    }
  }

  // Group triangles by connected component root
  const shellGroups = new Map();
  for (let t = 0; t < triCount; t++) {
    if (sprueMask[t]) continue;
    const r = find(t);
    let list = shellGroups.get(r);
    if (!list) {
      list = [];
      shellGroups.set(r, list);
    }
    list.push(t);
  }

  // Filter out tiny stray sliver groups (< 8 triangles) into stator
  const majorShells = [];
  const minorTris = [];
  for (const tris of shellGroups.values()) {
    if (tris.length < 8) {
      minorTris.push(...tris);
      continue;
    }
    let minX = Infinity, maxX = -Infinity;
    let minY = Infinity, maxY = -Infinity;
    let minZ = Infinity, maxZ = -Infinity;
    for (const t of tris) {
      const b = t * 9;
      for (let v = 0; v < 3; v++) {
        const x = scadPositions[b + v * 3];
        const y = scadPositions[b + v * 3 + 1];
        const z = scadPositions[b + v * 3 + 2];
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
        if (z < minZ) minZ = z;
        if (z > maxZ) maxZ = z;
      }
    }
    const cx = (minX + maxX) * 0.5;
    const cy = (minY + maxY) * 0.5;
    const spanXY = Math.max(maxX - minX, maxY - minY);
    const bboxVol = (maxX - minX) * (maxY - minY) * Math.max(1, maxZ - minZ);
    const distOrigin = Math.hypot(cx, cy);
    majorShells.push({
      tris,
      minX,
      maxX,
      minY,
      maxY,
      minZ,
      maxZ,
      cx,
      cy,
      spanXY,
      heightZ: maxZ - minZ,
      bboxVol,
      distOrigin,
    });
  }

  if (majorShells.length < 2) {
    return {
      canAnimate: false,
      statorPositions: scadPositions,
      spruePositions: new Float32Array(0),
      movingParts: [],
    };
  }

  // Pick Stator (Part A): shell closest to (0, 0) with substantial footprint/volume
  majorShells.sort((a, b) => {
    const scoreA = a.bboxVol / (1 + a.distOrigin * 0.15);
    const scoreB = b.bboxVol / (1 + b.distOrigin * 0.15);
    return scoreB - scoreA;
  });

  const statorShell = majorShells[0];
  const movingShells = majorShells.slice(1);

  // Guard: on a true Z=0 print plate, moving shells rest on Z=0 (minZ <= 1.2 mm).
  // If an already-assembled STL (with 0 sprues and elevated parts at Z > 1.5 mm) was passed, do not mangle it.
  if (sprueTriCount === 0 && movingShells.some((s) => s.minZ > 1.5)) {
    return {
      canAnimate: false,
      statorPositions: scadPositions,
      spruePositions: new Float32Array(0),
      movingParts: [],
    };
  }

  function extractTriArray(triIndices) {
    const out = new Float32Array(triIndices.length * 9);
    let ptr = 0;
    for (const t of triIndices) {
      const b = t * 9;
      for (let k = 0; k < 9; k++) {
        out[ptr++] = scadPositions[b + k];
      }
    }
    return out;
  }

  const sprueIndices = [];
  for (let t = 0; t < triCount; t++) {
    if (sprueMask[t]) sprueIndices.push(t);
  }

  const statorPositions = extractTriArray([...statorShell.tris, ...minorTris]);
  const spruePositions = extractTriArray(sprueIndices);

  // Special-case exact 6-part coupled cam-escapement & double-pendulum kinematics for Perunthachan Bridge Automaton:
  if (scadCode.includes("pbsd_auto_rocker_linkage") && movingShells.length >= 4) {
    const pumpX = scope["pump_pos[0]"] ?? -15.4;
    const pumpY = scope["pump_pos[1]"] ?? -7.5;
    const sonX = scope["son_pos[0]"] ?? 15.4;
    const sonY = scope["son_pos[1]"] ?? -7.5;
    const rockerPivotY = scope.rocker_pivot_y ?? 3.8;
    const rockerPivotZ = scope.rocker_pivot_z ?? 20.0;
    const bridgeY = scope.bridge_y ?? 14.5;
    const bridgeDeckZ = scope.bridge_deck_z ?? 22.4;
    const sonDeckZ = scope.son_deck_z ?? 22.4;

    const pbsdSpecs = [
      {
        id: "part_e_cam_rocker",
        label: "Part [E] Cam Rocker",
        kind: "pbsd_rocker",
        printOrigin: [scope["rocker_print_pos[0]"] ?? -10.0, scope["rocker_print_pos[1]"] ?? -51.0],
        toScad: [0.0, rockerPivotY, rockerPivotZ - 2.0],
        rockerPivot: [0.0, rockerPivotY, rockerPivotZ],
        baseRotZ: 0,
        liftHeightMm: 22.0,
        asmWindow: [0.40, 0.51],
        colorHex: 0xd97706,
      },
      {
        id: "part_b_spitting_doll",
        label: "Part [B] Perunthachan Spitter",
        kind: "pbsd_spitter",
        printOrigin: [scope["spitter_print_pos[0]"] ?? -36.0, scope["spitter_print_pos[1]"] ?? 48.5],
        toScad: [pumpX, pumpY, 6.80],
        baseRotZ: 0,
        liftHeightMm: 36.0,
        asmWindow: [0.49, 0.61],
        colorHex: 0xf59e0b,
      },
      {
        id: "part_c_sons_slapping_doll",
        label: "Part [C] Son Counter-Doll",
        kind: "pbsd_son",
        printOrigin: [scope["son_print_pos[0]"] ?? 0.0, scope["son_print_pos[1]"] ?? 47.5],
        toScad: [sonX, sonY, sonDeckZ + 0.45],
        baseRotZ: 58.0,
        liftHeightMm: 24.0,
        asmWindow: [0.58, 0.67],
        colorHex: 0x0d9488,
      },
      {
        id: "part_f_whip_arm",
        label: "Part [F] Free Whip Arm",
        kind: "pbsd_whip_arm",
        printOrigin: [scope["whip_arm_print_pos[0]"] ?? 34.0, scope["whip_arm_print_pos[1]"] ?? -47.0],
        toScad: [sonX + 8.8, sonY + 2.2, sonDeckZ + 0.45 + 15.85],
        sonBase: [sonX, sonY, sonDeckZ + 0.45],
        shoulderOffset: [8.8, 2.2, 15.85],
        baseRotZ: 90.0, // Printed with rotate([0, 0, -90]); +90 restores native +Y forearm axis
        liftHeightMm: 16.0,
        asmWindow: [0.64, 0.71],
        colorHex: 0x2dd4bf,
      },
      {
        id: "part_d_traveler_slider",
        label: "Part [D] Bridge Traveler",
        kind: "pbsd_traveler",
        printOrigin: [scope["traveler_print_pos[0]"] ?? 36.0, scope["traveler_print_pos[1]"] ?? 50.0],
        toScad: [-28.0, bridgeY, bridgeDeckZ + 0.05],
        baseRotZ: -90.0, // Printed with rotate([0, 0, 90]); -90 restores +X bridge walking direction
        liftHeightMm: 20.0,
        asmWindow: [0.68, 0.75],
        colorHex: 0xef4444,
      },
    ];

    const usedShells = new Set();
    const pbsdParts = [];
    for (const spec of pbsdSpecs) {
      let bestShellIdx = -1;
      let bestDist = Infinity;
      for (let si = 0; si < movingShells.length; si++) {
        if (usedShells.has(si)) continue;
        const sh = movingShells[si];
        const d = Math.hypot(sh.cx - spec.printOrigin[0], sh.cy - spec.printOrigin[1]);
        if (d < bestDist) {
          bestDist = d;
          bestShellIdx = si;
        }
      }
      if (bestShellIdx < 0) continue;
      usedShells.add(bestShellIdx);
      const shell = movingShells[bestShellIdx];
      const [pivotX, pivotY] = spec.printOrigin;
      const localPositions = extractTriArray(shell.tris);
      for (let i = 0; i < localPositions.length; i += 3) {
        localPositions[i] -= pivotX;
        localPositions[i + 1] -= pivotY;
      }
      pbsdParts.push({
        ...spec,
        fromScad: [pivotX, pivotY, 0],
        localPositions,
      });
    }

    return {
      canAnimate: pbsdParts.length > 0,
      isPerunthachan: true,
      partCount: 1 + pbsdParts.length,
      statorPositions,
      spruePositions,
      movingParts: pbsdParts,
    };
  }

  // Match each moving shell to its best target on Part A
  const usedTargets = new Set();
  const movingParts = movingShells.map((shell, idx) => {
    // Determine if shell looks like a tall thin float, a rectangular slider, or a circular rotor
    const aspectXY = (shell.maxX - shell.minX) / Math.max(1, shell.maxY - shell.minY);
    const isTallFloat = shell.heightZ > 32 && shell.spanXY < 24;
    const isRectSlider = (aspectXY > 1.7 || aspectXY < 0.58) && shell.heightZ < 28;

    let matchedTarget = null;
    let bestScore = Infinity;

    for (let ti = 0; ti < targets.length; ti++) {
      if (usedTargets.has(ti)) continue;
      const cand = targets[ti];
      let penalty = Math.hypot(shell.cx - cand.x, shell.cy - cand.y);
      if (isTallFloat && cand.kind !== "float") penalty += 500;
      if (!isTallFloat && cand.kind === "float") penalty += 500;
      if (isRectSlider && cand.kind === "slider") penalty -= 80;
      if (!isRectSlider && cand.kind === "rotary") penalty -= 40;
      if (penalty < bestScore) {
        bestScore = penalty;
        matchedTarget = { ...cand, index: ti };
      }
    }

    if (matchedTarget) {
      usedTargets.add(matchedTarget.index);
    } else {
      // Fallback target: center of stator Part A at top deck or base_h
      const fallbackZ = scope.base_h ?? Math.min(statorShell.maxZ - 2.0, 5.8);
      matchedTarget = {
        kind: isRectSlider ? "slider" : "rotary",
        x: statorShell.cx,
        y: statorShell.cy,
        z: Math.max(3.0, fallbackZ),
        rpm: 18,
        travel: 12,
      };
    }

    // Resolve true local pivot origin (pivotX, pivotY) from explicit Z=0 translate([ox, oy, 0]) if within shell bounds,
    // so 3-pawl rotors ([0, 120, 240] deg) and asymmetric tapered sliders seat coaxially without eccentricity.
    let pivotX = shell.cx;
    let pivotY = shell.cy;
    let bestOriginDist = 12.5;
    for (const [ox, oy] of printOrigins) {
      if (ox >= shell.minX && ox <= shell.maxX && oy >= shell.minY && oy <= shell.maxY) {
        const d = Math.hypot(ox - shell.cx, oy - shell.cy);
        if (d < bestOriginDist) {
          bestOriginDist = d;
          pivotX = ox;
          pivotY = oy;
        }
      }
    }

    const localPositions = extractTriArray(shell.tris);
    for (let i = 0; i < localPositions.length; i += 3) {
      localPositions[i] -= pivotX;
      localPositions[i + 1] -= pivotY;
    }

    // Determine if a rotated shutter plate (like au01 Part C rotated 90 deg on print plate) needs 90 deg alignment
    const needsRot90 =
      matchedTarget.kind === "slider" &&
      shell.maxY - shell.minY > (shell.maxX - shell.minX) * 1.45;

    return {
      id: `part_${idx + 2}`,
      label: `Part ${String.fromCharCode(66 + idx)}`,
      kind: matchedTarget.kind,
      fromScad: [pivotX, pivotY, 0],
      toScad: [matchedTarget.x, matchedTarget.y, matchedTarget.z],
      liftHeightMm: Math.max(22, statorShell.maxZ + 14 - matchedTarget.z),
      needsRot90,
      rpm: matchedTarget.rpm ?? 20,
      travel: matchedTarget.travel ?? 12,
      stroke: matchedTarget.stroke ?? 10,
      swingDeg: matchedTarget.swingDeg ?? 16,
      localPositions,
    };
  });

  return {
    canAnimate: movingParts.length > 0,
    partCount: 1 + movingParts.length,
    statorPositions,
    spruePositions,
    movingParts,
  };
}

function smoothstep(edge0, edge1, x) {
  const t = Math.max(0, Math.min(1, (x - edge0) / Math.max(1e-6, edge1 - edge0)));
  return t * t * (3 - 2 * t);
}

/**
 * Evaluate the 4-stage assembly & live mechanism pose for each moving part at
 * slider progress `progressPct` (0..100) and animation clock `clockSec`.
 */
export function evaluateAssemblyTimeline(movingParts = [], progressPct = 0, clockSec = 0) {
  const p = Math.max(0, Math.min(100, Number(progressPct) || 0)) / 100;

  // Dedicated 6-Part Sequenced Assembly ([A -> E -> B -> F -> C -> D]) & Coupled Multi-Physics Timeline
  // for Perunthachan Bridge Water-Spitting & Son's Centrifugal Whip-Slapping Automaton:
  if (movingParts.some((pt) => typeof pt.kind === "string" && pt.kind.startsWith("pbsd_"))) {
    const sprueVisible = p < 0.08;
    let stageLabel = "1. Print Plate (Z=0 · Snip 5 Sprues)";
    if (p >= 0.75) {
      stageLabel = "4. Live Action: Mid-Span Cam Snap → Spit & Whip-Slap!";
    } else if (p >= 0.67) {
      stageLabel = "3d. Slide Traveler [D ➔] into 45° Bridge Rails";
    } else if (p >= 0.58) {
      stageLabel = "3c. Snap Son [C] & Whip Arm [F] → Post [C]";
    } else if (p >= 0.49) {
      stageLabel = "3b. Bayonet-Lock Spitter [B] → Blind Barrel [B]";
    } else if (p >= 0.40) {
      stageLabel = "3a. Drop Cam Rocker [E] → Pivot Saddle [E]";
    } else if (p >= 0.15) {
      stageLabel = "2. Exploded View ([A..F] Lifted & Aligned)";
    }

    // Coupled contraption cycle progress `cyc` in [0, 1):
    // - While scrubbing p in [0.75..0.995), dragging the slider manually scrubs the bridge crossing & mid-span snap!
    // - At p >= 0.995 with clockSec > 0, live playback continuously cycles the bridge crossing, spit & whip-slap!
    const isLivePlay = p >= 0.995 && clockSec > 0;
    const cyc = isLivePlay
      ? (0.10 + clockSec * 0.24) % 1.0
      : p > 0.75
        ? Math.max(0, Math.min(0.999, (p - 0.75) / 0.25))
        : 0.0;
    const motionBlend = smoothstep(0.75, 0.80, p);

    const crossIn = smoothstep(0.0, 0.84, cyc);
    const crossReturn = smoothstep(0.90, 1.0, cyc);
    const travelerX = -28.0 + crossIn * (1 - crossReturn) * 52.0 * motionBlend;

    const cockApproach = smoothstep(0.04, 0.45, cyc);
    const cliffSnap = smoothstep(0.45, 0.51, cyc);
    const cockT = Math.max(0, Math.min(1, cockApproach * (1 - cliffSnap))) * motionBlend;

    const rockerDeg = cockT * 24.5;
    const dollZ = 6.80 + cockT * 4.65;
    const sonRotDeg = 58.0 - cockT * 40.0;
    const whipFling = smoothstep(0.46, 0.54, cyc) * (1 - smoothstep(0.84, 0.94, cyc)) * motionBlend;
    const whipRotDeg = -18.0 * cockT + whipFling * 32.0;

    const jetAttack = smoothstep(0.45, 0.50, cyc);
    const jetDecay = 1 - smoothstep(0.65, 0.76, cyc);
    const jetIntensity = p >= 0.75 ? Math.max(0, Math.min(1, jetAttack * jetDecay * motionBlend)) : 0;

    const poses = movingParts.map((part) => {
      const [fx, fy, fz] = part.fromScad;
      const [tx, ty, tz] = part.toScad;
      const hoverZ = tz + (part.liftHeightMm || 22.0);
      const [w0, w1] = part.asmWindow || [0.45, 0.70];

      // Seated pose at start of Phase 4 (before live cyc offsets)
      const sRadSeated = (58.0 * Math.PI) / 180;
      const seatedX =
        part.kind === "pbsd_whip_arm"
          ? (part.sonBase?.[0] ?? 15.4) + 8.8 * Math.cos(sRadSeated) - 2.2 * Math.sin(sRadSeated)
          : tx;
      const seatedY =
        part.kind === "pbsd_whip_arm"
          ? (part.sonBase?.[1] ?? -7.5) + 8.8 * Math.sin(sRadSeated) + 2.2 * Math.cos(sRadSeated)
          : ty;
      const seatedZ = tz;
      const seatedRotZ =
        part.kind === "pbsd_whip_arm"
          ? 90.0 + 58.0
          : part.kind === "pbsd_son"
            ? 58.0
            : part.kind === "pbsd_traveler"
              ? -90.0
              : 0.0;

      if (p <= 0.15) {
        const u = smoothstep(0.05, 0.15, p);
        return {
          id: part.id,
          scadPos: [fx, fy, fz + u * 6.0],
          rotZDeg: 0,
          tiltXDeg: 0,
        };
      }

      if (p <= 0.40) {
        const u = smoothstep(0.15, 0.40, p);
        const preRotZ = part.kind === "pbsd_spitter" ? 90.0 * u : seatedRotZ * u;
        const preX = part.kind === "pbsd_traveler" ? fx + (-31.0 - fx) * u : fx + (seatedX - fx) * u;
        return {
          id: part.id,
          scadPos: [
            preX,
            fy + (seatedY - fy) * u,
            fz + 6.0 + (hoverZ - (fz + 6.0)) * u,
          ],
          rotZDeg: preRotZ,
          tiltXDeg: 0,
        };
      }

      if (p < 0.75) {
        if (part.kind === "pbsd_spitter") {
          // Bayonet Drop-and-Twist: drop at +90 deg sideways during [w0..w0+0.7*(w1-w0)], then twist +90 -> 0 deg!
          const wDropEnd = w0 + (w1 - w0) * 0.68;
          const uDrop = smoothstep(w0, wDropEnd, p);
          const uTwist = smoothstep(wDropEnd, w1, p);
          return {
            id: part.id,
            scadPos: [seatedX, seatedY, hoverZ + (seatedZ - hoverZ) * uDrop],
            rotZDeg: 90.0 * (1 - uTwist),
            tiltXDeg: 0,
          };
        }
        if (part.kind === "pbsd_traveler") {
          const wDropEnd = w0 + (w1 - w0) * 0.65;
          const uDrop = smoothstep(w0, wDropEnd, p);
          const uSlide = smoothstep(wDropEnd, w1, p);
          return {
            id: part.id,
            scadPos: [
              -31.0 + (-28.0 - -31.0) * uSlide,
              seatedY,
              hoverZ + (seatedZ - hoverZ) * uDrop,
            ],
            rotZDeg: -90.0,
            tiltXDeg: 0,
          };
        }
        const uSeat = smoothstep(w0, w1, p);
        return {
          id: part.id,
          scadPos: [seatedX, seatedY, hoverZ + (seatedZ - hoverZ) * uSeat],
          rotZDeg: seatedRotZ,
          tiltXDeg: 0,
        };
      }

      // Phase 4 (p >= 0.75): Coupled Multi-Physics Action
      if (part.kind === "pbsd_rocker") {
        const aRad = (-rockerDeg * Math.PI) / 180;
        const [px, py, pz] = part.rockerPivot || [0.0, 3.8, 20.0];
        return {
          id: part.id,
          scadPos: [px, py + 2.0 * Math.sin(aRad), pz - 2.0 * Math.cos(aRad)],
          rotZDeg: 0,
          tiltXDeg: -rockerDeg,
        };
      }
      if (part.kind === "pbsd_spitter") {
        return {
          id: part.id,
          scadPos: [tx, ty, dollZ],
          rotZDeg: 0,
          tiltXDeg: 0,
        };
      }
      if (part.kind === "pbsd_son") {
        return {
          id: part.id,
          scadPos: [tx, ty, tz],
          rotZDeg: sonRotDeg,
          tiltXDeg: 0,
        };
      }
      if (part.kind === "pbsd_whip_arm") {
        const sRad = (sonRotDeg * Math.PI) / 180;
        const [sbx, sby, sbz] = part.sonBase || [15.4, -7.5, 22.85];
        const [sox, soy, soz] = part.shoulderOffset || [8.8, 2.2, 15.85];
        return {
          id: part.id,
          scadPos: [
            sbx + sox * Math.cos(sRad) - soy * Math.sin(sRad),
            sby + sox * Math.sin(sRad) + soy * Math.cos(sRad),
            sbz + soz,
          ],
          rotZDeg: 90.0 + sonRotDeg + whipRotDeg,
          tiltXDeg: 0,
        };
      }
      // pbsd_traveler
      return {
        id: part.id,
        scadPos: [travelerX, ty, tz],
        rotZDeg: -90.0,
        tiltXDeg: 0,
      };
    });

    return {
      progressPct: Math.round(p * 100),
      stageLabel,
      sprueVisible,
      poses,
      waterJet: {
        active: jetIntensity > 0.05,
        intensity: jetIntensity,
        fromScad: [-14.0, -1.1, dollZ + 33.4],
        toScad: [travelerX, 13.7, 27.6],
      },
    };
  }

  let stageLabel = ASSEMBLY_STAGE_PRESETS.print_plate.label;
  if (p >= 0.75) {
    stageLabel = ASSEMBLY_STAGE_PRESETS.assembled.label;
  } else if (p >= 0.15) {
    stageLabel = ASSEMBLY_STAGE_PRESETS.exploded.label;
  }

  // Sprue visibility fades out as soon as assembly starts (p > 0.08)
  const sprueVisible = p < 0.08;

  const poses = movingParts.map((part, idx) => {
    const [fx, fy, fz] = part.fromScad;
    const [tx, ty, tz] = part.toScad;
    const peakZ = Math.max(tz + (part.liftHeightMm || 22), fz + 24);

    let x = fx;
    let y = fy;
    let z = fz;
    let rotZDeg = 0;
    let tiltXDeg = 0;

    if (p <= 0.15) {
      // Phase 1: Lift slightly off bed as sprue snips
      const u = smoothstep(0.05, 0.15, p);
      z = fz + u * 6.0;
    } else if (p <= 0.45) {
      // Phase 2: Lift & translate into Exploded CAD View directly above target
      const u = smoothstep(0.15, 0.45, p);
      x = fx + (tx - fx) * u;
      y = fy + (ty - fy) * u;
      z = fz + 6.0 + (peakZ - (fz + 6.0)) * u;
      if (part.needsRot90) {
        rotZDeg = -90 * u;
      }
    } else if (p <= 0.75) {
      // Phase 3: Coaxial Snap-Fit descent onto Part A's axle post / dovetail rail
      const u = smoothstep(0.45, 0.75, p);
      x = tx;
      y = ty;
      z = peakZ + (tz - peakZ) * u;
      if (part.needsRot90) {
        rotZDeg = -90;
      }
    } else {
      // Phase 4: Seated in Final Assembly + Live Functional Mechanism Motion
      const motionBlend = smoothstep(0.75, 0.92, p);
      x = tx;
      y = ty;
      z = tz;
      if (part.needsRot90) {
        rotZDeg = -90;
      }

      const phaseOffset = idx * 0.85;
      if (part.kind === "rotary") {
        // Smooth stepped click-detent rotary motion
        const rawAngle = (clockSec * (part.rpm || 20) * 6 + phaseOffset * 40) % 360;
        rotZDeg += rawAngle * motionBlend;
      } else if (part.kind === "slider") {
        const dx = Math.sin(clockSec * 2.4 + phaseOffset) * (part.travel || 12) * motionBlend;
        x += dx;
      } else if (part.kind === "float") {
        const dz = (0.5 + 0.5 * Math.sin(clockSec * 2.0 + phaseOffset)) * (part.stroke || 10) * motionBlend;
        z += dz;
      } else if (part.kind === "rocker") {
        tiltXDeg = Math.sin(clockSec * 2.8 + phaseOffset) * (part.swingDeg || 15) * motionBlend;
      }
    }

    return {
      id: part.id,
      scadPos: [x, y, z],
      rotZDeg,
      tiltXDeg,
    };
  });

  return {
    progressPct: Math.round(p * 100),
    stageLabel,
    sprueVisible,
    poses,
  };
}

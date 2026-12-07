/**
 * Triangle-mesh → human-readable OpenSCAD geometry (`mesh-to-scad-primitives.js`).
 *
 * A 3MF only stores triangles, so a literal conversion is an unreadable
 * `polyhedron()` dump. This module recovers the modelling intent shell by
 * shell instead:
 *
 *   - right prisms along X, Y, or Z  → `cube()`, `cylinder()`, or
 *     `linear_extrude()` of a 2D profile built from `square()`, `circle()`,
 *     and `polygon()` with holes expressed as `difference()`;
 *   - regular-polygon frustums/cones → `cylinder(r1 =, r2 =)`;
 *   - inside-out shells nested in a solid → `difference()` cavities;
 *   - anything else                    → a `polyhedron()` whose coplanar
 *     triangles are merged back into polygon faces, with the bulky point and
 *     face lists moved into data functions at the bottom of the file.
 *
 * Every recogniser is validated against the shell's enclosed volume before it
 * is accepted, so recognised output is geometrically faithful, not a guess.
 *
 * Orientation: 3MF triangles are counter-clockwise viewed from outside; OpenSCAD
 * `polyhedron()` faces are clockwise viewed from outside.
 */

const REL_TOL = 1e-4;

// ---------------------------------------------------------------------------
// Small vector helpers
// ---------------------------------------------------------------------------

function sub(a, b) {
  return [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
}

function cross(a, b) {
  return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
}

function dot(a, b) {
  return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

function norm(a) {
  return Math.hypot(a[0], a[1], a[2]);
}

function triNormal(points, tri) {
  const p0 = points[tri[0]];
  return cross(sub(points[tri[1]], p0), sub(points[tri[2]], p0));
}

export function signedVolume(points, tris) {
  let volume = 0;
  for (const [a, b, c] of tris) {
    volume += dot(points[a], cross(points[b], points[c])) / 6;
  }
  return volume;
}

function boundsOf(points, indices) {
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  for (const i of indices) {
    const p = points[i];
    for (let k = 0; k < 3; k += 1) {
      if (p[k] < min[k]) min[k] = p[k];
      if (p[k] > max[k]) max[k] = p[k];
    }
  }
  return { min, max };
}

function shellVertexIndices(tris) {
  const set = new Set();
  for (const t of tris) {
    set.add(t[0]);
    set.add(t[1]);
    set.add(t[2]);
  }
  return Array.from(set);
}

// ---------------------------------------------------------------------------
// Mesh preparation: weld duplicate vertices and split into connected shells
// ---------------------------------------------------------------------------

/**
 * Merge vertices that share coordinates (to 1e-6 mm) and drop triangles that
 * collapse. `triSource[i]` keeps the original triangle index for materials.
 */
export function weldMesh(flatVertices, triIndices, scale = 1) {
  const keyToIndex = new Map();
  const remap = new Int32Array(Math.floor(flatVertices.length / 3));
  const points = [];
  for (let v = 0; v < remap.length; v += 1) {
    const x = flatVertices[v * 3] * scale;
    const y = flatVertices[v * 3 + 1] * scale;
    const z = flatVertices[v * 3 + 2] * scale;
    const key = `${x.toFixed(6)},${y.toFixed(6)},${z.toFixed(6)}`;
    let index = keyToIndex.get(key);
    if (index === undefined) {
      index = points.length;
      points.push([x, y, z]);
      keyToIndex.set(key, index);
    }
    remap[v] = index;
  }
  const tris = [];
  const triSource = [];
  for (let t = 0; t * 3 + 2 < triIndices.length; t += 1) {
    const a = remap[triIndices[t * 3]];
    const b = remap[triIndices[t * 3 + 1]];
    const c = remap[triIndices[t * 3 + 2]];
    if (a === undefined || b === undefined || c === undefined) continue;
    if (a === b || b === c || a === c) continue;
    tris.push([a, b, c]);
    triSource.push(t);
  }
  return { points, tris, triSource };
}

/** Group triangles into edge/vertex-connected shells. */
export function splitShells(pointCount, tris) {
  const parent = new Int32Array(pointCount);
  for (let i = 0; i < pointCount; i += 1) parent[i] = i;
  const find = (i) => {
    while (parent[i] !== i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  };
  const unite = (a, b) => {
    const ra = find(a);
    const rb = find(b);
    if (ra !== rb) parent[ra] = rb;
  };
  for (const [a, b, c] of tris) {
    unite(a, b);
    unite(b, c);
  }
  const shells = new Map();
  tris.forEach((tri, index) => {
    const root = find(tri[0]);
    if (!shells.has(root)) shells.set(root, []);
    shells.get(root).push(index);
  });
  return Array.from(shells.values());
}

// ---------------------------------------------------------------------------
// Boundary loops of a set of triangles (shared by prisms and face merging)
// ---------------------------------------------------------------------------

/**
 * Directed boundary loops of a triangle patch, following the triangles'
 * winding. Returns `null` when the boundary pinches (a vertex with two
 * outgoing boundary edges) since that cannot be expressed as simple polygons.
 */
function boundaryLoops(tris) {
  const directed = new Map();
  for (const [a, b, c] of tris) {
    for (const [u, v] of [
      [a, b],
      [b, c],
      [c, a],
    ]) {
      const key = `${u},${v}`;
      directed.set(key, (directed.get(key) || 0) + 1);
    }
  }
  const next = new Map();
  for (const [key, count] of directed.entries()) {
    const [u, v] = key.split(",").map(Number);
    const reverse = directed.get(`${v},${u}`) || 0;
    if (count - reverse <= 0) continue;
    if (count - reverse > 1 || next.has(u)) return null;
    next.set(u, v);
  }
  const loops = [];
  const used = new Set();
  for (const start of next.keys()) {
    if (used.has(start)) continue;
    const loop = [];
    let current = start;
    while (!used.has(current)) {
      used.add(current);
      loop.push(current);
      current = next.get(current);
      if (current === undefined) return null;
    }
    if (current !== start) return null;
    loops.push(loop);
  }
  return loops;
}

// ---------------------------------------------------------------------------
// 2D loop analysis
// ---------------------------------------------------------------------------

function signedArea2d(loop) {
  let area = 0;
  for (let i = 0; i < loop.length; i += 1) {
    const [x0, y0] = loop[i];
    const [x1, y1] = loop[(i + 1) % loop.length];
    area += x0 * y1 - x1 * y0;
  }
  return area / 2;
}

function removeCollinear2d(loop, tol) {
  let pts = loop.slice();
  let changed = true;
  while (changed && pts.length > 3) {
    changed = false;
    for (let i = 0; i < pts.length && pts.length > 3; i += 1) {
      const prev = pts[(i - 1 + pts.length) % pts.length];
      const cur = pts[i];
      const nxt = pts[(i + 1) % pts.length];
      const ax = cur[0] - prev[0];
      const ay = cur[1] - prev[1];
      const bx = nxt[0] - cur[0];
      const by = nxt[1] - cur[1];
      const len = Math.hypot(bx, by) + Math.hypot(ax, ay);
      const crossZ = ax * by - ay * bx;
      if (Math.abs(crossZ) <= tol * len && ax * bx + ay * by >= 0) {
        pts.splice(i, 1);
        i -= 1;
        changed = true;
      }
    }
  }
  return pts;
}

function pointInLoop(pt, loop) {
  let inside = false;
  for (let i = 0, j = loop.length - 1; i < loop.length; j = i, i += 1) {
    const [xi, yi] = loop[i];
    const [xj, yj] = loop[j];
    if (yi > pt[1] !== yj > pt[1] && pt[0] < ((xj - xi) * (pt[1] - yi)) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}

function snapAngle(deg) {
  const r = Math.round(deg * 1e4) / 1e4;
  return Math.abs(r) < 1e-6 ? 0 : r;
}

function convexHull2d(pts) {
  const sorted = pts.slice().sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  const crossO = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
  const lower = [];
  for (const p of sorted) {
    while (lower.length >= 2 && crossO(lower[lower.length - 2], lower[lower.length - 1], p) <= 1e-12) lower.pop();
    lower.push(p);
  }
  const upper = [];
  for (let i = sorted.length - 1; i >= 0; i -= 1) {
    const p = sorted[i];
    while (upper.length >= 2 && crossO(upper[upper.length - 2], upper[upper.length - 1], p) <= 1e-12) upper.pop();
    upper.push(p);
  }
  return lower.slice(0, -1).concat(upper.slice(0, -1));
}

function circumcircle(a, b, c) {
  const d = 2 * (a[0] * (b[1] - c[1]) + b[0] * (c[1] - a[1]) + c[0] * (a[1] - b[1]));
  if (Math.abs(d) < 1e-12) return null;
  const a2 = a[0] * a[0] + a[1] * a[1];
  const b2 = b[0] * b[0] + b[1] * b[1];
  const c2 = c[0] * c[0] + c[1] * c[1];
  const ux = (a2 * (b[1] - c[1]) + b2 * (c[1] - a[1]) + c2 * (a[1] - b[1])) / d;
  const uy = (a2 * (c[0] - b[0]) + b2 * (a[0] - c[0]) + c2 * (b[0] - a[0])) / d;
  return { center: [ux, uy], r: Math.hypot(a[0] - ux, a[1] - uy) };
}

function circleVertices(center, r, n) {
  const out = [];
  for (let i = 0; i < n; i += 1) {
    const a = (2 * Math.PI * i) / n;
    out.push([center[0] + r * Math.cos(a), center[1] + r * Math.sin(a)]);
  }
  return out;
}

/**
 * Recognise a convex outline that is exactly `hull()` of OpenSCAD
 * `circle(r, $fn = n)` instances (slots, stadiums, rounded rectangles).
 * Candidate circles come from runs of co-circular vertices; the guess is only
 * accepted if regenerating the hull reproduces every vertex.
 */
function detectCircleHull(pts, tol) {
  const n = pts.length;
  if (n < 8) return null;
  let sign = 0;
  for (let i = 0; i < n; i += 1) {
    const a = pts[(i - 1 + n) % n];
    const b = pts[i];
    const c = pts[(i + 1) % n];
    const z = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0]);
    const sz = z > 0 ? 1 : -1;
    if (sign === 0) sign = sz;
    else if (sz !== sign) return null;
  }
  const fits = pts.map((p, i) => circumcircle(pts[(i - 1 + n) % n], p, pts[(i + 1) % n]));
  const close = (f, g) => {
    if (!f || !g) return false;
    const slack = 0.01 * Math.max(f.r, g.r) + tol * 20;
    return Math.hypot(f.center[0] - g.center[0], f.center[1] - g.center[1]) < slack && Math.abs(f.r - g.r) < slack;
  };
  // Start scanning at a vertex that does not continue the previous arc.
  let origin = 0;
  while (origin < n && close(fits[(origin - 1 + n) % n], fits[origin])) origin += 1;
  if (origin === n) return null;
  const snap = (v) => {
    const r3 = Math.round(v * 1000) / 1000;
    return Math.abs(v - r3) < 2e-3 ? r3 : v;
  };
  const circles = [];
  for (let k = 0; k < n; ) {
    const i = (origin + k) % n;
    let len = 1;
    while (len < n && close(fits[i], fits[(i + len) % n])) len += 1;
    k += len;
    if (len < 2) continue;
    // Arc vertices: the run plus its two neighbours. Least-squares circle fit.
    const arc = [];
    for (let j = -1; j <= len; j += 1) arc.push(pts[(i + j + n) % n]);
    let sx = 0, sy = 0, sxx = 0, syy = 0, sxy = 0, sxz = 0, syz = 0, sz = 0;
    for (const [x, y] of arc) {
      const z = x * x + y * y;
      sx += x; sy += y; sxx += x * x; syy += y * y; sxy += x * y; sxz += x * z; syz += y * z; sz += z;
    }
    const m = arc.length;
    // Solve [sxx sxy sx; sxy syy sy; sx sy m] [a b c]' = [sxz syz sz]'
    const A = [
      [sxx, sxy, sx, sxz],
      [sxy, syy, sy, syz],
      [sx, sy, m, sz],
    ];
    for (let col = 0; col < 3; col += 1) {
      let pivot = col;
      for (let row = col + 1; row < 3; row += 1) if (Math.abs(A[row][col]) > Math.abs(A[pivot][col])) pivot = row;
      [A[col], A[pivot]] = [A[pivot], A[col]];
      if (Math.abs(A[col][col]) < 1e-12) return null;
      for (let row = 0; row < 3; row += 1) {
        if (row === col) continue;
        const f = A[row][col] / A[col][col];
        for (let c = col; c < 4; c += 1) A[row][c] -= f * A[col][c];
      }
    }
    const a = A[0][3] / A[0][0];
    const b = A[1][3] / A[1][1];
    const c = A[2][3] / A[2][2];
    const center = [snap(a / 2), snap(b / 2)];
    const r = snap(Math.sqrt(c + (a * a + b * b) / 4));
    let sweep = 0;
    for (let j = 1; j < arc.length; j += 1) {
      const t0 = Math.atan2(arc[j - 1][1] - center[1], arc[j - 1][0] - center[0]);
      const t1 = Math.atan2(arc[j][1] - center[1], arc[j][0] - center[0]);
      let d = Math.abs(t1 - t0);
      if (d > Math.PI) d = 2 * Math.PI - d;
      sweep += d;
    }
    const stepDeg = (sweep * 180) / Math.PI / (arc.length - 1);
    const segments = Math.round(360 / stepDeg);
    if (segments < 3 || segments > 720 || Math.abs(360 / segments - stepDeg) > 0.1) continue;
    const phase = (Math.atan2(arc[1][1] - center[1], arc[1][0] - center[0]) * 180) / Math.PI;
    const turns = phase / (360 / segments);
    if (Math.abs(turns - Math.round(turns)) > 0.02) continue;
    circles.push({ center, r, n: segments });
  }
  if (circles.length < 2) return null;
  const hull = convexHull2d(circles.flatMap((c) => circleVertices(c.center, c.r, c.n)));
  const simplified = removeCollinear2d(hull, tol);
  if (simplified.length !== n) return null;
  const matchTol = Math.max(tol * 10, 1e-3);
  for (const p of pts) {
    if (!simplified.some((q) => Math.abs(p[0] - q[0]) < matchTol && Math.abs(p[1] - q[1]) < matchTol)) return null;
  }
  return { shape: "hull", circles };
}

/**
 * Classify a simplified 2D loop as an axis-aligned rectangle, a regular
 * polygon (OpenSCAD `circle($fn = n)`), or a free-form polygon.
 */
export function classifyLoop2d(pts, tol) {
  const n = pts.length;
  if (n === 4) {
    let axisAligned = true;
    for (let i = 0; i < 4; i += 1) {
      const a = pts[i];
      const b = pts[(i + 1) % 4];
      if (Math.abs(a[0] - b[0]) > tol && Math.abs(a[1] - b[1]) > tol) axisAligned = false;
    }
    if (axisAligned) {
      const xs = pts.map((p) => p[0]);
      const ys = pts.map((p) => p[1]);
      const min = [Math.min(...xs), Math.min(...ys)];
      const max = [Math.max(...xs), Math.max(...ys)];
      return { shape: "square", min, size: [max[0] - min[0], max[1] - min[1]] };
    }
  }
  if (n >= 3) {
    const cx = pts.reduce((s, p) => s + p[0], 0) / n;
    const cy = pts.reduce((s, p) => s + p[1], 0) / n;
    const radii = pts.map((p) => Math.hypot(p[0] - cx, p[1] - cy));
    const r = radii.reduce((s, v) => s + v, 0) / n;
    const step = 360 / n;
    let regular = r > tol;
    for (let i = 0; regular && i < n; i += 1) {
      if (Math.abs(radii[i] - r) > Math.max(tol, r * 1e-3)) regular = false;
      const a0 = Math.atan2(pts[i][1] - cy, pts[i][0] - cx);
      const a1 = Math.atan2(pts[(i + 1) % n][1] - cy, pts[(i + 1) % n][0] - cx);
      let delta = (((a1 - a0) * 180) / Math.PI) % 360;
      if (delta < 0) delta += 360;
      if (delta > 180) delta = 360 - delta;
      if (Math.abs(delta - step) > 0.05) regular = false;
    }
    if (regular) {
      let phase = (Math.atan2(pts[0][1] - cy, pts[0][0] - cx) * 180) / Math.PI;
      phase = ((phase % step) + step) % step;
      if (phase > step / 2) phase -= step;
      if (Math.abs(phase) < 1e-3) phase = 0;
      return { shape: "circle", center: [cx, cy], r, n, phase: snapAngle(phase) };
    }
  }
  return detectCircleHull(pts, tol) || { shape: "polygon", points: pts };
}

// ---------------------------------------------------------------------------
// OpenSCAD syntax tree + printer
// ---------------------------------------------------------------------------

export function leaf(text, comment = null) {
  return { lines: Array.isArray(text) ? text : [text], comment };
}

export function call(head, children, comment = null) {
  return { head, children: children.filter(Boolean), comment };
}

function inlineForm(node) {
  if (node.lines) return node.lines.length === 1 ? node.lines[0] : null;
  if (node.children.length !== 1) return null;
  const child = inlineForm(node.children[0]);
  return child === null ? null : `${node.head} ${child}`;
}

/** Pretty-print a node tree as indented OpenSCAD source lines. */
export function renderNode(node, indent = "", maxWidth = 96) {
  const out = [];
  if (node.comment) out.push(`${indent}// ${node.comment}`);
  if (node.lines) {
    for (const line of node.lines) out.push(`${indent}${line}`);
    return out;
  }
  const inline = inlineForm(node);
  if (inline !== null && indent.length + inline.length <= maxWidth) {
    out.push(`${indent}${inline}`);
    return out;
  }
  if (node.children.length === 1) {
    out.push(`${indent}${node.head}`);
    out.push(...renderNode(node.children[0], `${indent}  `, maxWidth));
    return out;
  }
  out.push(`${indent}${node.head} {`);
  for (const child of node.children) out.push(...renderNode(child, `${indent}  `, maxWidth));
  out.push(`${indent}}`);
  return out;
}

/** Wrap a list of `[..]` items into lines no wider than `width`. */
export function packItems(items, indent, width = 96, prefixFor = null) {
  const lines = [];
  let line = "";
  items.forEach((item, i) => {
    const piece = `${item}${i < items.length - 1 ? "," : ""}`;
    const start = prefixFor ? prefixFor(i) : "";
    if (line && (indent + line + " " + piece).length > width) {
      lines.push(indent + line);
      line = "";
    }
    if (!line) line = start + piece;
    else line += ` ${piece}`;
  });
  if (line) lines.push(indent + line);
  return lines;
}

// ---------------------------------------------------------------------------
// Shell recognisers
// ---------------------------------------------------------------------------

const AXIS_2D = [
  [1, 2], // extrusion along X: profile in (Y, Z)
  [0, 2], // extrusion along Y: profile in (X, Z)
  [0, 1], // extrusion along Z: profile in (X, Y)
];

function clusterLevels(values, tol, maxLevels = 2) {
  const sorted = values.slice().sort((a, b) => a - b);
  const levels = [];
  for (const v of sorted) {
    if (levels.length === 0 || v - levels[levels.length - 1].max > tol) {
      levels.push({ min: v, max: v, sum: v, count: 1 });
    } else {
      const level = levels[levels.length - 1];
      level.max = v;
      level.sum += v;
      level.count += 1;
    }
    if (levels.length > maxLevels) return null;
  }
  return levels.map((l) => l.sum / l.count);
}

/**
 * Inspect a shell for two parallel planes along `axis`. Returns the cap loops
 * (2D) and whether all side faces are parallel to the axis.
 */
function analyseTwoLevelShell(points, tris, axis, tol) {
  const verts = shellVertexIndices(tris);
  const levels = clusterLevels(
    verts.map((v) => points[v][axis]),
    tol
  );
  if (!levels || levels.length !== 2) return null;
  const [lo, hi] = levels;
  const h = hi - lo;
  if (h <= tol * 4) return null;
  const levelOf = (v) => (Math.abs(points[v][axis] - lo) <= tol ? 0 : 1);
  const [ua, va] = AXIS_2D[axis];
  const caps = [[], []];
  const capVerts = [new Set(), new Set()];
  let sidesParallel = true;
  for (const tri of tris) {
    const l0 = levelOf(tri[0]);
    const l1 = levelOf(tri[1]);
    const l2 = levelOf(tri[2]);
    for (const v of tri) capVerts[levelOf(v)].add(v);
    if (l0 === l1 && l1 === l2) {
      caps[l0].push(tri);
    } else {
      const n = triNormal(points, tri);
      if (Math.abs(n[axis]) > REL_TOL * norm(n)) sidesParallel = false;
    }
  }
  const to2d = (v) => [points[v][ua], points[v][va]];
  const loops = caps.map((capTris) => {
    if (capTris.length === 0) return [];
    const raw = boundaryLoops(capTris);
    return raw ? raw.map((loop) => loop.map(to2d)) : null;
  });
  if (!loops[0] || !loops[1]) return null;
  const apex = capVerts.map((set) => (set.size === 1 ? to2d(Array.from(set)[0]) : null));
  return { axis, lo, hi, h, loops, apex, sidesParallel };
}

/**
 * `translate(v) child`, folding nested translates into one vector so the
 * output reads `translate([x, y, z]) cube(...)` instead of a chain.
 */
export function translateNode(vec, child, fmtVec) {
  let v = [vec[0] || 0, vec[1] || 0, vec[2] || 0];
  let inner = child;
  if (child.translateVec && !child.comment) {
    v = v.map((value, k) => value + child.translateVec[k]);
    inner = child.children[0];
  }
  if (v.every((value) => Math.abs(value) < 1e-12)) return inner;
  const flat2d = vec.length === 2 && !child.translateVec;
  const node = call(`translate(${fmtVec(flat2d ? v.slice(0, 2) : v)})`, [inner]);
  node.translateVec = v;
  return node;
}

function frameNode(axis, lo, hi, child, fmtVec) {
  if (axis === 2) return translateNode([0, 0, lo], child, fmtVec);
  if (axis === 0) return translateNode([lo, 0, 0], call("rotate([90, 0, 90])", [child]), fmtVec);
  return translateNode([0, hi, 0], call("rotate([90, 0, 0])", [child]), fmtVec);
}

function placed2d(offset, node, fmtVec) {
  return translateNode([offset[0], offset[1]], node, fmtVec);
}

function circleNode(info, fmt, fmtVec, kind = "circle", extra = "") {
  let node = leaf(`${kind}(${extra}r = ${fmt(info.r)}, $fn = ${info.n});`);
  if (info.phase) node = call(`rotate(${fmt(info.phase)})`, [node]);
  return placed2d(info.center, node, fmtVec);
}

function loopShapeNode(cls, ctx, dataName) {
  const { fmt, fmtVec } = ctx;
  if (cls.shape === "square") {
    return placed2d(cls.min, leaf(`square(${fmtVec(cls.size)});`), fmtVec);
  }
  if (cls.shape === "circle") return circleNode(cls, fmt, fmtVec);
  if (cls.shape === "hull") {
    return call(
      "hull()",
      cls.circles.map((c) => circleNode({ ...c, phase: 0 }, fmt, fmtVec))
    );
  }
  const items = cls.points.map((p) => fmtVec(p));
  if (items.length <= 6) return leaf(`polygon([${items.join(", ")}]);`);
  if (items.length > 32) {
    const name = ctx.addData(dataName, items, 2);
    return leaf(`polygon(${name}());`);
  }
  return leaf(["polygon([", ...packItems(items, "  "), "]);"]);
}

/**
 * Build a 2D profile node tree from closed loops (even-odd nesting): every
 * loop is a filled shape minus the loops directly inside it.
 */
function profileNodes(loops2d, ctx, baseName) {
  const tol = ctx.tol;
  const prepared = loops2d
    .map((loop) => removeCollinear2d(loop, tol))
    .filter((loop) => loop.length >= 3)
    .map((pts) => ({ pts, area: Math.abs(signedArea2d(pts)), parent: -1, children: [] }));
  prepared.forEach((loop, i) => {
    let best = -1;
    prepared.forEach((other, j) => {
      if (i === j || other.area <= loop.area) return;
      const probe = [
        (loop.pts[0][0] + loop.pts[1][0]) / 2,
        (loop.pts[0][1] + loop.pts[1][1]) / 2,
      ];
      if (pointInLoop(probe, other.pts) && (best < 0 || other.area < prepared[best].area)) best = j;
    });
    loop.parent = best;
    if (best >= 0) prepared[best].children.push(i);
  });
  let counter = 0;
  const build = (index) => {
    const loop = prepared[index];
    counter += 1;
    const shape = loopShapeNode(
      classifyLoop2d(loop.pts, tol),
      ctx,
      `${baseName}_outline${prepared.length > 1 ? `_${counter}` : ""}`
    );
    if (loop.children.length === 0) return shape;
    return call("difference()", [shape, ...loop.children.map(build)]);
  };
  const roots = prepared.map((loop, i) => (loop.parent < 0 ? i : -1)).filter((i) => i >= 0);
  return { nodes: roots.map(build), loops: prepared };
}

function tryPrism(points, tris, volume, ctx, baseName) {
  const { fmt, fmtVec, tol } = ctx;
  for (const axis of [2, 0, 1]) {
    const info = analyseTwoLevelShell(points, tris, axis, tol);
    if (!info || !info.sidesParallel || info.loops[0].length === 0) continue;
    const signedAreas = info.loops[0].map(signedArea2d);
    const area = Math.abs(signedAreas.reduce((s, a) => s + a, 0));
    const topArea = Math.abs(info.loops[1].map(signedArea2d).reduce((s, a) => s + a, 0));
    if (Math.abs(area - topArea) > Math.max(tol, area * 1e-3)) continue;
    if (Math.abs(area * info.h - Math.abs(volume)) > Math.max(tol, Math.abs(volume) * 1e-3)) continue;

    const { nodes, loops } = profileNodes(info.loops[0], ctx, baseName);
    if (nodes.length === 0) continue;
    if (loops.length === 1) {
      const cls = classifyLoop2d(loops[0].pts, tol);
      if (cls.shape === "square" && axis === 2) {
        const cube = leaf(`cube(${fmtVec([cls.size[0], cls.size[1], info.h])});`);
        return { kind: "cube", node: translateNode([cls.min[0], cls.min[1], info.lo], cube, fmtVec) };
      }
      if (cls.shape === "circle") {
        const cyl = circleNode(cls, fmt, fmtVec, "cylinder", `h = ${fmt(info.h)}, `);
        return { kind: "cylinder", node: frameNode(axis, info.lo, info.hi, cyl, fmtVec) };
      }
    }
    const extrude = call(`linear_extrude(height = ${fmt(info.h)})`, nodes);
    return {
      kind: "linear_extrude",
      node: frameNode(axis, info.lo, info.hi, extrude, fmtVec),
      extrude: { axis, lo: info.lo, hi: info.hi, h: info.h, nodes },
    };
  }
  return null;
}

function tryFrustum(points, tris, volume, ctx) {
  const { fmt, fmtVec, tol } = ctx;
  for (const axis of [2, 0, 1]) {
    const info = analyseTwoLevelShell(points, tris, axis, tol);
    if (!info || info.sidesParallel) continue;
    const ends = [0, 1].map((level) => {
      if (info.loops[level].length === 1) {
        const cls = classifyLoop2d(removeCollinear2d(info.loops[level][0], tol), tol);
        return cls.shape === "circle" ? cls : null;
      }
      if (info.loops[level].length === 0 && info.apex[level]) {
        return { shape: "apex", center: info.apex[level], r: 0 };
      }
      return null;
    });
    if (!ends[0] || !ends[1]) continue;
    const ring = ends[0].shape === "circle" ? ends[0] : ends[1];
    if (ring.shape !== "circle") continue;
    const other = ends[0] === ring ? ends[1] : ends[0];
    if (Math.hypot(other.center[0] - ring.center[0], other.center[1] - ring.center[1]) > tol * 10) continue;
    if (other.shape === "circle" && (other.n !== ring.n || Math.abs(other.phase - ring.phase) > 0.05)) continue;
    const polyArea = (c) => (c.r === 0 ? 0 : 0.5 * c.n * c.r * c.r * Math.sin((2 * Math.PI) / c.n));
    const a0 = polyArea(ends[0]);
    const a1 = polyArea(ends[1]);
    const expected = (info.h / 3) * (a0 + a1 + Math.sqrt(a0 * a1));
    if (Math.abs(expected - Math.abs(volume)) > Math.max(tol, Math.abs(volume) * 1e-3)) continue;
    const info2d = { center: ring.center, phase: ring.phase };
    let node = leaf(
      `cylinder(h = ${fmt(info.h)}, r1 = ${fmt(ends[0].r)}, r2 = ${fmt(ends[1].r)}, $fn = ${ring.n});`
    );
    if (info2d.phase) node = call(`rotate(${fmt(info2d.phase)})`, [node]);
    node = placed2d(info2d.center, node, fmtVec);
    return { kind: ends[0].r === 0 || ends[1].r === 0 ? "cone" : "frustum", node: frameNode(axis, info.lo, info.hi, node, fmtVec) };
  }
  return null;
}

/**
 * Slice a shell at height `mid` along `axis` into closed 2D loops, oriented
 * counter-clockwise around material. Returns `null` if the slice pinches.
 */
function sliceLoops(points, tris, axis, mid) {
  const [ua, va] = AXIS_2D[axis];
  const crossing = new Map();
  const edgePoint = (a, b) => {
    const key = a < b ? `${a},${b}` : `${b},${a}`;
    if (!crossing.has(key)) {
      const [p, q] = a < b ? [points[a], points[b]] : [points[b], points[a]];
      const t = (mid - p[axis]) / (q[axis] - p[axis]);
      crossing.set(key, [p[ua] + t * (q[ua] - p[ua]), p[va] + t * (q[va] - p[va])]);
    }
    return key;
  };
  const next = new Map();
  for (const tri of tris) {
    const ends = [];
    for (const [a, b] of [
      [tri[0], tri[1]],
      [tri[1], tri[2]],
      [tri[2], tri[0]],
    ]) {
      if (points[a][axis] < mid !== points[b][axis] < mid) ends.push(edgePoint(a, b));
    }
    if (ends.length !== 2) continue;
    const n = triNormal(points, tri);
    // Walk with the outward normal on the right: direction = axis × normal.
    const dir = [-n[va], n[ua]];
    const p0 = crossing.get(ends[0]);
    const p1 = crossing.get(ends[1]);
    const forward = (p1[0] - p0[0]) * dir[0] + (p1[1] - p0[1]) * dir[1] >= 0;
    const [from, to] = forward ? ends : [ends[1], ends[0]];
    if (next.has(from)) return null;
    next.set(from, to);
  }
  const loops = [];
  const used = new Set();
  for (const start of next.keys()) {
    if (used.has(start)) continue;
    const loop = [];
    let current = start;
    while (!used.has(current)) {
      used.add(current);
      loop.push(crossing.get(current));
      current = next.get(current);
      if (current === undefined) return null;
    }
    if (current !== start) return null;
    loops.push(loop);
  }
  return loops;
}

function slabPrimitive(profile, h, ctx) {
  const { fmt, fmtVec, tol } = ctx;
  if (profile.loops.length === 1) {
    const cls = classifyLoop2d(profile.loops[0].pts, tol);
    if (cls.shape === "square") return { kind: "cube", node: placed2d(cls.min, leaf(`cube(${fmtVec([cls.size[0], cls.size[1], h])});`), fmtVec) };
    if (cls.shape === "circle") return { kind: "cylinder", node: circleNode(cls, fmt, fmtVec, "cylinder", `h = ${fmt(h)}, `) };
  }
  return { kind: "linear_extrude", node: call(`linear_extrude(height = ${fmt(h)})`, profile.nodes) };
}

/**
 * "2.5D" shells whose faces are all perpendicular or parallel to one axis
 * (plates with bosses, pockets, steps) become a stack of extruded slabs.
 */
function tryStackedExtrusion(points, tris, volume, ctx, baseName) {
  const { fmt, tol } = ctx;
  for (const axis of [2, 0, 1]) {
    let ok = true;
    for (const tri of tris) {
      const n = triNormal(points, tri);
      const len = norm(n);
      const along = Math.abs(n[axis]) / len;
      if (along > REL_TOL && along < 1 - 1e-9) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;
    const verts = shellVertexIndices(tris);
    const levels = clusterLevels(
      verts.map((v) => points[v][axis]),
      tol,
      48
    );
    if (!levels || levels.length < 3) continue;
    const slabs = [];
    let total = 0;
    for (let i = 0; i + 1 < levels.length && ok; i += 1) {
      const lo = levels[i];
      const hi = levels[i + 1];
      const loops = sliceLoops(points, tris, axis, (lo + hi) / 2);
      if (!loops || loops.length === 0) {
        ok = false;
        break;
      }
      const area = Math.abs(loops.map(signedArea2d).reduce((s, a) => s + a, 0));
      total += area * (hi - lo);
      const key = loops
        .map((loop) => loop.map((p) => `${fmt(p[0])},${fmt(p[1])}`).sort().join(";"))
        .sort()
        .join("|");
      const prev = slabs[slabs.length - 1];
      if (prev && prev.key === key) prev.hi = hi;
      else slabs.push({ lo, hi, loops, key });
    }
    if (!ok || slabs.length < 2) continue;
    if (Math.abs(total - Math.abs(volume)) > Math.max(tol, Math.abs(volume) * 1e-3)) continue;
    const kinds = [];
    const parts = slabs.map((slab, i) => {
      const profile = profileNodes(slab.loops, ctx, `${baseName}_slab_${i + 1}`);
      const h = slab.hi - slab.lo;
      const prim = slabPrimitive(profile, h, ctx);
      kinds.push(prim.kind);
      const comment = `${"XYZ"[axis]} ${fmt(slab.lo)} → ${fmt(slab.hi)}`;
      const node = frameNode(axis, slab.lo, slab.hi, prim.node, ctx.fmtVec);
      if (!node.comment) node.comment = comment;
      return {
        node,
        extrude:
          prim.kind === "linear_extrude" ? { axis, lo: slab.lo, hi: slab.hi, h, nodes: profile.nodes, comment } : null,
      };
    });
    return { kind: "stacked", kinds, parts };
  }
  return null;
}

// ---------------------------------------------------------------------------
// Polyhedron fallback with coplanar face merging
// ---------------------------------------------------------------------------

/**
 * Merge edge-connected coplanar triangles into single polygon faces when the
 * merged patch has exactly one simple boundary loop. Faces keep 3MF winding.
 */
export function mergeCoplanarFaces(points, tris, tol) {
  const normals = tris.map((tri) => {
    const n = triNormal(points, tri);
    const len = norm(n) || 1;
    const unit = [n[0] / len, n[1] / len, n[2] / len];
    return { n: unit, d: dot(unit, points[tri[0]]) };
  });
  const edgeTris = new Map();
  tris.forEach((tri, index) => {
    for (const [u, v] of [
      [tri[0], tri[1]],
      [tri[1], tri[2]],
      [tri[2], tri[0]],
    ]) {
      const key = u < v ? `${u},${v}` : `${v},${u}`;
      if (!edgeTris.has(key)) edgeTris.set(key, []);
      edgeTris.get(key).push(index);
    }
  });
  const visited = new Uint8Array(tris.length);
  const faces = [];
  for (let seed = 0; seed < tris.length; seed += 1) {
    if (visited[seed]) continue;
    visited[seed] = 1;
    const group = [seed];
    const queue = [seed];
    const ref = normals[seed];
    while (queue.length > 0) {
      const t = queue.pop();
      const tri = tris[t];
      for (const [u, v] of [
        [tri[0], tri[1]],
        [tri[1], tri[2]],
        [tri[2], tri[0]],
      ]) {
        const key = u < v ? `${u},${v}` : `${v},${u}`;
        const neighbours = edgeTris.get(key);
        if (!neighbours || neighbours.length !== 2) continue;
        for (const other of neighbours) {
          if (visited[other]) continue;
          const cand = normals[other];
          if (dot(cand.n, ref.n) < 1 - 1e-9 || Math.abs(cand.d - ref.d) > tol) continue;
          visited[other] = 1;
          group.push(other);
          queue.push(other);
        }
      }
    }
    if (group.length === 1) {
      faces.push(tris[seed]);
      continue;
    }
    const groupTris = group.map((i) => tris[i]);
    const loops = boundaryLoops(groupTris);
    if (loops && loops.length === 1 && loops[0].length >= 3) faces.push(loops[0]);
    else faces.push(...groupTris);
  }
  return faces;
}

function polyhedronNode(points, tris, ctx, baseName, isVoid) {
  const faces = ctx.mergeCoplanar ? mergeCoplanarFaces(points, tris, ctx.tol) : tris;
  const used = new Map();
  const localPoints = [];
  const localFaces = faces.map((face) => {
    // Solids flip 3MF CCW-outside to OpenSCAD CW-outside. Cavities are stored
    // inside-out in the 3MF, so keeping their order makes them outward-facing.
    const ordered = isVoid ? face : face.slice().reverse();
    return ordered.map((v) => {
      if (!used.has(v)) {
        used.set(v, localPoints.length);
        localPoints.push(points[v]);
      }
      return used.get(v);
    });
  });
  const pointsName = ctx.addData(
    `${baseName}_points`,
    localPoints.map((p) => ctx.fmtVec(p)),
    3,
    `${localPoints.length} vertices (mm)`
  );
  const facesName = ctx.addData(
    `${baseName}_faces`,
    localFaces.map((f) => `[${f.join(", ")}]`),
    0,
    `${localFaces.length} faces, clockwise viewed from outside`
  );
  return {
    kind: "polyhedron",
    faces: localFaces.length,
    node: leaf(`polyhedron(points = ${pointsName}(), faces = ${facesName}(), convexity = 10);`),
  };
}

// ---------------------------------------------------------------------------
// Public entry point: one mesh object → node tree
// ---------------------------------------------------------------------------

/**
 * Convert one welded mesh into OpenSCAD nodes.
 *
 * @param {object} mesh `{ points, tris, triSource }` from `weldMesh`.
 * @param {object} ctx  `{ fmt, fmtVec, tol, recognize, mergeCoplanar, addData,
 *                        colorForTriangles(triSourceList) -> name|null }`.
 * @returns {{ node: object|null, kinds: string[], summary: string }}
 */
export function meshToScadNodes(mesh, ctx, baseName) {
  const { points, tris, triSource } = mesh;
  const shells = splitShells(points.length, tris).map((triList) => {
    const shellTris = triList.map((i) => tris[i]);
    const verts = shellVertexIndices(shellTris);
    return {
      tris: shellTris,
      sources: triList.map((i) => triSource[i]),
      volume: signedVolume(points, shellTris),
      bounds: boundsOf(points, verts),
    };
  });
  const solids = shells.filter((s) => s.volume >= 0);
  const voidCandidates = shells.filter((s) => s.volume < 0);
  const contains = (outer, inner) =>
    [0, 1, 2].every(
      (k) => outer.bounds.min[k] <= inner.bounds.min[k] + ctx.tol && outer.bounds.max[k] >= inner.bounds.max[k] - ctx.tol
    );
  const voids = [];
  for (const shell of voidCandidates) {
    if (solids.some((solid) => contains(solid, shell))) voids.push(shell);
    else {
      ctx.warn?.(`An inside-out shell in '${baseName}' was flipped and treated as a solid.`);
      shell.flipped = true;
      solids.push(shell);
    }
  }
  if (solids.length === 0) return { node: null, kinds: [] };

  const multi = shells.length > 1;
  let index = 0;
  const kinds = [];
  const convert = (shell, isVoid) => {
    index += 1;
    const name = multi ? `${baseName}_${isVoid ? "cavity" : "shell"}_${index}` : baseName;
    let result = null;
    if (ctx.recognize) {
      result =
        tryPrism(points, shell.tris, shell.volume, ctx, name) ||
        tryFrustum(points, shell.tris, shell.volume, ctx) ||
        tryStackedExtrusion(points, shell.tris, shell.volume, ctx, name);
    }
    if (!result) {
      const orient = shell.flipped ? shell.tris.map((t) => [t[0], t[2], t[1]]) : shell.tris;
      result = polyhedronNode(points, orient, ctx, name, isVoid);
    }
    kinds.push(...(result.kinds || [result.kind]));
    return result;
  };

  const solidResults = solids.map((shell) => ({ shell, result: convert(shell, false) }));
  const voidResults = voids.map((shell) => convert(shell, true));

  const colorNames = solidResults.map(({ shell }) => ctx.colorForTriangles?.(shell.sources) ?? null);
  const sharedColor = colorNames.every((c) => c === colorNames[0]) ? colorNames[0] : null;

  // Extrusions that share an axis, base, height, and colour collapse into one
  // linear_extrude() of a combined 2D profile.
  const groups = new Map();
  const ordered = [];
  solidResults.forEach(({ result }, i) => {
    const parts = result.parts || [{ node: result.node, extrude: result.extrude }];
    for (const part of parts) {
      const e = part.extrude;
      const key = e ? `${e.axis}|${ctx.fmt(e.lo)}|${ctx.fmt(e.h)}|${colorNames[i]}` : null;
      if (key && groups.has(key)) {
        groups.get(key).items.push(part);
        continue;
      }
      const entry = { items: [part], color: colorNames[i] };
      if (key) groups.set(key, entry);
      ordered.push(entry);
    }
  });
  const solidNodes = ordered.map(({ items, color }) => {
    let node = items[0].node;
    if (items.length > 1) {
      const e = items[0].extrude;
      const extrude = call(
        `linear_extrude(height = ${ctx.fmt(e.h)})`,
        items.flatMap((item) => item.extrude.nodes)
      );
      node = frameNode(e.axis, e.lo, e.hi, extrude, ctx.fmtVec);
      if (e.comment && !node.comment) node.comment = e.comment;
    }
    return !sharedColor && color ? call(`color(${color})`, [node]) : node;
  });

  let body;
  if (voidResults.length > 0) {
    const base = solidNodes.length === 1 ? solidNodes[0] : call("union()", solidNodes);
    body = [call("difference()", [base, ...voidResults.map((r) => r.node)])];
  } else {
    body = solidNodes;
  }
  let node;
  if (sharedColor) node = call(`color(${sharedColor})`, body);
  else node = body.length === 1 ? body[0] : call("union()", body);
  return { node, kinds };
}

// ---------------------------------------------------------------------------
// Affine transform → translate / rotate / scale
// ---------------------------------------------------------------------------

/**
 * Decompose a 3MF row-vector affine (12 numbers) into OpenSCAD
 * `translate(t) rotate([a, b, c]) scale(s)`. Returns `null` when the matrix
 * has shear and must stay a `multmatrix()`.
 */
export function decomposeAffine(m) {
  const cols = [
    [m[0], m[1], m[2]],
    [m[3], m[4], m[5]],
    [m[6], m[7], m[8]],
  ];
  const t = [m[9], m[10], m[11]];
  const s = cols.map(norm);
  if (s.some((v) => v < 1e-12)) return null;
  for (const [i, j] of [
    [0, 1],
    [0, 2],
    [1, 2],
  ]) {
    if (Math.abs(dot(cols[i], cols[j])) > 1e-6 * s[i] * s[j]) return null;
  }
  const rc = cols.map((c, i) => c.map((v) => v / s[i]));
  if (dot(cross(rc[0], rc[1]), rc[2]) < 0) {
    s[0] = -s[0];
    rc[0] = rc[0].map((v) => -v);
  }
  const R = (row, col) => rc[col][row];
  const toDeg = (rad) => (rad * 180) / Math.PI;
  let a;
  let b;
  let c;
  const sinB = -R(2, 0);
  if (Math.abs(sinB) < 1 - 1e-9) {
    b = Math.asin(sinB);
    a = Math.atan2(R(2, 1), R(2, 2));
    c = Math.atan2(R(1, 0), R(0, 0));
  } else {
    b = sinB > 0 ? Math.PI / 2 : -Math.PI / 2;
    a = 0;
    c = Math.atan2(-R(0, 1), R(1, 1));
  }
  return {
    translate: t,
    rotate: [snapAngle(toDeg(a)), snapAngle(toDeg(b)), snapAngle(toDeg(c))],
    scale: s,
  };
}

/** Wrap `child` in the most readable transform chain for a 3MF affine. */
export function transformNode(m, child, fmt, fmtVec, matrixText) {
  const isIdentityLinear = [1, 0, 0, 0, 1, 0, 0, 0, 1].every((v, i) => Math.abs(m[i] - v) < 1e-9);
  const parts = decomposeAffine(m);
  if (!parts) return call(`multmatrix(${matrixText(m)})`, [child]);
  let node = child;
  if (!isIdentityLinear) {
    if (parts.scale.some((v) => Math.abs(v - 1) > 1e-9)) node = call(`scale(${fmtVec(parts.scale)})`, [node]);
    if (parts.rotate.some((v) => v !== 0)) {
      const [ra, rb, rcz] = parts.rotate;
      node = call(ra === 0 && rb === 0 ? `rotate(${fmt(rcz)})` : `rotate(${fmtVec(parts.rotate)})`, [node]);
    }
  }
  return translateNode(parts.translate, node, fmtVec);
}

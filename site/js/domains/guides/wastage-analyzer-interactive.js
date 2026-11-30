/**
 * Interactive `.SCAD` / `.3MF` / `.STL` Filament Wastage Analyzer & Optimizer
 * for Guide #18 ("Upload Your .SCAD or .3MF: Instant Browser Filament Wastage
 * Analyzer & Thin-Wall Optimizer").
 *
 * Pure analysis functions (`analyzeScadWastage`, `analyzeMeshFileWastage`,
 * `formatAuditReportMarkdown`) have zero DOM dependencies so they execute
 * identically in browsers, Web Workers, and Node 22 unit tests.
 */

import {
  analyzeMeshWastageAndDfm,
  buildSampleBloated3mfBytes,
  buildSampleOrganicSphereTriangles,
  classifyNozzleVisibility,
  compressMeshTriangles,
  diagnoseWastageAndSuggestFixes,
  parseUploadedMeshBuffer,
  repairAndCleanMesh,
  trianglesToBinaryStl,
  trianglesToSingleColor3mf,
} from "../wasm-lab/threemf-reverse-engineer.js";

const FILAMENT_MATERIALS = {
  pla: { id: "pla", label: "PLA (1.24 g/cm³)", density: 1.24, defaultPricePerKg: 22.0 },
  petg: { id: "petg", label: "PETG (1.27 g/cm³)", density: 1.27, defaultPricePerKg: 24.0 },
  asa: { id: "asa", label: "ABS / ASA (1.05 g/cm³)", density: 1.05, defaultPricePerKg: 28.0 },
};

const FILAMENT_175_AREA_CM2 = Math.PI * Math.pow(0.175 * 0.5, 2); // ~0.02405 cm² -> 1 m = 2.405 cm³

export const SAMPLE_BLOATED_SCAD = `// Bloated Desk Organizer Example (Before Thin-Shell Audit)
$fn = 96; // High unconditional global $fn slows rendering!
use <domains/std_domains.scad> // Dynamic-scope trap: should be include <>

box_w = 132.0; // [90:2:180]
box_d = 84.0;  // [60:2:120]
box_h = 34.0;  // [20:2:60]
wall_t = 4.6;  // Thick solid perimeter border!
base_h = 6.4;  // Full-slab magnet floor wastes plastic across 132 x 84 mm!

module desk_organizer() {
    difference() {
        union() {
            color("#1e293b")
                linear_extrude(height = box_h)
                    square([box_w, box_d], center = true);
        }
        // Leaves 4.6 mm thick walls and a 6.4 mm solid brick floor
        translate([0, 0, base_h])
            linear_extrude(height = box_h)
                square([box_w - wall_t * 2, box_d - wall_t * 2], center = true);
        // 2x underside 8x3 mm magnet pockets
        for (mx = [-42, 42])
            translate([mx, 0, 0])
                mnt_mag_pocket_bottom(8.28, 3.2);
    }
}

desk_organizer();
`;

export const SAMPLE_OPTIMIZED_SCAD = `// Zero-Wastage Thin-Shell Organizer (After Arachne & Vault Audit)
include <domains/std_domains.scad>

box_w = 132.0; // [90:2:180]
box_d = 84.0;  // [60:2:120]
box_h = 34.0;  // [20:2:60]
wall_t = 1.85; // [1.60:0.05:3.20] 4 fused Arachne perimeter loops

/* [Structural Lightweighting] */
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
deck_z     = 3.80; // Slim global floor above 2.5 mm vaulted core
mag_boss_h = vit_min_septum_z("mag_8x3"); // 5.80 mm localized magnet boss

module desk_organizer_slim() {
    wt = fdm_shape_wall_t("rect", max(box_w, box_d), "structural", base_t = wall_t);
    difference() {
        union() {
            difference() {
                fdm_color(CLR_HULL_DARK) {
                    linear_extrude(height = deck_z, convexity = 6)
                        dom_rounded_rect_2d(box_w, box_d, 8.0);
                    // Localized 5.8 mm septum bosses strictly over underside magnets
                    for (mx = [-42, 42])
                        translate([mx, 0, 0])
                            cylinder(h = mag_boss_h, d = 15.6, $fn = 40);
                    up(deck_z - 0.2)
                        linear_extrude(height = box_h - deck_z + 0.2, convexity = 6)
                            difference() {
                                dom_rounded_rect_2d(box_w, box_d, 8.0);
                                dom_rounded_rect_2d(box_w - 2 * wt, box_d - 2 * wt, 6.0);
                            }
                }
                for (mx = [-42, 42])
                    translate([mx, 0, 0])
                        mnt_mag_pocket_bottom(d = 8.28, h = 3.2, floor_z = mag_boss_h);
                // Self-supporting <= 45-deg open side arches save plastic & aid grip
                translate([0, 0, deck_z + 5.0])
                    dom_catenary_arch_window_3d(w = 36.0, d_cut = box_d + 6.0, h_rect = 6.0);
            }
        }
        fdm_structural_core_cutter(
            w = box_w, d = box_d, h = 2.5,
            mode = core_pattern, cell_size = 5.2, rib_t = 1.35,
            keepouts = [[-42, 0, 8.2], [42, 0, 8.2]],
            target_color = CLR_HULL_DARK
        );
    }
}

desk_organizer_slim();
`;

export const WASTAGE_DEMO_PRESETS = [
  {
    id: "bloated_scad",
    label: "🧱 Bloated Solid Tray (.SCAD)",
    kind: "scad",
    fileName: "bloated_desk_tray.scad",
    description: "4.6 mm thick walls, 6.4 mm full-slab floor, no vaulted core, global $fn=96 & use<> trap",
  },
  {
    id: "optimized_scad",
    label: "✨ Optimized Thin-Shell Dock (.SCAD)",
    kind: "scad",
    fileName: "optimized_thin_shell_dock.scad",
    description: "1.85 mm Arachne shell (fdm_shape_wall_t), 3.8 mm floor + localized 5.8 mm magnet bosses & 51° core",
  },
  {
    id: "bloated_3mf",
    label: "📦 Bloated Solid Brick (.3MF)",
    kind: "3mf",
    fileName: "bloated_solid_stand.3mf",
    description: "Live binary .3MF mesh with heavy solid slab (t_mean > 6 mm) and leaked multi-color material",
  },
];

function scoreToGrade(score) {
  if (score >= 92) return { grade: "A+", label: "Zero-Wastage Showcase", tone: "ok" };
  if (score >= 82) return { grade: "A", label: "Highly Efficient", tone: "ok" };
  if (score >= 70) return { grade: "B", label: "Good (Minor Trim Possible)", tone: "info" };
  if (score >= 55) return { grade: "C", label: "Moderate Filament Waste", tone: "warn" };
  if (score >= 40) return { grade: "D", label: "Heavy Filament Waste", tone: "bad" };
  return { grade: "F", label: "Solid Plastic Brick", tone: "bad" };
}

function escapeHtmlSafe(str) {
  return String(str ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function lineNumberAt(text, index) {
  if (index <= 0) return 1;
  let line = 1;
  for (let i = 0; i < index && i < text.length; i++) {
    if (text.charCodeAt(i) === 10) line++;
  }
  return line;
}

/**
 * Pure static & geometric filament-wastage analyzer for OpenSCAD (`.scad`) source code.
 * Checks wall thickness, full-slab magnet floors, structural core lightweighting,
 * tall solid extrusions, cylindrical hoops, BOSL2 dynamic-scope traps, and slicer color leaks.
 */
export function analyzeScadWastage(scadText, fileName = "uploaded.scad") {
  const src = String(scadText || "");
  const lines = src.split(/\r?\n/);
  const findings = [];
  const extractedVars = [];
  let score = 100;
  let estSavePctLow = 0;
  let estSavePctHigh = 0;

  // Strip comments for structural checks while keeping original text for line numbers
  const stripped = src
    .replace(/\/\*[\s\S]*?\*\//g, (m) => m.replace(/[^\n]/g, " "))
    .replace(/\/\/[^\n]*/g, "");

  // 1. Parse wall thickness variables
  const wallRe = /(?:^|\n)\s*([A-Za-z0-9_]*(?:wall|shell_t|rim_t|rim_w|bezel_w)\w*)\s*=\s*([0-9]+(?:\.[0-9]+)?)\s*;/gi;
  let m;
  const thickWalls = [];
  const goodWalls = [];
  while ((m = wallRe.exec(stripped)) !== null) {
    const name = m[1];
    const val = Number(m[2]);
    const ln = lineNumberAt(src, m.index + 1);
    if (/height|_h$|desk_|hanger_|_z$/i.test(name)) continue;
    extractedVars.push({ name, value: val, line: ln, kind: "wall" });
    if (val > 2.2) {
      thickWalls.push({ name, val, line: ln });
    } else if (val >= 1.2 && val <= 2.2) {
      goodWalls.push({ name, val, line: ln });
    }
  }

  // Also detect inline thick border subtractions like `w - 10`, `r_out - 4.2`, `pod_d - 9`
  const inlineThickBorders = [];
  const inlineRe = /\b(?:rounded_rect_2d|st_rounded_rect_2d|dom_rounded_rect_2d|square|circle)\s*\([^)\n]*?-\s*([0-9]+(?:\.[0-9]+)?)\b/g;
  while ((m = inlineRe.exec(stripped)) !== null) {
    const delta = Number(m[1]);
    const isCircle = /\bcircle\b/.test(m[0]);
    const impliedWall = isCircle ? delta : delta * 0.5;
    if (impliedWall >= 3.2 && impliedWall <= 18.0) {
      inlineThickBorders.push({
        expr: m[0].trim().slice(0, 64),
        impliedWall: Number(impliedWall.toFixed(2)),
        line: lineNumberAt(src, m.index),
      });
    }
  }

  if (thickWalls.length > 0) {
    const worst = thickWalls.reduce((a, b) => (b.val > a.val ? b : a), thickWalls[0]);
    const pen = worst.val >= 3.5 ? 24 : 15;
    score -= pen;
    estSavePctLow += worst.val >= 3.5 ? 16 : 8;
    estSavePctHigh += worst.val >= 3.5 ? 32 : 18;
    findings.push({
      id: "thick_wall_var",
      severity: worst.val >= 3.2 ? "critical" : "warning",
      title: `Over-Thick Shell Wall (${thickWalls.map((w) => `${w.name} = ${w.val} mm`).join(", ")})`,
      lines: thickWalls.map((w) => w.line),
      detail:
        `A 0.40 mm nozzle with Bambu Studio's Arachne wall generator prints 4 fused, waterproof perimeter loops at 1.80–1.95 mm (flat) or 1.45–1.65 mm (cylinders/domes). ` +
        `Walls of ${worst.val} mm force extra infill zig-zags and waste plastic without proportionally increasing stiffness.`,
      fixTitle: "Use curvature-adaptive fdm_shape_wall_t()",
      fixSnippet:
        `// Flat enclosure wall (4 Arachne loops = ~1.85 mm):\n` +
        `${worst.name} = fdm_shape_wall_t("rect", max(w, d), "structural"); // ~1.85 mm\n` +
        `// For cylindrical cups/barrels/hoops (18% thinner via hoop stress):\n` +
        `hoop_t = fdm_shape_wall_t("cyl", outer_d, "structural"); // ~1.50–1.65 mm`,
    });
  } else if (inlineThickBorders.length > 0) {
    score -= 10;
    estSavePctLow += 6;
    estSavePctHigh += 16;
    findings.push({
      id: "inline_thick_border",
      severity: "warning",
      title: `Possible Thick Inline Border Offset (~${inlineThickBorders[0].impliedWall} mm wall on line ${inlineThickBorders[0].line})`,
      lines: inlineThickBorders.slice(0, 4).map((b) => b.line),
      detail:
        `Found hardcoded inner cutout offset (${inlineThickBorders[0].expr}…). If this defines a tray, cup, or container wall, widening the interior pocket to leave a 1.85 mm flat or 1.60 mm cylindrical wall cuts filament and boosts usable space.`,
      fixTitle: "Parameterize wall thickness with fdm_shape_wall_t()",
      fixSnippet:
        `wall_t = fdm_shape_wall_t("rect", outer_w, "structural"); // 1.85 mm\n` +
        `dom_rounded_rect_2d(outer_w - 2.0 * wall_t, outer_d - 2.0 * wall_t, max(1.6, corner_r - wall_t));`,
    });
  } else if (/fdm_shape_wall_t\s*\(/.test(stripped) || goodWalls.length > 0) {
    findings.push({
      id: "good_wall_t",
      severity: "good",
      title: /fdm_shape_wall_t\s*\(/.test(stripped)
        ? "Curvature-Adaptive Wall Sizing Active (`fdm_shape_wall_t`)"
        : `Arachne-Friendly Wall Thickness (${goodWalls.map((w) => `${w.name}=${w.val} mm`).join(", ")})`,
      lines: goodWalls.map((w) => w.line),
      detail: "Outer walls are sized in the efficient 1.45–2.20 mm Arachne perimeter sweet spot.",
    });
  }

  // 2. Check full-slab magnet floors vs localized 5.8 mm septum bosses
  const baseRe = /(?:^|\n)\s*(base_h|floor_h|floor_z|base_floor_h|plaque_h|plate_h|deck_z|deck_floor_h)\s*=\s*([0-9]+(?:\.[0-9]+)?)\s*;/gi;
  const thickBases = [];
  const slimBases = [];
  while ((m = baseRe.exec(stripped)) !== null) {
    const name = m[1];
    const val = Number(m[2]);
    const ln = lineNumberAt(src, m.index + 1);
    extractedVars.push({ name, value: val, line: ln, kind: "floor" });
    if (val >= 5.6 && val <= 16.0) {
      thickBases.push({ name, val, line: ln });
    } else if (val >= 3.0 && val <= 4.6) {
      slimBases.push({ name, val, line: ln });
    }
  }
  const hasMagnets = /\b(?:st_mag_pocket_bottom|mnt_mag_pocket_bottom|mag_8x3)\b/.test(stripped);
  const hasLocalizedMagBoss =
    /\bmag_boss_h\b/.test(stripped) ||
    /Localized\s+5\.8\s*mm/i.test(src) ||
    /\bdom_enclosure_tray_shell\s*\(/.test(stripped);

  if (thickBases.length > 0 && hasMagnets && !hasLocalizedMagBoss) {
    score -= 16;
    estSavePctLow += 8;
    estSavePctHigh += 18;
    const b0 = thickBases[0];
    findings.push({
      id: "full_slab_magnet_floor",
      severity: "warning",
      title: `Full-Slab Magnet Floor (${b0.name} = ${b0.val} mm across entire base)`,
      lines: thickBases.map((b) => b.line),
      detail:
        `An 8×3 mm underside magnet pocket reaches z = 5.08 mm (requiring >= 5.80 mm local septum). ` +
        `Thickening the entire floor to ${b0.val} mm wastes 15–35 cm³ of solid plastic when localized Ø15.6 × 5.8 mm bosses over a slim 3.8 mm deck achieve the exact same magnetic hold and >= 0.72 mm septum.`,
      fixTitle: "Drop global floor to 3.8 mm + add localized 5.8 mm magnet bosses",
      fixSnippet:
        `deck_z     = 3.80; // Slim global floor above 2.5 mm vaulted core\n` +
        `mag_boss_h = vit_min_septum_z("mag_8x3"); // 5.80 mm localized boss\n` +
        `for (mx = [-32, 32])\n` +
        `    translate([mx, 0, 0]) cylinder(h = mag_boss_h, d = 15.6, $fn = 40);`,
    });
  } else if (hasLocalizedMagBoss || slimBases.length > 0) {
    findings.push({
      id: "good_slim_floor",
      severity: "good",
      title: hasLocalizedMagBoss
        ? "Localized 5.8 mm Magnet Septum Bosses Detected"
        : `Slim Base Floor (${slimBases.map((b) => `${b.name}=${b.val} mm`).join(", ")})`,
      lines: slimBases.map((b) => b.line),
      detail: "Avoids full-slab base over-thickening while preserving solid magnet roof septums.",
    });
  }

  // 3. Check 45°-vaulted structural lightweighting core (`fdm_structural_core_cutter`)
  const hasCoreCutter =
    /\bfdm_structural_core_cutter\s*\(/.test(stripped) ||
    /\bdom_enclosure_tray_shell\s*\(/.test(stripped);
  const corePatternMatch = stripped.match(/\bcore_pattern\s*=\s*"([^"]+)"/);
  if (!hasCoreCutter) {
    score -= 22;
    estSavePctLow += 10;
    estSavePctHigh += 24;
    findings.push({
      id: "missing_structural_core",
      severity: "critical",
      title: "Missing 51°-Vaulted Structural Lightweighting Core (`fdm_structural_core_cutter`)",
      lines: [1],
      detail:
        "No underside vaulted cellular core was found. Carving 50.9°-roofed honeycomb, isogrid, ortho_rib, diamond_truss, or radial_web cells replaces weak 15% slicer infill with continuous vertical Arachne rib walls, cutting filament by 10–25% with 0.0 mm² added steep overhang.",
      fixTitle: "Add Customizer `core_pattern` + `fdm_structural_core_cutter()`",
      fixSnippet:
        `/* [Structural Lightweighting] */\n` +
        `core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]\n\n` +
        `// Inside top-level difference():\n` +
        `fdm_structural_core_cutter(w = w, d = d, h = 2.6, mode = core_pattern, cell_size = 5.2, rib_t = 1.35);`,
    });
  } else if (corePatternMatch && corePatternMatch[1] === "solid") {
    score -= 14;
    estSavePctLow += 8;
    estSavePctHigh += 18;
    findings.push({
      id: "solid_default_core",
      severity: "warning",
      title: 'Default `core_pattern` Is Set to `"solid"`',
      lines: [lineNumberAt(src, corePatternMatch.index)],
      detail:
        'Defaulting `core_pattern = "solid"` disables the vaulted cellular lattice for users slicing the default STL/3MF. Default to `"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, or `"radial_web"`.',
      fixTitle: "Switch default core_pattern to a domain-matched cellular mode",
      fixSnippet: `core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]`,
    });
  } else {
    findings.push({
      id: "good_structural_core",
      severity: "good",
      title: `51°-Vaulted Structural Core Active (${corePatternMatch ? `default = "${corePatternMatch[1]}"` : "via App Shell"})`,
      lines: corePatternMatch ? [lineNumberAt(src, corePatternMatch.index)] : [],
      detail: "Model actively carves support-free 50.9°-roofed cellular ribs visible in Bambu Studio slicing.",
    });
  }

  // 4. Check tall solid extrusions / cylinders without arches or hollow conical vaults
  const tallSolidRe = /\b(?:linear_extrude\s*\(\s*height\s*=\s*([0-9]+(?:\.[0-9]+)?)|cylinder\s*\(\s*h\s*=\s*([0-9]+(?:\.[0-9]+)?))/g;
  const tallLines = [];
  while ((m = tallSolidRe.exec(stripped)) !== null) {
    const hVal = Number(m[1] || m[2]);
    if (hVal >= 22.0) {
      tallLines.push({ h: hVal, line: lineNumberAt(src, m.index) });
    }
  }
  const hasArchOrConeVault =
    /\bdom_catenary_arch_window_3d\b|\bpolygon\s*\(\s*\[|r2\s*=\s*0(?:\.0)?\b|d2\s*=\s*0(?:\.0)?\b/.test(stripped);
  if (tallLines.length > 0 && !hasArchOrConeVault) {
    score -= 10;
    estSavePctLow += 6;
    estSavePctHigh += 20;
    findings.push({
      id: "tall_solid_elevation",
      severity: "tip",
      title: `Tall Extrusions/Pillars Detected (${tallLines[0].h} mm on line ${tallLines[0].line}) Without Open Arches or 51° Conical Vaults`,
      lines: tallLines.slice(0, 4).map((t) => t.line),
      detail:
        "Tall solid walls, risers, and decorative pillars carry negligible stress in their lower central core. Punching <= 45° open arches (`dom_catenary_arch_window_3d`) or hollowing from Z = 0 with a >= 51.3° cone (`r2 = 0.0`, `shells == 1`) removes 25–50% of upper mass with zero supports.",
      fixTitle: "Add <= 45° open arch or bottom-open 51.3° hollow cone",
      fixSnippet:
        `// Open arch through vertical wall (0.0 mm² steep overhang):\n` +
        `dom_catenary_arch_window_3d(w = 28.0, d_cut = wall_d + 4.0, h_rect = 8.0);\n` +
        `// Or bottom-open 51.3° conical hollow vault inside a pillar (shells == 1):\n` +
        `down(0.05) cylinder(h = r_cav * 1.25, r1 = r_cav, r2 = 0.0, $fn = 48);`,
    });
  }

  // 5. Check OpenSCAD DFM & Performance anti-patterns ($fn, use<>, minkowski, color leaks)
  const globalFnMatch = stripped.match(/(?:^|\n)\s*\$fn\s*=\s*(\d+)\s*;/);
  if (globalFnMatch && Number(globalFnMatch[1]) >= 48) {
    score -= 8;
    findings.push({
      id: "global_high_fn",
      severity: "warning",
      title: `Unconditional Global \`$fn = ${globalFnMatch[1]}\` (Line ${lineNumberAt(src, globalFnMatch.index + 1)})`,
      lines: [lineNumberAt(src, globalFnMatch.index + 1)],
      detail:
        "Setting a high unconditional global `$fn` explodes triangle counts on small fillets/pins and slows Manifold compilation and slicing without improving curved print accuracy.",
      fixTitle: "Use preview-aware `$fa` and `$fs` instead",
      fixSnippet: `$fa = $preview ? 8 : 3;\n$fs = $preview ? 1.0 : 0.35;`,
    });
  }

  const badUseMatch = stripped.match(/(?:^|\n)\s*use\s*<\s*[^>\n]*(?:BOSL2|domains|themes|fdm_std|startrek_lcars|engineering_decor_lib)[^>\n]*>/i);
  if (badUseMatch) {
    score -= 10;
    findings.push({
      id: "bosl2_use_trap",
      severity: "critical",
      title: `Dynamic-Scope \`use <>\` Import Trap (Line ${lineNumberAt(src, badUseMatch.index + 1)})`,
      lines: [lineNumberAt(src, badUseMatch.index + 1)],
      detail:
        "OpenSCAD's `use <>` strips dynamic `$` variables, silently breaking BOSL2 attachments, `$dom_theme` colors, `$shell_*` bounds, and `-D render_color` 1-color `.3MF` exports.",
      fixTitle: "Replace `use <>` with `include <>`",
      fixSnippet: badUseMatch[0].trim().replace(/^use\b/, "include"),
    });
  }

  if (/\bminkowski\s*\(/.test(stripped)) {
    score -= 6;
    findings.push({
      id: "slow_minkowski",
      severity: "tip",
      title: "3D `minkowski()` Detected — Prefer 2D `offset(r=...)` + `linear_extrude()`",
      lines: [lineNumberAt(src, stripped.search(/\bminkowski\s*\(/))],
      detail: "3D `minkowski()` is 10–50× slower and often bloats wall thickness by `+2*r`. Combine shapes in 2D with `offset()` before extruding.",
    });
  }

  if (/\bcolor\s*\(/.test(stripped) && !/\b(?:st_color|fdm_color|dom_theme_color)\s*\(/.test(stripped)) {
    score -= 6;
    findings.push({
      id: "raw_color_prime_tower",
      severity: "tip",
      title: "Raw `color()` Calls Without `fdm_color()` / `st_color()` Multi-Color Routing",
      lines: [lineNumberAt(src, stripped.search(/\bcolor\s*\(/))],
      detail:
        "Raw `color()` inside `difference()` leaks `#9DCB51` green cutter faces into OpenSCAD `.3MF` exports, tricking Bambu Studio into adding a `15–25 g` Prime Tower on single-color prints. Wrap bodies in `fdm_color(...)` and normalize `.3MF` files to 1 material.",
      fixTitle: "Use `fdm_color()` for clean single-color `.3MF` export",
      fixSnippet: `fdm_color(CLR_HULL_DARK) my_body();`,
    });
  }

  score = Math.max(10, Math.min(100, Math.round(score)));
  const gradeInfo = scoreToGrade(score);
  const cappedLow = Math.min(55, estSavePctLow);
  const cappedHigh = Math.min(65, Math.max(cappedLow, estSavePctHigh));

  return {
    kind: "scad",
    fileName,
    lineCount: lines.length,
    score,
    ...gradeInfo,
    estSavePctRange: [cappedLow, cappedHigh],
    extractedVars,
    hasCoreCutter,
    hasShapeWall: /\bfdm_shape_wall_t\s*\(/.test(stripped),
    hasMagnets,
    hasLocalizedMagBoss,
    findings,
  };
}

/**
 * Compute a 24-bin Z-height cross-sectional plastic density profile from flat triangle floats.
 * Shows visually where plastic mass is concentrated along Z (e.g. heavy solid bottom slab vs thin walls).
 */
export function computeZLayerDensityProfile(trisFloat32, bins = 24) {
  const nTris = Math.floor((trisFloat32?.length || 0) / 9);
  if (nTris === 0) return { bins: [], minZ: 0, maxZ: 0, maxVal: 0 };

  let minZ = Infinity;
  let maxZ = -Infinity;
  for (let i = 0; i < nTris; i++) {
    const b = i * 9;
    const z0 = trisFloat32[b + 2];
    const z1 = trisFloat32[b + 5];
    const z2 = trisFloat32[b + 8];
    if (z0 < minZ) minZ = z0;
    if (z1 < minZ) minZ = z1;
    if (z2 < minZ) minZ = z2;
    if (z0 > maxZ) maxZ = z0;
    if (z1 > maxZ) maxZ = z1;
    if (z2 > maxZ) maxZ = z2;
  }
  const spanZ = Math.max(0.1, maxZ - minZ);
  const dz = spanZ / bins;
  const counts = new Float64Array(bins);
  const wallAreas = new Float64Array(bins);

  // Sweep-line estimate: accumulate signed XY cross-sectional area contribution & surface area per Z slice
  for (let i = 0; i < nTris; i++) {
    const b = i * 9;
    const x1 = trisFloat32[b], y1 = trisFloat32[b + 1], z1 = trisFloat32[b + 2];
    const x2 = trisFloat32[b + 3], y2 = trisFloat32[b + 4], z2 = trisFloat32[b + 5];
    const x3 = trisFloat32[b + 6], y3 = trisFloat32[b + 7], z3 = trisFloat32[b + 8];

    const ax = x2 - x1, ay = y2 - y1, az = z2 - z1;
    const bx = x3 - x1, by = y3 - y1, bz = z3 - z1;
    const cx = ay * bz - az * by;
    const cy = az * bx - ax * bz;
    const cz = ax * by - ay * bx;
    const area = 0.5 * Math.hypot(cx, cy, cz);
    if (area <= 1e-7) continue;

    const tLo = Math.min(z1, z2, z3);
    const tHi = Math.max(z1, z2, z3);
    const bi0 = Math.max(0, Math.min(bins - 1, Math.floor((tLo - minZ) / dz)));
    const bi1 = Math.max(0, Math.min(bins - 1, Math.floor((tHi - minZ) / dz)));
    const spread = Math.max(1, bi1 - bi0 + 1);
    const areaShare = area / spread;

    // Weight horizontal flat slabs (|nz| > 0.85) heavily as solid-skin/floor markers
    const nz = Math.abs(cz / (2 * area));
    const slabWeight = nz > 0.85 ? 1.85 : 1.0;

    for (let bi = bi0; bi <= bi1; bi++) {
      wallAreas[bi] += areaShare * slabWeight;
      counts[bi] += 1;
    }
  }

  let maxVal = 0;
  for (let i = 0; i < bins; i++) {
    if (wallAreas[i] > maxVal) maxVal = wallAreas[i];
  }
  const outBins = [];
  for (let i = 0; i < bins; i++) {
    outBins.push({
      zLo: Number((minZ + i * dz).toFixed(1)),
      zHi: Number((minZ + (i + 1) * dz).toFixed(1)),
      density: maxVal > 0 ? Number((wallAreas[i] / maxVal).toFixed(3)) : 0,
      areaScore: Number(wallAreas[i].toFixed(1)),
    });
  }
  return { bins: outBins, minZ: Number(minZ.toFixed(2)), maxZ: Number(maxZ.toFixed(2)), maxVal };
}

/**
 * Pure `.3MF` / `.STL` mesh filament wastage & DFM analyzer (zero DOM deps).
 * Computes exact volume, PLA/PETG mass, filament length, mean solid thickness (2V/A),
 * waste score, Z-layer density profile, `.3MF` color leaks, and actionable recommendations.
 */
export async function analyzeMeshFileWastage(
  arrayBuffer,
  fileName = "upload.3mf",
  { materialId = "pla", pricePerKg = 22.0 } = {}
) {
  const mat = FILAMENT_MATERIALS[materialId] || FILAMENT_MATERIALS.pla;
  const parsed = await parseUploadedMeshBuffer(arrayBuffer, fileName);
  const analysis = analyzeMeshWastageAndDfm(parsed.triangles, parsed.meta || {});
  const rawSuggestions = diagnoseWastageAndSuggestFixes(analysis, "");

  const volMm3 = analysis.volumeCm3 * 1000.0;
  const meanThicknessMm = Number((analysis.wallToVolEquivalentMm || 0).toFixed(2));
  const areaMm2 = meanThicknessMm > 0 ? Math.round((2.0 * volMm3) / meanThicknessMm) : 0;
  const wasteScore = Number((analysis.volumeCm3 * Math.max(0, meanThicknessMm - 2.0)).toFixed(1));
  const massG = Number((analysis.volumeCm3 * mat.density).toFixed(1));
  const filamentMeters = Number((analysis.volumeCm3 / (FILAMENT_175_AREA_CM2 * 100.0)).toFixed(2));
  const estCostUsd = Number(((massG / 1000.0) * pricePerKg).toFixed(2));

  // Estimate realistic savings from slimming mean thickness toward ~2.2 mm Arachne + vaulted core
  let estSavePct = 0;
  if (meanThicknessMm > 2.4) {
    estSavePct = Math.min(58, Math.round(((meanThicknessMm - 2.15) / meanThicknessMm) * 72));
  }
  if (analysis.bottomSlabFillRatio >= 0.42) {
    estSavePct = Math.max(estSavePct, 18);
  }
  const estSavedCm3 = Number((analysis.volumeCm3 * (estSavePct / 100.0)).toFixed(1));
  const estSavedG = Number((estSavedCm3 * mat.density).toFixed(1));
  const estSavedUsd = Number(((estSavedG / 1000.0) * pricePerKg).toFixed(2));

  // Compute Efficiency Score (0-100) from mean solid thickness, slab fill, overhang & color leaks
  let score = 100;
  if (meanThicknessMm >= 8.0) score -= 42;
  else if (meanThicknessMm >= 5.5) score -= 30;
  else if (meanThicknessMm >= 4.0) score -= 18;
  else if (meanThicknessMm >= 3.0) score -= 8;

  if (analysis.bottomSlabFillRatio >= 0.65) score -= 18;
  else if (analysis.bottomSlabFillRatio >= 0.42) score -= 10;

  if (analysis.hasOpenScadColorBleed) score -= 12;
  if (analysis.steepOverhangMm2 > 400) score -= 10;
  else if (analysis.steepOverhangMm2 > 80) score -= 5;
  if (analysis.shells > 1) score -= 8;

  score = Math.max(10, Math.min(100, Math.round(score)));
  const gradeInfo = scoreToGrade(score);

  const findings = [];
  // Mean wall thickness diagnosis
  if (meanThicknessMm >= 4.0) {
    findings.push({
      id: "high_mean_thickness",
      severity: meanThicknessMm >= 5.5 ? "critical" : "warning",
      title: `Thick Solid Bulk Detected: Mean Solid Thickness t̄ = ${meanThicknessMm} mm`,
      detail:
        `Using t̄ = 2V / A, this mesh averages ${meanThicknessMm} mm of solid thickness (thin 4-loop Arachne shells sit around 1.8–2.6 mm). ` +
        `Shelling outer borders to 1.85 mm (1.60 mm on cylinders), hollowing tall sections with >= 51° bottom-open cones, and carving a vaulted underside core can save ~${estSavePct}% (~${estSavedG} g / $${estSavedUsd.toFixed(2)}).`,
      fixTitle: "Apply Arachne Thin-Shell Formula in OpenSCAD",
      fixSnippet:
        `wall_t = fdm_shape_wall_t("rect", ${Math.round(Math.max(analysis.sizeMm[0], analysis.sizeMm[1]))}, "structural"); // ~1.85 mm\n` +
        `// Hollow tall risers from Z=0 with >= 51.3° cone (shells == 1, 0 overhang):\n` +
        `down(0.05) cylinder(h = r_cav * 1.25, r1 = r_cav, r2 = 0.0, $fn = 48);`,
    });
  } else {
    findings.push({
      id: "good_mean_thickness",
      severity: "good",
      title: `Lean Shell Geometry: Mean Solid Thickness t̄ = ${meanThicknessMm} mm`,
      detail: `Your mesh averages ${meanThicknessMm} mm solid thickness—well aligned with 0.40 mm Arachne perimeter wall physics.`,
    });
  }

  // Convert threemf-reverse-engineer suggestions into structured blog feedback cards
  for (const s of rawSuggestions) {
    findings.push({
      id: s.id,
      severity: s.severity === "high" ? "critical" : s.severity === "medium" ? "warning" : "tip",
      title: `${s.title}${s.estSaveG ? ` (Est. -${s.estSaveG} g)` : ""}`,
      detail: s.reason,
      fixTitle: s.actionLabel || "Recommended Fix",
      fixSnippet:
        s.id === "enable_vaulted_core"
          ? `fdm_structural_core_cutter(w = ${analysis.sizeMm[0].toFixed(1)}, d = ${analysis.sizeMm[1].toFixed(1)}, h = 3.2, mode = "honeycomb", cell_size = 5.2, rib_t = 1.35);`
          : s.id === "hollow_51deg_cone"
            ? `down(0.05) cylinder(h = ${(Math.min(analysis.sizeMm[0], analysis.sizeMm[1]) * 0.35 * 1.25).toFixed(1)}, r1 = ${(Math.min(analysis.sizeMm[0], analysis.sizeMm[1]) * 0.35).toFixed(1)}, r2 = 0.0, $fn = 48);`
            : s.id === "normalize_3mf_color"
              ? `// Wrap all body geometry in fdm_color(...) & normalize .3MF basematerials to 1 color.\n// Or use /3mf-lab.html -> "Download Clean 1-Color .3MF" to strip leaked #9DCB51 cutter faces.`
              : "",
    });
  }

  if (analysis.steepOverhangMm2 > 80) {
    findings.push({
      id: "steep_overhangs",
      severity: analysis.steepOverhangMm2 > 400 ? "warning" : "tip",
      title: `Steep Overhangs (${analysis.steepOverhangMm2.toFixed(0)} mm² > 50°) May Waste Support Filament`,
      detail:
        "Downward faces steeper than 50° force Bambu Studio to generate Tree supports that waste filament and scar surfaces. Roof internal cavities with 45°–51° cones/gables and use `dom_catenary_arch_window_3d()` for openings.",
      fixTitle: "Replace flat roofs with self-supporting 45°–51° vaults",
      fixSnippet: `// Pointed 45° arch or 51° conical roof adds 0.0 mm² steep overhang:\ndom_catenary_arch_window_3d(w = 24.0, d_cut = 30.0, h_rect = 8.0);`,
    });
  }

  if (analysis.shells > 1) {
    findings.push({
      id: "multi_shell_warning",
      severity: "warning",
      title: `Multiple Disconnected Shells Detected (shells = ${analysis.shells})`,
      detail:
        "If this is a single part, extra shells usually mean either a floating accent piece or a sealed internal hollow bubble that traps air and wastes internal top/bottom skin. Vent hollow vaults out to Z = 0 or an existing bore.",
    });
  }

  const zProfile = computeZLayerDensityProfile(parsed.triangles, 24);

  return {
    kind: "mesh",
    format: parsed.format || (fileName.toLowerCase().endsWith(".stl") ? "stl" : "3mf"),
    fileName,
    material: mat,
    pricePerKg,
    score,
    ...gradeInfo,
    volumeCm3: Number(analysis.volumeCm3.toFixed(2)),
    surfaceAreaMm2: Number(areaMm2.toFixed(0)),
    meanThicknessMm,
    wasteScore,
    massG,
    filamentMeters,
    estCostUsd,
    estSavePct,
    estSavedCm3,
    estSavedG,
    estSavedUsd,
    sizeMm: analysis.sizeMm.map((v) => Number(v.toFixed(1))),
    triangles: analysis.triCount || 0,
    shells: analysis.shells,
    bottomSlabFillRatio: Number((analysis.bottomSlabFillRatio * 100).toFixed(1)),
    steepOverhangMm2: Number(analysis.steepOverhangMm2.toFixed(1)),
    colorCount: analysis.colorCount || 1,
    leakedCutterColors: Boolean(analysis.hasOpenScadColorBleed),
    zProfile,
    findings,
  };
}

export function formatAuditReportMarkdown(result) {
  if (!result) return "";
  const lines = [
    `# Filament Wastage Audit Report: \`${result.fileName}\``,
    "",
    `- **Efficiency Grade**: **${result.grade}** (${result.score}/100 — ${result.label})`,
  ];
  if (result.kind === "mesh") {
    lines.push(
      `- **Dimensions**: \`${result.sizeMm[0]} × ${result.sizeMm[1]} × ${result.sizeMm[2]} mm\` (${result.triangles.toLocaleString()} triangles, \`shells = ${result.shells}\`)`,
      `- **Volume & Mass**: \`${result.volumeCm3} cm³\` / \`${result.massG} g\` ${result.material.label} (\`${result.filamentMeters} m\`, ~$${result.estCostUsd.toFixed(2)})`,
      `- **Mean Solid Thickness ($\bar{t} = 2V/A$)**: \`${result.meanThicknessMm} mm\` (Bottom-slab fill: \`${result.bottomSlabFillRatio}%\`)`,
      `- **Estimated Savings Potential**: **-${result.estSavePct}%** (\`-${result.estSavedCm3} cm³\` / \`-${result.estSavedG} g\` / \`-$${result.estSavedUsd.toFixed(2)}\`)`
    );
  } else {
    lines.push(
      `- **Source Lines**: \`${result.lineCount}\` lines`,
      `- **Estimated Savings Potential**: **-${result.estSavePctRange[0]}% to -${result.estSavePctRange[1]}%**`,
      `- **Vaulted Core Active**: \`${result.hasCoreCutter}\` · **Curvature-Adaptive Walls**: \`${result.hasShapeWall}\` · **Localized Magnet Bosses**: \`${result.hasLocalizedMagBoss}\``
    );
  }
  lines.push("", "## Findings & Recommendations", "");
  for (const f of result.findings || []) {
    lines.push(`### [${f.severity.toUpperCase()}] ${f.title}`, "", f.detail, "");
    if (f.fixSnippet) {
      lines.push("```openscad", f.fixSnippet, "```", "");
    }
  }
  return lines.join("\n");
}

function ensureWastageLabStyles(doc) {
  if (!doc || typeof doc.createElement !== "function" || doc.getElementById?.("wastage-lab-styles")) return;
  const style = doc.createElement("style");
  style.id = "wastage-lab-styles";
  style.textContent = `
    .wastage-lab-card {
      margin: 1.25rem 0;
      padding: 1.15rem;
      border-radius: 14px;
      border: 1px solid var(--border, rgba(148,163,184,0.28));
      background: var(--surface-alt, rgba(15,23,42,0.55));
    }
    .wlab-top-row {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      justify-content: space-between;
      gap: 0.75rem;
      margin-bottom: 0.9rem;
    }
    .wlab-controls {
      display: flex;
      flex-wrap: wrap;
      gap: 0.5rem;
      align-items: center;
    }
    .wlab-select, .wlab-input {
      background: var(--surface, #0f172a);
      color: var(--text, #e2e8f0);
      border: 1px solid var(--border, rgba(148,163,184,0.35));
      border-radius: 8px;
      padding: 0.35rem 0.6rem;
      font-size: 0.85rem;
    }
    .wlab-dropzone {
      border: 2px dashed var(--accent, #22d3ee);
      border-radius: 12px;
      padding: 1.25rem 1rem;
      text-align: center;
      cursor: pointer;
      transition: background 0.15s ease, border-color 0.15s ease;
      background: rgba(34, 211, 238, 0.05);
      margin-bottom: 0.85rem;
    }
    .wlab-dropzone.is-dragover {
      background: rgba(34, 211, 238, 0.16);
      border-color: #f59e0b;
    }
    .wlab-presets {
      display: flex;
      flex-wrap: wrap;
      gap: 0.45rem;
      margin-bottom: 0.85rem;
      align-items: center;
    }
    .wlab-btn {
      padding: 0.42rem 0.78rem;
      border-radius: 8px;
      border: 1px solid var(--border, rgba(148,163,184,0.35));
      background: var(--surface, #1e293b);
      color: var(--text, #f8fafc);
      font-size: 0.84rem;
      cursor: pointer;
      font-weight: 600;
    }
    .wlab-btn:hover { border-color: var(--accent, #22d3ee); }
    .wlab-btn-primary {
      background: linear-gradient(135deg, #0284c7, #06b6d4);
      border-color: transparent;
      color: #ffffff;
    }
    .wlab-paste-box {
      width: 100%;
      min-height: 150px;
      font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
      font-size: 0.82rem;
      padding: 0.65rem;
      border-radius: 10px;
      border: 1px solid var(--border, rgba(148,163,184,0.35));
      background: var(--surface, #0f172a);
      color: var(--text, #e2e8f0);
      margin-bottom: 0.5rem;
    }
    .wlab-results {
      margin-top: 1rem;
      display: flex;
      flex-direction: column;
      gap: 0.9rem;
    }
    .wlab-score-banner {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 1rem;
      padding: 0.9rem 1rem;
      border-radius: 12px;
      border: 1px solid var(--border, rgba(148,163,184,0.3));
      background: var(--surface, rgba(15,23,42,0.8));
    }
    .wlab-grade-badge {
      width: 56px;
      height: 56px;
      border-radius: 12px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 1.55rem;
      font-weight: 800;
      color: #fff;
      flex-shrink: 0;
    }
    .wlab-grade-ok { background: linear-gradient(135deg, #059669, #10b981); }
    .wlab-grade-info { background: linear-gradient(135deg, #0284c7, #22d3ee); }
    .wlab-grade-warn { background: linear-gradient(135deg, #d97706, #f59e0b); }
    .wlab-grade-bad { background: linear-gradient(135deg, #b91c1c, #ef4444); }
    .wlab-kpi-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(135px, 1fr));
      gap: 0.6rem;
    }
    .wlab-kpi {
      padding: 0.65rem 0.75rem;
      border-radius: 10px;
      border: 1px solid var(--border, rgba(148,163,184,0.22));
      background: var(--surface, rgba(15,23,42,0.6));
    }
    .wlab-kpi-label {
      font-size: 0.74rem;
      opacity: 0.78;
      display: block;
    }
    .wlab-kpi-val {
      font-size: 1.05rem;
      font-weight: 700;
      margin-top: 0.15rem;
      display: block;
    }
    .wlab-chart-wrap {
      padding: 0.75rem;
      border-radius: 10px;
      border: 1px solid var(--border, rgba(148,163,184,0.22));
      background: var(--surface, rgba(15,23,42,0.65));
    }
    .wlab-chart-canvas {
      width: 100%;
      height: 150px;
      display: block;
    }
    .wlab-finding {
      padding: 0.8rem 0.9rem;
      border-radius: 10px;
      border-left: 4px solid #38bdf8;
      background: var(--surface, rgba(15,23,42,0.65));
    }
    .wlab-finding.sev-critical { border-left-color: #ef4444; }
    .wlab-finding.sev-warning { border-left-color: #f59e0b; }
    .wlab-finding.sev-tip { border-left-color: #38bdf8; }
    .wlab-finding.sev-good { border-left-color: #10b981; }
    .wlab-finding-head {
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 0.5rem;
      margin-bottom: 0.35rem;
    }
    .wlab-sev-pill {
      font-size: 0.7rem;
      font-weight: 700;
      text-transform: uppercase;
      padding: 0.15rem 0.45rem;
      border-radius: 999px;
      background: rgba(148,163,184,0.2);
    }
    .wlab-finding pre {
      margin: 0.5rem 0 0;
      padding: 0.55rem 0.7rem;
      border-radius: 8px;
      overflow-x: auto;
      font-size: 0.8rem;
      background: rgba(2, 6, 23, 0.75);
      color: #e2e8f0;
    }
    .wlab-actions-row {
      display: flex;
      flex-wrap: wrap;
      gap: 0.5rem;
      align-items: center;
    }
  `;
  doc.head?.appendChild?.(style);
}

function drawZProfileChart(canvas, zProfile) {
  if (!canvas || !canvas.getContext || !zProfile?.bins?.length) return;
  const ctx = canvas.getContext("2d");
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  const padL = 36;
  const padR = 14;
  const padT = 16;
  const padB = 26;
  const plotW = w - padL - padR;
  const plotH = h - padT - padB;
  const bins = zProfile.bins;
  const barW = Math.max(4, plotW / bins.length - 3);

  ctx.strokeStyle = "rgba(148, 163, 184, 0.35)";
  ctx.lineWidth = 1;
  ctx.beginPath();
  ctx.moveTo(padL, padT);
  ctx.lineTo(padL, padT + plotH);
  ctx.lineTo(padL + plotW, padT + plotH);
  ctx.stroke();

  for (let i = 0; i < bins.length; i++) {
    const b = bins[i];
    const bh = Math.max(2, b.density * plotH);
    const x = padL + i * (plotW / bins.length) + 1.5;
    const y = padT + plotH - bh;
    ctx.fillStyle = b.density >= 0.78 ? "#ef4444" : b.density >= 0.45 ? "#f59e0b" : "#22d3ee";
    ctx.fillRect(x, y, barW, bh);
  }

  ctx.fillStyle = "rgba(148, 163, 184, 0.9)";
  ctx.font = "11px system-ui, sans-serif";
  ctx.fillText(`Z=${zProfile.minZ}mm`, padL, h - 7);
  ctx.fillText(`Mid`, padL + plotW * 0.46, h - 7);
  ctx.fillText(`Z=${zProfile.maxZ}mm`, padL + plotW - 58, h - 7);
}

function renderAuditResultHtml(res) {
  const kpis =
    res.kind === "mesh"
      ? [
          { label: "Volume / Mass", val: `${res.volumeCm3} cm³ · ${res.massG} g` },
          { label: "Mean Wall t̄ = 2V/A", val: `${res.meanThicknessMm} mm` },
          { label: "Bottom Slab Fill", val: `${res.bottomSlabFillRatio}%` },
          { label: "Dimensions (X×Y×Z)", val: `${res.sizeMm.join(" × ")} mm` },
          { label: "Filament / Cost", val: `${res.filamentMeters} m · $${res.estCostUsd.toFixed(2)}` },
          { label: "Est. Savings", val: `-${res.estSavePct}% (-${res.estSavedG} g)` },
        ]
      : [
          { label: "Source Lines", val: `${res.lineCount} lines` },
          { label: "Est. Reduction", val: `${res.estSavePctRange[0]}% – ${res.estSavePctRange[1]}%` },
          { label: "51° Vaulted Core", val: res.hasCoreCutter ? "✓ Present" : "✗ Missing" },
          { label: "Adaptive Walls", val: res.hasShapeWall ? "✓ fdm_shape_wall_t" : "Manual / Fixed" },
          { label: "Magnet Bosses", val: !res.hasMagnets ? "No Magnets" : res.hasLocalizedMagBoss ? "✓ Localized 5.8mm" : "⚠ Full Slab" },
          { label: "Findings", val: `${res.findings.length} checks` },
        ];

  const findingsHtml = (res.findings || [])
    .map(
      (f, idx) => `
      <div class="wlab-finding sev-${escapeHtmlSafe(f.severity)}">
        <div class="wlab-finding-head">
          <strong>${escapeHtmlSafe(f.title)}</strong>
          <span class="wlab-sev-pill">${escapeHtmlSafe(f.severity)}${f.lines?.length ? ` · L${f.lines.slice(0, 3).join(", L")}` : ""}</span>
        </div>
        <p style="margin:0;font-size:0.88rem;line-height:1.45;">${escapeHtmlSafe(f.detail)}</p>
        ${
          f.fixSnippet
            ? `<div style="margin-top:0.45rem;">
                 <div style="display:flex;justify-content:space-between;align-items:center;gap:0.5rem;">
                   <span style="font-size:0.78rem;opacity:0.85;">💡 ${escapeHtmlSafe(f.fixTitle || "OpenSCAD Fix")}</span>
                   <button type="button" class="wlab-btn wlab-copy-fix" data-fix-idx="${idx}" style="padding:0.2rem 0.5rem;font-size:0.75rem;">📋 Copy Fix</button>
                 </div>
                 <pre><code>${escapeHtmlSafe(f.fixSnippet)}</code></pre>
               </div>`
            : ""
        }
      </div>`
    )
    .join("");

  return `
    <div class="wlab-score-banner">
      <div class="wlab-grade-badge wlab-grade-${escapeHtmlSafe(res.tone)}">${escapeHtmlSafe(res.grade)}</div>
      <div style="flex:1;min-width:210px;">
        <div style="font-size:0.78rem;opacity:0.8;">Audited File: <code>${escapeHtmlSafe(res.fileName)}</code> (${res.kind === "mesh" ? res.format.toUpperCase() : "OpenSCAD .SCAD"})</div>
        <strong style="font-size:1.1rem;">${escapeHtmlSafe(res.label)} · Efficiency Score ${res.score}/100</strong>
        <div style="font-size:0.84rem;opacity:0.88;margin-top:0.2rem;">
          ${
            res.kind === "mesh"
              ? `Mean solid thickness <strong>${res.meanThicknessMm} mm</strong> · ${res.shells} shell(s) · ${res.steepOverhangMm2} mm² steep overhang (>50°)`
              : `Estimated filament reduction potential: <strong>${res.estSavePctRange[0]}%–${res.estSavePctRange[1]}%</strong> with zero loss of print integrity.`
          }
        </div>
      </div>
      <div class="wlab-actions-row">
        <button type="button" class="wlab-btn wlab-download-report">⬇ Download Audit (.md)</button>
        <a class="wlab-btn wlab-btn-primary" href="../3mf-lab.html" style="text-decoration:none;">🔬 Open WASM .3MF Surgery Lab</a>
      </div>
    </div>

    <div class="wlab-kpi-grid">
      ${kpis
        .map(
          (k) => `<div class="wlab-kpi"><span class="wlab-kpi-label">${escapeHtmlSafe(k.label)}</span><span class="wlab-kpi-val">${escapeHtmlSafe(k.val)}</span></div>`
        )
        .join("")}
    </div>

    ${
      res.kind === "mesh" && res.zProfile?.bins?.length
        ? `<div class="wlab-chart-wrap">
             <div style="font-size:0.82rem;font-weight:600;margin-bottom:0.35rem;">📊 Z-Layer Plastic Concentration Profile (Red = Heavy Solid Slab / Brick · Cyan = Lean Thin Wall)</div>
             <canvas class="wlab-chart-canvas" width="680" height="150"></canvas>
           </div>`
        : ""
    }

    <div style="display:flex;flex-direction:column;gap:0.6rem;">
      ${findingsHtml}
    </div>
  `;
}

function mountSingleWastageLab(cardEl) {
  const doc = cardEl.ownerDocument;
  ensureWastageLabStyles(doc);
  cardEl.setAttribute("data-lab-mounted", "true");

  let lastResult = null;
  let lastMeshBuffer = null;
  let lastMeshFileName = null;

  cardEl.innerHTML = `
    <div class="wlab-top-row">
      <div>
        <span class="designer-kicker">🧪 Client-Side Filament Wastage &amp; Thin-Wall Auditor (100% Local · Zero Uploads to Any Server)</span>
        <h3 style="margin:0.2rem 0 0;font-size:1.15rem;">Upload Any <code>.SCAD</code>, <code>.3MF</code>, or <code>.STL</code> File for Instant Wastage Diagnostics</h3>
      </div>
      <div class="wlab-controls">
        <label style="font-size:0.8rem;">Material:
          <select class="wlab-select wlab-material-select">
            <option value="pla" selected>PLA (1.24 g/cm³)</option>
            <option value="petg">PETG (1.27 g/cm³)</option>
            <option value="asa">ABS/ASA (1.05 g/cm³)</option>
          </select>
        </label>
        <label style="font-size:0.8rem;">$/kg:
          <input type="number" class="wlab-input wlab-price-input" value="22" min="5" max="120" step="1" style="width:62px;" />
        </label>
      </div>
    </div>

    <div class="wlab-dropzone" tabindex="0" role="button" aria-label="Upload .scad, .3mf, or .stl file">
      <div style="font-size:1.05rem;font-weight:700;">📂 Drag &amp; Drop your <code>.scad</code>, <code>.3mf</code>, or <code>.stl</code> file here — or click to browse</div>
      <div style="font-size:0.82rem;opacity:0.82;margin-top:0.25rem;">Checks wall thickness (<code>t̄ = 2V/A</code>), full-slab magnet floors, 51° vaulted cores, overhangs, and multi-color Prime Tower leaks.</div>
      <input type="file" class="wlab-file-input" accept=".scad,.3mf,.stl" style="display:none;" />
    </div>

    <div class="wlab-presets">
      <span style="font-size:0.8rem;opacity:0.82;">Try an instant sample:</span>
      ${WASTAGE_DEMO_PRESETS.map(
        (p) => `<button type="button" class="wlab-btn wlab-preset-btn" data-preset-id="${escapeHtmlSafe(p.id)}" title="${escapeHtmlSafe(p.description)}">${escapeHtmlSafe(p.label)}</button>`
      ).join("")}
      <button type="button" class="wlab-btn wlab-toggle-paste">✏️ Paste .SCAD Code</button>
    </div>

    <div class="wlab-paste-wrap" style="display:none;margin-bottom:0.8rem;">
      <textarea class="wlab-paste-box" placeholder="Paste your OpenSCAD (.scad) source code here..."></textarea>
      <button type="button" class="wlab-btn wlab-btn-primary wlab-run-paste">🔍 Analyze Pasted .SCAD</button>
    </div>

    <div class="wlab-status" style="font-size:0.84rem;opacity:0.85;"></div>
    <div class="wlab-results"></div>
  `;

  const dropzone = cardEl.querySelector(".wlab-dropzone");
  const fileInput = cardEl.querySelector(".wlab-file-input");
  const matSelect = cardEl.querySelector(".wlab-material-select");
  const priceInput = cardEl.querySelector(".wlab-price-input");
  const pasteWrap = cardEl.querySelector(".wlab-paste-wrap");
  const pasteBox = cardEl.querySelector(".wlab-paste-box");
  const statusEl = cardEl.querySelector(".wlab-status");
  const resultsEl = cardEl.querySelector(".wlab-results");

  function displayResult(res) {
    lastResult = res;
    statusEl.textContent = "";
    resultsEl.innerHTML = renderAuditResultHtml(res);

    if (res.kind === "mesh") {
      const canvas = resultsEl.querySelector(".wlab-chart-canvas");
      drawZProfileChart(canvas, res.zProfile);
    }

    for (const btn of resultsEl.querySelectorAll(".wlab-copy-fix")) {
      btn.addEventListener("click", async () => {
        const idx = Number(btn.getAttribute("data-fix-idx"));
        const snippet = res.findings?.[idx]?.fixSnippet || "";
        try {
          await navigator.clipboard?.writeText?.(snippet);
          btn.textContent = "✓ Copied!";
          setTimeout(() => { btn.textContent = "📋 Copy Fix"; }, 1400);
        } catch {
          btn.textContent = "Copy manually";
        }
      });
    }

    const dlBtn = resultsEl.querySelector(".wlab-download-report");
    dlBtn?.addEventListener("click", () => {
      const md = formatAuditReportMarkdown(res);
      const blob = new Blob([md], { type: "text/markdown;charset=utf-8" });
      const url = URL.createObjectURL(blob);
      const a = doc.createElement("a");
      a.href = url;
      a.download = `${res.fileName.replace(/\.[^.]+$/, "")}_wastage_audit.md`;
      a.click();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    });
  }

  async function handleFile(file) {
    if (!file) return;
    const name = file.name || "upload";
    const lower = name.toLowerCase();
    statusEl.textContent = `⏳ Analyzing ${name} locally in your browser…`;
    try {
      if (lower.endsWith(".scad")) {
        lastMeshBuffer = null;
        lastMeshFileName = null;
        const text = await file.text();
        pasteBox.value = text;
        displayResult(analyzeScadWastage(text, name));
      } else if (
        lower.endsWith(".3mf") ||
        lower.endsWith(".stl") ||
        lower.endsWith(".obj") ||
        lower.endsWith(".ply")
      ) {
        const buf = await file.arrayBuffer();
        lastMeshBuffer = buf;
        lastMeshFileName = name;
        const res = await analyzeMeshFileWastage(buf, name, {
          materialId: matSelect.value,
          pricePerKg: Number(priceInput.value) || 22,
        });
        displayResult(res);
      } else {
        statusEl.textContent = "⚠ Please upload a .scad, .3mf, .stl, .obj, or .ply file.";
      }
    } catch (err) {
      statusEl.textContent = `⚠ Could not analyze ${name}: ${err?.message || err}`;
    }
  }

  dropzone.addEventListener("click", () => fileInput.click());
  dropzone.addEventListener("keydown", (e) => {
    if (e.key === "Enter" || e.key === " ") {
      e.preventDefault();
      fileInput.click();
    }
  });
  fileInput.addEventListener("change", () => {
    if (fileInput.files?.[0]) handleFile(fileInput.files[0]);
  });
  dropzone.addEventListener("dragover", (e) => {
    e.preventDefault();
    dropzone.classList.add("is-dragover");
  });
  dropzone.addEventListener("dragleave", () => dropzone.classList.remove("is-dragover"));
  dropzone.addEventListener("drop", (e) => {
    e.preventDefault();
    dropzone.classList.remove("is-dragover");
    const f = e.dataTransfer?.files?.[0];
    if (f) handleFile(f);
  });

  const reRunMeshIfLoaded = async () => {
    if (!lastMeshBuffer || !lastMeshFileName) return;
    const res = await analyzeMeshFileWastage(lastMeshBuffer, lastMeshFileName, {
      materialId: matSelect.value,
      pricePerKg: Number(priceInput.value) || 22,
    });
    displayResult(res);
  };
  matSelect.addEventListener("change", reRunMeshIfLoaded);
  priceInput.addEventListener("change", reRunMeshIfLoaded);

  cardEl.querySelector(".wlab-toggle-paste").addEventListener("click", () => {
    pasteWrap.style.display = pasteWrap.style.display === "none" ? "block" : "none";
  });
  cardEl.querySelector(".wlab-run-paste").addEventListener("click", () => {
    if (!pasteBox.value.trim()) {
      statusEl.textContent = "⚠ Paste some OpenSCAD code first.";
      return;
    }
    lastMeshBuffer = null;
    displayResult(analyzeScadWastage(pasteBox.value, "pasted_model.scad"));
  });

  for (const btn of cardEl.querySelectorAll(".wlab-preset-btn")) {
    btn.addEventListener("click", async () => {
      const pid = btn.getAttribute("data-preset-id");
      if (pid === "bloated_scad") {
        lastMeshBuffer = null;
        pasteBox.value = SAMPLE_BLOATED_SCAD;
        displayResult(analyzeScadWastage(SAMPLE_BLOATED_SCAD, "bloated_desk_tray.scad"));
      } else if (pid === "optimized_scad") {
        lastMeshBuffer = null;
        pasteBox.value = SAMPLE_OPTIMIZED_SCAD;
        displayResult(analyzeScadWastage(SAMPLE_OPTIMIZED_SCAD, "optimized_thin_shell_dock.scad"));
      } else if (pid === "bloated_3mf") {
        statusEl.textContent = "⏳ Generating sample bloated .3MF archive…";
        const bytes = await buildSampleBloated3mfBytes();
        const buf = bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
        lastMeshBuffer = buf;
        lastMeshFileName = "bloated_solid_stand.3mf";
        const res = await analyzeMeshFileWastage(buf, lastMeshFileName, {
          materialId: matSelect.value,
          pricePerKg: Number(priceInput.value) || 22,
        });
        displayResult(res);
      }
    });
  }

  // Auto-load the bloated .SCAD sample on initial mount so visitors see live diagnostics immediately
  pasteBox.value = SAMPLE_BLOATED_SCAD;
  displayResult(analyzeScadWastage(SAMPLE_BLOATED_SCAD, "bloated_desk_tray.scad"));
}

/**
 * Pure benchmark sweep helper (zero DOM deps): runs QEM simplification across the 4
 * canonical detail tolerances (`0.01%`, `0.10%`, `1.0%`, `5.0%`) at a low target ratio
 * (just like PrintNexus's 16,128-triangle sphere tolerance showcase) so users & unit tests
 * can see how Detail Tolerance stops edge collapses early to protect surface accuracy.
 */
export function runToleranceBenchmarkSweep(
  trisFloat32,
  {
    targetRatio = 0.02,
    tolerancesPct = [0.01, 0.1, 1.0, 5.0],
    lockBedFloor = true,
    lockSharpCreases = true,
  } = {}
) {
  const rows = [];
  for (const tolPct of tolerancesPct) {
    const { metrics } = compressMeshTriangles(trisFloat32, {
      mode: "triangles",
      targetRatio,
      tolerancePct: tolPct,
      lockBedFloor,
      lockSharpCreases,
      lockBoundaries: true,
    });
    rows.push({
      tolerancePct: tolPct,
      isDefault: Math.abs(tolPct - 0.1) < 1e-5,
      originalTris: metrics.originalTris,
      compressedTris: metrics.compressedTris,
      reductionPct: metrics.reductionPct,
      compressedStlBytes: metrics.compressedStlBytes,
      estimated3mfBytes: metrics.estimated3mfBytes,
      maxDeviationMm: metrics.maxDeviationMm,
      effectiveToleranceMm: metrics.effectiveToleranceMm,
      nozzleVisibility: metrics.nozzleVisibility,
    });
  }
  return rows;
}

function formatByteLabel(bytes) {
  const b = Number(bytes) || 0;
  if (b >= 1_000_000) return `${(b / 1_000_000).toFixed(2)} MB`;
  if (b >= 1_000) return `${(b / 1_000).toFixed(1)} KB`;
  return `${b} B`;
}

function drawQemCrossSectionCanvas(canvas, { ratioPct, tolPct, maxDevMm, origTris, compTris, animStepRatio = 1.0, lockBed = true }) {
  if (!canvas || !canvas.getContext) return;
  const ctx = canvas.getContext("2d");
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  // Dark slate technical grid background
  ctx.fillStyle = "#090e17";
  ctx.fillRect(0, 0, w, h);
  ctx.strokeStyle = "rgba(148, 163, 184, 0.1)";
  ctx.lineWidth = 1;
  for (let gx = 24; gx < w; gx += 28) {
    ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, h); ctx.stroke();
  }
  for (let gy = 20; gy < h; gy += 28) {
    ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(w, gy); ctx.stroke();
  }

  const cx = w * 0.34;
  const cy = h * 0.54;
  const R = Math.min(w * 0.24, h * 0.36);
  const bedY = cy + R * 0.78;

  // Draw Z = 0 heated build plate line
  ctx.strokeStyle = "#10b981";
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(20, bedY);
  ctx.lineTo(cx + R + 45, bedY);
  ctx.stroke();
  ctx.fillStyle = "#10b981";
  ctx.font = "600 11px ui-monospace, monospace";
  ctx.fillText("Z = 0.00 mm Heated Build Plate (Locked Flat Contact Pad)", 24, bedY + 16);

  // 1. Draw 0.40 mm Nozzle Melt-Pool Tolerance Band (±0.05 mm visual reference ring)
  ctx.strokeStyle = "rgba(56, 189, 248, 0.24)";
  ctx.lineWidth = 8;
  ctx.beginPath();
  ctx.arc(cx, cy, R, Math.PI * 0.76, Math.PI * 2.24);
  ctx.stroke();

  // 2. Draw Original High-Poly Silhouette (Dashed Amber Circle clipped at Z=0 bed)
  ctx.save();
  ctx.setLineDash([5, 4]);
  ctx.strokeStyle = "#f59e0b";
  ctx.lineWidth = 2;
  ctx.beginPath();
  for (let i = 0; i <= 96; i++) {
    const a = (i / 96) * 2 * Math.PI;
    const px = cx + R * Math.cos(a);
    const py = Math.min(bedY, cy + R * Math.sin(a));
    if (i === 0) ctx.moveTo(px, py);
    else ctx.lineTo(px, py);
  }
  ctx.closePath();
  ctx.stroke();
  ctx.restore();

  // 3. Draw QEM-Simplified Polygon Silhouette (Teal Solid + Vertex Dots)
  // Effective polygon facet count scales smoothly with compressedTris & animation progress
  const fullSegments = 48;
  const targetSegments = Math.max(
    6,
    Math.min(48, Math.round(6 + 42 * Math.pow(compTris / Math.max(1, origTris), 0.45)))
  );
  const curSegments = Math.round(fullSegments - (fullSegments - targetSegments) * animStepRatio);
  const visualSagScale = Math.min(0.22, (tolPct / 100) * 3.8) * animStepRatio;

  const polyPts = [];
  for (let i = 0; i < curSegments; i++) {
    const a = (i / curSegments) * 2 * Math.PI;
    const rEff = R * (1 - visualSagScale * (0.5 + 0.5 * Math.sin(i * 1.7)));
    const px = cx + rEff * Math.cos(a);
    let py = cy + rEff * Math.sin(a);
    if (lockBed && py >= bedY - 4) {
      py = bedY;
    }
    polyPts.push([px, py]);
  }

  ctx.fillStyle = "rgba(45, 212, 191, 0.14)";
  ctx.strokeStyle = "#2dd4bf";
  ctx.lineWidth = 2.4;
  ctx.beginPath();
  for (let i = 0; i < polyPts.length; i++) {
    if (i === 0) ctx.moveTo(polyPts[i][0], polyPts[i][1]);
    else ctx.lineTo(polyPts[i][0], polyPts[i][1]);
  }
  ctx.closePath();
  ctx.fill();
  ctx.stroke();

  for (const [px, py] of polyPts) {
    const isBedLocked = lockBed && Math.abs(py - bedY) < 1.5;
    ctx.fillStyle = isBedLocked ? "#10b981" : "#5eead4";
    ctx.beginPath();
    ctx.arc(px, py, isBedLocked ? 3.6 : 2.6, 0, 2 * Math.PI);
    ctx.fill();
  }

  // 4. Right-Side Legend & Live QEM Math Box
  const lx = w * 0.63;
  ctx.fillStyle = "rgba(15, 23, 42, 0.92)";
  ctx.strokeStyle = "rgba(45, 212, 191, 0.35)";
  ctx.lineWidth = 1;
  ctx.fillRect(lx, 14, w - lx - 14, h - 28);
  ctx.strokeRect(lx, 14, w - lx - 14, h - 28);

  ctx.fillStyle = "#f8fafc";
  ctx.font = "700 12px system-ui, sans-serif";
  ctx.fillText("QEM Edge-Collapse & Nozzle Physics", lx + 12, 34);

  ctx.font = "11px ui-monospace, monospace";
  ctx.fillStyle = "#f59e0b";
  ctx.fillText("- - Amber Dashed: Original Surface", lx + 12, 54);
  ctx.fillStyle = "#2dd4bf";
  ctx.fillText("─── Teal Solid:   QEM Compressed", lx + 12, 71);
  ctx.fillStyle = "#38bdf8";
  ctx.fillText("███ Blue Band:    0.40mm Nozzle (±0.05mm)", lx + 12, 88);
  ctx.fillStyle = "#10b981";
  ctx.fillText(" ●  Green Nodes:  Z=0 Bed-Locked Vertices", lx + 12, 105);

  ctx.fillStyle = "#cbd5e1";
  ctx.fillText(`Quadric Error: ε(v*) = √(v*ᵀ(Qᵤ+Qᵥ)v*/W)`, lx + 12, 128);
  ctx.fillText(`Chord Sagitta: e = R·(1 - cos(π/N_facets))`, lx + 12, 145);
  ctx.fillStyle = "#5eead4";
  ctx.fillText(
    `Active Pass: ${Math.round(animStepRatio * 100)}% · ${compTris.toLocaleString()} tris (Max Δ ${maxDevMm} mm)`,
    lx + 12,
    166
  );
  ctx.fillStyle = "#94a3b8";
  ctx.fillText(`Target Keep: ${ratioPct}% | Tolerance: ${tolPct.toFixed(2)}%`, lx + 12, 183);
}

function mountQemCompressorLab(cardEl) {
  const doc = cardEl.ownerDocument;
  ensureWastageLabStyles(doc);
  cardEl.setAttribute("data-lab-mounted", "true");

  let sourceTris = buildSampleOrganicSphereTriangles({
    radiusMm: 30,
    latSegments: 32,
    lonSegments: 56,
    includeFloatingSpeck: true,
  });
  let activeFileName = "high_poly_organic_sphere.stl";
  let lastCompressedTris = sourceTris;
  let lastMetrics = null;
  let lastHygiene = null;
  let animTimer = null;
  let animProgress = 1.0;
  let animSpeed = 1.0;

  cardEl.innerHTML = `
    <div class="wlab-top-row">
      <div>
        <span class="designer-kicker">🗜 Interactive QEM 3D Mesh Compressor, Nozzle Tolerance &amp; .3MF vs. .STL Lab (100% Local in Browser)</span>
        <h3 style="margin:0.2rem 0 0;font-size:1.15rem;">Drop Any <code>.STL</code>, <code>.3MF</code>, <code>.OBJ</code>, or <code>.PLY</code> to Compress &amp; Compare Tolerance vs. 0.40 mm Nozzle</h3>
      </div>
      <div class="wlab-controls">
        <a class="wlab-btn wlab-btn-primary" href="../3mf-lab.html" style="text-decoration:none;">🔬 Open Full 3D WebGL &amp; WASM Studio</a>
      </div>
    </div>

    <div class="wlab-dropzone" tabindex="0" role="button" aria-label="Upload .stl, .3mf, .obj, or .ply file">
      <div style="font-size:1.02rem;font-weight:700;">📂 Drag &amp; Drop your <code>.STL</code>, <code>.3MF</code>, <code>.OBJ</code>, or <code>.PLY</code> here — or click to browse</div>
      <div style="font-size:0.81rem;opacity:0.82;margin-top:0.22rem;">Runs Garland–Heckbert Quadric Error Metric (QEM) simplification locally with <code>Z=0</code> bed locking, ≥35° sharp crease protection &amp; &lt;1% floating speck cleanup.</div>
      <input type="file" class="wlab-file-input" accept=".stl,.3mf,.obj,.ply" style="display:none;" />
    </div>

    <div class="wlab-presets" style="justify-content:space-between">
      <div style="display:flex;flex-wrap:wrap;gap:0.45rem;align-items:center">
        <span style="font-size:0.8rem;opacity:0.82;">Sample Models:</span>
        <button type="button" class="wlab-btn qem-sample-sphere">🌐 Dense Organic Sphere (3,476 tris + Floating Speck)</button>
        <button type="button" class="wlab-btn qem-sample-brick">📦 Multi-Color .3MF Pedestal</button>
      </div>
      <div style="display:flex;flex-wrap:wrap;gap:0.4rem;align-items:center">
        <button type="button" class="wlab-btn qem-replay-btn">▶ Replay QEM Collapse</button>
        <select class="wlab-select qem-speed-select" aria-label="Animation playback speed">
          <option value="0.25">0.25× Slow-Mo</option>
          <option value="0.5">0.5× Half Speed</option>
          <option value="1" selected>1.0× Normal</option>
        </select>
      </div>
    </div>

    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:0.75rem;margin-bottom:0.85rem;padding:0.75rem;border-radius:10px;background:rgba(15,23,42,0.65);border:1px solid rgba(148,163,184,0.25)">
      <div>
        <div style="display:flex;justify-content:space-between;font-size:0.82rem;margin-bottom:0.25rem">
          <strong>Triangles to Keep (%)</strong>
          <code class="qem-ratio-readout">30%</code>
        </div>
        <input type="range" class="qem-ratio-slider contraption-range-input" min="2" max="100" step="1" value="30" style="width:100%" />
        <div style="font-size:0.75rem;opacity:0.78;margin-top:0.2rem">Lower target allows more reduction until stopped by Detail Tolerance.</div>
      </div>

      <div>
        <div style="display:flex;justify-content:space-between;font-size:0.82rem;margin-bottom:0.25rem">
          <strong>Detail Tolerance (% of Size)</strong>
          <code class="qem-tol-readout">0.10%</code>
        </div>
        <input type="range" class="qem-tol-slider contraption-range-input" min="0.01" max="5.00" step="0.01" value="0.10" style="width:100%" />
        <div style="display:flex;gap:0.3rem;flex-wrap:wrap;margin-top:0.3rem">
          <button type="button" class="wlab-btn qem-tol-preset" data-tol="0.01" style="padding:0.18rem 0.45rem;font-size:0.74rem">0.01% Ultra</button>
          <button type="button" class="wlab-btn qem-tol-preset" data-tol="0.10" style="padding:0.18rem 0.45rem;font-size:0.74rem">0.10% (0.4mm Nozzle)</button>
          <button type="button" class="wlab-btn qem-tol-preset" data-tol="1.00" style="padding:0.18rem 0.45rem;font-size:0.74rem">1.0% Smooth</button>
          <button type="button" class="wlab-btn qem-tol-preset" data-tol="5.00" style="padding:0.18rem 0.45rem;font-size:0.74rem">5.0% Low-Poly</button>
        </div>
      </div>

      <div style="display:flex;flex-direction:column;gap:0.32rem;font-size:0.8rem;justify-content:center">
        <label style="display:flex;align-items:center;gap:0.35rem;cursor:pointer">
          <input type="checkbox" class="qem-lock-bed" checked /> Lock <code>Z=0</code> Bed Floor &amp; Boundaries
        </label>
        <label style="display:flex;align-items:center;gap:0.35rem;cursor:pointer">
          <input type="checkbox" class="qem-lock-crease" checked /> Lock Sharp Mechanical Creases (≥ 35°)
        </label>
        <label style="display:flex;align-items:center;gap:0.35rem;cursor:pointer">
          <input type="checkbox" class="qem-clean-specks" checked /> Remove &lt;1% Floating Debris Specks
        </label>
      </div>
    </div>

    <div class="wlab-chart-wrap" style="margin-bottom:0.85rem">
      <canvas class="qem-visual-canvas" width="760" height="205" style="width:100%;height:205px;display:block;border-radius:8px"></canvas>
    </div>

    <div class="qem-kpis-wrap"></div>
    <div class="qem-sweep-table-wrap" style="margin-top:0.85rem"></div>

    <div class="wlab-actions-row" style="margin-top:0.85rem">
      <button type="button" class="wlab-btn wlab-btn-primary qem-dl-stl">⬇ Download Compressed Binary .STL</button>
      <button type="button" class="wlab-btn qem-dl-3mf">⬇ Download Compact 1-Color .3MF (3–5× Smaller)</button>
    </div>
  `;

  const dropzone = cardEl.querySelector(".wlab-dropzone");
  const fileInput = cardEl.querySelector(".wlab-file-input");
  const ratioSlider = cardEl.querySelector(".qem-ratio-slider");
  const ratioReadout = cardEl.querySelector(".qem-ratio-readout");
  const tolSlider = cardEl.querySelector(".qem-tol-slider");
  const tolReadout = cardEl.querySelector(".qem-tol-readout");
  const lockBedChk = cardEl.querySelector(".qem-lock-bed");
  const lockCreaseChk = cardEl.querySelector(".qem-lock-crease");
  const cleanSpecksChk = cardEl.querySelector(".qem-clean-specks");
  const canvas = cardEl.querySelector(".qem-visual-canvas");
  const kpisWrap = cardEl.querySelector(".qem-kpis-wrap");
  const sweepWrap = cardEl.querySelector(".qem-sweep-table-wrap");
  const speedSelect = cardEl.querySelector(".qem-speed-select");

  function redrawCanvasOnly() {
    if (!lastMetrics) return;
    drawQemCrossSectionCanvas(canvas, {
      ratioPct: Number(ratioSlider.value),
      tolPct: Number(tolSlider.value),
      maxDevMm: lastMetrics.maxDeviationMm,
      origTris: lastHygiene?.inputTris || lastMetrics.originalTris,
      compTris: lastMetrics.compressedTris,
      animStepRatio: animProgress,
      lockBed: lockBedChk.checked,
    });
  }

  function runCompressionAndRender({ animate = false } = {}) {
    const ratioPct = Number(ratioSlider.value) || 30;
    const tolPct = Number(tolSlider.value) || 0.1;
    ratioReadout.textContent = `${ratioPct}%`;
    tolReadout.textContent = `${tolPct.toFixed(2)}%`;

    const { triangles: cleaned, report: hygiene } = repairAndCleanMesh(sourceTris, {
      removeFloatingSpecks: cleanSpecksChk.checked,
      fixInvertedNormals: cleanSpecksChk.checked,
    });
    const { triangles: comp, metrics } = compressMeshTriangles(cleaned, {
      mode: "triangles",
      targetRatio: ratioPct / 100,
      tolerancePct: tolPct,
      lockBedFloor: lockBedChk.checked,
      lockBoundaries: lockBedChk.checked,
      lockSharpCreases: lockCreaseChk.checked,
    });

    lastCompressedTris = comp;
    lastMetrics = metrics;
    lastHygiene = hygiene;

    const ratio3mf = (metrics.compressedStlBytes / Math.max(1, metrics.estimated3mfBytes)).toFixed(1);
    kpisWrap.innerHTML = `
      <div class="wlab-kpi-grid">
        <div class="wlab-kpi">
          <span class="wlab-kpi-label">Triangles Kept</span>
          <span class="wlab-kpi-val">${hygiene.inputTris.toLocaleString()} → ${metrics.compressedTris.toLocaleString()} (-${metrics.reductionPct}%)</span>
        </div>
        <div class="wlab-kpi">
          <span class="wlab-kpi-label">Binary .STL (50 B/tri)</span>
          <span class="wlab-kpi-val">${formatByteLabel(84 + hygiene.inputTris * 50)} → ${formatByteLabel(metrics.compressedStlBytes)}</span>
        </div>
        <div class="wlab-kpi">
          <span class="wlab-kpi-label">DEFLATE .3MF (~12.5 B/tri)</span>
          <span class="wlab-kpi-val" style="color:#2dd4bf">${formatByteLabel(metrics.estimated3mfBytes)} (${ratio3mf}× smaller!)</span>
        </div>
        <div class="wlab-kpi">
          <span class="wlab-kpi-label">Max Surface Deviation</span>
          <span class="wlab-kpi-val">Δ ${metrics.maxDeviationMm} mm (${metrics.nozzleVisibility.badge})</span>
        </div>
        <div class="wlab-kpi">
          <span class="wlab-kpi-label">Mesh Hygiene Repair</span>
          <span class="wlab-kpi-val">${hygiene.floatingSpecksRemoved > 0 ? `🧹 -${hygiene.floatingSpecksRemoved} speck (${hygiene.floatingSpeckTrisRemoved} tris)` : "✓ Clean Topology"}</span>
        </div>
      </div>
    `;

    // Compute live 4-tolerance benchmark sweep on the current cleaned mesh
    const sweepRows = runToleranceBenchmarkSweep(cleaned, {
      targetRatio: 0.01,
      lockBedFloor: lockBedChk.checked,
      lockSharpCreases: lockCreaseChk.checked,
    });

    sweepWrap.innerHTML = `
      <div style="font-size:0.82rem;font-weight:700;margin-bottom:0.4rem">
        📐 Live Detail-Tolerance Guard Benchmark on <code>${escapeHtmlSafe(activeFileName)}</code> (with Triangles to Keep set to 1%):
      </div>
      <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:0.55rem">
        ${sweepRows
          .map(
            (r) => `
          <div class="wlab-kpi" style="${r.isDefault ? "border-color:#2dd4bf;background:rgba(45,212,191,0.08)" : ""}">
            <div style="display:flex;justify-content:space-between;align-items:center">
              <strong>${r.tolerancePct}% Tolerance</strong>
              ${r.isDefault ? '<span class="wlab-sev-pill" style="background:#0d9488;color:#fff">0.4mm Default</span>' : ""}
            </div>
            <div style="font-size:1.1rem;font-weight:800;margin:0.25rem 0">${r.compressedTris.toLocaleString()} <span style="font-size:0.78rem;font-weight:400">tris kept</span></div>
            <div style="font-size:0.76rem;opacity:0.85">STL: <code>${formatByteLabel(r.compressedStlBytes)}</code> · 3MF: <strong style="color:#2dd4bf"><code>${formatByteLabel(r.estimated3mfBytes)}</code></strong></div>
            <div style="font-size:0.74rem;opacity:0.78;margin-top:0.15rem">Max Δ: <code>${r.maxDeviationMm} mm</code> (${escapeHtmlSafe(r.nozzleVisibility.badge)})</div>
          </div>
        `
          )
          .join("")}
      </div>
    `;

    if (animate) {
      if (animTimer) clearInterval(animTimer);
      animProgress = 0.0;
      redrawCanvasOnly();
      const stepDelta = 0.05 * animSpeed;
      animTimer = setInterval(() => {
        animProgress = Math.min(1.0, animProgress + stepDelta);
        redrawCanvasOnly();
        if (animProgress >= 1.0) {
          clearInterval(animTimer);
          animTimer = null;
        }
      }, 40);
    } else {
      animProgress = 1.0;
      redrawCanvasOnly();
    }
  }

  ratioSlider.addEventListener("input", () => runCompressionAndRender({ animate: false }));
  tolSlider.addEventListener("input", () => runCompressionAndRender({ animate: false }));
  lockBedChk.addEventListener("change", () => runCompressionAndRender({ animate: false }));
  lockCreaseChk.addEventListener("change", () => runCompressionAndRender({ animate: false }));
  cleanSpecksChk.addEventListener("change", () => runCompressionAndRender({ animate: false }));
  speedSelect.addEventListener("change", () => {
    animSpeed = Number(speedSelect.value) || 1.0;
  });

  for (const btn of cardEl.querySelectorAll(".qem-tol-preset")) {
    btn.addEventListener("click", () => {
      tolSlider.value = btn.getAttribute("data-tol") || "0.10";
      runCompressionAndRender({ animate: true });
    });
  }

  cardEl.querySelector(".qem-replay-btn")?.addEventListener("click", () => {
    runCompressionAndRender({ animate: true });
  });

  cardEl.querySelector(".qem-sample-sphere")?.addEventListener("click", () => {
    sourceTris = buildSampleOrganicSphereTriangles({
      radiusMm: 30,
      latSegments: 32,
      lonSegments: 56,
      includeFloatingSpeck: true,
    });
    activeFileName = "high_poly_organic_sphere.stl";
    runCompressionAndRender({ animate: true });
  });

  cardEl.querySelector(".qem-sample-brick")?.addEventListener("click", async () => {
    const bytes = await buildSampleBloated3mfBytes();
    const parsed = await parseUploadedMeshBuffer(bytes, "heavy_solid_desk_pedestal.3mf");
    sourceTris = parsed.triangles;
    activeFileName = "heavy_solid_desk_pedestal.3mf";
    runCompressionAndRender({ animate: true });
  });

  async function handleMeshFile(file) {
    if (!file) return;
    const buf = await file.arrayBuffer();
    const parsed = await parseUploadedMeshBuffer(buf, file.name);
    sourceTris = parsed.triangles;
    activeFileName = file.name;
    runCompressionAndRender({ animate: true });
  }

  dropzone.addEventListener("click", () => fileInput.click());
  fileInput.addEventListener("change", () => {
    if (fileInput.files?.[0]) handleMeshFile(fileInput.files[0]);
  });
  dropzone.addEventListener("dragover", (e) => {
    e.preventDefault();
    dropzone.classList.add("is-dragover");
  });
  dropzone.addEventListener("dragleave", () => dropzone.classList.remove("is-dragover"));
  dropzone.addEventListener("drop", (e) => {
    e.preventDefault();
    dropzone.classList.remove("is-dragover");
    if (e.dataTransfer?.files?.[0]) handleMeshFile(e.dataTransfer.files[0]);
  });

  cardEl.querySelector(".qem-dl-stl")?.addEventListener("click", () => {
    const stlBytes = trianglesToBinaryStl(lastCompressedTris, activeFileName);
    const blob = new Blob([stlBytes], { type: "model/stl" });
    const url = URL.createObjectURL(blob);
    const a = doc.createElement("a");
    a.href = url;
    a.download = `${activeFileName.replace(/\.[^.]+$/, "")}_compressed.stl`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });

  cardEl.querySelector(".qem-dl-3mf")?.addEventListener("click", async () => {
    const threemfBytes = await trianglesToSingleColor3mf(lastCompressedTris, {
      objectName: activeFileName.replace(/\.[^.]+$/, ""),
    });
    const blob = new Blob([threemfBytes], { type: "model/3mf" });
    const url = URL.createObjectURL(blob);
    const a = doc.createElement("a");
    a.href = url;
    a.download = `${activeFileName.replace(/\.[^.]+$/, "")}_compact.3mf`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });

  runCompressionAndRender({ animate: false });
}

export function mountWastageAnalyzerLabs(containerEl) {
  if (!containerEl || typeof containerEl.querySelectorAll !== "function") return 0;
  const cards = containerEl.querySelectorAll('[data-component="wastage-lab"]');
  let mounted = 0;
  for (const card of cards) {
    if (card.getAttribute("data-lab-mounted") === "true") continue;
    const labId = (card.getAttribute("data-lab-id") || "").toLowerCase();
    if (labId === "qem-mesh-compressor") {
      mountQemCompressorLab(card);
    } else {
      mountSingleWastageLab(card);
    }
    mounted++;
  }
  return mounted;
}

// ============================================================================
// Standard FDM 3D-Printing & Sourced Hardware Library (fdm_std.scad)
// ============================================================================
// Foundational OpenSCAD library for Bambu Lab FDM 3D printing, synthesizing
// open-source best practices from:
//   - BelfrySCAD/BOSL2 ($slop per-side fit calibration & bearing tables)
//   - nophead/NopSCADlib (polyhole circumference compensation & 45-deg teardrops)
//   - ISO 273 / ISO 4762 / ISO 4032 (metric screw clearances, SHCS & hex nuts)
//   - CNC Kitchen / SPIROL / Voron (heat-set threaded insert bores & bosses)
//   - Supermagnete (neodymium disc magnet pockets with 45-deg vaulted roofs)
//
// Compatible with `include <BOSL2/std.scad>` via `OPENSCADPATH=lib`.
// ============================================================================

/* [Hidden] */
include <BOSL2/std.scad>

$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;
$slop = 0.15; // Per-side calibrated printer allowance (mm); drives BOSL2 get_slop()
eps = 0.02;   // Boolean cutter overlap epsilon to prevent coplanar z-fighting

// --- Bambu Lab 0.4 mm Nozzle FDM Reference Constants (mm) ---
FDM_NOZZLE_D            = 0.40;
FDM_LAYER_H             = 0.20;
FDM_MIN_WALL_LIGHT      = 1.20; // 3 perimeters at 0.4 mm nozzle
FDM_MIN_WALL_STRUCTURAL = 1.60; // 4 perimeters at 0.4 mm nozzle
FDM_ELEPHANT_CHAMFER    = 0.50; // Recommended 45-deg bottom edge chamfer on Z=0

// --- Calibrated Per-Side Fit Clearances (PLA / Silk PLA / PETG) ---
FDM_CLEARANCE_PRESS     = 0.12; // Permanent interference press fit per side
FDM_CLEARANCE_SNUG      = 0.20; // Glue-optional snug tenon / mortise fit per side
FDM_CLEARANCE_SLIP      = 0.25; // Close running / sliding drawer fit per side
FDM_CLEARANCE_HINGE     = 0.38; // Print-in-place or hinged door radial/axial gap
FDM_FILAMENT_PIN_D      = 1.75; // Raw 1.75 mm filament hinge pin nominal diameter

// --- Multi-Color 3MF Layer Export Router ---
// Set render_color = "all" for full multi-color preview, or override via CLI
// (-D 'render_color="#f59e0b"') to isolate one filament color per .3MF file.
render_color = "all";

module st_color(c) {
    if (render_color == "all" || render_color == c) {
        color(c) children();
    }
}

// ============================================================================
// 1. NOPHEAD POLYHOLE & TEARDROP BORE COMPENSATION (NopSCADlib Standard)
// ============================================================================
// OpenSCAD inscribes polygonal cylinders inside the true circle, undersizing
// bores by cos(180 / n). These helpers circumscribe the polygon instead.

// Compensated polygon radius given nominal radius `r`
function st_poly_r(r, n = 32) = r / cos(180 / n);

// Compensated polygon radius given nominal diameter `d`
function r_poly(d, n = 32) = (d * 0.5) / cos(180 / n);

// Compensated polygon diameter given nominal diameter `d`
function d_poly(d, n = 32) = d / cos(180 / n);

// Recommended facet count for a polyhole of diameter `d` (nophead formula)
function fdm_poly_n(d) = max(12, min(64, ceil(PI * d / 0.4)));

// Vertical polyhole cylinder that prints true-to-diameter on FDM machines
module fdm_poly_cylinder(h, d, n = undef, center = false) {
    fn_eff = is_undef(n) ? fdm_poly_n(d) : n;
    cylinder(h = h, r = r_poly(d, fn_eff), center = center, $fn = fn_eff);
}

// 2D 45-degree teardrop profile for support-free horizontal bores (apex at +Y) via BOSL2 teardrop2d()
module fdm_teardrop_2d(d, truncate = true) {
    teardrop2d(
        d = d,
        ang = 45,
        cap_h = truncate ? (d * 0.575) : undef,
        $fn = max(24, fdm_poly_n(d))
    );
}

// 3D horizontal teardrop bore along the Y axis (centered at X=0, Z=0)
module fdm_teardrop_bore_y(len, d, truncate = true, center = true) {
    rotate([-90, 0, 0])
        linear_extrude(height = len, center = center, convexity = 4)
            fdm_teardrop_2d(d = d, truncate = truncate);
}

// ============================================================================
// 2. SOURCED METRIC FASTENERS (ISO 273 / ISO 4762 SHCS / ISO 4032 HEX NUTS)
// ============================================================================
// Table schema: [nom_d, close_d, medium_d, free_d, shcs_head_d, shcs_head_h, nut_af, nut_h, tap_d]
function fdm_metric_spec(m = "M3") =
    (m == "M2")   ? [2.0, 2.2, 2.4, 2.6,  3.8, 2.0,  4.0, 1.6, 1.60] :
    (m == "M2.5") ? [2.5, 2.7, 2.9, 3.1,  4.5, 2.5,  5.0, 2.0, 2.05] :
    (m == "M3")   ? [3.0, 3.2, 3.4, 3.6,  5.5, 3.0,  5.5, 2.4, 2.50] :
    (m == "M4")   ? [4.0, 4.3, 4.5, 4.8,  7.0, 4.0,  7.0, 3.2, 3.30] :
    (m == "M5")   ? [5.0, 5.3, 5.5, 5.8,  8.5, 5.0,  8.0, 4.7, 4.20] :
    (m == "M6")   ? [6.0, 6.4, 6.6, 7.0, 10.0, 6.0, 10.0, 5.2, 5.00] :
    (m == "M8")   ? [8.0, 8.4, 9.0, 10.0, 13.0, 8.0, 13.0, 6.8, 6.80] :
    assert(false, str("Unsupported metric size: ", m));

function fdm_metric_clearance_d(m = "M3", fit = "medium") =
    let(spec = fdm_metric_spec(m))
    (fit == "close")  ? spec[1] :
    (fit == "medium") ? spec[2] :
    (fit == "free")   ? spec[3] :
    (fit == "tap")    ? spec[8] :
    assert(false, str("Unsupported screw fit class: ", fit));

// Vertical screw clearance hole with optional counterbore (and 45-deg self-supporting taper when inverted)
module fdm_screw_hole(m = "M3", h = 12.0, fit = "medium", counterbore_h = 0, inverted_counterbore = false) {
    spec = fdm_metric_spec(m);
    bore_d = fdm_metric_clearance_d(m, fit);
    head_d = spec[4] + 0.5;
    translate([0, 0, -eps]) {
        fdm_poly_cylinder(h = h + eps * 2, d = bore_d);
        if (counterbore_h > 0) {
            if (inverted_counterbore) {
                cylinder(h = counterbore_h + eps, d = head_d, $fn = 32);
                // 45-deg self-supporting conical transition from counterbore to shaft
                translate([0, 0, counterbore_h])
                    cylinder(h = (head_d - bore_d) * 0.5 + eps, d1 = head_d, d2 = bore_d, $fn = 32);
            } else {
                translate([0, 0, h - counterbore_h])
                    cylinder(h = counterbore_h + eps * 2, d = head_d, $fn = 32);
            }
        }
    }
}

// ISO 4032 hex nut trap cutter (oriented on Z=0 or at arbitrary Z) via BOSL2 hexagon()
module fdm_captive_nut_trap(m = "M3", z_pos = 0, af_clearance = 0.20, h_clearance = 0.25) {
    spec = fdm_metric_spec(m);
    af = spec[6] + af_clearance;
    nh = spec[7] + h_clearance;
    up(z_pos - eps)
        linear_extrude(height = nh + eps * 2)
            hexagon(id = af);
}

// ============================================================================
// 3. HEAT-SET THREADED INSERTS (CNC Kitchen / Ruthex / Voron Standard)
// ============================================================================
// Table schema: [bore_d, insert_l, rec_hole_depth, min_wall_t, suggested_boss_od]
function fdm_heatset_spec(m = "M3") =
    (m == "M2")       ? [3.2, 3.0, 4.0, 1.3,  6.2] :
    (m == "M2.5")     ? [4.0, 4.0, 5.0, 1.6,  7.8] :
    (m == "M3")       ? [4.0, 5.7, 6.7, 1.6,  7.8] :
    (m == "M3_VORON") ? [4.4, 4.0, 5.0, 1.6,  8.2] :
    (m == "M4")       ? [5.7, 8.1, 9.1, 2.1, 10.5] :
    (m == "M5")       ? [6.5, 9.5, 10.5, 2.6, 12.3] :
    assert(false, str("Unsupported heat-set insert size: ", m));

// Blind heat-set insert pocket opening at Z = z_top going downward
module fdm_heatset_hole(m = "M3", z_top = 8.0, depth = undef, lead_chamfer = 0.5) {
    spec = fdm_heatset_spec(m);
    bore_d = spec[0];
    h_eff = is_undef(depth) ? spec[2] : depth;
    translate([0, 0, z_top - h_eff]) {
        fdm_poly_cylinder(h = h_eff + eps, d = bore_d);
        if (lead_chamfer > 0) {
            translate([0, 0, h_eff - lead_chamfer])
                cylinder(h = lead_chamfer + eps, d1 = bore_d, d2 = bore_d + lead_chamfer * 1.6, $fn = 28);
        }
    }
}

// Standalone cylindrical boss sized for a heat-set insert on Z = 0
module fdm_heatset_boss(m = "M3", h = undef, base_chamfer = 0.8) {
    spec = fdm_heatset_spec(m);
    od = spec[4];
    h_eff = is_undef(h) ? (spec[2] + 1.2) : h;
    difference() {
        union() {
            cylinder(h = h_eff, d = od, $fn = 36);
            if (base_chamfer > 0) {
                cylinder(h = base_chamfer, d1 = od + base_chamfer * 2, d2 = od, $fn = 36);
            }
        }
        fdm_heatset_hole(m = m, z_top = h_eff);
    }
}

// ============================================================================
// 4. BALL BEARING POCKETS (BOSL2 / igus Standard Trade Sizes)
// ============================================================================
// Table schema: [bore_id, outer_od, width]
function fdm_bearing_spec(code = "608") =
    (code == "608")   ? [ 8.0, 22.0, 7.0] :
    (code == "623")   ? [ 3.0, 10.0, 4.0] :
    (code == "625")   ? [ 5.0, 16.0, 5.0] :
    (code == "626")   ? [ 6.0, 19.0, 6.0] :
    (code == "688")   ? [ 8.0, 16.0, 5.0] :
    (code == "6000")  ? [10.0, 26.0, 8.0] :
    (code == "MR105") ? [ 5.0, 10.0, 4.0] :
    assert(false, str("Unsupported bearing trade size: ", code));

module fdm_bearing_pocket(code = "608", z_base = 0, radial_clearance = 0.12, axial_clearance = 0.20) {
    spec = fdm_bearing_spec(code);
    od = spec[1] + radial_clearance * 2;
    w = spec[2] + axial_clearance;
    translate([0, 0, z_base - eps])
        fdm_poly_cylinder(h = w + eps * 2, d = od, n = 48);
}

// ============================================================================
// 5. DFM BOTTOM CHAMFER & DESIGN CONSTRAINT ASSERTIONS
// ============================================================================

// Cylinder with a 45-degree bottom chamfer on Z=0 via BOSL2 cyl() to eliminate elephant's foot
module fdm_chamfer_cylinder(h, d, chamfer_bot = FDM_ELEPHANT_CHAMFER, chamfer_top = 0, $fn = 48) {
    cb = min(chamfer_bot, h * 0.45);
    ct = min(chamfer_top, h * 0.45);
    cyl(h = h, d = d, chamfer1 = cb, chamfer2 = ct, anchor = BOT, $fn = $fn);
}

// Defensive assertion helper for minimum printable wall thickness
module fdm_assert_wall(t, min_t = FDM_MIN_WALL_LIGHT, name = "wall_t") {
    assert(t >= min_t, str(name, " (", t, " mm) must be >= ", min_t, " mm for 0.4 mm FDM nozzle"));
}

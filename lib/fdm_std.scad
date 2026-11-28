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

// ============================================================================
// 6. MULTI-MODE STRUCTURAL LIGHTWEIGHTING & 45-DEG VAULTED CORE ENGINE
// ============================================================================
// Carves self-supporting 45-deg pyramidal/conical structural lattice pockets
// into solid bases, plaques, docks, pedestals, and rotors.
//
// Supported `mode` values:
//   - "honeycomb"     : Hexagonal cell core ($fn=6) — isotropic planar compression & shear
//   - "isogrid"       : Aerospace 0/+60/-60 deg triangular truss ($fn=3) — bending & torsion
//   - "ortho_rib"     : Orthogonal X/Y box-girder & I-beam pockets ($fn=4) — axial bending
//   - "diamond_truss" : 45-deg diagonal X-braced shear-web cells ($fn=4) — cantilever shear
//   - "radial_web"    : Polar concentric rings & radial spokes — circular/rotary parts
//   - "solid"         : 100% solid core (no cavities subtracted)
//
// Every cell terminates in a >=50.7-deg (<=39.3-deg from vertical) pyramid apex
// (r2 = 0), adding 0.0 mm^2 of steep overhang while reducing filament volume and
// forcing the slicer to generate continuous internal perimeter rib walls.
// ============================================================================

function _fdm_cell_in_bounds(cx, cy, r_bound, w_in, d_in, cr_in, shape = "rect") =
    (w_in <= r_bound * 2 || d_in <= r_bound * 2) ? false :
    (shape == "circle") ? (norm([cx, cy]) + r_bound <= min(w_in, d_in) * 0.5) :
    (shape == "hex") ? (
        let(r_apothem = w_in * 0.5 * 0.8660254)
        (abs(cy) + r_bound <= r_apothem) &&
        (abs(cx * 0.8660254 + cy * 0.5) + r_bound <= r_apothem) &&
        (abs(cx * 0.8660254 - cy * 0.5) + r_bound <= r_apothem)
    ) :
    (
        (abs(cx) + r_bound <= w_in * 0.5) &&
        (abs(cy) + r_bound <= d_in * 0.5) &&
        (
            (cr_in <= r_bound) ? (
                (abs(cx) + r_bound <= w_in * 0.5 - cr_in * 0.35) ||
                (abs(cy) + r_bound <= d_in * 0.5 - cr_in * 0.35)
            ) : (
                let(
                    qx = max(0.0, abs(cx) - (w_in * 0.5 - cr_in)),
                    qy = max(0.0, abs(cy) - (d_in * 0.5 - cr_in))
                )
                (qx == 0.0 || qy == 0.0 || (norm([qx, qy]) + r_bound <= cr_in))
            )
        )
    );

function _fdm_cell_clear_circles(cx, cy, r_bound, keepouts, idx = 0) =
    (idx >= len(keepouts)) ? true :
    let(k = keepouts[idx])
    (norm([cx - k[0], cy - k[1]]) < k[2] + r_bound) ? false :
    _fdm_cell_clear_circles(cx, cy, r_bound, keepouts, idx + 1);

function _fdm_cell_clear_boxes(cx, cy, r_bound, boxes, idx = 0) =
    (idx >= len(boxes)) ? true :
    let(
        b  = boxes[idx],
        dx = max(0.0, abs(cx - b[0]) - b[2] * 0.5),
        dy = max(0.0, abs(cy - b[1]) - b[3] * 0.5)
    )
    (norm([dx, dy]) < r_bound) ? false :
    _fdm_cell_clear_boxes(cx, cy, r_bound, boxes, idx + 1);

function _fdm_pt_in_zones(px, py, zones, idx = 0) =
    (idx >= len(zones)) ? false :
    let(z = zones[idx])
    (
        (len(z) == 3)
        ? (norm([px - z[0], py - z[1]]) <= z[2])
        : (abs(px - z[0]) <= z[2] * 0.5 && abs(py - z[1]) <= z[3] * 0.5)
    ) ? true :
    _fdm_pt_in_zones(px, py, zones, idx + 1);

function _fdm_cell_in_zones(cx, cy, r_bound, zones) =
    (len(zones) == 0) ? true :
    (
        _fdm_pt_in_zones(cx, cy, zones) &&
        _fdm_pt_in_zones(cx + r_bound, cy, zones) &&
        _fdm_pt_in_zones(cx - r_bound, cy, zones) &&
        _fdm_pt_in_zones(cx, cy + r_bound, zones) &&
        _fdm_pt_in_zones(cx, cy - r_bound, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.72, cy + r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.72, cy + r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.72, cy - r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.72, cy - r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.50, cy, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.50, cy, zones) &&
        _fdm_pt_in_zones(cx, cy + r_bound * 0.50, zones) &&
        _fdm_pt_in_zones(cx, cy - r_bound * 0.50, zones)
    );

function _fdm_cell_allowed(cx, cy, r_bound, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones = []) =
    _fdm_cell_in_bounds(cx, cy, r_bound, w_in, d_in, cr_in, shape) &&
    _fdm_cell_in_zones(cx, cy, r_bound, zones) &&
    (keepout_r <= 0.0 || norm([cx, cy]) >= keepout_r + r_bound) &&
    _fdm_cell_clear_circles(cx, cy, r_bound, keepouts) &&
    _fdm_cell_clear_boxes(cx, cy, r_bound, keepout_boxes);

// Single 3D self-supporting convex prism + pyramid cell cutter on Z = z_base
module _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, fn_cell = 6, rot_deg = 0) {
    rotate([0, 0, rot_deg])
        hull() {
            down(eps)
                cylinder(h = h_wall + eps, r = r_cell, $fn = fn_cell);
            up(h_wall)
                cylinder(h = h_cone, r1 = r_cell, r2 = 0.0, $fn = fn_cell);
        }
}

module fdm_structural_core_cutter(
    w = 70.0,
    d = 50.0,
    h = 3.2,
    mode = "honeycomb",
    cell_size = 5.2,
    rib_t = 1.6,
    rim_w = 3.0,
    corner_r = 6.0,
    shape = "rect",
    keepout_r = 0.0,
    keepouts = [],
    keepout_boxes = [],
    zones = [],
    offset_xy = [0.0, 0.0],
    z_base = 0.0,
    target_color = "#1e293b"
) {
    if (mode != "solid" && h >= 1.2 && (render_color == "all" || render_color == target_color)) {
        w_in  = (len(zones) > 0) ? w : (w - 2.0 * rim_w);
        d_in  = (len(zones) > 0) ? d : (d - 2.0 * rim_w);
        cr_in = (len(zones) > 0) ? 0.0 : max(0.0, corner_r - rim_w);
        h_wall_min = min(0.85, max(0.40, h * 0.22));
        h_cone_max = max(0.75, h - h_wall_min);
        // Roof slope >= 50.9 deg from horizontal (<= 39.1 deg from vertical -> 0 steep overhang)
        r_in_limit = h_cone_max / 1.23;

        translate([offset_xy[0], offset_xy[1], z_base])
        color(target_color) {
            if (mode == "honeycomb") {
                r_in   = min(cell_size * 0.5, r_in_limit);
                r_cell = r_in / 0.8660254;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                pitch_x = 2.0 * r_in + rib_t;
                pitch_y = pitch_x * 0.8660254;
                nx = ceil((w_in * 0.5) / pitch_x) + 1;
                ny = ceil((d_in * 0.5) / pitch_y) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        cx = (c + ((abs(r) % 2 == 1) ? 0.5 : 0.0)) * pitch_x;
                        cy = r * pitch_y;
                        if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 6, 0);
                    }
            } else if (mode == "isogrid") {
                // Equilateral triangular truss ($fn=3): r_in = 0.5 * r_cell, side = 3.4641 * r_in
                r_in   = min(cell_size * 0.45, r_in_limit);
                r_cell = r_in * 2.0;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                dx = 1.7320508 * r_in + rib_t * 1.1547005;
                dy = 3.0 * r_in + rib_t;
                nx = ceil((w_in * 0.5) / dx) + 2;
                ny = ceil((d_in * 0.5) / dy) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        up_tri = ((abs(c) % 2) == 0);
                        cx = c * dx;
                        cy = r * dy + (up_tri ? (-0.5 * r_in) : (0.5 * r_in));
                        rot_a = up_tri ? 90 : -90;
                        if (_fdm_cell_allowed(cx, cy, r_cell * 0.88, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 3, rot_a);
                    }
            } else if (mode == "ortho_rib") {
                // Orthogonal X/Y box-girder pockets ($fn=4 rotated 45 deg): r_in = 0.7071068 * r_cell
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.7071068;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                pitch  = 2.0 * r_in + rib_t;
                nx = ceil((w_in * 0.5) / pitch) + 1;
                ny = ceil((d_in * 0.5) / pitch) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        cx = c * pitch;
                        cy = r * pitch;
                        if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 4, 45);
                    }
            } else if (mode == "diamond_truss") {
                // 45-deg diagonal X-braced diamond shear-web pockets ($fn=4 unrotated on checkerboard lattice)
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.7071068;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                d_step = r_cell + 0.7071068 * rib_t;
                nx = ceil((w_in * 0.5) / d_step) + 1;
                ny = ceil((d_in * 0.5) / d_step) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx])
                        if ((abs(r + c) % 2) == 0) {
                            cx = c * d_step;
                            cy = r * d_step;
                            if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                                translate([cx, cy, 0])
                                    _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 4, 0);
                        }
            } else if (mode == "radial_web") {
                // Polar concentric rings & radial spokes around center hub
                r_max  = max(w_in, d_in) * 0.5;
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.8660254;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                r_step = 2.0 * r_in + rib_t;
                r_min  = max(keepout_r, (keepout_r > 0.0) ? keepout_r : (r_cell + rib_t));
                n_rings = max(1, ceil((r_max - r_min) / r_step));

                if (keepout_r <= 0.0 && _fdm_cell_allowed(0, 0, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                    _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 6, 0);

                for (ring_i = [0 : n_rings - 1]) {
                    r_ring = r_min + r_cell + ring_i * r_step;
                    if (r_ring <= r_max) {
                        spokes = max(6, floor((2.0 * PI * r_ring) / (2.0 * r_in + rib_t)));
                        for (s = [0 : spokes - 1]) {
                            ang = s * (360.0 / spokes) + ((ring_i % 2 == 1) ? (180.0 / spokes) : 0.0);
                            cx = r_ring * cos(ang);
                            cy = r_ring * sin(ang);
                            if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones))
                                translate([cx, cy, 0])
                                    _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, 6, ang + 30);
                        }
                    }
                }
            }
        }
    }
}

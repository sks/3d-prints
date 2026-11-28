// ============================================================================
// Star Trek LCARS, Starfleet & Mechanical Gadget Library (startrek_lcars.scad)
// ============================================================================
// Shared parametric 2D/3D primitives for 3D-printable Star Trek everyday
// gadgets: LCARS swept elbows, Starfleet Delta insignia, compliant clicky
// ratchet rings & pawls, rotary detent hubs, S-flexure springs, and 45-deg
// self-supporting neodymium magnet pockets (6x2 mm and 8x3 mm).
// ============================================================================

$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;
eps = 0.02;

// --- Starfleet & LCARS Multi-Color Palette ---
ST_HULL_DARK    = "#1e293b";
ST_HULL_GREY    = "#64748b";
ST_STAR_SILVER  = "#e2e8f0";
ST_LCARS_GOLD   = "#f59e0b";
ST_LCARS_AMBER  = "#f97316";
ST_CMD_RED      = "#ef4444";
ST_SCI_BLUE     = "#0284c7";
ST_WARP_CYAN    = "#22d3ee";
ST_LCARS_VIOLET = "#a855f7";
ST_BORG_GREEN   = "#10b981";
ST_BAJOR_COPPER = "#d97706";

// --- Per-Color 3MF Export Filter ---
// Set render_color = "all" for full multi-color model, or pass a specific hex code
// (e.g. -D 'render_color="#f59e0b"') to isolate that color's geometry into its own .3MF file!
render_color = "all";

module st_color(c) {
    if (render_color == "all" || render_color == c) {
        color(c) children();
    }
}

// --- Polyhole compensation for accurate FDM bores ---
function st_poly_r(r, n = 32) = r / cos(180 / n);

// ============================================================================
// 1. 2D GEOMETRIC & STAR TREK MOTIF PRIMITIVES
// ============================================================================

module st_rounded_rect_2d(w, h, r = 3.0) {
    cr = min(r, min(w, h) * 0.48);
    offset(r = cr, $fn = 28)
        square([max(0.2, w - 2 * cr), max(0.2, h - 2 * cr)], center = true);
}

module st_lcars_pill_2d(w, h) {
    st_rounded_rect_2d(w, h, min(w, h) * 0.49);
}

module st_hex_2d(af) {
    circle(r = af / sqrt(3), $fn = 6);
}

module st_oct_2d(span) {
    rotate([0, 0, 22.5])
        circle(r = span / (2 * cos(22.5)), $fn = 8);
}

// Iconic asymmetric Starfleet Delta arrowhead silhouette centered at (0, 0)
module st_delta_2d(w = 36, h = 48, rounding = 1.2) {
    s_x = w / 36.0;
    s_y = h / 48.0;
    offset(r = rounding, $fn = 24)
        offset(r = -rounding, $fn = 24)
            scale([s_x, s_y])
                polygon(points = [
                    [  0.0,  24.0],   // Apex
                    [ 16.5, -21.0],   // Right wingtip
                    [  5.0, -11.5],   // Right inner notch
                    [  0.5,  -8.2],   // Center arch peak
                    [ -4.5, -13.0],   // Left inner notch
                    [-17.2, -23.5]    // Asymmetric lower-left wingtip
                ]);
}

// Classic LCARS swept corner elbow in 2D
module st_lcars_elbow_2d(w = 80, h = 55, col_w = 18, bar_h = 11, r_out = 14, r_in = 7) {
    difference() {
        st_rounded_rect_2d(w, h, r_out);
        translate([col_w * 0.5 + 1.0, -bar_h * 0.5 - 1.0])
            st_rounded_rect_2d(w - col_w + 2.0, h - bar_h + 2.0, r_in);
    }
}

// Klingon 3-pointed Trefoil emblem in 2D
module st_klingon_trefoil_2d(r = 28) {
    union() {
        circle(r = r * 0.34, $fn = 36);
        for (a = [90, 210, 330]) {
            rotate([0, 0, a])
                polygon(points = [
                    [0, r * 0.16],
                    [r * 0.98, 0],
                    [0, -r * 0.16],
                    [-r * 0.15, 0]
                ]);
        }
    }
}

// Vulcan IDIC (Circle + Triangle + Bar) in 2D
module st_vulcan_idic_2d(r = 26) {
    union() {
        difference() {
            circle(r = r * 0.72, $fn = 56);
            circle(r = r * 0.52, $fn = 56);
        }
        translate([0, -r * 0.08])
            polygon(points = [
                [0, r * 0.96],
                [-r * 0.78, -r * 0.58],
                [ r * 0.78, -r * 0.58]
            ]);
    }
}

// Ratchet / Click-Gear 2D Profile (rounded teeth for smooth compliant clicking)
module st_ratchet_wheel_2d(r_pitch = 16, teeth = 12, tooth_h = 1.6) {
    union() {
        circle(r = r_pitch - tooth_h * 0.45, $fn = max(36, teeth * 4));
        for (i = [0 : teeth - 1]) {
            rotate([0, 0, i * 360 / teeth])
                hull() {
                    translate([r_pitch - tooth_h * 0.5, 0])
                        circle(r = tooth_h * 0.75, $fn = 16);
                    translate([r_pitch + tooth_h * 0.45, 0])
                        circle(r = tooth_h * 0.38, $fn = 16);
                }
        }
    }
}

// Internal Ratchet Ring 2D (teeth pointing inward from r_inner)
module st_internal_ratchet_2d(r_outer = 26, r_inner = 20, teeth = 12, tooth_h = 1.3) {
    union() {
        difference() {
            circle(r = r_outer, $fn = 64);
            circle(r = r_inner + tooth_h * 0.35, $fn = 64);
        }
        for (i = [0 : teeth - 1]) {
            rotate([0, 0, i * 360 / teeth])
                hull() {
                    translate([r_inner + tooth_h * 0.4, 0])
                        circle(r = tooth_h * 0.65, $fn = 16);
                    translate([r_inner - tooth_h * 0.45, 0])
                        circle(r = tooth_h * 0.38, $fn = 16);
                }
        }
    }
}

// Compliant Cantilever Clicker Pawl in 2D (attaches at x=0, tip at [arm_len, tip_offset])
module st_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    union() {
        // Anchor root fillet
        translate([1.2, 0])
            square([2.8, arm_w + 1.6], center = true);
        // Flexural beam
        hull() {
            translate([1.5, 0]) circle(d = arm_w, $fn = 16);
            translate([arm_len - 1.5, 0]) circle(d = arm_w, $fn = 16);
        }
        // Detent tooth nub
        hull() {
            translate([arm_len - 1.5, 0]) circle(d = arm_w, $fn = 16);
            translate([arm_len, -tip_drop]) circle(r = tip_r, $fn = 20);
        }
    }
}

// S-Curve Compliant Spring Beam in 2D connecting (-span_x/2, 0) to (+span_x/2, 0)
module st_s_spring_2d(span_x = 16, amp_y = 4.5, beam_w = 1.6) {
    q = span_x * 0.25;
    union() {
        hull() {
            translate([-span_x * 0.5, 0]) circle(d = beam_w + 0.6, $fn = 16);
            translate([-q, amp_y]) circle(d = beam_w, $fn = 16);
        }
        hull() {
            translate([-q, amp_y]) circle(d = beam_w, $fn = 16);
            translate([ q, -amp_y]) circle(d = beam_w, $fn = 16);
        }
        hull() {
            translate([ q, -amp_y]) circle(d = beam_w, $fn = 16);
            translate([ span_x * 0.5, 0]) circle(d = beam_w + 0.6, $fn = 16);
        }
    }
}

// ============================================================================
// 2. 3D MAGNET POCKETS & MECHANICAL CONNECTORS (100% SUPPORT-FREE)
// ============================================================================

// Underside Press-Fit Neodymium Magnet Pocket on Z=0 with 45-deg Conical Roof
// Default: 8x3 mm magnet (d = 8.28 mm, h = 3.2 mm) or 6x2 mm (d = 6.28 mm, h = 2.2 mm)
module st_mag_pocket_bottom(d = 8.28, h = 3.2) {
    r = st_poly_r(d * 0.5, 32);
    translate([0, 0, -eps]) {
        cylinder(h = h + eps, r = r, $fn = 32);
        translate([0, 0, h - eps])
            cylinder(h = r * 0.92, r1 = r, r2 = 0, $fn = 32);
    }
}

// Top-open Magnet Pocket at z = z_top going down by h
module st_mag_pocket_top(z_top, d = 8.28, h = 3.2) {
    r = st_poly_r(d * 0.5, 32);
    translate([0, 0, z_top - h])
        cylinder(h = h + eps * 2, r = r, $fn = 32);
}

// Horizontal Teardrop Magnet Pocket (self-supporting at 45 deg for vertical walls)
module st_mag_pocket_side_y(d = 8.28, depth = 3.2) {
    r = d * 0.5;
    rotate([-90, 0, 0])
        translate([0, 0, -eps])
            linear_extrude(height = depth + eps * 2)
                union() {
                    circle(r = r, $fn = 28);
                    polygon([
                        [-r * 0.707, -r * 0.707],
                        [ r * 0.707, -r * 0.707],
                        [ 0,         -r * 1.38]
                    ]);
                }
}

// First-Layer Breakaway Print Sprue / Living Hinge Strap on Z=0
// Connects adjacent Z=0 components into 1 watertight manifold shell for printing;
// snip with flush cutters after printing to release rotating/sliding parts!
module st_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
    linear_extrude(height = h, convexity = 4)
        hull() {
            translate(p1) circle(d = w, $fn = 16);
            translate(p2) circle(d = w, $fn = 16);
        }
}

// Chamfered Snap-Fit Rotary Axle Post on Z=0..total_h
module st_rotary_axle_post(base_z = 0, post_r = 4.8, post_h = 8.0, flange_r = 7.2, flange_h = 2.4) {
    translate([0, 0, base_z]) {
        cylinder(h = flange_h, r = flange_r, $fn = 36);
        cylinder(h = flange_h + post_h - 1.0, r = post_r, $fn = 36);
        // Top lead-in chamfer + subtle snap lip
        translate([0, 0, flange_h + post_h - 1.2])
            cylinder(h = 1.2, r1 = post_r + 0.18, r2 = post_r - 0.6, $fn = 36);
    }
}

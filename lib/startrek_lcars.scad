// ============================================================================
// Star Trek LCARS, Starfleet & Mechanical Gadget Library (startrek_lcars.scad)
// ============================================================================
// Shared parametric 2D/3D primitives for 3D-printable Star Trek everyday
// gadgets: LCARS swept elbows, Starfleet Delta insignia, compliant clicky
// ratchet rings & pawls, rotary detent hubs, S-flexure springs, and 45-deg
// self-supporting neodymium magnet pockets (6x2 mm and 8x3 mm).
// ============================================================================

include <fdm_std.scad>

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

// ============================================================================
// 1. 2D GEOMETRIC & STAR TREK MOTIF PRIMITIVES (Powered by BOSL2)
// ============================================================================

module st_rounded_rect_2d(w, h, r = 3.0) {
    cr = max(0.0, min(r, min(w, h) * 0.48));
    rect([max(0.2, w), max(0.2, h)], rounding = cr, $fn = 28);
}

module st_lcars_pill_2d(w, h) {
    st_rounded_rect_2d(w, h, min(w, h) * 0.49);
}

module st_hex_2d(af) {
    hexagon(id = af);
}

module st_oct_2d(span) {
    octagon(id = span);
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
        right(col_w * 0.5 + 1.0)
            fwd(bar_h * 0.5 + 1.0)
                st_rounded_rect_2d(w - col_w + 2.0, h - bar_h + 2.0, r_in);
    }
}

// Klingon 3-pointed Trefoil emblem in 2D
module st_klingon_trefoil_2d(r = 28) {
    union() {
        circle(r = r * 0.34, $fn = 36);
        zrot_copies(rots = [90, 210, 330])
            polygon(points = [
                [0, r * 0.16],
                [r * 0.98, 0],
                [0, -r * 0.16],
                [-r * 0.15, 0]
            ]);
    }
}

// Vulcan IDIC (Circle + Triangle + Bar) in 2D
module st_vulcan_idic_2d(r = 26) {
    union() {
        difference() {
            circle(r = r * 0.72, $fn = 56);
            circle(r = r * 0.52, $fn = 56);
        }
        fwd(r * 0.08)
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
        zrot_copies(n = teeth)
            hull() {
                right(r_pitch - tooth_h * 0.5)
                    circle(r = tooth_h * 0.75, $fn = 16);
                right(r_pitch + tooth_h * 0.45)
                    circle(r = tooth_h * 0.38, $fn = 16);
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
        zrot_copies(n = teeth)
            hull() {
                right(r_inner + tooth_h * 0.4)
                    circle(r = tooth_h * 0.65, $fn = 16);
                right(r_inner - tooth_h * 0.45)
                    circle(r = tooth_h * 0.38, $fn = 16);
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
// 2. 3D MAGNET POCKETS & MECHANICAL CONNECTORS (100% SUPPORT-FREE, BOSL2)
// ============================================================================

// Underside Press-Fit Neodymium Magnet Pocket on Z=0 with 45-deg Conical Roof
// Default: 8x3 mm magnet (d = 8.28 mm, h = 3.2 mm) or 6x2 mm (d = 6.28 mm, h = 2.2 mm)
module st_mag_pocket_bottom(d = 8.28, h = 3.2) {
    r = st_poly_r(d * 0.5, 32);
    r_top = min(1.5, r * 0.36);
    down(eps) {
        cylinder(h = h + eps, r = r, $fn = 32);
        up(h - eps)
            cylinder(h = (r - r_top) * 0.72, r1 = r, r2 = r_top, $fn = 32);
    }
}

// Top-open Magnet Pocket at z = z_top going down by h
module st_mag_pocket_top(z_top, d = 8.28, h = 3.2) {
    r = st_poly_r(d * 0.5, 32);
    up(z_top - h)
        cylinder(h = h + eps * 2, r = r, $fn = 32);
}

// Horizontal Teardrop Magnet Pocket (self-supporting at 45 deg for vertical walls via BOSL2 teardrop2d)
module st_mag_pocket_side_y(d = 8.28, depth = 3.2) {
    rotate([-90, 0, 0])
        down(eps)
            linear_extrude(height = depth + eps * 2)
                zrot(180)
                    teardrop2d(d = d, ang = 45, $fn = 28);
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
    up(base_z) {
        cylinder(h = flange_h, r = flange_r, $fn = 36);
        cylinder(h = flange_h + post_h - 1.0, r = post_r, $fn = 36);
        // Top lead-in chamfer + subtle snap lip
        up(flange_h + post_h - 1.2)
            cylinder(h = 1.2, r1 = post_r + 0.18, r2 = post_r - 0.6, $fn = 36);
    }
}

// ============================================================================
// 3. VERIFIED FUNCTIONAL MECHANISM PRIMITIVES (FLUSH ROTARY LIDS, DOVETAILS, JAWS)
// ============================================================================

// Negative cutter for an underside rotary lid/bezel ratchet socket on Z=0 that
// tapers at 45 deg into the snap-axle bore (zero unsupported overhang, seats flush!).
// IMPORTANT: Call `st_rotary_ratchet_nubs(...)` OUTSIDE the `difference()` block after
// subtracting this socket so the pocket cutter does not erase the detent nubs!
module st_rotary_ratchet_socket(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.4,
    axle_clear = 0.25,
    total_h = 8.0
) {
    r_sock = r_pitch + tooth_h * 0.55 + 0.65;
    r_bore = axle_r + axle_clear;
    cone_h = max(0.4, r_sock - r_bore);
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.3, r = r_sock, $fn = 48);
    translate([0, 0, h_ratchet + 0.05])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 48);
    translate([0, 0, -0.5])
        cylinder(h = total_h + 1.0, r = r_bore, $fn = 36);
}

// Positive inward compliant click-detent nubs for a Z=0 rotary lid/bezel socket.
// Add this OUTSIDE the `difference()` block of Part B!
module st_rotary_ratchet_nubs(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_nub = 2.7,
    nub_r = 0.85,
    angles = [0, 120, 240]
) {
    r_nub_center = r_pitch + tooth_h * 0.55 + 0.55;
    for (a = angles)
        rotate([0, 0, a])
            translate([r_nub_center, 0, 0])
                cylinder(h = h_nub, r = nub_r, $fn = 16);
}

// Captive 45-deg dovetail guide rail pair for vertical sliding signs, webcam shutters & tags
module st_dovetail_rail_pair(
    len = 58.0,
    rail_y = 15.8,
    base_z = 4.6,
    rail_w = 4.5,
    rail_h = 2.4,
    overhang = 0.8,
    detent_xs = [-16.0, 14.0],
    detent_r = 0.95
) {
    for (sy = [-1, 1])
        translate([0, sy * rail_y, base_z - 0.2]) {
            hull() {
                linear_extrude(height = 0.2)
                    st_lcars_pill_2d(len, rail_w);
                translate([0, -sy * overhang, rail_h])
                    linear_extrude(height = 0.2)
                        st_lcars_pill_2d(len, rail_w + overhang * 2);
            }
            for (dx = detent_xs)
                translate([dx, -sy * (rail_w * 0.5 + 0.25), 0])
                    cylinder(h = rail_h + 0.2, r = detent_r, $fn = 16);
        }
}

// Captive 45-deg beveled sliding shutter plate on Z=0 with compliant flexure relief slots
module st_dovetail_shutter_plate(
    w = 46.0,
    h_bot = 26.0,
    thickness = 2.4,
    bevel = 1.1,
    corner_r = 3.5,
    relief_len = 18.0,
    relief_w = 1.4,
    relief_inset = 3.0
) {
    difference() {
        hull() {
            linear_extrude(height = 0.3)
                st_rounded_rect_2d(w, h_bot, corner_r);
            translate([0, 0, thickness - 0.3])
                linear_extrude(height = 0.3)
                    st_rounded_rect_2d(w, h_bot - bevel * 2, corner_r);
        }
        for (sy = [-1, 1])
            translate([0, sy * (h_bot * 0.5 - relief_inset), -0.5])
                linear_extrude(height = thickness + 1.0)
                    st_lcars_pill_2d(relief_len, relief_w);
    }
}

// 2D front-to-back pass-through cable channel with narrowed compliant front pinch jaw & relief slits
module st_pass_through_cable_jaw_2d(dock_depth = 52.0, cord_d = 4.4, throat_ratio = 0.78) {
    union() {
        // Front narrowed compliant pinch throat (clicks cable in and retains connector head!)
        translate([0, -dock_depth * 0.28])
            square([cord_d * throat_ratio, dock_depth * 0.56], center = true);
        // Circular cable parking pocket
        translate([0, -1.0])
            circle(d = cord_d + 0.4, $fn = 28);
        // Rear pass-through channel exiting the back of the dock (+Y)
        translate([0, dock_depth * 0.26])
            square([cord_d + 0.2, dock_depth * 0.56], center = true);
        // Flanking flexure relief slits for compliant spring action
        for (sx = [-1, 1])
            translate([sx * (cord_d * (throat_ratio + 0.02)), -dock_depth * 0.17])
                st_lcars_pill_2d(1.3, 15.0);
    }
}


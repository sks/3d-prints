// ============================================================================
// Star Trek Main Engineering & Sci-Fi Room Decor Library (engineering_decor_lib.scad)
// ============================================================================
// Extends `startrek_lcars.scad` with architectural room-decor & hardware
// primitives for a software engineer's battlestation:
//   - Renter-friendly 3M Command-Strip underside recesses (17 x 52 x 1.2 mm)
//   - Self-supporting wall-screw keyhole slots (45-deg vaulted cavity)
//   - 12.4 mm WS2812B / COB LED strip channels with compliant retention tabs
//   - 0.8 mm (4-layer) printable translucent PLA light-diffuser windows
//   - 14.1 x 14.1 mm Cherry MX mechanical switch sockets
//   - Interlocking hexagonal bulkhead wall-tile geometry & dovetail couplers
// ============================================================================

include <startrek_lcars.scad>

// --- Extended Sci-Fi Room Decor Color Palette ---
ER_EXPANSE_SLATE  = "#334155";
ER_NOSTROMO_OLIVE = "#4d7c0f";
ER_TRON_CYAN      = "#06b6d4";
ER_N7_CRIMSON     = "#dc2626";
ER_DIFFUSER_WHITE = "#f8fafc";

// Default translucent PLA light-diffuser membrane thickness (4 layers at 0.20 mm)
ER_DIFFUSER_H = 0.8;

// Polyhole diameter helper: returns compensated radius for desired diameter d
function r_poly(d, n = 32) = st_poly_r(d * 0.5, n);

// Convenience 2D pill & chamfered-rectangle primitives
module st_pill_2d(w, h) {
    st_lcars_pill_2d(w, h);
}

module st_chamfer_rect_2d(w, h, c = 4.0) {
    ch = min(c, min(w, h) * 0.45);
    polygon(points = [
        [-w / 2 + ch, -h / 2],
        [ w / 2 - ch, -h / 2],
        [ w / 2,      -h / 2 + ch],
        [ w / 2,       h / 2 - ch],
        [ w / 2 - ch,  h / 2],
        [-w / 2 + ch,  h / 2],
        [-w / 2,       h / 2 - ch],
        [-w / 2,      -h / 2 + ch]
    ]);
}

// ============================================================================
// 1. WALL-MOUNTING & LED LIGHTING HARDWARE CUTTERS (100% SUPPORT-FREE ON Z=0)
// ============================================================================

// Renter-friendly 3M Command-Strip Recess on Z=0 (1.0-1.4 mm shallow recess)
module er_command_strip_recess(w = 17.0, l = 50.0, depth = 1.0) {
    translate([0, 0, -eps])
        linear_extrude(height = depth + eps)
            st_rounded_rect_2d(w, l, 2.5);
}

// Through-Plate Countersunk Wall-Screw Keyhole (prints vertically in Z -> zero overhangs!)
module er_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.6, shaft_d = 4.5, slot_len = 8.0) {
    h_eff = (total_h != undef) ? total_h : plate_h;
    translate([0, 0, -0.5]) {
        // Lower screw-head entry hole
        cylinder(h = h_eff + 2.0, d = head_d, $fn = 28);
        // Upper sliding lock slot
        hull() {
            cylinder(h = h_eff + 2.0, d = shaft_d, $fn = 24);
            translate([0, slot_len, 0])
                cylinder(h = h_eff + 2.0, d = shaft_d, $fn = 24);
        }
        // Top countersink recess for screw head at locked position
        translate([0, slot_len, 2.4])
            cylinder(h = h_eff + 2.0, d = head_d + 0.6, $fn = 28);
    }
}

// 12.4 mm WS2812B / COB Addressable LED Strip Channel (open at top or bottom)
module er_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0) {
    translate([0, 0, -eps])
        linear_extrude(height = depth + eps, convexity = 4)
            st_rounded_rect_2d(len, strip_w, 1.5);
}

// Standard 14.1 x 14.1 mm Cherry MX Mechanical Keyboard Switch Socket
module er_cherry_mx_socket(z_start = 2.0, depth = 12.0) {
    translate([0, 0, z_start])
        linear_extrude(height = depth + eps)
            square([14.1, 14.1], center = true);
}

// ============================================================================
// 2. ARCHITECTURAL & SCI-FI BULKHEAD 2D/3D MOTIFS
// ============================================================================

// Starfleet Corps of Engineers Gear + Delta Emblem in 2D
module er_sce_gear_delta_2d(r_gear = 22.0, r_outer = undef, teeth = 16) {
    r_eff = (r_outer != undef) ? r_outer : r_gear;
    union() {
        difference() {
            st_ratchet_wheel_2d(r_eff, teeth, 1.8);
            circle(r = r_eff - 5.2, $fn = 56);
        }
        translate([0, 1.5])
            st_delta_2d(r_eff * 1.15, r_eff * 1.45, 0.9);
    }
}

// Simplified Starship Cutaway Silhouette (Saucer + Neck + Engineering Hull + Warp Nacelle) in 2D
module er_starship_msd_2d(scale_f = 1.0, w = undef, h = undef) {
    sf = (w != undef) ? (w / 115.0) : scale_f;
    scale([sf, sf])
        union() {
            // Primary Saucer Section (left)
            hull() {
                translate([-52.0, 10.0]) circle(d = 7.0, $fn = 24);
                translate([-20.0, 13.0]) circle(d = 12.0, $fn = 28);
                translate([ -6.0,  9.0]) circle(d = 6.0, $fn = 24);
            }
            // Bridge module
            translate([-24.0, 17.5])
                st_lcars_pill_2d(16.0, 5.5);
            // Dorsal neck
            hull() {
                translate([-15.0, 9.0]) circle(d = 7.0, $fn = 20);
                translate([ -4.0, -5.0]) circle(d = 9.0, $fn = 20);
            }
            // Secondary Engineering Hull & Deflector Dish
            hull() {
                translate([-14.0, -9.0]) circle(d = 11.0, $fn = 28);
                translate([ 26.0, -11.0]) circle(d = 9.0, $fn = 24);
            }
            // Warp Nacelle Pylon & Upper Warp Nacelle
            hull() {
                translate([6.0, -8.0]) circle(d = 6.0, $fn = 20);
                translate([18.0, 11.0]) circle(d = 6.0, $fn = 20);
            }
            translate([26.0, 13.5])
                st_lcars_pill_2d(54.0, 8.5);
        }
}

// Interlocking Dovetail Tab 2D (centered at origin, pointing +X)
module er_dovetail_tab_2d(neck_w = 8.0, tip_w = 11.5, head_w = undef, len = 6.0, clearance = 0.0) {
    tw = ((head_w != undef) ? head_w : tip_w) - 2 * clearance;
    nw = neck_w - 2 * clearance;
    polygon(points = [
        [0,   -nw * 0.5],
        [len, -tw * 0.5],
        [len,  tw * 0.5],
        [0,    nw * 0.5]
    ]);
}

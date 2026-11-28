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

// Convenience 2D pill & chamfered-rectangle primitives (BOSL2 rect)
module st_pill_2d(w, h) {
    st_lcars_pill_2d(w, h);
}

module st_chamfer_rect_2d(w, h, c = 4.0) {
    ch = max(0.0, min(c, min(w, h) * 0.45));
    rect([max(0.2, w), max(0.2, h)], chamfer = ch);
}

// ============================================================================
// 1. WALL-MOUNTING & LED LIGHTING HARDWARE CUTTERS (100% SUPPORT-FREE ON Z=0)
// ============================================================================

// Renter-friendly 3M Command-Strip Recess on Z=0 (1.0-1.4 mm shallow recess)
module er_command_strip_recess(w = 17.0, l = 50.0, depth = 1.0) {
    down(eps)
        linear_extrude(height = depth + eps)
            st_rounded_rect_2d(w, l, 2.5);
}

// Blind Rear Wall-Screw Keyhole Slot (100% support-free 45-deg vaulted cavity on Z=0;
// NEVER punches holes through the front decorative LCARS/sci-fi face!)
module er_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0) {
    h_eff = (total_h != undef) ? total_h : plate_h;
    lip_h = 1.6;
    undercut_h = min(3.4, max(2.2, h_eff - 2.2));
    apex_h = min(5.4, max(3.2, h_eff - 1.2));
    union() {
        // 1. Lower circular screw-head entry pocket (at y = 0) with 45-deg self-supporting roof
        down(eps)
            cylinder(h = undercut_h + eps, d = head_d, $fn = 28);
        up(undercut_h - eps)
            cylinder(h = (apex_h - undercut_h) + eps, d1 = head_d, d2 = 2.4, $fn = 28);

        // 2. Narrow rear shaft slot through the Z=0..lip_h retaining wall
        down(eps)
            hull() {
                cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
                back(slot_len)
                    cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
            }

        // 3. Internal screw-head undercut track (z = lip_h .. undercut_h) + 45-deg vaulted ceiling
        up(lip_h)
            hull() {
                cylinder(h = undercut_h - lip_h + eps, d = head_d + 0.4, $fn = 28);
                back(slot_len)
                    cylinder(h = undercut_h - lip_h + eps, d = head_d + 0.4, $fn = 28);
                up(apex_h - lip_h)
                    cylinder(h = 0.2, d = 2.2, $fn = 20);
                back(slot_len)
                    up(apex_h - lip_h)
                        cylinder(h = 0.2, d = 2.2, $fn = 20);
            }
    }
}

// 12.4 mm WS2812B / COB Addressable LED Strip Channel (open at top or bottom)
module er_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0) {
    down(eps)
        linear_extrude(height = depth + eps, convexity = 4)
            st_rounded_rect_2d(len, strip_w, 1.5);
}

// Standard 14.0 x 14.0 mm Cherry MX Mechanical Switch Socket with 1.5 mm top latch plate
// and 45-deg self-supporting under-plate clip undercut + pin clearance chamber
module er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = undef) {
    z_top = (plate_z != undef) ? plate_z : (z_start + depth);
    latch_h = 1.5;
    undercut_top = z_top - latch_h;
    undercut_bot = max(2.4, z_start);
    union() {
        // Top 1.5 mm precision switch-mount bezel hole (14.05 x 14.05 mm)
        translate([0, 0, undercut_top - 0.2])
            linear_extrude(height = latch_h + 1.5)
                square([14.05, 14.05], center = true);
        // 45-deg transition & wider under-plate latch clearance chamber (14.4 x 15.8 mm)
        if (undercut_top > undercut_bot + 1.2) {
            hull() {
                translate([0, 0, undercut_top - 0.1])
                    linear_extrude(height = 0.1)
                        square([14.05, 14.05], center = true);
                translate([0, 0, undercut_top - 1.2])
                    linear_extrude(height = 0.1)
                        square([14.5, 15.8], center = true);
            }
            translate([0, 0, undercut_bot])
                linear_extrude(height = (undercut_top - 1.1) - undercut_bot)
                    square([14.5, 15.8], center = true);
        }
    }
}

// Printable Starfleet LCARS Beveled Cherry MX Keycap (printed top-up on Z=0 with
// bridged cross-stem socket + 45-deg internal dome)
module er_cherry_mx_keycap(w = 17.4, d = 17.4, h = 7.6) {
    stem_h = 4.2;
    difference() {
        union() {
            // Outer beveled keycap shell
            hull() {
                linear_extrude(height = 1.0)
                    st_rounded_rect_2d(w, d, 2.2);
                translate([0, 0, h - 0.8])
                    linear_extrude(height = 0.8)
                        st_rounded_rect_2d(w - 2.6, d - 2.6, 2.0);
            }
        }
        // Underside hollow skirt around the central cross-stem column (45-deg roof)
        difference() {
            hull() {
                translate([0, 0, -eps])
                    linear_extrude(height = 2.4)
                        st_rounded_rect_2d(w - 2.8, d - 2.8, 1.4);
                translate([0, 0, stem_h + 1.2])
                    linear_extrude(height = 0.2)
                        st_rounded_rect_2d(7.2, 7.2, 1.2);
            }
            // Keep the central Cherry MX stem boss solid
            translate([0, 0, -eps])
                cylinder(h = stem_h + 1.6, d = 6.0, $fn = 28);
        }
        // Cherry MX '+' cross-stem mortise (4.15 x 1.32 mm + 1.32 x 4.15 mm)
        translate([0, 0, -eps])
            linear_extrude(height = stem_h + eps) {
                square([4.20, 1.34], center = true);
                square([1.34, 4.20], center = true);
            }
        // Bottom lead-in chamfer on cross stem
        translate([0, 0, -eps])
            cylinder(h = 0.5, d1 = 4.6, d2 = 1.4, $fn = 20);
    }
}

// Compliant Omega (Ω) Snap-In Cable Cutout Profile in 2D (opening at +Y, center of bore at [0,0])
module er_cable_omega_cutout_2d(bore_d = 6.8, throat_w = 4.8, flare_w = 7.6, throat_h = 3.2) {
    union() {
        // Circular cable seating chamber
        circle(d = bore_d, $fn = 28);
        // Narrow elastic snap-in throat
        translate([0, bore_d * 0.32])
            square([throat_w, throat_h], center = true);
        // Outer flared entry funnel
        hull() {
            translate([0, bore_d * 0.32 + throat_h * 0.35])
                square([throat_w, 0.4], center = true);
            translate([0, bore_d * 0.32 + throat_h * 0.85])
                square([flare_w, 0.6], center = true);
        }
    }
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

// Screen-Accurate Starship Master Systems Display (MSD) Cutaway Silhouette in 2D
// (Constitution/Galaxy-class longitudinal profile: saucer section, tiered bridge dome,
// impulse deck, dorsal neck, secondary engineering hull with concave deflector dish
// & aft shuttlebay, angled nacelle pylon, and warp nacelle with Bussard collector)
module er_starship_msd_2d(scale_f = 1.0, w = undef, h = undef) {
    sf = (w != undef) ? (w / 120.0) : scale_f;
    scale([sf, sf])
        offset(r = 0.05) offset(r = -0.05)
        union() {
            // 1. Primary Saucer Section (sharp tapered dorsal & ventral hull profile)
            polygon(points = [
                [-58.0,  10.2],
                [-53.0,  13.2],
                [-36.0,  16.2],
                [-16.0,  16.2],
                [ -4.0,  13.5],
                [  2.0,  10.8],
                [ -2.0,   7.8],
                [-16.0,   6.0],
                [-40.0,   6.0],
                [-54.0,   8.0]
            ]);
            // 2. Main Bridge Module & Upper Sensor Dome
            translate([-26.0, 17.2])
                st_lcars_pill_2d(18.0, 4.6);
            translate([-26.0, 19.2])
                st_lcars_pill_2d(9.0, 3.4);
            // 3. Aft Impulse Engine Housing (on trailing edge of saucer)
            polygon(points = [
                [-12.0, 13.8],
                [  3.5, 13.0],
                [  4.5, 10.0],
                [ -8.0,  9.2]
            ]);
            // 4. Ventral Sensor Dome (under saucer)
            translate([-28.0, 5.6])
                st_lcars_pill_2d(12.0, 3.4);
            // 5. Swept Dorsal Interconnecting Neck
            polygon(points = [
                [-22.0,   7.5],
                [ -9.0,   8.2],
                [ -0.5,  -7.0],
                [-15.5,  -7.0]
            ]);
            // 6. Secondary Engineering Hull (with concave forward Navigational Deflector cavity
            // and tapered aft Hangar Deck / Shuttlebay fantail)
            difference() {
                polygon(points = [
                    [-20.0,  -5.5],
                    [ 22.0,  -5.5],
                    [ 36.0,  -8.2],
                    [ 38.0, -10.8],
                    [ 20.0, -14.8],
                    [-16.0, -16.2],
                    [-23.0, -14.0],
                    [-18.0, -10.5],
                    [-22.0,  -7.5]
                ]);
                // Forward parabolic Navigational Deflector Dish recess
                translate([-23.5, -10.8])
                    circle(d = 7.4, $fn = 24);
            }
            // 7. Swept Warp Nacelle Pylon
            polygon(points = [
                [  1.0,  -6.8],
                [ 11.0,  -6.8],
                [ 22.5,  12.0],
                [ 12.5,  12.0]
            ]);
            // 8. Warp Nacelle Body + Forward Bussard Ramscoop Dome + Aft Field Cowling
            polygon(points = [
                [ -2.0,  11.0],
                [ 48.0,  11.0],
                [ 56.0,  12.4],
                [ 52.0,  17.6],
                [ -2.0,  18.2]
            ]);
            translate([-2.0, 14.6])
                circle(d = 7.6, $fn = 28);
        }
}

// Compliant S-Spring Cushioning Grip Finger in 2D (protrudes in -X from x=0 wall)
module st_spring_finger_2d(len = 14.0, depth = 2.4, wall = 1.6) {
    union() {
        // Upper & lower anchor roots at x = 0
        for (sy = [-len * 0.42, len * 0.42])
            translate([0, sy])
                square([wall * 1.4, wall * 1.5], center = true);
        // bowed compliant spring arch protruding to x = -depth
        hull() {
            translate([0, -len * 0.42])
                circle(d = wall, $fn = 16);
            translate([-depth, -len * 0.16])
                circle(d = wall, $fn = 16);
        }
        hull() {
            translate([-depth, -len * 0.16])
                circle(d = wall, $fn = 16);
            translate([-depth,  len * 0.16])
                circle(d = wall + 0.4, $fn = 16);
        }
        hull() {
            translate([-depth,  len * 0.16])
                circle(d = wall, $fn = 16);
            translate([0,  len * 0.42])
                circle(d = wall, $fn = 16);
        }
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

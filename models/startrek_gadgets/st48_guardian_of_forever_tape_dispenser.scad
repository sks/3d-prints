// ============================================================================
// Guardian of Forever Compliant-Hub Desk Tape & Washi Dispenser
// ============================================================================
// Desktop Scotch-tape & Washi-tape dispenser modeled after the ancient time
// portal "Guardian of Forever." Features a 3-lobe compliant spring hub that
// clicks into 1-inch (25.4 mm) tape cores and a built-in serrated cutter jaw.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tape Dispenser Parameters] */
// Standard 1-inch tape core inner diameter in mm (25.4 mm standard)
tape_core_d = 25.2;
// Maximum tape roll outer diameter in mm
max_roll_d = 62.0;
// Tape width capacity in mm (fits 19 mm / 3/4" tape)
tape_w = 21.0;

module st48_guardian_of_forever_tape_dispenser() {
    portal_r = 42.0;

    difference() {
        union() {
            // 1. Ancient Stone Grey Sculpted Guardian Portal Ring & Cutter Fore-Pylon
            // Printed flat on its side on Z=0 for zero overhangs and maximum tear-blade strength!
            st_color(ST_HULL_GREY)
                linear_extrude(height = tape_w + 4.0, convexity = 10)
                    union() {
                        difference() {
                            // Faceted ancient portal outer ring
                            circle(r = portal_r, $fn = 14);
                            circle(r = max_roll_d * 0.5 + 2.0, $fn = 56);
                        }
                        // Bottom flat desk-stand plinth
                        translate([6.0, -portal_r + 4.0])
                            st_rounded_rect_2d(84.0, 12.0, 4.0);
                        // Forward tape-cutter anvil arm at +X
                        translate([portal_r + 8.0, -portal_r + 14.0])
                            st_rounded_rect_2d(22.0, 28.0, 4.0);
                    }

            // 2. Hull Slate Base Backplate & 3-Lobe Compliant Spring Tape-Core Hub
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 3.6, convexity = 8)
                    circle(r = max_roll_d * 0.5 + 4.0, $fn = 56);

                // 3-Lobe Compliant Spring Drum that snaps inside a 25.4 mm tape roll core!
                translate([0, 0, 3.4])
                    linear_extrude(height = tape_w - 0.5, convexity = 8)
                        difference() {
                            circle(d = tape_core_d, $fn = 48);
                            circle(d = tape_core_d - 6.0, $fn = 48);
                            for (a = [0, 120, 240])
                                rotate([0, 0, a])
                                    translate([tape_core_d * 0.5 - 1.5, 0])
                                        square([6.0, 3.0], center = true);
                        }
            }

            // 3. Warp Plasma Cyan Time-Vortex Inner Portal Rim
            st_color(ST_WARP_CYAN)
                translate([0, 0, tape_w + 3.8])
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            circle(r = max_roll_d * 0.5 + 5.5, $fn = 56);
                            circle(r = max_roll_d * 0.5 + 2.0, $fn = 56);
                        }

            // 4. LCARS Gold Serrated 45-Deg Tape Cutter Teeth on Forward Anvil
            st_color(ST_LCARS_GOLD)
                for (tz = [4.0 : 3.2 : tape_w + 1.0])
                    translate([portal_r + 18.5, -portal_r + 25.0, tz])
                        cylinder(h = 2.8, r = 2.0, $fn = 3);
        }

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-18.0, 24.0])
            translate([mx, -portal_r + 4.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st48_guardian_of_forever_tape_dispenser();

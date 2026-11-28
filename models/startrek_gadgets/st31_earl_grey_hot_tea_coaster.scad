// ============================================================================
// "Tea, Earl Grey, Hot" Replicator Iris Rotary Clicky Coaster
// ============================================================================
// Everyday mug & teacup coaster styled after Captain Picard's Enterprise-D
// Food Replicator pad. Features anti-vacuum hexagonal drainage ribs and a
// captive 8-stop clicky compliant outer hydration/steep-timer counter ring!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Replicator Coaster Dimensions] */
// Overall coaster diameter in mm
coaster_d = 98.0;
// Mug well diameter in mm
mug_well_d = 78.0;
// Number of clicky hydration cup counter stops
cup_stops = 8;

module st31_earl_grey_hot_tea_coaster() {
    r_out = coaster_d * 0.5;
    base_h = 5.4;

    difference() {
        union() {
            // 1. Hull Slate Replicator Pad Base with 8-Stop Internal Ratchet Rim
            st_color(ST_HULL_DARK) {
                cylinder(h = 2.8, r = r_out, $fn = 64);
                translate([0, 0, 2.6])
                    linear_extrude(height = 3.2, convexity = 8)
                        st_internal_ratchet_2d(r_out, r_out - 5.5, cup_stops, 1.0);
            }

            // 2. LCARS Amber Captive Click-Pawl Counter Dial Ring & Pointer
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 0])
                    linear_extrude(height = 5.4, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out - 7.5, $fn = 64);
                                circle(r = r_out - 12.0, $fn = 64);
                            }
                            for (a = [0, 90, 180, 270])
                                rotate([0, 0, a])
                                    translate([r_out - 12.5, 0])
                                        st_click_pawl_2d(7.2, 1.6, 1.1, -0.6);
                        }

            // 3. Warp Plasma Cyan Hexagonal Anti-Vacuum Mug Drainage Pad
            st_color(ST_WARP_CYAN)
                translate([0, 0, 2.6])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            st_hex_2d(18.0);
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([21.0, 0])
                                        st_hex_2d(16.0);
                        }

            // 4. LCARS Gold 8-Cup Hydration Index Pips on Outer Rim
            st_color(ST_LCARS_GOLD)
                for (i = [0 : cup_stops - 1])
                    rotate([0, 0, i * 360 / cup_stops])
                        translate([r_out - 2.6, 0, 5.6])
                            cylinder(h = 1.2, d = (i == 0) ? 4.2 : 2.6, $fn = 16);
        }

        // 2x Underside 8x3 mm Magnet Pockets for stacking coasters neatly
        for (mx = [-22.0, 22.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st31_earl_grey_hot_tea_coaster();

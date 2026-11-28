// ============================================================================
// Universal Translator Rotary Pen & Stylus Turret
// ============================================================================
// Rotating desktop pen, hobby-knife, and stylus carousel inspired by the
// Starfleet Universal Translator spire. Features an internal 12-position
// clicky compliant ratchet ring and 6 angled tool silos.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Turret Dimensions] */
// Base ring outer diameter in mm
base_diameter = 78.0; // [54:2:110]
// Pen / stylus bore diameter in mm
pen_bore_d = 12.2; // [7.3:0.5:19.5]
// Number of pen slots around the spire
pen_slots = 6; // [3:1:12]
// Number of tactile click detents per revolution
click_teeth = 12; // [6:1:24]

module st07_universal_translator_pen_dock() {
    r_base = base_diameter * 0.5;
    turret_cx = base_diameter + 10.0;
    base_h = 5.8;

    union() {
        // PART A: Stationary LCARS Ratchet Base Dock with Center Axle Post
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    cylinder(h = base_h, r = r_base, $fn = 64);

                // Sciences Blue 12-Tooth Internal Clicky Ratchet Ring
                st_color(ST_SCI_BLUE)
                    up(base_h - 0.2)
                        linear_extrude(height = 4.2, convexity = 8)
                            st_internal_ratchet_2d(r_base - 4.0, r_base - 10.5, click_teeth, 1.3);

                // Central Rotary Snap-Axle Post
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h - 0.2, 6.0, 12.0, 9.2, 2.2);
            }

            // 3x Underside 8x3 mm Magnet Pockets for steel desk stability
            zrot_copies(rots = [0, 120, 240])
                    translate([18.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Fluted Translator Pen Spire with 3 Free-Flexing External Click Pawls
        translate([turret_cx, 0, 0]) {
            difference() {
                union() {
                    // Lower compliant pawl carrier plate (pawls sit outside the r1=24.2 mm spire wall so they flex freely!)
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 3.8, convexity = 8)
                            union() {
                                circle(r = r_base - 14.8, $fn = 56);
                                zrot_copies(rots = [0, 120, 240])
                                        translate([r_base - 21.0, 0])
                                            st_click_pawl_2d(9.5, 1.8, 1.2, -1.0);
                            }

                    // Starfleet Silver Fluted Translator Spire Body (thick walls around all 6 pen silos!)
                    st_color(ST_STAR_SILVER)
                        up(3.6)
                            cylinder(h = 44.0, r1 = r_base - 14.8, r2 = r_base - 15.6, $fn = 48);

                    // Top LCARS Gold Translator Emitter Crown
                    st_color(ST_LCARS_GOLD)
                        up(47.4)
                            cylinder(h = 6.0, r1 = 9.0, r2 = 6.2, $fn = 36);
                }

                // 45-deg self-supporting flange counterbore + center rotary axle bearing bore
                translate([0, 0, -0.2])
                    cylinder(h = 3.5, r1 = 9.6, r2 = 6.25, $fn = 36);
                translate([0, 0, -0.2])
                    cylinder(h = 16.5, r = 6.25, $fn = 36);
                up(16.2)
                    cylinder(h = 6.3, r1 = 6.25, r2 = 0, $fn = 36);

                // 6 Pen & Stylus Silos around the spire (r = 14.6 mm -> 2.7 mm outer wall & 2.2 mm inner wall!)
                zrot_copies(n = pen_slots)
                        translate([14.6, 0, 5.5])
                            cylinder(h = 46.0, d = pen_bore_d, $fn = 32);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_base - 1.5, 0], [turret_cx - (r_base - 14.8) + 1.0, 0], 2.4, 1.0);
    }
}

st07_universal_translator_pen_dock();

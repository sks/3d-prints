// ============================================================================
// Constitution-Class Saucer Self-Draining Waterfall Soap & Sponge Dish
// ============================================================================
// Bathroom & kitchen sink soap/sponge saver modeled after the USS Enterprise
// NCC-1701 Saucer Section. Radial anti-vacuum deck fins elevate the soap bar
// while an angled impulse-engine waterfall spout drains water into the sink.
// Real-Life Hook: Keep bar soap and kitchen sponges high, dry, and firm on a self-draining 'USS Enterprise Saucer' waterfall dish.
// Problem Solved: Closed soap dishes trap standing water that dissolves expensive bar soap into soggy mush overnight.
// How to Use at Home: Place the Saucer dish on the edge of your bathroom or kitchen sink with the front impulse-engine drainage spout overhanging the basin. Water drains through the elevated radial saucer ribs and flows straight into the sink.
// What Fits: Standard bar soap, facial cleansing bar, or kitchen sponge & 2× 8×3 mm base magnets.
// Best Spot at Home: Bathroom Sink Edge & Kitchen Sink Counter
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Saucer Soap Dish Parameters] */
// Saucer outer diameter in mm
saucer_d = 112.0; // [78:2:156]
// Rim height in mm
dish_h = 16.5; // [10.7:1.0:24.8]
// Drainage spout width in mm
spout_w = 22.0; // [14.3:1.0:33.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st35_enterprise_saucer_soap_dish() {



    r_out = saucer_d * 0.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Starfleet Silver/White Tapered Saucer Rim & Aft Impulse Drainage Spout
            st_color(ST_STAR_SILVER) {
                cylinder(h = dish_h, r1 = r_out - 4.0, r2 = r_out, $fn = 72);
                // Cantilevered sink-edge waterfall drainage spout at -Y
                translate([0, -r_out - 4.0, 0])
                    linear_extrude(height = 10.0, convexity = 6)
                        st_rounded_rect_2d(spout_w + 8.0, 18.0, 4.0);
            }

            // 2. Command Red NCC-1701 Pennant Ring & Impulse Engine Grille
            st_color(ST_CMD_RED)
                up(dish_h - 0.2)
                    linear_extrude(height = 1.8)
                        difference() {
                            circle(r = r_out - 1.5, $fn = 72);
                            circle(r = r_out - 5.5, $fn = 72);
                            translate([0, -r_out])
                                square([spout_w, 20.0], center = true);
                        }
        }

        // Sloped Interior Saucer Basin (starts at z = 6.8 mm -> 100% waterproof floor above underside magnets!)
        up(6.8)
            rotate([3.5, 0, 0])
                cylinder(h = dish_h + 6.0, r1 = r_out - 9.0, r2 = r_out - 5.5, $fn = 72);

        // Open Waterfall Drainage Channel through the -Y Impulse Spout
        translate([0, -r_out * 0.65, 5.2])
            rotate([4.0, 0, 0])
                linear_extrude(height = dish_h + 6.0)
                    st_lcars_pill_2d(spout_w, r_out * 0.9);

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-26.0, 26.0])
            translate([mx, 8.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }

    // 3. Sciences Blue Bridge Dome & 8 Radial Capillary-Break Soap Elevation Ribs
    st_color(ST_SCI_BLUE) {
        translate([0, 4.0, 5.0])
            cylinder(h = 6.8, r1 = 12.0, r2 = 8.0, $fn = 36);

        translate([0, 0, 5.0])
            linear_extrude(height = 5.8)
                for (a = [22.5 : 45 : 337.5])
                    rotate([0, 0, a])
                        translate([25.0, 0])
                        st_lcars_pill_2d(24.0, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([saucer_d / 112.0, dish_h / 16.5, spout_w / 22.0]), max([saucer_d / 112.0, dish_h / 16.5, spout_w / 22.0])], w = 112.0,
            d = 138.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 8.0, 40.0, 76.0], [0.0, -13.0, 84.0, 30.0], [0.0, 23.0, 78.0, 18.0], [-39.5, 0.0, 15.0, 36.0], [39.5, 0.0, 15.0, 36.0], [0.0, 26.5, 64.0, 25.0], [0.0, -14.0, 80.0, 32.0], [0.0, 9.5, 24.0, 79.0], [0.0, 20.0, 86.0, 12.0], [0.0, -5.0, 98.0, 14.0], [-7.0, -65.0, 10.0, 4.0], [7.0, -65.0, 10.0, 4.0], [0.0, 28.0, 56.0, 28.0], [0.0, -11.0, 88.0, 26.0], [0.0, 25.0, 70.0, 22.0], [-41.0, 0.0, 18.0, 14.0], [0.0, 41.5, 40.0, 9.0, 8.0], [0.0, 40.0, 52.0, 6.0, 8.0], [0.0, 43.0, 22.0, 12.0, 8.0], [-9.5, -64.5, 5.0, 5.0, 8.0], [9.5, -64.5, 5.0, 5.0, 8.0], [0.0, 42.5, 30.0, 11.0, 8.0], [0.0, 43.5, 12.0, 13.0, 8.0], [0.0, 39.5, 54.0, 5.0, 8.0], [-10.5, -63.5, 5.0, 5.0, 8.0], [10.5, -63.5, 5.0, 5.0, 8.0], [0.0, 25.0, 70.0, 22.0, 6.0], [0.0, -6.5, 96.0, 17.0, 4.8], [0.0, -36.5, 48.0, 11.0, 1.7], [0.0, -46.0, 14.0, 30.0, 1.7], [0.0, -34.0, 62.0, 6.0, 1.7], [0.0, -40.0, 24.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st35_enterprise_saucer_soap_dish();

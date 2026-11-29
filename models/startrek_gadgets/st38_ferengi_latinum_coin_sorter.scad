// ============================================================================
// Grand Nagus Gold-Pressed Latinum Gravity Coin Sorter & Bank
// ============================================================================
// Everyday pocket-change organizer inspired by Ferengi Alliance Gold-Pressed
// Latinum bars. Drop coins onto the inclined gravity rail and watch them sort
// automatically by diameter (Dime, Penny, Nickel, Quarter / Euro) into 4 bays!
// Real-Life Hook: Drop a handful of loose pocket change into the 'Grand Nagus Gold-Pressed Latinum' chute and watch it automatically sort Coins by diameter!
// Problem Solved: Loose coins piled in a mug or jar are useless until you manually sort pennies, nickels, dimes, and quarters.
// How to Use at Home: Drop coins into the top Latinum hopper—as they slide down the calibrated gravity ramp, smaller coins drop first into their dedicated graduated silos while larger coins travel to the end bay, tracked by the rotary profit dial.
// What Fits: US/Euro/World coins (Dimes, Pennies, Nickels, Quarters) & 2× 8×3 mm base magnets.
// Best Spot at Home: Dresser Top, Entryway Valet & Kids' Savings Desk
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Latinum Coin Sorter Parameters] */
// Base length in mm
vault_length = 128.0; // [90:2:180]
// Base depth in mm
vault_depth = 52.0; // [36:2:72]
// Coin tube height in mm
tube_h = 28.0; // [18.2:1.0:42.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


module st38_ferengi_latinum_coin_sorter() {

    // Graduated coin diameters: Dime (18.5), Penny (19.8), Nickel (22.0), Quarter (25.0)
    coin_diams = [18.5, 19.8, 22.0, 25.0];
    bay_xs = [-44.0, -16.0, 13.0, 44.0];
    base_h = 5.8;
    // Common rear reference line y_ref = +11.5 mm so coins sliding down the ramp hug the rear guide wall
    // and bridge over every bore smaller than their diameter until dropping into their exact silo!
    y_ref = 11.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Ferengi Bronze Stepped Vault Plinth
            st_color(ST_BAJOR_COPPER)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(vault_length, vault_depth, 8.0);

            // 2. Gold-Pressed Latinum Coin Tubes & Walled Inclined Gravity Sorting Chute
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = tube_h, convexity = 8)
                        st_rounded_rect_2d(vault_length - 4.0, vault_depth - 4.0, 7.0);

                // Sloped Gravity Coin-Sorting Chute spanning across all 4 coin silos (high at -X, low at +X)
                hull() {
                    translate([-vault_length * 0.5 + 8.0, -0.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 11.0)
                            st_rounded_rect_2d(12.0, 36.0, 3.5);
                    translate([vault_length * 0.5 - 8.0, -0.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 3.0)
                            st_rounded_rect_2d(12.0, 36.0, 3.5);
                }
            }

            // 3. Ferengi Commerce Emerald Crest Bars along front edge
            st_color(ST_BORG_GREEN)
                for (bx = bay_xs)
                    translate([bx, -vault_depth * 0.5 + 4.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 1.8)
                            st_lcars_pill_2d(16.0, 4.5);
        }

        // Sloped Coin-Guide Chute Channel along the top ramp (rear wall at y = +12.5 mm, front wall at y = -13.5 mm!)
        hull() {
            translate([-vault_length * 0.5 - 2.0, -0.5, base_h + tube_h + 5.5])
                rotate([-4, 0, 0])
                    linear_extrude(height = 12.0)
                        square([4.0, 26.0], center = true);
            translate([vault_length * 0.5 + 2.0, -0.5, base_h + tube_h - 2.5])
                rotate([-4, 0, 0])
                    linear_extrude(height = 12.0)
                        square([4.0, 26.0], center = true);
        }

        // 4 Rear-Aligned Graduated Coin Silos with Compliant Front Thumb-Pinch Extraction Slots!
        for (i = [0 : 3]) {
            cd = coin_diams[i];
            cx = bay_xs[i];
            cy = y_ref - cd * 0.5;
            translate([cx, cy, 3.5]) {
                cylinder(h = tube_h + 16.0, d = cd, $fn = 44);
                // Front compliant thumb-pinch slot (width = 0.78 * cd so coins click in/out from front!)
                translate([0, -16.0, 0])
                    linear_extrude(height = tube_h + 1.8)
                        square([cd * 0.78, 26.0], center = true);
            }
        }

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-36.0, 36.0])
            translate([mx, 16.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 128.0,
            d = 52.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.35,
            target_color = ST_BAJOR_COPPER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -7.0, 118.0, 32.0], [0.0, 0.0, 58.0, 48.0], [-52.0, 0.0, 18.0, 42.0], [52.0, 0.0, 18.0, 42.0], [0.0, -4.5, 124.0, 27.0], [0.0, -7.5, 112.0, 33.0], [-48.5, 21.5, 15.0, 5.0], [48.5, 21.5, 15.0, 5.0], [0.0, 21.5, 62.0, 5.0], [0.0, -6.5, 66.0, 35.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st38_ferengi_latinum_coin_sorter();

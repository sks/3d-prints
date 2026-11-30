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
vault_depth = 42.0; // [36:2:72]
// Coin tube height in mm
tube_h = 28.0; // [18.2:1.0:42.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module st38_ferengi_latinum_coin_sorter() {




    // Graduated coin diameters: Dime (18.5), Penny (19.8), Nickel (22.0), Quarter (25.0)
    coin_diams = [18.5, 19.8, 22.0, 25.0];
    eff_vault_l = max(112.0, vault_length);
    eff_vault_d = max(42.0, vault_depth);
    bay_xs = [-44.0, -16.0, 13.0, 44.0];
    base_h = 5.8;
    // Common rear reference line y_ref = +11.5 mm so coins sliding down the ramp hug the rear guide wall
    // and bridge over every bore smaller than their diameter until dropping into their exact silo!
    y_ref = 11.5;
    arch_side_h = min(19.0, max(8.0, tube_h - 9.0));
    arch_peak_h = arch_side_h + 4.0;
    rec_side_h = min(18.0, max(7.0, tube_h - 10.0));
    rec_peak_h = rec_side_h + 5.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Ferengi Bronze Stepped Vault Plinth
            st_color(ST_BAJOR_COPPER)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(eff_vault_l, eff_vault_d, 8.0);

            // 2. Gold-Pressed Latinum Coin Tubes & Walled Inclined Gravity Sorting Chute
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = tube_h + 0.2, convexity = 8)
                        st_rounded_rect_2d(eff_vault_l - 4.0, eff_vault_d - 4.0, 7.0);

                // Sloped Gravity Coin-Sorting Chute spanning across all 4 coin silos (high at -X, low at +X)
                hull() {
                    translate([-eff_vault_l * 0.5 + 8.0, -0.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 11.0)
                            st_rounded_rect_2d(12.0, 36.0, 3.5);
                    translate([eff_vault_l * 0.5 - 8.0, -0.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 3.0)
                            st_rounded_rect_2d(12.0, 36.0, 3.5);
                }
            }

            // 3. Ferengi Commerce Emerald Crest Bars along front edge
            st_color(ST_BORG_GREEN)
                translate([0, 0, base_h + tube_h - 0.2])
                    linear_extrude(height = 1.8)
                        for (bx = bay_xs)
                            translate([bx, -eff_vault_d * 0.5 + 4.5])
                            st_lcars_pill_2d(16.0, 4.5);
        }

        // Sloped Coin-Guide Chute Channel along the top ramp (rear wall at y = +12.5 mm, front wall at y = -13.5 mm!)
        hull() {
            translate([-eff_vault_l * 0.5 - 2.0, -0.5, base_h + tube_h + 5.5])
                rotate([-4, 0, 0])
                    linear_extrude(height = 12.0)
                        square([4.0, 26.0], center = true);
            translate([eff_vault_l * 0.5 + 2.0, -0.5, base_h + tube_h - 2.5])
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
                        square([cd * 0.78, 36.0], center = true);
            }
        }

        // 3x Self-Supporting 45-Deg Vaulted Inter-Silo Colonnade Arches (Rule 8.2: eliminates solid plastic bricks between coin tubes)
        for (ax = [-30.0, -1.8, 28.0])
            translate([ax, -3.0, base_h + 0.2])
                rotate([90, 0, 0])
                    linear_extrude(height = eff_vault_d + 4.0, center = true, convexity = 4)
                        polygon([
                            [-3.6, 0.0],
                            [-3.6, arch_side_h],
                            [ 0.0, arch_peak_h],
                            [ 3.6, arch_side_h],
                            [ 3.6, 0.0]
                        ]);

        // Front-Left & Front-Right Lower Relief Recesses davanti to smaller Dime/Penny tubes (Rule 8.1)
        for (bx_i = [0, 1])
            translate([bay_xs[bx_i], -eff_vault_d * 0.5 + 3.0, base_h + 0.2])
                rotate([90, 0, 90])
                    linear_extrude(height = 14.0, center = true, convexity = 4)
                        polygon([
                            [-5.0, 0.0],
                            [-5.0, rec_side_h],
                            [ 0.0, rec_peak_h],
                            [ 5.0, rec_side_h],
                            [ 5.0, 0.0]
                        ]);

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-36.0, 36.0])
            translate([mx, 13.5, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vault_length / 128.0, vault_depth / 42.0, tube_h / 28.0]), max([vault_length / 128.0, vault_depth / 42.0, tube_h / 28.0])], w = 128.0,
            d = 42.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_BAJOR_COPPER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -6.0, 116.0, 26.0], [0.0, 0.0, 60.0, 38.0], [-51.5, 0.0, 19.0, 34.0], [51.5, 0.0, 19.0, 34.0], [0.0, -4.0, 124.0, 22.0], [-50.0, 0.0, 16.0, 38.0], [50.0, 0.0, 16.0, 38.0], [0.0, -5.5, 70.0, 27.0], [-52.0, 0.0, 20.0, 30.0], [52.0, 0.0, 20.0, 30.0], [0.0, -4.0, 62.0, 30.0], [-48.5, -5.0, 23.0, 26.0], [48.5, -5.0, 23.0, 26.0], [0.0, 16.5, 60.0, 5.0, 4.8], [-58.5, 0.0, 7.0, 30.0, 4.8], [-30.5, -5.5, 5.0, 27.0, 4.8], [-2.5, -11.5, 7.0, 15.0, 4.8], [27.5, -13.0, 7.0, 12.0, 4.8], [50.0, 16.5, 16.0, 5.0, 4.8], [-50.0, 16.5, 16.0, 5.0, 4.8], [-30.5, -11.5, 9.0, 15.0, 4.8], [-2.0, 12.0, 6.0, 14.0, 4.8], [59.5, 10.0, 5.0, 10.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st38_ferengi_latinum_coin_sorter();

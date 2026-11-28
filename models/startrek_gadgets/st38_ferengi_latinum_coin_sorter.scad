// ============================================================================
// Grand Nagus Gold-Pressed Latinum Gravity Coin Sorter & Bank
// ============================================================================
// Everyday pocket-change organizer inspired by Ferengi Alliance Gold-Pressed
// Latinum bars. Drop coins onto the inclined gravity rail and watch them sort
// automatically by diameter (Dime, Penny, Nickel, Quarter / Euro) into 4 bays!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Latinum Coin Sorter Parameters] */
// Base length in mm
vault_length = 128.0;
// Base depth in mm
vault_depth = 52.0;
// Coin tube height in mm
tube_h = 28.0;

module st38_ferengi_latinum_coin_sorter() {
    // Graduated coin diameters: Dime (18.4), Penny (19.6), Nickel (21.8), Quarter (24.8)
    coin_diams = [18.5, 19.8, 22.0, 25.0];
    bay_xs = [-44.0, -16.0, 13.0, 44.0];
    base_h = 4.6;

    difference() {
        union() {
            // 1. Ferengi Bronze Stepped Vault Plinth
            st_color(ST_BAJOR_COPPER)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(vault_length, vault_depth, 8.0);

            // 2. Gold-Pressed Latinum Coin Tubes & Inclined Gravity Sorting Ramp
            st_color(ST_LCARS_GOLD) {
                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = tube_h, convexity = 8)
                        st_rounded_rect_2d(vault_length - 4.0, vault_depth - 4.0, 7.0);

                // Top Sloped Gravity Sorting Guide Rail at +Y
                hull() {
                    translate([-vault_length * 0.5 + 10.0, 12.0, base_h + tube_h - 0.2])
                        linear_extrude(height = 10.0)
                            st_rounded_rect_2d(14.0, 14.0, 3.0);
                    translate([vault_length * 0.5 - 10.0, 12.0, base_h + tube_h - 0.2])
                        linear_extrude(height = 2.0)
                            st_rounded_rect_2d(14.0, 14.0, 3.0);
                }
            }

            // 3. Ferengi Commerce Emerald Crest Bars along front edge
            st_color(ST_BORG_GREEN)
                for (bx = bay_xs)
                    translate([bx, -vault_depth * 0.5 + 4.5, base_h + tube_h - 0.2])
                        linear_extrude(height = 1.8)
                            st_lcars_pill_2d(16.0, 4.5);
        }

        // 4 Graduated Coin Silos with Compliant Front Thumb-Pinch Extraction Slots!
        for (i = [0 : 3]) {
            cd = coin_diams[i];
            cx = bay_xs[i];
            translate([cx, -2.0, 3.2]) {
                cylinder(h = tube_h + 14.0, d = cd, $fn = 44);
                // Front compliant thumb-pinch slot (width = 0.78 * cd so coins click in/out!)
                translate([0, -16.0, 0])
                    linear_extrude(height = tube_h + 14.0)
                        square([cd * 0.78, 24.0], center = true);
            }
        }

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-36.0, 36.0])
            translate([mx, 14.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st38_ferengi_latinum_coin_sorter();

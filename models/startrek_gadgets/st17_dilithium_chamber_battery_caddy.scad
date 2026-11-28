// ============================================================================
// Dilithium Matrix Click-Lock AA / AAA Battery Dispenser
// ============================================================================
// Everyday desk & drawer battery organizer for 6x AA and 6x AAA cells styled
// after a Warp Core Dilithium Crystal Articulation Matrix. Features compliant
// C-clip battery retention jaws and a clicky rotary charge-state indicator.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Battery Matrix Dimensions] */
// AA battery diameter + clearance in mm (standard AA is 14.2 mm)
aa_bore_d = 14.8;
// AAA battery diameter + clearance in mm (standard AAA is 10.5 mm)
aaa_bore_d = 11.0;
// Base height in mm
caddy_h = 18.0;

module st17_dilithium_chamber_battery_caddy() {
    w = 114.0;
    d = 58.0;

    difference() {
        union() {
            // 1. Hull Slate Dilithium Chamber Frame
            st_color(ST_HULL_DARK)
                linear_extrude(height = caddy_h, convexity = 8)
                    st_rounded_rect_2d(w, d, 8.0);

            // 2. LCARS Gold Top Articulation Bezel
            st_color(ST_LCARS_GOLD)
                translate([0, 0, caddy_h - 0.2])
                    linear_extrude(height = 2.0, convexity = 8)
                        st_rounded_rect_2d(w - 3.0, d - 3.0, 7.0);

            // 3. Dilithium Violet/Magenta Central Crystal Matrix & Clicky Status Dial
            st_color(ST_LCARS_VIOLET)
                translate([0, 0, caddy_h + 1.6])
                    linear_extrude(height = 2.2, convexity = 8)
                        union() {
                            st_hex_2d(18.0);
                            for (a = [0, 120, 240])
                                rotate([0, 0, a])
                                    translate([9.0, 0])
                                        st_click_pawl_2d(6.0, 1.5, 1.0, 0.8);
                        }
        }

        // 6x AA Battery Compliant C-Clip Silos (Back Row, open front entry throat for click-in!)
        for (ix = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]) {
            cx = ix * 17.8;
            cy = 13.5;
            translate([cx, cy, 3.0]) {
                cylinder(h = caddy_h + 4.0, d = aa_bore_d, $fn = 36);
                // Compliant front snap-entry throat (width = 0.84 * aa_bore_d)
                translate([0, 10.0, 0])
                    linear_extrude(height = caddy_h + 4.0)
                        square([aa_bore_d * 0.82, 16.0], center = true);
            }
        }

        // 6x AAA Battery Compliant C-Clip Silos (Front Row)
        for (ix = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]) {
            cx = ix * 15.0;
            cy = -15.5;
            translate([cx, cy, 3.0]) {
                cylinder(h = caddy_h + 4.0, d = aaa_bore_d, $fn = 32);
                translate([0, -10.0, 0])
                    linear_extrude(height = caddy_h + 4.0)
                        square([aaa_bore_d * 0.82, 16.0], center = true);
            }
        }

        // 2x Underside 8x3 mm Neodymium Magnet Pockets
        for (mx = [-34.0, 34.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st17_dilithium_chamber_battery_caddy();

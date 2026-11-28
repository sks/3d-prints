// ============================================================================
// ER05: Hexagonal Isolinear Acoustic & Magnetic LED Wall Tile
// ============================================================================
// Purpose: Modular hexagonal acoustic wall tile combining Star Trek SNW/Tron
//   perimeter LED diffuser channels, deep sound-scattering isolinear pockets,
//   and 6 radial 8x3 mm neodymium magnet pockets for rapid snap-tiling.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), and Sciences Blue (#0284c7).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Hex Tile Dimensions] */
// Hexagon outer circumradius (mm)
hex_r = 74.0;   // [55:2:105]
// Total tile thickness (mm)
tile_h = 12.0;  // [9:0.5:18]
// Magnet diameter (mm)
mag_d = 8.0;

module er05_hex_isolator_acoustic_wall_tile() {
    difference() {
        union() {
            // Color 1: Dark Hull Hexagonal Structural Frame & Acoustic Sub-Baffles
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 4.6, convexity = 6)
                    circle(r = hex_r, $fn = 6);

                translate([0, 0, 4.4])
                    linear_extrude(height = tile_h - 5.4, convexity = 8)
                        difference() {
                            circle(r = hex_r - 2.0, $fn = 6);
                            // 6 Radial Acoustic Scatter Chambers (leaving central hexagonal core solid!)
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 30])
                                    translate([hex_r * 0.48, 0])
                                        circle(r = hex_r * 0.20, $fn = 6);
                        }
            }

            // Color 2: Warp Cyan Tron/SNW Edge-Glow Diffuser Ring
            st_color(ST_WARP_CYAN)
                translate([0, 0, tile_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            circle(r = hex_r - 3.0, $fn = 6);
                            circle(r = hex_r - 9.5, $fn = 6);
                        }

            // Color 3: Sciences Blue Isolinear Core Matrix Spokes
            st_color(ST_SCI_BLUE)
                translate([0, 0, tile_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([hex_r * 0.46, 0])
                                        st_rounded_rect_2d(hex_r * 0.36, 5.5, 2.0);
                        }

            // Color 4: LCARS Gold Center Starfleet Delta & Perimeter CornerNodes
            st_color(ST_LCARS_GOLD)
                translate([0, 0, tile_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            difference() {
                                circle(r = hex_r * 0.28, $fn = 6);
                                circle(r = hex_r * 0.20, $fn = 6);
                            }
                            st_delta_2d(w = 18, h = 25);
                        }
        }

        // 6 Perimeter 8x3 mm Magnet Pockets on Z = 0 (45-deg vaulted roofs -> zero supports)
        for (a = [0 : 60 : 300])
            rotate([0, 0, a + 30])
                translate([hex_r * 0.72, 0, 0])
                    st_mag_pocket_bottom(d = mag_d + 0.28, h = 3.2);

        // Rear 12mm LED Strip Pass-Through Channel
        er_led_strip_channel(len = hex_r * 2 + 4, strip_w = 12.4, depth = 3.0);

        // Rear 3M Command-Strip Recesses
        for (sy = [-hex_r * 0.42, hex_r * 0.42])
            translate([0, sy, 0])
                er_command_strip_recess(w = 19.5, l = 46.0, depth = 1.4);
    }
}

er05_hex_isolator_acoustic_wall_tile();

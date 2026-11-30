// ============================================================================
// ER05: Hexagonal Isolinear Acoustic & Magnetic LED Wall Tile
// ============================================================================
// Purpose: Modular hexagonal acoustic wall tile combining Star Trek SNW/Tron
//   perimeter LED diffuser channels, deep sound-scattering isolinear pockets,
//   and 6 radial 8x3 mm neodymium magnet pockets for rapid snap-tiling.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), and Sciences Blue (#0284c7).
// Real-Life Hook: Build a modular honeycomb feature wall of 'Hexagonal Isolinear Acoustic & WLED Tiles' that diffuse light and break up room echo.
// Problem Solved: Commercial hexagonal wall lights cost hundreds of dollars and don't let you snap together your own custom WLED layouts.
// How to Use at Home: Print as many hex tiles as you like, route a 12 mm WS2812B LED strip through the rear 60° perimeter channels, press 8×3 mm magnets into the 6 edges so tiles self-align on the wall, and mount with 3M Command strips or #8 keyholes.
// What Fits: 12 mm WS2812B WLED strip, #8 wall screw, 3M Command strip & 6× 8×3 mm perimeter magnets.
// Best Spot at Home: Studio Backdrop Wall, Gaming Room & Home Office
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Hex Tile Dimensions] */
// Hexagon outer circumradius (mm)
hex_r = 74.0;   // [55:2:105]
// Total tile thickness (mm)
tile_h = 12.0;  // [9:0.5:18]
// Magnet diameter (mm)
mag_d = 8.0; // [5.0:0.02:12.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er05_hex_isolator_acoustic_wall_tile() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Hexagonal Structural Frame & Stepped Helmholtz Acoustic Scatter Wells
            st_color(ST_HULL_DARK) {
                // Base frame on Z = 0 with 6 inner light-transmission ports below the acoustic wells
                linear_extrude(height = 3.8, convexity = 8)
                    difference() {
                        circle(r = hex_r, $fn = 6);
                        // 6 inner hexagonal light ports feeding each acoustic well from the rear WLED channel
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a + 30])
                                translate([hex_r * 0.46, 0])
                                    circle(r = hex_r * 0.11, $fn = 6);
                    }

                // Mid-layer stepped acoustic resonator baffles (z = 4.2 .. tile_h - 1.2)
                up(4.2)
                    linear_extrude(height = tile_h - 5.4, convexity = 8)
                        difference() {
                            circle(r = hex_r - 2.0, $fn = 6);
                            // 6 Radial Stepped Acoustic Scatter Chambers
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 30])
                                    translate([hex_r * 0.46, 0])
                                        circle(r = hex_r * 0.20, $fn = 6);
                        }

                // Inner stepped acoustic sub-ridges inside each scatter pocket
                up(4.2)
                    linear_extrude(height = 3.2, convexity = 8)
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a + 30])
                                translate([hex_r * 0.46, 0])
                                    difference() {
                                        circle(r = hex_r * 0.215, $fn = 6);
                                        circle(r = hex_r * 0.12, $fn = 6);
                                    }
            }

            // Color 2: Warp Cyan 0.8 mm Translucent Backlit Diffuser Membrane + Top Edge-Glow Ring
            st_color(ST_WARP_CYAN) {
                // Continuous translucent diffuser membrane (z = 3.6 .. 4.5 mm) overlapping base & mid frame
                up(3.6)
                    linear_extrude(height = 0.9, convexity = 8)
                        circle(r = hex_r - 2.5, $fn = 6);
                // Upper perimeter Tron/SNW Edge-Glow Ring (z = tile_h - 1.8 .. tile_h)
                up(tile_h - 1.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            circle(r = hex_r - 3.0, $fn = 6);
                            circle(r = hex_r - 9.5, $fn = 6);
                        }
                // Stepped cyan resonator rings anchored on top of the inner acoustic sub-ridges (z = 7.0..8.6)
                up(7.0)
                    linear_extrude(height = 1.6, convexity = 8)
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a + 30])
                                translate([hex_r * 0.46, 0])
                                    difference() {
                                        circle(r = hex_r * 0.215, $fn = 6);
                                        circle(r = hex_r * 0.13, $fn = 6);
                                    }
            }

            // Color 3: Sciences Blue Isolinear Core Matrix Spokes (overlaps inner gold hex & outer cyan ring)
            st_color(ST_SCI_BLUE)
                up(tile_h - 1.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([hex_r * 0.50, 0])
                                        st_rounded_rect_2d(hex_r * 0.42, 5.5, 2.0);
                        }

            // Color 4: LCARS Gold Center Starfleet Delta & Perimeter Corner Nodes
            st_color(ST_LCARS_GOLD)
                up(tile_h - 1.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            difference() {
                                circle(r = hex_r * 0.28, $fn = 6);
                                circle(r = hex_r * 0.20, $fn = 6);
                            }
                            st_delta_2d(w = 18, h = 25);
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([hex_r - 6.2, 0])
                                        circle(d = 5.5, $fn = 6);
                        }
        }

        // 6 Perimeter 8x3 mm Magnet Pockets on Z = 0 (45-deg vaulted roofs -> zero supports)
        for (a = [0 : 60 : 300])
            rotate([0, 0, a + 30])
                translate([hex_r * 0.74, 0, 0])
                    st_mag_pocket_bottom(d = mag_d + 0.28, h = 3.2);

        // 3 Intersecting Rear 12mm WLED Strip Channels illuminating all 6 inner light ports!
        for (a = [0, 60, 120])
            rotate([0, 0, a + 30])
                er_led_strip_channel(len = hex_r * 1.15, strip_w = 12.4, depth = 3.0);
        er_led_strip_channel(len = hex_r * 2 + 4, strip_w = 12.4, depth = 3.0);

        // Rear 3M Command-Strip Recesses
        for (sy = [-hex_r * 0.42, hex_r * 0.42])
            translate([0, sy, 0])
                er_command_strip_recess(w = 19.5, l = 46.0, depth = 1.4);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hex_r / 74.0, tile_h / 12.0, mag_d / 8.0]), max([hex_r / 74.0, tile_h / 12.0, mag_d / 8.0])], w = 148.0,
            d = 128.2,
            h = 2.8,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-24.5, -44.5, 25.0, 33.0], [24.5, -44.5, 25.0, 33.0], [-24.5, 44.5, 25.0, 33.0], [24.5, 44.5, 25.0, 33.0], [-50.5, -14.5, 19.0, 13.0], [50.5, -14.5, 19.0, 13.0], [-50.5, 14.5, 19.0, 13.0], [50.5, 14.5, 19.0, 13.0], [-39.0, -39.0, 4.0, 30.0], [39.0, -39.0, 4.0, 30.0], [-39.0, 39.0, 4.0, 30.0], [39.0, 39.0, 4.0, 30.0], [-29.5, -38.5, 35.0, 11.0], [29.5, -38.5, 35.0, 11.0], [-29.5, 38.5, 35.0, 11.0], [29.5, 38.5, 35.0, 11.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er05_hex_isolator_acoustic_wall_tile();

// ============================================================================
// ER34: Starfleet Warp Nacelle Heavy Headset, VR Visor & Cable Wall Bollard
// ============================================================================
// Purpose: Heavy-duty wall-mounted Starfleet warp-nacelle bollard hanger for
//   VR headsets (Quest 3 / Vision Pro), studio headphones, and coiled display
//   cables, with a wide curved headband saddle, front retaining pommel, and
//   dual keyhole wall mounts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Command Red (#ef4444).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bollard Dimensions] */
// Wall flange width (mm)
flange_w = 88.0; // [70:2:120]
// Wall flange height (mm)
flange_h = 108.0; // [85:2:145]
// Saddle projection height (mm)
saddle_z = 48.0;  // [36:2:68]

module er34_starfleet_heavy_headset_vr_wall_bollard() {
    difference() {
        union() {
            // Color 1: Dark Hull Shield-Shaped Bulkhead Flange & Tapered Nacelle Saddle
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(flange_w, flange_h, 12);

                // Self-supporting <= 45-deg sculpted headband saddle pillar
                translate([0, -4.0, 6.0])
                    hull() {
                        cube([54.0, 48.0, 0.2], center = true);
                        translate([0, 0, saddle_z - 12.0])
                            cube([44.0, 36.0, 0.2], center = true);
                    }
            }

            // Color 2: Sciences Blue Warp Field Grille Strips along Saddle Sides
            st_color(ST_SCI_BLUE)
                translate([0, -4.0, 6.0])
                    hull() {
                        cube([58.0, 24.0, 0.2], center = true);
                        translate([0, 0, saddle_z - 14.0])
                            cube([48.0, 18.0, 0.2], center = true);
                    }

            // Color 3: LCARS Gold Retaining Pommel Crown & Starfleet Delta Insignia
            st_color(ST_LCARS_GOLD) {
                translate([0, -4.0, saddle_z - 6.5])
                    hull() {
                        cube([44.0, 36.0, 0.2], center = true);
                        translate([0, 0, 5.0])
                            cube([50.0, 42.0, 0.2], center = true);
                    }
                translate([0, -4.0, saddle_z - 1.6])
                    linear_extrude(height = 2.2, convexity = 8)
                        st_delta_2d(w = 22, h = 30);
            }

            // Color 4: Command Red Upper Bussard Collector Accent Dome
            st_color(ST_CMD_RED)
                translate([0, flange_h * 0.34, 6.0])
                    linear_extrude(height = 3.2, convexity = 6)
                        st_pill_2d(46.0, 12.0);
        }

        // Dual Wall-Screw Keyholes (Top & Bottom of Saddle)
        for (sy = [-flange_h * 0.38, flange_h * 0.22])
            translate([0, sy, 0])
                er_keyhole_thru(total_h = 10.0);

        // Rear 3M Command-Strip Recesses on Left & Right Flanks
        for (sx = [-flange_w * 0.32, flange_w * 0.32])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 17.0, l = 54.0, depth = 1.4);

        // 2 Underside 8x3 mm Neodymium Magnet Pockets
        for (sx = [-flange_w * 0.30, flange_w * 0.30])
            translate([sx, -flange_h * 0.34, 0])
                st_mag_pocket_bottom();
    }
}

er34_starfleet_heavy_headset_vr_wall_bollard();

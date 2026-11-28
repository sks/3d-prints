// ============================================================================
// ER25: Subspace Sensor Array Webcam & Monitor Lightbar Anti-Glare Hood
// ============================================================================
// Purpose: Top-of-monitor Starfleet subspace sensor array cowl and anti-glare
//   visor hood for a webcam or monitor lightbar, eliminating overhead screen
//   reflections during video calls while adding glowing sensor telemetry fins.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Sensor Hood Dimensions] */
// Hood width (mm)
hood_w = 136.0; // [100:4:185]
// Hood depth (mm)
hood_d = 68.0;  // [52:2:95]
// Side visor wing height (mm)
hood_h = 32.0;  // [24:2:46]

module er25_subspace_array_webcam_lightbar_hood() {
    difference() {
        union() {
            // Color 1: Dark Hull Top Visor Deck & 45-Deg Sloped Anti-Glare Side Cheeks
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.2, convexity = 6)
                    st_chamfer_rect_2d(hood_w, hood_d, 9);

                // Left & Right sloped anti-glare sensor wings
                for (sx = [-hood_w * 0.42, hood_w * 0.42])
                    translate([sx, 0, 4.8])
                        hull() {
                            cube([12.0, hood_d - 14, 0.2], center = true);
                            translate([0, -4.0, hood_h - 4.8])
                                cube([7.5, hood_d - 28, 0.2], center = true);
                        }

                // Rear monitor bezel lip stop
                translate([0, hood_d * 0.36, 4.8])
                    hull() {
                        cube([hood_w - 36, 8.0, 0.2], center = true);
                        translate([0, 0, 14.0])
                            cube([hood_w - 48, 5.5, 0.2], center = true);
                    }
            }

            // Color 2: Sciences Blue Subspace Sensor Array Louver Grid
            st_color(ST_SCI_BLUE)
                translate([0, -4.0, 4.8])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            for (i = [-2 : 2])
                                translate([i * 18.0, 0])
                                    st_pill_2d(10.0, hood_d * 0.52);
                        }

            // Color 3: LCARS Gold Front Sensor Aperture Bezel & Starfleet Delta
            st_color(ST_LCARS_GOLD) {
                translate([0, -hood_d * 0.38, 4.8])
                    linear_extrude(height = 2.6, convexity = 8)
                        st_pill_2d(hood_w - 30, 8.5);
                translate([0, hood_d * 0.12, 4.8])
                    linear_extrude(height = 2.8, convexity = 8)
                        st_delta_2d(w = 16, h = 22);
            }

            // Color 4: Warp Cyan Wingtip Navigation Beacons
            st_color(ST_WARP_CYAN)
                for (sx = [-hood_w * 0.42, hood_w * 0.42])
                    translate([sx, -4.0, hood_h - 0.4])
                        linear_extrude(height = 1.8, convexity = 6)
                            st_pill_2d(7.0, hood_d - 30);
        }

        // Webcam Tripod Screw / USB Cable Pass-Through Slot
        translate([0, -10.0, -0.5])
            cylinder(h = 12.0, r = r_poly(6.6, 24), $fn = 24);

        // Rear 3M Command-Strip Recesses for Monitor Top Attachment
        for (sx = [-hood_w * 0.24, hood_w * 0.24])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 17.0, l = 44.0, depth = 1.4);

        // 2 Underside 8x3 mm Magnet Pockets
        for (sx = [-hood_w * 0.32, hood_w * 0.32])
            translate([sx, 0, 0])
                st_mag_pocket_bottom();
    }
}

er25_subspace_array_webcam_lightbar_hood();

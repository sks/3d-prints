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
// Overhead anti-glare canopy arch height (mm)
hood_h = 42.0;  // [34:2:56]

module er25_subspace_array_webcam_lightbar_hood() {
    difference() {
        union() {
            // Color 1: Dark Hull Monitor-Top Base Deck, Side Sensor Wings & Overhead 45-Deg Anti-Glare Canopy Visor!
            // (Forms a 56mm wide x 30mm tall vaulted anti-glare hood over a webcam or lightbar mount!)
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.2, convexity = 6)
                    st_chamfer_rect_2d(hood_w, hood_d, 9);

                // Overhead 45-Deg Vaulted Anti-Glare Canopy Arch spanning over the central webcam bay!
                translate([0, -2.0, 4.8])
                    rotate([90, 0, 0])
                        linear_extrude(height = hood_d - 16, center = true, convexity = 8)
                            polygon([
                                [-42.0,  0.0],
                                [-28.0,  0.0],
                                [-28.0, 15.0],
                                [-14.0, 29.0],
                                [ 14.0, 29.0],
                                [ 28.0, 15.0],
                                [ 28.0,  0.0],
                                [ 42.0,  0.0],
                                [ 35.0, 20.0],
                                [ 18.0, hood_h - 4.8],
                                [-18.0, hood_h - 4.8],
                                [-35.0, 20.0]
                            ]);

                // Outer Left & Right Subspace Sensor Outrigger Fins
                for (sx = [-hood_w * 0.43, hood_w * 0.43])
                    translate([sx, 0, 4.8])
                        hull() {
                            cube([11.0, hood_d - 14, 0.2], center = true);
                            translate([0, -2.0, 20.0])
                                cube([6.5, hood_d - 26, 0.2], center = true);
                        }
            }

            // Color 2: Sciences Blue Subspace Sensor Array Louver Grid on Outer Decks & Canopy Crown
            st_color(ST_SCI_BLUE) {
                for (sx = [-1, 1])
                    translate([sx * 48.0, -2.0, 4.8])
                        linear_extrude(height = 2.0, convexity = 8)
                            st_pill_2d(10.0, hood_d * 0.56);
                // Top canopy sensor louver array
                translate([0, -2.0, hood_h - 0.4])
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sx = [-10.0, 0.0, 10.0])
                            translate([sx, 0])
                                st_pill_2d(5.0, hood_d - 22);
            }

            // Color 3: LCARS Gold Front Sensor Aperture Bezel & Top Canopy Starfleet Delta
            st_color(ST_LCARS_GOLD) {
                for (sx = [-1, 1])
                    translate([sx * 46.0, -hood_d * 0.39, 4.8])
                        linear_extrude(height = 2.4, convexity = 8)
                            st_pill_2d(24.0, 8.0);
                translate([0, -2.0, hood_h + 0.8])
                    linear_extrude(height = 1.4, convexity = 8)
                        st_delta_2d(w = 16, h = 23);
            }

            // Color 4: Warp Cyan Wingtip Navigation Beacons
            st_color(ST_WARP_CYAN)
                for (sx = [-hood_w * 0.43, hood_w * 0.43])
                    translate([sx, -2.0, 24.4])
                        linear_extrude(height = 1.6, convexity = 6)
                            st_pill_2d(6.0, hood_d - 28);
        }

        // Universal 1/4"-20 Webcam Tripod Screw & Clamp Pass-Through Slot in Center Bay Floor
        translate([0, -4.0, -0.5])
            linear_extrude(height = 8.0, convexity = 4)
                st_pill_2d(18.0, 7.0);

        // Rear 45-Deg Webcam USB Cable Pass-Through Channel
        translate([0, hood_d * 0.30, 5.0])
            rotate([90, 0, 0])
                linear_extrude(height = 32.0, center = true, convexity = 4)
                    polygon([
                        [-5.0, 0.0],
                        [-5.0, 3.5],
                        [ 0.0, 8.5],
                        [ 5.0, 3.5],
                        [ 5.0, 0.0]
                    ]);

        // Rear 3M Command-Strip Recesses for Monitor Top Attachment
        for (sx = [-hood_w * 0.26, hood_w * 0.26])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 17.0, l = 44.0, depth = 1.4);

        // 2 Underside 8x3 mm Magnet Pockets
        for (sx = [-hood_w * 0.35, hood_w * 0.35])
            translate([sx, 0, 0])
                st_mag_pocket_bottom();
    }
}

er25_subspace_array_webcam_lightbar_hood();

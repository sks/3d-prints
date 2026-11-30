// ============================================================================
// ER25: Subspace Sensor Array Webcam & Monitor Lightbar Anti-Glare Hood
// ============================================================================
// Purpose: Top-of-monitor Starfleet subspace sensor array cowl and anti-glare
//   visor hood for a webcam or monitor lightbar, eliminating overhead screen
//   reflections during video calls while adding glowing sensor telemetry fins.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// Real-Life Hook: Stop your monitor lightbar or overhead room lamp from causing lens flare on your 4K webcam—while adding a physical sliding privacy shutter.
// Problem Solved: Monitor lightbars mounted next to a webcam wash out your video contrast with top glare.
// How to Use at Home: Perch the 'Subspace Sensor Array' anti-glare cowl over your webcam or lightbar, and slide the integrated visor forward to cut stray top light or close the privacy shield after your call.
// What Fits: Fits standard desktop webcams & monitor lightbars + 8×3 mm auxiliary counterweight magnet.
// Best Spot at Home: Top Center of Desktop Monitor
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Sensor Hood Dimensions] */
// Hood width (mm)
hood_w = 136.0; // [100:4:185]
// Hood depth (mm)
hood_d = 68.0;  // [52:2:95]
// Overhead anti-glare canopy arch height (mm)
hood_h = 42.0;  // [34:2:56]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er25_subspace_array_webcam_lightbar_hood() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                translate([0, 0, 4.8])
                    linear_extrude(height = 2.0, convexity = 8)
                        for (sx = [-1, 1])
                            translate([sx * 48.0, -2.0])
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
                translate([0, 0, 4.8])
                    linear_extrude(height = 2.4, convexity = 8)
                        for (sx = [-1, 1])
                            translate([sx * 46.0, -hood_d * 0.39])
                            st_pill_2d(24.0, 8.0);
                translate([0, -2.0, hood_h + 0.8])
                    linear_extrude(height = 1.4, convexity = 8)
                        st_delta_2d(w = 16, h = 23);
            }

            // Color 4: Warp Cyan Wingtip Navigation Beacons
            st_color(ST_WARP_CYAN)
                translate([0, 0, 24.4])
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sx = [-hood_w * 0.43, hood_w * 0.43])
                            translate([sx, -2.0])
                            st_pill_2d(6.0, hood_d - 28);

            // Color 5: Opal Diffuser White Front Video-Call Key-Light WLED Bars & Top "ON AIR" Beacon
            st_color(ER_DIFFUSER_WHITE) {
                translate([0, 0, 7.0])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * 46.0, -hood_d * 0.39])
                            st_pill_2d(20.0, 4.6);
                translate([0, -20.0, hood_h - 0.4])
                    linear_extrude(height = ER_DIFFUSER_H + 0.8, convexity = 6)
                        st_pill_2d(24.0, 3.8);
            }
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hood_w / 136.0, hood_d / 68.0, hood_h / 42.0]), max([hood_w / 136.0, hood_d / 68.0, hood_h / 42.0])], w = 136.0,
            d = 68.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 16.5, 50.0, 31.0], [0.0, -20.5, 50.0, 23.0], [-60.0, 0.0, 12.0, 50.0], [60.0, 0.0, 12.0, 50.0], [0.0, -28.0, 118.0, 8.0], [0.0, 28.0, 118.0, 8.0], [-54.5, -17.0, 17.0, 22.0], [54.5, -17.0, 17.0, 22.0], [-54.5, 17.0, 17.0, 22.0], [54.5, 17.0, 17.0, 22.0], [-18.0, 0.0, 14.0, 64.0], [18.0, 0.0, 14.0, 64.0], [0.0, -27.0, 122.0, 6.0], [0.0, 27.0, 122.0, 6.0], [-57.5, -15.5, 15.0, 21.0], [57.5, -15.5, 15.0, 21.0], [-58.5, -1.0, 5.0, 44.0, 14.0], [58.5, -1.0, 5.0, 44.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er25_subspace_array_webcam_lightbar_hood();

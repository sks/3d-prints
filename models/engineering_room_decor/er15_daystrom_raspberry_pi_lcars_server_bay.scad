// ============================================================================
// ER15: Daystrom Institute LCARS Raspberry Pi 4/5 Homelab Server Bay
// ============================================================================
// Purpose: Desk or wall-mountable Starfleet Daystrom Institute computer core
//   sled for a Raspberry Pi 4 or 5 homelab server node (58 x 49 mm M2.5 hole
//   spacing), with raised airflow standoff bosses, angled front LCARS status
//   telemetry bumper, and side PoE/Ethernet/USB cable guards.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Server Sled Dimensions] */
// Sled length (mm)
sled_l = 122.0; // [105:2:155]
// Sled width (mm)
sled_w = 88.0;  // [75:2:115]
// Base deck thickness (mm)
base_h = 5.4;   // [4.5:0.2:7.5]

module er15_daystrom_raspberry_pi_lcars_server_bay() {
    // Standard Raspberry Pi B+ / 4 / 5 mounting pattern: 58.0 x 49.0 mm
    pi_dx = 58.0;
    pi_dy = 49.0;

    difference() {
        union() {
            // Color 1: Dark Hull Structural Server Sled Deck & Side Armor Fins
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(sled_l, sled_w, 8);

                // Side airflow armor walls with 45-deg slopes
                for (sy = [-sled_w * 0.42, sled_w * 0.42])
                    translate([0, sy, base_h - 0.4])
                        hull() {
                            cube([sled_l - 22, 7.0, 0.2], center = true);
                            translate([0, 0, 14.0])
                                cube([sled_l - 38, 4.5, 0.2], center = true);
                        }

                // 4 Raspberry Pi M2.5 Standoff Bosses
                for (sx = [-pi_dx / 2, pi_dx / 2])
                    for (sy = [-pi_dy / 2, pi_dy / 2])
                        translate([sx - 4.0, sy, base_h - 0.4])
                            cylinder(h = 5.4, d1 = 7.6, d2 = 6.2, $fn = 24);
            }

            // Color 2: Sciences Blue Daystrom Institute Cooling Louver Matrix
            st_color(ST_SCI_BLUE)
                translate([-4.0, 0, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            for (k = [-2 : 2])
                                translate([k * 12.0, 0])
                                    st_pill_2d(6.0, pi_dy - 10.0);
                        }

            // Color 3: LCARS Gold Front Console Telemetry Header & Side Badges
            st_color(ST_LCARS_GOLD) {
                translate([sled_l * 0.36, 0, base_h - 0.4])
                    linear_extrude(height = 4.2, convexity = 8)
                        union() {
                            st_rounded_rect_2d(18.0, sled_w - 22.0, 4.0);
                            translate([-10.0, 0])
                                st_delta_2d(w = 13, h = 18);
                        }
                for (sy = [-sled_w * 0.42, sled_w * 0.42])
                    translate([0, sy, base_h + 13.4])
                        linear_extrude(height = 1.6, convexity = 6)
                            st_pill_2d(sled_l - 42, 4.0);
            }

            // Color 4: Warp Cyan Isolinear Bus Activity Strips
            st_color(ST_WARP_CYAN)
                translate([sled_l * 0.36, 0, base_h + 3.4])
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sy = [-22, -11, 11, 22])
                            translate([0, sy])
                                st_pill_2d(11.0, 5.0);
        }

        // 4 M2.5 Self-Tapping Screw Bores in Pi Standoffs
        for (sx = [-pi_dx / 2, pi_dx / 2])
            for (sy = [-pi_dy / 2, pi_dy / 2])
                translate([sx - 4.0, sy, 2.0])
                    cylinder(h = 12.0, r = r_poly(2.35, 20), $fn = 20);

        // 4 Underside 8x3 mm Magnet Pockets on Z = 0 (for metal server racks)
        for (sx = [-sled_l * 0.34, sled_l * 0.34])
            for (sy = [-sled_w * 0.32, sled_w * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Rear 3M Command-Strip Recess for Wall Mounting
        er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);
    }
}

er15_daystrom_raspberry_pi_lcars_server_bay();

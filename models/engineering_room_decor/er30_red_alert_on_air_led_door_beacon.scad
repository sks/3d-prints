// ============================================================================
// ER30: Starfleet "RED ALERT / ON AIR" Armored LED Doorway Status Beacon
// ============================================================================
// Purpose: Corridor or office doorway status beacon patterned after the iconic
//   TNG/SNW Red Alert wall indicator, featuring a 0.8 mm printable translucent
//   diffuser lens, armored crimson chevron blast louvers, and a rear 12.4 mm
//   addressable WLED strip trench for automated meeting/focus alerts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Opal Diffuser White (#f8fafc),
//   Command Red (#ef4444), and LCARS Gold (#f59e0b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Red Alert Beacon Dimensions] */
// Beacon width (mm)
alert_w = 148.0; // [110:4:200]
// Beacon height (mm)
alert_h = 84.0;  // [64:2:120]
// Beacon projection depth (mm)
alert_z = 22.0;  // [16:1:32]

module er30_red_alert_on_air_led_door_beacon() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Bulkhead Frame & Side Blast Coaming
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 4.6, convexity = 6)
                    st_chamfer_rect_2d(alert_w, alert_h, 14);

                for (sy = [-alert_h * 0.36, alert_h * 0.36])
                    translate([0, sy, 4.2])
                        hull() {
                            cube([alert_w - 28, 7.5, 0.2], center = true);
                            translate([0, 0, alert_z - 7.0])
                                cube([alert_w - 42, 4.5, 0.2], center = true);
                        }
            }

            // Color 2: Opal Diffuser White 0.8mm Translucent Alert Lens Window
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, 4.2])
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        st_chamfer_rect_2d(alert_w - 22, alert_h * 0.62, 8);

            // Color 3: Command Red Armored Red-Alert Chevron Blast Louvers
            st_color(ST_CMD_RED) {
                for (i = [-2 : 2])
                    translate([i * 22.0, 0, 4.2])
                        rotate([90, 0, 90])
                            linear_extrude(height = 8.5, center = true, convexity = 6)
                                polygon([
                                    [-alert_h * 0.38, 0],
                                    [-alert_h * 0.22, alert_z - 4.2],
                                    [ alert_h * 0.22, alert_z - 4.2],
                                    [ alert_h * 0.38, 0]
                                ]);
            }

            // Color 4: LCARS Gold Central Alert Header Strip & End Badges
            st_color(ST_LCARS_GOLD) {
                translate([0, 0, alert_z - 1.6])
                    linear_extrude(height = 1.6, convexity = 6)
                        st_pill_2d(alert_w - 46, 11.0);

                for (sx = [-alert_w * 0.41, alert_w * 0.41])
                    translate([sx, 0, 4.2])
                        linear_extrude(height = 2.6, convexity = 8)
                            st_delta_2d(w = 13, h = 18);
            }
        }

        // Dual Rear 12.4 mm WLED Strip Channels stopping directly beneath the 0.8mm diffuser
        for (sy = [-10.0, 10.0])
            translate([0, sy, 0])
                er_led_strip_channel(len = alert_w + 4, strip_w = 12.4, depth = 4.2);

        // Rear 3M Command-Strip Recesses on Top & Bottom Flanks
        for (sy = [-alert_h * 0.36, alert_h * 0.36])
            translate([0, sy, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 14.0, l = 54.0, depth = 1.4);

        // Left & Right Keyhole Wall Mounts
        for (sx = [-alert_w * 0.41, alert_w * 0.41])
            translate([sx, -16.0, 0])
                er_keyhole_thru(total_h = 8.0);
    }
}

er30_red_alert_on_air_led_door_beacon();

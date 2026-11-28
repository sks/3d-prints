// ============================================================================
// ER22: LCARS Monitor Upper-Corner Swept Bezel Wing & Cable Hook
// ============================================================================
// Purpose: Renter-friendly 3M-mounted LCARS corner bezel wing that attaches to
//   the upper or lower corner of an ultrawide or dual-monitor battlestation,
//   framing the screen in an Enterprise-D bridge elbow with an integrated rear
//   headset/webcam cable management hook and ambient bias-LED channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Sciences Blue (#0284c7).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bezel Wing Dimensions] */
// Horizontal wing span (mm)
wing_w = 152.0; // [110:4:210]
// Vertical wing span (mm)
wing_h = 104.0; // [80:4:150]
// Arm width (mm)
arm_w = 34.0;   // [26:2:48]

module er22_lcars_monitor_corner_bezel_wing() {
    difference() {
        union() {
            // Color 1: Dark Hull Structural L-Wing Chassis & Rear Monitor-Edge Lip
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.6, convexity = 6)
                    st_lcars_elbow_2d(
                        w = wing_w,
                        h = wing_h,
                        col_w = arm_w,
                        bar_h = arm_w * 0.78,
                        r_out = 22,
                        r_in = 10
                    );

                // Integrated Rear Headset / Display Cable Hook on Vertical Column
                translate([-wing_w / 2 + arm_w * 0.5, -wing_h * 0.22, 5.2])
                    hull() {
                        cube([16.0, 12.0, 0.2], center = true);
                        translate([0, 0, 12.0])
                            cube([12.0, 9.0, 0.2], center = true);
                    }
            }

            // Color 2: Operations Amber Swept LCARS Elbow Overlay
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 5.2])
                    linear_extrude(height = 2.0, convexity = 8)
                        st_lcars_elbow_2d(
                            w = wing_w - 8,
                            h = wing_h - 8,
                            col_w = arm_w - 8,
                            bar_h = arm_w * 0.78 - 6,
                            r_out = 18,
                            r_in = 8
                        );

            // Color 3: LCARS Gold Stardate Header Pills & Starfleet Delta Badge
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 6.8])
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            translate([-wing_w / 2 + arm_w * 0.5, wing_h / 2 - arm_w * 0.42])
                                st_delta_2d(w = 14, h = 20);
                            for (i = [0 : 2])
                                translate([-4.0 + i * 26.0, wing_h / 2 - arm_w * 0.39])
                                    st_pill_2d(20.0, 9.5);
                        }

            // Color 4: Sciences Blue Vertical Subspace Telemetry Bars
            st_color(ST_SCI_BLUE)
                translate([0, 0, 6.8])
                    linear_extrude(height = 1.6, convexity = 8)
                        for (k = [0 : 2])
                            translate([-wing_w / 2 + arm_w * 0.5, -6.0 - k * 14.0])
                                st_pill_2d(arm_w - 14, 7.5);
        }

        // Rear 3M Command-Strip Recesses on Horizontal & Vertical Arms
        translate([12.0, wing_h / 2 - arm_w * 0.39, 0])
            rotate([0, 0, 90])
                er_command_strip_recess(w = 15.0, l = 48.0, depth = 1.4);
        translate([-wing_w / 2 + arm_w * 0.5, -12.0, 0])
            er_command_strip_recess(w = 15.0, l = 44.0, depth = 1.4);

        // Rear Bias-LED Strip Channel along Top Horizontal Wing
        translate([8.0, wing_h / 2 - arm_w * 0.39, 0])
            er_led_strip_channel(len = wing_w * 0.72, strip_w = 12.4, depth = 2.8);
    }
}

er22_lcars_monitor_corner_bezel_wing();

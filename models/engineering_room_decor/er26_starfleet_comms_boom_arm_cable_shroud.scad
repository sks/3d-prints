// ============================================================================
// ER26: Starfleet Comms Microphone Boom-Arm Fairing & XLR Cable Shroud
// ============================================================================
// Purpose: Clip-on Starfleet Communications fairing and XLR/USB-C microphone
//   cable shroud for standard studio boom arms (Rode PSA1, Blue Compass,
//   Elgato Wave Mic Arm), dressing the tubular arm in LCARS telemetry armor
//   while locking the mic cable cleanly inside compliant retention jaws.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Boom Fairing Dimensions] */
// Fairing length (mm)
fair_l = 154.0; // [110:4:210]
// Fairing width (mm)
fair_w = 48.0;  // [38:2:64]
// Fairing height (mm)
fair_h = 26.0;  // [20:1:36]

module er26_starfleet_comms_boom_arm_cable_shroud() {
    difference() {
        union() {
            // Color 1: Dark Hull Aerodynamic Boom Saddle & Compliant Cable Jaws
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.4, convexity = 6)
                    st_chamfer_rect_2d(fair_l, fair_w, 7);

                // Dual longitudinal boom-arm clip walls (45-deg self-supporting profile)
                for (sy = [-fair_w * 0.32, fair_w * 0.32])
                    translate([0, sy, 5.0])
                        hull() {
                            cube([fair_l - 14, 7.5, 0.2], center = true);
                            translate([0, 0, fair_h - 5.0])
                                cube([fair_l - 26, 5.0, 0.2], center = true);
                        }
            }

            // Color 2: Operations Amber Side Telemetry Rib Strips
            st_color(ST_LCARS_AMBER)
                for (sy = [-fair_w * 0.32, fair_w * 0.32])
                    translate([0, sy, fair_h - 0.4])
                        linear_extrude(height = 1.6, convexity = 6)
                            st_pill_2d(fair_l - 28, 4.6);

            // Color 3: LCARS Gold Cross-Arch Cable Retention Straps & Comms Badge
            st_color(ST_LCARS_GOLD) {
                for (i = [-2 : 2])
                    translate([i * 28.0, 0, 5.0])
                        linear_extrude(height = 3.2, convexity = 6)
                            st_rounded_rect_2d(10.0, fair_w - 8, 2.5);

                translate([0, 0, 5.0])
                    linear_extrude(height = 3.6, convexity = 8)
                        st_delta_2d(w = 14, h = 20);
            }

            // Color 4: Warp Cyan Subspace Carrier Wave Indicators
            st_color(ST_WARP_CYAN)
                translate([0, 0, 5.0])
                    linear_extrude(height = 2.2, convexity = 6)
                        for (i = [-1.5, -0.5, 0.5, 1.5])
                            translate([i * 28.0, 0])
                                st_pill_2d(14.0, 7.0);
        }

        // Underside 6.5 mm XLR / USB-C Microphone Cable Channel on Z = 0 (45-deg roof!)
        rotate([90, 0, 90])
            linear_extrude(height = fair_l + 10, center = true, convexity = 4)
                polygon([
                    [-3.6, -0.1],
                    [-3.6,  2.2],
                    [ 0.0,  4.4],
                    [ 3.6,  2.2],
                    [ 3.6, -0.1]
                ]);

        // Velcro Tie-Strap Slots for Universal Boom-Arm Tube Diameters (12-22 mm)
        for (sx = [-fair_l * 0.32, fair_l * 0.32])
            for (sy = [-fair_w * 0.32, fair_w * 0.32])
                translate([sx, sy, 11.0])
                    rotate([90, 0, 0])
                        cylinder(h = 16.0, d = 6.0, center = true, $fn = 4);

        // 2 Underside 8x3 mm Neodymium Magnet Pockets for Steel Boom Arms
        for (sx = [-fair_l * 0.22, fair_l * 0.22])
            translate([sx, fair_w * 0.26, 0])
                st_mag_pocket_bottom();
    }
}

er26_starfleet_comms_boom_arm_cable_shroud();

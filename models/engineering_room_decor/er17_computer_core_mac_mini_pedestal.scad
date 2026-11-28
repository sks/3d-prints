// ============================================================================
// ER17: Enterprise Main Computer Core Mini-PC / Mac Mini Cooling Pedestal
// ============================================================================
// Purpose: Radial airflow pedestal stand for a Mac Mini, Intel NUC, or homelab
//   mini-PC, elevating the chassis on 8 Starfleet computer-core isolinear
//   Cooling buttresses with 360-degree intake vents, underside WLED halo ring
//   channel, and rear power/Ethernet cable management arch.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Pedestal Dimensions] */
// Outer pedestal diameter (mm)
ped_d = 156.0; // [120:4:210]
// Pedestal height (mm)
ped_h = 24.0;  // [18:1:36]

module er17_computer_core_mac_mini_pedestal() {
    r_out = ped_d / 2;

    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Base Ring & 8 Radial Computer Core Buttresses
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.5, convexity = 8)
                    union() {
                        difference() {
                            rotate([0, 0, 22.5])
                                circle(r = r_out, $fn = 8);
                            circle(r = r_out * 0.46, $fn = 48);
                        }
                        for (a = [0 : 45 : 315])
                            rotate([0, 0, a])
                                square([r_out * 1.7, 9.0], center = true);
                    }

                // 8 Elevated Chassis Support Pillars with 45-deg self-supporting profiles
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.68, 0, 5.0])
                            hull() {
                                cube([24.0, 12.0, 0.2], center = true);
                                translate([0, 0, ped_h - 8.0])
                                    cube([20.0, 9.5, 0.2], center = true);
                            }
            }

            // Color 2: Sciences Blue Mid-Deck Computer Core Cooling Ring
            st_color(ST_SCI_BLUE)
                translate([0, 0, 5.0])
                    linear_extrude(height = 4.0, convexity = 8)
                        difference() {
                            circle(r = r_out * 0.84, $fn = 64);
                            circle(r = r_out * 0.56, $fn = 64);
                        }

            // Color 3: LCARS Gold Upper Chassis Retaining Lip & Center Core Emblem
            st_color(ST_LCARS_GOLD) {
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.68, 0, ped_h - 3.2])
                            linear_extrude(height = 3.2, convexity = 6)
                                st_rounded_rect_2d(19.0, 8.5, 2.0);

                translate([0, 0, 5.0])
                    linear_extrude(height = 3.0, convexity = 8)
                        er_sce_gear_delta_2d(r_outer = r_out * 0.28, teeth = 16);
            }

            // Color 4: Warp Cyan Radial Subspace Bus Traces
            st_color(ST_WARP_CYAN)
                translate([0, 0, 8.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        for (a = [22.5 : 45 : 337.5])
                            rotate([0, 0, a])
                                translate([r_out * 0.70, 0])
                                    st_pill_2d(16.0, 4.5);
        }

        // Cross-Shaped Underside 12.4 mm WLED Underglow Strip Channels on Z = 0
        for (a = [0, 90])
            rotate([0, 0, a])
                er_led_strip_channel(len = ped_d + 4, strip_w = 12.4, depth = 3.0);

        // 4 Underside 8x3 mm Magnet Pockets
        for (a = [45, 135, 225, 315])
            rotate([0, 0, a])
                translate([r_out * 0.72, 0, 0])
                    st_mag_pocket_bottom();
    }
}

er17_computer_core_mac_mini_pedestal();

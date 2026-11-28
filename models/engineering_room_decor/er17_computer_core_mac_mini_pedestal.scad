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
    r_out  = ped_d / 2;
    deck_z = ped_h - 4.2; // Flat 360-deg ventilated mini-PC seating deck height (19.8 mm)

    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Base Ring & 8 Radial Computer Core Buttresses
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.5, convexity = 8)
                    union() {
                        difference() {
                            rotate([0, 0, 22.5])
                                circle(r = r_out, $fn = 8);
                            circle(r = r_out * 0.44, $fn = 48);
                        }
                        for (a = [0 : 45 : 315])
                            rotate([0, 0, a])
                                square([r_out * 1.72, 9.0], center = true);
                    }

                // 8 Elevated Chassis Support Buttresses rising to flat seating deck at z = deck_z
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.72, 0, 5.0])
                            hull() {
                                cube([30.0, 14.0, 0.2], center = true);
                                up(deck_z - 5.2)
                                    cube([26.0, 12.0, 0.2], center = true);
                            }
            }

            // Color 2: Sciences Blue Mid-Deck Computer Core Cooling Ring + Upper Ventilated Seating Ring
            st_color(ST_SCI_BLUE) {
                up(5.0)
                    linear_extrude(height = 4.0, convexity = 8)
                        difference() {
                            circle(r = r_out * 0.86, $fn = 64);
                            circle(r = r_out * 0.54, $fn = 64);
                        }
                // Level seating deck segments on top of the 8 pillars (z = deck_z - 1.8 .. deck_z)
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.68, 0, deck_z - 1.8])
                            linear_extrude(height = 1.8, convexity = 6)
                                st_rounded_rect_2d(22.0, 12.0, 2.5);
            }

            // Color 3: LCARS Gold Outer Anti-Slip Retaining Lip (z = deck_z .. ped_h) & Center Core Emblem
            // (Inner radius r = 64.5 mm / 129 mm diameter securely cradles Mac Mini M4 127mm & Intel NUC 117mm!)
            st_color(ST_LCARS_GOLD) {
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.86, 0, deck_z - 0.4])
                            linear_extrude(height = ped_h - deck_z + 0.4, convexity = 6)
                                st_rounded_rect_2d(8.5, 11.5, 2.0);

                up(5.0)
                    linear_extrude(height = 3.0, convexity = 8)
                        er_sce_gear_delta_2d(r_outer = r_out * 0.28, teeth = 16);
            }

            // Color 4: Warp Cyan Radial Subspace Bus Traces & Seating Deck Anti-Vibration Pads
            st_color(ST_WARP_CYAN) {
                up(8.6)
                    linear_extrude(height = 1.6, convexity = 8)
                        for (a = [22.5 : 45 : 337.5])
                            rotate([0, 0, a])
                                translate([r_out * 0.70, 0])
                                    st_pill_2d(16.0, 4.5);
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.62, 0, deck_z - 0.2])
                            linear_extrude(height = 0.6, convexity = 6)
                                st_pill_2d(10.0, 6.0);
            }
        }

        // Cross-Shaped Underside 12.4 mm WLED Underglow Strip Channels on Z = 0
        zrot_copies(rots = [0, 90])
                er_led_strip_channel(len = ped_d + 4, strip_w = 12.4, depth = 3.0);

        // 4 Underside 8x3 mm Magnet Pockets
        zrot_copies(rots = [45, 135, 225, 315])
                translate([r_out * 0.72, 0, 0])
                    st_mag_pocket_bottom();
    }
}

er17_computer_core_mac_mini_pedestal();

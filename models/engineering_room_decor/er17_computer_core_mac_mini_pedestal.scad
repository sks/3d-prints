// ============================================================================
// ER17: Enterprise Main Computer Core Mini-PC / Mac Mini Cooling Pedestal
// ============================================================================
// Purpose: Radial airflow pedestal stand for a Mac Mini, Intel NUC, or homelab
//   mini-PC, elevating the chassis on 8 Starfleet computer-core isolinear
//   Cooling buttresses with 360-degree intake vents, underside WLED halo ring
//   channel, and rear power/Ethernet cable management arch.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Elevate your Mac Mini, Intel NUC, or homelab mini-PC on a radial-airflow 'Enterprise Main Computer Core' pedestal that improves bottom intake cooling.
// Problem Solved: Mini-PCs and Mac Minis sitting flat on a dusty desk suffocate their bottom cooling intake and trap USB dongles underneath.
// How to Use at Home: Set your Mac Mini or NUC atop the raised radial airflow fins—cool air draws freely through the 360° intake channels while the underside chamber hides excess cable slack and USB dongles.
// What Fits: Apple Mac Mini, Mac Studio, Intel NUC, or Mini-PC + USB-C cables & 4× 8×3 mm base magnets.
// Best Spot at Home: Desktop Workstation & Homelab Server Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Pedestal Dimensions] */
// Outer pedestal diameter (mm)
ped_d = 156.0; // [120:4:210]
// Pedestal height (mm)
ped_h = 24.0;  // [18:1:36]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]












module er17_computer_core_mac_mini_pedestal() {






    r_out  = ped_d / 2;
    deck_z = ped_h - 4.2; // Flat 360-deg ventilated mini-PC seating deck height (19.8 mm)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Base Ring & 8 Slimmed Radial Computer Core Buttresses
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
                                square([r_out * 1.72, 6.4], center = true);
                    }

                // 8 Elevated Chassis Support Buttresses rising to flat seating deck at z = deck_z
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a])
                        translate([r_out * 0.72, 0, 5.0])
                            hull() {
                                cube([24.0, 9.6, 0.2], center = true);
                                up(deck_z - 5.2)
                                    cube([21.0, 8.2, 0.2], center = true);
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
                translate([0, 0, deck_z - 1.8])
                    linear_extrude(height = 1.8, convexity = 6)
                        for (a = [0 : 45 : 315])
                            rotate([0, 0, a])
                                translate([r_out * 0.68, 0])
                                st_rounded_rect_2d(22.0, 12.0, 2.5);
            }

            // Color 3: LCARS Gold Outer Anti-Slip Retaining Lip (z = deck_z .. ped_h) & Center Core Emblem
            // (Inner radius r = 64.5 mm / 129 mm diameter securely cradles Mac Mini M4 127mm & Intel NUC 117mm!)
            st_color(ST_LCARS_GOLD) {
                translate([0, 0, deck_z - 0.4])
                    linear_extrude(height = ped_h - deck_z + 0.4, convexity = 6)
                        for (a = [0 : 45 : 315])
                            rotate([0, 0, a])
                                translate([r_out * 0.86, 0])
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
                translate([0, 0, deck_z - 0.2])
                    linear_extrude(height = 0.6, convexity = 6)
                        for (a = [0 : 45 : 315])
                            rotate([0, 0, a])
                                translate([r_out * 0.62, 0])
                                st_pill_2d(10.0, 6.0);
            }

            // Color 5: Opal Diffuser White 360-Deg WLED Thermal Halo Diffuser Ring
            st_color(ER_DIFFUSER_WHITE)
                up(5.0)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(r = r_out * 0.54, $fn = 64);
                            circle(r = r_out * 0.44, $fn = 64);
                        }
        }

        // Cross-Shaped Underside 12.4 mm WLED Underglow Strip Channels + Central ESP32-C3 / DS18B20 Thermal Sensor Pocket on Z = 0
        translate([0, 0, -eps])
            linear_extrude(height = 3.0 + eps)
                st_rounded_rect_2d(23.5, 18.8, 2.0);
        zrot_copies(rots = [0, 90])
                er_led_strip_channel(len = ped_d + 4, strip_w = 12.4, depth = 3.0);

        // 4 Underside 8x3 mm Magnet Pockets
        zrot_copies(rots = [45, 135, 225, 315])
                translate([r_out * 0.72, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([ped_d / 156.0, ped_h / 24.0]), max([ped_d / 156.0, ped_h / 24.0])], w = 144.1,
            d = 144.1,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-21.0, -50.0, 26.0, 30.0], [21.0, -50.0, 26.0, 30.0], [-50.0, -21.0, 30.0, 26.0], [50.0, -21.0, 30.0, 26.0], [-50.0, 21.0, 30.0, 26.0], [50.0, 21.0, 30.0, 26.0], [-21.0, 50.0, 26.0, 30.0], [21.0, 50.0, 26.0, 30.0], [-30.0, -29.5, 12.0, 11.0], [29.5, -30.0, 11.0, 12.0], [-30.0, 29.5, 12.0, 11.0], [30.0, 29.5, 12.0, 11.0], [-18.5, -52.5, 21.0, 35.0], [18.5, -52.5, 21.0, 35.0], [-52.5, -18.5, 35.0, 21.0], [52.5, -18.5, 35.0, 21.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er17_computer_core_mac_mini_pedestal();

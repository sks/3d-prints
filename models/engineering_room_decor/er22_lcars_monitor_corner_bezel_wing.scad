// ============================================================================
// ER22: LCARS Monitor Upper-Corner Swept Bezel Wing & Cable Hook
// ============================================================================
// Purpose: Renter-friendly 3M-mounted LCARS corner bezel wing that attaches to
//   the upper or lower corner of an ultrawide or dual-monitor battlestation,
//   framing the screen in an Enterprise-D bridge elbow with an integrated rear
//   headset/webcam cable management hook and ambient bias-LED channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Sciences Blue (#0284c7).
// Real-Life Hook: Frame the upper corner of your monitor in an iconic swept LCARS gold-and-amber wing that holds your headset cable or webcam cord out of sight.
// Problem Solved: Plain black monitor bezels look sterile, and webcam or headphone cords drape awkwardly across the corner of your screen.
// How to Use at Home: Attach the L-channel wing to the top corner of your monitor bezel using thin 3M Command strips (zero residue!) and loop your webcam, lightbar, or headset cable through the rear integrated guide hook.
// What Fits: Fits flat/ultrawide monitor top corners; holds webcam/headset cables + 3M Command strip mount.
// Best Spot at Home: Upper Left or Right Corner of Desktop Monitor
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bezel Wing Dimensions] */
// Horizontal wing span (mm)
wing_w = 152.0; // [110:4:210]
// Vertical wing span (mm)
wing_h = 104.0; // [80:4:150]
// Arm width (mm)
arm_w = 34.0;   // [26:2:48]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er22_lcars_monitor_corner_bezel_wing() {



    bar_h = arm_w * 0.78;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Structural L-Wing Chassis, Inner Monitor-Corner Registration Lip
            // & Outer Side Headset / Display-Cable U-Hook
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.6, convexity = 8)
                    union() {
                        st_lcars_elbow_2d(
                            w = wing_w,
                            h = wing_h,
                            col_w = arm_w,
                            bar_h = bar_h,
                            r_out = 22,
                            r_in = 10
                        );
                        // Outer left (-X) U-Hook arm with upturned cable/headset retention pommel (prints flat on Z=0!)
                        translate([-wing_w / 2, -wing_h * 0.16])
                            polygon([
                                [  2.0, -10.0],
                                [-16.0, -10.0],
                                [-20.0,  -6.0],
                                [-20.0,  14.0],
                                [-13.5,  14.0],
                                [-13.5,  -2.0],
                                [  2.0,  -2.0]
                            ]);
                    }

                // Raised Inner Monitor-Bezel Corner Alignment Flange (z = 5.2..11.2 mm)
                // (Hooks flush against the top and side outer edges of the monitor bezel!)
                up(5.2)
                    linear_extrude(height = 6.0, convexity = 8)
                        intersection() {
                            difference() {
                                st_lcars_elbow_2d(
                                    w = wing_w,
                                    h = wing_h,
                                    col_w = arm_w + 0.2,
                                    bar_h = bar_h + 0.2,
                                    r_out = 22,
                                    r_in = 10
                                );
                                st_lcars_elbow_2d(
                                    w = wing_w + 10,
                                    h = wing_h + 10,
                                    col_w = arm_w - 4.2,
                                    bar_h = bar_h - 4.2,
                                    r_out = 22,
                                    r_in = 14.2
                                );
                            }
                            translate([8.0, -8.0])
                                square([wing_w - 16, wing_h - 16], center = true);
                        }

                // Reinforced 3D Headset / Cable Hook Pommel on Outer Left Flank
                translate([-wing_w / 2 - 16.75, -wing_h * 0.16 + 2.0, 5.2])
                    hull() {
                        cube([6.5, 22.0, 0.2], center = true);
                        translate([0, 3.0, 6.0])
                            cube([5.0, 14.0, 0.2], center = true);
                    }
            }

            // Color 2: Operations Amber Swept LCARS Elbow Overlay
            st_color(ST_LCARS_AMBER)
                up(5.2)
                    linear_extrude(height = 2.0, convexity = 8)
                        st_lcars_elbow_2d(
                            w = wing_w - 8,
                            h = wing_h - 8,
                            col_w = arm_w - 8,
                            bar_h = bar_h - 8,
                            r_out = 18,
                            r_in = 12
                        );

            // Color 3: LCARS Gold Stardate Header Pills, Hook Cap & Starfleet Delta Badge
            st_color(ST_LCARS_GOLD)
                up(6.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            translate([-wing_w / 2 + arm_w * 0.45, wing_h / 2 - bar_h * 0.45])
                                st_delta_2d(w = 13, h = 19);
                            for (i = [0 : 2])
                                translate([-2.0 + i * 26.0, wing_h / 2 - bar_h * 0.42])
                                    st_pill_2d(20.0, 8.5);
                        }

            // Color 4: Sciences Blue Unobstructed Vertical Subspace Telemetry Bars
            st_color(ST_SCI_BLUE)
                up(6.8)
                    linear_extrude(height = 1.6, convexity = 8)
                        for (k = [0 : 2])
                            translate([-wing_w / 2 + arm_w * 0.46, -4.0 - k * 13.0])
                                st_pill_2d(arm_w - 14, 7.0);
        }

        // Rear 3M Command-Strip Recesses on Horizontal & Vertical Arms (separated from bias-LED channel!)
        translate([14.0, wing_h / 2 - bar_h * 0.68, 0])
            rotate([0, 0, 90])
                er_command_strip_recess(w = 10.5, l = 48.0, depth = 1.4);
        translate([-wing_w / 2 + arm_w * 0.46, -12.0, 0])
            er_command_strip_recess(w = 15.0, l = 44.0, depth = 1.4);

        // Rear Bias-LED Strip Channel along Outer Top Edge of Horizontal Wing
        translate([10.0, wing_h / 2 - 7.0, 0])
            er_led_strip_channel(len = wing_w * 0.72, strip_w = 10.5, depth = 2.8);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([wing_w / 152.0, wing_h / 104.0, arm_w / 34.0]), max([wing_w / 152.0, wing_h / 104.0, arm_w / 34.0])], w = 186.0,
            d = 104.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-58.0, 25.0, 28.0, 26.0], [-47.5, -6.0, 7.0, 88.0], [56.0, 32.5, 32.0, 11.0], [-42.0, 32.5, 60.0, 11.0], [-72.0, 0.0, 4.0, 68.0], [-56.0, 29.5, 18.0, 35.0], [-54.5, -41.5, 21.0, 11.0], [-84.0, -23.0, 14.0, 4.0], [-52.5, 31.0, 11.0, 38.0], [-57.5, -38.5, 27.0, 5.0], [-51.0, -43.0, 14.0, 14.0], [-58.5, 27.0, 23.0, 30.0], [57.0, 30.5, 34.0, 7.0], [-57.0, 30.0, 32.0, 14.0], [69.0, 34.0, 4.0, 14.0], [-56.0, -40.0, 24.0, 8.0], [-46.5, -11.5, 5.0, 71.0, 8.0], [54.5, 30.5, 29.0, 5.0, 8.0], [-25.0, 30.5, 26.0, 5.0, 8.0], [-42.0, 27.5, 6.0, 5.0, 8.0], [-37.5, 29.5, 9.0, 5.0, 8.0], [-44.5, 25.0, 5.0, 6.0, 8.0], [-45.5, 22.5, 5.0, 7.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er22_lcars_monitor_corner_bezel_wing();

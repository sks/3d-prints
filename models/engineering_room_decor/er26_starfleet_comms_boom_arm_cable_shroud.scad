// ============================================================================
// ER26: Starfleet Comms Microphone Boom-Arm Fairing & XLR Cable Shroud
// ============================================================================
// Purpose: Clip-on Starfleet Communications fairing and XLR/USB-C microphone
//   cable shroud for standard studio boom arms (Rode PSA1, Blue Compass,
//   Elgato Wave Mic Arm), dressing the tubular arm in LCARS telemetry armor
//   while locking the mic cable cleanly inside compliant retention jaws.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// Real-Life Hook: Snap a sleek 'Starfleet Comms' fairing onto your podcast microphone boom arm to lock messy XLR or USB-C mic cables cleanly along the tube.
// Problem Solved: Loose XLR and USB microphone cords wrapped around a scissor boom arm snag on your keyboard and look messy on camera.
// How to Use at Home: Press the compliant C-channel shroud onto your microphone boom arm tube and tuck your XLR or USB-C mic cable into the integrated parallel cable channel.
// What Fits: XLR or USB-C microphone cable + standard podcast boom arm tubes & 2× 8×3 mm magnets.
// Best Spot at Home: Podcast / Streaming Microphone Boom Arm
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Boom Fairing Dimensions] */
// Fairing length (mm)
fair_l = 154.0; // [110:4:210]
// Fairing width (mm)
fair_w = 48.0;  // [38:2:64]
// Fairing height (mm)
fair_h = 26.0;  // [20:1:36]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er26_starfleet_comms_boom_arm_cable_shroud() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Boom-Arm Saddle Base & Top Compliant Omega (Ω) XLR/USB-C Cable Jaws!
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 8.4, convexity = 6)
                    st_chamfer_rect_2d(fair_l, fair_w, 7);

                // Central Top Spine with Compliant Omega (Ω) Snap-In XLR / USB Microphone Cable Channel!
                // (7.0 mm bore with 4.8 mm elastic snap throat -> locks standard 6-7mm XLR mic cable!)
                up(8.0)
                    rotate([90, 0, 90])
                        linear_extrude(height = fair_l - 16, center = true, convexity = 10)
                            difference() {
                                polygon([
                                    [-13.0,  0.0],
                                    [ -9.0, fair_h - 8.0],
                                    [  9.0, fair_h - 8.0],
                                    [ 13.0,  0.0]
                                ]);
                                translate([0, (fair_h - 8.0) - 4.8])
                                    er_cable_omega_cutout_2d(bore_d = 7.0, throat_w = 4.8, flare_w = 8.2, throat_h = 3.8);
                            }

                // Dual outer aerodynamic fairing side cheeks
                for (sy = [-fair_w * 0.36, fair_w * 0.36])
                    translate([0, sy, 8.0])
                        hull() {
                            cube([fair_l - 14, 6.0, 0.2], center = true);
                            up(9.0)
                                cube([fair_l - 26, 4.0, 0.2], center = true);
                        }
            }

            // Color 2: Operations Amber Side Telemetry Rib Strips
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 16.6])
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sy = [-fair_w * 0.36, fair_w * 0.36])
                            translate([0, sy])
                            st_pill_2d(fair_l - 28, 3.8);

            // Color 3: LCARS Gold Cross-Flank Telemetry Saddles & Top Cable Jaw Trim
            st_color(ST_LCARS_GOLD) {
                translate([0, 0, 8.0])
                    linear_extrude(height = 2.4, convexity = 6)
                        for (sy = [-1, 1])
                            for (i = [-2 : 2])
                                translate([i * 28.0, sy * 15.0])
                                st_rounded_rect_2d(10.0, 9.0, 2.0);
                translate([0, 0, fair_h - 0.4])
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sy = [-6.4, 6.4])
                            translate([0, sy])
                            st_pill_2d(fair_l - 22, 3.2);
            }

            // Color 4: Warp Cyan Subspace Carrier Wave Indicators along Flanks
            st_color(ST_WARP_CYAN)
                translate([0, 0, 8.0])
                    linear_extrude(height = 1.8, convexity = 6)
                        for (sy = [-15.0, 15.0])
                            translate([0, sy])
                            for (i = [-1.5, -0.5, 0.5, 1.5])
                                translate([i * 28.0, 0])
                                    st_pill_2d(12.0, 5.5);
        }

        // Underside 15.6 mm Self-Supporting 45-Deg Gothic-Vaulted Boom-Arm Tube Saddle on Z = 0
        // (Cradles tubular studio microphone boom arms like Rode PSA1 / Blue Compass / Elgato Wave!)
        rotate([90, 0, 90])
            linear_extrude(height = fair_l + 10, center = true, convexity = 6)
                polygon([
                    [-7.8, -0.1],
                    [-7.8,  1.2],
                    [-1.3,  7.5],
                    [ 1.3,  7.5],
                    [ 7.8,  1.2],
                    [ 7.8, -0.1]
                ]);

        // 4 Transverse Flex-Relief Slots in Top Omega Cable Spine so Jaws Snap Smoothly
        for (i = [-1.5, -0.5, 0.5, 1.5])
            translate([i * 28.0, 0, fair_h - 3.5])
                cube([2.2, 20.0, 10.0], center = true);

        // 14mm Wide 45-Deg Vaulted Velcro Tie-Strap Slots for Universal Boom-Arm Tube Diameters (12-22 mm)
        for (sx = [-fair_l * 0.32, fair_l * 0.32])
            for (sy = [-fair_w * 0.36, fair_w * 0.36])
                translate([sx, sy, 8.2])
                    rotate([90, 0, 0])
                        linear_extrude(height = 16.0, center = true, convexity = 4)
                            polygon([
                                [-7.0, 0.0],
                                [-7.0, 2.2],
                                [-3.8, 5.4],
                                [ 3.8, 5.4],
                                [ 7.0, 2.2],
                                [ 7.0, 0.0]
                            ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Outer Flanks for Steel Boom Arms
        for (sx = [-fair_l * 0.22, fair_l * 0.22])
            for (sy = [-fair_w * 0.32, fair_w * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([fair_l / 154.0, fair_w / 48.0, fair_h / 26.0]), max([fair_l / 154.0, fair_w / 48.0, fair_h / 26.0])], w = 154.0,
            d = 48.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -16.0, 56.0, 12.0], [0.0, 16.0, 56.0, 12.0], [-54.5, -16.0, 29.0, 12.0], [54.5, -16.0, 29.0, 12.0], [-54.5, 16.0, 29.0, 12.0], [54.5, 16.0, 29.0, 12.0], [-57.5, -13.0, 35.0, 6.0], [57.5, -13.0, 35.0, 6.0], [-57.5, 13.0, 35.0, 6.0], [57.5, 13.0, 35.0, 6.0], [-56.0, -14.5, 32.0, 9.0], [56.0, -14.5, 32.0, 9.0], [-56.0, 14.5, 32.0, 9.0], [56.0, 14.5, 32.0, 9.0], [-54.0, -20.0, 30.0, 4.0], [54.0, -20.0, 30.0, 4.0], [0.0, -16.0, 56.0, 12.0, 6.0], [0.0, 16.0, 56.0, 12.0, 6.0], [-54.5, -16.0, 29.0, 12.0, 6.0], [54.5, -16.0, 29.0, 12.0, 6.0], [-54.5, 16.0, 29.0, 12.0, 6.0], [54.5, 16.0, 29.0, 12.0, 6.0], [-57.5, -13.0, 35.0, 6.0, 6.0], [57.5, -13.0, 35.0, 6.0, 6.0], [-57.5, 13.0, 35.0, 6.0, 6.0], [57.5, 13.0, 35.0, 6.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er26_starfleet_comms_boom_arm_cable_shroud();

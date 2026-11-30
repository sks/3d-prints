// ============================================================================
// ER24: "WARP CORE EJECTION / PROD DEPLOY" Safety Flip-Cover Switch Guard
// ============================================================================
// Purpose: Chief Engineer's emergency "PROD DEPLOY / WARP CORE EJECT" switch
//   guard featuring a single-key Cherry MX switch housing, warningchevron
//   collar, and a print-in-place living-hinge safety flip cover with snap
//   detents so you never accidentally deploy to production on a Friday.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Command Red (#ef4444),
//   LCARS Gold (#f59e0b), Operations Amber (#f97316), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Protect your most dangerous or dramatic hotkey ('PROD DEPLOY' / 'WARP CORE EJECT') under a hinged military-style safety flip hood!
// Problem Solved: You should never trigger a production deployment, stream end, or emergency reset without flipping open a physical safety cover first.
// How to Use at Home: Snap a Cherry MX switch and keycap into the armored base and click the rear trunnion pins of the hollow 18 mm vaulted red safety hood into the top C-clip hinge cradles. Flip open the cover to arm the switch, then press to deploy!
// What Fits: 1× Cherry MX mechanical switch + keycap (up to 16 mm tall), wire tunnel & 2× 8×3 mm base magnets.
// Best Spot at Home: Developer Desk, Streamer Console & Sim-Rig Dashboard
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Switch Guard Dimensions] */
// Base width (mm)
guard_w = 58.0; // [46:2:75]
// Base length (mm)
guard_l = 66.0; // [52:2:85]
// Switch base height (mm)
base_h = 18.0;  // [14:1:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er24_warp_core_ejection_prod_deploy_flip_cover() {



    cover_y = guard_l * 0.5 + 36.0;
    cap_x   = guard_w * 0.5 + 16.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // ====================================================================
        // PART A: CHERRY MX DEPLOY BUTTON BASE WITH SNAP-HINGE TRUNNION EARS
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Armored Switch Pedestal & Top Rear Hinge Knuckles
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h - 2.0, convexity = 6)
                        st_chamfer_rect_2d(guard_w, guard_l, 7);

                    // Dual Rear Top-Opening C-Clip Snap-Hinge Cradles (x = ±14.0 mm, y = guard_l*0.5 - 5.5)
                    // (Anchored at z = base_h - 2.4 directly into the dark hull base; Part B's Z=0 trunnions snap right in!)
                    for (sx = [-1, 1])
                        translate([sx * 14.0, guard_l * 0.5 - 5.5, base_h - 2.4])
                            rotate([90, 0, 90])
                                linear_extrude(height = 6.0, center = true, convexity = 8)
                                    difference() {
                                        hull() {
                                            translate([0, 0.2]) square([10.0, 0.4], center = true);
                                            translate([0, 6.2]) circle(d = 8.8, $fn = 28);
                                        }
                                        // 4.55 mm hinge pin socket bore
                                        translate([0, 6.2])
                                            circle(d = 4.55, $fn = 24);
                                        // 3.35 mm elastic C-clip snap-in entry throat opening at +Z
                                        translate([0, 9.4])
                                            square([3.35, 4.2], center = true);
                                    }
                }

                // Color 2: LCARS Gold Hazard Collar (flush switch plate at z = base_h - 1.8)
                st_color(ST_LCARS_GOLD)
                    up(base_h - 2.2)
                        linear_extrude(height = 2.2, convexity = 8)
                            difference() {
                                st_chamfer_rect_2d(guard_w - 4, guard_l - 4, 5);
                                square([14.05, 14.05], center = true);
                                translate([0, guard_l * 0.5 - 5.5])
                                    square([36.0, 11.5], center = true);
                            }

                // Color 4: Operations Amber Diagonal Hazard Warning Chevrons
                st_color(ST_LCARS_AMBER)
                    up(base_h - 0.2)
                        linear_extrude(height = 1.2, convexity = 8)
                            for (sx = [-guard_w * 0.34, guard_w * 0.34])
                                for (sy = [-16, -5, 6])
                                    translate([sx, sy])
                                        polygon([
                                            [-4.0, -3.0],
                                            [ 1.5, -3.0],
                                            [ 4.0,  3.0],
                                            [-1.5,  3.0]
                                        ]);

                // Color 5: Opal Diffuser White "ARMED" WLED Warning Status Bar on Front Switch Deck
                st_color(ER_DIFFUSER_WHITE)
                    translate([0, -guard_l * 0.36, base_h - 0.2])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_pill_2d(26.0, 4.2);
            }

            // Center 14.05 x 14.05 mm Cherry MX Switch Socket with 1.5 mm Top Latch Plate & Under-Plate Cavity!
            er_cherry_mx_socket(z_start = 3.6, plate_z = base_h);

            // Rear KW12-3 Microswitch / Reed-Switch Cover-Open Sensor Pocket + USB Wire Exit Arch on Z = 0
            translate([0, guard_l * 0.25, -0.1])
                rotate([90, 0, 0])
                    linear_extrude(height = guard_l * 0.6, center = true, convexity = 4)
                        polygon([
                            [-4.5, 0],
                            [-4.5, 4.0],
                            [ 0.0, 8.5],
                            [ 4.5, 4.0],
                            [ 4.5, 0]
                        ]);

            // 2 Underside 8x3 mm Magnet Pockets
            for (sx = [-guard_w * 0.28, guard_w * 0.28])
                translate([sx, -6.0, 0])
                    st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: COMMAND RED 45-DEG VAULTED SAFETY FLIP-COVER HOOD (ON Z = 0)
        // (Printed top-up on Z = 0 with a 14.8 mm tall underside 45-deg vaulted
        // switch/keycap cavity and rear Z = 0 coaxial trunnion pins! Snip the
        // sprue and snap the rear trunnions straight down into Part A's C-clips!)
        // ====================================================================
        translate([0, cover_y, 0]) {
            difference() {
                union() {
                    // Color 3: Command Red Vaulted Safety Hood Shell & Rear Trunnion Hinge Arms
                    st_color(ST_CMD_RED) {
                        hull() {
                            linear_extrude(height = 10.5)
                                st_chamfer_rect_2d(guard_w - 10, 46.0, 5);
                            up(17.2)
                                linear_extrude(height = 0.4)
                                    st_chamfer_rect_2d(guard_w - 18, 40.0, 4);
                        }
                        // Front finger-lift visor lip above the front arch (z = 14.8..17.6 mm)
                        translate([0, 20.5, 14.8])
                            linear_extrude(height = 2.6, convexity = 4)
                                st_rounded_rect_2d(22.0, 7.0, 2.0);
                        // Rear Hinge Arms (at x = ±9.0 mm) & Coaxial Trunnion Pins (x = ±10.8..17.2 mm, resting flat on Z = 0!)
                        for (sx = [-1, 1]) {
                            translate([sx * 9.0, -23.0, 0])
                                linear_extrude(height = 4.2, convexity = 4)
                                    st_rounded_rect_2d(3.8, 9.0, 1.2);
                        }
                        translate([0, -25.8, 2.1])
                            rotate([0, 90, 0])
                                rotate([0, 0, 22.5])
                                    cylinder(h = 34.8, d = 4.2, center = true, $fn = 8);
                    }

                    // Color 2: LCARS Gold Starfleet Delta Emergency Seal on Top of Flip Cover Hood
                    st_color(ST_LCARS_GOLD)
                        translate([0, -1.0, 17.4])
                            linear_extrude(height = 1.4, convexity = 8)
                                st_delta_2d(w = 16, h = 22);
                }

                // Underside 45-Deg Self-Supporting Switch & Keycap Clearance Dome (open at Z=0 & front +Y!)
                translate([0, 4.0, -0.1])
                    rotate([90, 0, 0])
                        linear_extrude(height = 44.0, center = true, convexity = 6)
                            polygon([
                                [-15.5,  0.0],
                                [-15.5,  7.5],
                                [ -8.0, 15.0],
                                [  8.0, 15.0],
                                [ 15.5,  7.5],
                                [ 15.5,  0.0]
                            ]);
                // Central gap between left and right trunnion pins
                translate([0, -26.0, -0.5])
                    cube([13.0, 8.0, 10.0], center = true);
            }
        }

        // ====================================================================
        // PART C: PRINTABLE "EJECT / DEPLOY" CHERRY MX KEYCAP (ON Z = 0)
        // ====================================================================
        translate([cap_x, 0, 0]) {
            st_color(ST_CMD_RED)
                er_cherry_mx_keycap(w = 17.4, d = 17.4, h = 7.6);
            st_color(ST_LCARS_GOLD)
                up(7.4)
                    linear_extrude(height = 0.8, convexity = 6)
                        st_delta_2d(w = 8.5, h = 11.5);
        }

        // First-Layer Breakaway Print Sprues uniting Base, Flip Cover & Keycap on Z = 0
        st_color(ST_HULL_DARK) {
            for (sx = [-17.5, 17.5])
                st_breakaway_sprue(
                    [sx, guard_l * 0.5 - 1.5],
                    [sx, cover_y - 21.0],
                    w = 2.4,
                    h = 0.6
                );
            st_breakaway_sprue(
                [guard_w * 0.5 - 1.5, 0],
                [cap_x - 8.0, 0],
                w = 2.4,
                h = 0.6
            );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([guard_w / 58.0, guard_l / 66.0, base_h / 18.0]), max([guard_w / 58.0, guard_l / 66.0, base_h / 18.0])], w = 82.7,
            d = 126.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -21.5, 42.0, 19.0], [-18.0, 12.5, 18.0, 25.0], [18.0, 12.5, 18.0, 25.0], [0.0, -18.5, 54.0, 13.0], [-13.5, 20.5, 15.0, 21.0], [13.5, 20.5, 15.0, 21.0], [-24.5, 0.0, 5.0, 50.0], [24.5, 0.0, 5.0, 50.0], [0.0, -20.5, 24.0, 21.0], [0.0, -20.0, 48.0, 16.0], [-21.5, 13.5, 5.0, 29.0], [21.5, 13.5, 5.0, 29.0], [-11.0, 15.0, 4.0, 32.0], [11.0, 15.0, 4.0, 32.0], [-22.5, -18.5, 7.0, 15.0], [22.5, -18.5, 7.0, 15.0], [0.0, -21.5, 42.0, 19.0, 14.0], [-18.0, 12.5, 18.0, 25.0, 14.0], [18.0, 12.5, 18.0, 25.0, 14.0], [0.0, -18.5, 54.0, 13.0, 14.0], [-14.0, 20.5, 14.0, 21.0, 14.0], [14.0, 20.5, 14.0, 21.0, 14.0], [-24.5, 0.0, 5.0, 50.0, 14.0], [24.5, 0.0, 5.0, 50.0, 14.0], [0.0, -20.5, 24.0, 21.0, 14.0], [0.0, -20.0, 48.0, 16.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er24_warp_core_ejection_prod_deploy_flip_cover();

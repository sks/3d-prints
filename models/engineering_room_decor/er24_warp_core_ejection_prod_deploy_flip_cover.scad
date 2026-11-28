// ============================================================================
// ER24: "WARP CORE EJECTION / PROD DEPLOY" Safety Flip-Cover Switch Guard
// ============================================================================
// Purpose: Chief Engineer's emergency "PROD DEPLOY / WARP CORE EJECT" switch
//   guard featuring a single-key Cherry MX switch housing, warningchevron
//   collar, and a print-in-place living-hinge safety flip cover with snap
//   detents so you never accidentally deploy to production on a Friday.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Command Red (#ef4444),
//   LCARS Gold (#f59e0b), and Operations Amber (#f97316).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Switch Guard Dimensions] */
// Base width (mm)
guard_w = 58.0; // [46:2:75]
// Base length (mm)
guard_l = 66.0; // [52:2:85]
// Switch base height (mm)
base_h = 18.0;  // [14:1:24]

module er24_warp_core_ejection_prod_deploy_flip_cover() {
    cover_y = guard_l * 0.5 + 36.0;
    cap_x   = guard_w * 0.5 + 16.0;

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

                    // Dual Rear Hinge Knuckle Piers (x = ±16.5 mm, y = guard_l*0.5 - 6.0)
                    for (sx = [-1, 1])
                        translate([sx * 16.5, guard_l * 0.5 - 6.0, base_h - 2.4])
                            hull() {
                                cube([8.0, 10.0, 0.2], center = true);
                                up(7.0)
                                    cube([8.0, 8.0, 0.2], center = true);
                            }

                    // Coaxial Snap-Fit Hinge Trunnion Pins (d = 4.2 mm with 45-deg self-supporting base gusset!)
                    for (sx = [-1, 1])
                        translate([sx * 11.5, guard_l * 0.5 - 6.0, base_h + 1.5])
                            rotate([0, 90, 0])
                                cylinder(h = 4.0, d = 4.2, center = true, $fn = 24);
                    for (sx = [-1, 1])
                        translate([sx * 11.5, guard_l * 0.5 - 6.0, base_h - 1.2])
                            cube([4.0, 4.2, 2.8], center = true);
                }

                // Color 2: LCARS Gold Hazard Collar (flush switch plate at z = base_h - 1.8)
                st_color(ST_LCARS_GOLD)
                    up(base_h - 2.2)
                        linear_extrude(height = 2.2, convexity = 8)
                            difference() {
                                st_chamfer_rect_2d(guard_w - 4, guard_l - 4, 5);
                                square([14.05, 14.05], center = true);
                                translate([0, guard_l * 0.5 - 6.0])
                                    square([30.0, 12.0], center = true);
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
            }

            // Center 14.05 x 14.05 mm Cherry MX Switch Socket with 1.5 mm Top Latch Plate & Under-Plate Cavity!
            er_cherry_mx_socket(z_start = 3.6, plate_z = base_h);

            // Rear USB / Switch Wire Exit Arch on Z = 0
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
        // PART B: COMMAND RED SNAP-HINGE SAFETY FLIP-COVER HOOD (ON Z = 0)
        // (After snipping the breakaway sprue, the rear C-clip knuckles snap
        // onto Part A's top hinge trunnions and pivot 0 <-> 135 deg!)
        // ====================================================================
        translate([0, cover_y, 0]) {
            // Color 3: Command Red Safety Flip-Cover Shell, Side Guard Walls & C-Clip Hinge Arms
            st_color(ST_CMD_RED) {
                linear_extrude(height = 3.4, convexity = 6)
                    st_chamfer_rect_2d(guard_w - 8, 52.0, 5);

                // Side protective shrouds with front lift tab
                for (sx = [-1, 1])
                    translate([sx * (guard_w - 14) * 0.5, 0, 3.0])
                        hull() {
                            cube([4.6, 46.0, 0.2], center = true);
                            up(10.5)
                                cube([3.4, 38.0, 0.2], center = true);
                        }

                // Rear C-Clip Snap-Hinge Knuckle Arms (at y = -22.0 mm, engaging Part A's d=4.2 mm trunnions!)
                for (sx = [-1, 1])
                    translate([sx * 10.8, -22.0, 3.0])
                        rotate([90, 0, 90])
                            linear_extrude(height = 3.8, center = true, convexity = 8)
                                difference() {
                                    hull() {
                                        translate([0, 0]) square([10.0, 0.4], center = true);
                                        translate([0, 8.0]) circle(d = 8.4, $fn = 24);
                                    }
                                    // 4.55 mm hinge pin socket bore
                                    translate([0, 8.0])
                                        circle(d = 4.55, $fn = 24);
                                    // 3.3 mm elastic C-clip snap-in entry throat at +Z
                                    translate([0, 11.2])
                                        square([3.3, 4.5], center = true);
                                }
            }

            // Color 2: LCARS Gold Starfleet Delta Emergency Seal on Flip Cover
            st_color(ST_LCARS_GOLD)
                translate([0, 2.0, 3.0])
                    linear_extrude(height = 1.8, convexity = 8)
                        st_delta_2d(w = 18, h = 25);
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
            for (sx = [-12.0, 12.0])
                st_breakaway_sprue(
                    [sx, guard_l * 0.5 - 1.5],
                    [sx, cover_y - 25.0],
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
}

er24_warp_core_ejection_prod_deploy_flip_cover();

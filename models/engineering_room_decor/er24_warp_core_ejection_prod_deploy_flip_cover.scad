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
    cover_y = guard_l * 0.5 + 34.0;

    union() {
        // ====================================================================
        // PART A: CHERRY MX DEPLOY BUTTON BASE HOUSING
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Armored Switch Pedestal
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h - 2.4, convexity = 6)
                        st_chamfer_rect_2d(guard_w, guard_l, 7);

                // Color 2: LCARS Gold Hazard Collar & Hinge Ear Blocks
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, base_h - 2.8])
                        linear_extrude(height = 2.8, convexity = 8)
                            difference() {
                                st_chamfer_rect_2d(guard_w - 4, guard_l - 4, 5);
                                square([26.0, 26.0], center = true);
                            }

                // Color 4: Operations Amber Diagonal Warning Stripes
                st_color(ST_LCARS_AMBER)
                    translate([0, 0, base_h - 0.4])
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-guard_w * 0.34, guard_w * 0.34])
                                for (sy = [-16, 0, 16])
                                    translate([sx, sy])
                                        st_rounded_rect_2d(8.0, 6.0, 1.5);
            }

            // Center 14.1 x 14.1 mm Cherry MX Switch Socket
            er_cherry_mx_socket(z_start = 3.6, depth = base_h + 2.0);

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
                translate([sx, 0, 0])
                    st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: COMMAND RED SAFETY FLIP-COVER HOOD (ON Z = 0)
        // ====================================================================
        translate([0, cover_y, 0]) {
            // Color 3: Command Red Safety Flip-Cover Shell & Side Detent Walls
            st_color(ST_CMD_RED) {
                linear_extrude(height = 3.6, convexity = 6)
                    st_chamfer_rect_2d(guard_w - 8, 54.0, 5);

                for (sx = [-(guard_w - 14) * 0.5, (guard_w - 14) * 0.5])
                    translate([sx, 0, 3.2])
                        hull() {
                            cube([5.0, 48.0, 0.2], center = true);
                            translate([0, 0, 11.0])
                                cube([3.6, 38.0, 0.2], center = true);
                        }
            }

            // Color 2: LCARS Gold Starfleet Delta Emergency Seal on Flip Cover
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 3.2])
                    linear_extrude(height = 1.8, convexity = 8)
                        st_delta_2d(w = 18, h = 25);
        }

        // Dual Flexible TPU/PLA Living-Hinge Straps on Z = 0 uniting Base & Cover
        st_color(ST_CMD_RED)
            for (sx = [-14.0, 14.0])
                st_breakaway_sprue(
                    [sx, guard_l * 0.5 - 2.0],
                    [sx, cover_y - 25.0],
                    w = 5.0,
                    h = 0.8
                );
    }
}

er24_warp_core_ejection_prod_deploy_flip_cover();

// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Primary Dimensions] */
// Overall body width in mm
body_width = 96.0; // [64.0:2.0:160.0]
// Overall body depth in mm
body_depth = 64.0; // [44.0:2.0:120.0]
// Outer wall height in mm
body_height = 22.0; // [12.0:1.0:60.0]
// Structural perimeter wall thickness in mm (4 Arachne perimeter loops)
wall_t = 1.85; // [1.60:0.05:3.20]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
deck_floor_h = 3.80; // Slim global tray floor above 2.5 mm vaulted core (1.3 mm solid top skin)
mag_boss_h   = vit_min_septum_z("mag_8x3"); // 5.80 mm localized septum boss strictly over 8x3 mm magnets
corner_r     = 8.0;

module __MODULE_NAME__() {
    fdm_assert_wall(wall_t, name = "wall_t");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    fdm_color(__PRIMARY_COLOR__) {
                        linear_extrude(height = deck_floor_h, convexity = 6)
                            dom_rounded_rect_2d(body_width, body_depth, corner_r);
                        // Localized 5.8 mm septum bosses strictly over underside 8x3 mm magnets
                        for (sx = [-1, 1])
                            translate([sx * (body_width * 0.28), 0, 0])
                                cylinder(h = mag_boss_h, d = 15.6, $fn = 40);
                        up(deck_floor_h - 0.2)
                            linear_extrude(height = body_height - deck_floor_h + 0.2, convexity = 6)
                                difference() {
                                    dom_rounded_rect_2d(body_width, body_depth, corner_r);
                                    dom_rounded_rect_2d(
                                        dom_content_span(body_width, wall_t),
                                        dom_content_span(body_depth, wall_t),
                                        max(2.0, corner_r - wall_t)
                                    );
                                }
                    }
                    fdm_color(__ACCENT_COLOR__)
                        up(body_height - 0.2)
                            linear_extrude(height = 1.0, convexity = 6)
                                difference() {
                                    dom_rounded_rect_2d(body_width - 0.6, body_depth - 0.6, corner_r - 0.3);
                                    dom_rounded_rect_2d(
                                        dom_content_span(body_width, wall_t) + 0.4,
                                        dom_content_span(body_depth, wall_t) + 0.4,
                                        max(2.0, corner_r - wall_t)
                                    );
                                }
                }

                for (sx = [-1, 1])
                    translate([sx * (body_width * 0.28), 0, 0])
                        mnt_mag_pocket_bottom(
                            d = vit_val("mag_8x3", "recommended"),
                            h = vit_val("mag_8x3", "pocket_h"),
                            floor_z = mag_boss_h
                        );
            }
        }
        fdm_structural_core_cutter(
            w = body_width,
            d = body_depth,
            h = 2.5,
            mode = core_pattern,
            cell_size = 5.2,
            rib_t = 1.35,
            rim_w = 2.8,
            corner_r = corner_r,
            keepouts = [
                [-body_width * 0.28, 0.0, 8.2],
                [ body_width * 0.28, 0.0, 8.2]
            ],
            target_color = __PRIMARY_COLOR__
        );
    } // [STRUCTURAL_WRAP_END]
}

__MODULE_NAME__();

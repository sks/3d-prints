// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Wall Plaque Parameters] */
// Plaque width in mm
plaque_w = 120.0; // [84.0:2.0:200.0]
// Plaque height in mm
plaque_d = 76.0; // [56.0:2.0:150.0]
// Slim structural plaque thickness in mm
plaque_h = 6.2; // [5.8:0.2:12.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
kh_x = plaque_w * 0.30;
kh_y = plaque_d * 0.20;

module __MODULE_NAME__() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    fdm_color(__PRIMARY_COLOR__)
                        linear_extrude(height = plaque_h, convexity = 6)
                            dom_chamfer_rect_2d(plaque_w, plaque_d, 8.0);
                    fdm_color(__ACCENT_COLOR__)
                        up(plaque_h - 0.2)
                            linear_extrude(height = 1.2, convexity = 6)
                                difference() {
                                    dom_chamfer_rect_2d(plaque_w - 8.0, plaque_d - 8.0, 6.0);
                                    dom_chamfer_rect_2d(plaque_w - 16.0, plaque_d - 16.0, 4.0);
                                }
                }
                for (sx = [-1, 1])
                    translate([sx * kh_x, kh_y, 0.0])
                        mnt_keyhole_thru(plate_h = plaque_h);
                for (sx = [-1, 1])
                    translate([sx * kh_x, -plaque_d * 0.16, 0.0])
                        mnt_command_strip_recess(w = 17.0, l = 42.0, depth = 1.0);
            }
        }
        fdm_structural_core_cutter(
            w = plaque_w,
            d = plaque_d,
            h = 3.6,
            mode = core_pattern,
            keepout_boxes = [
                [-kh_x, kh_y + 4.0, 14.0, 20.0],
                [ kh_x, kh_y + 4.0, 14.0, 20.0],
                [-kh_x, -plaque_d * 0.16, 21.0, 46.0],
                [ kh_x, -plaque_d * 0.16, 21.0, 46.0]
            ],
            target_color = __PRIMARY_COLOR__
        );
    } // [STRUCTURAL_WRAP_END]
}

__MODULE_NAME__();

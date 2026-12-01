// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Captive Slider Parameters] */
// Sign / slider frame width in mm
frame_w = 96.0; // [72.0:2.0:160.0]
// Sign / slider frame depth in mm
frame_d = 46.0; // [38.0:2.0:72.0]
// Slim frame deck thickness in mm
frame_h = 4.6; // [4.4:0.2:8.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
shutter_y = dom_adjacent_center(frame_d, 12.0, DOM_MARGIN_PART_GAP);

module __MODULE_NAME__() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                fdm_color(__PRIMARY_COLOR__)
                    linear_extrude(height = frame_h, convexity = 6)
                        dom_rounded_rect_2d(frame_w, frame_d, 6.0);
                for (sx = [-1, 1])
                    translate([sx * (frame_w * 0.34), 0, 0])
                        mnt_command_strip_recess(w = 16.0, l = 34.0, depth = 1.0);
            }
            mech_captive_slider_pair(
                track_pos = [0.0, 0.0],
                shutter_pos = [0.0, shutter_y],
                sprue_p1 = [0.0, dom_sprue_anchor(frame_d * 0.5)],
                base_z = frame_h,
                rail_len = dom_content_span(frame_w, 8.0),
                rail_y = 14.5,
                shutter_w = dom_content_span(frame_w, 11.0) * 0.52,
                body_color = __PRIMARY_COLOR__,
                accent_color = __ACCENT_COLOR__
            );
        }
        fdm_structural_core_cutter(
            w = frame_w,
            d = frame_d,
            h = 2.8,
            mode = core_pattern,
            keepout_boxes = [
                [-frame_w * 0.34, 0.0, 20.0, 38.0],
                [ frame_w * 0.34, 0.0, 20.0, 38.0]
            ],
            target_color = __PRIMARY_COLOR__
        );
    } // [STRUCTURAL_WRAP_END]
}

__MODULE_NAME__();

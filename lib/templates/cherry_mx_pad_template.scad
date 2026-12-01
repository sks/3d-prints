// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Macro Pad Parameters] */
// Macro console outer width in mm
pad_w = 78.0; // [62.0:2.0:130.0]
// Macro console outer depth in mm
pad_d = 58.0; // [46.0:2.0:110.0]
// Standard Cherry MX 1u switch center-to-center pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
base_h   = 4.6;
plate_z  = 15.2;
cap_x    = dom_adjacent_center(pad_w, 8.7, 6.3);

module __MODULE_NAME__() {
    vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    fdm_color(__PRIMARY_COLOR__) {
                        linear_extrude(height = base_h, convexity = 6)
                            dom_rounded_rect_2d(pad_w, pad_d, 7.0);
                        io_cherry_mx_cluster_mount(
                            rows = 1,
                            cols = 2,
                            pitch = key_pitch,
                            z_base = base_h,
                            z_top = plate_z
                        );
                    }
                    fdm_color(__ACCENT_COLOR__)
                        up(base_h - 0.2)
                            linear_extrude(height = 1.0, convexity = 6)
                                difference() {
                                    dom_rounded_rect_2d(dom_content_span(pad_w, DOM_BORDER_WALL), dom_content_span(pad_d, DOM_BORDER_WALL), 5.5);
                                    dom_rounded_rect_2d(dom_content_span(pad_w, DOM_BORDER_WALL, 3.0), dom_content_span(pad_d, DOM_BORDER_WALL, 3.0), 4.0);
                                }
                }
                io_cherry_mx_cluster_mask(
                    rows = 1,
                    cols = 2,
                    pitch = key_pitch,
                    z_start = base_h + 0.1,
                    z_top = plate_z,
                    wire_tunnels = true
                );
                translate([0.0, pad_d * 0.5, 9.5])
                    io_usbc_port_mask(port_w = 14.0, port_h = 5.5, depth = 12.0);
            }
            io_cherry_mx_keycap_bank_z0(
                count = 2,
                cap_x = cap_x,
                start_y = 10.5,
                pitch_y = 21.0,
                sprue_from_x = dom_sprue_anchor(pad_w * 0.5),
                cap_colors = [__ACCENT_COLOR__],
                sprue_color = __PRIMARY_COLOR__
            );
        }
        fdm_structural_core_cutter(
            w = pad_w,
            d = pad_d,
            h = 2.8,
            mode = core_pattern,
            corner_r = 7.0,
            target_color = __PRIMARY_COLOR__
        );
    } // [STRUCTURAL_WRAP_END]
}

__MODULE_NAME__();

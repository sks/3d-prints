// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [App-Shell Dimensions] */
// Enclosure width in mm
shell_w = 104.0; // [68.0:2.0:180.0]
// Enclosure depth in mm
shell_d = 68.0; // [48.0:2.0:130.0]
// Enclosure height in mm
shell_h = 22.0; // [14.0:1.0:56.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
module __MODULE_NAME__() {
    with_theme("__THEME__") {
        dom_enclosure_tray_shell(
            w = shell_w,
            d = shell_d,
            h = shell_h,
            core_mode = core_pattern,
            magnets = 2,
            keyholes = true
        ) {
            // Slot 0: Positive interior divider rib using $shell_* container-query context
            dom_theme_color("surface")
                up($shell_deck_z - 0.2)
                    linear_extrude(height = ($shell_h - $shell_deck_z) * 0.65, convexity = 4)
                        dom_rounded_rect_2d($shell_wall_t, $shell_inner_d + 0.8, 0.8);

            // Slot 1: Negative rear USB-C cable pass-through port
            translate([0.0, shell_d * 0.5, $shell_deck_z + 4.5])
                io_usbc_port_mask(port_w = 14.0, port_h = 5.5, depth = 12.0);
        }
    }
}

__MODULE_NAME__();

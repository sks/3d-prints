// ============================================================================
// Domain App Shells, Slot Containers & Grid/Sprue Layouts
// (lib/domains/layouts_shells.scad)
// ============================================================================
// Codifies Web-Framework Layout & App-Shell patterns for 3D-printable CAD:
//   - `dom_grid_layout()`          : CSS-Grid 2D/3D distributor exposing
//                                    `$grid_col`, `$grid_row`, `$grid_idx`,
//                                    `$grid_x`, `$grid_y` to child modules.
//   - `dom_print_plate_sprue_row()`: Flexbox-style Z=0 side-by-side accessory
//                                    row that auto-wires `mech_breakaway_sprue()`.
//   - `dom_enclosure_tray_shell()` : Next.js/Vue-style App Shell with indexed
//                                    `children(0)` (positive deck slot) &
//                                    `children(1)` (negative cutter slot),
//                                    container-query `$shell_*` bounds, and
//                                    co-located magnet/keyhole keepouts in
//                                    `fdm_structural_core_cutter()`.
// ============================================================================

include <mounting_ergonomics.scad>

// Container-query context defaults exposed inside App-Shell slots
$shell_w       = is_undef($shell_w) ? 96.0 : $shell_w;
$shell_d       = is_undef($shell_d) ? 64.0 : $shell_d;
$shell_h       = is_undef($shell_h) ? 22.0 : $shell_h;
$shell_wall_t  = is_undef($shell_wall_t) ? 2.0 : $shell_wall_t;
$shell_deck_z  = is_undef($shell_deck_z) ? 5.8 : $shell_deck_z;
$shell_inner_w = is_undef($shell_inner_w) ? 92.0 : $shell_inner_w;
$shell_inner_d = is_undef($shell_inner_d) ? 60.0 : $shell_inner_d;

$grid_col = is_undef($grid_col) ? 0 : $grid_col;
$grid_row = is_undef($grid_row) ? 0 : $grid_row;
$grid_idx = is_undef($grid_idx) ? 0 : $grid_idx;
$grid_x   = is_undef($grid_x) ? 0.0 : $grid_x;
$grid_y   = is_undef($grid_y) ? 0.0 : $grid_y;

//! @component dom_grid_layout
//! @domain Design Tokens & Layouts
//! @summary CSS-Grid-style centered `cols x rows` distributor that positions children and exposes `$grid_col`, `$grid_row`, `$grid_idx`, `$grid_x`, and `$grid_y`.
//! @snippet_z0 dom_grid_layout(cols = 3, rows = 2, pitch_x = 19.05, pitch_y = 19.05) io_cherry_mx_socket(z_start = 6.2, plate_z = 16.6);
//! @snippet_bosl2 dom_grid_layout(cols = 4, rows = 1, pitch_x = 14.0) fdm_poly_cylinder(h = 12, d = 5.15);
module dom_grid_layout(cols = 2, rows = 1, pitch_x = 19.05, pitch_y = 19.05, origin_z = 0.0) {
    assert(cols >= 1 && rows >= 1, "dom_grid_layout requires cols >= 1 and rows >= 1");
    for (r = [0 : rows - 1])
        for (c = [0 : cols - 1]) {
            $grid_col = c;
            $grid_row = r;
            $grid_idx = r * cols + c;
            $grid_x   = (c - (cols - 1) * 0.5) * pitch_x;
            $grid_y   = (r - (rows - 1) * 0.5) * pitch_y;
            translate([$grid_x, $grid_y, origin_z])
                children();
        }
}

//! @component dom_print_plate_sprue_row
//! @domain Design Tokens & Layouts
//! @summary Flexbox-like Z=0 print-plate layout placing each child part along Y at `part_x` and auto-connecting it to `anchor_x` via a necked breakaway sprue.
//! @snippet_z0 dom_print_plate_sprue_row(anchor_x = 46, part_x = 64, part_span_x = 17.4, pitch_y = 22) { io_cherry_mx_keycap(); io_cherry_mx_keycap(); }
//! @snippet_bosl2 dom_print_plate_sprue_row(anchor_x = 46, part_x = 64, part_span_x = 24.0) { mech_rotary_click_dial_rotor(wheel_r = 12); }
module dom_print_plate_sprue_row(
    anchor_x = 44.0,
    part_x = 62.0,
    start_y = 0.0,
    pitch_y = 22.0,
    part_span_x = 17.4,
    sprue_w = 2.2,
    sprue_h = 0.8,
    sprue_color = undef
) {
    s_sign = (part_x >= anchor_x) ? -1.0 : 1.0;
    for (i = [0 : $children - 1]) {
        cy = start_y - i * pitch_y;
        translate([part_x, cy, 0.0])
            children(i);
        dom_theme_color("surface_alt", override = sprue_color)
            mech_breakaway_sprue(
                p1 = [anchor_x, cy],
                p2 = [part_x + s_sign * (part_span_x * 0.5 - 0.8), cy],
                w = sprue_w,
                h = sprue_h
            );
    }
}

//! @component dom_enclosure_tray_shell
//! @domain Design Tokens & Layouts
//! @summary Web-style CAD App Shell owning Z=0 walls, septum-safe floor, top accent inlay, underside magnets/keyholes/Command-strips, automatic core keepouts, and indexed slots (`children(0)` = positive deck features, `children(1)` = negative cutters).
//! @snippet_z0 with_theme("vice") dom_enclosure_tray_shell(w=96, d=64, h=20, magnets=2, core_mode="honeycomb") { /* slot 0: deck bosses */ } { /* slot 1: cutouts */ }
//! @snippet_bosl2 with_theme("startrek") dom_enclosure_tray_shell(w=110, d=72, h=18, magnets=2, keyholes=true, core_mode="isogrid");
module dom_enclosure_tray_shell(
    w = 96.0,
    d = 64.0,
    h = 22.0,
    wall_t = undef,
    corner_r = undef,
    core_mode = "honeycomb",
    core_h = 2.5,
    magnets = 2,
    command_strips = false,
    keyholes = false,
    accent_rim = true,
    surface_color = undef,
    accent_color = undef,
    extra_keepouts = [],
    extra_keepout_boxes = []
) {
    assert(magnets == 0 || magnets == 2 || magnets == 4, "magnets must be 0, 2, or 4");
    wt         = is_undef(wall_t) ? fdm_shape_wall_t("rect", max(w, d), "structural") : wall_t;
    cr         = is_undef(corner_r) ? dom_token("corner_r", 6.0) : corner_r;
    inlay_h    = dom_token("inlay_h", 1.0);
    deck_z     = max(3.8, core_h + 1.2);
    mag_boss_h = max(5.8, vit_min_septum_z("mag_8x3"));
    kh_boss_h  = 5.8;
    surf_c     = is_undef(surface_color) ? dom_token("surface") : surface_color;

    fdm_assert_wall(wt, name = "wall_t");
    assert(h >= mag_boss_h + 2.0, str("Shell height h (", h, " mm) must exceed boss height (", mag_boss_h, " mm) + 2.0 mm"));

    // Co-located hardware placement + automatic structural core keepout registration
    mag_pts = (magnets == 2) ? [[-w * 0.28, 0.0], [w * 0.28, 0.0]] :
              (magnets == 4) ? [
                  [-w * 0.30, -d * 0.26], [w * 0.30, -d * 0.26],
                  [-w * 0.30,  d * 0.26], [w * 0.30,  d * 0.26]
              ] : [];
    kh_pts  = keyholes ? [[-w * 0.30, d * 0.20], [w * 0.30, d * 0.20]] : [];
    cmd_pts = command_strips ? [[-w * 0.30, -d * 0.16], [w * 0.30, -d * 0.16]] : [];

    auto_keepouts = concat(
        [for (p = mag_pts) [p[0], p[1], 8.2]],
        extra_keepouts
    );
    auto_keepout_boxes = concat(
        [for (p = kh_pts)  [p[0], p[1] + 4.0, 16.0, 22.0]],
        [for (p = cmd_pts) [p[0], p[1], 21.0, 40.0]],
        extra_keepout_boxes
    );

    // Expose CSS Container-Query style dimensions to slotted children
    $shell_w       = w;
    $shell_d       = d;
    $shell_h       = h;
    $shell_wall_t  = wt;
    $shell_deck_z  = deck_z;
    $shell_inner_w = w - 2.0 * wt;
    $shell_inner_d = d - 2.0 * wt;

    difference() {
        union() {
            difference() {
                union() {
                    dom_theme_color("surface", override = surface_color) {
                        linear_extrude(height = deck_z, convexity = 6)
                            dom_rounded_rect_2d(w, d, cr);
                        // Localized 5.8 mm septum bosses strictly over underside 8x3 mm magnets & keyholes
                        for (p = mag_pts)
                            translate([p[0], p[1], 0.0])
                                cylinder(h = mag_boss_h, d = 15.6, $fn = 40);
                        for (p = kh_pts)
                            translate([p[0], p[1] + 4.0, 0.0])
                                linear_extrude(height = kh_boss_h, convexity = 4)
                                    dom_rounded_rect_2d(15.0, 21.0, 4.0);
                        up(deck_z - 0.2)
                            linear_extrude(height = h - deck_z + 0.2, convexity = 6)
                                difference() {
                                    dom_rounded_rect_2d(w, d, cr);
                                    dom_rounded_rect_2d($shell_inner_w, $shell_inner_d, max(1.6, cr - wt));
                                }
                    }
                    if (accent_rim) {
                        dom_theme_color("accent_primary", override = accent_color)
                            up(h - 0.2)
                                linear_extrude(height = inlay_h, convexity = 6)
                                    difference() {
                                        dom_rounded_rect_2d(w - 0.6, d - 0.6, max(1.2, cr - 0.3));
                                        dom_rounded_rect_2d($shell_inner_w + 0.4, $shell_inner_d + 0.4, max(1.4, cr - wt));
                                    }
                    }
                    // Slot 0: Positive interior bosses, dividers, standoffs, or mounts
                    if ($children >= 1)
                        children(0);
                }

                for (p = mag_pts)
                    translate([p[0], p[1], 0.0])
                        mnt_mag_pocket_bottom(
                            d = vit_val("mag_8x3", "recommended"),
                            h = vit_val("mag_8x3", "pocket_h"),
                            floor_z = mag_boss_h
                        );

                for (p = kh_pts)
                    translate([p[0], p[1], 0.0])
                        mnt_keyhole_thru(plate_h = kh_boss_h);

                for (p = cmd_pts)
                    translate([p[0], p[1], 0.0])
                        mnt_command_strip_recess(w = 16.0, l = min(36.0, d * 0.48), depth = 1.0);

                // Slot 1: Negative cavity/port/switch cutters
                if ($children >= 2)
                    children(1);
            }
        }

        fdm_structural_core_cutter(
            w = w,
            d = d,
            h = min(core_h, deck_z - 1.2),
            mode = core_mode,
            cell_size = 5.2,
            rib_t = 1.35,
            rim_w = max(2.4, wt + 0.6),
            corner_r = cr,
            keepouts = auto_keepouts,
            keepout_boxes = auto_keepout_boxes,
            target_color = surf_c
        );
    }
}

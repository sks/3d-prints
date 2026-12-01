// ============================================================================
// CSS Box-Model Parametric Fit Test Model
// ============================================================================
// Test fixture for CSS box-model padding/margin derivation functions.
// ============================================================================
include <engineering_decor_lib.scad>
chassis_w = 120.0; // [96:2:160]
chassis_d = 72.0; // [56:2:98]
/* [Hidden] */
base_h = 4.0;
rail_w = 3.4;
rail_h = 2.8;
shutter_bot_d = 8.8;
shutter_top_d = dom_dovetail_shutter_top_d(shutter_bot_d);
rail_y = dom_edge_inset(chassis_d, 16.0, 4.0);
rail_y_off = dom_dovetail_rail_y_off(shutter_bot_d, rail_w);
shutter_pos_y = dom_adjacent_center(chassis_d, shutter_bot_d * 0.5, 12.6);
module css_box_model_fit() {
    for (sy = [-1, 1]) translate([0, rail_y + sy * rail_y_off, base_h - 0.2]) hull() {
        linear_extrude(height = 0.4) dom_pill_2d(48.0, rail_w);
        translate([0, -sy * dom_dovetail_rail_top_shift(), rail_h]) linear_extrude(height = 0.3) dom_pill_2d(48.0, dom_dovetail_rail_top_w(rail_w));
    }
    difference() {
        hull() {
            linear_extrude(height = 0.4) dom_rounded_rect_2d(20.0, shutter_bot_d, 2.5);
            up(2.2) linear_extrude(height = 0.4) dom_rounded_rect_2d(20.0, shutter_top_d, 2.5);
        }
        for (sy = [-1, 1]) translate([0, sy * dom_dovetail_relief_y(shutter_bot_d), -0.5]) linear_extrude(height = 4.0) dom_pill_2d(12.0, 1.25);
    }
    mech_breakaway_sprue([0, dom_sprue_anchor(chassis_d * 0.5)], [0, dom_sprue_target(shutter_pos_y, shutter_bot_d * 0.5)], 2.2, 1.0);
}
css_box_model_fit();

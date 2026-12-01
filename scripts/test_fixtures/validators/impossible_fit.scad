// ============================================================================
// Impossible Physical Fit Test Model
// ============================================================================
// Test fixture for physical assembly and mating-fit verification.
// ============================================================================
include <engineering_decor_lib.scad>
dock_d = 82.0; // [68:2:110]
shuriken_d = 60.0; // [48:2:82]
/* [Hidden] */
base_h = 6.2;
r_dock = dock_d * 0.5;
r_star = shuriken_d * 0.5;
rail_y = 20.0;
rail_h = 2.8;
module impossible_fit() {
    up(base_h - 0.2) linear_extrude(height = 11.6) difference() { st_oct_2d(78.0); circle(r = r_dock - 18.8); }
    st_rotary_axle_post(base_h, 4.8, 7.4, 6.2, flange_h = 0.2);
    st_rotary_ratchet_socket(r_pitch = 9.6, tooth_h = 0.9, h_ratchet = 2.9, axle_r = 4.8, axle_clear = 0.25, total_h = 7.8);
    for (sy = [-1, 1]) translate([19.0, rail_y + sy * 5.6, base_h - 0.2]) hull() {
        linear_extrude(height = 0.4) st_lcars_pill_2d(44.0, 3.6);
        translate([0, -sy * 0.75, rail_h]) linear_extrude(height = 0.3) st_lcars_pill_2d(44.0, 5.1);
    }
    hull() {
        linear_extrude(height = 0.4) st_rounded_rect_2d(18.0, 9.0, 2.5);
        up(2.2) linear_extrude(height = 0.4) st_rounded_rect_2d(18.0, 7.2, 2.5);
    }
}
impossible_fit();

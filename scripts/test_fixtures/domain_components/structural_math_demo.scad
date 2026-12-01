// Structural Mechanics Math 3D Test
// Validates corrugated wall stiffness, parabolic cantilever, Mattheck fillet, Ashby phi, and NASA SP-8007.
include <domains/std_domains.scad>
assert(fdm_corrugated_eq_wall_t(1.25, 1.4) > 2.45);
assert(fdm_cantilever_parabolic_h(0, 50, 10, 2.4) == 10.0);
assert(fdm_cantilever_parabolic_h(50, 50, 10, 2.4) == 2.4);
assert(fdm_cantilever_cubic_d(25, 50, 10, 2.0) > 7.8 && fdm_cantilever_cubic_d(25, 50, 10, 2.0) < 8.1);
assert(fdm_ashby_box_phi(20, 20, 1.85) > 2.5);
assert(fdm_nasa_cyl_knockdown(25, 1.6) > 0.7 && fdm_nasa_cyl_knockdown(25, 1.6) < 0.9);
assert(fdm_nasa_cyl_min_wall(25, 60) >= FDM_MIN_WALL_CURVED);
assert(mech_rotary_swept_keepout_r(40.5, 1.2) == 41.7);
mech_assert_rotary_clearance([0, 0], 40.5, [0, -55.5], 4.75, 1.0, "alcove");
mech_assert_slider_clearance([-20.0, -18.0], 76.0, 48.0, 16.0, [40.0, 36.5], 22.0, 9.5, 16.7, 1.0, "alcove");
linear_extrude(height = 12.0, convexity = 8)
    union() {
        dom_corrugated_wall_2d(len = 60.0, t = 1.25, amp = 1.4, waves = 5);
        translate([-30.0, -3.0]) square([6.0, 18.0]);
        translate([-24.2, 5.0]) dom_constant_stress_cantilever_2d(len = 40.0, h_root = 8.0, h_tip_min = 3.0);
        translate([-24.2, 5.0]) mirror([0, 1, 0]) dom_mattheck_fillet_2d(size = 5.0, stages = 3);
    }

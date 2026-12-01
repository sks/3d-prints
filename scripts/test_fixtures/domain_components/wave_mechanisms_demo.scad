// Wave Mechanisms Domain 3D Test
// Validates linear sinusoidal wave-cam rack bar, rotary wave pinion knob, wave tunnel cutter, and circular harmonic wave track.
include <domains/std_domains.scad>
assert(abs(mech_wave_cam_z(0, 12.0, 16.0) - 12.0) < 0.01);
assert(mech_wave_cam_z(16.0, 12.0, 16.0) > 6.0 && mech_wave_cam_z(16.0, 12.0, 16.0) < 8.5);
assert(mech_wave_cam_z(8.0, 12.0, 16.0) < 2.0);
assert(abs(mech_circular_wave_z(270.0, 10.0, 3, 270.0) - 10.0) < 0.01);
assert(mech_circular_wave_z(210.0, 10.0, 3, 270.0) < 0.01);
assert(mech_circular_wave_z(150.0, 10.0, 3, 270.0) > 3.5 && mech_circular_wave_z(150.0, 10.0, 3, 270.0) < 4.2);
with_theme("vice") {
    union() {
        dom_theme_color("surface")
            linear_extrude(height = 4.0, convexity = 6)
                dom_rounded_rect_2d(84.0, 52.0, 6.0);
        mech_wave_cam_rails_mount(track_len = 74.0, track_y = -14.0, base_z = 4.0, bar_d = 10.4, pinion_window_w = 34.0, bay_count = 4, bay_pitch = 16.0);
        translate([0.0, 9.0, 0.0])
            mech_circular_wave_track_3d(r_in = 6.0, r_out = 12.0, base_z = 3.8, low_h = 0.8, lift_h = 5.0, lobes = 3, phase_deg = 270.0);
        translate([62.0, -8.0, 0])
            mech_rotary_wave_pinion_knob(wheel_r = 15.0, pinion_teeth = 16, r_pitch = 6.8, axle_r = 4.2);
        translate([0.0, 36.0, 0])
            mech_wave_cam_rack_bar(bar_len = 72.0, bar_d = 10.4, lift_h = 9.0, wavelength = 16.0, rack_teeth = 11);
        dom_theme_color("surface_alt") {
            mech_breakaway_sprue([40.5, -8.0], [62.0 - 14.0, -8.0], 2.2, 0.8);
            mech_breakaway_sprue([0.0, 24.5], [0.0, 36.0 - 4.2], 2.2, 0.8);
        }
    }
}

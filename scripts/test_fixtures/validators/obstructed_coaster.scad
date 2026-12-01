include <engineering_decor_lib.scad>
base_h = 5.8;
r_out = 49.0;
rotor_r = 40.5;
rotor_cx = 97.5;
cylinder(h = base_h, r = r_out, $fn = 48);
st_rotary_axle_post(base_h, 5.0, 5.2, 6.6, 0.2);
translate([0, -24.5, base_h - 0.2]) cube([16, 8, 9], center = true);
translate([rotor_cx, 0, 0]) {
    difference() {
        cylinder(h = 2.4, r = rotor_r, $fn = 48);
        translate([0, 0, -0.5]) cylinder(h = 4.0, r = 5.25, $fn = 24);
    }
}
st_breakaway_sprue([r_out - 1.5, 0], [rotor_cx - rotor_r + 1.5, 0], 2.4, 1.0);

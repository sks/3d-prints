// ============================================================================
// GT16: Karim's "Stick Bomb" 4-Cord Desktop Cable Anchor & 6-Bit Hex Pod
// ============================================================================
// GTA 6 Progress Database Collectible #16 (Stick Bombs on Karim's planning
// desk in Chapter 3: Credit Check). Heavy desktop power-cord anchor &
// precision screwdriver bit turret featuring 4 radial front-to-back compliant
// USB-C cord jaws, 6 magnetic 1/4-inch (6.60 mm AF) hex bit sockets, and a
// 16-tooth rotary detonator countdown timer bezel.
// Real-Life Hook: Clamp four unruly charging cables in compliant desktop jaws while keeping six magnetized 1/4" screwdriver bits and a clicky timer dial at your fingertips.
// Problem Solved: Charging cords for your phone, tablet, mouse, and headphones constantly fall behind the desk edge.
// How to Use at Home: Press up to 4 cables into the open-top compliant pinch jaws so they stay anchored on your desk, store 6 frequently used 1/4" hex bits in the magnetized end cap, and click the rotary detonation-timer bezel.
// What Fits: 4× USB-C / Lightning / HDMI cables, 6× 1/4" hex bits & 2× 8×3 mm magnets.
// Best Spot at Home: Desktop Rear Edge, Workbench & Nightstand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Stick Bomb Cable Pod Parameters] */
// Pod outer diameter in mm
pod_d = 88.0; // [72:2:118]
// Pod turret height in mm
pod_h = 22.0; // [16:2:34]
// Standard 1/4-inch hex screwdriver bit socket across-flats in mm (6.60 mm standard)
hex_bit_af = 6.60; // [6.45:0.05:6.80]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt16_stick_bomb_cable_hex_bit_pod() {


    base_h = 6.2;
    pod_r = pod_d * 0.5;
    dial_r = 18.0;
    rotor_cx = pod_r + dial_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Tactical Heist Bundle Pod, 4 Radial Compliant Cable Jaws, 6 Hex Bit Sockets & 16T Timer Hub
        difference() {
            union() {
                // 1. Matte Charcoal Bundled-Cylinder Heist Pod Chassis
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = pod_r, $fn = 64);
                    up(base_h - 0.2)
                        linear_extrude(height = pod_h - base_h + 0.2, convexity = 8)
                            union() {
                                circle(r = pod_r - 3.0, $fn = 64);
                                for (a = [0 : 45 : 315])
                                    rotate([0, 0, a])
                                        translate([pod_r - 5.0, 0])
                                            circle(d = 12.0, $fn = 28);
                            }
                }

                // 2. Command Red Detonator Straps & 6 Hex-Bit Collar Rings
                st_color(ST_CMD_RED)
                    up(pod_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                circle(r = pod_r - 4.5, $fn = 64);
                                circle(r = 18.5, $fn = 48);
                                for (a = [30 : 60 : 330])
                                    rotate([0, 0, a])
                                        translate([26.0, 0])
                                            st_hex_2d(hex_bit_af + 0.4);
                            }

                // 3. Leonida Gold 16-Tooth Detonator Timer Ratchet & Split-Fork Axle Post (flange_h = 0!)
                st_color(ST_LCARS_GOLD) {
                    up(pod_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, 16, 0.85);

                    st_rotary_axle_post(pod_h, 4.4, 7.0, 5.6, flange_h = 0.0);
                }
            }

            // 4 Radial Compliant USB-C Cord Jaws on Outer Perimeter (at 45, 135, 225, 315 deg, z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = pod_h + 4.0, convexity = 6)
                    for (a = [45, 135, 225, 315])
                        rotate([0, 0, a])
                            translate([0, pod_r - 10.0])
                            st_pass_through_cable_jaw_2d(24.0, cable_slot_d, 0.78);

            // 6x 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Sockets (at r = 26.0 mm, z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = pod_h + 6.0)
                    for (a = [30 : 60 : 330])
                        rotate([0, 0, a])
                            translate([26.0, 0])
                            st_hex_2d(hex_bit_af);

            // 3x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (a = [30, 150, 270])
                rotate([0, 0, a])
                    translate([26.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 16-Tooth Rotary Detonator Countdown Timer Ring (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        cylinder(h = 5.2, r = dial_r, $fn = 64);
                        up(5.0)
                            cylinder(h = 2.4, r1 = 11.0, r2 = 8.0, $fn = 48);
                    }

                    st_color(ST_CMD_RED)
                        translate([0, dial_r - 5.5, 5.0])
                            linear_extrude(height = 1.6)
                                st_delta_2d(8.0, 10.0, 0.5);
                }

                st_rotary_ratchet_socket(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 7.4
                );
            }

            st_color(ST_LCARS_AMBER)
                st_rotary_ratchet_nubs(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([pod_r - 1.5, 0], [rotor_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pod_d / 88.0, pod_h / 22.0, hex_bit_af / 6.60, cable_slot_d / 4.4]), max([pod_d / 88.0, pod_h / 22.0, hex_bit_af / 6.60, cable_slot_d / 4.4])], w = 133.0,
            d = 90.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -6.5, 74.0, 27.0], [0.0, 9.5, 32.0, 59.0], [0.0, 25.0, 58.0, 12.0], [-15.0, -14.0, 18.0, 42.0], [15.0, -14.0, 18.0, 42.0], [0.0, -36.0, 28.0, 8.0], [0.0, -2.0, 82.0, 18.0], [-32.0, 0.0, 6.0, 48.0], [32.0, 0.0, 6.0, 48.0], [0.0, 27.0, 48.0, 16.0], [-18.0, -11.5, 24.0, 37.0], [18.0, -11.5, 24.0, 37.0], [0.0, 10.5, 22.0, 61.0], [-34.0, 0.0, 10.0, 32.0], [34.0, 0.0, 10.0, 32.0], [0.0, 0.0, 84.0, 12.0], [0.0, 0.0, 76.0, 14.0, 18.0], [0.0, 0.0, 22.0, 40.0, 18.0], [-8.5, 0.0, 5.0, 74.0, 18.0], [8.5, 0.0, 5.0, 74.0, 18.0], [-32.0, 0.0, 6.0, 36.0, 18.0], [32.0, 0.0, 6.0, 36.0, 18.0], [0.0, 0.0, 34.0, 22.0, 18.0], [0.0, -34.5, 26.0, 5.0, 18.0], [0.0, 34.5, 26.0, 5.0, 18.0], [-11.5, 31.0, 13.0, 8.0, 18.0], [-16.5, -31.0, 5.0, 6.0, 14.0], [16.5, -31.0, 5.0, 6.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt16_stick_bomb_cable_hex_bit_pod();

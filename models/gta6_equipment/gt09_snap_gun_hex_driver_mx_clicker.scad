// ============================================================================
// GT09: Yasmani's "Snap Gun" 1/4" Hex Bit Driver, Cherry MX Clicker & Pin Fidget
// ============================================================================
// GTA 6 Equipment #9 (Chapter 3: Yasmani's Jewelry Jobs — silent lock-picking
// vibration gun that opens back doors without triggering store alarms).
// Pistol-grip pocket tool & desk fidget featuring a magnetic 1/4" (6.60 mm AF)
// hex screwdriver bit socket in the nose, a 14.05 x 14.05 mm Cherry MX switch
// socket in the upper frame, an S-spring compliant trigger, 5 cutaway lock
// tumbler pins, and a 12-tooth rotary tension-wrench wheel.
// Real-Life Hook: Drive 1/4" hex bits into tight corners with a pistol-grip 'Snap Gun' handle—and squeeze the Cherry MX trigger switch for addictive mechanical clicks.
// Problem Solved: Tiny L-keys hurt your fingers during assembly, and standard screwdrivers don't double as a satisfying desk clicker.
// How to Use at Home: Insert any standard 1/4" (6.35 mm) hex screwdriver bit into the magnetized nose socket (plus 3 spare bits in the grip magazine), snap a Cherry MX switch into the trigger guard, and keep it on your desk for quick M3 adjustments and trigger fidgeting.
// What Fits: 4× 1/4" (6.35 mm) hex screwdriver bits, 1× Cherry MX switch & 2× 8×3 mm magnets.
// Best Spot at Home: Maker Desk, PC Building Bench & Fidget Drawer
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Snap Gun Multi-Tool Parameters] */
// Overall snap-gun frame length in mm
gun_length = 116.0; // [92:2:154]
// Overall frame width/height in mm
gun_width = 68.0; // [54:2:92]
// Frame thickness in mm
frame_h = 18.0; // [15:1:24]
// Standard 1/4-inch hex screwdriver bit socket across-flats in mm (6.60 mm standard)
hex_bit_af = 6.60; // [6.45:0.05:6.80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt09_snap_gun_hex_driver_mx_clicker() {


    dial_pos = [-24.0, 8.0];
    rotor_pos = [-24.0, gun_width * 0.5 + 16.0];
    mx_pos = [4.0, 10.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Snap-Gun Frame, 1/4" Hex Bit Driver Barrel, Cherry MX Switch Socket & S-Spring Trigger
        difference() {
            union() {
                // 1. Matte Charcoal Lockpick Pistol Receiver, Barrel Nose & Ergonomic Grip
                st_color(ST_HULL_DARK)
                    linear_extrude(height = frame_h - 1.6, convexity = 8)
                        union() {
                            // Upper lockpick receiver & barrel nose (x = -46..+58, y = -4..+26)
                            translate([6.0, 10.0])
                                st_rounded_rect_2d(104.0, 30.0, 8.0);
                            // Angled pistol grip at -X / -Y
                            hull() {
                                translate([-24.0, 6.0])
                                    st_rounded_rect_2d(32.0, 22.0, 7.0);
                                translate([-34.0, -20.0])
                                    st_rounded_rect_2d(28.0, 24.0, 8.0);
                            }
                            // Trigger guard bridge
                            translate([2.0, -14.0])
                                st_rounded_rect_2d(36.0, 22.0, 6.0);
                        }

                // 2. Brushed Silver Lockpick Tension Barrel & Cutaway Cylinder Frame
                st_color(ST_STAR_SILVER)
                    up(frame_h - 1.8)
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                union() {
                                    translate([6.0, 10.0])
                                        st_rounded_rect_2d(100.0, 26.0, 6.0);
                                    hull() {
                                        translate([-24.0, 6.0])
                                            st_rounded_rect_2d(28.0, 18.0, 5.0);
                                        translate([-34.0, -20.0])
                                            st_rounded_rect_2d(24.0, 20.0, 6.0);
                                    }
                                }
                                translate(mx_pos)
                                    square([14.05, 14.05], center = true);
                                translate(dial_pos)
                                    circle(r = 12.6, $fn = 44);
                            }

                // 3. Compliant S-Spring Snap Trigger Inside Trigger Guard + 12-Tooth Internal Ratchet
                st_color(ST_CMD_RED) {
                    translate([2.0, -13.0, 0])
                        linear_extrude(height = frame_h - 2.0, convexity = 8)
                            union() {
                                st_s_spring_2d(20.0, 4.0, 1.5);
                                st_rounded_rect_2d(7.5, 10.0, 2.0);
                            }

                    translate([dial_pos[0], dial_pos[1], frame_h - 1.8])
                        linear_extrude(height = 3.4, convexity = 8)
                            st_internal_ratchet_2d(12.6, 9.4, 12, 0.9);
                }

                // 4. Yasmani Jewelry Gold 5-Pin Lock Tumbler Cutaway Stack & Split-Fork Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([0, 0, frame_h - 0.2])
                        linear_extrude(height = 1.6)
                            for (px = [22.0 : 5.5 : 44.0])
                                translate([px, 10.0])
                                st_lcars_pill_2d(3.4, 15.0);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(frame_h - 1.6, 4.0, 6.0, 5.6, flange_h = 1.2);
                }
            }

            // Vertical 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Driver Socket at Nose (+X = +44.0, z >= 6.2 mm!)
            translate([44.0, 10.0, 6.2])
                linear_extrude(height = frame_h + 4.0)
                    st_hex_2d(hex_bit_af);

            // Standard 14.05 x 14.05 mm Cherry MX Mechanical Switch Socket in Frame
            translate([mx_pos[0], mx_pos[1], 0])
                er_cherry_mx_socket(z_start = 3.6, plate_z = frame_h);

            // Open Travel Window around the S-Spring Trigger Lever (z >= 6.0 mm solid floor!)
            translate([2.0, -13.0, 6.0])
                linear_extrude(height = frame_h + 4.0)
                    difference() {
                        st_rounded_rect_2d(18.0, 14.0, 3.0);
                        st_s_spring_2d(20.4, 4.0, 1.7);
                        st_rounded_rect_2d(7.7, 10.2, 2.0);
                    }

            // 2x Underside 8x3 mm Magnet Pockets (1 directly under the 1/4" hex bit socket to magnetize bits!)
            for (mp = [[44.0, 10.0], [-30.0, -14.0]])
                translate([mp[0], mp[1], 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Tension-Wrench Rotary Thumb Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.0, convexity = 8)
                            union() {
                                circle(r = 6.4, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.0, 1.4, 0.9, 0.9);
                            }

                    st_color(ST_STAR_SILVER)
                        up(2.8)
                            cylinder(h = 3.0, r = 6.6, $fn = 36);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 5.9, r2 = 4.25, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.25, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([dial_pos[0], 23.5], [rotor_pos[0], rotor_pos[1] - 6.2], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([gun_length / 116.0, gun_width / 68.0, frame_h / 18.0, hex_bit_af / 6.60]), max([gun_length / 116.0, gun_width / 68.0, frame_h / 18.0, hex_bit_af / 6.60])], w = 116.0,
            d = 90.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-23.5, 7.0, 37.0, 30.0], [25.5, 10.0, 25.0, 26.0], [1.5, -11.5, 27.0, 23.0], [-34.0, -24.5, 20.0, 9.0], [52.5, 10.0, 5.0, 22.0], [-40.0, -18.5, 8.0, 21.0], [-3.0, -10.5, 42.0, 7.0], [32.5, 0.5, 39.0, 7.0], [32.5, 19.5, 39.0, 7.0], [-22.0, 0.5, 4.0, 45.0], [-24.5, 10.0, 39.0, 18.0], [2.0, -14.0, 32.0, 14.0], [-22.5, 7.5, 35.0, 31.0], [-41.0, -20.0, 10.0, 12.0], [53.0, 10.0, 6.0, 18.0], [-34.0, -25.0, 16.0, 10.0], [-25.5, 7.0, 33.0, 30.0, 14.0], [25.5, 10.0, 25.0, 26.0, 14.0], [-34.0, -24.5, 20.0, 9.0, 14.0], [-22.5, 9.5, 35.0, 27.0, 14.0], [52.5, 10.0, 5.0, 22.0, 14.0], [-40.0, -18.5, 8.0, 21.0, 14.0], [-16.5, 4.5, 15.0, 37.0, 14.0], [32.5, 0.5, 39.0, 7.0, 14.0], [32.5, 19.5, 39.0, 7.0, 14.0], [15.5, -14.0, 5.0, 12.0, 14.0], [-11.5, -17.5, 5.0, 5.0, 10.5], [4.0, 10.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt09_snap_gun_hex_driver_mx_clicker();

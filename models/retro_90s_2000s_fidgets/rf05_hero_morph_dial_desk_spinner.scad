// ============================================================================
// RF05: 2000s Cartoon Hero Morph-Watch Dial Spinner & Dual USB-C Cable Dock
// ============================================================================
// 2000s Cartoon Cosmic Alien-Hero Transformation Wristwatch Fidget & Magnetic
// Desktop Charging Cord Anchor. Features a 12-position rotary transformation
// selector bezel with tangential J-loop click pawls, glowing geometric
// hourglass core emblem, and 2 front-to-back pass-through USB-C cable jaws.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Morph-Watch Dock Parameters] */
// Wrist-console overall span width in mm
watch_span = 104.0; // [84:2:136]
// Central watch bezel diameter in mm
watch_d = 66.0; // [54:2:88]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

module rf05_hero_morph_dial_desk_spinner() {
    base_h = 6.4;
    r_watch = watch_d * 0.5;
    r_rotor = 21.0;
    rotor_cx = watch_span * 0.5 + r_rotor + 8.0;

    union() {
        // PART A: Cosmic Wrist-Watch Chassis, Dual USB-C Cable Jaws & 12-Tooth Transformation Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Armored Gauntlet Cuff Wings & Central Turret Housing
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(watch_span, 46.0, 12.0);
                            circle(r = r_watch, $fn = 64);
                        }

                    // Raised Left & Right Gauntlet Cable-Anchor Cheek Bolsters (z = 6.2..16.4 mm)
                    for (sx = [-1, 1])
                        translate([sx * (watch_span * 0.5 - 12.0), 0, base_h - 0.2])
                            linear_extrude(height = 10.2, convexity = 6)
                                st_rounded_rect_2d(20.0, 38.0, 6.0);

                    // Raised Outer Guard Bezel Ring with 4 Cardinal Bolster Pods
                    up(base_h - 0.2)
                        linear_extrude(height = 5.4, convexity = 8)
                            difference() {
                                union() {
                                    circle(r = r_watch - 2.0, $fn = 64);
                                    for (a = [45, 135, 225, 315])
                                        rotate([0, 0, a])
                                            translate([r_watch - 2.0, 0])
                                                circle(r = 5.0, $fn = 24);
                                }
                                circle(r = 22.8, $fn = 56);
                            }
                }

                // 2. Neon Energy Green 12-Tooth Internal Ratchet Ring & 4 Conduit Bars
                st_color(ST_BORG_GREEN) {
                    up(base_h - 0.2)
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(18.5, 14.5, 12, 1.05);

                    for (a = [45, 135, 225, 315])
                        rotate([0, 0, a])
                            translate([r_watch - 3.0, 0, base_h + 5.0])
                                cylinder(h = 1.6, r = 3.2, $fn = 20);
                }

                // 3. Gold Central Split-Fork Snap Axle Post
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h, 4.6, 6.8, 6.4, flange_h = 1.4);
            }

            // 2x Front-to-Back Pass-Through Compliant USB-C Charging Cable Jaws in Gauntlet Wings
            for (sx = [-1, 1])
                translate([sx * (watch_span * 0.5 - 12.0), 0, 2.8])
                    linear_extrude(height = base_h + 12.0, convexity = 6)
                        st_pass_through_cable_jaw_2d(40.0, cable_slot_d, 0.78);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.4 mm solid floor!)
            for (mx = [-20.0, 20.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Position Hero Transformation Hourglass Dial Rotor (printed on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // Tangential J-Loop Click-Pawl Carrier Hub
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 10.6, $fn = 44);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(13.1, 1.5, 1.05, 1.1);
                            }

                    // Upper Knurled Watch Dial Drum (kept within r = 10.4 so pawls flex freely in open air!)
                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.8, convexity = 8)
                                union() {
                                    circle(r = 10.2, $fn = 44);
                                    zrot_copies(n = 12)
                                        translate([10.0, 0])
                                            circle(d = 2.0, $fn = 12);
                                }

                    // Iconic Geometric Hourglass Hero Morph Emblem on Top Face
                    st_color(ST_BORG_GREEN)
                        up(6.6)
                            linear_extrude(height = 1.6, convexity = 6)
                                difference() {
                                    circle(r = 8.4, $fn = 36);
                                    for (sx = [-1, 1])
                                        polygon([
                                            [sx * 1.4, 0.0],
                                            [sx * 9.0, 6.2],
                                            [sx * 9.0, -6.2]
                                        ]);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.7, r2 = 4.85, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.85, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([watch_span * 0.5 - 1.5, 0], [rotor_cx - 10.2, 0], 2.4, 1.0);
    }
}

rf05_hero_morph_dial_desk_spinner();

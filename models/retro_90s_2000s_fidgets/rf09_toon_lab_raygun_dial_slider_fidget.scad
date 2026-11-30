// ============================================================================
// RF09: 90s/2000s Cartoon Secret-Lab Plasma Raygun Clicker, Pen & Bit Tool
// ============================================================================
// 90s/2000s Saturday-Morning Cartoon Boy-Genius Secret-Lab Plasma Raygun
// Triple-Fidget, Pen/Stylus Stand & 1/4" Hex Bit Driver. Features a 12-tooth
// rotary Stun/Zap mode wheel, a captive 45-deg dovetail frequency slider, a
// compliant S-spring trigger, a 13.5 mm pen barrel cup, and a 6.60 mm hex bit nose.
// Real-Life Hook: A Saturday-morning sci-fi plasma raygun dock that holds your favorite pen and 1/4" driver bits while giving you both a rotary frequency dial and a sliding power bolt.
// Problem Solved: Desk pen holders are boring cylinders, and makers constantly misplace their go-to hex bits and hobby pen.
// How to Use at Home: Stand your everyday pen or stylus in the angled emitter barrel, park 1/4" hex bits in the magnetized power-cell sockets, and fidget with both the clicky rotary aperture ring and the captive 45° dovetail cocking slider.
// What Fits: 1× everyday pen/stylus (12.6 mm bore), 1/4" hex screwdriver bits & 2× 8×3 mm magnets.
// Best Spot at Home: Creative Studio Desk & Maker Workbench
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Secret-Lab Raygun Parameters] */
// Overall raygun chassis length in mm
raygun_length = 132.0; // [108:2:168]
// Raygun body height/width in mm
raygun_width = 64.0; // [52:2:88]
// Calibrated 1/4-inch (6.35 mm) hex screwdriver bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]
// Standard pen, marker & stylus barrel silo diameter in mm
pen_bore_d = 13.5; // [11.0:0.5:15.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf09_toon_lab_raygun_dial_slider_fidget() {



    base_h = 6.4;
    dial_pos = [-16.0, 2.0];
    pen_pos = [-42.0, 5.0];
    bit_pos = [50.0, 5.0];
    trig_pos = [-8.0, -18.0];
    rail_y = 20.0;
    rail_w = 3.4;
    rail_h = 2.8;
    shutter_bot_d = 8.8;
    shutter_top_d = dom_dovetail_shutter_top_d(shutter_bot_d);
    rail_y_off = dom_dovetail_rail_y_off(shutter_bot_d, rail_w);
    ir_r_in = 10.2;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.3);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 0.95, 0.95);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.2;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_pos = [-16.0, dom_adjacent_center(raygun_width, pawl_hub_r, 10.6)];
    shutter_pos = [18.0, dom_adjacent_center(raygun_width, shutter_bot_d * 0.5, 12.6)];
    freq_xs = [4.0, 14.0, 24.0, 34.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Secret-Lab Plasma Raygun Chassis, Pen Silo, Hex-Bit Emitter, S-Spring Trigger & Dual Tracks
        difference() {
            union() {
                // 1. Atomic Violet / Charcoal Raygun Receiver, Angled Grip & 3 Emitter Cooling Fin Rings
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            // Upper plasma barrel & receiver body
                            translate([0, 8.0])
                                st_rounded_rect_2d(raygun_length - 12.0, 38.0, 12.0);
                            // Swept pistol grip & trigger guard frame at -Y
                            translate([-16.0, -10.0])
                                st_rounded_rect_2d(46.0, 38.0, 10.0);
                        }

                    // Aft Atomic Condenser Pen/Stylus Silo Turret (z = 6.2..32.0 mm)
                    translate([pen_pos[0], pen_pos[1], base_h - 0.2])
                        cylinder(h = 25.8, d = pen_bore_d + 7.5, $fn = 44);

                    // Forward 1/4" Hex Screwdriver Bit Muzzle Emitter Boss (z = 6.2..19.0 mm, y = -3.5..+13.5 -> clear of y=20 slider rail!)
                    translate([bit_pos[0], bit_pos[1], base_h - 0.2])
                        cylinder(h = 12.8, r = 8.5, $fn = 36);
                }

                // 2. Electric Cyan Plasma Fin Rings & 12-Tooth Stun/Zap Internal Ratchet Ring
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 0.95);

                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.4)
                            for (fx = [12.0, 24.0, 36.0])
                                translate([fx, 2.0])
                                st_lcars_pill_2d(4.2, 12.0);
                }

                // 3. Crimson Compliant S-Spring Plasma Trigger & Captive 45-Deg Dovetail Slider Rails
                st_color(ST_CMD_RED) {
                    translate([trig_pos[0], trig_pos[1], base_h - 0.2])
                        linear_extrude(height = 4.6, convexity = 8)
                            union() {
                                st_s_spring_2d(16.0, 2.8, 1.4);
                                st_rounded_rect_2d(7.5, 7.5, 2.0);
                            }
                }

                // 4. Solar Gold Split-Fork Axle Post & Captive 45-Deg Dovetail Frequency Rails (9.4 mm bottom channel, 7.6 mm top opening)
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, axle_r, 6.2, 5.8, flange_h = 1.2);

                    for (sy = [-1, 1])
                        translate([19.0, rail_y + sy * rail_y_off, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(44.0, rail_w);
                                translate([0, -sy * dom_dovetail_rail_top_shift(), rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(44.0, dom_dovetail_rail_top_w(rail_w));
                            }
                }
            }

            // Aft Pen / Stylus Barrel Silo Bore (floor at z = base_h = 6.4 mm!)
            translate([pen_pos[0], pen_pos[1], base_h])
                cylinder(h = 30.0, d = pen_bore_d, $fn = 36);

            // Forward Magnetic 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Socket (floor at z = base_h = 6.4 mm!)
            translate([bit_pos[0], bit_pos[1], base_h])
                linear_extrude(height = 15.0)
                    st_hex_2d(hex_bit_af);

            // Open Deflection Pocket around S-Spring Trigger (z >= base_h)
            translate([trig_pos[0], trig_pos[1], base_h])
                linear_extrude(height = 6.0)
                    difference() {
                        st_rounded_rect_2d(14.0, 9.6, 2.2);
                        st_s_spring_2d(16.5, 2.8, 1.55);
                        st_rounded_rect_2d(7.7, 7.7, 2.0);
                    }

            // 4 Tactile Detent Notches along Captive Dovetail Frequency Rail
            for (fx = freq_xs)
                for (sy = [-1, 1])
                    translate([fx, rail_y + sy * dom_dovetail_detent_rail_y(shutter_bot_d), base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.0, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.4 mm solid floor!)
            for (mx = [pen_pos[0], bit_pos[0]])
                translate([mx, 5.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Stun/Shrink/Zap Selector Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = pawl_hub_r, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(pawl_arm, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 36);
                                    zrot_copies(n = 12)
                                        translate([pawl_drum_r - 0.1, 0])
                                            circle(d = 1.6, $fn = 12);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 5.8 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = r_bore, $fn = 36);
                translate([0, 0, 4.9])
                    cylinder(h = 1.8, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
            }
        }

        // PART C: Captive 45-Deg Dovetail Plasma Frequency Modulator Slider with Relief Slots (8.8 mm bottom / 7.0 mm top)
        translate([shutter_pos[0], shutter_pos[1], 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(18.0, shutter_bot_d, 2.5);
                            up(2.2)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(18.0, shutter_top_d, 2.5);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * dom_dovetail_detent_bump_y(shutter_bot_d), 0])
                                cylinder(h = 2.4, r = 0.90, $fn = 16);
                    }
                    // Compliant leaf-spring relief slots behind detent bumps
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * dom_dovetail_relief_y(shutter_bot_d)])
                                st_lcars_pill_2d(11.0, 1.25);
                }

            st_color(ST_CMD_RED)
                up(2.4)
                    linear_extrude(height = 2.0)
                        st_rounded_rect_2d(12.0, 5.4, 1.8);
        }

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([rotor_pos[0], 24.5], [rotor_pos[0], dom_sprue_target(rotor_pos[1], pawl_hub_r)], 2.2, 1.0);
            st_breakaway_sprue([shutter_pos[0], 24.5], [shutter_pos[0], dom_sprue_target(shutter_pos[1], shutter_bot_d * 0.5)], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([raygun_length / 132.0, raygun_width / 64.0, hex_bit_af / 6.60, pen_bore_d / 13.5]), max([raygun_length / 132.0, raygun_width / 64.0, hex_bit_af / 6.60, pen_bore_d / 13.5])], w = 120.0,
            d = 86.6,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[4.0, 8.5, 80.0, 31.0], [-16.0, -0.5, 38.0, 49.0], [0.0, 18.0, 106.0, 10.0], [0.0, -3.0, 106.0, 8.0], [-53.0, 8.0, 10.0, 18.0], [-16.0, -1.5, 30.0, 51.0], [-16.0, -16.0, 42.0, 10.0], [29.5, -3.5, 43.0, 9.0], [0.0, 16.0, 114.0, 6.0], [0.0, -1.0, 114.0, 4.0], [0.0, 18.5, 102.0, 11.0], [56.0, 14.0, 4.0, 6.0], [56.0, 1.0, 4.0, 4.0], [-45.5, -3.5, 11.0, 9.0], [-16.0, 0.5, 40.0, 47.0], [4.0, 17.5, 84.0, 13.0], [4.0, 8.5, 80.0, 31.0, 4.8], [-16.0, -0.5, 36.0, 49.0, 4.8], [0.0, 18.0, 106.0, 10.0, 4.8], [0.0, -3.0, 106.0, 8.0, 4.8], [-52.5, 8.0, 9.0, 22.0, 4.8], [-16.0, -16.0, 42.0, 10.0, 4.8], [-16.0, -1.5, 30.0, 51.0, 4.8], [27.5, -3.0, 39.0, 10.0, 4.8], [0.0, 16.0, 114.0, 6.0, 4.8], [-16.0, 0.5, 40.0, 47.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf09_toon_lab_raygun_dial_slider_fidget();

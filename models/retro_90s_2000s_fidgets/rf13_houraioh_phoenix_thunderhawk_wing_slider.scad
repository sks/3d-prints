// ============================================================================
// RF13: Houraioh ("Phoenix Thunderhawk" Sky Demon) Wing Slider & Pen/Eyeglass Dock
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #3 — Inspired by Jenny (Lennie)
// Ai's 7.2 m crimson-and-gold Phoenix Thunderhawk (Sky Demon Houraioh), which
// casts a fiery flame across its wings. Features a captive 45-deg dovetail
// 5-stop "Flame-Span" wing slider, a 12-tooth rotary tail-crest click wheel,
// twin wing-cannon pen/marker silos (13.5 mm), and a front eyeglass bridge cradle.
// Real-Life Hook: Rest your eyeglasses safely on Houraioh's ('Phoenix Thunderhawk') sculpted beak bridge, store two pens in the thruster silos, and slide the captive flame-wing throttle.
// Problem Solved: Setting eyeglasses lens-down on a desk scratches the coating, and pens roll under your keyboard.
// How to Use at Home: Hang your reading glasses or blue-light blockers across the contoured nose saddle, drop two pens or an Apple Pencil into the rear twin silos, and slide the captive 45° dovetail Phoenix wing shuttle through its click detents.
// What Fits: Eyeglasses/sunglasses, 2× pens/styluses (12.6 mm bores) & 2× 8×3 mm magnets.
// Best Spot at Home: Nightstand, Home Office Desk & Reading Table
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Houraioh Phoenix Dock Parameters] */
// Swept phoenix wingspan width in mm
wingspan_w = 122.0; // [96:2:160]
// Chassis depth in mm
chassis_d = 72.0; // [56:2:98]
// Twin wing-cannon pen silo height in mm
cannon_h = 44.0; // [32:2:64]
// Standard pen, marker & tool silo bore diameter in mm
pen_bore_d = 13.5; // [11.0:0.5:15.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf13_houraioh_phoenix_thunderhawk_wing_slider() {



    base_h = 3.8;
    mag_boss_h = 5.8;
    cannon_r = 15.0;
    cannon_dx = dom_edge_inset(wingspan_w, cannon_r * 2.0, 8.0);
    rail_y = dom_edge_inset(chassis_d, 16.0, 4.0);
    cannon_y = min(0.0, rail_y - cannon_r - 8.0);
    cannon_wall = max(1.85, fdm_shape_wall_t("cyl", cannon_r * 2.0, "structural")); // Thin cylindrical hoop shell!
    dial_pos = [0.0, -2.0];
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
    shutter_pos = [-18.0, dom_adjacent_center(chassis_d, shutter_bot_d * 0.5, 12.6)];
    rotor_pos = [22.0, dom_adjacent_center(chassis_d, pawl_hub_r, 10.6)];
    flame_xs = dom_distribute_1d(5, 32.0, 8.0);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Swept Crimson Phoenix Wing Chassis, Twin Pen Cannons, Eyeglass Beak Saddle & Dual Fidget Tracks
        difference() {
            union() {
                // 1. Crimson Sky-Demon Swept Wing Base, Twin Wing-Cannon Barrels & Eyeglass Nose-Bridge Cradle
                st_color(ST_CMD_RED) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(wingspan_w, chassis_d, 14.0);
                            for (sx = [-1, 1])
                                translate([sx * cannon_dx, cannon_y])
                                    circle(r = cannon_r + 2.0, $fn = 56);
                        }

                    // Localized 5.8 mm septum bosses strictly over the 2 underside 8x3 mm magnets
                    for (sx = [-1, 1])
                        translate([sx * cannon_dx, cannon_y, 0])
                            cylinder(h = mag_boss_h, d = 16.0, $fn = 36);

                    // Left & Right Thin-Walled Phoenix Wing-Cannon Pen Silo Towers with Swept Feather Fins (y = -15..+15, clear of y=24 rail!)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = cannon_h - base_h + 0.2, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * cannon_dx, cannon_y])
                                union() {
                                    difference() {
                                        circle(r = cannon_r, $fn = 56);
                                        circle(r = cannon_r - cannon_wall, $fn = 48);
                                    }
                                    // Slim 1.6 mm diagonal divider rib splitting the twin pen & stylus chambers
                                    rotate([0, 0, sx * 32])
                                        square([cannon_r * 2.0 - 1.6, 1.6], center = true);
                                    for (a = [-35, 0, 35])
                                        rotate([0, 0, sx > 0 ? a : 180 + a])
                                            translate([cannon_r - 0.5, 0])
                                                st_rounded_rect_2d(3.4, 4.6, 1.2);
                                }

                    // Contoured Phoenix Beak Eyeglass Nose-Bridge Saddle & Forward Temple Retaining Lip at -Y
                    translate([0, -22.5, base_h - 0.2])
                        linear_extrude(height = 13.5, convexity = 6)
                            st_rounded_rect_2d(30.0, 13.0, 4.5);
                    translate([0, -chassis_d * 0.5 + 5.5, base_h - 0.2])
                        linear_extrude(height = 8.0, convexity = 6)
                            st_rounded_rect_2d(wingspan_w - 32.0, 4.2, 2.0);
                }

                // 2. Solar Amber Flame-Wing Plume Bars & 12-Tooth Internal Ratchet Ring
                st_color(ST_LCARS_AMBER) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 0.95);

                    translate([0, 0, cannon_h - 0.2])
                        linear_extrude(height = 2.0, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * cannon_dx, cannon_y])
                                difference() {
                                    circle(r = cannon_r, $fn = 56);
                                    circle(r = cannon_r - cannon_wall - 0.2, $fn = 48);
                                }
                }

                // 3. Ladorian Gold Split-Fork Axle Post & Captive 45-Deg Dovetail Flame-Span Wing Rails (9.4 mm bottom channel, 7.6 mm top opening)
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, axle_r, 6.2, 5.8, flange_h = 1.2);

                    for (sy = [-1, 1])
                        translate([0, rail_y + sy * rail_y_off, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(48.0, rail_w);
                                translate([0, -sy * dom_dovetail_rail_top_shift(), rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(48.0, dom_dovetail_rail_top_w(rail_w));
                            }
                }
            }

            // Dual Pen / Marker / Stylus Silos inside Each Wing Cannon (floor at mag_boss_h = 5.8 mm!)
            for (sx = [-1, 1]) {
                translate([sx * cannon_dx - sx * 3.2, cannon_y + 1.8, mag_boss_h])
                    cylinder(h = cannon_h + 6.0, d = pen_bore_d, $fn = 36);
                translate([sx * cannon_dx + sx * 4.8, cannon_y - 4.0, mag_boss_h])
                    cylinder(h = cannon_h + 6.0, d = pen_bore_d - 1.5, $fn = 32);
            }

            // Smooth U-Shaped Eyeglass Nose-Bridge Cradle Saddle at Front Center
            translate([0, -22.5, base_h + 13.0])
                rotate([90, 0, 0])
                    cylinder(h = 18.0, d = 13.5, center = true, $fn = 36);

            // 5 Tactile Flame-Wing Detent Notches along Captive Dovetail Track
            for (fx = flame_xs)
                for (sy = [-1, 1])
                    translate([fx, rail_y + sy * dom_dovetail_detent_rail_y(shutter_bot_d), base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.0, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 5.8 mm solid floor!)
            for (mx = [-cannon_dx, cannon_dx])
                translate([mx, cannon_y, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail "Flame-Span" Wing Slider with Compliant Relief Slots (on Z=0, 8.8 mm bottom / 7.0 mm top!)
        translate([shutter_pos[0], shutter_pos[1], 0]) {
            st_color(ST_LCARS_GOLD)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(20.0, shutter_bot_d, 2.5);
                            up(2.2)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(20.0, shutter_top_d, 2.5);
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
                                st_lcars_pill_2d(12.0, 1.25);
                }

            // Sculpted Phoenix Flame Crest Grip on Top of Slider
            st_color(ST_CMD_RED)
                up(2.4)
                    linear_extrude(height = 2.0)
                        st_delta_2d(12.0, 6.8, 0.6);
        }

        // PART C: Clicky 12-Tooth Phoenix Tail-Crest Wheel (printed on Z=0!)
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

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([shutter_pos[0], dom_sprue_anchor(chassis_d * 0.5)], [shutter_pos[0], dom_sprue_target(shutter_pos[1], shutter_bot_d * 0.5)], 2.2, 1.0);
            st_breakaway_sprue([rotor_pos[0], dom_sprue_anchor(chassis_d * 0.5)], [rotor_pos[0], dom_sprue_target(rotor_pos[1], pawl_hub_r)], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([wingspan_w / 122.0, chassis_d / 72.0, cannon_h / 44.0, pen_bore_d / 13.5]), max([wingspan_w / 122.0, chassis_d / 72.0, cannon_h / 44.0, pen_bore_d / 13.5])], w = 122.0,
            d = 97.6,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_CMD_RED,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 64.0, 68.0], [0.0, -13.0, 116.0, 30.0], [0.0, 23.5, 106.0, 19.0], [-51.5, 0.0, 15.0, 50.0], [51.5, 0.0, 15.0, 50.0], [0.0, -16.0, 100.0, 36.0], [0.0, 24.0, 100.0, 20.0], [0.0, -15.0, 108.0, 34.0], [0.0, 21.5, 114.0, 15.0], [0.0, -14.0, 112.0, 32.0], [0.0, -15.0, 68.0, 38.0], [0.0, 22.5, 110.0, 17.0], [0.0, -15.5, 106.0, 35.0], [0.0, 23.0, 68.0, 22.0], [0.0, 21.0, 116.0, 14.0], [-49.5, -12.5, 15.0, 33.0], [-9.0, -21.0, 6.0, 10.0, 10.5], [9.0, -21.0, 6.0, 10.0, 10.5], [-9.5, -21.0, 7.0, 8.0, 10.5], [9.5, -21.0, 7.0, 8.0, 10.5], [0.0, -21.0, 10.0, 10.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf13_houraioh_phoenix_thunderhawk_wing_slider();

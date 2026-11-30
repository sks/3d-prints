// ============================================================================
// RF05: 2000s Cartoon Hero Morph-Watch Dial Spinner & Dual USB-C Cable Dock
// ============================================================================
// 2000s Cartoon Cosmic Alien-Hero Transformation Wristwatch Fidget & Magnetic
// Desktop Charging Cord Anchor. Features a 12-position rotary transformation
// selector bezel with tangential J-loop click pawls, glowing geometric
// hourglass core emblem, and 2 front-to-back pass-through USB-C cable jaws.
// Real-Life Hook: Anchor two charging cables on your desk while spinning a 12-stop alien hero morph-watch dial with pop-up turret action.
// Problem Solved: USB-C phone and headset charging cables slip behind the desk every time you unplug your device.
// How to Use at Home: Press two charging cords into the compliant front-to-back pinch jaws so the connector heads stay right where you can reach them. Whenever you're thinking through a tough problem, slam or rotate the 12-stop emerald morph dial on top.
// What Fits: 2× USB-C / Lightning charging cables (up to 4.5 mm OD) & 2× 8×3 mm base magnets.
// Best Spot at Home: Desktop Charging Corner & Nightstand Edge
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Morph-Watch Dock Parameters] */
// Wrist-console overall span width in mm
watch_span = 104.0; // [84:2:136]
// Central watch bezel diameter in mm
watch_d = 66.0; // [54:2:88]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf05_hero_morph_dial_desk_spinner() {



    base_h = 6.4;
    r_watch = watch_d * 0.5;
    r_rotor = 21.0;
    ir_r_in = 14.5;
    ir_r_out = dom_ir_outer_r(ir_r_in, 4.0);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 1.05, 1.05);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.5);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r, 0.2);
    axle_r = 4.6;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_cx = dom_adjacent_center(watch_span, r_rotor, DOM_MARGIN_PART_GAP);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 10.2, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * (watch_span * 0.5 - 12.0), 0])
                                st_rounded_rect_2d(20.0, 38.0, 6.0);

                    // Raised Outer Guard Bezel Ring with Gielis Superformula 4-Lobe Bolster Crown
                    up(base_h - 0.2)
                        linear_extrude(height = 5.4, convexity = 8)
                            difference() {
                                union() {
                                    circle(r = r_watch - 2.0, $fn = 64);
                                    dom_superformula_2d(r = r_watch - 0.8, m = 4, n1 = 1.55, n2 = 1.4, n3 = 1.9, steps = 72);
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
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.05);

                    for (a = [45, 135, 225, 315])
                        rotate([0, 0, a])
                            translate([r_watch - 3.0, 0, base_h + 5.0])
                                cylinder(h = 1.6, r = 3.2, $fn = 20);
                }

                // 3. Gold Central Split-Fork Snap Axle Post
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h, axle_r, 7.0, 6.4, flange_h = 1.4);
            }

            // 2x Front-to-Back Pass-Through Compliant USB-C Charging Cable Jaws in Gauntlet Wings
            translate([0, 0, 2.8])
                linear_extrude(height = base_h + 12.0, convexity = 6)
                    for (sx = [-1, 1])
                        translate([sx * (watch_span * 0.5 - 12.0), 0])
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
                                circle(r = pawl_hub_r, $fn = 44);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(pawl_arm, 1.5, 1.05, 1.1);
                            }

                    // Upper Harmonic Epicycloid Watch Dial Drum (kept within r <= pawl_hub_r so pawls flex freely in open air!)
                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.8, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 44);
                                    dom_epicycloid_lobe_2d(r_pitch = pawl_drum_r - 0.3, lobes = 12, lobe_amp = 0.65, steps = 72);
                                }

                    // Iconic Geometric Hourglass Hero Morph Emblem & Phyllotaxis Tactile Pips on Top Face
                    st_color(ST_BORG_GREEN) {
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
                        up(6.6)
                            dom_phyllotaxis_acupressure_pad_3d(count = 5, c_scale = 1.15, pip_r = 0.85, pip_h = 2.0, r_min = 5.0);
                    }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.8, r1 = 6.4 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = r_bore, $fn = 36);
                translate([0, 0, 5.8])
                    cylinder(h = 2.8, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH + 0.05, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([dom_sprue_anchor(watch_span * 0.5), 0], [dom_sprue_target(rotor_cx, pawl_hub_r, 1.0, 0.2), 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([watch_span / 104.0, watch_d / 66.0, cable_slot_d / 4.4]), max([watch_span / 104.0, watch_d / 66.0, cable_slot_d / 4.4])], w = 147.2,
            d = 66.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 28.0, 56.0], [0.0, 13.5, 72.0, 15.0], [0.0, -13.5, 68.0, 15.0], [-48.0, 0.0, 4.0, 28.0], [48.0, 0.0, 4.0, 28.0], [-30.0, 0.0, 8.0, 42.0], [30.0, 0.0, 8.0, 42.0], [0.0, 0.0, 18.0, 60.0], [0.0, -15.5, 38.0, 19.0], [0.0, 15.5, 38.0, 19.0], [-46.0, 10.0, 4.0, 14.0], [46.0, 10.0, 4.0, 14.0], [0.0, -18.5, 72.0, 5.0], [0.0, 0.0, 10.0, 62.0], [0.0, -15.5, 32.0, 23.0], [0.0, 15.5, 32.0, 23.0], [-30.0, 0.0, 8.0, 12.0, 10.5], [30.0, 0.0, 8.0, 12.0, 10.5], [-33.5, 5.5, 5.0, 5.0, 10.5], [33.5, 5.5, 5.0, 5.0, 10.5], [0.0, 0.0, 28.0, 56.0, 4.8], [0.0, -14.0, 68.0, 14.0, 4.8], [0.0, 15.0, 72.0, 12.0, 4.8], [-46.5, 9.5, 5.0, 13.0, 4.8], [46.5, 9.5, 5.0, 13.0, 4.8], [0.0, 0.0, 18.0, 60.0, 4.8], [-40.0, 0.0, 6.0, 42.0, 1.7], [40.0, 0.0, 6.0, 42.0, 1.7], [-40.0, -7.0, 10.0, 16.0, 1.7], [40.0, -7.0, 10.0, 16.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf05_hero_morph_dial_desk_spinner();

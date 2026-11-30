// ============================================================================
// RF02: 90s Virtual Cyber-Pet Egg Keychain, 3-Button Clicker & AirTag Pod
// ============================================================================
// Late-90s Digital Virtual-Pet Egg Keychain Fidget & Apple AirTag Finder Pod.
// Features a cracked-egg pixel-screen bezel, a 12-tooth rotary mood/evolution
// click wheel, 3 compliant S-spring tactile care buttons (Feed / Play / Clean),
// a heavy-duty carabiner keychain loop, and a snap-in Apple AirTag cradle.
// Real-Life Hook: Protect your Apple AirTag inside a 90s virtual-pet egg keychain with 3 tactile click buttons and a clicky rotary status bezel.
// Problem Solved: Bare Apple AirTags scratch easily on keyrings and offer nothing fun to fidget with while waiting in line.
// How to Use at Home: Snap your Apple AirTag into the 32.35 mm 3-claw compliant pocket, attach your keyring through the top lanyard loop, and click the three front care buttons or rotate the pixel-screen bezel whenever your hands need a nostalgic 90s distraction.
// What Fits: 1× Apple AirTag (31.9 mm) & standard split keyring / carabiner.
// Best Spot at Home: Everyday Keychain, Backpack Zipper & Travel Bag
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Cyber-Pet Egg Parameters] */
// Egg chassis width in mm
egg_width = 68.0; // [56:2:92]
// Egg chassis length in mm
egg_length = 88.0; // [74:2:116]
// Calibrated Apple AirTag snap cavity diameter in mm (31.9 mm nominal + clearance)
airtag_d = 32.35; // [32.0:0.05:32.8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf02_virtual_cyber_pet_egg_clicker() {



    base_h = 6.2;
    dial_pos = [0.0, 18.0];
    dial_r = 16.5;
    ir_r_in = 12.2;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.8);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 1.0, 1.0);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.5);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.4;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_pos = [dom_adjacent_center(egg_width, dial_r, DOM_MARGIN_PART_GAP), 14.0];
    tag_pos = [0.0, -21.0];
    btn_xs = dom_distribute_1d(3, 32.0, 16.0);
    btn_y = -2.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Virtual-Pet Egg Shell, 12-Tooth Pixel Mood Ratchet, 3 S-Spring Buttons & AirTag Claw Bay
        difference() {
            union() {
                // 1. Atomic Cyan/Blue Sculpted Egg Chassis & Top Keychain Carabiner Loop
                st_color(ST_SCI_BLUE) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            hull() {
                                translate([0, -10.0])
                                    circle(d = egg_width, $fn = 64);
                                translate([0, 18.0])
                                    circle(d = egg_width * 0.76, $fn = 56);
                            }
                            // Top keychain carabiner lug
                            translate([0, egg_length * 0.5 - 2.0])
                                circle(d = 18.0, $fn = 36);
                        }

                    // Lower Snap-In Apple AirTag Retaining Wall Ring (z = 6.0..12.8 mm)
                    translate([tag_pos[0], tag_pos[1], base_h - 0.2])
                        cylinder(h = 6.8, d = airtag_d + 6.4, $fn = 64);
                }

                // 2. Solar Amber Cracked-Egg Pixel Screen Bezel & 12-Tooth Internal Ratchet Ring
                st_color(ST_LCARS_AMBER) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.0);
                }

                // 3. 3x Compliant S-Spring Care Push Buttons (Feed / Play / Clean)
                st_color(ST_CMD_RED) {
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 4.2, convexity = 8)
                            for (bx = btn_xs)
                                translate([bx, btn_y])
                                union() {
                                    st_s_spring_2d(11.6, 2.0, 1.3);
                                    circle(d = 5.4, $fn = 24);
                                }
                }

                // 4. Gold Split-Fork Rotary Axle Post & 3 Overhanging AirTag Snap Lips
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, axle_r, 6.8, 6.0, flange_h = 1.2);

                    for (a = [30, 150, 270])
                        translate([tag_pos[0], tag_pos[1], base_h + 5.2])
                            rotate([0, 0, a])
                                translate([airtag_d * 0.5 - 0.2, 0, 0])
                                    sphere(r = 0.85, $fn = 16);
                }
            }

            // Calibrated Apple AirTag Pocket (floor at z = base_h = 6.2 mm -> >= 1.1 mm magnet septum!)
            translate([tag_pos[0], tag_pos[1], base_h])
                cylinder(h = 9.0, d = airtag_d, $fn = 64);

            // 3 Pairs of Radial Relief Slits (±14 deg) forming 3 Cantilever AirTag Snap Claws
            for (a = [30, 150, 270])
                for (da = [-14, 14])
                    translate([tag_pos[0], tag_pos[1], base_h + 0.4])
                        rotate([0, 0, a + da])
                            translate([airtag_d * 0.5 + 1.4, 0, 0])
                                linear_extrude(height = 8.0)
                                    st_lcars_pill_2d(5.2, 1.35);

            // 3 Open Deflection Pockets around the S-Spring Care Buttons (z >= base_h)
            translate([0, 0, base_h])
                linear_extrude(height = 6.0)
                    for (bx = btn_xs)
                        translate([bx, btn_y])
                        difference() {
                            st_rounded_rect_2d(10.0, 6.8, 1.8);
                            st_s_spring_2d(12.0, 2.0, 1.45);
                            circle(d = 5.6, $fn = 24);
                        }

            // Top Keychain Carabiner Bore (d = 7.6 mm)
            translate([0, egg_length * 0.5 - 2.0, -0.5])
                cylinder(h = base_h + 4.0, d = 7.6, $fn = 28);

            // Underside 8x3 mm Neodymium Magnet Pocket under AirTag Floor (z = 0..5.08 mm under z = 6.2 mm!)
            translate([tag_pos[0], tag_pos[1], 0])
                st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Pixel-Pet Mood & Evolution Rotor Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = pawl_hub_r, $fn = 40);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(pawl_arm, 1.5, 1.0, 1.0);
                            }

                    // Upper Pixel-Pet Screen Dial Drum with 8-Bit Pet Crown Relief
                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 40);
                                    zrot_copies(n = 12)
                                        translate([pawl_drum_r - 0.2, 0])
                                            circle(d = 1.8, $fn = 12);
                                }

                    // 8-Bit Pixel Pet Sprite Relief on Top of Rotor
                    st_color(ST_CMD_RED)
                        up(6.0)
                            linear_extrude(height = 1.4, convexity = 6)
                                union() {
                                    square([6.0, 5.0], center = true);
                                    for (sx = [-1, 1]) {
                                        translate([sx * 2.5, 3.2])
                                            square([2.2, 2.2], center = true);
                                        translate([sx * 3.8, -0.5])
                                            square([2.0, 2.8], center = true);
                                    }
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.0 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = r_bore, $fn = 36);
                translate([0, 0, 5.4])
                    cylinder(h = 2.4, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([egg_width * 0.36, rotor_pos[1]], [dom_sprue_target(rotor_pos[0], pawl_hub_r, 1.0, 0.4), rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([egg_width / 68.0, egg_length / 88.0, airtag_d / 32.35]), max([egg_width / 68.0, egg_length / 88.0, airtag_d / 32.35])], w = 104.5,
            d = 95.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_SCI_BLUE,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 8.5, 42.0, 43.0], [-16.5, -7.5, 21.0, 41.0], [16.5, -7.5, 21.0, 41.0], [0.0, -31.0, 36.0, 12.0], [0.0, 11.5, 32.0, 49.0], [0.0, -7.0, 62.0, 12.0], [0.0, -33.0, 18.0, 16.0], [0.0, 4.5, 48.0, 35.0], [0.0, -29.0, 46.0, 8.0], [-18.0, -9.5, 24.0, 25.0], [18.0, -9.5, 24.0, 25.0], [-9.0, -0.5, 6.0, 79.0], [9.0, -0.5, 6.0, 79.0], [0.0, 10.0, 38.0, 46.0], [0.0, -9.0, 64.0, 8.0], [0.0, 6.5, 46.0, 39.0], [0.0, 8.5, 42.0, 43.0, 4.8], [-16.0, -7.0, 20.0, 44.0, 4.8], [16.0, -7.0, 20.0, 44.0, 4.8], [0.0, -31.5, 32.0, 13.0, 4.8], [0.0, 11.5, 32.0, 49.0, 4.8], [0.0, -7.0, 62.0, 12.0, 4.8], [0.0, -33.0, 18.0, 16.0, 4.8], [-17.5, -9.0, 23.0, 30.0, 4.8], [17.5, -9.0, 23.0, 30.0, 4.8], [0.0, -29.5, 42.0, 9.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf02_virtual_cyber_pet_egg_clicker();

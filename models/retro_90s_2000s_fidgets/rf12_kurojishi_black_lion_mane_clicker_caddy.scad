// ============================================================================
// RF12: Kurojishi ("Black Lion" Beast Demon) Mane Clicker, MX Key & Battery Pod
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #2 — Inspired by Joe Maya's
// 6.5 m Black Lion ninja robot (Beast Demon Kurojishi), whose armored golden
// mane fires rapid-fire rounds when merged with Tobikage. Features a 12-tooth
// rotary Lion-Mane click wheel, a Cherry MX "Beast Merge" switch socket (+
// printable keycap), and 4x AA + 4x AAA C-clip battery dispenser silos.
// Real-Life Hook: Channel Kurojishi ('Black Lion') with a 12-tooth rotary lion-mane clicker, a central Cherry MX Roar key, and built-in AA/AAA battery & USB-C cord docks.
// Problem Solved: Desk batteries, charging cords, and stress relief usually require three separate gadgets cluttering your mousepad.
// How to Use at Home: Snap a clicky Cherry MX switch into the central Lion Core, load AA and AAA batteries into the rear armored silos, clip your USB-C cord into the front jaw, and rotate the 12-fang golden lion mane bezel.
// What Fits: 1× Cherry MX switch, AA & AAA batteries, USB-C charging cord & 2× 8×3 mm magnets.
// Best Spot at Home: Gaming Desk & Electronics Workbench
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Kurojishi Black Lion Parameters] */
// Armored lion chassis width in mm
lion_width = 96.0; // [82:2:128]
// Armored lion chassis depth in mm
lion_depth = 86.0; // [72:2:114]
// Calibrated AA battery silo bore diameter in mm (14.8 mm standard)
aa_bore_d = 14.8; // [14.5:0.1:15.3]
// Calibrated AAA battery silo bore diameter in mm (11.0 mm standard)
aaa_bore_d = 11.0; // [10.7:0.1:11.4]
// Standard Cherry MX 1u keyswitch center-to-center pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf12_kurojishi_black_lion_mane_clicker_caddy() {



    base_h = 6.2;
    silo_h = 20.0;
    mane_z = 14.0;
    switch_h = 16.6;
    mane_pos = [0.0, -8.0];
    sw_pos = [0.0, 24.0];
    ir_r_in = 12.4;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.8);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 1.0, 1.0);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.5);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.4;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_x = dom_adjacent_center(lion_width, pawl_hub_r, 10.4);
    rotor_pos = [rotor_x, -10.0];
    cap_pos = [rotor_x, 18.0];
    aa_xs = [-dom_edge_inset(lion_width, 0.0, 13.0), dom_edge_inset(lion_width, 0.0, 13.0)];
    aaa_xs = [-dom_edge_inset(lion_width, 0.0, 24.0), dom_edge_inset(lion_width, 0.0, 24.0)];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Obsidian Black Lion Chassis, AA/AAA Shoulder Silos, Cherry MX Merge Tower & 12-Tooth Mane Ratchet
        difference() {
            union() {
                // 1. Obsidian Black Lion Armored Torso, Battery Silo Shoulders & 360-Deg Cherry MX Switch Tower
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(lion_width, lion_depth, 12.0);

                    // Elevated Mane Turret Pedestal Floor (z = 0..14.0 mm) so Part B sits proud of the z = 20.0 mm chest deck!
                    translate([mane_pos[0], mane_pos[1], 0])
                        cylinder(h = mane_z, r = 18.6, $fn = 56);

                    // Unified Upper Armored Lion Chest & Battery Dispenser Block (z = 6.0..20.0 mm)
                    up(base_h - 0.2)
                        linear_extrude(height = silo_h - base_h + 0.2, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(lion_width - 4.0, lion_depth - 4.0, 10.0);
                                translate([mane_pos[0], mane_pos[1]])
                                    circle(r = 18.2, $fn = 56);
                            }
                }

                // 2. Kurojishi Golden 12-Tooth Internal Ratchet Ring, Split-Fork Axle & Lion Fang Reliefs
                st_color(ST_LCARS_GOLD) {
                    translate([mane_pos[0], mane_pos[1], mane_z - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.0);

                    translate([mane_pos[0], mane_pos[1], 0])
                        st_rotary_axle_post(mane_z, axle_r, 7.6, 6.0, flange_h = 0.0);

                    // Twin Sculpted Golden Lion Cheek Fang Crests
                    translate([0, 0, silo_h - 0.2])
                        linear_extrude(height = 1.8)
                            for (sx = [-1, 1])
                                translate([sx * 22.0, -32.0])
                                st_delta_2d(10.0, 14.0, 0.7);
                }

                // 3. Crimson Beast-Demon Forehead Crest around Cherry MX Switch Socket
                st_color(ST_CMD_RED)
                    translate([sw_pos[0], sw_pos[1], silo_h - 0.2])
                        linear_extrude(height = 1.6, convexity = 6)
                            difference() {
                                st_rounded_rect_2d(24.0, 24.0, 4.0);
                                square([16.0, 16.0], center = true);
                            }
            }

            // 4x Outer AA Battery C-Clip Silos + Outward Snap-In Throats (z >= base_h = 6.2 mm!)
            for (ax = aa_xs)
                for (sy = [-1, 1]) {
                    translate([ax, sy * 22.0, base_h]) {
                        cylinder(h = silo_h + 4.0, d = aa_bore_d, $fn = 36);
                        translate([sign(ax) * (aa_bore_d * 0.45), 0, -0.2])
                            linear_extrude(height = silo_h + 4.5)
                                square([aa_bore_d, aa_bore_d * 0.78], center = true);
                    }
                }

            // 4x Inner AAA Battery Silos (z >= base_h = 6.2 mm!)
            for (ax = aaa_xs)
                for (sy = [-1, 1])
                    translate([ax, sy * 8.0 + 14.0, base_h])
                        cylinder(h = silo_h + 4.0, d = aaa_bore_d, $fn = 32);

            // Calibrated Cherry MX "Beast Demon Merge" Switch Socket at Top Center
            translate([sw_pos[0], sw_pos[1], 0])
                er_cherry_mx_socket(z_start = silo_h - 13.0, depth = 13.0, plate_z = silo_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-20.0, 20.0])
                translate([mx, -8.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Kurojishi Armored Bullet-Mane Rotor Wheel (printed on Z=0!)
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

                    // 12-Lug Bullet-Mane Turret Crown (kept within r = pawl_drum_r so tangential pawls flex freely!)
                    st_color(ST_LCARS_AMBER)
                        up(3.0)
                            linear_extrude(height = 3.6, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 40);
                                    zrot_copies(n = 12)
                                        translate([pawl_drum_r - 0.2, 0])
                                            circle(d = 2.0, $fn = 12);
                                }

                    st_color(ST_CMD_RED)
                        up(6.4)
                            linear_extrude(height = 1.4, convexity = 6)
                                st_hex_2d(10.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.0 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = r_bore, $fn = 36);
                translate([0, 0, 5.8])
                    cylinder(h = 2.4, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
            }
        }

        // PART C: Printable Beveled Kurojishi Gold Cherry MX Keycap on Z=0
        translate([cap_pos[0], cap_pos[1], 0])
            st_color(ST_LCARS_GOLD)
                er_cherry_mx_keycap(17.4, 17.4, 7.6);

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([lion_width * 0.5 - 1.5, rotor_pos[1]], [rotor_pos[0] - 8.2, rotor_pos[1]], 2.2, 1.0);
            st_breakaway_sprue([lion_width * 0.5 - 1.5, cap_pos[1]], [cap_pos[0] - 7.9, cap_pos[1]], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([lion_width / 96.0, lion_depth / 86.0, aa_bore_d / 14.8, aaa_bore_d / 11.0, key_pitch / 19.05]), max([lion_width / 96.0, lion_depth / 86.0, aa_bore_d / 14.8, aaa_bore_d / 11.0, key_pitch / 19.05])], w = 127.2,
            d = 86.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 18.5, 84.0, 41.0], [0.0, -27.0, 82.0, 26.0], [-36.0, 0.0, 20.0, 68.0], [36.0, 0.0, 20.0, 68.0], [0.0, 0.0, 28.0, 82.0], [0.0, 19.5, 78.0, 43.0], [0.0, -27.5, 78.0, 27.0], [0.0, -25.5, 88.0, 23.0], [0.0, 17.5, 88.0, 39.0], [0.0, 18.5, 32.0, 45.0], [0.0, -26.5, 32.0, 29.0], [0.0, 19.0, 82.0, 42.0], [0.0, 17.0, 90.0, 38.0], [-34.5, -24.0, 21.0, 24.0], [34.5, -24.0, 21.0, 24.0], [0.0, -26.5, 84.0, 25.0], [0.0, -35.0, 76.0, 8.0, 18.0], [0.0, 36.5, 76.0, 5.0, 18.0], [-38.0, 0.0, 12.0, 26.0, 18.0], [38.0, 0.0, 12.0, 26.0, 18.0], [-12.5, 24.5, 7.0, 29.0, 18.0], [12.5, 24.5, 7.0, 29.0, 18.0], [0.0, -33.5, 56.0, 11.0, 18.0], [-22.5, -26.5, 7.0, 25.0, 18.0], [22.5, -26.5, 7.0, 25.0, 18.0], [-25.5, 33.5, 33.0, 5.0, 18.0], [-28.5, -7.0, 5.0, 12.0, 14.0], [28.5, -7.0, 5.0, 12.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf12_kurojishi_black_lion_mane_clicker_caddy();

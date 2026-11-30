// ============================================================================
// RF15: Tobikage vs. Zerokage ("Null Shadow") Prophecy Duel Dials & AirTag Pod
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #5 — Inspired by the Ladorian
// Ninja Prophecy and rivalry between Joe Maya's Tobikage (Cybertron) and
// General Icelander's Zerokage (Null Shadow), whose reciprocal power levels
// unite in the secret chamber of Xenos 5 to emit the Great Light. Features
// twin 12-tooth Tobikage & Zerokage rotary click dials and an AirTag cradle.
// Real-Life Hook: Pit Tobikage against his dark rival Zerokage on twin interlocking click-ratchet duel dials—with a hidden Apple AirTag & coin vault inside the prophecy pedestal.
// Problem Solved: Desktop fidgets rarely let you spin two counter-rotating dials at once or hide a tracker/spare key.
// How to Use at Home: Snap both the crimson Tobikage and violet Zerokage shuriken dials onto the twin split-fork axles and press an Apple AirTag into the 3-claw central pocket. Spin both dials simultaneously with your thumbs for dual-tone ASMR clicking.
// What Fits: 1× Apple AirTag (31.9 mm), coins/earbuds & 2× 8×3 mm underside magnets.
// Best Spot at Home: EDC Valet Tray, Anime Shelf & Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Prophecy Duel Fidget Parameters] */
// Forbidden chamber altar width in mm
altar_width = 108.0; // [92:2:142]
// Forbidden chamber altar depth in mm
altar_depth = 76.0; // [62:2:104]
// Calibrated Apple AirTag snap cavity diameter in mm (31.9 mm nominal + clearance)
airtag_d = 32.35; // [32.0:0.05:32.8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf15_zerokage_vs_tobikage_prophecy_duel_gyro() {



    base_h = 6.2;
    dial_xs = [-dom_edge_inset(altar_width, 0.0, 21.0), dom_edge_inset(altar_width, 0.0, 21.0)];
    dial_y = 4.0;
    tag_pos = [0.0, -10.0];
    ir_r_in = 11.5;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.7);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 1.0, 0.98);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.4;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_y = dom_adjacent_center(altar_depth, pawl_hub_r, 9.2);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Xenos-5 Forbidden Prophecy Chamber Base, Twin Tobikage/Zerokage Ratchets & AirTag Claw Cradle
        difference() {
            union() {
                // 1. Matte Charcoal Ladorian Forbidden Chamber Plinth & Central Great-Light AirTag Ring
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(altar_width, altar_depth, 14.0);

                    // Central Snap-In Apple AirTag Retaining Wall Ring (z = 6.0..12.8 mm)
                    translate([tag_pos[0], tag_pos[1], base_h - 0.2])
                        cylinder(h = 6.8, d = airtag_d + 6.4, $fn = 64);
                }

                // 2. Left Tobikage (Crimson Red) & Right Zerokage (Dark Violet) 12-Tooth Internal Ratchet Rings
                st_color(ST_CMD_RED)
                    translate([dial_xs[0], dial_y, base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.0);

                st_color(ST_LCARS_VIOLET)
                    translate([dial_xs[1], dial_y, base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.0);

                // 3. Ladorian Gold Twin Split-Fork Snap Axle Posts, Prophecy Crest & 3 AirTag Snap Lips
                st_color(ST_LCARS_GOLD) {
                    for (dx = dial_xs)
                        translate([dx, dial_y, 0])
                            st_rotary_axle_post(base_h, axle_r, 6.8, 6.0, flange_h = 1.2);

                    // Upper Great-Light Ladorian Star Crest between the Twin Dials
                    translate([0, 23.0, base_h - 0.2])
                        linear_extrude(height = 2.2)
                            st_delta_2d(16.0, 18.0, 0.8);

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

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-22.0, 22.0])
                translate([mx, -10.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B & PART C: Twin Reciprocal Tobikage (Left) & Zerokage (Right) 12-Tooth Click Wheels on Z=0
        for (i = [0, 1])
            translate([dial_xs[i], rotor_y, 0]) {
                difference() {
                    union() {
                        st_color(ST_LCARS_GOLD)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = pawl_hub_r, $fn = 40);
                                    zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(pawl_arm, 1.45, 0.98, 1.0);
                                }

                        st_color(ST_STAR_SILVER)
                            up(3.0)
                                linear_extrude(height = 3.2, convexity = 8)
                                    union() {
                                        circle(r = pawl_drum_r, $fn = 40);
                                        zrot_copies(n = 12)
                                            translate([pawl_drum_r - 0.2, 0])
                                                circle(d = 1.8, $fn = 12);
                                    }

                        // Reciprocal Great-Light Energy Pointer Crest (Crimson for Tobikage, Violet for Zerokage)
                        st_color((i == 0) ? ST_CMD_RED : ST_LCARS_VIOLET)
                            up(6.0)
                                linear_extrude(height = 1.4, convexity = 6)
                                    st_delta_2d(7.5, 9.5, 0.5);
                    }

                    translate([0, 0, -0.2])
                        cylinder(h = 1.6, r1 = 6.0 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                    translate([0, 0, -0.5])
                        cylinder(h = 10.0, r = r_bore, $fn = 36);
                    translate([0, 0, 5.4])
                        cylinder(h = 2.4, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
                }
            }

        // First-Layer Z=0 Breakaway Print Sprues connecting Both Prophecy Dials
        st_color(ST_HULL_GREY)
            for (dx = dial_xs)
                st_breakaway_sprue([dx, dom_sprue_anchor(altar_depth * 0.5)], [dx, dom_sprue_target(rotor_y, pawl_hub_r, 1.0, 0.4)], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([altar_width / 108.0, altar_depth / 76.0, airtag_d / 32.35]), max([altar_width / 108.0, altar_depth / 76.0, airtag_d / 32.35])], w = 108.0,
            d = 103.1,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 15.0, 94.0, 38.0], [0.0, -26.0, 86.0, 20.0], [-40.0, 0.0, 24.0, 54.0], [40.0, 0.0, 24.0, 54.0], [0.0, 0.0, 32.0, 72.0], [0.0, 16.0, 86.0, 40.0], [0.0, -24.5, 96.0, 17.0], [0.0, 13.5, 100.0, 35.0], [0.0, -23.5, 100.0, 15.0], [0.0, -25.5, 90.0, 19.0], [0.0, 15.0, 36.0, 42.0], [0.0, -25.0, 36.0, 22.0], [0.0, 14.5, 96.0, 37.0], [0.0, 15.5, 90.0, 39.0], [0.0, 12.5, 102.0, 33.0], [-36.5, -24.0, 21.0, 20.0], [0.0, 15.0, 94.0, 38.0, 4.8], [0.0, -26.0, 86.0, 20.0, 4.8], [-40.0, 0.0, 24.0, 54.0, 4.8], [40.0, 0.0, 24.0, 54.0, 4.8], [0.0, 0.0, 32.0, 72.0, 4.8], [0.0, 16.0, 86.0, 40.0, 4.8], [0.0, -24.5, 96.0, 17.0, 4.8], [0.0, 13.5, 100.0, 35.0, 4.8], [0.0, -23.5, 100.0, 15.0, 4.8], [0.0, -25.5, 90.0, 19.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf15_zerokage_vs_tobikage_prophecy_duel_gyro();

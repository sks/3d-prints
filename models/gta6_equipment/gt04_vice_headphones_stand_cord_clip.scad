// ============================================================================
// GT04: Vice Beats Over-Ear Headphone Hanger, USB-C Cord Jaw & DJ Jog Dial
// ============================================================================
// GTA 6 Equipment #4 (Bought at 15 Electronics Stores across Vice City &
// Leonida). Wall- or desk-mounted over-ear headphone hanger featuring a wide
// contoured headband saddle, 3 front-to-back pass-through compliant USB-C cord
// jaws, straight-bridged rear wall-screw keyholes, and a 16-tooth rotary DJ
// vinyl earcup jog wheel with tangential J-loop click pawls.
// Real-Life Hook: Hang your over-ear gaming headphones on a contoured Vice Beats wall/desk hanger, lock the charging cord in the front jaw, and spin the 16-tooth DJ jog dial.
// Problem Solved: Tossing expensive headphones onto your desk scuffs the earcups and tangles the charging cable around your keyboard.
// How to Use at Home: Mount the contoured headband saddle on your wall (via the rear T-slot keyhole) or keep it on your desk edge, clip your USB-C charging cable into the open-throat pinch jaw, and spin the clicky 16-tooth DJ platter wheel.
// What Fits: Over-ear headphones/headset, USB-C charging cord, #8 wall screw & 2× 8×3 mm magnets.
// Best Spot at Home: Gaming Setup Wall, Studio Desk & Monitor Side
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Headphone Hanger Parameters] */
// Backplate width in mm
hanger_width = 96.0; // [74:2:132]
// Backplate height/depth in mm
hanger_depth = 84.0; // [64:2:116]
// Headband cradle projection height in mm
cradle_h = 34.0; // [24:2:48]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt04_vice_headphones_stand_cord_clip() {


    base_h = 7.6;
    dial_pos = [0.0, 12.0];
    dial_r = 21.0;
    rotor_pos = [dom_adjacent_center(hanger_width, dial_r, DOM_MARGIN_PART_GAP), 12.0];
    jaw_x = dom_edge_inset(hanger_width, 0.0, 12.0);
    jaw_y = -dom_edge_inset(hanger_depth, 0.0, 22.0);
    kx_off = dom_edge_inset(hanger_width, 0.0, 20.0);
    ky_off = dom_edge_inset(hanger_depth, 0.0, 20.0);
    cradle_y = -dom_edge_inset(hanger_depth, 0.0, 18.0);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Headphone Backplate, Contoured Headband Cradle, 3 Cord Jaws & 16-Tooth DJ Ratchet Ring
        difference() {
            union() {
                // 1. Matte Charcoal Headphone Silhouette Backplate & Raised Headband Saddle Arch
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(hanger_width, hanger_depth, 14.0);
                            // Sculpted headphone headband arch crown at +Y
                            translate([0, 10.0])
                                circle(r = 38.0, $fn = 64);
                        }

                    // Contoured Lower Over-Ear Headphone Cradle Hook & Upturned Retaining Lip at -Y
                    translate([0, cradle_y, base_h - 0.2])
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(min(58.0, hanger_width - 20.0), 16.0, 6.0);
                            up(cradle_h - base_h - 6.0)
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(min(50.0, hanger_width - 24.0), 13.0, 5.0);
                        }
                    // Upturned front headphone anti-slip retention pommel
                    translate([0, cradle_y - 2.5, cradle_h - 6.5])
                        linear_extrude(height = 6.5, convexity = 6)
                            st_rounded_rect_2d(min(52.0, hanger_width - 22.0), 10.0, 4.0);
                }

                // 2. Ocean Beach Cyan Synthwave Equalizer Spectrum Bars & 16-Tooth Internal Ratchet Ring
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(17.5, 13.5, 16, 1.0);

                    // Left & Right Vice Radio EQ Bars
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.2)
                            for (sx = [-1, 1])
                                for (i = [0 : 2])
                                    translate([sx * (min(28.0, hanger_width * 0.5 - 20.0) + i * 6.0), 8.0 - i * 3.0])
                                    st_lcars_pill_2d(4.0, 18.0 - i * 3.5);
                }

                // 3. Leonida Gold Headband Trim Arch & Split-Fork Rotary Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.6, 6.8, 6.4, flange_h = 1.4);

                    translate([0, cradle_y - 2.5, cradle_h - 0.2])
                        linear_extrude(height = 1.8)
                            st_rounded_rect_2d(min(44.0, hanger_width - 28.0), 6.5, 2.5);
                }
            }

            // 3 Front-to-Back Compliant USB-C Charging Cord Jaws at Bottom Left & Right Flanks
            translate([0, 0, 2.8])
                linear_extrude(height = base_h + 4.0, convexity = 6)
                    for (cx = [-jaw_x, jaw_x])
                        translate([cx, jaw_y])
                        st_pass_through_cable_jaw_2d(min(36.0, hanger_depth * 0.45), cable_slot_d, 0.78);

            // 2 Straight-Bridged Rear Wall-Screw Keyholes (strictly disjoint from magnets & 3M pocket!)
            for (kx = [-kx_off, kx_off])
                translate([kx, ky_off, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // Central Renter-Friendly 3M Command-Strip Recess (x = 0, y = -2.0 -> disjoint from keyholes!)
            translate([0, -2.0, 0])
                er_command_strip_recess(17.0, 36.0, 1.0);

            // 2x Underside 8x3 mm Magnet Pockets (x = ±20.0, y = cradle_y -> under 34 mm tall cradle!)
            for (mx = [-min(20.0, jaw_x - 8.0), min(20.0, jaw_x - 8.0)])
                translate([mx, cradle_y, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 16-Tooth Vinyl DJ Earcup Jog Wheel (printed on Z=0, snaps onto center axle!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 9.8, $fn = 44);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(12.2, 1.5, 1.05, 1.1);
                            }

                    // Upper Vinyl Turntable Platter Disc with Finger Jog Dimple
                    st_color(ST_HULL_DARK)
                        up(3.0)
                            cylinder(h = 2.8, r = dial_r, $fn = 64);

                    st_color(ST_CMD_RED)
                        up(5.6)
                            linear_extrude(height = 1.6, convexity = 8)
                                union() {
                                    difference() {
                                        circle(r = dial_r - 2.0, $fn = 64);
                                        circle(r = dial_r - 5.5, $fn = 56);
                                    }
                                    translate([0, dial_r - 8.5])
                                        circle(d = 5.5, $fn = 24);
                                }
                }

                // Snap-fit axle bore with 45-deg counterbore
                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.7, r2 = 4.85, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.85, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([hanger_width * 0.5 - 1.5, dial_pos[1]], [rotor_pos[0] - 9.5, rotor_pos[1]], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hanger_width / 96.0, hanger_depth / 84.0, cradle_h / 34.0, cable_slot_d / 4.4]), max([hanger_width / 96.0, hanger_depth / 84.0, cradle_h / 34.0, cable_slot_d / 4.4])], w = 146.0,
            d = 92.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 29.0, 40.0, 22.0], [-21.5, -0.5, 21.0, 33.0], [21.5, -0.5, 21.0, 33.0], [0.0, -35.0, 60.0, 10.0], [-43.0, 7.0, 6.0, 48.0], [43.0, 7.0, 6.0, 48.0], [0.0, -31.0, 28.0, 18.0], [0.0, 38.0, 74.0, 4.0], [-39.5, 18.5, 7.0, 35.0], [39.5, 18.5, 7.0, 35.0], [0.0, 31.0, 26.0, 26.0], [-44.0, 0.0, 4.0, 62.0], [44.0, 0.0, 4.0, 62.0], [-28.0, -12.0, 4.0, 56.0], [28.0, -12.0, 4.0, 56.0], [-39.5, 9.5, 13.0, 17.0], [0.0, -26.5, 28.0, 5.0, 32.0], [0.0, 29.0, 40.0, 22.0, 6.0], [-21.5, -0.5, 21.0, 33.0, 6.0], [21.5, -0.5, 21.0, 33.0, 6.0], [0.0, -35.0, 60.0, 10.0, 6.0], [-43.0, 7.0, 6.0, 48.0, 6.0], [43.0, 7.0, 6.0, 48.0, 6.0], [-39.0, 19.0, 6.0, 36.0, 6.0], [39.0, 19.0, 6.0, 36.0, 6.0], [0.0, 31.0, 26.0, 26.0, 6.0], [-36.0, -19.5, 6.0, 39.0, 1.7], [36.0, -19.5, 6.0, 39.0, 1.7], [-36.0, -26.0, 10.0, 16.0, 1.7], [36.0, -26.0, 10.0, 16.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt04_vice_headphones_stand_cord_clip();

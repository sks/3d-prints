// ============================================================================
// GT17: Ammu-Nation Heist Mask PS5 DualSense Controller Dock & Wanted Dial
// ============================================================================
// GTA 6 PS5 & Game Room Utility #17 (inspired by Equipment #6 Heist Masks &
// #11 Key Cloner). Ergonomic desktop PS5 DualSense wireless controller stand
// featuring twin contoured grip-horn cradles (110 mm spacing), a central
// angled chassis backrest with USB-C charging cable pass-through, rear storage
// wells for 2x spare thumbstick grip caps (23.0 mm), and a 12-tooth rotary
// "Wanted Level / Squad Status" clicky star wheel.
// Real-Life Hook: Give your PS5 DualSense controller a rock-solid heist-mask throne on your TV console—with a rear USB-C cable clip and a 12-stop Wanted Level dial.
// Problem Solved: PS5 DualSense controllers left on the sofa get sat on, develop stick drift from drops, or have nowhere to park their charging cable.
// How to Use at Home: Set your PS5 DualSense controller onto the contoured handle cradles and ergonomic backstop, clip your USB-C charging cable into the rear pass-through jaw so it's always ready to plug in, and click the 5-Star Wanted Level wheel.
// What Fits: Sony PS5 DualSense (or Xbox) wireless controller, USB-C charging cable & 2× 8×3 mm magnets.
// Best Spot at Home: PS5 TV Media Console & Gaming Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 DualSense Dock Parameters] */
// Overall controller dock width in mm (146 mm supports DualSense 110 mm horn span)
dock_width = 146.0; // [128:2:180]
// Overall controller dock depth in mm
dock_depth = 86.0; // [72:2:112]
// Twin DualSense grip-horn center-to-center spacing in mm (110 mm standard)
horn_pitch = 110.0; // [96:2:124]
// Spare thumbstick cap storage well diameter in mm
cap_well_d = 23.0; // [20.0:0.5:26.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt17_dualsense_heist_mask_controller_dock() {


    base_h = 3.8;
    mag_boss_h = 5.8;
    dial_pos = [0.0, -dock_depth * 0.5 + 20.0];
    rotor_pos = [dock_width * 0.5 + 18.0, -dock_depth * 0.5 + 20.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: PS5 DualSense Controller Cradle, Twin Horn Saddles, Thumbstick Cap Wells & 12T Wanted Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Low-Poly Heist Mask Base, Twin DualSense Horn Cradles & Angled Backrest
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_chamfer_rect_2d(dock_width, dock_depth, 12.0);

                    // Localized 5.8 mm septum bosses strictly over the 2 underside 8x3 mm magnets
                    for (mx = [-44.0, 44.0])
                        translate([mx, -6.0, 0])
                            cylinder(h = mag_boss_h, d = 16.0, $fn = 36);

                    // Twin Contoured PS5 DualSense Grip-Horn Cradle Pillars at x = +-55.0 mm (slimmed 30 x 36 mm)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 22.0, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * (horn_pitch * 0.5), -6.0])
                                st_rounded_rect_2d(30.0, 36.0, 8.0);

                    // Central Angled DualSense Touchpad / Chassis Backrest Pylon (with open 45-deg relief arch below)
                    translate([0, 4.0, base_h - 0.2])
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(54.0, 28.0, 6.0);
                            translate([0, 14.0, 42.0])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(48.0, 14.0, 5.0);
                        }

                    // Rear Spare Thumbstick Cap / KontrolFreek Storage Bosses at y = +24.0 (thin 1.8 mm hoop walls!)
                    for (sx = [-1, 1])
                        translate([sx * 44.0, 24.0, base_h - 0.2])
                            cylinder(h = 12.0, d = cap_well_d + 3.6, $fn = 44);
                }

                // 2. PlayStation / Vice Ocean Cyan Horn Rim Trim & 12-Tooth Internal Ratchet Ring
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(14.5, 10.8, 12, 1.0);

                    translate([0, 0, base_h + 21.6])
                        linear_extrude(height = 2.0)
                            for (sx = [-1, 1])
                                translate([sx * (horn_pitch * 0.5), 11.0])
                                st_rounded_rect_2d(28.0, 8.0, 3.0);
                }

                // 3. Leonida Gold 5-Star Wanted Level Crest on Backrest Crown & Split-Fork Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.4, 6.0, flange_h = 1.4);

                    for (ix = [-18.0 : 9.0 : 18.0])
                        translate([ix, 18.0, base_h + 43.6])
                            cylinder(h = 1.8, d = 6.5, $fn = 5);
                }
            }

            // Twin Contoured U-Shaped Saddles for PS5 DualSense Left & Right Grip Horns (z >= 10.0 mm!)
            for (sx = [-1, 1])
                translate([sx * (horn_pitch * 0.5), -6.0, base_h + 21.0])
                    rotate([78, 0, 0])
                        cylinder(h = 52.0, d = 26.0, center = true, $fn = 44);

            // Self-Supporting 45-Deg Open Relief Arch through Central Backrest Pylon (0.0 mm^2 steep overhang!)
            translate([0, 8.0, base_h])
                rotate([90, 0, 0])
                    linear_extrude(height = 40.0, center = true, convexity = 4)
                        polygon([
                            [-14.0,  0.0],
                            [ 14.0,  0.0],
                            [ 14.0,  6.0],
                            [  0.0, 20.0],
                            [-14.0,  6.0]
                        ]);

            // Central USB-C Charging Cable Routing Trench Through Backrest Crown
            translate([0, 14.0, base_h + 16.0])
                linear_extrude(height = 36.0)
                    st_rounded_rect_2d(14.0, 28.0, 4.0);

            // 2x Rear Spare Thumbstick Grip Cap Wells (d = 23.0 mm, floor at z = 6.2 mm!)
            for (sx = [-1, 1])
                translate([sx * 44.0, 24.0, base_h])
                    cylinder(h = 16.0, d = cap_well_d, $fn = 44);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            for (mx = [-44.0, 44.0])
                translate([mx, -6.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth "Wanted Level / Squad Status" Rotary Dial (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.4, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(9.2, 1.5, 1.0, 1.0);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.2, r = 7.2, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.5, 6.0])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.4, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([dock_width * 0.5 - 1.5, dial_pos[1]], [rotor_pos[0] - 7.0, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_width / 146.0, dock_depth / 86.0, horn_pitch / 110.0, cap_well_d / 23.0]), max([dock_width / 146.0, dock_depth / 86.0, horn_pitch / 110.0, cap_well_d / 23.0])], w = 174.2,
            d = 86.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 76.0, 82.0], [0.0, 16.0, 140.0, 32.0], [0.0, -25.0, 128.0, 26.0], [0.0, 20.5, 122.0, 41.0], [-60.5, 0.0, 21.0, 62.0], [60.5, 0.0, 21.0, 62.0], [0.0, -26.5, 122.0, 29.0], [0.0, 18.5, 130.0, 37.0], [0.0, -23.5, 134.0, 23.0], [0.0, 17.5, 134.0, 35.0], [0.0, 19.5, 126.0, 39.0], [0.0, 19.5, 80.0, 43.0], [0.0, -22.5, 138.0, 21.0], [0.0, -25.5, 80.0, 31.0], [0.0, 17.0, 136.0, 34.0], [0.0, -26.0, 124.0, 28.0], [-19.0, 11.5, 6.0, 9.0, 32.0], [19.0, 11.5, 6.0, 9.0, 32.0], [-19.5, 11.5, 7.0, 7.0, 32.0], [19.5, 11.5, 7.0, 7.0, 32.0], [-18.5, 11.0, 5.0, 10.0, 32.0], [18.5, 11.0, 5.0, 10.0, 32.0], [-19.0, 2.0, 6.0, 6.0, 18.0], [19.0, 2.0, 6.0, 6.0, 18.0], [-19.5, 2.5, 7.0, 5.0, 18.0], [19.5, 2.5, 7.0, 5.0, 18.0], [-58.0, -14.5, 16.0, 13.0, 10.5], [58.5, -8.0, 17.0, 24.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt17_dualsense_heist_mask_controller_dock();

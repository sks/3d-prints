// ============================================================================
// RF08: 90s Platformer Mystery Question Block Coin Spinner & Battery Caddy
// ============================================================================
// Classic 90s Platformer Floating Golden Mystery Power-Up Block Fidget & AA/AAA
// Battery Dispenser. Features a 12-tooth rotary spinning Gold Coin / Star Burst
// top medallion, a front compliant S-spring "?" bump button, 4 corner rivets,
// and 4x AA + 4x AAA snap-in C-clip battery dispenser silos.
// Real-Life Hook: Tap the iconic floating Question Block for a coin-spin ratchet click—while storing fresh AA and AAA batteries inside for your wireless mouse and controllers.
// Problem Solved: Wireless controllers and mice always run out of battery mid-game when spare AA/AAAs are buried in a kitchen drawer.
// How to Use at Home: Slide fresh AA and AAA batteries into the compliant side C-clip silos of the brick block and spin the top gold coin medallion on its 12-tooth ratchet axle whenever you score a win.
// What Fits: AA batteries, AAA batteries, 1× Cherry MX switch & 2× 8×3 mm magnets.
// Best Spot at Home: Game Room Desk, TV Console & Retro Display Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Mystery Power Block Parameters] */
// Square mystery block span width in mm
block_span = 82.0; // [68:2:110]
// Block silo wall height in mm
block_h = 24.0; // [18:2:36]
// Calibrated AA battery silo bore diameter in mm (14.8 mm standard)
aa_bore_d = 14.8; // [14.5:0.1:15.3]
// Calibrated AAA battery silo bore diameter in mm (11.0 mm standard)
aaa_bore_d = 11.0; // [10.7:0.1:11.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf08_power_question_block_clicker_vault() {



    base_h = 6.2;
    r_coin = 22.0;
    rotor_cx = dom_adjacent_center(block_span, r_coin, DOM_MARGIN_PART_GAP);
    aa_xs = [-dom_edge_inset(block_span, 0.0, 11.0), dom_edge_inset(block_span, 0.0, 11.0)];
    aaa_xs = [-dom_edge_inset(block_span, 0.0, 14.0), dom_edge_inset(block_span, 0.0, 14.0)];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Riveted Golden Mystery Block, AA/AAA C-Clip Silos, S-Spring "?" Button & 12-Tooth Ratchet
        difference() {
            union() {
                // 1. Golden Amber Mystery Block Chassis, 4 Corner Rivets & AA/AAA Battery C-Clip Silos
                st_color(ST_LCARS_GOLD) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(block_span, block_span, 10.0);

                    // Unified Platformer Question-Block Upper Body housing AA & AAA C-Clip Silos
                    up(base_h - 0.2)
                        linear_extrude(height = block_h - base_h + 0.2, convexity = 8)
                            st_rounded_rect_2d(block_span - 4.0, block_span - 4.0, 8.0);

                    // 4 Classic Platformer Block Corner Rivet Bosses on Top Deck
                    for (sx = [-1, 1])
                        for (sy = [-1, 1])
                            translate([sx * (block_span * 0.5 - 7.5), sy * (block_span * 0.5 - 7.5), block_h - 0.2])
                                cylinder(h = 2.0, d1 = 6.4, d2 = 5.0, $fn = 24);
                }

                // 2. Pearl Silver Front Compliant S-Spring "?" Mystery Bump Button
                st_color(ST_STAR_SILVER)
                    translate([0, -28.0, base_h - 0.2])
                        linear_extrude(height = block_h - base_h + 0.2, convexity = 8)
                            union() {
                                st_s_spring_2d(18.0, 3.6, 1.5);
                                st_rounded_rect_2d(9.0, 9.0, 2.2);
                            }

                // 3. Solar Amber 12-Tooth External Ratchet Gear & Split-Fork Axle Post on Center Pedestal
                st_color(ST_LCARS_AMBER) {
                    up(block_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 12, 0.85);

                    st_rotary_axle_post(block_h, 4.6, 8.2, 6.0, flange_h = 0.0);
                }
            }

            // 2x Rear AA Battery Bores + Side Snap Throats & Flexure Relief Slit
            for (ax = aa_xs) {
                translate([ax, block_span * 0.5 - 11.5, base_h]) {
                    cylinder(h = block_h + 4.0, d = aa_bore_d, $fn = 36);
                    translate([0, aa_bore_d * 0.45, -0.2])
                        linear_extrude(height = block_h + 4.5)
                            square([aa_bore_d * 0.78, aa_bore_d], center = true);
                }
            }
            // 2x Side AA Battery Bores + Outward Snap Throats
            for (sx = [-1, 1]) {
                translate([sx * 28.0, 0.0, base_h]) {
                    cylinder(h = block_h + 4.0, d = aa_bore_d, $fn = 36);
                    translate([sx * (aa_bore_d * 0.45), 0, -0.2])
                        linear_extrude(height = block_h + 4.5)
                            square([aa_bore_d, aa_bore_d * 0.78], center = true);
                }
            }

            // 4x Inner AAA Battery Bores (z >= base_h = 6.2 mm!)
            for (ax = aaa_xs)
                for (sy = [-1, 1])
                    translate([ax, sy * 13.5, base_h])
                        cylinder(h = block_h + 4.0, d = aaa_bore_d, $fn = 32);

            // Open Deflection Pocket around Front S-Spring "?" Button (z >= base_h)
            translate([0, -28.0, base_h])
                linear_extrude(height = block_h + 4.0)
                    difference() {
                        st_rounded_rect_2d(16.0, 11.2, 2.5);
                        st_s_spring_2d(18.4, 3.6, 1.7);
                        st_rounded_rect_2d(9.2, 9.2, 2.2);
                    }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-11.0, 11.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Spinning Gold Coin & "?" Emblem Medallion (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD) {
                        cylinder(h = 5.4, r = r_coin, $fn = 64);
                        up(5.2)
                            cylinder(h = 3.2, r1 = 12.5, r2 = 8.8, $fn = 48);
                    }

                    // Reusable 4-Crest Circular Harmonic Power-Up Coin Wave Ring & Star-Burst Rays on Top Face
                    st_circular_wave_track_3d(
                        r_in = 14.0,
                        r_out = r_coin - 1.8,
                        base_z = 5.2,
                        low_h = 0.6,
                        lift_h = 3.4,
                        lobes = 4,
                        phase_deg = 90.0,
                        track_color = ST_STAR_SILVER,
                        crest_color = ST_LCARS_AMBER
                    );
                }

                // Underside 45-deg self-supporting ratchet socket + 3 compliant flexure relief slits
                st_rotary_ratchet_socket(
                    r_pitch = 7.8,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.6,
                    axle_clear = 0.25,
                    total_h = 8.4
                );
            }

            // 3 Inward Compliant Detent Nubs added OUTSIDE difference()
            st_color(ST_LCARS_AMBER)
                st_rotary_ratchet_nubs(
                    r_pitch = 7.8,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([block_span * 0.5 - 1.5, 0], [rotor_cx - r_coin + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([block_span / 82.0, block_h / 24.0, aa_bore_d / 14.8, aaa_bore_d / 11.0]), max([block_span / 82.0, block_h / 24.0, aa_bore_d / 14.8, aaa_bore_d / 11.0])], w = 186.0,
            d = 82.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_LCARS_GOLD,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -22.0, 70.0, 32.0], [0.0, 22.0, 70.0, 32.0], [-28.0, 0.0, 22.0, 66.0], [28.0, 0.0, 22.0, 66.0], [0.0, 0.0, 10.0, 78.0], [0.0, -22.5, 66.0, 33.0], [0.0, 22.5, 66.0, 33.0], [0.0, -21.0, 74.0, 30.0], [0.0, 21.0, 74.0, 30.0], [0.0, -22.0, 16.0, 34.0], [0.0, 22.0, 16.0, 34.0], [0.0, -20.5, 76.0, 29.0], [0.0, 20.5, 76.0, 29.0], [-25.0, -21.0, 22.0, 32.0], [25.0, -21.0, 22.0, 32.0], [-25.0, 21.0, 22.0, 32.0], [0.0, 21.5, 22.0, 31.0, 18.0], [-22.5, -28.5, 25.0, 15.0, 18.0], [22.5, -28.5, 25.0, 15.0, 18.0], [0.0, -13.0, 22.0, 14.0, 18.0], [-34.0, 21.0, 6.0, 24.0, 18.0], [34.0, 21.0, 6.0, 24.0, 18.0], [-32.0, -21.0, 10.0, 24.0, 18.0], [32.0, -21.0, 10.0, 24.0, 18.0], [0.0, 8.5, 10.0, 57.0, 18.0], [0.0, 27.5, 26.0, 19.0, 18.0], [56.0, 0.0, 6.0, 20.0, 1.7], [75.5, -15.0, 11.0, 6.0, 1.7], [75.5, 15.0, 11.0, 6.0, 1.7], [88.5, 0.0, 5.0, 10.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf08_power_question_block_clicker_vault();

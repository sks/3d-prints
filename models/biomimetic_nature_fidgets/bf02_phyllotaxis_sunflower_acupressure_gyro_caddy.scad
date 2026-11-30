// ============================================================================
// BF02: Vogel Phyllotaxis Sunflower Acupressure Gyro, Pen & SD Media Caddy
// ============================================================================
// Biomimetic desk caddy and tactile acupressure rotary fidget celebrating H.
// Vogel's 1979 mathematical model of sunflower capitulum phyllotaxis
// (theta_n = n * 137.507764 deg, r_n = c * sqrt(n)) and the Johan Gielis 12-petal
// botanical superformula. Combines a 21-dome golden-spiral acupressure click
// rotor on a 12-tooth rotary ratchet, a 13-well Fibonacci micro-part / seed
// sorting basin, a calibrated vertical pen/stylus silo (13.5 mm), and a 2x SD
// + 2x MicroSD card bank.
// Real-Life Hook: Massage your thumb across a 21-dome Fibonacci golden-spiral sunflower click wheel while organizing pens, SD/MicroSD cards, and micro-screws on your desk.
// Problem Solved: Loose SD cards, stylus pens, and tiny M2/M3 screws clutter the workspace, while smooth plastic spinners offer no tactile sensory feedback.
// How to Use at Home: Snip the Z=0 breakaway sprue and snap the 12-petal Gielis sunflower rotor onto the left ratchet axle. Roll your thumb over the 21 golden-angle acupressure domes as you spin the 12-stop click wheel, drop M2.5 screws or seeds into the 13-well phyllotaxis dish, and park your pen and SD/MicroSD cards in the rear botanical silos.
// What Fits: 1× standard pen/marker/stylus (up to 13.2 mm OD), 2× Full-Size SD cards, 2× MicroSD cards, micro-fasteners & 2× 8×3 mm magnets.
// Best Spot at Home: Study Desk, Photography Workstation & Electronics Bench
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Phyllotaxis Sunflower Caddy Parameters] */
// Overall botanical caddy width in mm
caddy_w = 122.0; // [104.0:2.0:160.0]
// Overall botanical caddy depth in mm
caddy_d = 66.0; // [54.0:2.0:92.0]
// Calibrated pen / stylus vertical silo bore diameter in mm
pen_bore_d = 13.5; // [11.5:0.1:15.0]
// Sunflower Gielis superformula rotor radius in mm
wheel_r = 18.5; // [15.5:0.5:24.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
base_h   = 5.8;
dial_x   = -32.0;
dial_y   = -4.0;
dish_x   = 10.0;
dish_y   = -6.0;
pen_x    = 40.0;
pen_y    = 12.0;
sd_x     = -8.0;
sd_y     = 20.0;
rotor_cx = caddy_w * 0.5 + wheel_r + 8.0;

module bf02_phyllotaxis_sunflower_acupressure_gyro_caddy() {

    vit_assert_range(pen_bore_d, "pen_silo", "pen_bore_d");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: Botanical Plinth, 13-Well Phyllotaxis Basin, Pen Silo & SD/MicroSD Bank
                difference() {
                    union() {
                        // 1. Deep Hull Charcoal Botanical Workbench Plinth with Gielis Corolla Left Lobe
                        dom_theme_color("surface")
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    dom_rounded_rect_2d(caddy_w, caddy_d, 10.0);
                                    translate([dial_x, dial_y])
                                        dom_superformula_2d(r = 26.0, m = 12, n1 = 1.8, n2 = 1.6, n3 = 1.8, steps = 72);
                                }

                        // 2. Botanical Olive Pen Silo Tower (1.70 mm Arachne curved hoop wall per Rule 8.1), SD Card Block & 13-Well Fibonacci Dish Rim
                        dom_theme_color("surface_alt") {
                            // Vertical Pen / Stylus Silo Tower at (+40, +12)
                            translate([pen_x, pen_y, base_h - 0.2])
                                cylinder(h = 32.0, d = pen_bore_d + 3.4, $fn = 44);

                            // Rear 2x Full-Size SD + 2x MicroSD Media Block at (-8, +20)
                            translate([sd_x, sd_y, base_h - 0.2])
                                linear_extrude(height = 13.5, convexity = 6)
                                    dom_rounded_rect_2d(29.5, 20.0, 3.6);

                            // 12-Petal Gielis Superformula Fibonacci Sorting Basin Rim at (+10, -6)
                            translate([dish_x, dish_y, base_h - 0.2])
                                linear_extrude(height = 4.6, convexity = 8)
                                    union() {
                                        circle(r = 17.0, $fn = 48);
                                        dom_superformula_2d(r = 18.2, m = 12, n1 = 1.8, n2 = 1.5, n3 = 1.9, steps = 72);
                                    }
                        }

                        // 3. Golden Highlight Corolla Bezel around Rotary Dial & Pen Silo Crown
                        dom_theme_color("highlight") {
                            translate([dial_x, dial_y, base_h - 0.2])
                                linear_extrude(height = 1.6, convexity = 8)
                                    dom_superformula_ring_2d(r = 24.5, wall = 3.2, m = 12, n1 = 1.7, n2 = 1.5, n3 = 1.9, steps = 72);

                            translate([pen_x, pen_y, base_h + 31.4])
                                linear_extrude(height = 1.4, convexity = 6)
                                    difference() {
                                        circle(d = pen_bore_d + 3.4, $fn = 44);
                                        circle(d = pen_bore_d + 0.6, $fn = 44);
                                    }
                        }
                    }

                    // Calibrated Pen / Stylus Vertical Silo Bore (floor at z = 6.2 mm)
                    translate([pen_x, pen_y, 0.0])
                        mnt_pen_silo_bore(z_floor = base_h, z_top = base_h + 31.8, bore_d = pen_bore_d);

                    // Calibrated 2x Full-Size SD + 2x MicroSD Slot Bank (z_top = base_h + 13.3 = 19.5 mm)
                    translate([sd_x, sd_y, 0.0])
                        io_sd_slot_bank_mask(
                            sd_count      = 2,
                            microsd_count = 2,
                            pitch_y       = 4.6,
                            z_top         = base_h + 13.3,
                            sd_depth      = 12.0,
                            microsd_depth = 8.5
                        );

                    // 13-Well Golden-Angle (137.508 deg) Phyllotaxis Sorting Basin at (+10, -6)
                    translate([dish_x, dish_y, base_h + 1.6])
                        cylinder(h = 6.0, r1 = 13.8, r2 = 15.6, $fn = 48);
                    translate([dish_x, dish_y, 0.0])
                        dom_phyllotaxis_layout(count = 13, c_scale = 2.75, origin_z = base_h + 0.2)
                            cylinder(h = 2.4, r1 = 1.1, r2 = 1.9, $fn = 16);

                    // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 6.2 mm >= 5.8 mm)
                    for (mx = [-36.0, 36.0])
                        translate([mx, 0.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B + Sprue: 12-Petal Gielis Superformula Click Wheel with 21 Phyllotaxis Acupressure Domes
                mech_superformula_dial_pair(
                    dial_pos  = [dial_x, dial_y],
                    rotor_pos = [rotor_cx, 0.0],
                    sprue_p1  = [caddy_w * 0.5 - 1.2, 0.0],
                    base_z    = base_h,
                    wheel_r   = wheel_r,
                    wheel_h   = 8.4,
                    preset    = "lotus",
                    m         = 12,
                    r_pitch   = 6.8,
                    teeth     = 12,
                    phyl_pips = 21
                );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([caddy_w / 122.0, caddy_d / 66.0, pen_bore_d / 13.5, wheel_r / 18.5]), max([caddy_w / 122.0, caddy_d / 66.0, pen_bore_d / 13.5, wheel_r / 18.5])], w = 210.0,
            d = 66.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 60.0, 62.0], [0.0, -17.5, 114.0, 23.0], [0.0, 17.5, 114.0, 23.0], [-50.5, 0.0, 17.0, 50.0], [50.5, 0.0, 17.0, 50.0], [0.0, -18.5, 106.0, 25.0], [0.0, 18.5, 106.0, 25.0], [76.0, 0.0, 4.0, 10.0], [92.0, -12.0, 8.0, 4.0], [92.0, 12.0, 8.0, 4.0], [101.0, 0.0, 4.0, 4.0], [96.0, -9.0, 4.0, 4.0], [96.0, 9.0, 4.0, 4.0], [75.0, 0.0, 6.0, 4.0], [0.0, -17.5, 64.0, 27.0], [0.0, 17.5, 64.0, 27.0], [75.5, 0.0, 5.0, 6.0, 6.0], [93.5, -11.5, 5.0, 5.0, 6.0], [93.5, 11.5, 5.0, 5.0, 6.0], [0.0, 0.0, 60.0, 62.0, 4.8], [0.0, -18.0, 110.0, 24.0, 4.8], [0.0, 18.0, 110.0, 24.0, 4.8], [-50.5, 0.0, 17.0, 50.0, 4.8], [50.5, 0.0, 17.0, 50.0, 4.8], [0.0, -18.5, 106.0, 25.0, 4.8], [0.0, 18.5, 106.0, 25.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf02_phyllotaxis_sunflower_acupressure_gyro_caddy();

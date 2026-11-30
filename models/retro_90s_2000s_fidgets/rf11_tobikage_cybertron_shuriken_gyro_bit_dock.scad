// ============================================================================
// RF11: Tobikage ("Cybertron" Flying Shadow) 8-Blade Shuriken Gyro & Bit Dock
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #1 — Inspired by Tobikage
// ("Cybertron" / Flying Shadow), the 3.6 m crimson-silver-gold ninja robot
// that appears from Xenos 5 when Joe Maya is in danger. Features a 16-tooth
// 8-blade ninja throwing-shuriken gyro rotor, a compliant S-spring "Cybertron
// Merge" summon button, and 6 magnetized 1/4" (6.60 mm AF) hex bit sockets.
// Real-Life Hook: Spin the 8-blade Ninja Senshi Tobikage ('Cybertron') shuriken on its 16-tooth ratchet hub while keeping 6 precision 1/4" screwdriver bits magnetized below.
// Problem Solved: Small electronics repair bits get lost on the mat, and anime mecha fans rarely get functional workbench tools.
// How to Use at Home: Dock six 1/4" hex screwdriver bits around the Ninja Scroll pedestal (magnetized by the underside 8×3 mm neodymium magnets) and flick the 8-pointed crimson-and-gold Cybertron shuriken rotor for high-speed ratchet clicks.
// What Fits: 6× 1/4" (6.35 mm) hex screwdriver bits & 2× 8×3 mm neodymium magnets.
// Best Spot at Home: Electronics Repair Bench & Anime Collector Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Tobikage Shuriken Gyro Parameters] */
// Shinobi gauntlet dock outer diameter in mm
dock_d = 82.0; // [68:2:110]
// 8-blade ninja shuriken rotor outer diameter in mm
shuriken_d = 60.0; // [48:2:82]
// Calibrated 1/4-inch (6.35 mm) hex screwdriver bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf11_tobikage_cybertron_shuriken_gyro_bit_dock() {



    base_h = 6.2;
    hub_z = base_h + 12.8;
    r_dock = dock_d * 0.5;
    r_star = shuriken_d * 0.5;
    rotor_cx = dom_adjacent_center(dock_d, r_star, DOM_MARGIN_PART_GAP);
    bit_r = dom_edge_inset(dock_d, 0.0, 10.5);
    btn_pos = [0.0, -dom_edge_inset(dock_d, 0.0, 11.5)];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Tobikage Shinobi Gauntlet Base, 6x 1/4" Hex Bit Arsenal, S-Spring Summon Key & 16-Tooth Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Octagonal Shinobi Armor Plinth, Central Pedestal Column & 6 Hex-Bit Turret Ring
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = r_dock, $fn = 64);

                    // Central Shinobi Pedestal Column elevating the ratchet hub flush with the top of the turret ring (z = hub_z)
                    // so the 60 mm Part B 8-blade Tobikage shuriken sits above the 44.4 mm turret well and spins 360-deg freely!
                    cylinder(h = hub_z, r1 = 15.8, r2 = 13.2, $fn = 48);

                    // Raised Hex-Bit Ring Wall (z = 6.0..17.6 mm)
                    up(base_h - 0.2)
                        linear_extrude(height = 11.6, convexity = 8)
                            difference() {
                                st_oct_2d((r_dock - 2.0) * 2);
                                circle(r = r_dock - 18.8, $fn = 56);
                            }
                }

                // 2. Crimson Tobikage Battle Trim & Compliant S-Spring "Cybertron Merge" Summon Button
                st_color(ST_CMD_RED) {
                    up(base_h + 11.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                circle(r = r_dock - 3.5, $fn = 64);
                                circle(r = r_dock - 17.5, $fn = 56);
                            }

                    translate([btn_pos[0], btn_pos[1], base_h - 0.2])
                        linear_extrude(height = 11.6, convexity = 8)
                            union() {
                                st_s_spring_2d(16.0, 3.0, 1.45);
                                st_rounded_rect_2d(8.2, 8.2, 2.0);
                            }
                }

                // 3. Ladorian Gold 16-Tooth External Ratchet Gear & Central Split-Fork Snap Axle Post on Top of Pedestal Column
                st_color(ST_LCARS_GOLD) {
                    up(hub_z - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 16, 0.85);

                    st_rotary_axle_post(hub_z, 4.6, 8.2, 6.0, flange_h = 0.0);
                }
            }

            // 6x Calibrated 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Sockets (at 0, 60, 120, 180, 240, 300 deg, z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = 15.0)
                    for (a = [0, 60, 120, 180, 240, 300])
                        rotate([0, 0, a])
                            translate([bit_r, 0])
                            st_hex_2d(hex_bit_af);

            // Open Deflection Pocket around Front S-Spring Summon Button (z >= base_h = 6.2 mm!)
            translate([btn_pos[0], btn_pos[1], base_h])
                linear_extrude(height = 15.0)
                    difference() {
                        st_rounded_rect_2d(14.2, 9.6, 2.2);
                        st_s_spring_2d(16.4, 3.0, 1.65);
                        st_rounded_rect_2d(8.4, 8.4, 2.0);
                    }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-16.0, 16.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: 8-Pointed Tobikage Ninja Throwing-Shuriken Gyro Rotor (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // Pearl Silver 8-Pointed Swept Ninja Shuriken Star Blades & Center Hub Boss
                    st_color(ST_STAR_SILVER) {
                        linear_extrude(height = 5.2, convexity = 8)
                            union() {
                                circle(r = r_star - 5.5, $fn = 64);
                                zrot_copies(n = 8)
                                    polygon([
                                        [r_star - 10.0, -4.2],
                                        [r_star,         0.0],
                                        [r_star - 10.0,  4.2]
                                    ]);
                            }
                        up(5.0)
                            cylinder(h = 3.4, r1 = 13.5, r2 = 9.2, $fn = 48);
                    }

                    // Crimson & Gold Tobikage 4-Crest Circular Harmonic Shuriken Wave Ring & Forehead Crests
                    st_circular_wave_track_3d(
                        r_in = 14.2,
                        r_out = 19.5,
                        base_z = 5.0,
                        low_h = 0.6,
                        lift_h = 3.2,
                        lobes = 4,
                        phase_deg = 90.0,
                        track_color = ST_LCARS_GOLD,
                        crest_color = ST_CMD_RED
                    );

                    st_color(ST_CMD_RED)
                        up(5.0)
                            linear_extrude(height = 1.6, convexity = 8)
                                zrot_copies(n = 8)
                                    translate([r_star - 8.5, 0])
                                        st_rounded_rect_2d(5.4, 2.8, 0.9);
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
            st_color(ST_LCARS_GOLD)
                st_rotary_ratchet_nubs(
                    r_pitch = 7.8,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_dock - 1.5, 0], [rotor_cx - r_star + 2.0, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_d / 82.0, shuriken_d / 60.0, hex_bit_af / 6.60]), max([dock_d / 82.0, shuriken_d / 60.0, hex_bit_af / 6.60])], w = 151.2,
            d = 84.4,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 20.0, 76.0], [0.0, -15.5, 60.0, 19.0], [0.0, 15.5, 60.0, 19.0], [-29.0, 0.0, 14.0, 32.0], [29.0, 0.0, 14.0, 32.0], [0.0, -19.0, 46.0, 26.0], [0.0, 19.0, 46.0, 26.0], [0.0, -20.5, 36.0, 29.0], [0.0, 20.5, 36.0, 29.0], [-30.0, 0.0, 16.0, 20.0], [30.0, 0.0, 16.0, 20.0], [0.0, -13.0, 68.0, 14.0], [0.0, 13.0, 68.0, 14.0], [0.0, 0.0, 12.0, 78.0], [0.0, -17.5, 52.0, 23.0], [0.0, 17.5, 52.0, 23.0], [0.0, 30.0, 18.0, 12.0, 14.0], [-27.0, -14.5, 8.0, 17.0, 14.0], [27.0, -14.5, 8.0, 17.0, 14.0], [-27.0, 14.5, 8.0, 17.0, 14.0], [27.0, 14.5, 8.0, 17.0, 14.0], [-23.5, -20.5, 5.0, 17.0, 14.0], [23.5, -20.5, 5.0, 17.0, 14.0], [-23.5, 20.5, 5.0, 17.0, 14.0], [23.5, 20.5, 5.0, 17.0, 14.0], [-29.5, -9.0, 11.0, 8.0, 14.0], [0.0, -7.5, 20.0, 61.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf11_tobikage_cybertron_shuriken_gyro_bit_dock();

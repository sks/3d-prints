// ============================================================================
// RF03: 2000s Anime Battle-Spin Ripcord Launcher & 16-Tooth Gyro Top Bit Pod
// ============================================================================
// Early-2000s Saturday-Morning Anime Metal-Ring Battle Spinning Top Fidget &
// 1/4-Inch Hex Screwdriver Bit Arsenal. Features a 6-blade attack-ring gyro
// rotor with underside compliant ratchet detents that spins on a 16-tooth
// launcher dock holding 6 magnetized 1/4" (6.60 mm AF) hex screwdriver bits.
// Real-Life Hook: Pull it off your desk, spin the 16-tooth anime battle top across the table, and use the launcher base to store and magnetize four 1/4" screwdriver bits.
// Problem Solved: Precision screwdriver bits roll off your desk, and you need a fun 30-second desk break between coding sprints.
// How to Use at Home: Park four 1/4" hex driver bits in the magnetized launcher dock on your workbench. When you need a mental reset, grab the 16-tooth battle gyro top—either click it on its dock axle as a rotary ratchet fidget or lift it off to spin across your desk.
// What Fits: 4× 1/4" (6.35 mm) hex screwdriver bits & 8×3 mm bit-magnetizing base magnet.
// Best Spot at Home: Maker Workbench, Office Desk & Game Table
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Battle-Spin Gyro Parameters] */
// Launcher dock diameter in mm
launcher_d = 78.0; // [64:2:104]
// Attack-ring gyro rotor diameter in mm
blade_d = 56.0; // [46:2:76]
// Calibrated 1/4-inch (6.35 mm) hex screwdriver bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf03_battle_spin_launcher_gyro_top() {



    base_h = 6.2;
    hub_z = base_h + 12.7;
    r_base = launcher_d * 0.5;
    r_blade = blade_d * 0.5;
    rotor_cx = dom_adjacent_center(launcher_d, r_blade, DOM_MARGIN_PART_GAP);
    bit_r = dom_edge_inset(launcher_d, 0.0, 10.5);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Hexagonal Battle-Launcher Arena Dock, 6x 1/4" Hex Bit Silos & 16-Tooth Ratchet Hub
        difference() {
            union() {
                // 1. Matte Charcoal Armored Launcher Base, Central Pedestal Column & 6 Hex-Bit Turret Pillars
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = r_base, $fn = 64);

                    // Central Pedestal Column elevating the ratchet hub flush with the top of the turret ring (z = hub_z)
                    // so the 56 mm Part B attack-ring gyro top sits above the 41 mm inner turret well and spins 360-deg freely!
                    cylinder(h = hub_z, r1 = 15.6, r2 = 13.0, $fn = 48);

                    // Raised Hex-Bit Ring Wall (z = 6.0..17.5 mm)
                    up(base_h - 0.2)
                        linear_extrude(height = 11.5, convexity = 8)
                            difference() {
                                circle(r = r_base - 2.0, $fn = 64);
                                circle(r = r_base - 18.5, $fn = 56);
                            }
                }

                // 2. Electric Cyan Ripcord Launch Guide Rails & 6 Gielis Superformula Attack Fins
                st_color(ST_WARP_CYAN) {
                    up(base_h + 11.1)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                union() {
                                    st_oct_2d((r_base - 2.5) * 2);
                                    dom_superformula_2d(r = r_base - 1.8, m = 6, n1 = 1.5, n2 = 1.4, n3 = 1.9, steps = 72);
                                }
                                circle(r = r_base - 17.5, $fn = 56);
                            }
                }

                // 3. Gold 16-Tooth External Ratchet Gear & Central Split-Fork Snap Axle Post on Top of Pedestal Column
                st_color(ST_LCARS_GOLD) {
                    up(hub_z - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 16, 0.85);

                    st_rotary_axle_post(hub_z, 4.6, 8.2, 6.0, flange_h = 0.0);
                }
            }

            // 6x Calibrated 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Sockets (floor at z = base_h = 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = 14.0)
                    for (a = [0 : 60 : 300])
                        rotate([0, 0, a])
                            translate([bit_r, 0])
                            st_hex_2d(hex_bit_af);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-16.0, 16.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: 6-Blade Attack-Ring Battle Gyro Rotor (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // Swept 6-Blade Gielis Superformula & Epicycloid Attack Ring Disc
                    st_color(ST_STAR_SILVER) {
                        linear_extrude(height = 5.2, convexity = 8)
                            union() {
                                circle(r = r_blade - 4.0, $fn = 64);
                                dom_epicycloid_lobe_2d(r_pitch = r_blade - 3.6, lobes = 6, lobe_amp = 1.8, steps = 72);
                                dom_superformula_2d(r = r_blade, m = 6, n1 = 1.2, n2 = 1.3, n3 = 2.1, steps = 72);
                                zrot_copies(n = 6)
                                    hull() {
                                        translate([r_blade - 7.5, 0])
                                            circle(r = 4.2, $fn = 20);
                                        rotate([0, 0, 26])
                                            translate([r_blade, 0])
                                                circle(r = 1.6, $fn = 16);
                                    }
                            }
                        up(5.0)
                            cylinder(h = 3.4, r1 = 13.5, r2 = 9.2, $fn = 48);
                    }

                    // Crimson Gielis Superformula Bit-Crest Center Medallion, 3-Crest Circular Harmonic Attack-Wave Ring & 6 Energy Lugs
                    st_circular_wave_track_3d(
                        r_in = 14.2,
                        r_out = 19.2,
                        base_z = 5.0,
                        low_h = 0.6,
                        lift_h = 3.2,
                        lobes = 3,
                        phase_deg = 90.0,
                        track_color = ST_LCARS_GOLD,
                        crest_color = ST_CMD_RED
                    );

                    st_color(ST_CMD_RED) {
                        up(5.0)
                            linear_extrude(height = 1.6, convexity = 8)
                                zrot_copies(n = 6)
                                    translate([r_blade - 7.0, 0])
                                        st_rounded_rect_2d(5.2, 3.2, 1.0);

                        up(8.2)
                            linear_extrude(height = 1.2, convexity = 6)
                                difference() {
                                    union() {
                                        st_hex_2d(14.5);
                                        dom_superformula_2d(r = 9.0, m = 6, n1 = 1.3, n2 = 1.2, n3 = 2.0, steps = 48);
                                    }
                                    circle(r = 5.6, $fn = 36);
                                }
                    }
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
            st_breakaway_sprue([r_base - 1.5, 0], [rotor_cx - (r_blade - 4.5), 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([launcher_d / 78.0, blade_d / 56.0, hex_bit_af / 6.60]), max([launcher_d / 78.0, blade_d / 56.0, hex_bit_af / 6.60])], w = 142.5,
            d = 79.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 20.0, 72.0], [0.0, -16.0, 54.0, 20.0], [0.0, 16.0, 54.0, 20.0], [-28.0, 0.0, 12.0, 30.0], [28.0, 0.0, 12.0, 30.0], [0.0, -18.5, 42.0, 25.0], [0.0, 18.5, 42.0, 25.0], [0.0, -13.5, 62.0, 15.0], [0.0, 13.5, 62.0, 15.0], [-29.0, 0.0, 14.0, 20.0], [29.0, 0.0, 14.0, 20.0], [0.0, -20.0, 30.0, 28.0], [0.0, 20.0, 30.0, 28.0], [0.0, 0.0, 12.0, 74.0], [-29.5, 0.0, 15.0, 12.0], [29.5, 0.0, 15.0, 12.0], [0.0, -28.5, 16.0, 11.0, 14.0], [0.0, 28.5, 16.0, 11.0, 14.0], [-26.5, -11.0, 9.0, 12.0, 14.0], [26.5, -11.0, 9.0, 12.0, 14.0], [-26.5, 11.0, 9.0, 12.0, 14.0], [26.5, 11.0, 9.0, 12.0, 14.0], [-22.5, -17.5, 7.0, 11.0, 14.0], [22.5, -17.5, 7.0, 11.0, 14.0], [-22.5, 17.5, 7.0, 11.0, 14.0], [22.5, 17.5, 7.0, 11.0, 14.0], [0.0, 0.0, 20.0, 44.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf03_battle_spin_launcher_gyro_top();

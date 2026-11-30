// ============================================================================
// GT02: Tactical Flashlight AA/AAA Battery Dispenser & WLED Diffuser Beacon
// ============================================================================
// GTA 6 Equipment #2 (Chapter 1: Gone Fishing — night stealth & exploration
// flashlight). Holds 4x AA and 4x AAA batteries in compliant snap-in C-clip
// dispenser silos along the knurled grip chassis, houses a 0.8 mm translucent
// diffuser beam-cone over an LED/WLED light well, and features both a 12-tooth
// rotary strike-bezel clicker and an S-spring tactical thumb button.
// Real-Life Hook: A Vice City tactical flashlight dock that dispenses fresh AA and AAA batteries for your controllers and glows as a WLED desk beacon.
// Problem Solved: Nothing ruins a late-night gaming session faster than a dead controller battery and no spare AAs within arm's reach.
// How to Use at Home: Load AA and AAA cells into the gravity-fed compliant C-clip barrels, optionally drop a 5V WLED pixel behind the 0.80 mm frosted front lens, and click the rotary bezel ring between OFF, BEAM, and STROBE.
// What Fits: AA batteries, AAA batteries, optional WS2812B WLED pixel & 2× 8×3 mm magnets.
// Best Spot at Home: Game Room Desk, TV Stand & Workshop
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Flashlight Caddy Parameters] */
// Chassis overall length in mm
torch_length = 126.0; // [96:2:168]
// Chassis overall width in mm
torch_width = 58.0; // [44:2:80]
// AA battery silo bore diameter in mm (14.8 mm standard)
aa_bore_d = 14.8; // [14.5:0.1:15.3]
// AAA battery silo bore diameter in mm (11.0 mm standard)
aaa_bore_d = 11.0; // [10.7:0.1:11.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt02_flashlight_battery_caddy_beacon() {


    base_h = 6.0;
    silo_h = 22.0;
    bezel_cx = 36.0;
    bezel_r = 21.0;
    rotor_cx = torch_length * 0.5 + bezel_r + 8.0;
    aa_xs = [-44.0, -25.0];
    aaa_xs = [-6.0, 9.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Tactical Flashlight Battery Dispenser Body, S-Spring Thumb Clicker & 12-Tooth Bezel Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Knurled Flashlight Barrel & Flared Reflector Head
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(torch_length, torch_width, 10.0);
                            translate([bezel_cx, 0])
                                circle(r = bezel_r + 3.0, $fn = 56);
                        }

                    // Raised AA & AAA Compliant C-Clip Battery Dispenser Walls
                    up(base_h - 0.2)
                        linear_extrude(height = silo_h, convexity = 8)
                            union() {
                                for (ax = aa_xs)
                                    for (sy = [-1, 1])
                                        translate([ax, sy * (torch_width * 0.5 - 10.5)])
                                            circle(d = aa_bore_d + 4.4, $fn = 36);
                                for (ax = aaa_xs)
                                    for (sy = [-1, 1])
                                        translate([ax, sy * (torch_width * 0.5 - 8.5)])
                                            circle(d = aaa_bore_d + 4.2, $fn = 32);
                                // Central spine wall connecting silos with tactical S-spring button bay (ends at x = +12.0, clear of bezel_r = 21 at x = 36!)
                                translate([-22.5, 0])
                                    st_rounded_rect_2d(69.0, 14.0, 4.0);
                            }
                }

                // 2. Compliant S-Spring Tactical Thumb Switch on Center Barrel Spine
                st_color(ST_CMD_RED)
                    translate([-24.0, 0, base_h - 0.2])
                        linear_extrude(height = 8.0, convexity = 8)
                            union() {
                                st_s_spring_2d(18.0, 3.8, 1.5);
                                st_rounded_rect_2d(8.5, 8.5, 2.2);
                            }

                // 3. Leonida Gold 12-Tooth Reflector Mode Ratchet Hub & Snap Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([bezel_cx, 0, base_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 12, 0.85);

                    translate([bezel_cx, 0, 0])
                        st_rotary_axle_post(base_h, 4.6, 8.0, 6.0, flange_h = 0.0);
                }

                // 4. Opal Diffuser Beam-Cone Halo Ring outside the Bezel Rotor (r = 21.4..23.6 mm -> never props up Part B!)
                st_color(ER_DIFFUSER_WHITE)
                    translate([bezel_cx, 0, base_h - 0.2])
                        linear_extrude(height = 1.6, convexity = 6)
                            difference() {
                                circle(r = bezel_r + 2.6, $fn = 56);
                                circle(r = bezel_r + 0.4, $fn = 56);
                            }
            }

            // 4x AA Battery Silo Bores + Side Compliant Snap-Out Entry Throats & Flexure Relief Slits
            for (ax = aa_xs)
                for (sy = [-1, 1]) {
                    translate([ax, sy * (torch_width * 0.5 - 10.5), base_h]) {
                        cylinder(h = silo_h + 4.0, d = aa_bore_d, $fn = 36);
                        translate([0, sy * (aa_bore_d * 0.45), -0.2])
                            linear_extrude(height = silo_h + 4.5)
                                square([aa_bore_d * 0.78, aa_bore_d], center = true);
                    }
                    // Flexure relief slit between AA divider posts
                    translate([ax + 9.5, sy * (torch_width * 0.5 - 10.5), base_h + 1.5])
                        linear_extrude(height = silo_h + 2.0)
                            st_lcars_pill_2d(1.3, 7.5);
                }

            // 4x AAA Battery Silo Bores + Side Compliant Snap-Out Entry Throats
            for (ax = aaa_xs)
                for (sy = [-1, 1])
                    translate([ax, sy * (torch_width * 0.5 - 8.5), base_h]) {
                        cylinder(h = silo_h + 4.0, d = aaa_bore_d, $fn = 32);
                        translate([0, sy * (aaa_bore_d * 0.45), -0.2])
                            linear_extrude(height = silo_h + 4.5)
                                square([aaa_bore_d * 0.78, aaa_bore_d], center = true);
                    }

            // Open Travel Pocket around S-Spring Thumb Button (z >= base_h so floor stays 6.0 mm solid!)
            translate([-24.0, 0, base_h])
                linear_extrude(height = silo_h + 4.0)
                    difference() {
                        st_rounded_rect_2d(16.0, 11.4, 2.5);
                        st_s_spring_2d(18.4, 3.8, 1.7);
                        st_rounded_rect_2d(8.7, 8.7, 2.2);
                    }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.0 mm solid floor!)
            for (mx = [-34.0, bezel_cx])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Crenelated Tactical Strike-Bezel Mode Ring (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        cylinder(h = 5.4, r = bezel_r, $fn = 64);
                        up(5.2)
                            cylinder(h = 3.0, r1 = 12.0, r2 = 8.5, $fn = 48);
                    }

                    // Reusable 3-Crest Circular Harmonic Strike-Bezel Beam-Wave Crown
                    st_circular_wave_track_3d(
                        r_in = 13.5,
                        r_out = bezel_r - 1.2,
                        base_z = 5.2,
                        low_h = 0.6,
                        lift_h = 3.6,
                        lobes = 3,
                        phase_deg = 90.0,
                        track_color = ST_WARP_CYAN,
                        crest_color = ST_LCARS_GOLD
                    );
                }

                // Underside 45-deg self-supporting ratchet socket + 3 compliant flexure relief slits
                st_rotary_ratchet_socket(
                    r_pitch = 7.8,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.6,
                    axle_clear = 0.25,
                    total_h = 8.2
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
            st_breakaway_sprue([bezel_cx + bezel_r + 1.5, 0], [rotor_cx - bezel_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([torch_length / 126.0, torch_width / 58.0, aa_bore_d / 14.8, aaa_bore_d / 11.0]), max([torch_length / 126.0, torch_width / 58.0, aa_bore_d / 14.8, aaa_bore_d / 11.0])], w = 176.0,
            d = 58.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[1.0, 0.0, 58.0, 54.0], [0.0, -15.5, 118.0, 19.0], [0.0, 15.5, 118.0, 19.0], [-50.5, 0.0, 21.0, 42.0], [51.5, 0.0, 19.0, 42.0], [0.0, -16.5, 110.0, 21.0], [0.0, 16.5, 110.0, 21.0], [1.0, -15.5, 62.0, 23.0], [1.0, 15.5, 62.0, 23.0], [-49.0, -13.5, 22.0, 19.0], [-49.0, 13.5, 22.0, 19.0], [50.0, -13.5, 20.0, 19.0], [50.0, 13.5, 20.0, 19.0], [0.0, -16.0, 114.0, 20.0], [0.0, 16.0, 114.0, 20.0], [0.0, 0.0, 28.0, 10.0, 24.0], [-47.0, 0.0, 14.0, 10.0, 24.0], [0.5, 0.0, 29.0, 8.0, 24.0], [-47.5, 0.0, 15.0, 8.0, 24.0], [0.0, -16.5, 110.0, 21.0, 4.8], [0.0, 16.5, 110.0, 21.0, 4.8], [51.5, 0.0, 19.0, 42.0, 4.8], [-58.5, 0.0, 5.0, 42.0, 4.8], [23.0, 0.0, 14.0, 54.0, 4.8], [-21.5, 0.0, 13.0, 54.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt02_flashlight_battery_caddy_beacon();

// ============================================================================
// BF01: Gielis Superformula Starfish Planetary Spinner, 5-Bit & USB-C Dock
// ============================================================================
// Biomimetic 5-fold (D5) echinoderm rotary fidget spinner and workbench tool
// dock sculpted by the Johan Gielis Superformula (m = 5, n1 = 0.95, n2 = 1.7,
// n3 = 1.7) and Harmonic Epicycloid gear lobes. Combines a 12-tooth rotary
// click-detent starfish spinner wheel with 10 golden-angle phyllotaxis tactile
// grip pips, 5 magnetized 1/4-inch (6.60 mm AF) hex screwdriver bit silos in
// the echinoderm rays, and 2 front-to-back compliant USB-C charging cord jaws.
// Real-Life Hook: Spin a 5-ray Gielis superformula starfish click wheel while keeping five 1/4" driver bits magnetized and two USB-C charging cables anchored on your desk.
// Problem Solved: Precision 1/4" screwdriver bits roll off the workbench and USB-C charging cords slip behind the desk whenever unplugged.
// How to Use at Home: Snip the Z=0 breakaway sprue and snap the 5-arm Gielis starfish rotor onto the split-fork ratchet axle. Drop five 1/4" hex bits into the magnetized echinoderm ray turrets and press two USB-C cords into the side compliant pinch jaws.
// What Fits: 5× 1/4" (6.35 mm) hex screwdriver bits, 2× USB-C cables (up to 4.5 mm OD) & 2× 8×3 mm base magnets.
// Best Spot at Home: Maker Workbench, Coding Desk & Nightstand Edge
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Gielis Starfish Spinner & Dock Parameters] */
// Echinoderm starfish dock outer diameter in mm
star_dock_d = 84.0; // [72.0:2.0:112.0]
// Gielis superformula starfish rotor outer radius in mm
wheel_r = 18.0; // [15.0:0.5:24.0]
// Calibrated 1/4-inch (6.35 mm) hex screwdriver bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
base_h   = 5.8;
r_base   = star_dock_d * 0.5;
r_hub    = r_base * 0.72;
bit_r    = r_base - 12.5;
jaw_x    = r_hub + 3.5;
rotor_cx = jaw_x + 9.0 + wheel_r + 8.0;

module bf01_gielis_starfish_planetary_spinner_bit_dock() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: 5-Ray Gielis Superformula Starfish Chassis, 5x Hex-Bit Turrets & 2x USB-C Cable Jaws
                difference() {
                    union() {
                        // 1. Deep Forest Charcoal Gielis Superformula (m=5) Echinoderm Base & Side Cable Bolsters
                        dom_theme_color("surface") {
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    circle(r = r_hub, $fn = 64);
                                    rotate([0, 0, 18])
                                        dom_superformula_2d(
                                            r     = r_base,
                                            m     = 5,
                                            n1    = 1.25,
                                            n2    = 1.65,
                                            n3    = 1.65,
                                            steps = 90
                                        );
                                    for (sx = [-1, 1])
                                        translate([sx * jaw_x, 0])
                                            dom_rounded_rect_2d(16.0, 32.0, 5.0);
                                }

                            // 2x Raised Side USB-C Cable-Jaw Cheek Bolsters (z = 6.0..15.6 mm)
                            translate([0, 0, base_h - 0.2])
                                linear_extrude(height = 9.6, convexity = 6)
                                    for (sx = [-1, 1])
                                        translate([sx * jaw_x, 0])
                                            dom_rounded_rect_2d(16.0, 30.0, 5.0);

                            // 5x Raised Echinoderm Ray Hex-Bit Silo Turrets (1.75 mm Arachne hoop wall per Rule 8.1)
                            for (a = [18 : 72 : 306])
                                rotate([0, 0, a])
                                    translate([bit_r, 0, base_h - 0.2])
                                        cylinder(h = 11.4, r = 5.55, $fn = 32);
                        }

                        // 2. Botanical Olive 5-Lobe Circular Harmonic Wave Atoll Ring
                        //    Strictly outside starfish rotor (wheel_r = 18.0 -> r_in = 19.1 mm) and inside bit turrets (23.95 -> r_out = 23.4 mm)!
                        mech_assert_rotary_clearance([0, 0], wheel_r, [0, (wheel_r + 1.1) + 2.15], 2.15, 0.8, "bf01_wave_atoll_ring");
                        mech_circular_wave_track_3d(
                            r_in        = wheel_r + 1.1,
                            r_out       = bit_r - 6.1,
                            base_z      = base_h - 0.2,
                            low_h       = 0.8,
                            lift_h      = 3.2,
                            lobes       = 5,
                            phase_deg   = 270.0,
                            track_color = dom_token("surface_alt"),
                            crest_color = dom_token("highlight")
                        );

                        // 3. Bioluminescent Cyan 5-Fold Superformula Crown Collars on Bit Turrets
                        dom_theme_color("accent_secondary")
                            translate([0, 0, base_h + 10.8])
                                linear_extrude(height = 1.4, convexity = 6)
                                    for (a = [18 : 72 : 306])
                                        rotate([0, 0, a])
                                            translate([bit_r, 0])
                                                difference() {
                                                    circle(r = 5.45, $fn = 28);
                                                    dom_hex_2d(hex_bit_af + 0.3);
                                                }
                    }

                    // 5x Calibrated 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Sockets (floor at z = 6.2 mm!)
                    translate([0, 0, base_h])
                        linear_extrude(height = 14.0, convexity = 6)
                            for (a = [18 : 72 : 306])
                                rotate([0, 0, a])
                                    translate([bit_r, 0])
                                        dom_hex_2d(hex_bit_af);

                    // 2x Front-to-Back Pass-Through Compliant USB-C Charging Cable Jaws
                    translate([0, 0, 2.8])
                        linear_extrude(height = base_h + 12.0, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * jaw_x, 0])
                                    mnt_pass_through_cable_jaw_2d(dock_depth = 32.0, cord_d = cable_slot_d, throat_ratio = 0.78);

                    // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 6.2 mm >= 5.8 mm)
                    for (mx = [-18.0, 18.0])
                        translate([mx, 0, 0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B + Sprue: One-Call Composite Gielis Superformula Starfish Click-Dial Pair on Z = 0
                mech_superformula_dial_pair(
                    dial_pos  = [0.0, 0.0],
                    rotor_pos = [rotor_cx, 0.0],
                    sprue_p1  = [jaw_x + 7.2, 0.0],
                    base_z    = base_h,
                    wheel_r   = wheel_r,
                    wheel_h   = 8.4,
                    preset    = "starfish",
                    r_pitch   = 6.8,
                    teeth     = 12,
                    phyl_pips = 10
                );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 160.0,
            d = 80.1,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -0.5, 24.0, 71.0], [0.0, -17.5, 54.0, 23.0], [0.0, 14.5, 58.0, 17.0], [0.0, 18.0, 42.0, 24.0], [0.0, -20.0, 42.0, 28.0], [57.0, 0.0, 4.0, 16.0], [-26.0, -1.5, 4.0, 51.0], [26.0, -1.5, 4.0, 51.0], [0.0, 1.0, 16.0, 74.0], [0.0, -19.0, 60.0, 8.0], [72.5, -12.5, 5.0, 5.0], [72.5, 12.5, 5.0, 5.0], [0.0, 19.5, 30.0, 29.0], [0.0, 16.5, 50.0, 21.0], [0.0, -19.0, 48.0, 26.0], [76.0, -10.0, 4.0, 4.0], [0.0, 0.0, 24.0, 70.0, 4.8], [0.0, -16.5, 56.0, 21.0, 4.8], [0.0, 14.5, 58.0, 17.0, 4.8], [0.0, -19.5, 46.0, 27.0, 4.8], [0.0, 17.5, 44.0, 23.0, 4.8], [0.0, 1.0, 14.0, 74.0, 4.8], [0.0, 19.0, 36.0, 26.0, 4.8], [0.0, -19.0, 60.0, 8.0, 4.8], [0.0, 16.0, 52.0, 20.0, 4.8], [0.0, -20.5, 34.0, 29.0, 4.8], [-33.5, 0.5, 7.0, 29.0, 1.7], [33.5, 0.5, 7.0, 29.0, 1.7], [-34.0, -5.5, 10.0, 15.0, 1.7], [34.0, -5.5, 10.0, 15.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf01_gielis_starfish_planetary_spinner_bit_dock();

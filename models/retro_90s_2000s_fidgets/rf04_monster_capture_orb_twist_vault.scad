// ============================================================================
// RF04: 90s Monster Capture-Orb Twist-Ratchet Clicker & Earbud / Coin Pod
// ============================================================================
// Iconic 90s Monster-Tamer Two-Tone Capture Sphere Twist-Click Fidget & Desk
// Valet Pod. Features a support-free 45-deg pedestal base with an annular
// earbud/coin/ring vault, a 16-tooth equatorial ratchet mechanism, and a
// crimson dome lid with an S-spring center capture button.
// Real-Life Hook: Keep your wireless earbuds, SD cards, or emergency coins safe inside a twist-locking monster capture orb that clicks like a vault dial.
// Problem Solved: Loose earbuds, guitar picks, and coins get crushed at the bottom of your bag, and hinged lids pop open accidentally.
// How to Use at Home: Drop your in-ear monitors, AirTag, or spare quarters into the cushioned lower hemisphere and snap the upper orb dome onto the central ratchet post. Twist the dome through 12 crisp detents to align or seal the access port.
// What Fits: Wired/wireless earbuds, coins, SD cards, guitar picks & 8×3 mm base magnet.
// Best Spot at Home: Desk Valet, Backpack Pocket & Nightstand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Capture-Orb Vault Parameters] */
// Capture sphere outer diameter in mm
orb_d = 74.0; // [60:2:98]
// Lower storage bowl height in mm
bowl_h = 24.0; // [18:2:36]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf04_monster_capture_orb_twist_vault() {



    base_h = 6.4;
    r_orb = orb_d * 0.5;
    r_lid = r_orb - DOM_PAD_INSET - 0.5;
    rotor_cx = dom_adjacent_center(orb_d, r_lid, DOM_MARGIN_PART_GAP);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Lower Pearl/Silver Capture-Sphere Pedestal Bowl, Equatorial Seam & 16-Tooth Ratchet Pedestal
        difference() {
            union() {
                // 1. Pearl Silver Lower Hemisphere Bowl with Support-Free 45-Deg Flared Pedestal Base
                st_color(ST_STAR_SILVER) {
                    hull() {
                        cylinder(h = base_h, r = r_orb - 5.5, $fn = 64);
                        up(11.5)
                            cylinder(h = bowl_h - 14.5, r = r_orb, $fn = 64);
                    }
                }

                // 2. Matte Charcoal Equatorial Capture Band & Front Button Housing Bezel
                st_color(ST_HULL_DARK) {
                    up(bowl_h - 3.2)
                        cylinder(h = 3.2, r = r_orb + 0.6, $fn = 64);

                    // Central internal pedestal column supporting the top rotary ratchet at z = bowl_h
                    cylinder(h = bowl_h, r1 = 15.0, r2 = 12.6, $fn = 48);
                }

                // 3. Gold 16-Tooth Equatorial Ratchet Gear & Split-Fork Axle Post on Center Column
                st_color(ST_LCARS_GOLD) {
                    up(bowl_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 16, 0.85);

                    st_rotary_axle_post(bowl_h, 4.6, 9.6, 6.0, flange_h = 0.0);
                }
            }

            // Annular Earbud / Coin / Ring Storage Trench around the Central Ratchet Column (floor at z = 6.4 mm!)
            up(base_h)
                linear_extrude(height = bowl_h + 2.0, convexity = 6)
                    difference() {
                        circle(r = r_orb - 4.2, $fn = 64);
                        circle(r = 14.2, $fn = 48);
                    }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.4 mm solid floor!)
            for (mx = [-18.0, 18.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Crimson Upper Capture-Orb Dome Lid with Compliant S-Spring Capture Button (on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // Crimson Tapered Capture Dome Lid
                    st_color(ST_CMD_RED) {
                        cylinder(h = 5.4, r1 = r_lid, r2 = r_lid - 2.2, $fn = 64);
                        up(5.2)
                            cylinder(h = 4.6, r1 = r_lid - 2.2, r2 = r_lid - 8.5, $fn = 64);
                    }

                    // Matte Charcoal Equatorial Rim & Forward Capture-Button Bezel Ring
                    st_color(ST_HULL_DARK)
                        translate([0, -r_lid + 11.5, 5.2])
                            cylinder(h = 4.8, r = 9.2, $fn = 36);

                    // Pearl Silver Compliant S-Spring Capture Push Button on Front Dome Face
                    st_color(ST_STAR_SILVER)
                        translate([0, -r_lid + 11.5, 5.2])
                            linear_extrude(height = 5.4, convexity = 8)
                                union() {
                                    st_s_spring_2d(14.5, 2.2, 1.35);
                                    circle(d = 6.6, $fn = 24);
                                }
                }

                // Open Deflection Pocket around Front S-Spring Capture Button (z >= 5.4 mm)
                translate([0, -r_lid + 11.5, 5.4])
                    linear_extrude(height = 6.0)
                        difference() {
                            circle(r = 7.4, $fn = 32);
                            st_s_spring_2d(15.0, 2.2, 1.5);
                            circle(d = 6.8, $fn = 24);
                        }

                // Underside 45-deg self-supporting ratchet socket + 3 compliant flexure relief slits
                st_rotary_ratchet_socket(
                    r_pitch = 7.8,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.6,
                    axle_clear = 0.25,
                    total_h = 9.8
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
            st_breakaway_sprue([r_orb - 7.0, 0], [rotor_cx - r_lid + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([orb_d / 74.0, bowl_h / 24.0]), max([orb_d / 74.0, bowl_h / 24.0])], w = 151.6,
            d = 75.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 24.0, 54.0], [0.0, -12.0, 48.0, 12.0], [0.0, 12.0, 48.0, 12.0], [-26.0, 0.0, 4.0, 20.0], [26.0, 0.0, 4.0, 20.0], [0.0, -15.0, 36.0, 18.0], [0.0, 15.0, 36.0, 18.0], [0.0, 0.0, 14.0, 58.0], [0.0, -10.5, 52.0, 9.0], [0.0, 10.5, 52.0, 9.0], [0.0, -13.5, 42.0, 15.0], [0.0, 13.5, 42.0, 15.0], [0.0, -15.5, 30.0, 21.0], [0.0, 15.5, 30.0, 21.0], [-26.5, 0.0, 5.0, 14.0], [26.5, 0.0, 5.0, 14.0], [0.0, 0.0, 18.0, 16.0, 18.0], [0.0, 0.0, 12.0, 22.0, 18.0], [0.0, 0.0, 22.0, 12.0, 18.0], [0.0, 0.0, 24.0, 6.0, 18.0], [0.0, 0.0, 6.0, 24.0, 18.0], [0.0, 0.0, 16.0, 18.0, 18.0], [0.0, 0.0, 20.0, 14.0, 18.0], [0.0, 0.0, 14.0, 20.0, 18.0], [0.0, -18.0, 38.0, 10.0, 4.8], [0.0, 18.0, 38.0, 10.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf04_monster_capture_orb_twist_vault();

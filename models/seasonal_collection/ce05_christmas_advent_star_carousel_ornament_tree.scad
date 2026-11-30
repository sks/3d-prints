// ============================================================================
// CE05: Christmas 24-Stop Advent Countdown Star, WLED Tree & Ornament Carousel
// ============================================================================
// Purpose: Yuletide & Advent festive desktop evergreen tree luminary and
//   24-stop countdown carousel. Combines a 24-pip Advent calendar plinth, a
//   3-tiered 45-degree self-supporting fluted evergreen tree column with a
//   0.80 mm translucent Opal Diffuser White WLED festive garland halo and
//   externally vented ESP32-C3 WLED chamber, a rear straight-bridged keyhole
//   mount, and a right-side-up 8-Pointed Bethlehem Advent Star Rotary Crown.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Alliance N7 Crimson (#dc2626), LCARS Gold (#f59e0b), Starfleet Silver (#e2e8f0),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Count down all 24 days to Christmas by clicking the Bethlehem star crown one notch each morning atop a glowing 3-tier WLED evergreen tree.
// Problem Solved: Disposable chocolate Advent calendars are gone by December 25th, and full-size Christmas trees don't fit on an office desk or nightstand.
// How to Use at Home: Feed a USB-C WLED pixel string into the vented hollow tree trunk so warm light shines through the frosted base halo, and snap the 8-pointed Bethlehem star onto the top ratchet axle. Every morning from December 1st to 24th, rotate the star one tactile click around the 24 crimson Advent pips. (Cut-Open Essence Inside: Santa & Workshop Elves — a 3D Santa Claus in his crimson coat and white beard flanked by two pointed-hat workshop elves and golden gift boxes inside the cut-open front boughs of the tree.)
// What Fits: USB-C WS2812B WLED LED strip/ESP32-C3, 2× 8×3 mm base magnets & #8 wall keyhole screw.
// Best Spot at Home: Work Desk, Fireplace Mantel, Kids' Nightstand & Entryway
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Christmas Advent Tree & Star Dimensions] */
// Advent plinth base diameter (mm)
plinth_d = 96.0;    // [78:2:132]
// Evergreen tree tower height (mm)
tree_h = 66.0;      // [52:2:92]
// Number of fluted evergreen bough ribs per tier
bough_count = 8;    // [6:2:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module ce05_christmas_advent_star_carousel_ornament_tree() {

    r_base = plinth_d * 0.5;
    base_h = 5.8;
    star_r = 25.0;
    star_cx = r_base + star_r + 8.0;
            // PART A: 24-Day Advent Plinth, 3-Tier Evergreen WLED Tree, Keyhole & Ratchet Post

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Advent Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r = r_base, $fn = 64);

                    // Borg Emerald 3-Tiered Helically Scalloped Gielis-Superformula Evergreen Tree
                    st_color(ST_BORG_GREEN) {
                        // Tier 1 Lower Boughs (z = 5.6..26.0 mm)
                        up(base_h - 0.2)
                            linear_extrude(height = 20.4, twist = 14.0, scale = 22.0 / 34.5, slices = 8, convexity = 8)
                                dom_superformula_2d(r = 34.5, m = bough_count, n1 = 1.6, n2 = 1.5, n3 = 2.0, steps = 80);
                        // Tier 2 Middle Boughs (z = 24.0..46.0 mm)
                        up(24.0)
                            linear_extrude(height = 22.0, twist = -14.0, scale = 17.5 / 28.5, slices = 8, convexity = 8)
                                dom_superformula_2d(r = 28.5, m = bough_count, n1 = 1.6, n2 = 1.5, n3 = 2.0, steps = 80);
                        // Tier 3 Upper Boughs (z = 44.0..tree_h)
                        up(44.0)
                            linear_extrude(height = tree_h - 44.0, twist = 12.0, scale = 13.5 / 23.0, slices = 8, convexity = 8)
                                dom_superformula_2d(r = 23.0, m = bough_count, n1 = 1.6, n2 = 1.5, n3 = 2.0, steps = 80);
                    }

                    // Alliance N7 Crimson 24 Advent Countdown Day Pips & Festive Bauble Bosses
                    st_color(ER_N7_CRIMSON) {
                        for (di = [0 : 23])
                            rotate([0, 0, di * 15])
                                translate([r_base - 4.5, 0, base_h - 0.2])
                                    cylinder(h = 1.6, d = (di % 6 == 0) ? 4.2 : 2.6, $fn = 16);
                        for (bi = [0 : bough_count - 1])
                            rotate([0, 0, bi * 360 / bough_count])
                                translate([27.5, 0, 24.0])
                                    cylinder(h = 2.4, d = 4.6, $fn = 16);
                    }

                    // Opal Diffuser White 0.80 mm Translucent WLED Garland Halo Ring at Tree Base
                    st_color(ER_DIFFUSER_WHITE)
                        up(base_h - 0.2)
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                difference() {
                                    circle(r = 38.5, $fn = 56);
                                    circle(r = 34.2, $fn = 56);
                                }

                    // LCARS Gold Tree Crown Cap, External 12-Tooth Ratchet Ring & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(tree_h - 0.2)
                            cylinder(h = 1.8, r = 13.2, $fn = 48);
                        up(tree_h + 1.4)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(tree_h + 1.6, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // Internal Self-Supporting >= 51-Deg Conical WLED Electronics Cavity (Rule 8.1 & 8.4: hollows 3-tier tree trunk)
                up(5.8)
                    cylinder(h = 34.0, r1 = 20.5, r2 = 11.2, $fn = 48);
                up(39.6)
                    cylinder(h = 14.5, r1 = 11.2, r2 = 0.0, $fn = 40);

                // Rear 45-Deg Vaulted USB-C & WLED Wire Exit Tunnel (externally vents internal chamber!)
                translate([0, r_base * 0.5, 5.8])
                    rotate([90, 0, 0])
                        linear_extrude(height = r_base + 4.0, center = true, convexity = 4)
                            polygon([
                                [-5.2, 0.0],
                                [-5.2, 5.5],
                                [ 0.0, 11.0],
                                [ 5.2, 5.5],
                                [ 5.2, 0.0]
                            ]);

                // Cut-Open Front (-Y) 45-Deg North Pole Workshop Theatre Window into Hollow Christmas Tree
                translate([0, -24.0, base_h + 0.2])
                    se_cutaway_arch_window_3d(w = 22.0, d_cut = 32.0, h_rect = 15.0);

                // Rear Straight-Bridged Wall/Door Keyhole at (0, -34) (disjoint from magnets & tunnel)
                translate([0, -35.0, 0])
                    er_keyhole_thru(plate_h = base_h, head_d = 8.8, shaft_d = 4.6, slot_len = 7.5);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-26.0, 26.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Christmas Essence Diorama inside Cut-Open Tree (Santa Claus, Two Workshop Elves & Gift Boxes)
            translate([0, -10.5, base_h - 0.2])
                se_diorama_ce05_christmas();

            // PART B: Right-Side-Up 8-Pointed Bethlehem Advent Star Rotary Crown on Z = 0
            translate([star_cx, 0, 0]) {
                difference() {
                    union() {
                        // LCARS Gold 8-Pointed Bethlehem Star Disc &Ratchet Housing Boss
                        st_color(ST_LCARS_GOLD) {
                            linear_extrude(height = 3.2, convexity = 6)
                                union() {
                                    circle(r = 15.0, $fn = 48);
                                    for (si = [0 : 7])
                                        rotate([0, 0, si * 45])
                                            translate([14.5, 0])
                                                st_lcars_pill_2d((si % 2 == 0) ? 21.0 : 15.0, 6.8);
                                }
                            up(3.0)
                                cylinder(h = 3.6, r1 = 12.2, r2 = 8.8, $fn = 48);
                        }
                        // Starfleet Silver Bethlehem Star Ray Facets
                        st_color(ST_STAR_SILVER)
                            translate([0, 0, 3.0])
                                linear_extrude(height = 1.6)
                                    for (si = [0 : 3])
                                        rotate([0, 0, si * 90])
                                            translate([17.5, 0])
                                            st_lcars_pill_2d(10.0, 3.0);
                    }
                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 6.8
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_LCARS_GOLD)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_base - 1.5, 0],
                    [star_cx - star_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([plinth_d / 96.0, tree_h / 66.0, bough_count / 8]), max([plinth_d / 96.0, tree_h / 66.0, bough_count / 8])], w = 154.0,
            d = 96.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 9.5, 40.0, 63.0], [0.0, 17.0, 74.0, 22.0], [0.0, -14.0, 82.0, 16.0], [-18.0, -21.5, 20.0, 31.0], [18.0, -21.5, 20.0, 31.0], [-38.0, 0.0, 12.0, 30.0], [38.0, 0.0, 12.0, 30.0], [0.0, 21.0, 58.0, 30.0], [0.0, -43.0, 22.0, 4.0], [0.0, 11.0, 30.0, 66.0], [-15.0, -22.5, 14.0, 37.0], [15.0, -22.5, 14.0, 37.0], [-32.5, -17.0, 7.0, 24.0], [32.5, -17.0, 7.0, 24.0], [0.0, 14.0, 82.0, 16.0], [0.0, 19.0, 66.0, 26.0], [0.0, 9.5, 40.0, 63.0, 4.8], [0.0, 17.5, 72.0, 23.0, 4.8], [0.0, -14.0, 80.0, 16.0, 4.8], [-18.5, -21.0, 21.0, 30.0, 4.8], [18.5, -21.0, 21.0, 30.0, 4.8], [-37.5, 0.0, 11.0, 34.0, 4.8], [37.5, 0.0, 11.0, 34.0, 4.8], [0.0, 21.0, 58.0, 30.0, 4.8], [0.0, 11.5, 22.0, 67.0, 4.8], [-12.5, 0.0, 9.0, 86.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce05_christmas_advent_star_carousel_ornament_tree();

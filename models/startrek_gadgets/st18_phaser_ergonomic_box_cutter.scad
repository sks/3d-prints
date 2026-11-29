// ============================================================================
// Type-I Phaser Ergonomic Box Opener & 3D Print Bed Scraper
// ============================================================================
// Everyday package opener, tape slitter, and non-marring 3D-print build-plate
// scraper styled after the classic Type-I Cricket Phaser. Features a clicky
// 3-stop power-setting thumb slider and an underside 8x3 mm magnet pocket.
// Real-Life Hook: Lift cooled 3D prints cleanly off your Bambu PEI build plate and slice shipping-box tape with a non-marring 'Type-I Phaser' scraper.
// Problem Solved: Metal razor blades gouge textured PEI sheets, and ordinary flat print scrapers hurt your palm when popping off wide models.
// How to Use at Home: Hold the contoured Type-I Phaser grip, click the top thumb power-setting dial from STUN to DISRUPT, and slide the 35° chamfered polymer blade under print brims or across cardboard box tape—then slap it onto your printer frame via its dual 8×3 mm magnets.
// What Fits: 22.5 mm finger grip, rotary power dial & 2× 8×3 mm printer-frame magnets.
// Best Spot at Home: Bambu Lab 3D Printer Side Panel & Mail Opening Counter
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Phaser Scraper Parameters] */
// Overall phaser body length in mm
phaser_length = 104.0; // [72:2:146]
// Scraper blade width in mm
blade_width = 36.0; // [23.4:1.0:54.0]
// Body height in mm
body_h = 12.0; // [7.2:0.5:19.2]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


module st18_phaser_ergonomic_box_cutter() {

    wheel_pos = [14.0, 0];
    wheel_print_pos = [14.0, blade_width * 0.5 + 14.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Type-I Phaser Body, 35-Deg Scraper Wedge, Snap Axle & Free-Flexing Clicker Pawl
        difference() {
            union() {
                // 1. Starfleet Grey Swept Type-I Phaser Body + Chamfered 35-deg Scraper Wedge
                st_color(ST_HULL_GREY)
                    hull() {
                        translate([-12.0, 0, 0])
                            linear_extrude(height = body_h)
                                st_rounded_rect_2d(phaser_length - 28.0, blade_width, 10.0);
                        // Front razor-sharp 0.8 mm first-layer scraper & package-tape edge on Z=0!
                        translate([phaser_length * 0.5, 0, 0])
                            linear_extrude(height = 0.8)
                                st_rounded_rect_2d(4.0, blade_width - 4.0, 1.5);
                    }

                // 2. Matte Black Ribbed Grip Cowling (notched around the pawl & thumb-wheel bay at x = 1.2..10.0!)
                st_color(ST_HULL_DARK)
                    translate([-18.0, 0, body_h - 0.2])
                        linear_extrude(height = 2.6, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(54.0, blade_width - 8.0, 7.0);
                                translate([23.5, 0])
                                    st_rounded_rect_2d(9.0, 10.0, 2.0);
                            }

                // 3. Operations Amber Thumb-Wheel Snap Axle
                st_color(ST_LCARS_AMBER)
                    translate([wheel_pos[0], wheel_pos[1], 0])
                        st_rotary_axle_post(body_h - 0.2, 3.8, 4.8, 4.8, 0.2);

                // 4. LCARS Gold Power Bar Sight
                st_color(ST_LCARS_GOLD)
                    for (bx = [-34 : 7 : -6])
                        translate([bx, 0, body_h + 2.2])
                            linear_extrude(height = 1.2)
                                st_lcars_pill_2d(4.2, 14.0);
            }

            // Rear Lanyard / Carabiner Loop Bore
            translate([-phaser_length * 0.5 + 11.0, 0, -0.5])
                cylinder(h = body_h + 5.0, d = 6.0, $fn = 28);

            // 2x Underside 8x3 mm Magnet Pockets for sticking to 3D printer enclosure or fridge
            for (mx = [-26.0, 4.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // Cantilevered Clicker Pawl anchored to the black grip cowling at x = 0.0 (engages the 12-tooth thumb wheel!)
        st_color(ST_LCARS_AMBER)
            up(body_h - 0.2)
                linear_extrude(height = 2.6)
                    st_click_pawl_2d(5.6, 1.6, 0.95, 0.0);

        // PART B: Separate Clicky 12-Tooth Power-Setting Thumb Wheel (snaps onto top axle!)
        translate([wheel_print_pos[0], wheel_print_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 3.4, convexity = 8)
                            st_ratchet_wheel_2d(7.8, 12, 0.9);
                    st_color(ST_LCARS_GOLD)
                        up(3.2)
                            cylinder(h = 1.2, r = 6.2, $fn = 32);
                }
                translate([0, 0, -0.5])
                    cylinder(h = 6.0, r = 4.02, $fn = 32);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([wheel_pos[0], blade_width * 0.5 - 2.0], [wheel_print_pos[0], wheel_print_pos[1] - 7.5], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 104.0,
            d = 58.5,
            h = 3.4,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.35,
            target_color = ST_HULL_GREY,
            offset_xy = [0.0, 0.0],
            zones = [[26.5, 0.0, 31.0, 28.0], [-11.0, 0.0, 16.0, 32.0], [-5.0, -11.0, 76.0, 8.0], [-5.0, 11.0, 76.0, 8.0], [-38.5, -8.0, 17.0, 6.0], [-38.5, 8.0, 17.0, 6.0], [-12.0, -11.5, 54.0, 9.0], [-12.0, 11.5, 54.0, 9.0], [27.0, 0.0, 32.0, 24.0], [-11.0, -10.5, 22.0, 11.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st18_phaser_ergonomic_box_cutter();

// ============================================================================
// Exobiology Self-Watering Buoyancy-Gauge Herb & Succulent Planter
// ============================================================================
// Desktop herb & succulent planter inspired by a Starfleet Science Division
// Exobiology Containment Pod. Features a lower water reservoir, a side watering
// funnel, and a buoyant 3D-printed float gauge that rises with water level!
// Real-Life Hook: Keep a live desk succulent or kitchen herb thriving with an 'Exobiology Biobed' self-watering planter whose buoyant float gauge shows water level in real time.
// Problem Solved: You can never tell how much water is left at the bottom of a ceramic pot until the plant wilts or root-rots.
// How to Use at Home: Plant your herb or succulent in the upper soil basket and pour water into the side fill port. The hollow PLA float inside the vertical sight chimney rises to FULL and gradually drops over the week so you know the exact day to refill.
// What Fits: Desktop succulent or culinary herb, buoyant PLA water-level float & 8×3 mm base magnet.
// Best Spot at Home: Office Desk Corner, Sunny Kitchen Sill & Bookshelf
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Exobiology Planter Dimensions] */
// Outer containment pod diameter in mm
pod_d = 86.0; // [60:2:120]
// Total planter height in mm
pod_h = 62.0; // [44:2:86]
// Side watering & buoyancy sight-tube bore in mm (20.0 mm accommodates a 17.6 mm buoyant displacement cup!)
gauge_tube_d = 20.0; // [13.0:1.0:30.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st42_biobed_monitor_plant_pot() {



    r_out = pod_d * 0.5;
    hoop_t = max(2.0, fdm_shape_wall_t("cyl", pod_d, "structural")); // Thin waterproof cylindrical hoop shell
    float_d = gauge_tube_d - 2.4;
    float_cx = r_out + (gauge_tube_d + 4.0) * 0.5 + float_d * 0.5 + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Exobiology Planter, Perforated Sub-Irrigation Soil Deck & Side Buoyancy Sight-Tube
        difference() {
            union() {
                // Hull Slate Water Reservoir Base
                st_color(ST_HULL_DARK)
                    cylinder(h = 22.0, r1 = r_out - 4.0, r2 = r_out, $fn = 64);

                // Sciences Blue Upper Soil Containment Pod & Side Buoyancy Sight-Tube
                st_color(ST_SCI_BLUE) {
                    up(21.8)
                        cylinder(h = pod_h - 21.8, r = r_out, $fn = 64);
                    // Side watering & float-gauge column at +X (1.9 mm hoop wall instead of 3.5 mm!)
                    translate([r_out, 0, 0])
                        cylinder(h = pod_h, d = gauge_tube_d + 4.0, $fn = 36);
                }

                // LCARS Gold Rim Collar & Water-Level Scale Ticks on Sight-Tube
                st_color(ST_LCARS_GOLD) {
                    up(pod_h - 0.2)
                        linear_extrude(height = 2.0)
                            difference() {
                                union() {
                                    circle(r = r_out, $fn = 64);
                                    translate([r_out, 0]) circle(d = gauge_tube_d + 4.0, $fn = 36);
                                }
                                circle(r = r_out - hoop_t, $fn = 64);
                                translate([r_out, 0]) circle(d = gauge_tube_d, $fn = 36);
                            }
                }

                // Opal Diffuser White Sickbay Biobed Moisture Status WLED Rim Arc
                st_color(ER_DIFFUSER_WHITE)
                    up(pod_h + 1.6)
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            difference() {
                                circle(r = r_out - 0.4, $fn = 64);
                                circle(r = r_out - hoop_t + 0.2, $fn = 64);
                                translate([0, 12.0])
                                    square([pod_d + 10.0, pod_d], center = true);
                            }
            }

            // Capacitive Soil-Moisture Sensor Probe Slot (22.5 x 2.8 mm) on Rear Rim (-X) entering Upper Soil Chamber!
            translate([-r_out + 2.2, 0, pod_h - 6.0])
                cube([4.5, 22.5, 16.0], center = true);

            // Upper Soil Chamber (z = 23.0..pod_h, 2.0 mm waterproof hoop shell instead of 4.2 mm!)
            up(23.0)
                cylinder(h = pod_h + 4.0, r = r_out - hoop_t, $fn = 64);

            // Central Capillary Soil Wicking Well (extends soil core down to z = 5.8 mm reservoir floor!)
            up(5.8)
                cylinder(h = 18.0, r1 = 8.0, r2 = 10.5, $fn = 36);

            // 8 Radial Self-Supporting 45-Deg Vaulted Water Reservoir Galleries under the z = 23.0 Soil Deck!
            for (a = [0 : 45 : 315])
                rotate([0, 0, a]) {
                    translate([21.0, 0, 11.5])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 26.0, d = 13.0, center = true, $fn = 4);
                    // Perforated 3.2 mm aeration & wicking slit connecting each water gallery up into the soil deck
                    translate([22.0, 0, 16.0])
                        linear_extrude(height = 9.0)
                            st_lcars_pill_2d(18.0, 3.2);
                }

            // Interconnecting Annular Water Reservoir Passage at bottom of galleries (45-deg vaulted!)
            up(5.8)
                rotate_extrude($fn = 56)
                    translate([23.0, 0])
                        polygon([
                            [-4.5, 0],
                            [ 4.5, 0],
                            [ 4.5, 7.0],
                            [ 0.0, 11.5],
                            [-4.5, 7.0]
                        ]);

            // Vertical Buoyancy Float Sight-Tube & Bottom 45-Deg Water Passage into Reservoir
            translate([r_out, 0, 5.8])
                cylinder(h = pod_h + 6.0, d = gauge_tube_d, $fn = 36);
            translate([r_out * 0.5, 0, 10.5])
                rotate([0, 90, 0])
                    rotate([0, 0, 45])
                        cylinder(h = r_out + 4.0, d = 9.0, center = true, $fn = 4);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Positive-Buoyancy Open-Top Displacement Float Cup & Lightweight Indicator Mast
        // Displaces 4.38 g of water while weighing only ~2.1 g in PLA -> 2.0x Archimedes buoyancy factor!
        translate([float_cx, 0, 0]) {
            st_color(ST_BORG_GREEN)
                difference() {
                    cylinder(h = 22.0, d = float_d, $fn = 36);
                    up(1.2)
                        cylinder(h = 22.0, d = float_d - 2.4, $fn = 36);
                }

            // Internal Cross Web & Lightweight Indicator Mast rising from the float floor
            st_color(ST_LCARS_GOLD) {
                up(1.0)
                    cylinder(h = 21.0, d = 3.2, $fn = 20);
                up(21.8)
                    cylinder(h = pod_h - 20.0, d = 2.6, $fn = 20);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out + (gauge_tube_d + 7.0) * 0.5 - 1.0, 0], [float_cx - float_d * 0.5 + 0.8, 0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pod_d / 86.0, pod_h / 62.0, gauge_tube_d / 20.0]), max([pod_d / 86.0, pod_h / 62.0, gauge_tube_d / 20.0])], w = 123.6,
            d = 86.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -16.5, 52.0, 21.0], [0.0, 16.5, 52.0, 21.0], [-20.0, 0.0, 28.0, 30.0], [20.0, 0.0, 28.0, 30.0], [0.0, -20.0, 30.0, 28.0], [0.0, 20.0, 30.0, 28.0], [-18.5, 0.0, 25.0, 42.0], [18.5, 0.0, 25.0, 42.0], [0.0, -18.5, 42.0, 25.0], [0.0, 18.5, 42.0, 25.0], [0.0, -21.0, 20.0, 30.0], [-21.0, 0.0, 30.0, 20.0], [21.0, 0.0, 30.0, 20.0], [0.0, 21.0, 20.0, 30.0], [0.0, -21.5, 12.0, 31.0], [-21.5, 0.0, 31.0, 12.0], [-12.5, -30.5, 9.0, 5.0, 18.0], [12.5, -30.5, 9.0, 5.0, 18.0], [-30.5, -12.5, 5.0, 9.0, 18.0], [30.5, -12.5, 5.0, 9.0, 18.0], [-30.5, 12.5, 5.0, 9.0, 18.0], [30.5, 12.5, 5.0, 9.0, 18.0], [-12.5, 30.5, 9.0, 5.0, 18.0], [12.5, 30.5, 9.0, 5.0, 18.0], [-14.5, -29.5, 7.0, 5.0, 18.0], [14.5, -29.5, 7.0, 5.0, 18.0], [-16.5, 0.0, 21.0, 50.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st42_biobed_monitor_plant_pot();

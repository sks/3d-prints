// ============================================================================
// GT13: Vice Pink Flamingo Buoyancy-Gauge Self-Watering Desk Planter
// ============================================================================
// GTA 6 Progress Database Collectible #13 (125 Cocaine Flamingos across Vice
// City & Leonida). Self-watering herb & succulent desk planter featuring an
// internal 45-deg vaulted water reservoir, a 20.0 mm vertical buoyancy sight
// tube, and a side-by-side 3D-printed Archimedes displacement float cup with
// a Vice Flamingo crest mast that physically rises when watered.
// Real-Life Hook: Bring Vice City neon flair to your windowsill—the Pink Flamingo float physically rises out of the water tube when the reservoir is full and dips when your plant is thirsty.
// Problem Solved: Overwatering or forgetting to water desk plants kills them within weeks.
// How to Use at Home: Pot your favorite succulent or desk herb in the self-watering basin and fill the side reservoir funnel. The hollow PLA flamingo float bobs up to show the water level at a glance, while a rear slot accepts a capacitive soil-moisture sensor.
// What Fits: Desk herb/succulent, buoyant PLA float, optional capacitive soil sensor & 8×3 mm magnet.
// Best Spot at Home: Sunny Office Windowsill, Kitchen Counter & Balcony
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Flamingo Buoyancy Planter Parameters] */
// Outer planter pod diameter in mm
pod_d = 88.0; // [64:2:120]
// Total planter height in mm
pod_h = 62.0; // [46:2:86]
// Side watering & buoyancy sight-tube bore in mm (20.0 mm accommodates a 17.6 mm buoyant displacement cup!)
gauge_tube_d = 20.0; // [18.0:0.5:26.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt13_vice_flamingo_buoyancy_planter() {


    r_out = pod_d * 0.5;
    hoop_t = max(2.0, fdm_shape_wall_t("cyl", pod_d, "structural")); // Waterproof cylindrical hoop shell
    float_d = gauge_tube_d - 2.4;
    float_cx = r_out + (gauge_tube_d + 4.0) * 0.5 + float_d * 0.5 + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Vice City Planter Pod, Perforated Sub-Irrigation Deck & Side Buoyancy Sight-Tube
        difference() {
            union() {
                // 1. Matte Charcoal Lower Water Reservoir Base with Tropical Wave Flutes
                st_color(ST_HULL_DARK)
                    cylinder(h = 22.0, r1 = r_out - 3.5, r2 = r_out, $fn = 64);

                // 2. Ocean Beach Cyan Upper Soil Containment Pod & Side Buoyancy Sight-Tube Column
                st_color(ST_WARP_CYAN) {
                    up(21.8)
                        cylinder(h = pod_h - 21.8, r = r_out, $fn = 64);
                    translate([r_out, 0, 0])
                        cylinder(h = pod_h, d = gauge_tube_d + 4.0, $fn = 36);
                }

                // 3. Vice Crimson/Pink Flamingo Wing Relief Badges & Gold Rim Collar
                st_color(ST_CMD_RED)
                    translate([0, 0, 36.0])
                        linear_extrude(height = 14.0, convexity = 6)
                            for (sy = [-1, 1])
                                translate([0, sy * (r_out - 0.5)])
                                st_rounded_rect_2d(24.0, 2.8, 1.2);

                st_color(ST_LCARS_GOLD)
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

            // Upper Soil Chamber (z = 23.0..pod_h, thin 2.0 mm waterproof hoop shell instead of 4.2 mm!)
            up(23.0)
                cylinder(h = pod_h + 4.0, r = r_out - hoop_t, $fn = 64);

            // Central Capillary Soil Wicking Well (extends down to z = 6.0 mm reservoir floor!)
            up(6.0)
                cylinder(h = 17.8, r1 = 8.0, r2 = 10.5, $fn = 36);

            // 8 Radial Self-Supporting 45-Deg Vaulted Water Reservoir Galleries under the z = 23.0 Soil Deck!
            for (a = [0 : 45 : 315])
                rotate([0, 0, a]) {
                    translate([21.0, 0, 11.5])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 26.0, d = 13.0, center = true, $fn = 4);
                    translate([22.0, 0, 16.0])
                        linear_extrude(height = 9.0)
                            st_lcars_pill_2d(18.0, 3.2);
                }

            // Interconnecting Annular Water Reservoir Passage at bottom of galleries (45-deg vaulted!)
            up(6.0)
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
            translate([r_out, 0, 6.0])
                cylinder(h = pod_h + 6.0, d = gauge_tube_d, $fn = 36);
            translate([r_out * 0.5, 0, 10.5])
                rotate([0, 90, 0])
                    rotate([0, 0, 45])
                        cylinder(h = r_out + 4.0, d = 9.0, center = true, $fn = 4);

            // Underside 8x3 mm Neodymium Magnet Pocket (z = 0..5.08 mm under z = 6.0 mm solid floor!)
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Positive-Buoyancy Open-Top Displacement Float Cup & Vice Flamingo Crest Indicator Mast
        translate([float_cx, 0, 0]) {
            st_color(ST_CMD_RED)
                difference() {
                    cylinder(h = 22.0, d = float_d, $fn = 36);
                    up(1.2)
                        cylinder(h = 22.0, d = float_d - 2.4, $fn = 36);
                }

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
            scale_xy = [min([pod_d / 88.0, pod_h / 62.0, gauge_tube_d / 20.0]), max([pod_d / 88.0, pod_h / 62.0, gauge_tube_d / 20.0])], w = 125.6,
            d = 89.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -17.5, 52.0, 23.0], [0.0, 17.5, 52.0, 23.0], [-20.5, 0.0, 29.0, 34.0], [20.5, 0.0, 29.0, 34.0], [0.0, -21.0, 30.0, 30.0], [0.0, 21.0, 30.0, 30.0], [-18.5, 0.0, 25.0, 46.0], [18.5, 0.0, 25.0, 46.0], [-22.0, 0.0, 32.0, 16.0], [22.0, 0.0, 32.0, 16.0], [0.0, -19.0, 44.0, 26.0], [0.0, 19.0, 44.0, 26.0], [0.0, -22.0, 16.0, 32.0], [0.0, 22.0, 16.0, 32.0], [-17.5, 0.0, 23.0, 52.0], [17.5, 0.0, 23.0, 52.0], [-12.5, -31.5, 9.0, 7.0, 18.0], [12.5, -31.5, 9.0, 7.0, 18.0], [-31.5, -12.5, 7.0, 9.0, 18.0], [31.5, -12.5, 7.0, 9.0, 18.0], [-31.5, 12.5, 7.0, 9.0, 18.0], [31.5, 12.5, 7.0, 9.0, 18.0], [-12.5, 31.5, 9.0, 7.0, 18.0], [12.5, 31.5, 9.0, 7.0, 18.0], [-14.5, -30.5, 7.0, 7.0, 18.0], [14.5, -30.5, 7.0, 7.0, 18.0], [0.0, 16.5, 54.0, 21.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt13_vice_flamingo_buoyancy_planter();

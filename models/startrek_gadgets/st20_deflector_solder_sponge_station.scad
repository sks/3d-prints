// ============================================================================
// Main Deflector Rotary Soldering Wire & Tip Cleaner Station
// ============================================================================
// Electronics workbench soldering helper styled after the Galaxy-class Main
// Deflector Dish. Features a central brass-wool / sponge cup, a 4-gauge
// solder wire feed rack, and a clicky rotary SMD component collar.
// Real-Life Hook: Keep your brass-wool soldering tip cleaner, solder wire spool, and flux syringe organized on one weighted 'Main Deflector Dish' soldering station.
// Problem Solved: Lightweight tin brass-wool holders slide across the bench every time you stab your hot soldering iron tip in to clean it.
// How to Use at Home: Drop a standard 55 mm brass-wool dome (or damp cellulose sponge) into the central Deflector Dish bowl, feed 0.8 mm solder wire from the side cradle, and park hot tweezers or solder tips in the outer sockets.
// What Fits: 55 mm brass-wool tip cleaner / solder sponge, solder wire, flux tube & 2× 8×3 mm bench magnets.
// Best Spot at Home: Electronics Soldering Station & Repair Mat
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Soldering Station Dimensions] */
// Base width in mm
station_w = 96.0; // [68:2:134]
// Base depth in mm
station_d = 76.0; // [54:2:106]
// Central brass-wool / tip-sponge cup diameter in mm
sponge_cup_d = 46.0; // [32:2:66]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]












module st20_deflector_solder_sponge_station() {




    base_h = 9.2;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Navy/Charcoal Workbench Plinth
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(station_w, station_d, 12.0);

            // 2. Copper-Gold Deflector Dish Rim & 16-Tooth Clicky Azimuth Ring (slimmed collar!)
            st_color(ST_BAJOR_COPPER)
                translate([0, -2.0, base_h - 0.2])
                    linear_extrude(height = 3.6, convexity = 8)
                        difference() {
                            circle(d = sponge_cup_d + 10.4, $fn = 64);
                            st_ratchet_wheel_2d((sponge_cup_d + 4.0) * 0.5, 16, 0.9);
                        }

            // 3. Sciences Blue Solder-Wire Guide Arch at rear (+Y) with Compliant Pinch Slots
            st_color(ST_SCI_BLUE)
                translate([0, station_d * 0.5 - 7.0, base_h - 0.2])
                    linear_extrude(height = 8.0, convexity = 6)
                        difference() {
                            st_rounded_rect_2d(station_w - 20.0, 10.0, 3.5);
                            for (wx = [-24.0, -8.0, 8.0, 24.0])
                                translate([wx, 0]) {
                                    circle(d = 3.2, $fn = 20);
                                    translate([0, 3.2]) square([1.8, 5.0], center = true);
                                }
                        }

            // 4. LCARS Gold Compliant Wire-Pinch Fingers on top of guide arch
            st_color(ST_LCARS_GOLD)
                translate([0, 0, base_h + 7.6])
                    linear_extrude(height = 2.0)
                        for (wx = [-24.0, -8.0, 8.0, 24.0])
                            translate([wx, station_d * 0.5 - 7.0])
                            difference() {
                                circle(d = 8.5, $fn = 24);
                                circle(d = 3.2, $fn = 20);
                                translate([0, 3.0]) square([1.8, 4.0], center = true);
                            }

            // 5. Opal Diffuser White "HOT IRON" WLED Warning Status Bars Flanking Deflector Cup
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = ER_DIFFUSER_H + 0.6, convexity = 6)
                        for (sx = [-37.0, 37.0])
                            translate([sx, 14.0])
                            st_lcars_pill_2d(10.0, 4.5);
        }

        // Central Brass-Wool / Sponge Cup
        translate([0, -2.0, 3.2])
            cylinder(h = base_h + 8.0, d = sponge_cup_d, $fn = 64);

        // Dual Side SMD / Flux Paste Wells
        for (sx = [-37.0, 37.0])
            translate([sx, -4.0, 4.0])
                cylinder(h = base_h + 2.0, d = 14.0, $fn = 32);

        // 4x Underside 8x3 mm Neodymium Magnet Pockets for heavy steel-mat stability
        for (mx = [-30.0, 30.0])
            for (my = [-20.0, 20.0])
                translate([mx, my, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([station_w / 96.0, station_d / 76.0, sponge_cup_d / 46.0]), max([station_w / 96.0, station_d / 76.0, sponge_cup_d / 46.0])], w = 96.0,
            d = 76.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 48.0, 72.0], [0.0, 0.0, 92.0, 28.0], [0.0, -30.5, 82.0, 9.0], [0.0, 30.5, 82.0, 9.0], [-41.0, 0.0, 10.0, 58.0], [41.0, 0.0, 10.0, 58.0], [0.0, -31.0, 78.0, 10.0], [0.0, 31.0, 78.0, 10.0], [0.0, -29.0, 88.0, 6.0], [0.0, 29.0, 88.0, 6.0], [0.0, 0.0, 52.0, 32.0], [0.0, -30.0, 52.0, 12.0], [0.0, 30.0, 52.0, 12.0], [-40.0, 0.0, 12.0, 32.0], [40.0, 0.0, 12.0, 32.0], [-38.5, -28.5, 9.0, 9.0], [0.0, 31.0, 76.0, 10.0, 8.0], [0.0, -31.5, 76.0, 9.0, 8.0], [-41.0, 16.5, 10.0, 23.0, 8.0], [41.0, 16.5, 10.0, 23.0, 8.0], [-40.5, -22.0, 9.0, 18.0, 8.0], [40.5, -22.0, 9.0, 18.0, 8.0], [0.0, 29.5, 50.0, 13.0, 8.0], [-29.0, 9.0, 10.0, 10.0, 8.0], [29.0, 9.0, 10.0, 10.0, 8.0], [-20.5, 26.0, 7.0, 20.0, 8.0], [-20.5, -23.0, 7.0, 6.0, 6.0], [20.5, -23.0, 7.0, 6.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st20_deflector_solder_sponge_station();

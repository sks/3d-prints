// ============================================================================
// Main Deflector Rotary Soldering Wire & Tip Cleaner Station
// ============================================================================
// Electronics workbench soldering helper styled after the Galaxy-class Main
// Deflector Dish. Features a central brass-wool / sponge cup, a 4-gauge
// solder wire feed rack, and a clicky rotary SMD component collar.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Soldering Station Dimensions] */
// Base width in mm
station_w = 96.0; // [68:2:134]
// Base depth in mm
station_d = 76.0; // [54:2:106]
// Central brass-wool / tip-sponge cup diameter in mm
sponge_cup_d = 46.0; // [32:2:66]

module st20_deflector_solder_sponge_station() {
    base_h = 14.0;

    difference() {
        union() {
            // 1. Hull Navy/Charcoal Workbench Plinth
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(station_w, station_d, 12.0);

            // 2. Copper-Gold Deflector Dish Rim & 16-Tooth Clicky Azimuth Ring
            st_color(ST_BAJOR_COPPER)
                translate([0, -2.0, base_h - 0.2])
                    linear_extrude(height = 4.2, convexity = 8)
                        difference() {
                            circle(d = sponge_cup_d + 16.0, $fn = 64);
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
                for (wx = [-24.0, -8.0, 8.0, 24.0])
                    translate([wx, station_d * 0.5 - 7.0, base_h + 7.6])
                        linear_extrude(height = 2.0)
                            difference() {
                                circle(d = 8.5, $fn = 24);
                                circle(d = 3.2, $fn = 20);
                                translate([0, 3.0]) square([1.8, 4.0], center = true);
                            }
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
}

st20_deflector_solder_sponge_station();

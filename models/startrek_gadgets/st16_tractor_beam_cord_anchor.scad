// ============================================================================
// Tractor Beam Emitter Weighted Magnetic Cable Anchor
// ============================================================================
// Everyday 4-way desktop power-cord anchor inspired by a Starship Tractor
// Beam Emitter turret. Features 4 radial compliant snap-pinch cable throats
// and 3 underside 8x3 mm neodymium magnet pockets.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tractor Emitter Dimensions] */
// Base turret diameter in mm
emitter_d = 66.0;
// Turret height in mm
emitter_h = 16.0;
// Cable channel diameter in mm
cord_d = 4.6;

module st16_tractor_beam_cord_anchor() {
    r_base = emitter_d * 0.5;

    difference() {
        union() {
            // 1. Hull Slate Turret Plinth
            st_color(ST_HULL_DARK)
                cylinder(h = 5.0, r1 = r_base, r2 = r_base - 2.0, $fn = 64);

            // 2. Sciences Blue Tractor Phase Rings
            st_color(ST_SCI_BLUE)
                translate([0, 0, 4.8])
                    cylinder(h = 6.2, r1 = r_base - 3.0, r2 = r_base - 6.0, $fn = 64);

            // 3. Starfleet Silver Emitter Crown & Warp Cyan Core
            st_color(ST_STAR_SILVER)
                translate([0, 0, 10.8])
                    cylinder(h = 5.2, r1 = r_base - 7.5, r2 = r_base - 11.5, $fn = 64);

            st_color(ST_WARP_CYAN)
                translate([0, 0, 15.8])
                    cylinder(h = 1.6, r = 11.0, $fn = 48);
        }

        // 4 Radial Compliant Pinch-Throat Cable Channels at 0, 90, 180, 270 deg
        for (a = [0, 90, 180, 270]) {
            rotate([0, 0, a])
                translate([0, 0, 4.2])
                    linear_extrude(height = 15.0, convexity = 6)
                        union() {
                            // Narrowed entry throat (clicks cable in!)
                            translate([r_base * 0.62, 0])
                                square([r_base * 0.8, cord_d * 0.78], center = true);
                            // Circular inner cable parking bay
                            translate([13.5, 0])
                                circle(d = cord_d + 0.5, $fn = 24);
                            // Compliant flexure relief slits on both sides of the throat
                            for (sy = [-1, 1])
                                translate([r_base * 0.64, sy * (cord_d * 0.85)])
                                    st_lcars_pill_2d(12.0, 1.3);
                        }
        }

        // 3x Underside 8x3 mm Magnet Pockets
        for (a = [30, 150, 270])
            rotate([0, 0, a])
                translate([16.0, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
}

st16_tractor_beam_cord_anchor();

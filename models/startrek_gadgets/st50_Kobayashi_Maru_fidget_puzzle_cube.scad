// ============================================================================
// Kobayashi Maru Concentric Clicky Rotary Gyro & Tactile Desk Fidget
// ============================================================================
// Everyday stress-relieving tactile desk fidget & coaster medallion inspired
// by the Starfleet Academy "Kobayashi Maru" command simulation. Features
// concentric clicky compliant ratchet rings, S-spring push buttons, and magnets!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Kobayashi Maru Fidget Parameters] */
// Outer tactical ring diameter in mm
fidget_d = 76.0;
// Total medallion thickness in mm
fidget_h = 8.4;
// Number of outer ratchet teeth
ratchet_teeth = 16;

module st50_Kobayashi_Maru_fidget_puzzle_cube() {
    r_out = fidget_d * 0.5;

    difference() {
        union() {
            // 1. Hull Charcoal Tactical Simulation Base Disc
            st_color(ST_HULL_DARK)
                cylinder(h = 2.6, r = r_out, $fn = 64);

            // 2. Command Red Outer 16-Tooth Internal Ratchet Ring
            st_color(ST_CMD_RED)
                translate([0, 0, 2.4])
                    linear_extrude(height = fidget_h - 2.4, convexity = 8)
                        st_internal_ratchet_2d(r_out, r_out - 6.5, ratchet_teeth, 1.2);

            // 3. Operations Gold Middle Click-Pawl Rotor & S-Spring Gyro Ring
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 0])
                    linear_extrude(height = fidget_h - 0.8, convexity = 10)
                        union() {
                            difference() {
                                circle(r = r_out - 9.0, $fn = 64);
                                circle(r = 16.0, $fn = 48);
                            }
                            // 4 Outer Compliant Click Pawls engaging the 16-tooth Command Red ring
                            for (a = [0, 90, 180, 270])
                                rotate([0, 0, a])
                                    translate([r_out - 15.0, 0])
                                        st_click_pawl_2d(8.2, 1.6, 1.1, -0.8);
                            // 4 Inner S-Curve Torsion Flexures linking to the Starfleet Delta core
                            for (a = [45, 135, 225, 315])
                                rotate([0, 0, a])
                                    translate([12.5, 0])
                                        square([8.0, 2.0], center = true);
                        }

            // 4. Starfleet Silver Central Academy Delta Button
            st_color(ST_STAR_SILVER)
                translate([0, 1.0, 0])
                    linear_extrude(height = fidget_h + 1.4, convexity = 8)
                        st_delta_2d(20.0, 26.0, 1.0);
        }

        // Underside 8x3 mm Neodymium Magnet Pocket under the center Delta
        st_mag_pocket_bottom(8.28, 3.2);
    }
}

st50_Kobayashi_Maru_fidget_puzzle_cube();

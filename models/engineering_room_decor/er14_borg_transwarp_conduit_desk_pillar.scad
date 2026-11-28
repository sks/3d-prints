// ============================================================================
// ER14: Borg Transwarp Conduit Hexagonal Desk LED Pillar
// ============================================================================
// Purpose: Desktop ambient LED monolith styled after a Borg Transwarp Conduit
//   substation column, with hexagonal emerald plasma windows, biomechanical
//   armor fins, central vertical WLED strip shaft, and rear USB cord exit.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Pillar Dimensions] */
// Hexagonal base circumdiameter (mm)
base_d = 84.0;   // [68:2:110]
// Pillar height (mm)
pillar_h = 116.0; // [85:4:165]

module er14_borg_transwarp_conduit_desk_pillar() {
    difference() {
        union() {
            // Color 1: Dark Hull Hexagonal Subspace Base & 6 Vertical Corner Buttresses
            st_color(ST_HULL_DARK) {
                cylinder(h = 8.0, d1 = base_d, d2 = base_d - 6.0, $fn = 6);

                for (a = [0 : 60 : 300])
                    rotate([0, 0, a])
                        translate([base_d * 0.34, 0, 6.0])
                            cylinder(h = pillar_h - 8.0, d = 9.0, $fn = 6);

                // Top hexagonal crown
                translate([0, 0, pillar_h - 8.0])
                    cylinder(h = 8.0, d1 = base_d * 0.74, d2 = base_d * 0.84, $fn = 6);
            }

            // Color 2: Borg Emerald Central Transwarp Energy Core Column
            st_color(ST_BORG_GREEN)
                translate([0, 0, 6.0])
                    cylinder(h = pillar_h - 10.0, d = base_d * 0.62, $fn = 6);

            // Color 3: Starfleet Grey Stepped Biomechanical Constriction Collar Rings
            st_color(ST_HULL_GREY)
                for (z_c = [20, 42, 64, 86])
                    if (z_c < pillar_h - 18)
                        translate([0, 0, z_c]) {
                            cylinder(h = 4.0, d1 = base_d * 0.62, d2 = base_d * 0.78, $fn = 6);
                            translate([0, 0, 4.0])
                                cylinder(h = 4.0, d1 = base_d * 0.78, d2 = base_d * 0.62, $fn = 6);
                        }

            // Color 4: Starfleet Silver Top Transceiver Emitter Fin Crown
            st_color(ST_STAR_SILVER)
                translate([0, 0, pillar_h - 2.0])
                    linear_extrude(height = 2.0, convexity = 6)
                        difference() {
                            circle(d = base_d * 0.76, $fn = 6);
                            circle(d = base_d * 0.44, $fn = 6);
                        }
        }

        // Full-Height Central Vertical WLED Strip Shaft (open at top)
        translate([0, 0, 4.0])
            cylinder(h = pillar_h + 2.0, d = base_d * 0.38, $fn = 6);

        // Rear 45-Degree Self-Supporting USB Power Cord Exit Arch on Z = 0
        translate([0, base_d * 0.25, -0.1])
            rotate([90, 0, 0])
                linear_extrude(height = base_d * 0.6, center = true, convexity = 4)
                    polygon([
                        [-5.5, 0],
                        [-5.5, 4.5],
                        [ 0.0, 10.0],
                        [ 5.5, 4.5],
                        [ 5.5, 0]
                    ]);

        // 3 Underside 8x3 mm Magnet Pockets on Z = 0
        for (a = [30, 150, 270])
            rotate([0, 0, a])
                translate([base_d * 0.30, 0, 0])
                    st_mag_pocket_bottom();
    }
}

er14_borg_transwarp_conduit_desk_pillar();

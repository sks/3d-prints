// ============================================================================
// Medical Hypospray Ergonomic Pocket Sanitizer & Lip-Balm Holster
// ============================================================================
// Everyday backpack & belt carabiner holster for standard 16 mm lip-balm tubes
// or pocket hand-sanitizer spray vials—modeled after a Starfleet Medical
// Hypospray! Features compliant C-spring grip ribs and a bottom push-up port.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Hypospray Holster Parameters] */
// Lip-balm / sanitizer vial diameter in mm (standard ChapStick/lip balm is 16.0 mm)
vial_bore_d = 16.5;
// Holster body height in mm
holster_h = 56.0;
// Carabiner loop bore diameter in mm
carabiner_d = 6.5;

module st43_hypospray_hand_sanitizer_clip() {
    outer_d = vial_bore_d + 7.0;

    difference() {
        union() {
            // 1. Brushed Silver Hypospray Cylindrical Chassis + Carabiner Fin
            st_color(ST_STAR_SILVER) {
                cylinder(h = holster_h, d = outer_d, $fn = 48);
                // Side Carabiner Lanyard Lug on Z=0..8 mm
                translate([-outer_d * 0.5 - 4.0, 0, 0])
                    linear_extrude(height = 8.0, convexity = 6)
                        st_rounded_rect_2d(14.0, 16.0, 4.0);
            }

            // 2. Sciences Medical Blue Ribbed Vial Collar Rings
            st_color(ST_SCI_BLUE)
                for (rz = [10.0, 22.0, 34.0])
                    translate([0, 0, rz])
                        cylinder(h = 4.5, d = outer_d + 2.4, $fn = 48);

            // 3. Command Red Top Actuator Crown Bezel
            st_color(ST_CMD_RED)
                translate([0, 0, holster_h - 4.0])
                    cylinder(h = 4.2, d1 = outer_d + 2.0, d2 = outer_d, $fn = 48);
        }

        // Central Vial / Lip-Balm Bore (from z = 3.5 mm to top)
        translate([0, 0, 3.5])
            cylinder(h = holster_h + 4.0, d = vial_bore_d, $fn = 48);

        // Front Compliant C-Spring Flexure Window (shows vial label & provides spring grip!)
        translate([outer_d * 0.45, 0, 8.0])
            linear_extrude(height = holster_h + 2.0)
                square([14.0, vial_bore_d * 0.68], center = true);

        // Bottom Finger Push-Up Access Hole + Underside 6x2 mm Magnet Pocket
        translate([-outer_d * 0.5 - 5.0, 0, -0.5])
            cylinder(h = 12.0, d = carabiner_d, $fn = 24);

        st_mag_pocket_bottom(6.28, 2.2);
    }
}

st43_hypospray_hand_sanitizer_clip();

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
vial_bore_d = 16.5; // [10.7:1.0:24.8]
// Holster body height in mm
holster_h = 56.0; // [40:2:78]
// Carabiner loop bore diameter in mm
carabiner_d = 6.5; // [3.9:0.5:10.4]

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
                    up(rz)
                        cylinder(h = 4.5, d = outer_d + 2.4, $fn = 48);

            // 3. Command Red Top Actuator Crown Bezel
            st_color(ST_CMD_RED)
                up(holster_h - 4.0)
                    cylinder(h = 4.2, d1 = outer_d + 2.0, d2 = outer_d, $fn = 48);
        }

        // Central Vial / Lip-Balm Bore (from z = 5.2 mm to top -> solid floor above underside 6x2 mm magnet!)
        up(5.2)
            cylinder(h = holster_h + 4.0, d = vial_bore_d, $fn = 48);

        // Front Compliant C-Spring Flexure & Thumb-Push Window (starts at z = 5.2 mm so thumb can push vial up!)
        translate([outer_d * 0.45, 0, 5.2])
            linear_extrude(height = holster_h + 2.0)
                square([14.0, vial_bore_d * 0.68], center = true);

        // Side Carabiner Lanyard Bore + Underside 6x2 mm Magnet Pocket
        translate([-outer_d * 0.5 - 5.0, 0, -0.5])
            cylinder(h = 12.0, d = carabiner_d, $fn = 24);

        st_mag_pocket_bottom(6.28, 2.2);
    }
}

st43_hypospray_hand_sanitizer_clip();

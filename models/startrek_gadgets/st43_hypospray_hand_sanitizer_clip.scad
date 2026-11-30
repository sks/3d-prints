// ============================================================================
// Medical Hypospray Ergonomic Pocket Sanitizer & Lip-Balm Holster
// ============================================================================
// Everyday backpack & belt carabiner holster for standard 16 mm lip-balm tubes
// or pocket hand-sanitizer spray vials—modeled after a Starfleet Medical
// Hypospray! Features compliant C-spring grip ribs and a bottom push-up port.
// Real-Life Hook: Clip a standard 16 mm lip-balm tube (ChapStick/Burt's Bees) or travel sanitizer spray to your backpack strap inside a '24th-Century Medical Hypospray' holster.
// Problem Solved: Lip balm tubes melt in pockets or sink to the bottom of a purse right when your lips are chapped.
// How to Use at Home: Slide any standard 16 mm lip-balm tube or pocket atomizer into the compliant C-clip barrel, hook a carabiner through the top ring, and click the bottom rotary dosage collar to push the balm up.
// What Fits: Standard 16 mm lip-balm tube (ChapStick / Burt's Bees) or mini spray vial + keyring/carabiner.
// Best Spot at Home: Backpack Shoulder Strap, Keychain & Winter Coat Zipper
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Hypospray Holster Parameters] */
// Lip-balm / sanitizer vial diameter in mm (standard ChapStick/lip balm is 16.0 mm)
vial_bore_d = 16.5; // [10.7:1.0:24.8]
// Holster body height in mm
holster_h = 56.0; // [40:2:78]
// Carabiner loop bore diameter in mm
carabiner_d = 6.5; // [3.9:0.5:10.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st43_hypospray_hand_sanitizer_clip() {


    outer_d = vial_bore_d + 7.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vial_bore_d / 16.5, holster_h / 56.0, carabiner_d / 6.5]), max([vial_bore_d / 16.5, holster_h / 56.0, carabiner_d / 6.5])], w = 34.5,
            d = 25.9,
            h = 1.3,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[-8.5, 0.0, 7.0, 10.0], [7.0, 0.0, 4.0, 10.0], [0.0, -7.0, 10.0, 4.0], [0.0, 7.0, 10.0, 4.0], [0.0, -7.5, 6.0, 5.0], [7.5, 0.0, 5.0, 6.0], [0.0, 7.5, 6.0, 5.0], [-4.0, -6.0, 4.0, 4.0], [4.0, -6.0, 4.0, 4.0], [-6.0, 4.0, 4.0, 4.0], [6.0, 4.0, 4.0, 4.0], [-6.0, -4.0, 4.0, 4.0], [6.0, -4.0, 4.0, 4.0], [-4.0, 6.0, 4.0, 4.0], [4.0, 6.0, 4.0, 4.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st43_hypospray_hand_sanitizer_clip();

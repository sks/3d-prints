// ============================================================================
// Delta Shield Snap-Click AirTag & Keychain Holder
// ============================================================================
// Everyday Apple AirTag (32x8 mm) keychain & backpack tracker fob styled as a
// Starfleet Delta Combadge. Features 3 radial compliant snap-claws that click
// over the AirTag rim and an underside 6x2 mm magnet for magnetic key-racks.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [AirTag Fob Dimensions] */
// AirTag cavity diameter in mm (standard AirTag is 31.9 mm)
airtag_d = 32.35; // [21.0:1.0:48.5]
// AirTag cavity height in mm
airtag_h = 8.2; // [4.9:0.5:13.1]
// Keyring lanyard hole diameter in mm
keyring_hole_d = 5.4; // [3.2:0.5:8.6]

module st08_combadge_airtag_keyfob() {
    base_h = 4.6;
    wall_h = 6.8;

    difference() {
        union() {
            // 1. LCARS Gold Oval Combadge Backing Medallion
            st_color(ST_LCARS_GOLD)
                linear_extrude(height = base_h, convexity = 6)
                    scale([1.15, 1.0])
                        circle(d = 46.0, $fn = 64);

            // 2. Starfleet Silver Delta Frame, AirTag Bezel Ring & Reinforced Keyring Apex Boss
            st_color(ST_STAR_SILVER) {
                translate([0, 2.0, 0])
                    linear_extrude(height = base_h + wall_h, convexity = 8)
                        st_delta_2d(48.0, 62.0, 1.5);
                translate([0, -1.0, 0])
                    cylinder(h = base_h + wall_h, d = airtag_d + 5.6, $fn = 64);
                // Reinforced keyring boss at apex so keyring bore has >= 3.2 mm wall thickness
                translate([0, 25.0, 0])
                    cylinder(h = base_h + wall_h, d = keyring_hole_d + 6.6, $fn = 36);
            }
        }

        // Central AirTag Pocket
        translate([0, -1.0, base_h])
            cylinder(h = wall_h + 2.0, d = airtag_d, $fn = 64);

        // 3 Pairs of Radial Cantilever Relief Slits flanking the 3 snap-claws at 30, 150, 270 deg
        for (a = [30, 150, 270])
            for (da = [-14, 14])
                translate([0, -1.0, base_h + 1.0])
                    rotate([0, 0, a + da])
                        translate([airtag_d * 0.5 + 1.4, 0, 0])
                            linear_extrude(height = wall_h + 2.0)
                                square([4.5, 1.3], center = true);

        // Top Apex Keyring / Carabiner Bore
        translate([0, 25.0, -0.5])
            cylinder(h = base_h + wall_h + 2.0, d = keyring_hole_d, $fn = 28);

        // Underside 6x2 mm Neodymium Magnet Pocket for sticking keys to steel surfaces
        translate([0, -1.0, 0])
            st_mag_pocket_bottom(6.28, 2.2);
    }

    // 3 Compliant Snap-Detent Retaining Lips fused into the inner AirTag cantilever claws
    st_color(ST_HULL_DARK)
        translate([0, -1.0, 0])
            zrot_copies(rots = [30, 150, 270])
                    translate([airtag_d * 0.5 + 0.15, 0, base_h + wall_h - 1.4])
                        sphere(r = 1.0, $fn = 16);
}

st08_combadge_airtag_keyfob();

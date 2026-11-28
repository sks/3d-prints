// ============================================================================
// Matter/Antimatter Warp Core Rotary Hex-Bit & Driver Tower
// ============================================================================
// Everyday 12-bit 1/4-inch (6.35 mm) and 4 mm precision screwdriver bit
// carousel styled after the Enterprise-D Matter/Antimatter Warp Core.
// Features an 8-tooth clicky rotary bit ring and magnetic bit retention.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Warp Core Bit Tower Parameters] */
// Base diameter in mm
core_base_d = 74.0;
// Standard hex bit socket across-flats in mm (6.55 for 1/4" bits, 4.2 for 4mm bits)
hex_bit_af = 6.6;
// Number of hex bit sockets around the reaction chamber ring
bit_count = 10;

module st12_warp_core_screwdriver_carousel() {
    r_base = core_base_d * 0.5;
    rotor_cx = core_base_d + 10.0;

    union() {
        // PART A: Warp Core Reaction Chamber Base with 8-Tooth Clicky Ratchet & Axle
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    cylinder(h = 5.0, r = r_base, $fn = 64);

                // Warp Plasma Cyan Ribbed Intercooler Column
                st_color(ST_WARP_CYAN)
                    for (iz = [0 : 2])
                        translate([0, 0, 4.8 + iz * 5.0])
                            cylinder(h = 3.6, r1 = 17.5, r2 = 16.0, $fn = 48);

                // Gunmetal Constriction Collars
                st_color(ST_HULL_GREY)
                    translate([0, 0, 4.8])
                        cylinder(h = 15.0, r = 14.5, $fn = 48);

                // LCARS Gold Dilithium Articulation Crown & Rotary Axle
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(19.6, 5.6, 9.0, 12.0, 2.2);
            }

            // Central Screwdriver Handle / Bit Extender Silo in top of axle
            translate([0, 0, 14.0])
                linear_extrude(height = 18.0)
                    st_hex_2d(hex_bit_af);

            // 3x Underside 8x3 mm Magnet Pockets to magnetize bits & anchor tower
            for (a = [0, 120, 240])
                rotate([0, 0, a])
                    translate([16.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Magnetic Constriction Ring Holding 10 Hex Bits (Z=0)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        cylinder(h = 12.0, r = r_base - 2.0, $fn = 64);

                    // Top Command Red Warp Field Index Ring
                    st_color(ST_CMD_RED)
                        translate([0, 0, 11.8])
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    circle(r = r_base - 3.5, $fn = 64);
                                    circle(r = 18.5, $fn = 48);
                                }
                }

                // Center clearance bore to slip over the Warp Core column
                translate([0, 0, -0.5])
                    cylinder(h = 16.0, r = 18.2, $fn = 48);

                // 10 Hex Screwdriver Bit Sockets around the perimeter
                for (i = [0 : bit_count - 1])
                    rotate([0, 0, i * 360 / bit_count])
                        translate([r_base - 9.5, 0, 2.2])
                            linear_extrude(height = 14.0)
                                st_hex_2d(hex_bit_af);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_base - 1.5, 0], [rotor_cx - (r_base - 2.0) + 1.5, 0], 2.4, 1.0);
    }
}

st12_warp_core_screwdriver_carousel();

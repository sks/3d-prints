// ============================================================================
// Matter/Antimatter Warp Core Rotary Hex-Bit & Driver Tower
// ============================================================================
// Everyday 12-bit 1/4-inch (6.35 mm) and 4 mm precision screwdriver bit
// carousel styled after the Enterprise-D Matter/Antimatter Warp Core.
// Features an 8-tooth clicky rotary bit ring and magnetic bit retention.
// Real-Life Hook: Spin 12 of your go-to 1/4" and 4 mm precision screwdriver bits around a desktop 'Matter/Antimatter Warp Core' rotary tower.
// Problem Solved: Plastic bit strips are hard to pry open with one hand when you're holding a 3D-printed assembly together.
// How to Use at Home: Snip the breakaway sprue, snap the rotary bit carousel onto the central split-fork axle post, and drop 12 hex driver bits into the magnetized vertical sockets so you can spin any bit directly to your fingertips.
// What Fits: 12× 1/4" (6.35 mm) & 4 mm precision hex screwdriver bits & 2× 8×3 mm bit-magnetizing base magnets.
// Best Spot at Home: Electronics Repair Bench & 3D Printer Tool Station
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Warp Core Bit Tower Parameters] */
// Base diameter in mm
core_base_d = 74.0; // [52:2:104]
// Standard hex bit socket across-flats in mm (6.55 for 1/4" bits, 4.2 for 4mm bits)
hex_bit_af = 6.6; // [4.0:0.5:10.6]
// Number of hex bit sockets around the reaction chamber ring
bit_count = 10; // [5:1:20]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st12_warp_core_screwdriver_carousel() {



    base_h = 5.8;
    r_bit_ring = max(
        core_base_d * 0.5 - 9.5,
        18.2 + hex_bit_af * 0.6 + DOM_BORDER_WALL + 2.5,
        (hex_bit_af * 1.155 + DOM_BORDER_WALL) / (2.0 * sin(180.0 / bit_count))
    );
    r_base = max(core_base_d * 0.5, r_bit_ring + 9.5);
    rotor_cx = dom_adjacent_center(r_base * 2.0, r_base - 2.0, 12.0);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Warp Core Reaction Chamber Base with 10-Tooth Clicky Ratchet & Axle
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    cylinder(h = base_h, r = r_base, $fn = 64);

                // Lower 10-Tooth Clicky Ratchet Ring engaging the rotary bit carousel
                st_color(ST_SCI_BLUE)
                    up(base_h - 0.2)
                        linear_extrude(height = 3.2, convexity = 8)
                            st_ratchet_wheel_2d(16.8, bit_count, 0.85);

                // Reusable 3-Crest Circular Harmonic Wave Track under the 10 Hex-Bit Silos (r = r_base - 9.5):
                // Undulates all 10 screwdriver bits in a 3-wave plasma pulse and pops up the front bit (-Y / 270 deg) by +6.5 mm!
                st_circular_wave_track_3d(
                    r_in = r_base - 13.0,
                    r_out = r_base - 6.0,
                    base_z = base_h - 0.2,
                    low_h = 0.8,
                    lift_h = 6.5,
                    lobes = 3,
                    phase_deg = 270.0,
                    track_color = ST_LCARS_AMBER
                );

                // Warp Plasma Cyan Ribbed Intercooler Column
                st_color(ST_WARP_CYAN)
                    for (iz = [0 : 2])
                        up(base_h + 3.2 + iz * 4.6)
                            cylinder(h = 3.2, r1 = 17.5, r2 = 16.0, $fn = 48);

                // Gunmetal Constriction Collars
                st_color(ST_HULL_GREY)
                    up(base_h - 0.2)
                        cylinder(h = 17.0, r = 14.5, $fn = 48);

                // LCARS Gold Dilithium Articulation Crown & Rotary Axle
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h + 16.6, 5.6, 9.0, 12.0, 2.2);
            }

            // Central Screwdriver Handle / Bit Extender Silo in top of axle
            up(16.0)
                linear_extrude(height = 20.0)
                    st_hex_2d(hex_bit_af);

            // 3x Underside 8x3 mm Magnet Pockets to magnetize bits & anchor tower
            zrot_copies(rots = [0, 120, 240])
                    translate([16.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Magnetic Constriction Ring Holding 10 Through-Bore Hex Bits & 45-Deg Wave-Cam Annulus (Z=0)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        cylinder(h = 16.0, r = r_base - 2.0, $fn = 64);

                    // Top Command Red Warp Field Index Ring
                    st_color(ST_CMD_RED)
                        up(15.8)
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    circle(r = r_base - 3.5, $fn = 64);
                                    circle(r = 18.5, $fn = 48);
                                }
                }

                // Center clearance bore to slip over the Warp Core column
                translate([0, 0, -0.5])
                    cylinder(h = 20.0, r = 18.2, $fn = 48);

                // Underside 45-Deg Vaulted Annular Wave-Track Clearance Groove (clears Part A's 3-crest circular wave track!)
                rotate_extrude(convexity = 6, $fn = 64)
                    polygon([
                        [r_base - 13.4, -0.2],
                        [r_base -  5.6, -0.2],
                        [r_base -  5.6,  8.0],
                        [r_base -  9.5, 11.9],
                        [r_base - 13.4,  8.0]
                    ]);

                // 3 Compliant Flexure Relief Slits behind the inner click-detent nubs
                zrot_copies(rots = [0, 120, 240])
                        translate([19.6, 0, -0.5])
                            linear_extrude(height = 4.0)
                                st_lcars_pill_2d(1.3, 9.0);

                // 10 Through-Bore Hex Screwdriver Bit Silos around the perimeter (bits rest on Part A's 3-crest wave track!)
                zrot_copies(n = bit_count)
                        translate([r_base - 9.5, 0, -0.5])
                            linear_extrude(height = 20.0)
                                st_hex_2d(hex_bit_af);
            }

            // 3 Inward Compliant Click-Detent Nubs engaging Part A's 10-tooth ratchet ring
            st_color(ST_LCARS_AMBER)
                zrot_copies(rots = [0, 120, 240])
                        translate([18.1, 0, 0])
                            cylinder(h = 3.0, r = 0.85, $fn = 16);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_base - 1.5, 0], [rotor_cx - (r_base - 2.0) + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([core_base_d / 74.0, hex_bit_af / 6.6, bit_count / 10]), max([core_base_d / 74.0, hex_bit_af / 6.6, bit_count / 10])], w = 156.0,
            d = 74.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[4.0, 0.0, 12.0, 68.0], [-20.5, 0.0, 13.0, 46.0], [26.5, 0.0, 9.0, 34.0], [-12.0, 0.0, 44.0, 16.0], [10.5, -16.5, 25.0, 21.0], [10.5, 16.5, 25.0, 21.0], [0.0, -25.5, 34.0, 11.0], [0.0, 25.5, 34.0, 11.0], [-22.5, 0.0, 17.0, 34.0], [28.0, 0.0, 12.0, 20.0], [-18.5, 0.0, 9.0, 54.0], [24.5, 0.0, 5.0, 46.0], [0.0, -26.5, 26.0, 13.0], [0.0, 26.5, 26.0, 13.0], [-23.5, 0.0, 19.0, 26.0], [0.0, -27.0, 10.0, 16.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st12_warp_core_screwdriver_carousel();

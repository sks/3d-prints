// ============================================================================
// Transporter Room 3 Hotend, Nozzle & Hex-Key Magnetic Dock
// ============================================================================
// Everyday 3D-printer maintenance station styled after the 6-pad Starfleet
// Transporter Platform. Holds spare nozzles, hex wrenches, tweezers, and a
// glue stick on 6 glowing hex pads backed by 6x 8x3 mm neodymium magnets.
// Real-Life Hook: Organize 6 spare Bambu/E3D hotends or nozzles, 4 hex keys (1.5–3.0 mm), and silicone socks on a 'Transporter Room 3' maintenance pad.
// Problem Solved: Spare 0.2 mm, 0.4 mm, and 0.6 mm hotends roll around tool drawers where their delicate thermistor wires get crushed.
// How to Use at Home: Stand up to 6 nozzles or complete hotend assemblies onto the 6 numbered Transporter Pad sockets, slot your 1.5 mm and 2.0 mm Allen keys into the rear pillar bores, and rotate the confinement ring to indicate which nozzle size is currently installed on your printer!
// What Fits: 6× 3D-printer nozzles/hotends, 4× hex Allen keys, 1/4" bits & 2× 8×3 mm base magnets.
// Best Spot at Home: 3D Printer Maintenance Shelf & Enclosure Top
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Transporter Dock Dimensions] */
// Platform outer diameter in mm
platform_d = 106.0; // [74:2:148]
// Central glue-stick or lubricant holder diameter in mm
center_cup_d = 29.5; // [19.2:1.0:44.2]
// Hex tool / nozzle socket diameter in mm
pad_socket_d = 7.4; // [4.4:0.5:11.8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module st19_transporter_pad_nozzle_dock() {





    base_h = 6.6;
    cup_wall = max(1.8, fdm_shape_wall_t("cyl", center_cup_d, "structural")); // Thin cylindrical cup hoop
    pad_r = 32.0;
    allen_diams = [2.2, 2.7, 3.2, 3.7, 4.2, 5.2];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Dark Slate Transporter Chamber Deck with Stepped Rim & Elevated z = 10.8 mm Confinement Ring Shelf
            //    (elevated 1.2 mm above the z = 9.6 mm Transporter Pads and inside r = 21.0 mm Allen key bores!)
            st_color(ST_HULL_DARK) {
                cylinder(h = base_h, d = platform_d, $fn = 72);
                up(base_h - 0.2)
                    cylinder(h = 10.0, d = center_cup_d + 2.0 * cup_wall, $fn = 48);
                // Support-free 45-deg tapered bearing shelf at z = base_h + 4.2 = 10.8 mm for Part B wave ring
                up(base_h + 1.2)
                    cylinder(h = 3.0, r1 = center_cup_d * 0.5 + cup_wall, r2 = center_cup_d * 0.5 + cup_wall + 4.0, $fn = 48);
            }

            // 2. Warp Plasma Cyan 6-Pad Concentric Hexagonal Transporter Pads
            st_color(ST_WARP_CYAN)
                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = 3.2, convexity = 6)
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a])
                                translate([pad_r, 0])
                                st_hex_2d(22.0);

            // 3. LCARS Gold Transporter Console Rim, Pad Rings & Elevated 12-Tooth Annular Confinement Ratchet Collar
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = 1.6)
                        difference() {
                            circle(d = platform_d - 3.0, $fn = 72);
                            circle(d = platform_d - 8.0, $fn = 72);
                        }
                up(base_h + 4.0)
                    linear_extrude(height = 2.8, convexity = 8)
                        difference() {
                            st_ratchet_wheel_2d(center_cup_d * 0.5 + cup_wall + 0.95, 12, 0.85);
                            circle(d = center_cup_d + 0.4, $fn = 48);
                        }
                up(base_h + 9.6)
                    linear_extrude(height = 1.6)
                        difference() {
                            circle(d = center_cup_d + 2.0 * cup_wall, $fn = 48);
                            circle(d = center_cup_d, $fn = 48);
                        }
            }
        }

        // Central Glue-Stick / Small Tool Cup
        up(3.0)
            cylinder(h = base_h + 12.0, d = center_cup_d, $fn = 48);

        // 6 Precision Nozzle / 1/4" Bit Sockets centered on the 6 Transporter Pads
        // Starts at z = 6.2 mm -> solid 0.95 mm septum floor above all 6 underside magnets!
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([pad_r, 0, 6.2])
                    cylinder(h = base_h + 6.0, d = pad_socket_d, $fn = 28);

        // 6 Dedicated Allen / Hex Wrench Sockets (1.5, 2.0, 2.5, 3.0, 4.0, 5.0 mm keys) between the pads
        for (i = [0 : 5])
            rotate([0, 0, i * 60 + 30])
                translate([24.0, 0, 3.0])
                    cylinder(h = base_h + 4.0, r = st_poly_r(allen_diams[i] * 0.5, 24), $fn = 24);

        // 6x Underside 8x3 mm Neodymium Magnet Pockets directly beneath the 6 pads!
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([pad_r, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }

    // PART B: Rotary 3-Crest Annular Confinement Harmonic Wave Ring on Z = 0
    // (snaps onto the elevated z = 10.8 mm central cup shelf: 1.2 mm above Transporter Pads and inside r = 21.0 mm Allen key bores!)
    r_ring_in  = center_cup_d * 0.5 + cup_wall + 1.65;
    r_ring_out = r_ring_in + 3.35;
    ring_cx    = platform_d * 0.5 + r_ring_out + 7.0;

    translate([ring_cx, 0, 0]) {
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = 3.2, convexity = 6)
                        difference() {
                            circle(r = r_ring_out, $fn = 64);
                            circle(r = r_ring_in, $fn = 48);
                        }
                st_circular_wave_track_3d(
                    r_in = r_ring_in + 0.3,
                    r_out = r_ring_out - 0.3,
                    base_z = 3.0,
                    low_h = 0.6,
                    lift_h = 4.6,
                    lobes = 3,
                    phase_deg = 180.0,
                    track_color = ST_WARP_CYAN,
                    crest_color = ST_LCARS_GOLD
                );
            }
            // 3 Compliant Flexure Relief Slits behind the inward detent nubs
            zrot_copies(rots = [0, 120, 240])
                translate([r_ring_in + 1.25, 0, -0.2])
                    linear_extrude(height = 4.2)
                        st_lcars_pill_2d(1.15, 7.6);
        }
        st_color(ST_LCARS_GOLD)
            zrot_copies(rots = [0, 120, 240])
                translate([r_ring_in - 0.15, 0, 0])
                    cylinder(h = 2.7, r = 0.85, $fn = 16);
    }

    // First-Layer Z=0 Breakaway Print Sprue uniting Part A & Part B
    st_color(ST_HULL_DARK)
        st_breakaway_sprue(
            [platform_d * 0.5 - 1.5, 0],
            [ring_cx - r_ring_out + 1.2, 0],
            2.4,
            1.0
        );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 156.1,
            d = 106.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -40.0, 46.0, 12.0], [0.0, 40.0, 46.0, 12.0], [-32.5, 18.5, 17.0, 25.0], [32.5, 18.5, 17.0, 25.0], [-33.0, -18.5, 16.0, 25.0], [33.0, -18.5, 16.0, 25.0], [-43.0, 0.0, 10.0, 36.0], [43.0, 0.0, 10.0, 36.0], [0.0, 19.0, 92.0, 4.0], [0.0, 38.5, 20.0, 23.0], [0.0, -39.0, 20.0, 22.0], [-25.0, -19.0, 42.0, 6.0], [-21.5, 0.0, 9.0, 16.0], [21.5, 1.0, 9.0, 16.0], [25.0, -19.5, 42.0, 5.0], [0.0, -37.5, 62.0, 7.0], [0.0, 0.0, 22.0, 22.0, 1.7], [0.0, 0.0, 30.0, 12.0, 1.7], [0.0, 0.0, 12.0, 30.0, 1.7], [20.5, -12.0, 5.0, 6.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st19_transporter_pad_nozzle_dock();

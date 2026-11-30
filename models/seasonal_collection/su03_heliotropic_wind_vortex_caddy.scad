// ============================================================================
// SU03: Heliotropic Wind-Vortex Desk Turbine & Coastal Media Caddy
// ============================================================================
// Purpose: Kinetic vertical-axis Savonius wind-vortex desk spinner paired with
//   a summer coastal travel media & charging dock. Features a 6-blade helical
//   wind turbine rotor that snaps onto a compliant split-fork axle with 12-
//   tooth rotary ratchet feedback, 3 full-size SD slots (25.0 x 2.65 mm), 3
//   MicroSD slots (11.8 x 1.65 mm), 2 USB-A & 2 USB-C parking sockets, and a
//   front open-throat compliant charging cable jaw.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), LCARS Gold (#f59e0b), Operations Amber (#f97316),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: Tame your camera SD cards, USB drives, and charging cable under a breezy helical wind turbine that spins with a satisfying ratchet click.
// Problem Solved: Tiny MicroSD cards, full-size camera SD cards, and USB-C adapters vanish into desk clutter the moment you unpack from a trip.
// How to Use at Home: Park 3 SD cards, 3 MicroSD cards, 2 USB-A flash drives, and 2 USB-C dongles in the precision-calibrated coastal slots, and snap your daily charging cord into the front pinch jaw. Give the 6-blade helical Savonius turbine a spin during video renders for instant tactile ASMR relief—or let a desk fan spin it. (Cut-Open Essence Inside: Heliotropic Bloom — a 3D golden sunflower blossom turning toward a swirling cyan summer breeze ribbon inside the cut-open coastal wind alcove.)
// What Fits: 3× SD cards, 3× MicroSD cards, 2× USB-A drives, 2× USB-C dongles & 4.4 mm USB-C cable.
// Best Spot at Home: Photographer / Creator Desk & Travel Unpacking Station
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Wind-Vortex Media Caddy Dimensions] */
// Coastal media caddy width (mm)
caddy_w = 118.0; // [98:2:156]
// Coastal media caddy depth (mm)
caddy_d = 74.0;  // [60:2:102]
// Turbine rotor outer diameter (mm)
rotor_d = 44.0;  // [36:2:58]
// Number of helical Savonius wind blades
blade_count = 6; // [4:1:8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module su03_savonius_blade_2d(r_hub = 8.5, r_tip = 21.0, w_blade = 4.6) {
    hull() {
        translate([r_hub, 0])
            circle(d = w_blade, $fn = 20);
        translate([(r_hub + r_tip) * 0.55, 3.8])
            circle(d = w_blade + 0.8, $fn = 20);
        translate([r_tip, 1.2])
            circle(d = 2.4, $fn = 16);
    }
}

module su03_heliotropic_wind_vortex_caddy() {


    base_h = 5.8;
    deck_h = 13.4;
    r_rotor = rotor_d * 0.5;
    rotor_cx = caddy_w * 0.5 + r_rotor + 8.0;
            // PART A: Coastal Media Vault, Calibrated SD/MicroSD/USB Bays, Cable Jaw & Wind Pedestal

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Base Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            st_rounded_rect_2d(caddy_w, caddy_d, 10.0);

                    // Sciences Blue Elevated Media Deck & Central Wind Pedestal (z = 5.6..15.0 mm)
                    st_color(ST_SCI_BLUE) {
                        up(base_h - 0.2)
                            linear_extrude(height = deck_h - base_h + 0.2, convexity = 6)
                                st_rounded_rect_2d(caddy_w - 3.6, caddy_d - 3.6, 8.5);
                        translate([0, 1.0, deck_h - 0.2])
                            cylinder(h = 4.2, r1 = 15.0, r2 = 12.8, $fn = 48);
                    }

                    // LCARS Gold Coastal Sun Trim, External Ratchet Ring & Compliant Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        translate([0, 1.0, deck_h + 3.8])
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        translate([0, 1.0, 0])
                            st_rotary_axle_post(deck_h + 4.0, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // 3x Calibrated Full-Size SD Card Slots on Left Wing (25.0 x 2.65 mm, depth 11.5 mm)
                translate([0, 0, deck_h - 11.0])
                    linear_extrude(height = 13.0)
                        for (sy = [-12.0, 0.0, 12.0])
                            translate([-38.0, sy])
                            st_rounded_rect_2d(25.0, 2.65, 0.5);

                // 3x Calibrated MicroSD Card Slots beside Full-Size SD Slots (11.8 x 1.65 mm, depth 8.0 mm)
                translate([0, 0, deck_h - 7.5])
                    linear_extrude(height = 9.5)
                        for (sy = [-12.0, 0.0, 12.0])
                            translate([-38.0, sy + 5.5])
                            st_rounded_rect_2d(11.8, 1.65, 0.4);

                // 2x USB-A Flash-Drive Parking Sockets on Right Wing (12.6 x 5.0 mm, depth 10.5 mm)
                translate([0, 0, deck_h - 10.0])
                    linear_extrude(height = 12.0)
                        for (sy = [-8.0, 10.0])
                            translate([38.0, sy])
                            st_rounded_rect_2d(12.6, 5.0, 0.8);

                // 2x USB-C Dongle Parking Sockets on Right Wing (9.0 x 3.1 mm, depth 8.5 mm)
                translate([0, 0, deck_h - 8.0])
                    linear_extrude(height = 10.0)
                        for (sy = [-18.0, 1.0])
                            translate([38.0, sy])
                            st_rounded_rect_2d(9.0, 3.1, 0.7);

                // Recessed Coastal Accessory & Lens-Cap Valet Wells in unused upper deck zones (Rule 8.1: 1.85 mm walls)
                translate([0, 0, base_h + 1.2])
                    linear_extrude(height = 10.0)
                        for (sx = [-1, 1])
                            translate([sx * 21.0, -14.0])
                            st_rounded_rect_2d(18.0, 18.0, 4.0);
                translate([0, 0, base_h + 1.2])
                    linear_extrude(height = 10.0)
                        for (sx = [-1, 1])
                            translate([sx * 21.0, 18.0])
                            st_rounded_rect_2d(16.0, 20.0, 4.0);

                // Front Open-Throat Compliant USB-C Charging Cable Jaw at (0, -24)
                translate([0, -24.5, base_h])
                    linear_extrude(height = deck_h - base_h + 2.0, convexity = 6)
                        st_pass_through_cable_jaw_2d(dock_depth = 24.0, cord_d = 4.4, throat_ratio = 0.78);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-22.0, 22.0])
                    translate([mx, 18.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Summer Heliotropic Sunflower Alcove ("Blooming Sunflower & Zephyr Breeze Swirl") on Rear Outer Perimeter
            alcove_y = max(dom_edge_inset(caddy_d, 8.5, 2.25), 1.0 + r_rotor + 4.25 + DOM_MARGIN_SWEPT_CLEAR);
            mech_assert_rotary_clearance([0, 1.0], r_rotor, [0, alcove_y], 4.25, 1.0, "su03_sunflower_alcove");
            translate([0, alcove_y, deck_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 8.5,
                    h_wall = 9.0,
                    shell_color = ST_SCI_BLUE,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_su03_summer_heliotropic();
            }

            // PART B: Heliotropic 6-Blade Helical Wind-Vortex Turbine Rotor on Z = 0
            translate([rotor_cx, 0, 0]) {
                difference() {
                    union() {
                        // Lower rotor base disc & 6 curved Savonius wind blades
                        st_color(ST_WARP_CYAN) {
                            linear_extrude(height = 2.6, convexity = 6)
                                union() {
                                    circle(r = 12.0, $fn = 48);
                                    for (bi = [0 : blade_count - 1])
                                        rotate([0, 0, bi * 360 / blade_count])
                                            su03_savonius_blade_2d(8.4, r_rotor, 3.6);
                                }
                            // Helical twisted upper wind-catcher vanes (100% self-supporting)
                            up(2.4)
                                linear_extrude(height = 14.6, twist = -42, slices = 28, convexity = 8)
                                    union() {
                                        circle(r = 11.2, $fn = 40);
                                        for (bi = [0 : blade_count - 1])
                                            rotate([0, 0, bi * 360 / blade_count])
                                                su03_savonius_blade_2d(8.2, r_rotor - 1.2, 3.2);
                                    }
                        }
                        // Operations Amber Solar Hub Crown
                        st_color(ST_LCARS_AMBER)
                            up(16.8)
                                cylinder(h = 2.0, r1 = 10.6, r2 = 8.4, $fn = 40);
                    }
                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 19.0
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_WARP_CYAN)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprue connecting Part B (Turbine) to Part A (Caddy)
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [caddy_w * 0.5 - 1.2, 0],
                    [rotor_cx - r_rotor + 1.4, 0],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([caddy_w / 118.0, caddy_d / 74.0, rotor_d / 44.0, blade_count / 6]), max([caddy_w / 118.0, caddy_d / 74.0, rotor_d / 44.0, blade_count / 6])], w = 171.2,
            d = 74.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[3.0, -11.5, 54.0, 47.0], [0.0, 29.5, 102.0, 11.0], [0.0, -24.0, 110.0, 18.0], [51.5, 0.0, 11.0, 58.0], [0.0, 0.0, 32.0, 70.0], [-42.5, 22.0, 29.0, 14.0], [-13.5, -6.0, 87.0, 6.0], [-13.5, 6.0, 87.0, 6.0], [41.5, 23.5, 27.0, 19.0], [16.5, 1.0, 81.0, 10.0], [-54.5, 0.0, 5.0, 58.0], [0.0, -25.0, 102.0, 20.0], [14.5, -23.0, 77.0, 22.0], [-40.5, 27.5, 29.0, 11.0], [0.0, -10.5, 36.0, 49.0], [0.0, 28.5, 36.0, 13.0], [3.5, -11.5, 53.0, 47.0, 4.8], [0.0, 29.5, 102.0, 11.0, 4.8], [0.0, -28.0, 106.0, 12.0, 4.8], [51.5, 0.0, 11.0, 58.0, 4.8], [0.0, 0.0, 32.0, 70.0, 4.8], [-42.5, 22.0, 29.0, 14.0, 4.8], [-13.0, -22.0, 88.0, 14.0, 4.8], [-13.5, -6.0, 87.0, 6.0, 4.8], [-13.5, 6.0, 87.0, 6.0, 4.8], [41.0, 24.0, 26.0, 18.0, 4.8], [38.0, -8.0, 14.0, 6.0, 1.7], [38.0, 10.0, 14.0, 6.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

su03_heliotropic_wind_vortex_caddy();

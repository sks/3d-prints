// ============================================================================
// CE07: Lunar New Year Ba-Gua 12-Zodiac Fortune Wheel & Red-Envelope Dock
// ============================================================================
// Purpose: Lunar New Year (Spring Festival / Chunjie) octagonal Ba-Gua
//   prosperity centerpiece, Hongbao red-envelope display cradle, and 12-Zodiac
//   click-detent fortune wheel. Combines an octagonal Ba-Gua base with a rear
//   94.0 mm Hongbao red-envelope slot, a 0.80 mm translucent Opal Diffuser
//   White festive lantern WLED bar, a 12-stop outer internal ratchet + central
//   12-tooth sun ratchet, and a right-side-up Lucky Cash Coin 12-Zodiac Rotor.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Alliance N7 Crimson (#dc2626),
//   LCARS Gold (#f59e0b), Operations Amber (#f97316), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Display lucky Hongbao red envelopes in an octagonal Ba-Gua stand while family and guests spin the 12-Zodiac Lucky Cash Coin wheel for New Year fortune.
// Problem Solved: Red envelopes get stacked in messy piles during Lunar New Year visits, and festive table decor rarely offers an interactive game for guests.
// How to Use at Home: Stand your lucky Hongbao red envelopes upright in the tilted 94 mm crimson arch (topped with a glowing 0.80 mm lantern diffuser bar), and snap the golden Lucky Cash Coin rotor onto the center ratchet post. Spin the wheel with a satisfying click to land on one of the 12 Earthly Branch Zodiac animals. (Cut-Open Essence Inside: Joy of Family Reunion — a 3D golden Yuanbao boat ingot (Sycee), spinning jade Dragon Pearl of wisdom, and twin crimson reunion lanterns inside the cut-open Moon-Gate pavilion.)
// What Fits: Standard Hongbao red envelopes / greeting cards (up to 94 mm wide), NTAG215 NFC sticker & 2× 8×3 mm magnets.
// Best Spot at Home: Lunar New Year Entryway Table, Living Room Tea Table & Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Lunar New Year Ba-Gua & Envelope Dimensions] */
// Octagonal Ba-Gua plinth span across flats (mm)
octagon_d = 98.0;    // [82:2:136]
// Standard Hongbao red-envelope cradle width (mm)
card_bay_w = 94.0;   // [92.0:0.5:96.5]
// Number of Earthly Branch Zodiac click stops
zodiac_stops = 12;   // [12:1:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module ce07_lunar_new_year_bagua_fortune_spinner_envelope_dock() {


    r_out = octagon_d * 0.5;
    base_h = 5.8;
    rotor_r = 28.0;
    rotor_cx = r_out + rotor_r + 8.0;
            // PART A: Octagonal Ba-Gua Plinth, Hongbao Red-Envelope Cradle, WLED Bar & Zodiac Ratchet

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Octagonal Ba-Gua Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            union() {
                                st_rounded_rect_2d(octagon_d + 8.0, octagon_d, 14.0);
                                translate([0, -45.0])
                                    st_rounded_rect_2d(26.0, 12.0, 4.0);
                            }

                    // Alliance N7 Crimson Rear Hongbao Red-Envelope Arch (1.9 mm Arachne walls) & 12-Zodiac Internal Ratchet Ring
                    st_color(ER_N7_CRIMSON) {
                        translate([0, 32.0, base_h - 0.2])
                            linear_extrude(height = 16.0, convexity = 6)
                                st_rounded_rect_2d(card_bay_w + 3.8, 7.2, 2.4);
                        translate([0, -6.0, base_h - 0.2])
                            linear_extrude(height = 3.4, convexity = 8)
                                st_internal_ratchet_2d(32.8, 29.0, zodiac_stops, 1.0);
                    }

                    // Opal Diffuser White Festive Lantern WLED Glow Bar on Envelope Arch (0.80 mm)
                    st_color(ER_DIFFUSER_WHITE)
                        translate([0, 32.0, base_h + 15.6])
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 4)
                                st_lcars_pill_2d(64.0, 4.4);

                    // LCARS Gold 12 Zodiac Trigram Pips, Central Sun Ratchet & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        for (zi = [0 : zodiac_stops - 1])
                            translate([0, -6.0, base_h + 3.0])
                                rotate([0, 0, zi * 360 / zodiac_stops])
                                    translate([30.9, 0, 0])
                                        cylinder(h = 1.2, d = (zi % 3 == 0) ? 3.2 : 2.0, $fn = 16);
                        translate([0, -6.0, base_h - 0.2])
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        translate([0, -6.0, 0])
                            st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0);
                    }
                }

                // Calibrated 94.0 mm Hongbao Red-Envelope Slot tilted 6 deg backward
                translate([0, 32.0, base_h + 2.4])
                    rotate([6, 0, 0])
                        linear_extrude(height = 18.0)
                            st_rounded_rect_2d(card_bay_w, 3.2, 0.8);

                // Underside NTAG215 NFC Lunar Blessing Tag Recess at (0, -6) (19.0 x 0.55 mm)
                translate([0, -6.0, 0])
                    st_ntag215_sticker_recess(d = 19.0, depth = 0.55);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-28.0, 28.0])
                    translate([mx, -6.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Lunar New Year Reunion Pavilion Alcove (3D Yuanbao Gold Ingot, Dragon Pearl & Reunion Lanterns) on Front Perimeter Tab
            mech_assert_rotary_clearance([0, -6.0], rotor_r, [0, -45.0], 4.75, 1.0, "ce07_reunion_alcove");
            translate([0, -45.0, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.2,
                    shell_color = ER_N7_CRIMSON,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_ce07_lunar_new_year();
            }

            // PART B: Right-Side-Up Lucky Coin 12-Zodiac Fortune Wheel Rotor on Z = 0
            translate([rotor_cx, 0, 0]) {
                difference() {
                    union() {
                        // Operations Amber Fortune Wheel Disc & 3 Outer Tangential J-Loop Click Pawls
                        st_color(ST_LCARS_AMBER) {
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = rotor_r - 2.6, $fn = 64);
                                    zrot_copies(rots = [0, 120, 240])
                                        translate([20.6, 0])
                                            st_click_pawl_2d(7.4, 1.5, 1.0, -0.6);
                                }
                            up(3.0)
                                cylinder(h = 3.6, r1 = 12.2, r2 = 8.8, $fn = 48);
                        }

                        // LCARS Gold Square-Motif Lucky Cash Coin Rim & 12 Zodiac Medallion Spokes
                        st_color(ST_LCARS_GOLD)
                            up(3.0)
                                linear_extrude(height = 1.8, convexity = 6)
                                    difference() {
                                        union() {
                                            for (zi = [0 : zodiac_stops - 1])
                                                rotate([0, 0, zi * 360 / zodiac_stops])
                                                    translate([19.5, 0])
                                                        st_rounded_rect_2d(9.5, 3.6, 1.0);
                                        }
                                        circle(r = 12.4, $fn = 48);
                                    }

                        // Borg Emerald Jade Fortune Pointer Pip at +X (0 deg)
                        st_color(ST_BORG_GREEN)
                            translate([22.0, 0, 4.6])
                                cylinder(h = 1.4, d = 4.6, $fn = 20);
                    }

                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 7.0
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_LCARS_AMBER)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_out + 2.5, 0],
                    [rotor_cx - (rotor_r - 2.6) + 1.2, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([octagon_d / 98.0, card_bay_w / 94.0, zodiac_stops / 12]), max([octagon_d / 98.0, card_bay_w / 94.0, zodiac_stops / 12])], w = 168.2,
            d = 102.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 25.0, 92.0, 40.0], [0.0, -31.0, 92.0, 28.0], [-42.5, 0.0, 17.0, 76.0], [42.5, 0.0, 17.0, 76.0], [-16.5, 0.0, 11.0, 94.0], [16.5, 0.0, 11.0, 94.0], [0.0, 26.0, 84.0, 42.0], [0.0, -32.0, 84.0, 30.0], [-29.5, 21.0, 39.0, 42.0], [29.5, 21.0, 39.0, 42.0], [-29.5, -27.0, 39.0, 30.0], [29.5, -27.0, 39.0, 30.0], [0.0, -33.0, 18.0, 32.0], [-28.0, 22.5, 40.0, 41.0], [27.5, 23.0, 41.0, 40.0], [-27.5, -29.0, 39.0, 30.0], [0.0, 25.5, 92.0, 39.0, 4.8], [0.0, -31.5, 92.0, 27.0, 4.8], [-42.5, 0.0, 17.0, 76.0, 4.8], [42.5, 0.0, 17.0, 76.0, 4.8], [-17.0, 0.0, 10.0, 94.0, 4.8], [17.0, 0.0, 10.0, 94.0, 4.8], [0.0, 26.5, 84.0, 41.0, 4.8], [0.0, -32.5, 84.0, 29.0, 4.8], [-29.5, 21.0, 39.0, 42.0, 4.8], [29.5, 21.0, 39.0, 42.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce07_lunar_new_year_bagua_fortune_spinner_envelope_dock();

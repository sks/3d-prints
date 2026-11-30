// ============================================================================
// WI02: Winter Solstice Hygge WLED Hearth Lantern & Rotary Dimmer Aperture
// ============================================================================
// Purpose: Scandinavian Hygge & Winter Solstice kinetic desk luminary celebrating
//   the return of light on the longest night of the year. Features a 6-pillar
//   crystalline diamond-truss tower housing a 0.80 mm translucent Opal Diffuser
//   White WLED core column, an externally vented 45-degree vaulted ESP32-C3 +
//   WS2812B + INMP441 microphone electronics bay, a front 7.2 mm EC11 rotary
//   encoder dimmer bore, and a top click-detent Rotary Starlight Crown Aperture.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), LCARS Gold (#f59e0b), Starfleet Silver (#e2e8f0),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Bring Scandinavian Hygge warmth to the longest winter nights—twist the top starlight crown to shift the glowing WLED diffuser from cozy ember to crisp starlight.
// Problem Solved: Harsh overhead room lights ruin evening relaxation, and cheap plastic nightlights have zero physical dimming feel.
// How to Use at Home: Slide a 5V WS2812B LED strip or ESP32-C3 into the vented base pedestal and snap the 6-ray starlight crown onto the top ratchet axle. The 0.80 mm translucent inner core turns raw LEDs into a warm hearth glow through the six Gothic crystal arches, and rotating the top crown gives you tactile click feedback. (Cut-Open Essence Inside: Yule Hearth Rebirth — crossed 3D Yule logs, a triple-tongue crackling golden hearth flame, and winter pines inside the cut-open front Gothic arch of the lantern.)
// What Fits: WS2812B WLED strip, ESP32-C3 SuperMini, EC11 rotary dimmer encoder, INMP441 mic & 2× 8×3 mm magnets.
// Best Spot at Home: Bedside Nightstand, Living Room Mantel & Cozy Desk Corner
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Solstice Hearth Lantern Dimensions] */
// Hexagonal lantern base outer span (mm)
lantern_d = 88.0; // [72:2:120]
// Lantern tower height (mm)
lantern_h = 78.0; // [60:2:110]
// Number of crystalline lantern colonnade pillars
pillar_count = 6; // [6:1:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module wi02_vaulted_arch_window(w = 14.0, h_rect = 28.0, len_r = 26.0) {
    rotate([90, 0, 90])
        linear_extrude(height = len_r, center = true, convexity = 4)
            polygon([
                [-w * 0.5, 0.0],
                [-w * 0.5, h_rect],
                [ 0.0,     h_rect + w * 0.55],
                [ w * 0.5, h_rect],
                [ w * 0.5, 0.0]
            ]);
}

module wi02_solstice_wled_hearth_lantern() {

    r_base = lantern_d * 0.5;
    r_tower = r_base - 8.0;
    ped_h = 18.0;
    crown_r = 26.0;
    crown_cx = r_base + crown_r + 8.0;
            // PART A: Hexagonal Solstice Pedestal, 6-Pillar Lantern Cage, 0.8mm WLED Core & Ratchet Crown

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Hexagonal Electronics Pedestal (z = 0..22.0 mm)
                    st_color(ST_HULL_DARK)
                        cylinder(h = ped_h, r1 = r_base, r2 = r_base - 3.0, $fn = 6);

                    // Sciences Blue 6-Pillar Crystalline Lantern Cage & Upper Vaulted Arch Ring
                    st_color(ST_SCI_BLUE)
                        up(ped_h - 0.2)
                            cylinder(h = lantern_h - ped_h + 0.2, r = r_tower, $fn = 6);

                    // Opal Diffuser White 0.80 mm Translucent Hearth Halo Ring & Top Glow Window
                    st_color(ER_DIFFUSER_WHITE) {
                        up(ped_h - 0.2)
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                difference() {
                                    circle(r = r_base - 3.4, $fn = 6);
                                    circle(r = r_tower - 0.4, $fn = 6);
                                }
                    }

                    // LCARS Gold Solstice Sun Crest, External 12-Tooth Ratchet Ring & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(lantern_h - 0.2)
                            linear_extrude(height = 1.8, convexity = 6)
                                circle(r = r_tower, $fn = 6);
                        up(lantern_h + 1.4)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(lantern_h + 1.6, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // 6x Self-Supporting 45-Deg Gothic Arch Lantern Windows leaving an inner 0.8mm translucent WLED column!
                for (ai = [0 : pillar_count - 1])
                    rotate([0, 0, ai * 360 / pillar_count + 30])
                        translate([r_tower - 8.0, 0, ped_h + 3.0])
                            wi02_vaulted_arch_window(w = 18.5, h_rect = 36.0, len_r = 22.0);

                // Central Self-Supporting >= 51-Deg Conical WLED Chimney Cavity (thin-shell tower per Rule 8.1 & 8.4)
                up(6.0)
                    cylinder(h = lantern_h - 33.0, r1 = 23.5, r2 = 21.0, $fn = 48);
                up(lantern_h - 27.2)
                    cylinder(h = 26.2, r1 = 21.0, r2 = 0.0, $fn = 48);

                // Rear 45-Deg Vaulted USB-C & WLED Power Exit Tunnel (externally vents central chamber!)
                translate([0, r_base * 0.5, 5.8])
                    rotate([90, 0, 0])
                        linear_extrude(height = r_base + 4.0, center = true, convexity = 4)
                            polygon([
                                [-5.5, 0.0],
                                [-5.5, 6.0],
                                [ 0.0, 11.8],
                                [ 5.5, 6.0],
                                [ 5.5, 0.0]
                            ]);

                // Front 7.2 mm EC11 Rotary Encoder Dimmer Teardrop Bore & 3.2 mm INMP441 MEMS Mic Port
                translate([0, -r_base * 0.5, 11.5])
                    fdm_teardrop_bore_y(len = r_base, d = 7.2, truncate = true, center = true);
                translate([14.0, -r_base * 0.5, 11.5])
                    fdm_teardrop_bore_y(len = r_base, d = 3.2, truncate = true, center = true);

                // Cut-Open Front (-Y) 45-Deg Winter Yule Hearth Theatre Window into Hollow Lantern Tower
                translate([0, -22.0, ped_h + 0.2])
                    se_cutaway_arch_window_3d(w = 22.0, d_cut = 30.0, h_rect = 18.0);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-24.0, 24.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Winter Solstice Diorama inside Cut-Open Hearth Lantern (Crossed Yule Logs, Crackling Flame & Pines)
            translate([0, -14.0, ped_h - 0.2]) {
                st_color(ST_HULL_DARK)
                    translate([0, -3.5, 0])
                        linear_extrude(height = 1.6)
                            st_rounded_rect_2d(22.0, 16.0, 2.0);
                up(1.4)
                    se_diorama_wi02_winter_hearth();
            }

            // PART B: Right-Side-Up Rotary Solstice Starlight Dimmer Crown on Z = 0
            translate([crown_cx, 0, 0]) {
                difference() {
                    union() {
                        // Warp Cyan 6-Pointed Starlight Aperture Crown Disc (slimmed to 2.6 mm)
                        st_color(ST_WARP_CYAN) {
                            linear_extrude(height = 2.6, convexity = 6)
                                union() {
                                    circle(r = 16.5, $fn = 48);
                                    for (si = [0 : 5])
                                        rotate([0, 0, si * 60])
                                            translate([16.0, 0])
                                                st_lcars_pill_2d(20.0, 7.6);
                                }
                            up(2.4)
                                cylinder(h = 4.2, r1 = 12.6, r2 = 10.4, $fn = 48);
                        }
                        // Starfleet Silver Frost Finial Ribs on Starlight Rays
                        st_color(ST_STAR_SILVER)
                            translate([0, 0, 2.4])
                                linear_extrude(height = 1.6)
                                    for (si = [0 : 5])
                                        rotate([0, 0, si * 60])
                                            translate([18.5, 0])
                                            st_lcars_pill_2d(10.0, 3.2);
                    }
                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 6.8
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

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_base - 1.5, 0],
                    [crown_cx - crown_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([lantern_d / 88.0, lantern_h / 78.0, pillar_count / 6]), max([lantern_d / 88.0, lantern_h / 78.0, pillar_count / 6])], w = 148.0,
            d = 76.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 36.0, 70.0], [0.0, -15.5, 54.0, 19.0], [0.0, 15.5, 54.0, 19.0], [-32.5, 0.0, 5.0, 22.0], [32.5, 0.0, 5.0, 22.0], [0.0, -12.0, 62.0, 12.0], [0.0, 12.0, 62.0, 12.0], [0.0, -19.0, 46.0, 26.0], [0.0, 19.0, 46.0, 26.0], [-34.0, 0.0, 8.0, 12.0], [34.0, 0.0, 8.0, 12.0], [0.0, -20.0, 42.0, 30.0], [0.0, 20.0, 42.0, 30.0], [0.0, -17.0, 50.0, 22.0], [0.0, 17.0, 50.0, 22.0], [0.0, -13.5, 58.0, 15.0], [-13.0, -29.5, 14.0, 9.0, 14.0], [-14.0, 29.0, 12.0, 10.0, 14.0], [14.0, 29.0, 12.0, 10.0, 14.0], [-32.5, 0.0, 5.0, 16.0, 14.0], [32.5, 0.0, 5.0, 16.0, 14.0], [21.0, -22.5, 6.0, 9.0, 14.0], [-24.5, -17.0, 5.0, 10.0, 14.0], [-26.5, 13.0, 5.0, 10.0, 14.0], [26.5, 13.0, 5.0, 10.0, 14.0], [26.5, -13.0, 5.0, 10.0, 14.0], [-20.5, 20.5, 5.0, 5.0, 10.5], [11.0, -30.0, 12.0, 10.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

wi02_solstice_wled_hearth_lantern();

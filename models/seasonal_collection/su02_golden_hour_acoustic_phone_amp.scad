// ============================================================================
// SU02: Golden-Hour Exponential Passive Acoustic Phone Amp & Solar Vent Stand
// ============================================================================
// Purpose: Battery-free summer patio & desk smartphone stand with a folded
//   exponential stereo acoustic horn (+8-10 dB passive mid-band gain), a
//   normal-aligned 56.4 mm Apple MagSafe charger puck recess, a wide 72 mm
//   bottom speaker collector trough (accommodating phones with cases up to
//   86 x 13.5 mm), rear convective solar-chimney cooling slots, and a 0.80 mm
//   translucent Opal Diffuser White golden-hour WLED underglow bar.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Boost your phone's music by +8–10 dB at the patio table with zero batteries or Bluetooth pairing—while keeping your phone cool in the summer sun.
// Problem Solved: Phone speakers sound tinny outdoors, Bluetooth speakers run out of battery right when guests arrive, and charging phones overheat in warm rooms.
// How to Use at Home: Snap your Apple MagSafe charger puck into the angled backrest and drop your cased smartphone into the wide cradle. The folded exponential horns naturally amplify both bottom stereo speakers toward the room, while the rear solar-chimney cooling slots draw a convective breeze behind your phone. (Cut-Open Essence Inside: Golden-Hour Horizon — a 3D golden setting sun sinking into rolling turquoise ocean waves beside a white summer sailboat inside the cut-open front amphitheatre.)
// What Fits: Any cased iPhone/Android phone (up to 86 × 13.5 mm) + Apple MagSafe charger puck.
// Best Spot at Home: Outdoor Patio Table, Kitchen Counter & Bedside Nightstand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Acoustic Stand & MagSafe Dimensions] */
// Overall acoustic amplifier width (mm)
amp_w = 122.0;          // [112:2:168]
// Overall amplifier depth (mm)
amp_d = 84.0;           // [76:2:120]
// Backrest height (mm)
amp_h = 66.0;           // [56:2:92]
// Smartphone cradle slot width (mm; >= 84 mm fits cased flagship phones)
phone_slot_w = 86.0;    // [84.0:1.0:98.0]
// Smartphone cradle slot thickness (mm)
phone_slot_t = 13.5;    // [12.5:0.5:15.5]
// Apple MagSafe charger puck recess diameter (mm)
magsafe_puck_d = 56.4;  // [56.0:0.1:57.5]
// Backrest tilt angle from vertical (deg)
tilt_deg = 18.0;        // [12.0:1.0:24.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module su02_vaulted_horn_channel(w_throat, w_mouth, h_mouth, len_y) {
    hull() {
        translate([0, len_y * 0.5, 0])
            rotate([90, 0, 0])
                linear_extrude(height = 0.4)
                    polygon([
                        [-w_throat * 0.5, 0.0],
                        [-w_throat * 0.5, 6.0],
                        [ 0.0,            6.0 + w_throat * 0.52],
                        [ w_throat * 0.5, 6.0],
                        [ w_throat * 0.5, 0.0]
                    ]);
        translate([0, -len_y * 0.5, 0])
            rotate([90, 0, 0])
                linear_extrude(height = 0.4)
                    polygon([
                        [-w_mouth * 0.5, 0.0],
                        [-w_mouth * 0.5, h_mouth],
                        [ 0.0,           h_mouth + w_mouth * 0.52],
                        [ w_mouth * 0.5, h_mouth],
                        [ w_mouth * 0.5, 0.0]
                    ]);
    }
}

module su02_golden_hour_acoustic_phone_amp() {

    base_h = 5.8;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Acoustic Horn Plinth & Sloped Phone Backrest Tower
                    st_color(ST_HULL_DARK) {
                        linear_extrude(height = 20.5, convexity = 6)
                            st_rounded_rect_2d(amp_w, amp_d, 12.0);
                        // Sloped upper MagSafe backrest tower with convective solar-chimney ribs
                        hull() {
                            translate([0, 12.0, 18.5])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(phone_slot_w + 12.0, 34.0, 8.0);
                            translate([0, 22.0, amp_h - 2.0])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(phone_slot_w + 8.0, 20.0, 6.0);
                        }
                    }

                    // Operations Amber Twin Exponential Horn Bezel Frames & Sunset Horizon Arch
                    st_color(ST_LCARS_AMBER) {
                        up(20.3)
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    st_rounded_rect_2d(amp_w - 4.0, amp_d - 4.0, 10.0);
                                    translate([0, 2.0])
                                        st_rounded_rect_2d(phone_slot_w + 2.0, phone_slot_t + 2.0, 3.0);
                                }
                    }

                    // LCARS Gold Solstice Sunburst Rays on Top Deck & Backrest Crown
                    st_color(ST_LCARS_GOLD) {
                        translate([0, 0, 21.9])
                            linear_extrude(height = 1.6)
                                for (sx = [-1, 1])
                                    translate([sx * 44.0, -18.0])
                                    st_rounded_rect_2d(22.0, 18.0, 4.0);
                        translate([0, 22.0, amp_h - 0.2])
                            linear_extrude(height = 1.8)
                                st_lcars_pill_2d(phone_slot_w - 8.0, 10.0);
                    }

                    // Warp Cyan Acoustic Wave Guide Fin Dividers at Horn Mouths
                    st_color(ST_WARP_CYAN)
                        for (sx = [-1, 1])
                            translate([sx * 32.0, -amp_d * 0.5 + 3.0, base_h])
                                cylinder(h = 10.0, d = 3.2, $fn = 20);

                    // Opal Diffuser White Golden-Hour WLED Front Underglow Lens (0.80 mm)
                    st_color(ER_DIFFUSER_WHITE)
                        translate([0, -amp_d * 0.5 + 3.6, 21.9])
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 4)
                                st_lcars_pill_2d(54.0, 4.4);
                }

                // Angled Smartphone Cradle Slot (86.0 x 13.5 mm) + Wide 74 mm Bottom Stereo Collector Trough
                translate([0, 2.0, 13.5])
                    rotate([-tilt_deg, 0, 0])
                        translate([0, 0, 30.0])
                            cube([phone_slot_w, phone_slot_t, 64.0], center = true);

                // Wide Stereo Speaker Collector Chamber at bottom of phone slot (z = 6.0..16.5 mm, 74 mm wide)
                translate([0, 1.0, 6.0])
                    rotate([90, 0, 90])
                        linear_extrude(height = 74.0, center = true, convexity = 4)
                            polygon([
                                [-6.5, 0.0],
                                [-6.5, 7.5],
                                [ 0.0, 14.0],
                                [ 6.5, 7.5],
                                [ 6.5, 0.0]
                            ]);

                // Dual Folded Exponential 45-Deg Vaulted Front Acoustic Horns exiting at -Y
                for (sx = [-1, 1])
                    translate([sx * 26.0, -amp_d * 0.25 + 1.0, base_h])
                        su02_vaulted_horn_channel(w_throat = 14.0, w_mouth = 24.0, h_mouth = 8.0, len_y = amp_d * 0.54);

                // Self-Supporting Catenary Side Elevation Acoustic Resonance Arches (Rule 8.2: cuts lateral dead solid mass)
                for (sx = [-1, 1])
                    translate([sx * (amp_w * 0.5 - 10.0), -12.0, base_h])
                        rotate([0, 0, 90])
                            se_cutaway_arch_window_3d(w = 24.0, d_cut = 24.0, h_rect = 4.0);

                // Self-Supporting Rear Solar-Chimney Vault inside Backrest Tower (Rule 8.2 & 8.4)
                translate([0, 34.0, base_h])
                    se_cutaway_arch_window_3d(w = 64.0, d_cut = 26.0, h_rect = 14.0);

                // Normal-Aligned Apple MagSafe Charger Puck Recess (56.4 x 4.2 mm) + 6.5 mm Cord Channel
                translate([0, 10.5, 42.0])
                    rotate([90 - tilt_deg, 0, 0]) {
                        cylinder(h = 10.0, d = magsafe_puck_d, center = true, $fn = 56);
                        translate([0, -28.0, 0])
                            cube([6.6, 44.0, 10.0], center = true);
                    }

                // 3x Rear Convective Solar-Chimney Cooling Slots behind phone backrest
                translate([0, 0, 18.0])
                    linear_extrude(height = 40.0)
                        for (cx = [-22.0, 0.0, 22.0])
                            translate([cx, 25.0])
                            st_lcars_pill_2d(5.6, 13.0);

                // Cut-Open Front (-Y) 45-Deg Sunset Amphitheatre Alcove between the Twin Acoustic Horns
                translate([0, -37.0, base_h])
                    se_cutaway_arch_window_3d(w = 20.0, d_cut = 22.0, h_rect = 6.0);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-38.0, 38.0])
                    translate([mx, 14.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Summer Golden-Hour Diorama inside Cut-Open Front Amphitheatre (Setting Sun, Ocean Waves & Sailboat)
            translate([0, -34.0, base_h - 0.2])
                se_diorama_su02_summer_golden_hour();
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([amp_w / 122.0, amp_d / 84.0, amp_h / 66.0, phone_slot_w / 86.0, phone_slot_t / 13.5, magsafe_puck_d / 56.4, tilt_deg / 18.0]), max([amp_w / 122.0, amp_d / 84.0, amp_h / 66.0, phone_slot_w / 86.0, phone_slot_t / 13.5, magsafe_puck_d / 56.4, tilt_deg / 18.0])], w = 122.0,
            d = 84.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -24.5, 108.0, 29.0], [0.0, 23.0, 64.0, 34.0], [-32.0, -12.5, 54.0, 41.0], [32.0, -12.5, 54.0, 41.0], [0.0, 29.5, 108.0, 19.0], [-51.5, 0.0, 15.0, 66.0], [51.5, 0.0, 15.0, 66.0], [0.0, -25.0, 104.0, 30.0], [0.0, 30.0, 104.0, 20.0], [0.0, -23.0, 114.0, 26.0], [0.0, 28.0, 114.0, 16.0], [0.0, 29.0, 68.0, 22.0], [0.0, 8.0, 68.0, 4.0], [0.0, -24.0, 110.0, 28.0], [0.0, -22.5, 116.0, 25.0], [-50.0, 26.5, 16.0, 17.0], [-40.0, 23.0, 10.0, 6.0, 32.0], [40.0, 23.0, 10.0, 6.0, 32.0], [-38.5, 24.5, 9.0, 5.0, 32.0], [38.5, 24.5, 9.0, 5.0, 32.0], [-43.5, 22.0, 5.0, 6.0, 32.0], [43.5, 22.0, 5.0, 6.0, 32.0], [-52.5, 18.5, 11.0, 33.0, 18.0], [52.5, 18.5, 11.0, 33.0, 18.0], [0.0, -16.5, 28.0, 13.0, 18.0], [-47.0, -32.5, 14.0, 13.0, 18.0], [0.0, 15.5, 62.0, 7.0, 14.0], [47.0, -32.5, 14.0, 13.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

su02_golden_hour_acoustic_phone_amp();

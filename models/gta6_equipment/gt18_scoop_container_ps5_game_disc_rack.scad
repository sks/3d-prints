// ============================================================================
// GT18: Port VC "SCOOP Container" 6-Game PS5 Wave Pop-Up Disc Rack & Saw Knob
// ============================================================================
// GTA 6 PS5 & Game Room Utility #18 (inspired by Equipment #10 Cut-Off Tool &
// the orange SCOOP shipping containers at Port VC in Chapter 3: Meet the
// Heders). Corrugated shipping-container desktop game organizer holding 6x
// PS5 / PS4 Blu-ray game cases in calibrated 15.2 mm vertical slots (14.0 mm
// case + 1.2 mm clearance) with a toothed 16-detent rotary Cut-Off Saw pinion
// knob that drives a captive multi-crest sinusoidal wave-cam rack bar across
// all 6 bays—popping up the selected game case at the primary wave crest while
// undulating neighboring discs in a smooth stadium wave!
// Real-Life Hook: Turn the toothed Cut-Off Saw knob to send a sinusoidal wave across your 6 PS5 Blu-ray cases and pop the active game straight up out of the Port VC 'SCOOP' container rack!
// Problem Solved: Stacks of PS5 and Switch game cases topple over on media shelves, and tightly packed vertical racks make it hard to grab a single game spine without prying at the edges.
// How to Use at Home: Snip the 2 first-layer breakaway sprues, slide the sinusoidal Wave-Cam Rack Bar [C] into the captive 45° dovetail tunnel across the 6 bays, and snap the toothed Cut-Off Saw Knob [B] onto the front split-fork axle post. Turning the knob drives the wave cam under the 6 PS5 cases so one game pops up (+13.5 mm) on the primary wave peak flanked by a traveling wave swell.
// What Fits: 6× PS5 / Xbox / Blu-ray game cases (15.2 mm bays) & 2× 8×3 mm base magnets.
// Best Spot at Home: Living Room TV Stand & Game Collection Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 Disc Rack & Wave Pop-Up Parameters] */
// Standard PS5 / PS4 Blu-ray game case slot width in mm (14.0 mm case + 1.2 mm clearance)
disc_slot_w = 15.2; // [14.6:0.2:16.5]
// Overall container rack depth in mm
rack_depth = 92.0; // [76:2:126]
// Divider wall height in mm
rack_h = 38.0; // [28:2:56]
// Primary wave-crest pop-up lift height for the active PS5 game case in mm
wave_lift_h = 13.5; // [8.0:0.5:16.0]


/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

module gt18_scoop_container_ps5_game_disc_rack() {

    base_h = 3.8;
    mag_boss_h = 5.8;
    div_t = max(1.9, fdm_shape_wall_t("rect", rack_depth, "structural")); // ~1.90 mm Arachne divider walls
    pitch_x = disc_slot_w + div_t + 0.3;
    rack_w = pitch_x * 6 + 6.0;

    // Front rotary Cut-Off Saw pinion knob & transverse captive wave-cam track coordinates
    wave_track_y = -rack_depth * 0.5 + 19.5; // -26.5 mm (sits under the front spine of all 6 PS5 game cases)
    dial_pos = [0.0, -rack_depth * 0.5 - 4.0]; // [0.0, -50.0] (17.5 mm pinion meshes with wave-cam rack at y = -32.5 mm!)
    dial_r = 17.5;

    // Z=0 print plate positions for Part B (Rotary Saw Pinion Knob) & Part C (Sinusoidal Wave-Cam Rack Bar)
    rotor_pos = [rack_w * 0.5 + dial_r + 8.5, -14.0];
    wave_bar_pos = [0.0, rack_depth * 0.5 + 12.0];
    bar_len = rack_w - 6.0;
    bar_d = 11.0;
    rack_pitch = 2.0 * 3.14159265 * dial_r / 18.0; // 6.108 mm linear rack tooth pitch matching 18-tooth pinion

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Port VC SCOOP Container 6-Bay PS5 Game Rack, Captive 45-Deg Wave-Cam Track & 16-Tooth Ratchet Deck
        difference() {
            union() {
                // 1. Matte Charcoal Container Floor Plinth, Front Cut-Off Saw Turret Deck & Rear Disc Pivot Saddles
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(rack_w, rack_depth, 8.0);
                            translate(dial_pos)
                                st_rounded_rect_2d(46.0, 32.0, 8.0);
                        }
                    // Localized 5.8 mm septum bosses strictly over the 2 underside 8x3 mm magnets
                    for (mx = [-38.0, 38.0])
                        translate([mx, 0, 0])
                            cylinder(h = mag_boss_h, d = 15.6, $fn = 36);

                    // 6 Rear Contoured Disc-Pivot Rocker Saddles (y = +24.0 mm in each bay):
                    // Supports the rear bottom corner of each PS5 case so the front wave crest tilts & pops the spine up!
                    for (b = [0 : 5]) {
                        bx = (-2.5 + b) * pitch_x;
                        translate([bx, 24.0, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(disc_slot_w - 3.6, 8.5, 2.0);
                                up(2.2)
                                    linear_extrude(height = 0.4)
                                        st_rounded_rect_2d(disc_slot_w - 4.4, 3.2, 1.2);
                            }
                    }
                }

                // 2. SCOOP Container Safety Orange Corrugated Divider Ribs:
                //    True sinusoidal corrugated walls (1.30 mm thick, amp = 0.85 mm -> t_eq = 1.99 mm stiffness!)
                //    with Reusable Front 51.3-Deg Wave-Cam Pass-Through Tunnel + Rear 51-Deg Open Truss Arch (0.0 mm^2 overhang!)
                st_color(ST_LCARS_AMBER)
                    render(convexity = 8)
                        up(base_h - 0.2)
                            for (i = [0 : 6]) {
                                wx = -3.0 * pitch_x + i * pitch_x;
                                translate([wx, 0, 0])
                                    difference() {
                                        linear_extrude(height = rack_h - base_h + 0.2, convexity = 8)
                                            rotate([0, 0, 90])
                                                fdm_corrugated_wall_2d(len = rack_depth - 6.0, t = 1.30, amp = 0.85, waves = 5, steps = 48);

                                        // (a) Reusable 51.3-Deg Vaulted Wave-Cam Pass-Through Tunnel at y = wave_track_y
                                        translate([0, wave_track_y, 0])
                                            st_wave_tunnel_cutout_3d(
                                                tunnel_w = 14.4,
                                                lift_h = wave_lift_h,
                                                clear_h = 3.2,
                                                span_t = 8.0,
                                                front_open = (i == 3),
                                                front_reach = 26.0
                                            );

                                        // (b) Rear Self-Supporting 51-Deg Open Truss Arch in each corrugated divider rib (0.0 mm^2 overhang!)
                                        translate([0, 9.0, 3.8])
                                            rotate([90, 0, 90])
                                                linear_extrude(height = 8.0, center = true, convexity = 4)
                                                    polygon([
                                                        [-14.0,  0.0],
                                                        [ 14.0,  0.0],
                                                        [ 14.0,  3.5],
                                                        [  0.0, 21.0],
                                                        [-14.0,  3.5]
                                                    ]);
                                    }
                            }

                // 3. Leonida Gold Container Corner Locks, Reusable Captive 45-Deg Wave-Cam Dovetail Rails,
                //    6 Bay-Click Detents, 16-Tooth Ratchet Hub & Split-Fork Snap-Fit Axle Post
                st_wave_cam_rails_mount(
                    track_len = rack_w - 8.0,
                    track_y = wave_track_y,
                    base_z = base_h,
                    bar_d = bar_d,
                    pinion_window_w = 41.0,
                    bay_count = 6,
                    bay_pitch = pitch_x,
                    rail_color = ST_LCARS_GOLD
                );

                st_color(ST_LCARS_GOLD) {
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 3.2)
                            for (sx = [-1, 1])
                                translate([sx * (rack_w * 0.5 - 2.2), 0])
                                st_rounded_rect_2d(3.6, rack_depth - 6.0, 1.5);

                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, 16, 0.85);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 7.0, 5.6, flange_h = 0.0);
                }
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under localized 5.8 mm septum bosses!)
            for (mx = [-38.0, 38.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Reusable Clicky 16-Tooth Rotary Cut-Off Saw Blade & 18-Tooth Wave-Drive Pinion Knob (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0])
            st_rotary_wave_pinion_knob(
                wheel_r = dial_r,
                pinion_teeth = 18,
                pinion_h = 5.2,
                hub_r1 = 11.4,
                hub_r2 = 8.2,
                hub_h = 2.4,
                r_pitch = 8.5,
                tooth_h = 0.85,
                h_ratchet = 2.8,
                axle_r = 4.4,
                axle_clear = 0.25,
                body_color = ST_STAR_SILVER,
                pointer_color = ST_CMD_RED,
                nub_color = ST_LCARS_AMBER
            );

        // PART C: Reusable Traveling 5-Lobe Sinusoidal Wave-Cam & Linear Rack Pop-Up Slider Bar (printed flat on Z=0!)
        translate([wave_bar_pos[0], wave_bar_pos[1], 0])
            st_wave_cam_rack_bar(
                bar_len = bar_len,
                bar_d = bar_d,
                runner_h = 2.6,
                lift_h = wave_lift_h,
                wavelength = pitch_x,
                rack_pitch = rack_pitch,
                rack_teeth = 15,
                ridge_w = 6.2,
                body_color = ST_HULL_DARK,
                wave_color = ST_LCARS_GOLD,
                crest_color = ST_CMD_RED,
                swell_color = ST_LCARS_AMBER
            );

        // First-Layer Z=0 Breakaway Print Sprues uniting Part A, Part B & Part C on the build plate
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue(
                [rack_w * 0.5 - 1.5, rotor_pos[1]],
                [rotor_pos[0] - dial_r + 1.2, rotor_pos[1]],
                2.4,
                1.0
            );
            st_breakaway_sprue(
                [0.0, rack_depth * 0.5 - 1.5],
                [0.0, wave_bar_pos[1] - bar_d * 0.5 + 1.2],
                2.4,
                1.0
            );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([disc_slot_w / 15.2, rack_depth / 92.0, rack_h / 38.0, wave_lift_h / 13.5]), max([disc_slot_w / 15.2, rack_depth / 92.0, rack_h / 38.0, wave_lift_h / 13.5])], w = 155.1,
            d = 132.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.5, 64.0, 87.0], [0.0, -23.5, 106.0, 35.0], [0.0, 23.5, 106.0, 35.0], [0.0, -9.5, 38.0, 107.0], [-47.5, 0.0, 7.0, 86.0], [47.5, 0.0, 7.0, 86.0], [0.0, 25.0, 100.0, 38.0], [0.0, -53.5, 42.0, 13.0], [-37.0, -25.0, 26.0, 38.0], [37.0, -25.0, 26.0, 38.0], [0.0, -10.0, 34.0, 108.0], [-48.5, 0.0, 9.0, 82.0], [48.5, 0.0, 9.0, 82.0], [0.0, -0.5, 44.0, 89.0], [0.0, 24.0, 68.0, 40.0], [0.0, -23.5, 68.0, 39.0], [-30.0, 58.5, 40.0, 5.0, 1.7], [30.0, 58.5, 40.0, 5.0, 1.7], [-47.0, 58.0, 6.0, 6.0, 1.7], [47.0, 58.0, 6.0, 6.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt18_scoop_container_ps5_game_disc_rack();

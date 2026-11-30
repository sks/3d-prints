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


// Smooth 5-lobe cosine-Gaussian traveling wave profile:
// - Primary pop-up wave crest at dx = 0 lifts the active PS5 disc by +lift_h (13.5 mm)
// - Neighboring bays at dx = ±wl ride the secondary harmonic wave swells (~54% lift)
// - Outer bays at dx = ±2*wl ride the tertiary wave ripples (~15% lift)

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

function gt18_wave_z(dx, lift_h = 13.5, wl = 17.4) =
    let(
        u   = dx / wl,
        env = exp(-0.48 * u * u),
        osc = 0.5 * (1.0 + cos(u * 360.0))
    )
    max(0.0, lift_h * env * (0.12 + 0.88 * osc));

// 18-tooth rounded involute pinion gear 2D profile on the Rotary Cut-Off Saw Knob (Part B)
module gt18_pinion_gear_2d(r_pitch = 17.5, teeth = 18, tooth_h = 1.35) {
    union() {
        circle(r = r_pitch - tooth_h * 0.55, $fn = 72);
        zrot_copies(n = teeth)
            hull() {
                right(r_pitch - tooth_h * 0.55)
                    circle(r = tooth_h * 0.78, $fn = 16);
                right(r_pitch + tooth_h * 0.50)
                    circle(r = tooth_h * 0.40, $fn = 16);
            }
    }
}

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
                //    with Front 51-Deg Wave-Cam Pass-Through Tunnel + Rear 51-Deg Open Truss Arch (0.0 mm^2 overhang!)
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

                                        // (a) Front 51-Deg Vaulted Wave-Cam Pass-Through Tunnel at y = wave_track_y:
                                        //     Clears the traveling sinusoidal wave crest (up to wave_lift_h + 3.2 mm) across all 7 ribs!
                                        if (i == 3) {
                                            // Center rib (wx = 0): single 51.3-deg front slope rises cleanly from middle pier (y = -19.2)
                                            // to top edge so the front pinion-to-rack gear mesh window is 100% unobstructed with 0 overhang!
                                            translate([0, wave_track_y + 7.3, 0])
                                                rotate([90, 0, 90])
                                                    linear_extrude(height = 8.0, center = true, convexity = 4)
                                                        polygon([
                                                            [-26.0, -1.0],
                                                            [  0.0, -1.0],
                                                            [  0.0, wave_lift_h + 3.4],
                                                            [-16.0, wave_lift_h + 3.4 + 16.0 * 1.25],
                                                            [-26.0, wave_lift_h + 3.4 + 16.0 * 1.25]
                                                        ]);
                                        } else {
                                            // Outer 6 ribs: anchored by a 9.5 mm front pier + 51.3-deg gabled wave tunnel!
                                            translate([0, wave_track_y, 0])
                                                rotate([90, 0, 90])
                                                    linear_extrude(height = 8.0, center = true, convexity = 4)
                                                        polygon([
                                                            [-7.2, -1.0],
                                                            [ 7.2, -1.0],
                                                            [ 7.2, wave_lift_h + 3.2],
                                                            [ 0.0, wave_lift_h + 3.2 + 7.2 * 1.25],
                                                            [-7.2, wave_lift_h + 3.2]
                                                        ]);
                                        }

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

                // 3. Leonida Gold Container Corner Locks, Captive 45-Deg Wave-Cam Dovetail Rails,
                //    6 Bay-Click Detents, 16-Tooth Ratchet Hub & Split-Fork Snap-Fit Axle Post
                st_color(ST_LCARS_GOLD) {
                    for (sx = [-1, 1])
                        translate([sx * (rack_w * 0.5 - 2.2), 0, base_h - 0.2])
                            linear_extrude(height = 3.2)
                                st_rounded_rect_2d(3.6, rack_depth - 6.0, 1.5);

                    // Rear Full-Width Captive 45-Deg Dovetail Wave-Cam Rail (y = wave_track_y + 6.9) + 6 Bay Detent Bumps
                    translate([0, wave_track_y + 6.9, base_h - 0.2]) {
                        hull() {
                            linear_extrude(height = 0.3)
                                st_pill_2d(rack_w - 8.0, 2.6);
                            translate([0, -0.85, 2.6])
                                linear_extrude(height = 0.3)
                                    st_pill_2d(rack_w - 8.0, 4.3);
                        }
                        for (b = [0 : 5])
                            translate([(-2.5 + b) * pitch_x, -1.35, 0])
                                cylinder(h = 2.8, r = 0.90, $fn = 16);
                    }

                    // Front Left & Right Captive 45-Deg Dovetail Wave-Cam Rails (y = wave_track_y - 6.9)
                    // Leaves center [-20.5 .. +20.5] open so Part B's pinion gear engages Part C's front linear rack!
                    for (sx = [-1, 1])
                        translate([sx * (rack_w * 0.25 + 10.0), wave_track_y - 6.9, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.3)
                                    st_pill_2d(rack_w * 0.5 - 26.0, 2.6);
                                translate([0, 0.85, 2.6])
                                    linear_extrude(height = 0.3)
                                        st_pill_2d(rack_w * 0.5 - 26.0, 4.3);
                            }

                    // 16-Tooth Ratchet Wheel & Split-Fork Axle Post on Front Saw Turret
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

        // PART B: Clicky 16-Tooth Rotary Cut-Off Saw Blade & 18-Tooth Wave-Drive Pinion Knob (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        // 18-tooth rounded pinion gear rim that drives Part C's linear rack teeth!
                        linear_extrude(height = 5.2, convexity = 8)
                            gt18_pinion_gear_2d(r_pitch = dial_r, teeth = 18, tooth_h = 1.35);
                        up(5.0)
                            cylinder(h = 2.4, r1 = 11.4, r2 = 8.2, $fn = 48);
                    }

                    st_color(ST_CMD_RED)
                        translate([0, dial_r - 5.5, 5.0])
                            linear_extrude(height = 1.6)
                                st_delta_2d(8.0, 10.0, 0.5);
                }

                st_rotary_ratchet_socket(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 7.4
                );
            }

            st_color(ST_LCARS_AMBER)
                st_rotary_ratchet_nubs(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // PART C: Traveling 5-Lobe Sinusoidal Wave-Cam & Linear Rack Pop-Up Slider Bar (printed flat on Z=0!)
        // Slides inside Part A's captive 45-deg wave tunnel (y = wave_track_y) driven by Part B's pinion teeth.
        translate([wave_bar_pos[0], wave_bar_pos[1], 0]) {
            // 1. Captive 45-Deg Dovetail Base Runner, Front Linear Gear Rack & Rear Compliant Detent Spring (z = 0..2.6 mm)
            st_color(ST_HULL_DARK)
                render(convexity = 6)
                    difference() {
                        union() {
                            hull() {
                                linear_extrude(height = 0.3)
                                    st_rounded_rect_2d(bar_len, bar_d, 2.4);
                                up(2.3)
                                    linear_extrude(height = 0.3)
                                        st_rounded_rect_2d(bar_len, bar_d - 2.2, 2.0);
                            }
                            // Rear central detent catch bump that clicks against Part A's 6 bay-index bumps
                            translate([0, bar_d * 0.5 - 0.25, 0])
                                cylinder(h = 2.3, r = 0.90, $fn = 16);
                        }

                        // Front Linear Gear Rack Tooth Gullets (15 gullets at pitch = 6.108 mm along -Y edge)
                        // Cut into the 45-deg beveled front edge so the outer profile still slides inside the front dovetail rails!
                        for (ti = [-7 : 7])
                            translate([ti * rack_pitch, -bar_d * 0.5 - 0.1, -0.2])
                                cylinder(h = 3.2, r = 1.45, $fn = 16);

                        // Compliant Flexure Relief Slot behind the rear bay-click detent bump
                        translate([0, bar_d * 0.5 - 2.3, -0.5])
                            linear_extrude(height = 3.6)
                                st_pill_2d(16.0, 1.35);
                    }

            // 2. Sculpted Multi-Crest Sinusoidal Traveling Wave Ridge (z = 2.2 .. 2.4 + wave_lift_h)
            //    Primary wave peak at x = 0 (+13.5 mm) pops up the active PS5 disc; harmonic swells at x = ±pitch_x
            //    (+7.3 mm) and ±2*pitch_x (+2.0 mm) undulate neighboring discs in a smooth stadium wave!
            st_color(ST_LCARS_GOLD)
                rotate([90, 0, 0])
                    linear_extrude(height = 6.2, center = true, convexity = 8)
                        polygon(concat(
                            [[-bar_len * 0.5 + 2.5, 2.1]],
                            [for (s = [0 : 96])
                                let(px = (-bar_len * 0.5 + 2.5) + s * ((bar_len - 5.0) / 96.0))
                                [px, 2.4 + gt18_wave_z(px, wave_lift_h, pitch_x)]
                            ],
                            [[ bar_len * 0.5 - 2.5, 2.1]]
                        ));

            // 3. Active Pop-Up Wave Crest Saddle Cap (Command Red) & Harmonic Swell Markers (Safety Orange)
            st_color(ST_CMD_RED)
                rotate([90, 0, 0])
                    linear_extrude(height = 6.6, center = true, convexity = 6)
                        polygon(concat(
                            [[-6.5, 2.4 + gt18_wave_z(-6.5, wave_lift_h, pitch_x) - 1.2]],
                            [for (s = [0 : 24])
                                let(px = -6.5 + s * (13.0 / 24.0))
                                [px, 2.5 + gt18_wave_z(px, wave_lift_h, pitch_x)]
                            ],
                            [[ 6.5, 2.4 + gt18_wave_z( 6.5, wave_lift_h, pitch_x) - 1.2]]
                        ));

            st_color(ST_LCARS_AMBER)
                for (sx = [-1, 1])
                    rotate([90, 0, 0])
                        linear_extrude(height = 6.4, center = true, convexity = 6)
                            polygon(concat(
                                [[sx * pitch_x - 4.8, 2.4 + gt18_wave_z(sx * pitch_x - 4.8, wave_lift_h, pitch_x) - 1.0]],
                                [for (s = [0 : 16])
                                    let(px = (sx * pitch_x - 4.8) + s * (9.6 / 16.0))
                                    [px, 2.48 + gt18_wave_z(px, wave_lift_h, pitch_x)]
                                ],
                                [[sx * pitch_x + 4.8, 2.4 + gt18_wave_z(sx * pitch_x + 4.8, wave_lift_h, pitch_x) - 1.0]]
                            ));
        }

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
            w = 155.1,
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

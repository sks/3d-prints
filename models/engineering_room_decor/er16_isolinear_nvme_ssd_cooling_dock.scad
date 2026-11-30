// ============================================================================
// ER16: Isolinear Optical Core 4-Bay NVMe & Portable SSD Vertical Cooling Dock
// ============================================================================
// Purpose: Vertical desktop cooling stand for up to 4 portable NVMe/USB-C SSDs
//   (Samsung T7/T9, SanDisk Extreme, Crucial X9/X10, or M.2 enclosures) with
//   compliant S-spring cushioned grip fingers, cross-flow convection air vents,
//   and bottom USB-C cable routing channels.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   Warp Cyan (#22d3ee), and LCARS Gold (#f59e0b).
// Real-Life Hook: Stand up to 4 portable NVMe SSDs (Samsung T7/T9, SanDisk Extreme, M.2 enclosures) vertically in a convective cooling dock like Starfleet Isolinear Cores.
// Problem Solved: Portable NVMe SSDs thermal-throttle during large 4K video transfers when left lying flat in a warm pile on your desk.
// How to Use at Home: Slot up to 4 portable USB-C SSDs upright into the ventilated chimney bays (with 360° air circulation and front USB-C cable guides) so convective airflow keeps your drives cool and organized.
// What Fits: Up to 4× portable NVMe/USB-C SSDs (10–16 mm thick bays), USB-C data cables & 2× 8×3 mm base magnets.
// Best Spot at Home: Video Editor / Photographer Desk & Mac Studio Sidecar
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [SSD Dock Dimensions] */
// Base length (mm)
dock_l = 126.0; // [100:2:165]
// Base width (mm)
dock_w = 82.0;  // [68:2:110]
// Divider fin height (mm)
fin_h = 38.0;   // [28:2:55]
// SSD slot width (mm)
slot_w = 15.0;  // [12.0:0.5:20.0]
// Active NVMe SSD wave-crest pop-up lift height (mm)
wave_lift_h = 11.0; // [7.0:0.5:14.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er16_isolinear_nvme_ssd_cooling_dock() {



    pitch = slot_w + 9.0;
    base_h = 6.5;
    wave_track_y = -dock_w * 0.5 + 19.0;
    dial_pos = [0.0, -dock_w * 0.5 - 4.0];
    dial_r = 17.5;
    rotor_pos = [dock_l * 0.5 + dial_r + 8.5, -12.0];
    wave_bar_pos = [0.0, dock_w * 0.5 + 11.5];
    bar_len = dock_l - 14.0;
    bar_d = 10.6;
    rack_pitch = 2.0 * 3.14159265 * dial_r / 18.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
    difference() {
        union() {
            // Color 1: Dark Hull Heavy Desktop Plinth, Front Pinion Turret Deck, 5 Sloped Divider Fins & Compliant S-Spring Side Grips
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    union() {
                        st_chamfer_rect_2d(dock_l, dock_w, 8);
                        translate(dial_pos)
                            st_rounded_rect_2d(46.0, 30.0, 8.0);
                    }

                render(convexity = 8)
                    for (i = [-2 : 2]) {
                        fx = i * pitch;
                        translate([fx, 0, 6.0])
                            difference() {
                                hull() {
                                    cube([8.5, dock_w - 16, 0.2], center = true);
                                    up(fin_h - 6.0)
                                        cube([5.5, dock_w - 28, 0.2], center = true);
                                }
                                translate([0, wave_track_y, 0.3])
                                    st_wave_tunnel_cutout_3d(
                                        tunnel_w = 13.8,
                                        lift_h = wave_lift_h,
                                        clear_h = 2.8,
                                        span_t = 10.5,
                                        front_open = (i == 0),
                                        front_reach = 24.0
                                    );
                            }
                    }

                // Compliant S-Spring Lateral Grip Fingers inside all 4 SSD Bays
                // (auto-centers thin 8.5mm T7 SSDs up to 14.5mm rugged NVMe enclosures!)
                up(6.0)
                    linear_extrude(height = 12.5, convexity = 8)
                        for (i = [-1.5, -0.5, 0.5, 1.5]) {
                            cx = i * pitch;
                            for (sx = [-1, 1])
                                translate([cx + sx * (slot_w * 0.5 + 0.4), 6.0])
                                    scale([sx, 1])
                                        st_spring_finger_2d(len = 20.0, depth = 2.3, wall = 1.5);
                        }
            }

            // Color 2: Operations Amber Rear Slotted LCARS Telemetry Bumper Rail
            st_color(ST_LCARS_AMBER)
                translate([0, dock_w * 0.42, 6.0])
                    linear_extrude(height = 5.5, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(dock_l - 14, 8.5, 3.0);
                            for (i = [-1.5, -0.5, 0.5, 1.5])
                                translate([i * pitch, 0])
                                    square([9.5, 12.0], center = true);
                        }

            // Color 3: Warp Cyan Isolinear Optical Circuit Caps on Fin Crests & Bay Indexes
            st_color(ST_WARP_CYAN) {
                for (i = [-2 : 2]) {
                    fx = i * pitch;
                    translate([fx, 0, fin_h - 0.4])
                        linear_extrude(height = 1.8, convexity = 6)
                            st_pill_2d(5.0, dock_w - 30);
                }
            }

            // Color 4: LCARS Gold Rear Pivot Cooling Rails, Reusable Captive 45-Deg Wave-Cam Rails & Front 16-Tooth Ratchet Hub
            st_wave_cam_rails_mount(
                track_len = bar_len,
                track_y = wave_track_y,
                base_z = base_h,
                bar_d = bar_d,
                pinion_window_w = 40.0,
                bay_count = 4,
                bay_pitch = pitch,
                rail_color = ST_LCARS_GOLD
            );

            st_color(ST_LCARS_GOLD) {
                up(6.0)
                    linear_extrude(height = 2.2, convexity = 8)
                        for (i = [-1.5, -0.5, 0.5, 1.5])
                            translate([i * pitch, dock_w * 0.22])
                                st_pill_2d(slot_w - 4.0, 7.0);

                translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                    linear_extrude(height = 3.0, convexity = 8)
                        st_ratchet_wheel_2d(8.5, 16, 0.85);

                translate([dial_pos[0], dial_pos[1], 0])
                    st_rotary_axle_post(base_h, 4.4, 7.0, 5.6, flange_h = 0.0);
            }
        }

        // Cross-Ventilation 45-Deg Self-Supporting Diamond Windows through Divider Fins (rear bay)
        translate([0, dock_w * 0.18, 19.0])
            rotate([0, 90, 0])
                cylinder(h = dock_l + 10, d = 14.0, center = true, $fn = 4);

        // 4 Underside 8x3 mm Magnet Pockets on Z = 0
        for (sx = [-dock_l * 0.36, dock_l * 0.36])
            for (sy = [-dock_w * 0.32, dock_w * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }

    // PART B: Reusable Clicky 16-Tooth Rotary Isolinear Wave-Drive Pinion Knob on Z = 0
    translate([rotor_pos[0], rotor_pos[1], 0])
        st_rotary_wave_pinion_knob(
            wheel_r = dial_r,
            pinion_teeth = 18,
            pinion_h = 5.2,
            r_pitch = 8.5,
            axle_r = 4.4,
            body_color = ST_WARP_CYAN,
            pointer_color = ST_LCARS_GOLD,
            nub_color = ST_LCARS_AMBER
        );

    // PART C: Reusable Traveling 4-Bay Sinusoidal Wave-Cam & Linear Rack Pop-Up Bar on Z = 0
    translate([wave_bar_pos[0], wave_bar_pos[1], 0])
        st_wave_cam_rack_bar(
            bar_len = bar_len,
            bar_d = bar_d,
            runner_h = 2.6,
            lift_h = wave_lift_h,
            wavelength = pitch,
            rack_pitch = rack_pitch,
            rack_teeth = 13,
            ridge_w = 5.8,
            body_color = ST_HULL_DARK,
            wave_color = ST_LCARS_GOLD,
            crest_color = ST_WARP_CYAN,
            swell_color = ST_LCARS_AMBER
        );

    // First-Layer Z=0 Breakaway Print Sprues uniting Parts A, B & C
    st_color(ST_HULL_DARK) {
        st_breakaway_sprue(
            [dock_l * 0.5 - 1.5, rotor_pos[1]],
            [rotor_pos[0] - dial_r + 1.2, rotor_pos[1]],
            2.4,
            1.0
        );
        st_breakaway_sprue(
            [0.0, dock_w * 0.5 - 1.5],
            [0.0, wave_bar_pos[1] - bar_d * 0.5 + 1.2],
            2.4,
            1.0
        );
    }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_l / 126.0, dock_w / 82.0, fin_h / 38.0, slot_w / 15.0, wave_lift_h / 11.0]), max([dock_l / 126.0, dock_w / 82.0, fin_h / 38.0, slot_w / 15.0, wave_lift_h / 11.0])], w = 126.0,
            d = 82.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 78.0, 78.0], [0.0, 0.0, 122.0, 40.0], [-56.0, 0.0, 10.0, 64.0], [56.0, 0.0, 10.0, 64.0], [0.0, -35.5, 108.0, 7.0], [0.0, 35.5, 108.0, 7.0], [0.0, -34.0, 114.0, 4.0], [0.0, 34.0, 114.0, 4.0], [0.0, 0.0, 80.0, 48.0], [0.0, 0.0, 86.0, 42.0], [0.0, -33.5, 80.0, 11.0], [0.0, 33.5, 80.0, 11.0], [-55.0, 0.0, 8.0, 68.0], [55.0, 0.0, 8.0, 68.0], [0.0, 0.0, 82.0, 44.0], [-54.5, 0.0, 13.0, 42.0], [0.0, 0.0, 78.0, 78.0, 4.8], [0.0, 0.0, 122.0, 40.0, 4.8], [0.0, -35.5, 108.0, 7.0, 4.8], [0.0, 35.5, 108.0, 7.0, 4.8], [-56.5, 0.0, 9.0, 64.0, 4.8], [56.5, 0.0, 9.0, 64.0, 4.8], [-55.0, 0.0, 6.0, 70.0, 4.8], [55.0, 0.0, 6.0, 70.0, 4.8], [0.0, 0.0, 80.0, 48.0, 4.8], [0.0, 0.0, 86.0, 42.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er16_isolinear_nvme_ssd_cooling_dock();

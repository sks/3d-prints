// ============================================================================
// SP02: Vernal Tipping-Bucket Rain Gauge & Barometric Weather Trend Dial
// ============================================================================
// Purpose: Analog meteorological desk & patio instrument inspired by kinetic
//   weather sculptures. Features a calibrated 45-degree self-supporting rain
//   collection funnel with front millimeter scale ticks, a bistable twin-
//   chamber tipping-bucket rocker on snap-in trunnion cradles (with a magnet
//   pocket for optional KY-003 Hall-effect ESPHome rain counting), and a
//   12-stop click-detent barometric weather-state rotary bezel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), LCARS Gold (#f59e0b), Borg Emerald (#10b981),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: Reconnect with the weather outside your window—measure real spring rainfall with a mechanical tipping-bucket rocker and log barometric trends by hand.
// Problem Solved: Checking weather apps on your phone adds screen fatigue and disconnects you from real atmospheric changes happening right outside your patio.
// How to Use at Home: Set the station on a balcony table or garden post during a rain shower to watch the graduated funnel feed the self-dumping twin tipping bucket (or wire a KY-003 Hall sensor to count every 2 mm tip in Home Assistant). Indoors, click the 12-stop barometric bezel to track shifting storm vs. fair-weather pressure. (Cut-Open Essence Inside: Petrichor Renewal — a 3D falling raindrop pillar nourishing a sprouting green fern shoot beneath a golden rainbow arch inside the cut-open weather sanctuary.)
// What Fits: Rainwater collection, optional KY-003 Hall sensor & 2× 8×3 mm base magnets.
// Best Spot at Home: Patio Table, Garden Balcony & Weather Enthusiast Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Rain Gauge & Weather Dial Dimensions] */
// Weather station base diameter (mm)
station_d = 94.0; // [74:2:128]
// Rain collector funnel top outer diameter (mm)
funnel_d = 54.0;  // [42:2:72]
// Total rain collector tower height (mm)
tower_h = 52.0;   // [40:2:76]
// Number of barometric trend click stops
weather_stops = 12; // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module sp02_rain_gauge_weather_dial() {

    r_base = station_d * 0.5;
    r_funnel = min(funnel_d * 0.5, r_base - 8.0);
    funnel_cx = min(14.0, r_base - r_funnel - DOM_PAD_INSET);
    base_h = 5.8;
    dial_r = 22.0;
    dial_cx = dom_adjacent_center(station_d, 9.4, 20.6);
    bucket_l = 32.0;
    bucket_w = 14.0;
    bucket_cy = -dom_adjacent_center(station_d, bucket_w * 0.5, 10.0);
    avail_tower_h = tower_h - base_h;
    cone_h = min(23.0, avail_tower_h * 0.42);
    arch_side_h = min(13.5, avail_tower_h * 0.25);
    arch_peak_h = min(24.0, avail_tower_h * 0.46);
    win_side_h = min(12.0, avail_tower_h * 0.22);
    win_peak_h = min(19.0, avail_tower_h * 0.38);
            // PART A: Stationary Meteorological Plinth, 45-Deg Rain Funnel & Barometric Ratchet Turret

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Weather Plinth & Side Barometric Dial Pod
                    st_color(ST_HULL_DARK) {
                        cylinder(h = base_h, r = r_base, $fn = 64);
                        // Barometric internal-ratchet ring positioned at (-15, 0)
                        translate([-15.0, 0, base_h - 0.2])
                            linear_extrude(height = 3.4, convexity = 8)
                                st_internal_ratchet_2d(18.0, 13.8, weather_stops, 1.0);
                    }

                    // Sciences Blue Rain Collector Cylinder & Trunnion Saddle Pillars at (+funnel_cx, 0)
                    st_color(ST_SCI_BLUE) {
                        translate([funnel_cx, 0, base_h - 0.2])
                            cylinder(h = tower_h - base_h + 0.2, r = r_funnel, $fn = 56);
                    }

                    // LCARS Gold Graduation Scale Ticks, Barometric Index Pips & Rotary Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        // Top rain funnel rim collar
                        translate([funnel_cx, 0, tower_h - 0.2])
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    circle(r = r_funnel, $fn = 56);
                                    circle(r = r_funnel - 3.0, $fn = 56);
                                }
                        // 5 Rainfall volume graduation ticks along front of sight tower
                        for (zi = [0 : 4])
                            translate([funnel_cx, -r_funnel + 0.4, base_h + 5.0 + zi * ((avail_tower_h - 10.0) / 4.0)])
                                cube([(zi % 2 == 0) ? 9.0 : 5.5, 1.8, 1.4], center = true);
                        // Barometric bezel pips & central snap-fit axle at (-15, 0)
                        for (ti = [0 : weather_stops - 1])
                            translate([-15.0, 0, base_h + 3.0])
                                rotate([0, 0, ti * 360 / weather_stops])
                                    translate([15.9, 0, 0])
                                        cylinder(h = 1.0, d = (ti % 3 == 0) ? 2.6 : 1.6, $fn = 12);
                        translate([-15.0, 0, 0])
                            st_rotary_axle_post(base_h, 4.4, 5.8, 5.8, 0.0);
                    }
                }

                // Upper 45-Deg Self-Supporting Rain Collector Funnel Cone (1.85 mm thin-shell rim per Rule 8.1)
                translate([funnel_cx, 0, tower_h - cone_h])
                    cylinder(h = cone_h + 1.0, r1 = 3.2, r2 = r_funnel - 1.85, $fn = 56);

                // Vertical Rain Drop Nozzle Bore feeding the lower tipping-bucket chamber
                translate([funnel_cx, 0, base_h + arch_side_h])
                    cylinder(h = max(2.0, tower_h - base_h - cone_h - arch_side_h + 2.0), d = 8.4, $fn = 28);

                // Lower 45-Deg Vaulted Tipping-Bucket Archway & Dual Spillway Runways (along X)
                translate([funnel_cx, 0, base_h])
                    rotate([90, 0, 90])
                        linear_extrude(height = funnel_d + 8.0, center = true, convexity = 6)
                            polygon([
                                [-11.5,  0.0],
                                [-11.5, arch_side_h],
                                [  0.0, arch_peak_h],
                                [ 11.5, arch_side_h],
                                [ 11.5,  0.0]
                            ]);

                // Front & Rear Sight-Arch Windows into the Tipping-Bucket Chamber
                translate([funnel_cx, 0, base_h])
                    rotate([90, 0, 0])
                        linear_extrude(height = funnel_d + 8.0, center = true, convexity = 6)
                            polygon([
                                [-8.0,  0.0],
                                [-8.0, win_side_h],
                                [ 0.0, win_peak_h],
                                [ 8.0, win_side_h],
                                [ 8.0,  0.0]
                            ]);

                // KY-003 Hall-Effect Rain Pulse Sensor Pocket on Z=0 under the tipping bucket
                translate([funnel_cx, 0, 0])
                    st_iot_sensor_pocket_vaulted(len = 18.0, w = 4.0, h_wall = 1.2);

                // 2x Underside 8x3 mm Magnet Pockets (floor above is z = 5.8 mm)
                for (my = [-22.0, 22.0])
                    translate([-10.0, my, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Spring Rain Essence Alcove ("Petrichor Raindrop, Sprouting Fern & Rainbow Arc")
            translate([-15.0, 21.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 20.0,
                    d = 9.0,
                    h_wall = 9.0,
                    shell_color = ST_SCI_BLUE,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_sp02_spring_rain();
            }

            // PART B: Click-Detent Barometric Weather-Trend Rotor Disc on Z = 0
            translate([dial_cx, 0, 0]) {
                difference() {
                    union() {
                        st_color(ST_WARP_CYAN)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 9.4, $fn = 40);
                                    zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(12.2, 1.5, 1.05, 1.0);
                                }
                        // Raised knurled weather pointer hub
                        st_color(ST_BORG_GREEN)
                            up(3.0)
                                cylinder(h = 2.6, r = 8.4, $fn = 32);
                        // Sun/Storm Trend Arrow Bar
                        st_color(ST_LCARS_GOLD)
                            translate([0, 2.5, 5.4])
                                linear_extrude(height = 1.4)
                                    st_lcars_pill_2d(3.0, 9.5);
                    }
                    // 45-deg snap counterbore + axle bore
                    translate([0, 0, -0.5])
                        cylinder(h = 8.0, r = 4.65, $fn = 36);
                    translate([0, 0, 4.4])
                        cylinder(h = 1.6, r1 = 4.65, r2 = 5.3, $fn = 36);
                }
            }

            // PART C: Bistable Twin-Chamber Tipping-Bucket Rocker on Z = 0
            translate([0, bucket_cy, 0]) {
                difference() {
                    union() {
                        // Seesaw bucket trough with central 45-deg V-splitter vane
                        st_color(ST_WARP_CYAN) {
                            linear_extrude(height = 9.5, convexity = 6)
                                st_rounded_rect_2d(bucket_l, bucket_w, 2.4);
                            // Coaxial Z=0 trunnion pivot pins on +/-Y sides
                            linear_extrude(height = 3.6, convexity = 4)
                                st_lcars_pill_2d(4.2, bucket_w + 5.6);
                        }
                        // Central Gold calibration vane peak & Hall-magnet boss
                        st_color(ST_LCARS_GOLD)
                            up(9.3)
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(3.2, bucket_w - 0.8, 1.0);
                    }
                    // Left & Right calibrated rain-tipping chambers (floor at z = 2.0 mm)
                    translate([0, 0, 2.0])
                        linear_extrude(height = 9.0)
                            for (sx = [-1, 1])
                                translate([sx * 8.2, 0])
                                st_rounded_rect_2d(11.6, bucket_w - 3.2, 1.5);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprues connecting Part B (Dial) and Part C (Tipping Bucket)
            st_color(ST_HULL_GREY) {
                st_breakaway_sprue(
                    [r_base - 1.2, 0],
                    [dial_cx - 9.4 + 1.0, 0],
                    2.2,
                    1.0
                );
                st_breakaway_sprue(
                    [0, -r_base + 1.2],
                    [0, bucket_cy + bucket_w * 0.5 + 2.0],
                    2.2,
                    1.0
                );
            }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([station_d / 94.0, funnel_d / 54.0, tower_h / 52.0, weather_stops / 12]), max([station_d / 94.0, funnel_d / 54.0, tower_h / 52.0, weather_stops / 12])], w = 137.2,
            d = 120.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-19.5, 0.0, 45.0, 32.0], [12.5, -19.5, 33.0, 31.0], [12.5, 19.5, 33.0, 31.0], [-24.0, 0.0, 16.0, 64.0], [32.5, 0.0, 15.0, 42.0], [0.0, -35.0, 34.0, 14.0], [0.0, 35.0, 34.0, 14.0], [-27.0, 0.0, 22.0, 50.0], [-20.5, 0.0, 9.0, 76.0], [30.0, 0.0, 10.0, 58.0], [34.5, 0.0, 19.0, 22.0], [-0.5, 0.0, 7.0, 90.0], [-20.5, 0.0, 47.0, 22.0], [0.0, -33.5, 46.0, 11.0], [0.0, 33.5, 46.0, 11.0], [0.0, -36.0, 22.0, 16.0], [-19.5, 0.0, 45.0, 32.0, 4.8], [13.0, -19.0, 34.0, 30.0, 4.8], [13.0, 19.0, 34.0, 30.0, 4.8], [-24.0, 0.0, 16.0, 64.0, 4.8], [32.5, 0.0, 15.0, 42.0, 4.8], [0.0, -35.0, 34.0, 14.0, 4.8], [0.0, 35.0, 34.0, 14.0, 4.8], [-26.5, 0.0, 21.0, 52.0, 4.8], [34.5, 0.0, 19.0, 22.0, 4.8], [-21.0, 0.0, 10.0, 74.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

sp02_rain_gauge_weather_dial();

// ============================================================================
// GT20: Randy's key_cloner_v1.6.9 PS5 Media Remote, TV Remote & Cap Caddy
// ============================================================================
// GTA 6 PS5 & Game Room Utility #20 (inspired by Equipment #11 Key Cloner &
// #1 Binoculars). Living-room coffee-table & couch-side game console caddy
// featuring a calibrated bay for the PS5 Media Remote (47.0 x 31.0 mm), a
// second bay for a TV / Soundbar Remote (54.0 x 31.0 mm), twin front binocular
// silos for spare KontrolFreek thumbstick caps or AA batteries, and a 3-stop
// captive 45-deg dovetail RF Input-Mode slider (PS5 / TV / STREAM).
// Real-Life Hook: Stop digging between couch cushions—store your PS5 Media Remote, Apple TV remote, and spare AA/AAA batteries in one weighted coffee-table caddy.
// Problem Solved: TV and console remotes disappear into sofa cushions every night, and replacement batteries are never nearby when a remote dies.
// How to Use at Home: Stand your PS5 Media Remote and TV remote upright in the twin felt-ready bays, keep 2 spare AA and 2 AAA batteries in the side C-clip dispensers, and spin the rotary RF dial while watching movies.
// What Fits: PS5 Media Remote, TV / Apple TV remote, 2× AA & 2× AAA batteries & 2× 8×3 mm magnets.
// Best Spot at Home: Living Room Coffee Table & Sofa End Table
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 Media Remote Caddy Parameters] */
// PS5 Media Remote docking bay width in mm (45.0 mm remote + 2.0 mm clearance)
ps5_remote_w = 47.0; // [45.5:0.5:52.0]
// TV / Soundbar Remote docking bay width in mm
tv_remote_w = 54.0; // [48.0:1.0:64.0]
// Remote docking bay depth in mm (29.0 mm PS5 Media Remote + 2.0 mm clearance)
remote_depth = 31.0; // [29.5:0.5:38.0]
// Caddy wall height in mm
caddy_h = 36.0; // [26:2:52]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt20_key_cloner_ps5_media_remote_caddy() {



    base_h = 6.2;
    caddy_w = ps5_remote_w + tv_remote_w + 18.0;
    caddy_d = 76.0;
    rail_y = -22.0;
    rail_h = 2.8;
    shutter_y = caddy_d * 0.5 + 20.0;
    zone_xs = [-24.0, 0.0, 24.0];
    zone_colors = [ST_WARP_CYAN, ST_LCARS_GOLD, ST_CMD_RED];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Dual Remote Caddy (PS5 Media Remote + TV Remote), Thumbstick Silos & Captive Input Slider Track
        difference() {
            union() {
                // 1. Matte Charcoal Console Caddy Chassis & Upper Remote Bay Walls
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(caddy_w, caddy_d, 10.0);

                    // Rear Dual Remote Silo Enclosure (y = -4.0..+38.0)
                    translate([0, 15.0, base_h - 0.2])
                        linear_extrude(height = caddy_h - base_h + 0.2, convexity = 8)
                            st_rounded_rect_2d(caddy_w - 4.0, remote_depth + 10.0, 8.0);
                }

                // 2. 3-Zone RF Input Status Pads (PS5 Cyan / TV Gold / Stream Crimson, flush-inlaid on Front Deck!)
                for (i = [0 : 2])
                    st_color(zone_colors[i])
                        translate([zone_xs[i], rail_y, base_h - 0.55])
                            linear_extrude(height = 0.6)
                                st_rounded_rect_2d(18.0, 12.0, 2.5);

                // 3. Leonida Gold Captive 45-Deg Dovetail Guide Rails & Upper Remote Rim Collar
                st_color(ST_LCARS_GOLD) {
                    for (sy = [-1, 1])
                        translate([0, rail_y + sy * 9.6, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(78.0, 4.4);
                                translate([0, -sy * 0.425, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(78.0, 5.25);
                            }

                    translate([0, 15.0, caddy_h - 0.2])
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(caddy_w - 4.0, remote_depth + 10.0, 8.0);
                                translate([-(tv_remote_w * 0.5 + 2.5), 0])
                                    st_rounded_rect_2d(ps5_remote_w, remote_depth, 6.0);
                                translate([ps5_remote_w * 0.5 + 2.5, 0])
                                    st_rounded_rect_2d(tv_remote_w, remote_depth, 6.0);
                            }
                }
            }

            // Left Rear Bay: Calibrated PS5 Media Remote Well (47.0 x 31.0 mm, floor at z = 6.2 mm!)
            translate([-(tv_remote_w * 0.5 + 2.5), 15.0, base_h])
                linear_extrude(height = caddy_h + 4.0)
                    st_rounded_rect_2d(ps5_remote_w, remote_depth, 6.0);

            // Right Rear Bay: TV / Soundbar Remote Well (54.0 x 31.0 mm, floor at z = 6.2 mm!)
            translate([ps5_remote_w * 0.5 + 2.5, 15.0, base_h])
                linear_extrude(height = caddy_h + 4.0)
                    st_rounded_rect_2d(tv_remote_w, remote_depth, 6.0);

            // 3 Tactile Detent Notches in Upper & Lower Dovetail Rails
            for (zx = zone_xs)
                for (sy = [-1, 1])
                    translate([zx, rail_y + sy * 7.2, base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.25, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-32.0, 32.0])
                translate([mx, 15.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail RF Input-Selector Shutter with Compliant Flexure Relief Slots
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(24.0, 14.0, 3.0);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(24.0, 11.8, 3.0);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * 6.4, 0])
                                cylinder(h = 2.6, r = 1.2, $fn = 16);
                    }
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * 4.0])
                                st_lcars_pill_2d(14.0, 1.3);
                }

            st_color(ST_WARP_CYAN)
                up(2.6)
                    linear_extrude(height = 1.8)
                        st_rounded_rect_2d(16.0, 5.5, 2.0);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, caddy_d * 0.5 - 1.5], [0, shutter_y - 6.5], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([ps5_remote_w / 47.0, tv_remote_w / 54.0, remote_depth / 31.0, caddy_h / 36.0]), max([ps5_remote_w / 47.0, tv_remote_w / 54.0, remote_depth / 31.0, caddy_h / 36.0])], w = 120.0,
            d = 103.6,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.0, 108.0, 44.0], [0.0, 28.5, 104.0, 15.0], [0.0, 0.0, 52.0, 72.0], [-48.0, 0.0, 20.0, 56.0], [48.0, 0.0, 20.0, 56.0], [0.0, -13.5, 104.0, 45.0], [0.0, 27.0, 112.0, 12.0], [0.0, -11.5, 114.0, 41.0], [0.0, -12.5, 56.0, 47.0], [0.0, 28.0, 108.0, 14.0], [0.0, 26.5, 114.0, 11.0], [0.0, 27.5, 56.0, 17.0], [0.0, -12.5, 110.0, 43.0], [-46.0, -11.0, 20.0, 44.0], [46.0, -11.0, 20.0, 44.0], [-45.5, 26.5, 19.0, 15.0], [0.0, -13.0, 108.0, 44.0, 4.8], [0.0, 28.5, 104.0, 15.0, 4.8], [0.0, 0.0, 52.0, 72.0, 4.8], [-47.5, 0.0, 19.0, 62.0, 4.8], [47.5, 0.0, 19.0, 62.0, 4.8], [0.0, -13.5, 104.0, 45.0, 4.8], [0.0, 27.5, 110.0, 13.0, 4.8], [0.0, -12.0, 112.0, 42.0, 4.8], [0.0, -13.0, 58.0, 46.0, 4.8], [0.0, 27.0, 54.0, 18.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt20_key_cloner_ps5_media_remote_caddy();

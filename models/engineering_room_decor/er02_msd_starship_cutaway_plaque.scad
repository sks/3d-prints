// ============================================================================
// ER02: Master Systems Display (MSD) Starship Cross-Section Wall Plaque
// ============================================================================
// Purpose: Chief Engineer's iconic Master Systems Display wall plaque with
//   multi-deck starship schematic cutaway, vertical warp core column, impulse
//   manifold, warp nacelle plasma conduits, and rear LED backlight channels.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), Warp Cyan (#22d3ee), Command Red (#ef4444),
//   and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Hang a glowing multi-color Master Systems Display (MSD) Starship Cross-Section schematic above your engineering desk.
// Problem Solved: Flat paper posters curl at the edges and lack 3D architectural relief or integrated WLED backlighting.
// How to Use at Home: Print the multi-color starship hull cutaway, warp core, and LCARS frame, route a 12 mm WLED strip behind the 0.80 mm translucent warp-conduit window, and mount it on your studio wall with two #8 keyhole screws or Command strips.
// What Fits: 12 mm WS2812B WLED strip, 2× #8 wall keyhole screws, 2× 3M Command strips & 2× 8×3 mm magnets.
// Best Spot at Home: Above Engineering Desk, Home Theater & Streamer Backdrop
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Plaque Dimensions] */
// Plaque width (mm)
plaque_w = 186.0; // [150:5:230]
// Plaque height (mm)
plaque_h = 96.0;  // [75:5:130]
// Base thickness (mm)
base_h = 4.8;     // [4.5:0.2:8.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er02_msd_starship_cutaway_plaque() {




    sf = (plaque_w - 42.0) / 120.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(plaque_w, plaque_h, 8);

            // Color 2: LCARS Gold Perimeter Telemetry Border, Header Tabs & Callout Lines
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.4)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            difference() {
                                st_rounded_rect_2d(plaque_w - 8, plaque_h - 8, 6);
                                st_rounded_rect_2d(plaque_w - 20, plaque_h - 22, 4);
                            }
                            // Top LCARS header pills
                            for (i = [-2 : 2])
                                translate([i * 30, plaque_h / 2 - 7.5])
                                    st_pill_2d(22, 6.5);
                            // Bottom LCARS telemetry legend pills
                            for (i = [-2 : 2])
                                translate([i * 30, -plaque_h / 2 + 7.5])
                                    st_pill_2d((i == 0) ? 26 : 18, 5.5);
                            // Left/right vertical scale ticks
                            for (sx = [-plaque_w / 2 + 14, plaque_w / 2 - 14])
                                for (k = [-3 : 3])
                                    translate([sx, k * 8.5])
                                        square([4.5, 1.4], center = true);
                        }

            // Color 3: Sciences Blue Starship Cutaway Hull + Engraved Multi-Deck Grid
            st_color(ST_SCI_BLUE) {
                // Solid base layer of the starship cutaway silhouette
                translate([-2, -1, base_h - 0.4])
                    linear_extrude(height = 1.2, convexity = 8)
                        er_starship_msd_2d(scale_f = sf);
                // Upper relief layer with carved internal multi-deck floors & bulkheads
                translate([-2, -1, base_h + 0.6])
                    linear_extrude(height = 1.0, convexity = 8)
                        difference() {
                            offset(r = -0.3)
                                er_starship_msd_2d(scale_f = sf);
                            scale([sf, sf])
                                union() {
                                    // Saucer internal deck floors
                                    for (dy = [8.4, 10.8, 13.2])
                                        translate([-30.0, dy])
                                            square([42.0, 0.85], center = true);
                                    // Saucer vertical turbolift shafts
                                    for (dx = [-42.0, -30.0, -18.0])
                                        translate([dx, 11.2])
                                            square([0.85, 6.5], center = true);
                                    // Engineering hull internal deck floors
                                    for (dy = [-8.0, -10.6, -13.0])
                                        translate([4.0, dy])
                                            square([38.0, 0.85], center = true);
                                    // Engineering hull vertical bay dividers
                                    for (dx = [-12.0, 4.0, 16.0])
                                        translate([dx, -10.5])
                                            square([0.85, 6.2], center = true);
                                }
                        }
            }

            // Color 4: Warp Cyan Vertical Matter/Antimatter Core, EPS Conduit & Warp Coils
            st_color(ST_WARP_CYAN)
                translate([-2, -1, base_h - 0.4])
                    linear_extrude(height = 2.8, convexity = 8)
                        scale([sf, sf])
                            union() {
                                // Vertical Matter/Antimatter Warp Core spanning Neck & Engineering Hull
                                translate([-5.0, -4.5])
                                    st_pill_2d(4.2, 22.0);
                                // Horizontal EPS Power Conduit feeding aft & forward systems
                                translate([-2.0, -10.5])
                                    st_pill_2d(26.0, 2.2);
                                // Angled Plasma Transfer Conduit ascending the Nacelle Pylon
                                hull() {
                                    translate([5.5, -9.5]) circle(d = 3.2, $fn = 20);
                                    translate([17.5, 13.5]) circle(d = 3.2, $fn = 20);
                                }
                                // 6 Internal Warp Field Coil Arches inside the Warp Nacelle
                                for (k = [0 : 5])
                                    translate([6.0 + k * 7.2, 14.5])
                                        st_rounded_rect_2d(4.4, 5.2, 1.2);
                            }

            // Color 5: Command Red Dilithium Chamber, Impulse Deck, Deflector & Bussard Dome
            st_color(ST_CMD_RED)
                translate([-2, -1, base_h - 0.4])
                    linear_extrude(height = 3.2, convexity = 8)
                        scale([sf, sf])
                            union() {
                                // Dilithium Crystal Articulation Chamber at Warp Core Crossroads
                                translate([-5.0, -8.5])
                                    circle(d = 6.8, $fn = 24);
                                // Antimatter Storage Pods at bottom of Engineering Hull
                                for (dx = [-11.0, 1.0])
                                    translate([dx, -14.5])
                                        st_pill_2d(4.5, 2.6);
                                // Saucer Aft Impulse Engine Crystal Assembly
                                translate([-1.0, 11.4])
                                    st_pill_2d(7.5, 3.2);
                                // Forward Navigational Deflector Dish Emitter
                                translate([-21.2, -10.8])
                                    st_pill_2d(4.5, 6.2);
                                // Forward Warp Nacelle Bussard Ramscoop Collector Cap
                                translate([-2.2, 14.5])
                                    circle(d = 7.4, $fn = 24);
                            }

            // Color 6: Opal Diffuser White WLED Backlight Telemetry Bars & Dilithium Core Diffuser Lens
            st_color(ER_DIFFUSER_WHITE) {
                up(base_h - 0.4)
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        union() {
                            for (sy = [-plaque_h * 0.26, plaque_h * 0.26])
                                for (sx = [-56, 56])
                                    translate([sx, sy])
                                        st_pill_2d(24.0, 3.6);
                        }
                translate([-2, -1, base_h - 0.4])
                    linear_extrude(height = 3.4, convexity = 6)
                        scale([sf, sf])
                            union() {
                                // Central Dilithium reaction lens pip
                                translate([-5.0, -8.5])
                                    circle(d = 3.6, $fn = 20);
                                // Warp nacelle plasma core diffuser spine
                                translate([24.0, 14.5])
                                    st_pill_2d(36.0, 1.8);
                            }
            }
        }

        // Rear ESP32-C3 SuperMini WLED Controller Pocket inside upper WLED channel (z = 0..3.0 mm)
        translate([0, plaque_h * 0.26, -eps])
            linear_extrude(height = 3.0 + eps)
                st_rounded_rect_2d(23.5, 18.0, 2.0);

        // Rear 3M Command-Strip Recesses
        for (sx = [-plaque_w * 0.36, plaque_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);

        // Dual Rear 12mm LED Backlight Channels
        for (sy = [-plaque_h * 0.26, plaque_h * 0.26])
            translate([0, sy, 0])
                er_led_strip_channel(len = plaque_w + 2, strip_w = 12.4, depth = 3.0);

        // Blind Rear Keyhole Wall Hangers (never pierce front artwork!)
        for (sx = [-plaque_w * 0.22, plaque_w * 0.22])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = base_h);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([plaque_w / 186.0, plaque_h / 96.0, base_h / 4.8]), max([plaque_w / 186.0, plaque_h / 96.0, base_h / 4.8])], w = 186.0,
            d = 96.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -39.5, 174.0, 13.0], [0.0, -1.5, 66.0, 31.0], [0.0, 41.0, 174.0, 10.0], [0.0, -11.5, 110.0, 11.0], [-85.0, 0.0, 12.0, 34.0], [85.0, 0.0, 12.0, 34.0], [-52.0, 37.5, 78.0, 9.0], [52.0, 37.5, 78.0, 9.0], [-52.0, 0.0, 6.0, 34.0], [52.0, 0.0, 6.0, 34.0], [0.0, -37.5, 182.0, 9.0], [-24.5, 15.0, 21.0, 4.0], [24.5, 15.0, 21.0, 4.0], [0.0, -39.0, 178.0, 12.0], [0.0, 40.5, 178.0, 9.0], [0.0, -10.5, 72.0, 13.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er02_msd_starship_cutaway_plaque();

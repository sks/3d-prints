// ============================================================================
// ER02: Master Systems Display (MSD) Starship Cross-Section Wall Plaque
// ============================================================================
// Purpose: Chief Engineer's iconic Master Systems Display wall plaque with
//   multi-deck starship schematic cutaway, vertical warp core column, impulse
//   manifold, warp nacelle plasma conduits, and rear LED backlight channels.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), Warp Cyan (#22d3ee), and Command Red (#ef4444).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Plaque Dimensions] */
// Plaque width (mm)
plaque_w = 186.0; // [150:5:230]
// Plaque height (mm)
plaque_h = 96.0;  // [75:5:130]
// Base thickness (mm)
base_h = 6.2;     // [5.0:0.2:8.5]

module er02_msd_starship_cutaway_plaque() {
    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(plaque_w, plaque_h, 8);

            // Color 2: LCARS Gold Perimeter Telemetry Border & Header Tabs
            st_color(ST_LCARS_GOLD)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            difference() {
                                st_rounded_rect_2d(plaque_w - 8, plaque_h - 8, 6);
                                st_rounded_rect_2d(plaque_w - 22, plaque_h - 22, 4);
                            }
                            for (i = [-2 : 2])
                                translate([i * 28, plaque_h / 2 - 7.5])
                                    st_pill_2d(20, 7);
                        }

            // Color 3: Sciences Blue Starship Cutaway Hull & Internal Deck Grid
            st_color(ST_SCI_BLUE)
                translate([-6, -2, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        er_starship_msd_2d(w = plaque_w - 44, h = plaque_h - 34);

            // Color 4: Warp Cyan Vertical Matter/Antimatter Core & Nacelle Plasma Coils
            st_color(ST_WARP_CYAN)
                translate([-6, -2, base_h - 0.4])
                    linear_extrude(height = 2.8, convexity = 8)
                        union() {
                            // Vertical Matter/Antimatter Reaction Chamber in Engineering Hull
                            translate([-6, -3])
                                st_pill_2d(6.5, 24);
                            // EPS Plasma Transfer Conduit up the Nacelle Pylon
                            hull() {
                                translate([6, -10]) circle(d = 4.5, $fn = 20);
                                translate([22, 16]) circle(d = 4.5, $fn = 20);
                            }
                            // Warp Coil Segments along Upper-Right Warp Nacelle
                            for (k = [0 : 4])
                                translate([14 + k * 9.0, 16.5])
                                    st_rounded_rect_2d(5.8, 7.2, 1.5);
                        }

            // Color 5: Command Red Impulse Engine, Deflector Dish & Bussard Collector
            st_color(ST_CMD_RED)
                translate([-6, -2, base_h - 0.4])
                    linear_extrude(height = 3.2, convexity = 8)
                        union() {
                            // Dilithium Articulation Frame
                            translate([-6, -4])
                                circle(d = 8.5, $fn = 24);
                            // Main Deflector Dish Emitter at Forward Engineering Hull
                            translate([-21, -11])
                                st_pill_2d(9, 11);
                            // Bussard Ramscoop Collector Cap at Forward Warp Nacelle Tip
                            translate([2, 16.5])
                                circle(d = 9.5, $fn = 24);
                        }
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-plaque_w * 0.36, plaque_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);

        // Dual Rear 12mm LED Backlight Channels
        for (sy = [-plaque_h * 0.24, plaque_h * 0.24])
            translate([0, sy, 0])
                er_led_strip_channel(len = plaque_w + 2, strip_w = 12.4, depth = 3.0);

        // Keyhole Wall Hangers
        for (sx = [-plaque_w * 0.22, plaque_w * 0.22])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = base_h + 4);
    }
}

er02_msd_starship_cutaway_plaque();

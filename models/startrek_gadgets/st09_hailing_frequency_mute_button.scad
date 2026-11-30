// ============================================================================
// Hailing Frequencies Mechanical Clicker & Desk Mute Fidget
// ============================================================================
// Bridge tactical LCARS "HAIL / MUTE" desktop clicker fidget and cord weight.
// Features a 1-piece compliant dual-S-spring push-button with an internal
// buckling click tooth AND a standard 14x14 mm Cherry MX switch socket.
// Real-Life Hook: Slam a real Cherry MX mechanical switch inside a heavy 'HAILING FREQUENCIES / MUTE' desk puck—while anchoring two headset cords.
// Problem Solved: Hunting for the tiny microphone mute icon with your mouse when someone coughs or knocks on your door is too slow.
// How to Use at Home: Snap a clicky Cherry MX switch + keycap into the central 14 × 14 mm socket (or wire it to a tiny RP2040/ESP32 as a real USB Zoom mute button!), anchor your headset cable in the side jaw, and spin the rotary gain ring.
// What Fits: 1× Cherry MX mechanical switch + keycap, 2× USB/audio cables & 2× 8×3 mm base magnets.
// Best Spot at Home: Right Next to Mouse or Keyboard on Work Desk
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Console Clicker Parameters] */
// Overall LCARS console width in mm
console_w = 72.0; // [50:2:100]
// Overall LCARS console depth in mm
console_d = 48.0; // [34:2:68]
// Include Cherry MX mechanical switch socket in right button
cherry_mx_socket = true;

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st09_hailing_frequency_mute_button() {



    base_h = 6.2;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Charcoal Bridge Console Housing
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(console_w, console_d, 9.0);

            // 2. LCARS Gold Swept Frame Border
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.2)
                    linear_extrude(height = 2.0, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(console_w - 3.0, console_d - 3.0, 7.5);
                            st_rounded_rect_2d(console_w - 11.0, console_d - 11.0, 4.5);
                        }

            // 3. Command Red Compliant Click-Button (Left) with S-Flexure Suspension & Compliant Detent Spring
            st_color(ST_CMD_RED)
                translate([-13.0, 0, 0])
                    linear_extrude(height = base_h + 3.2, convexity = 8)
                        difference() {
                            union() {
                                st_lcars_pill_2d(18.0, 13.0);
                                // Vertical bridge tying pill button to upper & lower S-springs
                                square([4.2, 21.6], center = true);
                                // Dual compliant S-springs tying button to outer console wall
                                translate([0, 10.5]) st_s_spring_2d(24.0, 2.0, 1.6);
                                translate([0, -10.5]) st_s_spring_2d(24.0, 2.0, 1.6);
                                // Tactile clicker tooth on left edge (clicks past housing detent tooth when toggled in Y!)
                                translate([-9.2, 0]) circle(r = 1.15, $fn = 16);
                            }
                            // Internal flexure relief slit behind the left click tooth
                            translate([-6.8, 0]) st_lcars_pill_2d(1.3, 8.2);
                        }

            // 4. Operations Amber Status / MX Switch Pod (Right)
            st_color(ST_LCARS_AMBER)
                translate([17.0, 0, base_h - 0.2])
                    linear_extrude(height = 3.0, convexity = 6)
                        st_rounded_rect_2d(22.0, 24.0, 4.0);

            // 5. Opal Diffuser White "ON AIR / MUTED" WLED Halo Diffuser Frame around Cherry MX Pod
            st_color(ER_DIFFUSER_WHITE)
                translate([17.0, 0, base_h + 2.6])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            st_rounded_rect_2d(20.6, 22.6, 3.2);
                            square([15.2, 15.2], center = true);
                        }
        }

        // Rear 45-Deg Vaulted ESP32-C3 SuperMini BLE/Wi-Fi Mute MCU & NeoPixel USB-C Cable Port (at z = 3.6 mm)
        translate([17.0, console_d * 0.35, 3.6])
            rotate([90, 0, 0])
                linear_extrude(height = 22.0, center = true, convexity = 4)
                    polygon([
                        [-4.8, 0.0],
                        [-4.8, 2.2],
                        [ 0.0, 6.2],
                        [ 4.8, 2.2],
                        [ 4.8, 0.0]
                    ]);

        // Flexure cutout window around the Command Red compliant button (leaves mating detent tooth at [-11.0, 0]!)
        translate([-13.0, 0, -0.5])
            linear_extrude(height = base_h + 5.0, convexity = 8)
                difference() {
                    st_rounded_rect_2d(22.0, 26.0, 3.5);
                    st_lcars_pill_2d(18.0, 13.0);
                    square([4.2, 21.6], center = true);
                    translate([0, 10.5]) st_s_spring_2d(24.0, 2.0, 1.6);
                    translate([0, -10.5]) st_s_spring_2d(24.0, 2.0, 1.6);
                    translate([-9.2, 0]) circle(r = 1.15, $fn = 16);
                    // Mating stationary detent tooth on the console housing wall at x = -11.0
                    translate([-11.0, 0]) circle(r = 1.15, $fn = 16);
                }

        // Standard 14.0 x 14.0 mm Cherry MX Mechanical Switch Socket on Right Pod
        if (cherry_mx_socket) {
            translate([17.0, 0, 2.8])
                linear_extrude(height = base_h + 4.0)
                    square([14.1, 14.1], center = true);
        }

        // 2x Underside 8x3 mm Neodymium Magnet Pockets
        for (mx = [-18.0, 18.0])
            translate([mx, -console_d * 0.5 + 8.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([console_w / 72.0, console_d / 48.0]), max([console_w / 72.0, console_d / 48.0])], w = 72.0,
            d = 48.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[4.0, 0.0, 8.0, 44.0], [-30.0, 0.0, 8.0, 34.0], [30.0, 0.0, 8.0, 34.0], [-9.5, 18.5, 39.0, 7.0], [0.0, -18.5, 24.0, 7.0], [-13.0, 0.0, 10.0, 8.0], [27.5, -15.0, 7.0, 12.0], [27.5, 15.0, 7.0, 12.0], [-27.5, -17.5, 7.0, 7.0], [6.5, -11.0, 13.0, 4.0], [-13.0, 0.0, 14.0, 4.0], [-28.0, 16.0, 8.0, 8.0], [5.0, 15.5, 10.0, 13.0], [5.0, -17.0, 14.0, 10.0], [-13.0, 0.0, 4.0, 10.0], [29.5, 0.0, 7.0, 38.0], [17.0, 7.0, 12.0, 30.0, 1.7], [17.0, 0.0, 16.0, 16.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st09_hailing_frequency_mute_button();

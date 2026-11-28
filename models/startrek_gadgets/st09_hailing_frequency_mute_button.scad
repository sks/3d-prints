// ============================================================================
// Hailing Frequencies Mechanical Clicker & Desk Mute Fidget
// ============================================================================
// Bridge tactical LCARS "HAIL / MUTE" desktop clicker fidget and cord weight.
// Features a 1-piece compliant dual-S-spring push-button with an internal
// buckling click tooth AND a standard 14x14 mm Cherry MX switch socket.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Console Clicker Parameters] */
// Overall LCARS console width in mm
console_w = 72.0; // [50:2:100]
// Overall LCARS console depth in mm
console_d = 48.0; // [34:2:68]
// Include Cherry MX mechanical switch socket in right button
cherry_mx_socket = true;

module st09_hailing_frequency_mute_button() {
    base_h = 8.4;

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
        }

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
}

st09_hailing_frequency_mute_button();

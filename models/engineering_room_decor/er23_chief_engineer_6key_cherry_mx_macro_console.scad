// ============================================================================
// ER23: Chief Engineer 6-Key Cherry MX Mechanical Macro Pad Console
// ============================================================================
// Purpose: Desktop Starfleet Engineering 6-key mechanical macro pad enclosure
//   with standard 14.1 x 14.1 mm Cherry MX switch sockets (19.05 mm pitch),
//   internal Raspberry Pi Pico / Pro Micro MCU wiring bay with 45-degree
//   self-supporting roof, and rear USB-C cable port.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), and Sciences Blue (#0284c7).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Macro Console Dimensions] */
// Console width (mm)
pad_w = 114.0; // [95:2:145]
// Console depth (mm)
pad_d = 84.0;  // [70:2:110]
// Console height (mm)
pad_h = 20.0;  // [16:1:28]
// Key pitch (standard 1U = 19.05 mm)
key_pitch = 19.05;

module er23_chief_engineer_6key_cherry_mx_macro_console() {
    difference() {
        union() {
            // Color 1: Dark Hull Angled Console Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = pad_h - 3.0, convexity = 6)
                    st_chamfer_rect_2d(pad_w, pad_d, 8);

            // Color 2: LCARS Gold Switch Plate Bezel & Left Elbow Column
            st_color(ST_LCARS_GOLD)
                translate([0, 0, pad_h - 3.4])
                    linear_extrude(height = 2.2, convexity = 8)
                        st_chamfer_rect_2d(pad_w - 4, pad_d - 4, 6);

            // Color 3: Operations Amber Left Command Header & Starfleet Delta
            st_color(ST_LCARS_AMBER)
                translate([-pad_w * 0.34, 0, pad_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            translate([0, 12.0])
                                st_delta_2d(w = 16, h = 22);
                            translate([0, -14.0])
                                st_rounded_rect_2d(22.0, 10.0, 3.0);
                            translate([0, -27.0])
                                st_rounded_rect_2d(22.0, 8.0, 2.5);
                        }

            // Color 4: Sciences Blue Top Telemetry Status Bar above Switch Matrix
            st_color(ST_SCI_BLUE)
                translate([12.0, pad_d * 0.34, pad_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            st_pill_2d(62.0, 7.5);
                        }
        }

        // 2x3 Matrix of Standard 14.1 x 14.1 mm Cherry MX Switch Sockets
        // Top plate is 2.2mm thick; switch stem & wiring pocket extends down to z = 4.0
        for (row = [-0.5, 0.5])
            for (col = [-1, 0, 1]) {
                kx = 12.0 + col * key_pitch;
                ky = -4.0 + row * key_pitch;
                translate([kx, ky, 4.0])
                    linear_extrude(height = pad_h + 2.0)
                        square([14.1, 14.1], center = true);
            }

        // Open-Bottom / Switch-Connected Wiring Trench linking the 6 sockets & MCU bay
        translate([12.0, -4.0, 4.0])
            linear_extrude(height = 9.0)
                square([key_pitch * 2 + 12.0, key_pitch + 12.0], center = true);

        // Rear 45-Degree Self-Supporting USB-C Cable Port opening into the wiring trench
        translate([12.0, pad_d * 0.35, 4.0])
            rotate([90, 0, 0])
                linear_extrude(height = 36.0, center = true, convexity = 4)
                    polygon([
                        [-5.5, 0],
                        [-5.5, 4.5],
                        [ 0.0, 10.0],
                        [ 5.5, 4.5],
                        [ 5.5, 0]
                    ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-pad_w * 0.36, pad_w * 0.36])
            for (sy = [-pad_d * 0.32, pad_d * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er23_chief_engineer_6key_cherry_mx_macro_console();

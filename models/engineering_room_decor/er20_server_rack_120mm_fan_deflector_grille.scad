// ============================================================================
// ER20: Starfleet 120mm Server Fan Deflector & Nacelle Shroud Grille
// ============================================================================
// Purpose: Custom 120 mm computer/server rack fan grille (standard 105 x 105 mm
//   M4 hole spacing) sculpted as a Starfleet Navigational Deflector & Warp
//   Field Coil assembly with low-turbulence radial stator vanes.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Fan Grille Dimensions] */
// Fan frame width/height (mm)
fan_size = 120.0; // [80, 92, 120, 140]
// Corner screw hole spacing (mm; 105.0 for 120mm fan)
hole_pitch = 105.0;
// Frame thickness (mm)
frame_h = 6.5;    // [4.5:0.5:10.0]

module er20_server_rack_120mm_fan_deflector_grille() {
    r_bore = fan_size * 0.46;

    difference() {
        union() {
            // Color 1: Dark Hull 120mm Square Fan Frame & 8 Radial Aerodynamic Stator Vanes
            st_color(ST_HULL_DARK)
                linear_extrude(height = frame_h, convexity = 8)
                    union() {
                        difference() {
                            st_rounded_rect_2d(fan_size, fan_size, 8);
                            circle(r = r_bore, $fn = 64);
                        }
                        for (a = [0 : 45 : 135])
                            rotate([0, 0, a])
                                square([fan_size - 4, 4.6], center = true);
                        circle(r = 19.0, $fn = 48);
                    }

            // Color 2: Sciences Blue Concentric Deflector Flow Rings
            st_color(ST_SCI_BLUE)
                translate([0, 0, frame_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            for (rf = [0.52, 0.76, 0.96])
                                difference() {
                                    circle(r = r_bore * rf, $fn = 64);
                                    circle(r = r_bore * rf - 4.0, $fn = 64);
                                }
                        }

            // Color 3: LCARS Gold Central Starfleet Delta Hub & Corner Bezels
            st_color(ST_LCARS_GOLD)
                translate([0, 0, frame_h - 0.4])
                    linear_extrude(height = 3.0, convexity = 8)
                        union() {
                            difference() {
                                circle(r = 18.0, $fn = 48);
                                circle(r = 13.5, $fn = 48);
                            }
                            translate([0, 1.0])
                                st_delta_2d(w = 18, h = 24);
                        }

            // Color 4: Warp Cyan Corner Telemetry Quadrant Arcs
            st_color(ST_WARP_CYAN)
                translate([0, 0, frame_h - 0.4])
                    linear_extrude(height = 1.6, convexity = 8)
                        for (sx = [-1, 1])
                            for (sy = [-1, 1])
                                translate([sx * hole_pitch * 0.5, sy * hole_pitch * 0.5])
                                    difference() {
                                        circle(d = 12.5, $fn = 28);
                                        circle(d = 7.5, $fn = 28);
                                    }
        }

        // 4 Standard Fan Corner Screw Bores (d = 4.6 mm with top countersink)
        for (sx = [-hole_pitch / 2, hole_pitch / 2])
            for (sy = [-hole_pitch / 2, hole_pitch / 2])
                translate([sx, sy, -0.5]) {
                    cylinder(h = frame_h + 4.0, r = r_poly(4.6, 24), $fn = 24);
                    translate([0, 0, 3.5])
                        cylinder(h = frame_h + 2.0, d = 8.4, $fn = 24);
                }

        // 4 Underside 8x3 mm Magnet Pockets for Tool-Free Steel Case Attachment
        for (a = [0, 90, 180, 270])
            rotate([0, 0, a])
                translate([fan_size * 0.44, 0, 0])
                    st_mag_pocket_bottom();
    }
}

er20_server_rack_120mm_fan_deflector_grille();

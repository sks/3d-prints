// ============================================================================
// ER29: "MAIN ENGINEERING — DECK 36" Over-Doorway Bulkhead Header Plaque
// ============================================================================
// Purpose: Over-doorframe Starfleet Main Engineering corridor header plaque
//   with raised 3D architectural bulkhead framing, Starfleet Corps of Engineers
//   insignia, interlocking side dovetails, and rear WLED backlight channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Door Header Dimensions] */
// Plaque width (mm)
header_w = 210.0; // [160:5:240]
// Plaque height (mm)
header_h = 68.0;  // [52:2:95]
// Base thickness (mm)
base_h = 6.2;     // [5.0:0.2:8.5]

module er29_main_engineering_deck_doorframe_header() {
    difference() {
        union() {
            // Color 1: Dark Hull Corridor Bulkhead Backing Plate
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(header_w, header_h, 10);

            // Color 2: Operations Amber Perimeter Corridor Coaming & LCARS Side Bars
            st_color(ST_LCARS_AMBER)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            difference() {
                                st_chamfer_rect_2d(header_w - 6, header_h - 6, 8);
                                st_chamfer_rect_2d(header_w - 22, header_h - 18, 4);
                            }
                            for (sx = [-header_w * 0.40, header_w * 0.40])
                                translate([sx, 0])
                                    st_rounded_rect_2d(18.0, header_h - 22, 3.0);
                        }

            // Color 3: LCARS Gold Left & Right Starfleet Delta Seals & Deck Tabs
            st_color(ST_LCARS_GOLD)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 2.8, convexity = 8)
                        union() {
                            for (sx = [-header_w * 0.40, header_w * 0.40])
                                translate([sx, 0])
                                    st_delta_2d(w = 13, h = 18);
                            for (i = [-2 : 2])
                                translate([i * 26.0, header_h * 0.25])
                                    st_pill_2d(18.0, 5.5);
                        }

            // Color 4: Starfleet Silver Raised 3D "MAIN ENGINEERING" Bulkhead Lettering
            st_color(ST_STAR_SILVER)
                translate([0, -5.0, base_h - 0.4])
                    linear_extrude(height = 2.6, convexity = 10)
                        offset(r = 0.25)
                            text(
                                "MAIN ENGINEERING",
                                size = 9.2,
                                font = "Liberation Sans:style=Bold",
                                halign = "center",
                                valign = "center"
                            );
        }

        // Rear 12.4 mm WLED Cove Backlight Channel
        er_led_strip_channel(len = header_w + 4, strip_w = 12.4, depth = 3.0);

        // Rear 3M Command-Strip Recesses
        for (sx = [-header_w * 0.36, header_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.0, l = 48.0, depth = 1.4);

        // Dual Wall-Screw Keyholes
        for (sx = [-header_w * 0.24, header_w * 0.24])
            translate([sx, -4.0, 0])
                er_keyhole_thru(total_h = base_h + 4);
    }
}

er29_main_engineering_deck_doorframe_header();

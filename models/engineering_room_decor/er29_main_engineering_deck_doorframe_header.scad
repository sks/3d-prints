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
            // Color 1: Dark Hull Corridor Bulkhead Backing Plate with Interlocking Side Dovetails
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    difference() {
                        union() {
                            st_chamfer_rect_2d(header_w, header_h, 10);
                            // Right-edge male interlocking dovetail tab
                            translate([header_w / 2 - 0.5, 0])
                                er_dovetail_tab_2d(neck_w = 10.0, head_w = 14.0, len = 6.0, clearance = 0.2);
                        }
                        // Left-edge female interlocking dovetail socket
                        translate([-header_w / 2 - 0.1, 0])
                            er_dovetail_tab_2d(neck_w = 10.0, head_w = 14.0, len = 5.8, clearance = -0.2);
                    }

            // Color 2: Operations Amber Perimeter Corridor Coaming & LCARS Side Bars
            st_color(ST_LCARS_AMBER)
                up(base_h - 0.4)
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

            // Color 3: LCARS Gold Left & Right Starfleet Delta Seals, Deck Tabs & Sub-Header
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.4)
                    linear_extrude(height = 2.8, convexity = 8)
                        union() {
                            for (sx = [-header_w * 0.40, header_w * 0.40])
                                translate([sx, 0])
                                    st_delta_2d(w = 13, h = 18);
                            for (sx = [-64.0, 64.0])
                                translate([sx, header_h * 0.23])
                                    st_pill_2d(14.0, 5.5);
                            translate([0, header_h * 0.23])
                                text(
                                    "DECK 36 // SECTOR 001",
                                    size = 4.5,
                                    font = "Liberation Sans:style=Bold",
                                    halign = "center",
                                    valign = "center"
                                );
                        }

            // Color 4: Starfleet Silver Raised 3D "MAIN ENGINEERING" Bulkhead Lettering
            st_color(ST_STAR_SILVER)
                translate([0, -5.5, base_h - 0.4])
                    linear_extrude(height = 2.6, convexity = 10)
                        offset(r = 0.20)
                            text(
                                "MAIN ENGINEERING",
                                size = 9.0,
                                font = "Liberation Sans:style=Bold",
                                halign = "center",
                                valign = "center"
                            );
        }

        // Rear 12.4 mm WLED Cove Backlight Channel along Lower Bulkhead (separated from upper keyholes!)
        translate([0, -header_h * 0.25, 0])
            er_led_strip_channel(len = header_w - 16, strip_w = 12.4, depth = 3.0);

        // Rear 3M Command-Strip Recesses
        for (sx = [-header_w * 0.36, header_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.0, l = 48.0, depth = 1.4);

        // Blind Rear Wall-Screw Keyholes on Upper Bulkhead (completely clear of WLED channel & front lettering!)
        for (sx = [-header_w * 0.24, header_w * 0.24])
            translate([sx, header_h * 0.12, 0])
                er_keyhole_thru(total_h = base_h);
    }
}

er29_main_engineering_deck_doorframe_header();

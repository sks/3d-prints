// ============================================================================
// ER29: "MAIN ENGINEERING — DECK 36" Over-Doorway Bulkhead Header Plaque
// ============================================================================
// Purpose: Over-doorframe Starfleet Main Engineering corridor header plaque
//   with raised 3D architectural bulkhead framing, Starfleet Corps of Engineers
//   insignia, interlocking side dovetails, and rear WLED backlight channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Crown your home-office, workshop, or server-room doorway with an authentic 'MAIN ENGINEERING — DECK 36' bulkhead header plaque.
// Problem Solved: Walking into your workshop or home office feels ordinary when the doorway looks like every other bedroom in the house.
// How to Use at Home: Stick this lightweight isogrid-cored bulkhead plaque directly onto the top doorframe trim using two 3M Command strips (or hang it on two #8 keyhole screws) and set the rotary deck-status bezel.
// What Fits: 2× 3M Command strips, 2× #8 wall keyhole screws & 2× 8×3 mm steel-doorframe magnets.
// Best Spot at Home: Top Doorframe of Home Office, Maker Workshop & Server Room
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Door Header Dimensions] */
// Plaque width (mm)
header_w = 210.0; // [160:5:240]
// Plaque height (mm)
header_h = 68.0;  // [52:2:95]
// Base thickness (mm)
base_h = 4.8;     // [4.5:0.2:8.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er29_main_engineering_deck_doorframe_header() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([header_w / 210.0, header_h / 68.0, base_h / 4.8]), max([header_w / 210.0, header_h / 68.0, base_h / 4.8])], w = 222.0,
            d = 68.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 11.5, 84.0, 41.0], [0.0, -29.0, 190.0, 6.0], [0.0, 29.0, 190.0, 6.0], [95.0, 7.5, 16.0, 33.0], [0.0, -3.5, 128.0, 11.0], [-92.0, 10.5, 10.0, 39.0], [0.0, 27.0, 128.0, 10.0], [0.0, -28.5, 132.0, 7.0], [-61.5, 11.5, 5.0, 41.0], [61.5, 11.5, 5.0, 41.0], [-95.0, 16.5, 16.0, 15.0], [-101.0, -16.5, 4.0, 15.0], [101.0, 0.0, 4.0, 48.0], [98.0, 0.0, 22.0, 4.0], [92.5, 26.0, 13.0, 4.0], [-91.5, -27.0, 13.0, 4.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er29_main_engineering_deck_doorframe_header();

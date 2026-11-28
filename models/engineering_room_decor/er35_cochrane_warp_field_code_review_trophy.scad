// ============================================================================
// ER35: Zefram Cochrane Warp Field & "SHIP IT" Code-Review Engineering Trophy
// ============================================================================
// Purpose: Chief Engineer's desk/shelf achievement monument inspired by Zefram
//   Cochrane's Phoenix Warp Flight Monument and the Starfleet Corps of Engineers
//   crest, celebrating zero-bug releases and legendary production deployments.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), and Command Red (#ef4444).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Trophy Dimensions] */
// Base pedestal diameter (mm)
base_d = 96.0;    // [75:2:130]
// Total monument height (mm)
trophy_h = 112.0; // [85:4:160]

module er35_cochrane_warp_field_code_review_trophy() {
    difference() {
        union() {
            // Color 1: Dark Hull Stepped Octagonal Monument Plinth
            st_color(ST_HULL_DARK) {
                cylinder(h = 8.0, d1 = base_d, d2 = base_d - 8.0, $fn = 8);
                translate([0, 0, 7.6])
                    cylinder(h = 6.0, d1 = base_d - 14.0, d2 = base_d - 22.0, $fn = 8);
            }

            // Color 2: Warp Cyan Swept Parabolic Warp Field Arcs (Self-Supporting <= 45 deg!)
            st_color(ST_WARP_CYAN)
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 16.0, 0, 13.0])
                            cylinder(h = 2.0, d = 14.0, $fn = 28);
                        translate([sx * 28.0, 0, trophy_h * 0.62])
                            cylinder(h = 2.0, d = 9.0, $fn = 24);
                    }

            // Color 3: LCARS Gold Central Starfleet Delta Spire & SCE Gear Ring
            st_color(ST_LCARS_GOLD) {
                // Starfleet Corps of Engineers Gear Collar on Pedestal
                translate([0, 0, 13.2])
                    linear_extrude(height = 4.0, convexity = 8)
                        er_sce_gear_delta_2d(r_outer = (base_d - 26.0) * 0.5, teeth = 16);

                // Soaring Central Asymmetric Starfleet Delta Monument Spire
                translate([0, 0, 13.0])
                    linear_extrude(height = trophy_h - 13.0, scale = [0.28, 0.28], convexity = 8)
                        st_delta_2d(w = 34, h = 44);
            }

            // Color 4: Command Red Twin Phoenix Warp Nacelle Pods & Bussard Caps
            st_color(ST_CMD_RED)
                for (sx = [-1, 1])
                    translate([sx * 28.0, 0, trophy_h * 0.42]) {
                        cylinder(h = 6.0, d1 = 6.0, d2 = 12.0, $fn = 28);
                        translate([0, 0, 6.0])
                            cylinder(h = 22.0, d = 12.0, $fn = 28);
                        translate([0, 0, 28.0])
                            cylinder(h = 6.0, d1 = 12.0, d2 = 4.0, $fn = 28);
                    }
        }

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (a = [0, 90, 180, 270])
            rotate([0, 0, a])
                translate([base_d * 0.32, 0, 0])
                    st_mag_pocket_bottom();
    }
}

er35_cochrane_warp_field_code_review_trophy();

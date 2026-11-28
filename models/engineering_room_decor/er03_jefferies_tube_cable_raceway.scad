// ============================================================================
// ER03: Jefferies Tube Ribbed Wall Cable Raceway Conduit
// ============================================================================
// Purpose: Wall-mounted modular cable management raceway styled after a
//   Starfleet Jefferies Tube service tunnel, concealing monitor power, HDMI,
//   and Ethernet cables behind structural truss ribs and plasma accent bars.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Starfleet Grey (#64748b),
//   Operations Amber (#f97316), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Conduit Dimensions] */
// Conduit segment length (mm)
seg_len = 165.0; // [120:5:220]
// Conduit width (mm)
seg_w = 52.0;    // [40:2:75]
// Conduit height (mm)
seg_h = 22.0;    // [18:1:32]
// Number of structural truss ribs
rib_count = 5;   // [3:1:8]

module er03_jefferies_tube_cable_raceway() {
    rib_pitch = (seg_len - 24) / max(1, rib_count - 1);

    difference() {
        union() {
            // Color 1: Dark Bulkhead Mounting Base & Side Cable Retaining Walls
            st_color(ST_HULL_DARK) {
                // Flat mounting flange on Z = 0
                linear_extrude(height = 4.2, convexity = 6)
                    difference() {
                        union() {
                            st_rounded_rect_2d(seg_len, seg_w, 5);
                            // Male interlocking end dovetail
                            translate([seg_len / 2 - 0.5, 0])
                                er_dovetail_tab_2d(neck_w = 10, head_w = 14, len = 6.0, clearance = 0.2);
                        }
                        // Female interlocking end dovetail
                        translate([-seg_len / 2 - 0.1, 0])
                            er_dovetail_tab_2d(neck_w = 10, head_w = 14, len = 5.7, clearance = -0.2);
                    }

                // Sloped outer conduit sidewalls + center divider spine
                for (sy = [-seg_w * 0.30, 0, seg_w * 0.30])
                    translate([0, sy, 4.0])
                        hull() {
                            translate([0, 0, 0.1])
                                cube([seg_len - 8, 4.2, 0.2], center = true);
                            translate([0, 0, seg_h - 6.5])
                                cube([seg_len - 12, 3.0, 0.2], center = true);
                        }
            }

            // Color 2: Starfleet Grey Jefferies Tube Self-Supporting 45-Deg Arch Ribs
            st_color(ST_HULL_GREY)
                for (i = [0 : rib_count - 1]) {
                    rx = -((rib_count - 1) * rib_pitch) / 2 + i * rib_pitch;
                    translate([rx, 0, 4.0])
                        rotate([90, 0, 90])
                            linear_extrude(height = 8.0, center = true, convexity = 6)
                                polygon([
                                    [-seg_w * 0.36, 0],
                                    [-seg_w * 0.25, seg_h - 4.0],
                                    [ seg_w * 0.25, seg_h - 4.0],
                                    [ seg_w * 0.36, 0]
                                ]);
                }

            // Color 3: Operations Amber Top Service Crown & Sector Identification Badges
            st_color(ST_LCARS_AMBER)
                translate([0, 0, seg_h - 2.4])
                    linear_extrude(height = 1.6, convexity = 6)
                        union() {
                            st_pill_2d(seg_len - 16, 12.0);
                            for (i = [0 : rib_count - 1]) {
                                rx = -((rib_count - 1) * rib_pitch) / 2 + i * rib_pitch;
                                translate([rx, 0])
                                    st_rounded_rect_2d(5.5, seg_w * 0.44, 1.5);
                            }
                        }

            // Color 4: Warp Cyan Plasma Guide Strips along Top Crown
            st_color(ST_WARP_CYAN)
                translate([0, 0, seg_h - 1.2])
                    linear_extrude(height = 1.2, convexity = 6)
                        for (sy = [-3.2, 3.2])
                            translate([0, sy])
                                st_pill_2d(seg_len - 24, 2.2);
        }

        // Dual Longitudinal 45-Deg Vaulted Cable Tunnels (Zero internal supports required!)
        for (sy = [-seg_w * 0.15, seg_w * 0.15])
            translate([0, sy, 4.0])
                rotate([90, 0, 90])
                    linear_extrude(height = seg_len + 20, center = true, convexity = 6)
                        polygon([
                            [-5.4, 0],
                            [-5.4, 7.5],
                            [ 0.0, 12.9],
                            [ 5.4, 7.5],
                            [ 5.4, 0]
                        ]);

        // Side Cable Snap-In Insertion Slot on Upper Flank (allows pushing cables in without threading)
        for (sy = [-1, 1])
            translate([0, sy * (seg_w * 0.33), 10.5])
                cube([seg_len + 20, 10.0, 4.8], center = true);

        // Rear 3M Command-Strip Recesses
        for (sx = [-seg_len * 0.32, seg_len * 0.32])
            translate([sx, 0, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 19.5, l = 42.0, depth = 1.4);
    }
}

er03_jefferies_tube_cable_raceway();

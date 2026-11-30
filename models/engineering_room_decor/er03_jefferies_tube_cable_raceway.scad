// ============================================================================
// ER03: Jefferies Tube Ribbed Wall Cable Raceway Conduit
// ============================================================================
// Purpose: Wall-mounted modular cable management raceway styled after a
//   Starfleet Jefferies Tube service tunnel, concealing monitor power, HDMI,
//   and Ethernet cables behind structural truss ribs and plasma accent bars.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Starfleet Grey (#64748b),
//   Operations Amber (#f97316), and Warp Cyan (#22d3ee).
// Real-Life Hook: Hide dangling monitor, Ethernet, and power cords along your wall or under your desk inside a ribbed 'Jefferies Tube' conduit raceway.
// Problem Solved: Exposed black cables dropping from a wall-mounted TV or standing desk ruin a clean room setup.
// How to Use at Home: Mount the raceway base to your wall or desk underside using #8 screws or 3M Command strips, lay up to 5 HDMI, USB-C, or power cables into the channels, and snap the ribbed Jefferies Tube bulkhead cover over the top.
// What Fits: 4–6× HDMI / DisplayPort / Ethernet / power cables, #8 screws, 3M Command strips & 8×3 mm magnets.
// Best Spot at Home: Below Wall-Mounted Monitor/TV & Under Standing Desk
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

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er03_jefferies_tube_cable_raceway() {




    rib_pitch = (seg_len - 26) / max(1, rib_count - 1);
    trough_w  = 22.0; // Wide central cable bay
    throat_w  = 9.6;  // Compliant front snap-in cable insertion slot

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Bulkhead Mounting Base & Continuous Sloped Cable Trough Walls
            st_color(ST_HULL_DARK) {
                // Flat mounting flange on Z = 0 with twin off-axis dovetails (never blocking cable channel!)
                linear_extrude(height = 4.0, convexity = 6)
                    difference() {
                        union() {
                            st_rounded_rect_2d(seg_len, seg_w, 5);
                            // Male interlocking end dovetails on outer mounting flanges
                            for (sy = [-seg_w * 0.34, seg_w * 0.34])
                                translate([seg_len / 2 - 0.5, sy])
                                    er_dovetail_tab_2d(neck_w = 6.5, head_w = 9.5, len = 5.5, clearance = 0.2);
                        }
                        // Female interlocking end dovetails on opposite end
                        for (sy = [-seg_w * 0.34, seg_w * 0.34])
                            translate([-seg_len / 2 - 0.1, sy])
                                er_dovetail_tab_2d(neck_w = 6.5, head_w = 9.5, len = 5.3, clearance = -0.2);
                    }

                // Continuous inner Jefferies Tube containment sidewalls with inward retention lips
                up(3.8)
                    rotate([90, 0, 90])
                        linear_extrude(height = seg_len - 4, center = true, convexity = 6)
                            for (sy = [-1, 1])
                                scale([sy, 1])
                                    polygon([
                                        [trough_w * 0.5,        0.0],
                                        [trough_w * 0.5 + 4.8,  0.0],
                                        [trough_w * 0.5 + 2.5,  seg_h - 5.8],
                                        [throat_w * 0.5 + 1.8,  seg_h - 4.2],
                                        [throat_w * 0.5,        seg_h - 4.2],
                                        [throat_w * 0.5,        seg_h - 6.6],
                                        [trough_w * 0.5,        seg_h - 9.0]
                                    ]);
            }

            // Color 2: Starfleet Grey Jefferies Tube Self-Supporting 45-Deg Arch Ribs
            // (split across the central 9.6 mm snap-in cable throat with flared V-entry horns!)
            st_color(ST_HULL_GREY)
                for (i = [0 : rib_count - 1]) {
                    rx = -((rib_count - 1) * rib_pitch) / 2 + i * rib_pitch;
                    translate([rx, 0, 3.8])
                        rotate([90, 0, 90])
                            linear_extrude(height = 8.5, center = true, convexity = 6)
                                for (sy = [-1, 1])
                                    scale([sy, 1])
                                        polygon([
                                            [trough_w * 0.5,       0.0],
                                            [seg_w * 0.42,         0.0],
                                            [seg_w * 0.30,         seg_h - 4.8],
                                            [throat_w * 0.5 + 2.2, seg_h - 3.8],
                                            [throat_w * 0.5,       seg_h - 4.6],
                                            [throat_w * 0.5,       seg_h - 6.8],
                                            [trough_w * 0.5,       seg_h - 9.2]
                                        ]);
                }

            // Color 3: Operations Amber Top Service Crown & Rib Identification Clamps
            st_color(ST_LCARS_AMBER)
                up(seg_h - 2.4)
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sy = [-1, 1])
                            scale([1, sy])
                                union() {
                                    translate([0, throat_w * 0.5 + 3.2])
                                        st_pill_2d(seg_len - 10, 4.6);
                                    for (i = [0 : rib_count - 1]) {
                                        rx = -((rib_count - 1) * rib_pitch) / 2 + i * rib_pitch;
                                        translate([rx, throat_w * 0.5 + 5.8])
                                            st_rounded_rect_2d(6.0, 9.0, 1.5);
                                    }
                                }

            // Color 4: Warp Cyan Dual Plasma Guide Rails flanking the Snap-In Cable Throat
            st_color(ST_WARP_CYAN)
                up(seg_h - 1.2)
                    linear_extrude(height = 1.2, convexity = 6)
                        for (sy = [-1, 1])
                            translate([0, sy * (throat_w * 0.5 + 2.8)])
                                st_pill_2d(seg_len - 16, 2.4);
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-seg_len * 0.32, seg_len * 0.32])
            translate([sx, 0, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 19.5, l = 42.0, depth = 1.4);

        // Blind Rear Keyhole Mounts on Outer Flanges (clear of central cable bay & outer flange edges)
        for (sx = [-seg_len * 0.22, seg_len * 0.22])
            for (sy = [-18.0, 12.5])
                translate([sx, sy, 0])
                    er_keyhole_thru(total_h = 4.0, head_d = 7.4, shaft_d = 3.8, slot_len = 5.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([seg_len / 165.0, seg_w / 52.0, seg_h / 22.0, rib_count / 5]), max([seg_len / 165.0, seg_w / 52.0, seg_h / 22.0, rib_count / 5])], w = 170.0,
            d = 52.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 58.0, 48.0], [61.5, -18.0, 35.0, 12.0], [61.5, 18.0, 35.0, 12.0], [-59.5, -18.0, 31.0, 12.0], [-59.5, 18.0, 31.0, 12.0], [78.5, 0.0, 5.0, 42.0], [-78.5, 0.0, 5.0, 22.0], [0.0, 0.5, 60.0, 19.0], [61.0, -22.0, 36.0, 4.0], [-59.0, -22.0, 32.0, 4.0], [76.5, -17.0, 7.0, 12.0], [76.5, 17.0, 7.0, 12.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er03_jefferies_tube_cable_raceway();

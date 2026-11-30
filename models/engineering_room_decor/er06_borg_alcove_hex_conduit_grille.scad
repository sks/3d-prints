// ============================================================================
// ER06: Borg Regeneration Alcove Hexagonal Wall Conduit Grille
// ============================================================================
// Purpose: Biomechanical Borg regeneration alcove wall medallion with radial
//   subspace distribution rings, industrial conduit ribs, and rear WLED strip
//   backlight channel for eerie green ambient wall glow.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Add biomechanical Borg Regeneration Alcove texture and green WLED under-glow to your PC wall or hex tile array.
// Problem Solved: Standard room decor lacks the layered 3D depth of real sci-fi set architecture.
// How to Use at Home: Backlight the radial 0.80 mm diffuser ring with a green WLED strip, snap it into your modular hex wall grid using perimeter 8×3 mm magnets, or hang it solo above your PC tower.
// What Fits: 12 mm WS2812B WLED strip, #8 wall keyhole screw, 3M Command strip & 8×3 mm magnets.
// Best Spot at Home: PC Battlestation Wall, Server Closet & Hex Tile Grid
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Alcove Grille Dimensions] */
// Outer diameter (mm)
alcove_d = 148.0; // [110:4:200]
// Total depth (mm)
alcove_h = 11.0;  // [8:0.5:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er06_borg_alcove_hex_conduit_grille() {




    r_out = alcove_d / 2;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Biomechanical Open-Sector Chassis Ring & 12 Radial Conduit Ribs
            // (12 open sector windows allow rear WLED light to illuminate the Borg Emerald diffuser!)
            st_color(ST_HULL_DARK)
                linear_extrude(height = 4.8, convexity = 8)
                    union() {
                        difference() {
                            circle(r = r_out, $fn = 12);
                            circle(r = r_out - 15, $fn = 12);
                        }
                        for (a = [0 : 30 : 150])
                            rotate([0, 0, a])
                                square([alcove_d - 6, 5.8], center = true);
                        circle(r = r_out * 0.30, $fn = 12);
                    }

            // Color 2: Borg Emerald 0.8mm Translucent Backlit Diffuser Disc + Concentric Regeneration Coils
            st_color(ST_BORG_GREEN) {
                // 0.8 mm translucent emerald light-diffuser membrane spanning all 12 sector windows
                up(4.6)
                    linear_extrude(height = 0.8, convexity = 8)
                        difference() {
                            circle(r = r_out - 4.0, $fn = 36);
                            circle(r = r_out * 0.14, $fn = 12);
                        }
                // Raised concentric Borg regeneration coils & central hexagonal neural ring
                up(5.2)
                    linear_extrude(height = 2.2, convexity = 8)
                        union() {
                            for (rf = [0.42, 0.56, 0.70, 0.84])
                                difference() {
                                    circle(r = r_out * rf, $fn = 48);
                                    circle(r = r_out * rf - 3.6, $fn = 48);
                                }
                            difference() {
                                circle(r = r_out * 0.25, $fn = 6);
                                circle(r = r_out * 0.13, $fn = 6);
                            }
                        }
            }

            // Color 3: Starfleet Grey Biomechanical Over-Conduit Truss Struts & Alcove Claws
            st_color(ST_HULL_GREY)
                up(7.0)
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 15])
                                    translate([r_out * 0.56, 0])
                                        st_rounded_rect_2d(r_out * 0.68, 7.5, 2.0);
                            difference() {
                                circle(r = r_out - 3.0, $fn = 12);
                                circle(r = r_out - 9.0, $fn = 12);
                            }
                        }

            // Color 4: Starfleet Silver Central Borg Transceiver Crown & Subspace Nodes
            st_color(ST_STAR_SILVER)
                up(9.0)
                    linear_extrude(height = alcove_h - 9.0, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out * 0.28, $fn = 12);
                                circle(r = r_out * 0.18, $fn = 12);
                            }
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 15]) {
                                    translate([r_out * 0.82, 0])
                                        circle(d = 8.0, $fn = 16);
                                    translate([r_out * 0.44, 0])
                                        circle(d = 5.5, $fn = 6);
                                }
                        }
        }

        // Cross-Shaped Rear 12mm WLED Strip Channels + Circular LED Distribution Trench
        zrot_copies(rots = [0, 90])
                er_led_strip_channel(len = alcove_d + 4, strip_w = 12.4, depth = 3.2);

        // Rear 3M Command-Strip Recesses on Outer Rim Flanks
        for (sx = [-r_out * 0.78, r_out * 0.78])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 17.5, l = 40.0, depth = 1.4);

        // Dual Blind Rear Keyhole Mounts on Solid Outer Rim (clear of x=0 WLED channel!)
        for (sx = [-24.0, 24.0])
            translate([sx, r_out * 0.78, 0])
                er_keyhole_thru(total_h = 4.8, head_d = 8.0, shaft_d = 4.2, slot_len = 5.5);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([alcove_d / 148.0, alcove_h / 11.0]), max([alcove_d / 148.0, alcove_h / 11.0])], w = 148.0,
            d = 148.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-24.0, -60.0, 22.0, 6.0], [24.0, -60.0, 22.0, 6.0], [-58.5, -29.5, 7.0, 15.0], [58.5, -29.5, 7.0, 15.0], [-58.5, 29.5, 7.0, 15.0], [58.5, 29.5, 7.0, 15.0], [-35.0, -54.0, 14.0, 6.0], [35.0, -54.0, 14.0, 6.0], [-12.0, 63.5, 8.0, 9.0], [12.0, 63.5, 8.0, 9.0], [-45.0, -46.0, 8.0, 8.0], [45.0, -46.0, 8.0, 8.0], [-50.0, 41.0, 8.0, 8.0], [50.0, 41.0, 8.0, 8.0], [-41.0, 50.0, 8.0, 8.0], [41.0, 50.0, 8.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er06_borg_alcove_hex_conduit_grille();

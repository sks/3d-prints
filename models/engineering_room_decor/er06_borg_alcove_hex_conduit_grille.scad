// ============================================================================
// ER06: Borg Regeneration Alcove Hexagonal Wall Conduit Grille
// ============================================================================
// Purpose: Biomechanical Borg regeneration alcove wall medallion with radial
//   subspace distribution rings, industrial conduit ribs, and rear WLED strip
//   backlight channel for eerie green ambient wall glow.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Alcove Grille Dimensions] */
// Outer diameter (mm)
alcove_d = 148.0; // [110:4:200]
// Total depth (mm)
alcove_h = 11.0;  // [8:0.5:16]

module er06_borg_alcove_hex_conduit_grille() {
    r_out = alcove_d / 2;

    difference() {
        union() {
            // Color 1: Dark Hull Biomechanical Chassis Ring & Cross-Ribs
            st_color(ST_HULL_DARK)
                linear_extrude(height = 5.4, convexity = 8)
                    union() {
                        difference() {
                            circle(r = r_out, $fn = 12);
                            circle(r = r_out - 14, $fn = 12);
                        }
                        for (a = [0 : 30 : 150])
                            rotate([0, 0, a])
                                square([alcove_d - 8, 6.0], center = true);
                        circle(r = r_out * 0.34, $fn = 12);
                    }

            // Color 2: Borg Emerald Glowing Concentric Regeneration Coils
            st_color(ST_BORG_GREEN)
                translate([0, 0, 5.0])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            for (rf = [0.44, 0.64, 0.84])
                                difference() {
                                    circle(r = r_out * rf, $fn = 48);
                                    circle(r = r_out * rf - 4.2, $fn = 48);
                                }
                            difference() {
                                circle(r = r_out * 0.24, $fn = 6);
                                circle(r = r_out * 0.12, $fn = 6);
                            }
                        }

            // Color 3: Starfleet Grey Industrial Over-Conduit Truss Struts
            st_color(ST_HULL_GREY)
                translate([0, 0, 7.0])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 15])
                                    translate([r_out * 0.56, 0])
                                        st_rounded_rect_2d(r_out * 0.68, 7.5, 2.0);
                        }

            // Color 4: Starfleet Silver Central Borg Transceiver Crown & Nodes
            st_color(ST_STAR_SILVER)
                translate([0, 0, 9.0])
                    linear_extrude(height = alcove_h - 9.0, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out * 0.28, $fn = 12);
                                circle(r = r_out * 0.18, $fn = 12);
                            }
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 15])
                                    translate([r_out * 0.82, 0])
                                        circle(d = 8.0, $fn = 16);
                        }
        }

        // Cross-Shaped Rear 12mm LED Strip Channels
        for (a = [0, 90])
            rotate([0, 0, a])
                er_led_strip_channel(len = alcove_d + 4, strip_w = 12.4, depth = 3.0);

        // Rear 3M Command-Strip Recesses on Outer Flanks
        for (sx = [-r_out * 0.68, r_out * 0.68])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 42.0, depth = 1.4);
    }
}

er06_borg_alcove_hex_conduit_grille();

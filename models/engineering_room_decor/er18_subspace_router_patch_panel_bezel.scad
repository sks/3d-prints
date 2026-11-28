// ============================================================================
// ER18: Subspace Transceiver 6-Port Ethernet & Fiber Patch-Panel Bulkhead
// ============================================================================
// Purpose: Wall- or rack-mounted 6-port CAT6A / fiber-optic cable organizer and
//   homelab patch-panel bezel with color-coded LCARS port telemetry tags,
//   compliant snap-in RJ45 cable jaws, and magnetic rack attachment.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), and Command Red (#ef4444).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Patch Panel Dimensions] */
// Panel width (mm)
panel_w = 172.0; // [130:4:220]
// Panel height (mm)
panel_h = 64.0;  // [50:2:90]
// Base thickness (mm)
base_h = 6.0;    // [4.5:0.5:8.5]

module er18_subspace_router_patch_panel_bezel() {
    port_pitch = 22.0;

    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Plate & 6 Compliant Omega (Ω) Snap-In RJ45/CAT6A Cable Jaws
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(panel_w, panel_h, 7);

                // Continuous lower cable manifold block carved with 6 Omega snap-in CAT6A cable jaws
                // (7.2 mm cylindrical cable seat with 5.0 mm elastic entry throat -> cables click in and stay locked!)
                translate([0, -7.0, base_h - 0.2])
                    rotate([90, 0, 0])
                        linear_extrude(height = 24.0, center = true, convexity = 10)
                            difference() {
                                translate([0, 5.2])
                                    st_rounded_rect_2d(6 * port_pitch + 14.0, 10.4, 2.5);
                                for (i = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5])
                                    translate([i * port_pitch, 5.4])
                                        er_cable_omega_cutout_2d(bore_d = 7.2, throat_w = 5.0, flare_w = 8.2, throat_h = 3.6);
                                // Stress-relief flex slots between adjacent jaws so each jaw flexes independently!
                                for (i = [-3 : 3])
                                    translate([i * port_pitch, 7.2])
                                        square([2.2, 7.5], center = true);
                            }
            }

            // Color 2: LCARS Gold Upper Header Rail & Port Numbering Pills (Ports 1-5)
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.4)
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            translate([0, panel_h * 0.34])
                                st_pill_2d(panel_w - 20, 9.0);
                            for (i = [-2.5, -1.5, -0.5, 0.5, 1.5])
                                translate([i * port_pitch, panel_h * 0.16])
                                    st_rounded_rect_2d(16.0, 7.5, 2.0);
                        }

            // Color 3: Sciences Blue Subspace Uplink Telemetry Indicators on Jaw Crowns
            st_color(ST_SCI_BLUE)
                translate([0, -7.0, base_h + 9.8])
                    linear_extrude(height = 1.6, convexity = 8)
                        for (i = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5])
                            for (sx = [-1, 1])
                                translate([i * port_pitch + sx * 5.6, 0])
                                    st_pill_2d(3.2, 20.0);

            // Color 4: Command Red Priority Trunk Port Tag (Port 6 / WAN Uplink)
            st_color(ST_CMD_RED)
                translate([2.5 * port_pitch, panel_h * 0.16, base_h - 0.4])
                    linear_extrude(height = 2.6, convexity = 6)
                        st_rounded_rect_2d(16.0, 7.5, 2.0);
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-panel_w * 0.34, panel_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 18.0, l = 44.0, depth = 1.4);

        // 4 Underside 8x3 mm Magnet Pockets for Steel Network Racks
        for (sx = [-panel_w * 0.22, panel_w * 0.22])
            for (sy = [-panel_h * 0.28, panel_h * 0.28])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Blind Rear Rack / Wall Screw Keyholes
        for (sx = [-panel_w * 0.42, panel_w * 0.42])
            translate([sx, -4.0, 0])
                er_keyhole_thru(total_h = base_h);
    }
}

er18_subspace_router_patch_panel_bezel();

// ============================================================================
// Borg Regeneration Alcove Magnetic Screw & SMD Parts Tray
// ============================================================================
// Electronics repair & 3D-printer hardware sorting tray inspired by Seven of
// Nine's Borg Regeneration Alcove. Features 7 hexagonal sub-basins backed by
// 7 underside 8x3 mm neodymium magnet pockets so M2/M3 screws snap in place.
// Real-Life Hook: Keep M2, M2.5, and M3 screws locked in 6 magnetized 'Borg Regeneration Alcove' sorting wells during electronics and 3D-printer builds.
// Problem Solved: One accidental bump spills an unmagnetized screw tray across the floor, mixing up M2.5×6 and M2.5×8 bolts.
// How to Use at Home: Press 8×3 mm neodymium magnets into the underside pockets (beneath a solid >= 0.72 mm floor septum). Drop fasteners into the 6 labeled alcove bays as you disassemble a device, and rotate the central regeneration dial to point at the current assembly step.
// What Fits: M2–M5 screws, nuts, heat-set inserts, springs & up to 4× 8×3 mm underside magnets.
// Best Spot at Home: Electronics Workbench & 3D Printer Assembly Mat
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Borg Alcove Tray Parameters] */
// Overall octagonal alcove diameter in mm
alcove_span = 108.0; // [76:2:152]
// Tray depth / height in mm
alcove_h = 11.8; // [8.4:0.5:22.4]
// Underside magnet pocket diameter (8.28 for 8x3 mm magnets)
magnet_d = 8.28; // [5.0:0.02:12.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module st14_borg_alcove_mag_parts_tray() {





    cell_af = 25.0;
    ring_r = 30.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Matte Obsidian Borg Octagonal Hull Plinth
            st_color(ST_HULL_DARK)
                linear_extrude(height = alcove_h, convexity = 8)
                    st_oct_2d(alcove_span);

            // 2. Borg Cyber-Green Conduit Trace Lattice & Sub-Basin Dividers
            st_color(ST_BORG_GREEN)
                up(alcove_h - 0.2)
                    linear_extrude(height = 2.0, convexity = 10)
                        difference() {
                            union() {
                                st_oct_2d(alcove_span - 4.0);
                            }
                            // 1 Center + 6 Orbital Hexagonal Screw Basins
                            st_hex_2d(cell_af);
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([ring_r, 0])
                                        st_hex_2d(cell_af);
                        }

            // 3. Starfleet Silver Alcove Perimeter Data Nodes
            st_color(ST_STAR_SILVER)
                for (a = [30 : 60 : 330])
                    rotate([0, 0, a])
                        translate([alcove_span * 0.44, 0, alcove_h + 1.6])
                            cylinder(h = 1.4, d = 7.0, $fn = 6);

            // 4. Opal Diffuser White Borg Regeneration WLED Conduit Ring & NTAG215 NFC Tap Targets
            st_color(ER_DIFFUSER_WHITE)
                up(alcove_h + 1.6)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a])
                                translate([alcove_span * 0.44, 0])
                                    st_lcars_pill_2d(5.0, 12.0);
        }

        // 7 Chamfered Screw & SMD Component Bowls (starts at z = 6.2 mm -> solid septum floor above all 7 magnets!)
        up(6.2)
            cylinder(h = alcove_h + 3.0, r1 = 9.0, r2 = 13.5, $fn = 6);
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([ring_r, 0, 6.2])
                    cylinder(h = alcove_h + 3.0, r1 = 9.0, r2 = 13.5, $fn = 6);

        // 7x Underside 8x3 mm Neodymium Magnet Pockets (1 under every hex basin!)
        st_mag_pocket_bottom(magnet_d, 3.2);
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([ring_r, 0, 0])
                    st_mag_pocket_bottom(magnet_d, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([alcove_span / 108.0, alcove_h / 11.8, magnet_d / 8.28]), max([alcove_span / 108.0, alcove_h / 11.8, magnet_d / 8.28])], w = 116.9,
            d = 116.9,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.0, 96.0, 14.0], [0.0, 13.0, 96.0, 14.0], [0.0, -38.0, 62.0, 12.0], [0.0, 38.0, 62.0, 12.0], [0.0, -29.5, 18.0, 47.0], [0.0, 29.5, 18.0, 47.0], [-30.5, -23.0, 19.0, 34.0], [30.5, -23.0, 19.0, 34.0], [-30.5, 23.0, 19.0, 34.0], [30.5, 23.0, 19.0, 34.0], [-44.5, 0.0, 17.0, 18.0], [44.5, 0.0, 17.0, 18.0], [-15.0, 0.0, 18.0, 40.0], [15.0, 0.0, 18.0, 40.0], [0.0, -40.5, 38.0, 17.0], [0.0, 40.5, 38.0, 17.0], [0.0, -41.5, 52.0, 9.0, 10.5], [0.0, 41.5, 52.0, 9.0, 10.5], [-34.5, -24.5, 13.0, 27.0, 10.5], [34.5, -24.5, 13.0, 27.0, 10.5], [-34.5, 24.5, 13.0, 27.0, 10.5], [34.5, 24.5, 13.0, 27.0, 10.5], [-46.5, 0.0, 7.0, 32.0, 10.5], [46.5, 0.0, 7.0, 32.0, 10.5], [0.0, -43.0, 12.0, 22.0, 10.5], [0.0, 43.0, 12.0, 22.0, 10.5], [-15.0, 0.0, 6.0, 30.0, 8.0], [15.0, 0.0, 8.0, 32.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st14_borg_alcove_mag_parts_tray();

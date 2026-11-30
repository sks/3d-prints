// ============================================================================
// ER14: Borg Transwarp Conduit Hexagonal Desk LED Pillar
// ============================================================================
// Purpose: Desktop ambient LED monolith styled after a Borg Transwarp Conduit
//   substation column, with hexagonal emerald plasma windows, biomechanical
//   armor fins, central vertical WLED strip shaft, and rear USB cord exit.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Flank your gaming monitor or router shelf with a hexagonal 'Borg Transwarp Conduit' WLED desktop monolith.
// Problem Solved: Desktop ambient light bars often look like generic black plastic tubes with no character even when turned off.
// How to Use at Home: Insert a vertical WS2812B LED strip into the central hexagonal core behind the 0.80 mm translucent conduit grilles, set the weighted magnetic base beside your monitor, and rotate the top transwarp aperture ring.
// What Fits: 12 mm WS2812B WLED strip & 2× 8×3 mm desktop base magnets.
// Best Spot at Home: Left & Right of Gaming Monitor, PC Case Top & Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Pillar Dimensions] */
// Hexagonal base circumdiameter (mm)
base_d = 84.0;   // [68:2:110]
// Pillar height (mm)
pillar_h = 116.0; // [85:4:165]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er14_borg_transwarp_conduit_desk_pillar() {



    core_d = base_d * 0.60; // Borg Emerald inner translucent diffuser column diameter

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Hexagonal Subspace Base, 6 Corner Buttresses & Perforated Exoskeleton
            st_color(ST_HULL_DARK) {
                cylinder(h = 8.0, d1 = base_d, d2 = base_d - 6.0, $fn = 6);

                // 6 Vertical corner conduit buttresses
                for (a = [0 : 60 : 300])
                    rotate([0, 0, a])
                        translate([base_d * 0.34, 0, 6.0])
                            cylinder(h = pillar_h - 8.0, d = 9.0, $fn = 6);

                // Dark biomechanical exoskeleton sleeve pierced by 24 diamond transwarp plasma windows!
                difference() {
                    up(8.0)
                        cylinder(h = pillar_h - 14.0, d = core_d + 4.4, $fn = 6);
                    // Hollow interior for the Borg Emerald core
                    up(7.0)
                        cylinder(h = pillar_h - 12.0, d = core_d - 0.6, $fn = 6);
                    // 24 Self-Supporting 45-Deg Diamond Transwarp Conduit Windows (4 tiers x 6 faces)
                    for (z_w = [17, 39, 61, 83])
                        if (z_w < pillar_h - 18)
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a + 30])
                                    translate([core_d * 0.44, 0, z_w])
                                        rotate([45, 0, 0])
                                            cube([14.0, 9.5, 9.5], center = true);
                }

                // Top hexagonal crown
                up(pillar_h - 8.0)
                    cylinder(h = 8.0, d1 = base_d * 0.74, d2 = base_d * 0.84, $fn = 6);
            }

            // Color 2: Borg Emerald 1.2mm Translucent Transwarp Energy Core Column
            // (Glows directly through the 24 diamond windows in the dark exoskeleton!)
            st_color(ST_BORG_GREEN)
                up(6.0)
                    cylinder(h = pillar_h - 10.0, d = core_d, $fn = 6);

            // Color 3: Starfleet Grey Stepped Biomechanical Constriction Collar Rings
            st_color(ST_HULL_GREY)
                for (z_c = [24, 46, 68, 90])
                    if (z_c < pillar_h - 16)
                        up(z_c)
                            difference() {
                                union() {
                                    cylinder(h = 3.5, d1 = core_d + 4.0, d2 = base_d * 0.78, $fn = 6);
                                    up(3.5)
                                        cylinder(h = 3.5, d1 = base_d * 0.78, d2 = core_d + 4.0, $fn = 6);
                                }
                                translate([0, 0, -0.5])
                                    cylinder(h = 8.0, d = core_d - 0.6, $fn = 6);
                            }

            // Color 4: Starfleet Silver Top Transceiver Emitter Fin Crown & Corner Nodes
            st_color(ST_STAR_SILVER) {
                up(pillar_h - 2.0)
                    linear_extrude(height = 2.0, convexity = 6)
                        difference() {
                            circle(d = base_d * 0.76, $fn = 6);
                            circle(d = core_d - 2.0, $fn = 6);
                        }
                for (z_c = [27.5, 49.5, 71.5])
                    if (z_c < pillar_h - 16)
                        for (a = [0 : 60 : 300])
                            rotate([0, 0, a])
                                translate([base_d * 0.39, 0, z_c])
                                    cylinder(h = 3.0, d1 = 4.0, d2 = 2.4, center = true, $fn = 6);
            }

            // Color 5: Opal Diffuser White Inner Borg Transwarp Plasma Diffuser Sleeve & Base Regeneration Halo Ring
            st_color(ER_DIFFUSER_WHITE) {
                up(6.0)
                    difference() {
                        cylinder(h = pillar_h - 10.0, d = core_d - 1.6, $fn = 6);
                        down(0.5)
                            cylinder(h = pillar_h - 9.0, d = core_d - 3.0, $fn = 6);
                    }
                up(7.6)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(d = base_d - 10.0, $fn = 6);
                            circle(d = core_d + 4.4, $fn = 6);
                        }
            }
        }

        // Front BME280 / SHT31 Room Air-Quality & INMP441 MEMS Mic Acoustic Breather Port (d = 3.2 mm at z = 5.2 mm)
        translate([0, -base_d * 0.25, 5.2])
            rotate([90, 0, 0])
                linear_extrude(height = base_d * 0.5, center = true, convexity = 4)
                    teardrop2d(d = 3.2, ang = 45, $fn = 20);

        // Full-Height Central Vertical WLED Strip Shaft (open at top; leaves 1.3 mm emerald diffuser wall!)
        up(4.0)
            cylinder(h = pillar_h + 2.0, d = core_d - 3.0, $fn = 6);

        // Rear 45-Degree Self-Supporting USB Power Cord Exit Arch on Z = 0
        translate([0, base_d * 0.25, -0.1])
            rotate([90, 0, 0])
                linear_extrude(height = base_d * 0.6, center = true, convexity = 4)
                    polygon([
                        [-5.5, 0],
                        [-5.5, 4.5],
                        [ 0.0, 10.0],
                        [ 5.5, 4.5],
                        [ 5.5, 0]
                    ]);

        // 3 Underside 8x3 mm Magnet Pockets on Z = 0
        zrot_copies(rots = [30, 150, 270])
                translate([base_d * 0.32, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([base_d / 84.0, pillar_h / 116.0]), max([base_d / 84.0, pillar_h / 116.0])], w = 84.0,
            d = 72.7,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.5, 52.0, 15.0], [-12.0, 0.0, 10.0, 66.0], [12.0, 0.0, 10.0, 66.0], [-21.0, 0.0, 28.0, 14.0], [21.0, 0.0, 28.0, 14.0], [0.0, -10.0, 62.0, 8.0], [-15.5, 22.5, 17.0, 7.0], [15.5, 22.5, 17.0, 7.0], [-13.5, -18.5, 15.0, 25.0], [13.5, -18.5, 15.0, 25.0], [-13.5, 25.5, 13.0, 15.0], [13.5, 25.5, 13.0, 15.0], [-30.5, 0.0, 5.0, 20.0], [30.5, 0.0, 5.0, 20.0], [0.0, -12.5, 56.0, 13.0], [-15.5, -9.5, 17.0, 33.0], [-12.5, -27.5, 13.0, 9.0, 6.0], [12.5, -27.5, 13.0, 9.0, 6.0], [-29.0, -0.5, 6.0, 17.0, 6.0], [29.0, -0.5, 6.0, 17.0, 6.0], [-13.5, 27.5, 11.0, 9.0, 6.0], [13.5, 27.5, 11.0, 9.0, 6.0], [-23.0, -15.0, 6.0, 10.0, 6.0], [23.0, -15.0, 6.0, 10.0, 6.0], [-18.5, 23.0, 7.0, 8.0, 6.0], [18.5, 23.0, 7.0, 8.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er14_borg_transwarp_conduit_desk_pillar();

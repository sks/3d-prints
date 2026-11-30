// ============================================================================
// Starfleet Combadge Magnetic Desktop Cable Dock
// ============================================================================
// Everyday 3-cable USB-C / Lightning desk-edge organizer inspired by the TNG
// Starfleet Combadge. Features compliant delta spring-jaw cable clips that
// click around 3.5-4.5 mm cords and dual 8x3 mm neodymium magnet pockets.
// Real-Life Hook: Pin 3 USB-C or Lightning charging cords to the edge of your desk inside a TNG Starfleet Combadge—and tap the clicky delta dial while thinking.
// Problem Solved: Every time you unplug your phone or headphones, the charging cord slips behind the desk onto the floor.
// How to Use at Home: Press two 8×3 mm neodymium magnets into the base, snap up to 3 charging cables into the compliant open-throat pinch jaws so the plugs stay parked on your desk, and spin the golden communicator ring.
// What Fits: 3× USB-C / Lightning / audio cables (3.2–4.8 mm OD) & 2× 8×3 mm neodymium magnets.
// Best Spot at Home: Desktop Edge, Bedside Nightstand & Steel Desk Frame
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Dimensions & Mechanism] */
// Overall dock width in mm
dock_width = 76.0; // [54:2:106]
// Overall dock depth in mm
dock_depth = 52.0; // [36:2:72]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [2.4:0.2:7.7]
// Underside neodymium magnet diameter (8.28 for 8x3 mm magnet)
magnet_d = 8.28; // [5.0:0.02:12.5]
// Underside neodymium magnet depth
magnet_h = 3.2; // [1.5:0.1:5.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st01_combadge_mag_cable_dock() {



    base_h = max(5.8, magnet_h + 2.6);
    oval_h = 3.0;
    delta_h = 3.2;
    jaw_xs = [-dom_edge_inset(dock_width, 0.0, 22.5), 0.0, dom_edge_inset(dock_width, 0.0, 22.5)];
    mag_x = min(25.0, dom_edge_inset(dock_width, magnet_d, 6.0));

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Matte Hull Slate Base with LCARS bevel
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(dock_width, dock_depth, 10.0);

            // 2. LCARS Gold Combadge Oval Backing Plate
            st_color(ST_LCARS_GOLD)
                translate([0, -2.0, base_h - 0.2])
                    linear_extrude(height = oval_h + 0.2, convexity = 6)
                        scale([1.45, 0.92])
                            circle(d = 38.0, $fn = 64);

            // 3. Starfleet Silver Delta Shield with Compliant Cable Jaws
            st_color(ST_STAR_SILVER)
                translate([0, 2.0, base_h + oval_h - 0.2])
                    linear_extrude(height = delta_h + 0.2, convexity = 8)
                        st_delta_2d(42.0, 48.0, 1.2);
        }

        // 3 Front-to-Back Pass-Through Compliant Click-Jaw Cable Channels (Left, Center, Right)
        for (cx = jaw_xs) {
            translate([cx, 0, base_h - 3.2])
                linear_extrude(height = oval_h + delta_h + 5.2, convexity = 6)
                    union() {
                        // Front narrowed compliant pinch throat (clicks cable in and blocks USB-C head!)
                        translate([0, -dock_depth * 0.28])
                            square([cable_slot_d * 0.78, dock_depth * 0.56], center = true);
                        // Circular cable parking pocket at combadge center
                        translate([0, -1.0])
                            circle(d = cable_slot_d + 0.4, $fn = 28);
                        // Rear pass-through channel exiting the back of the dock (+Y)
                        translate([0, dock_depth * 0.26])
                            square([cable_slot_d + 0.2, dock_depth * 0.56], center = true);
                        // Flexure relief slits flanking the front jaw for compliant spring action
                        for (sx = [-1, 1])
                            translate([sx * (cable_slot_d * 0.80), -min(9.0, dock_depth * 0.18)])
                                st_lcars_pill_2d(1.3, min(15.0, dock_depth * 0.30));
                    }
        }

        // Dual 8x3 mm Neodymium Magnet Pockets on Z=0 (45-deg vaulted roof)
        for (mx = [-mag_x, mag_x])
            translate([mx, -2.0, 0])
                st_mag_pocket_bottom(magnet_d, magnet_h);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_width / 76.0, dock_depth / 52.0, cable_slot_d / 4.4, magnet_d / 8.28, magnet_h / 3.2]), max([dock_width / 76.0, dock_depth / 52.0, cable_slot_d / 4.4, magnet_d / 8.28, magnet_h / 3.2])], w = 76.0,
            d = 52.0,
            h = 1.7,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 38.0, 48.0], [0.0, 13.0, 68.0, 18.0], [0.0, -15.0, 68.0, 14.0], [-33.5, 0.0, 5.0, 38.0], [33.5, 0.0, 5.0, 38.0], [0.0, 14.0, 62.0, 20.0], [0.0, -16.0, 62.0, 16.0], [0.0, 13.0, 42.0, 22.0], [0.0, -15.0, 42.0, 18.0], [-32.0, 11.0, 6.0, 18.0], [32.0, 11.0, 6.0, 18.0], [-32.0, -13.0, 6.0, 14.0], [32.0, -13.0, 6.0, 14.0], [-27.5, 12.0, 15.0, 16.0, 4.8], [27.5, 12.0, 15.0, 16.0, 4.8], [-7.5, 12.5, 7.0, 23.0, 4.8], [7.5, 12.5, 7.0, 23.0, 4.8], [-28.5, -14.0, 13.0, 12.0, 4.8], [28.0, -14.5, 12.0, 13.0, 4.8], [33.5, 0.0, 5.0, 36.0, 4.8], [-33.5, 0.0, 5.0, 36.0, 4.8], [-24.5, -21.5, 11.0, 5.0, 4.8], [-8.0, -21.5, 8.0, 5.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st01_combadge_mag_cable_dock();

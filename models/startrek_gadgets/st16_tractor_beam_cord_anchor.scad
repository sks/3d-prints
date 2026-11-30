// ============================================================================
// Tractor Beam Emitter Weighted Magnetic Cable Anchor
// ============================================================================
// Everyday 4-way desktop power-cord anchor inspired by a Starship Tractor
// Beam Emitter turret. Features 4 radial compliant snap-pinch cable throats
// and 3 underside 8x3 mm neodymium magnet pockets.
// Real-Life Hook: Lock 4 heavy laptop and monitor power cords in place on your desk edge with a weighted 'Tractor Beam Emitter' magnetic cable puck.
// Problem Solved: Heavy braided USB-C laptop charging cables drag lighter plastic cable clips right off the desk.
// How to Use at Home: Press dual 8×3 mm neodymium magnets into the underside pockets (anchoring it firmly to any steel desk frame or mounting plate), press 4 cables into the compliant cross-jaws, and twist the top emitter vector ring.
// What Fits: 4× USB-C / MagSafe / HDMI / power cables (3.5–5.5 mm OD) & 2× 8×3 mm neodymium magnets.
// Best Spot at Home: Back Corner of Desk, Nightstand & Workbench
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tractor Emitter Dimensions] */
// Base turret diameter in mm
emitter_d = 66.0; // [46:2:92]
// Turret height in mm
emitter_h = 16.0; // [10.4:1.0:24.0]
// Cable channel diameter in mm
cord_d = 4.6; // [2.8:0.5:7.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st16_tractor_beam_cord_anchor() {


    r_base = emitter_d * 0.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Slate Turret Plinth
            st_color(ST_HULL_DARK)
                cylinder(h = 5.0, r1 = r_base, r2 = r_base - 2.0, $fn = 64);

            // 2. Sciences Blue Tractor Phase Rings
            st_color(ST_SCI_BLUE)
                up(4.8)
                    cylinder(h = 6.2, r1 = r_base - 3.0, r2 = r_base - 6.0, $fn = 64);

            // 3. Starfleet Silver Emitter Crown & Warp Cyan Core
            st_color(ST_STAR_SILVER)
                up(10.8)
                    cylinder(h = 5.2, r1 = r_base - 7.5, r2 = r_base - 11.5, $fn = 64);

            st_color(ST_WARP_CYAN)
                up(15.8)
                    cylinder(h = 1.6, r = 11.0, $fn = 48);
        }

        // 4-Way Pass-Through Compliant Pinch-Throat Cable Channels at 0, 90, 180, 270 deg
        // Connects across the center above z = 5.8 mm so continuous power cords pass straight through!
        up(5.8)
            cylinder(h = 15.0, d = cord_d + 4.0, $fn = 32);

        for (a = [0, 90, 180, 270]) {
            rotate([0, 0, a])
                up(5.8)
                    linear_extrude(height = 15.0, convexity = 6)
                        union() {
                            // Narrowed outer entry throat (clicks cable in!)
                            translate([r_base * 0.68, 0])
                                square([r_base * 0.72, cord_d * 0.78], center = true);
                            // Circular inner cable parking bay
                            translate([13.5, 0])
                                circle(d = cord_d + 0.5, $fn = 24);
                            // Inner conduit linking parking bay to central pass-through hub
                            translate([7.0, 0])
                                square([14.0, cord_d + 0.3], center = true);
                            // Compliant flexure relief slits on both sides of the throat
                            for (sy = [-1, 1])
                                translate([r_base * 0.66, sy * (cord_d * 0.85)])
                                    st_lcars_pill_2d(12.0, 1.3);
                        }
        }

        // 3x Underside 8x3 mm Magnet Pockets
        zrot_copies(rots = [30, 150, 270])
                translate([16.0, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([emitter_d / 66.0, emitter_h / 16.0, cord_d / 4.6]), max([emitter_d / 66.0, emitter_h / 16.0, cord_d / 4.6])], w = 66.0,
            d = 66.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -4.0, 56.0, 12.0], [0.0, 9.0, 16.0, 38.0], [0.0, 18.5, 38.0, 9.0], [-12.5, -10.5, 13.0, 25.0], [12.5, -10.5, 13.0, 25.0], [0.0, -25.0, 20.0, 6.0], [-22.5, 0.0, 5.0, 32.0], [22.5, 0.0, 5.0, 32.0], [0.0, 20.0, 28.0, 12.0], [-24.5, 0.0, 9.0, 14.0], [24.5, 0.0, 9.0, 14.0], [0.0, 17.0, 44.0, 6.0], [0.0, -24.0, 28.0, 4.0], [-20.5, -7.5, 5.0, 23.0], [20.5, -7.5, 5.0, 23.0], [0.0, 9.5, 14.0, 39.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st16_tractor_beam_cord_anchor();

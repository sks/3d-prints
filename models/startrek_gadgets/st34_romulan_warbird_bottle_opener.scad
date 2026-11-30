// ============================================================================
// Romulan D'deridex Warbird Lever Bottle Opener & Fridge Magnet
// ============================================================================
// Everyday ergonomic bottle opener & refrigerator magnet modeled after the
// Romulan Star Empire D'deridex-class Warbird. Features a high-leverage beak
// fulcrum with a coin/M8-washer reinforcement slot and dual 8x3 mm magnets.
// Real-Life Hook: Pop bottle caps effortlessly with a US Quarter / M8 steel washer hidden inside the beak of a 'Romulan D'deridex Warbird'—then dock it magnetically on your fridge.
// Problem Solved: Plastic 3D-printed bottle openers chew up after three caps without a metal fulcrum insert.
// How to Use at Home: Press a standard US Quarter (24.3 mm) or M8 steel washer into the 45°-vaulted coin slot under the Warbird's raptor head, hook the bottle cap under the metal edge, and use the wide crescent wings for smooth leverage.
// What Fits: US Quarter or M8 steel washer insert & 2× 8×3 mm refrigerator magnets.
// Best Spot at Home: Kitchen Refrigerator Door, Home Bar & Patio Grill
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Warbird Bottle Opener Parameters] */
// Wingtip-to-wingtip span in mm
wingspan = 94.0; // [66:2:132]
// Nose-to-tail length in mm
hull_length = 88.0; // [62:2:124]
// Hull thickness in mm
hull_h = 11.0; // [6.6:0.5:17.6]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st34_romulan_warbird_bottle_opener() {
    cap_d = min(31.5, hull_length * 0.5 - 6.0);
    cap_y = -min(9.2, hull_length * 0.105);
    coin_y = min(14.0, dom_edge_inset(hull_length, 24.6, 12.0));
    coin_z = min(4.0, max(1.6, hull_h * 0.35));
    coin_cone_h = min(4.6, max(1.0, hull_h - coin_z - 2.8));
    mag_x = min(22.0, dom_edge_inset(wingspan, 8.28, 12.0));
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Romulan Emerald Swept Double-Wing Warbird Fuselage
            st_color(ST_BORG_GREEN)
                linear_extrude(height = hull_h, convexity = 8)
                    union() {
                        // Swept forward crescent wings
                        hull() {
                            translate([0, hull_length * 0.5 - 10.0]) circle(d = 22.0, $fn = 36);
                            translate([-wingspan * 0.5 + 7.0, 4.0]) circle(d = 14.0, $fn = 28);
                        }
                        hull() {
                            translate([0, hull_length * 0.5 - 10.0]) circle(d = 22.0, $fn = 36);
                            translate([ wingspan * 0.5 - 7.0, 4.0]) circle(d = 14.0, $fn = 28);
                        }
                        // Swept aft nacelle struts
                        hull() {
                            translate([-wingspan * 0.5 + 7.0, 4.0]) circle(d = 14.0, $fn = 28);
                            translate([-16.0, -hull_length * 0.5 + 8.0]) circle(d = 12.0, $fn = 28);
                        }
                        hull() {
                            translate([ wingspan * 0.5 - 7.0, 4.0]) circle(d = 14.0, $fn = 28);
                            translate([ 16.0, -hull_length * 0.5 + 8.0]) circle(d = 12.0, $fn = 28);
                        }
                        // Central tail bridge & continuous bottle-cap fulcrum spine up to beak
                        translate([0, -hull_length * 0.5 + 10.0])
                            st_rounded_rect_2d(min(40.0, wingspan - 18.0), 16.0, 4.0);
                        hull() {
                            translate([0, coin_y])
                                st_rounded_rect_2d(28.0, 22.0, 4.0);
                            translate([0, hull_length * 0.5 - 10.0])
                                circle(d = 22.0, $fn = 36);
                        }
                    }

            // 2. Bronze Warbird Raptor Beak & Feather Wing Ribs
            st_color(ST_BAJOR_COPPER)
                translate([0, hull_length * 0.5 - 12.0, hull_h - 0.2])
                    linear_extrude(height = 2.2)
                        st_delta_2d(20.0, 26.0, 1.0);

            // 3. Artificial Quantum Singularity Core Ring at Aft Tail
            st_color(ST_WARP_CYAN)
                translate([0, -hull_length * 0.5 + 10.0, hull_h - 0.2])
                    linear_extrude(height = 2.0)
                        difference() {
                            circle(d = 16.0, $fn = 36);
                            circle(d = 8.0, $fn = 28);
                        }
        }

        // Central Bottle-Cap Catch Aperture
        translate([0, cap_y, -0.5])
            cylinder(h = hull_h + 4.0, d = cap_d, $fn = 48);

        // Metal Coin / M8 Washer Reinforcement Slot under forward beak lip (self-retaining & 45-deg vaulted!)
        translate([0, coin_y, coin_z]) {
            cylinder(h = 2.3, d = 24.6, $fn = 40);
            // 45-deg self-supporting conical roof over the coin slot (zero unsupported flat ceiling!)
            up(2.25)
                cylinder(h = coin_cone_h, d1 = 24.6, d2 = 2.0, $fn = 40);
        }

        // 2x Underside 8x3 mm Neodymium Fridge Magnet Pockets
        for (mx = [-mag_x, mag_x])
            translate([mx, 6.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([wingspan / 94.0, hull_length / 88.0, hull_h / 11.0]), max([wingspan / 94.0, hull_length / 88.0, hull_h / 11.0])], w = 94.0,
            d = 88.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_BORG_GREEN,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 22.5, 22.0, 29.0], [0.0, -34.0, 36.0, 12.0], [0.0, 21.5, 44.0, 11.0], [-35.5, 2.0, 7.0, 20.0], [35.5, 2.0, 7.0, 20.0], [0.0, 19.0, 56.0, 6.0], [-28.5, -15.0, 7.0, 8.0], [27.5, -16.5, 5.0, 11.0], [-22.5, -25.0, 5.0, 10.0], [22.5, -25.0, 5.0, 10.0], [-30.5, 11.0, 5.0, 12.0], [30.5, 11.0, 5.0, 12.0], [0.0, 25.0, 10.0, 34.0], [31.5, -10.0, 5.0, 12.0], [0.0, 24.0, 32.0, 16.0], [0.0, -31.5, 44.0, 7.0], [0.0, -33.5, 38.0, 11.0, 8.0], [0.0, 32.0, 24.0, 8.0, 8.0], [-36.5, 2.5, 7.0, 17.0, 8.0], [36.5, 2.5, 7.0, 17.0, 8.0], [-20.0, 19.0, 10.0, 10.0, 8.0], [20.0, 19.0, 10.0, 10.0, 8.0], [-30.0, -12.5, 6.0, 9.0, 8.0], [30.0, -12.5, 6.0, 9.0, 8.0], [-30.5, 11.5, 5.0, 11.0, 8.0], [30.5, 11.5, 5.0, 11.0, 8.0], [-23.5, -23.5, 5.0, 9.0, 6.0], [23.5, -23.5, 5.0, 9.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st34_romulan_warbird_bottle_opener();

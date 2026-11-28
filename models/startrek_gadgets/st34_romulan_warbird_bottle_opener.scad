// ============================================================================
// Romulan D'deridex Warbird Lever Bottle Opener & Fridge Magnet
// ============================================================================
// Everyday ergonomic bottle opener & refrigerator magnet modeled after the
// Romulan Star Empire D'deridex-class Warbird. Features a high-leverage beak
// fulcrum with a coin/M8-washer reinforcement slot and dual 8x3 mm magnets.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Warbird Bottle Opener Parameters] */
// Wingtip-to-wingtip span in mm
wingspan = 94.0; // [66:2:132]
// Nose-to-tail length in mm
hull_length = 88.0; // [62:2:124]
// Hull thickness in mm
hull_h = 11.0; // [6.6:0.5:17.6]

module st34_romulan_warbird_bottle_opener() {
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
                        // Central tail bridge & bottle-cap fulcrum bar
                        translate([0, -hull_length * 0.5 + 10.0])
                            st_rounded_rect_2d(40.0, 16.0, 4.0);
                        translate([0, 12.0])
                            st_rounded_rect_2d(26.0, 22.0, 4.0);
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

        // Central Bottle-Cap Catch Aperture (d = 31.5 mm -> leaves 26.9 mm cap clearance in front of coin lip!)
        translate([0, -9.2, -0.5])
            cylinder(h = hull_h + 4.0, d = 31.5, $fn = 48);

        // Metal Coin / M8 Washer Reinforcement Slot under forward beak lip (y = +14.0 -> self-retaining & 45-deg vaulted!)
        translate([0, 14.0, 4.0]) {
            cylinder(h = 2.3, d = 24.6, $fn = 40);
            // 45-deg self-supporting conical roof over the coin slot (zero unsupported flat ceiling!)
            up(2.25)
                cylinder(h = 4.6, d1 = 24.6, d2 = 2.0, $fn = 40);
        }

        // 2x Underside 8x3 mm Neodymium Fridge Magnet Pockets
        for (mx = [-22.0, 22.0])
            translate([mx, 8.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st34_romulan_warbird_bottle_opener();

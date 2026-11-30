// ============================================================================
// Earth Spacedock Entryway Magnetic Key, Mail & Sunglass Rack
// ============================================================================
// Front-door wall or fridge organizer modeled after Earth Spacedock (Starbase 74).
// Features a top mail/sunglass docking bay, 4 compliant click-detent key hooks
// (BAY 01-04), and 4 underside 8x3 mm neodymium magnet pockets.
// Real-Life Hook: Hang 4 sets of keys, store incoming mail or envelopes, and rest your sunglasses on a front-door 'Earth Spacedock (Starbase 74)' wall organizer.
// Problem Solved: Incoming mail piles up on the kitchen table while house keys and sunglasses get left in random rooms.
// How to Use at Home: Mount the rack inside your front entryway via the two front-counterbored through-keyholes (or stick it to your fridge/steel door with 8×3 mm magnets), drop mail into the upper Spacedock dome slot, and hang keys on the 4 lower hooks.
// What Fits: 4× keyrings/lanyards, envelopes/mail, sunglasses, 2× #8 wall screws & 2× 8×3 mm magnets.
// Best Spot at Home: Front Entryway Wall, Refrigerator Side & Mudroom
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Spacedock Key Rack Parameters] */
// Backplate length in mm
rack_length = 134.0; // [94:2:188]
// Backplate height in mm
rack_height = 66.0; // [46:2:92]
// Number of key docking hooks
hook_count = 4; // [2:1:8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st39_starbase_magnetic_key_rack() {



    base_h = 5.8;
    hook_xs = [-45.0, -15.0, 15.0, 45.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Slate Spacedock Bulkhead Backplate + Mail/Sunglass Pocket Wall
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(rack_length, rack_height, 9.0);

                // Mail & Sunglass Docking Pocket at Upper Half (+Y)
                translate([0, 10.0, base_h - 0.2])
                    linear_extrude(height = 20.0, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(rack_length - 12.0, 26.0, 6.0);
                            translate([0, 3.0])
                                st_rounded_rect_2d(rack_length - 20.0, 22.0, 4.0);
                        }
            }

            // 2. Starfleet Silver Spacedock Mushroom Dome Medallion on Front Pocket Wall
            st_color(ST_STAR_SILVER)
                translate([0, -1.0, base_h + 19.6])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            scale([1.8, 0.75]) circle(d = 32.0, $fn = 48);
                            translate([0, -8.0]) st_rounded_rect_2d(14.0, 16.0, 3.0);
                        }

            // 3. LCARS Gold 4x Compliant Click-Detent Keyring Hooks (BAY 01 - BAY 04)
            st_color(ST_LCARS_GOLD)
                for (hx = hook_xs)
                    translate([hx, -20.0, base_h - 0.2]) {
                        // Hook stem + upward retention lip + compliant spring bump
                        hull() {
                            cylinder(h = 12.0, d = 8.0, $fn = 24);
                            translate([0, -5.0, 0])
                                cylinder(h = 12.0, d = 7.0, $fn = 24);
                        }
                        translate([0, 2.0, 11.8])
                            sphere(d = 8.4, $fn = 24);
                    }
        }

        // 2 Countersunk Wall-Screw Keyholes (for drywall mounting in addition to magnets)
        for (sx = [-54.0, 54.0])
            translate([sx, -16.0, 0]) {
                // Through keyhole slot (8.2 mm screw-head entry + 4.5 mm upper locking shank slot)
                translate([0, 0, -0.5])
                    linear_extrude(height = base_h + 2.0)
                        union() {
                            circle(d = 8.2, $fn = 24);
                            translate([0, 3.5])
                                st_lcars_pill_2d(4.5, 7.0);
                        }
                // Front screw-head counterbore pocket above z = 1.8 mm (leaves a solid 1.8 mm Z=0 retaining lip with zero overhang!)
                translate([0, 3.5, 1.8])
                    linear_extrude(height = base_h + 1.0)
                        st_lcars_pill_2d(8.6, 7.2);
            }

        // 4x Underside 8x3 mm Neodymium Magnet Pockets (sticks directly to metal front doors or fridges!)
        for (mx = hook_xs)
            translate([mx, 8.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([rack_length / 134.0, rack_height / 66.0, hook_count / 4]), max([rack_length / 134.0, rack_height / 66.0, hook_count / 4])], w = 134.0,
            d = 66.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -14.5, 92.0, 33.0], [0.0, 22.5, 120.0, 17.0], [-58.0, 10.5, 14.0, 31.0], [58.0, 10.5, 14.0, 31.0], [0.0, -26.0, 124.0, 8.0], [-30.0, 0.0, 18.0, 62.0], [0.0, 0.0, 18.0, 62.0], [30.0, 0.0, 18.0, 62.0], [0.0, -2.0, 100.0, 8.0], [-62.5, -21.5, 5.0, 9.0], [62.5, -21.5, 5.0, 9.0], [0.0, -26.5, 120.0, 9.0], [0.0, -24.0, 96.0, 14.0], [-61.5, 10.5, 5.0, 35.0], [61.5, 10.5, 5.0, 35.0], [-63.0, 8.5, 4.0, 35.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st39_starbase_magnetic_key_rack();

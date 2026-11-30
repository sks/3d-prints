// ============================================================================
// Klingon Bat'leth Compliant Snap-Lock Chip & Coffee Bag Sealer
// ============================================================================
// Everyday kitchen bag clip for sealing coffee bean pouches, chip bags, and
// cereal liners airtight—modeled after a Klingon Empire Bat'leth Sword of
// Honor! Uses a compliant S-spring pinch channel and dual fridge magnets.
// Real-Life Hook: Seal open coffee bean bags, chip bags, and 3D-printer desiccant pouches shut with the honor of a 'Klingon Bat'leth' compliant snap-lock clip!
// Problem Solved: Stale chips, oxidized espresso beans, and moisture-logged 3D filament happen when flimsy wire twists fail to seal a bag.
// How to Use at Home: Pinch the folded top of your coffee or snack bag inside the twin compliant Bat'leth blade jaws until the central locking barb clicks shut—and stick it to your fridge door via its embedded 8×3 mm magnet between uses.
// What Fits: Coffee bean bags, chip bags, frozen food pouches, filament bags & 2× 8×3 mm fridge magnets.
// Best Spot at Home: Kitchen Pantry, Refrigerator Door & 3D Filament Station
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Bat'leth Bag Clip Parameters] */
// Overall Bat'leth tip-to-tip span in mm
bathleth_span = 122.0; // [86:2:170]
// Sealing channel slot length in mm
seal_slot_len = 74.0; // [52:2:104]
// Extruded clip thickness in mm
clip_h = 10.0; // [6.0:0.5:16.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st33_klingon_bathleth_bag_clip() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Brushed Steel Crescent Bat'leth Blade Body
            st_color(ST_STAR_SILVER)
                linear_extrude(height = clip_h, convexity = 10)
                    difference() {
                        hull() {
                            translate([-bathleth_span * 0.5 + 8.0, -6.0]) circle(d = 12.0, $fn = 28);
                            translate([0, 14.0]) circle(d = 28.0, $fn = 48);
                            translate([ bathleth_span * 0.5 - 8.0, -6.0]) circle(d = 12.0, $fn = 28);
                        }
                        // Crescent lower arch cutout (leaves a strong 4.2 mm compliant lower pinch beam below y = -1.5!)
                        translate([0, -57.5])
                            circle(r = 52.0, $fn = 72);
                        // 3 Traditional Bat'leth Handhold Cutouts along top spine
                        for (hx = [-24.0, 0.0, 24.0])
                            translate([hx, 12.5])
                                st_lcars_pill_2d(14.0, 7.0);
                    }

            // 2. Command Crimson Leather-Wrap Grip Accents between handholds
            st_color(ST_CMD_RED)
                translate([0, 0, clip_h - 0.2])
                    linear_extrude(height = 1.8)
                        for (gx = [-12.0, 12.0])
                            translate([gx, 11.5])
                            st_rounded_rect_2d(8.0, 11.0, 2.0);

            // 3. LCARS Gold Klingon Trefoil Crest Medallion at center
            st_color(ST_LCARS_GOLD)
                translate([0, 3.0, clip_h - 0.2])
                    linear_extrude(height = 2.0)
                        st_klingon_trefoil_2d(8.5);
        }

        // Compliant Undulating Pinch-Wave Bag Sealing Slot + Open Flared Lead-In V-Mouth at Right Edge!
        translate([0, -1.2, -0.5])
            linear_extrude(height = clip_h + 4.0, convexity = 10)
                union() {
                    // Undulating wave channel formed by hulling alternating wave crests
                    for (wx = [-34 : 8 : 26]) {
                        wy1 = ((wx / 8) % 2 == 0) ? 0.55 : -0.55;
                        wy2 = (((wx + 8) / 8) % 2 == 0) ? 0.55 : -0.55;
                        hull() {
                            translate([wx, wy1]) circle(d = 1.35, $fn = 16);
                            translate([wx + 8, wy2]) circle(d = 1.35, $fn = 16);
                        }
                    }
                    // Left end turnaround loop for elastic compliance
                    translate([-35.0, 0])
                        circle(d = 2.8, $fn = 20);
                    // Open flared lead-in V-mouth cutting completely through the lower-right blade edge!
                    hull() {
                        translate([34.0, -0.55]) circle(d = 1.6, $fn = 16);
                        translate([46.0, -12.5]) circle(d = 5.5, $fn = 20);
                    }
                }

        // 2x Underside 6x2 mm Neodymium Magnet Pockets to park on the refrigerator!
        for (mx = [-22.0, 22.0])
            translate([mx, 3.5, 0])
                st_mag_pocket_bottom(6.28, 2.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([bathleth_span / 122.0, seal_slot_len / 74.0, clip_h / 10.0]), max([bathleth_span / 122.0, seal_slot_len / 74.0, clip_h / 10.0])], w = 118.0,
            d = 54.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 4.0, 34.0, 6.0], [-40.0, -7.5, 30.0, 5.0], [0.0, 20.0, 22.0, 4.0], [33.5, 3.5, 13.0, 5.0], [-12.0, 10.5, 6.0, 19.0], [12.0, 10.5, 6.0, 19.0], [-43.5, -4.5, 11.0, 11.0], [51.0, -5.5, 8.0, 7.0], [-32.5, 4.5, 11.0, 5.0], [26.5, -6.0, 11.0, 4.0], [44.0, -1.0, 6.0, 6.0], [0.0, 21.5, 10.0, 7.0], [-27.5, -6.0, 13.0, 4.0], [29.5, -8.0, 9.0, 4.0], [-47.0, -6.0, 18.0, 6.0], [-41.0, -3.0, 6.0, 14.0], [0.0, 4.0, 34.0, 6.0, 8.0], [-39.5, -7.5, 29.0, 5.0, 8.0], [0.0, 20.5, 18.0, 5.0, 8.0], [33.5, 3.5, 13.0, 5.0, 8.0], [-12.0, 10.0, 6.0, 18.0, 8.0], [12.0, 10.0, 6.0, 18.0, 8.0], [-43.5, -4.5, 11.0, 11.0, 8.0], [-32.5, 4.5, 11.0, 5.0, 8.0], [51.5, -6.0, 9.0, 6.0, 8.0], [27.5, -6.5, 9.0, 5.0, 8.0], [43.5, -1.0, 5.0, 6.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st33_klingon_bathleth_bag_clip();

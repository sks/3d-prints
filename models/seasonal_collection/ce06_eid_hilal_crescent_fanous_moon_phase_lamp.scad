// ============================================================================
// CE06: Eid Hilal Crescent & 8-Pointed Rub el Hizb Fanous WLED Moon Phase Lamp
// ============================================================================
// Purpose: Eid al-Fitr & Eid al-Adha architectural desktop Fanous luminary and
//   hospitality date/sweet dish. Features an 8-pointed Islamic geometric star
//   (Rub el Hizb) & Hilal crescent moon arch tower with a 0.80 mm translucent
//   Opal Diffuser White mashrabiya WLED diffuser window, a front geometric date
//   dish (z >= 5.8 mm septum above dual 8x3 mm magnets), and a 12-stop
//   internal-ratchet Hijri Lunar Phase Sighting Dial driven by 3 tangential
//   J-loop compliant click pawls.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   LCARS Gold (#f59e0b), Sciences Blue (#0284c7), Warp Cyan (#22d3ee),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Welcome Eid guests with a glowing Islamic geometric Fanous lantern, a built-in date & sweet hospitality dish, and a clicky Hijri lunar-phase sighting dial.
// Problem Solved: Iftar and Eid tables need a warm centerpiece that combines ambient lantern light with a clean serving dish for dates and sweets.
// How to Use at Home: Fill the front 8-pointed Rub el Hizb bowl with Medjool dates, baklava, or wrapped sweets, and illuminate the 4-arch mashrabiya tower with a warm LED or WLED strip. Click the 12-stop Hijri lunar dial each evening to track the waxing crescent moon from Ramadan through Eid al-Fitr. (Cut-Open Essence Inside: The Joy of Zakat — two sculpted giving and receiving hands sharing a golden Zakat charity chest, Sadaqah coins, and radiant heart of generosity inside the cut-open Fanous lantern Mihrab arch.)
// What Fits: Dates, wrapped Eid sweets/chocolates, WLED/tealight LED & 2× 8×3 mm base magnets.
// Best Spot at Home: Iftar & Eid Dining Table, Entryway Hospitality Console & Prayer Corner
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Eid Hilal Crescent & Fanous Dimensions] */
// Overall hospitality plinth width (mm)
plinth_w = 124.0;  // [104:2:164]
// Overall plinth depth (mm)
plinth_d = 76.0;   // [62:2:104]
// Hilal crescent arch height (mm)
arch_h = 58.0;     // [46:2:82]
// Number of Hijri lunar phase click stops
lunar_stops = 12;  // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module ce06_rub_el_hizb_2d(s = 22.0) {
    union() {
        square([s, s], center = true);
        rotate([0, 0, 45])
            square([s, s], center = true);
    }
}

module ce06_eid_hilal_crescent_fanous_moon_phase_lamp() {

    base_h = 5.8;
    dial_r = 20.0;
    dial_cx = plinth_w * 0.5 + dial_r + 8.0;
            // PART A: Rub el Hizb Plinth, Sculpted Hilal Crescent Arch, Date Bowl & Lunar Phase Bezel

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Architectural Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            st_rounded_rect_2d(plinth_w, plinth_d, 10.0);

                    // Borg Emerald Doubly-Curved 8-Lobed Moorish Dome Fanous Tower at (-22, 14) & Date Bowl Rim at (-22, -15)
                    st_color(ST_BORG_GREEN) {
                        translate([-22.0, 14.0, base_h - 0.2])
                            dom_organic_ribbed_vessel_3d(
                                r = 21.0,
                                h = arch_h - base_h + 0.2,
                                lobes = 8,
                                lobe_n1 = 2.1,
                                lobe_n2 = 2.1,
                                lobe_n3 = 2.1,
                                belly_bulge = 2.4,
                                bands = 6
                            );
                        // Front Rub el Hizb Date / Sweet Hospitality Dish Rim
                        translate([-22.0, -15.0, base_h - 0.2])
                            linear_extrude(height = 5.2, convexity = 6)
                                ce06_rub_el_hizb_2d(26.0);
                    }

                    // Sciences Blue Hijri Lunar Phase Internal-Ratchet Bezel at (+32, -4)
                    st_color(ST_SCI_BLUE)
                        translate([32.0, -4.0, base_h - 0.2])
                            linear_extrude(height = 3.6, convexity = 8)
                                st_internal_ratchet_2d(18.0, 13.8, lunar_stops, 1.0);

                    // Opal Diffuser White 0.80 mm Translucent Fanous Star WLED Diffuser Crown
                    st_color(ER_DIFFUSER_WHITE)
                        translate([-22.0, 14.0, arch_h - 0.2])
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                difference() {
                                    ce06_rub_el_hizb_2d(21.0);
                                    circle(r = 7.2, $fn = 32);
                                }

                    // LCARS Gold Hilal Crescent Finial Crest, 12 Lunar Pips & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        translate([-22.0, 14.0, arch_h + 0.4])
                            linear_extrude(height = 2.0, convexity = 6)
                                difference() {
                                    circle(r = 9.0, $fn = 36);
                                    translate([3.2, 2.0])
                                        circle(r = 7.4, $fn = 36);
                                }
                        for (ti = [0 : lunar_stops - 1])
                            translate([32.0, -4.0, base_h + 3.2])
                                rotate([0, 0, ti * 360 / lunar_stops])
                                    translate([15.9, 0, 0])
                                        cylinder(h = 1.2, d = (ti % 3 == 0) ? 2.8 : 1.7, $fn = 12);
                        translate([32.0, -4.0, 0])
                            st_rotary_axle_post(base_h, 4.4, 6.0, 5.8, 0.0);
                    }
                }

                // Front Hospitality Date / Sweet Dish Recess at (-22, -15) starting at z = 6.0 mm (Rule 8.1: 1.85 mm walls)
                translate([-22.0, -15.0, 6.0])
                    cylinder(h = 8.0, r1 = 11.2, r2 = 12.6, $fn = 36);

                // Internal Self-Supporting >= 51-Deg Conical Lantern Chamber inside Moorish Fanous Tower (Rule 8.1 & 8.4)
                translate([-22.0, 14.0, base_h]) {
                    cylinder(h = 25.0, r1 = 16.5, r2 = 13.5, $fn = 40);
                    up(24.8)
                        cylinder(h = 18.0, r1 = 13.5, r2 = 0.0, $fn = 40);
                }

                // 4x Self-Supporting 45-Deg Mashrabiya Arch Windows into Fanous Tower (externally vented!)
                for (ai = [0, 90, 180, 270])
                    translate([-22.0, 14.0, base_h + 4.0])
                        rotate([0, 0, ai])
                            rotate([90, 0, 0])
                                linear_extrude(height = 48.0, center = true, convexity = 4)
                                    polygon([
                                        [-6.2, 0.0],
                                        [-6.2, 24.0],
                                        [ 0.0, 31.0],
                                        [ 6.2, 24.0],
                                        [ 6.2, 0.0]
                                    ]);

                // Cut-Open Front (-Y) 45-Deg Islamic Mihrab Cutaway Window into Hollow Fanous Lantern Tower
                translate([-22.0, 1.0, base_h + 0.2])
                    se_cutaway_arch_window_3d(w = 18.5, d_cut = 24.0, h_rect = 18.0);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-22.0, 32.0])
                    translate([mx, -15.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Eid Essence Diorama inside Cut-Open Fanous Tower ("The Joy of Zakat: Giving Hands & Golden Charity Chest")
            translate([-22.0, 11.5, base_h - 0.2])
                se_diorama_ce06_eid();

            // PART B: Click-Detent Hijri Lunar Phase Sighting Rotor on Z = 0
            translate([dial_cx, 0, 0]) {
                difference() {
                    union() {
                        // Warp Cyan Pawl Carrier Hub & 3 Tangential J-Loop Click Pawls
                        st_color(ST_WARP_CYAN)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 9.4, $fn = 40);
                                    zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(12.2, 1.5, 1.05, 1.0);
                                }

                        // Borg Emerald Octagram Star Knob
                        st_color(ST_BORG_GREEN)
                            up(3.0)
                                linear_extrude(height = 2.4, convexity = 6)
                                    ce06_rub_el_hizb_2d(11.5);

                        // LCARS Gold Hilal Crescent Pointer Crest
                        st_color(ST_LCARS_GOLD)
                            translate([0, 2.2, 5.2])
                                linear_extrude(height = 1.4)
                                    st_lcars_pill_2d(3.0, 9.2);
                    }
                    // 45-deg snap counterbore + axle bore
                    translate([0, 0, -0.5])
                        cylinder(h = 8.0, r = 4.65, $fn = 36);
                    translate([0, 0, 4.4])
                        cylinder(h = 1.6, r1 = 4.65, r2 = 5.3, $fn = 36);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [plinth_w * 0.5 - 1.2, 0],
                    [dial_cx - 9.4 + 1.0, 0],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([plinth_w / 124.0, plinth_d / 76.0, arch_h / 58.0, lunar_stops / 12]), max([plinth_w / 124.0, plinth_d / 76.0, arch_h / 58.0, lunar_stops / 12])], w = 165.2,
            d = 76.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 13.0, 112.0, 44.0], [0.0, -28.5, 108.0, 15.0], [-44.0, 0.0, 32.0, 60.0], [5.0, 0.0, 42.0, 72.0], [49.0, 0.0, 22.0, 60.0], [0.0, 13.5, 108.0, 45.0], [0.0, -27.5, 114.0, 13.0], [0.0, 12.0, 116.0, 42.0], [0.0, -26.5, 118.0, 11.0], [0.0, 11.5, 118.0, 41.0], [5.0, 13.0, 48.0, 46.0], [5.0, -27.0, 44.0, 18.0], [5.0, 12.0, 44.0, 48.0], [0.0, -28.0, 112.0, 14.0], [-41.0, 12.0, 32.0, 44.0], [46.0, 12.0, 22.0, 44.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce06_eid_hilal_crescent_fanous_moon_phase_lamp();

// ============================================================================
// GT06: Ammu-Nation Heist Mask Controller Stand, Key Hooks & Visor Slider
// ============================================================================
// GTA 6 Equipment #6 (Chapter 3: Credit Check & Ammu-Nation — robbery disguise
// masks selected at Andrea's planning table). Low-poly geometric heist mask
// desk stand & wall plaque: angled upper brow cradles a controller or phone,
// 3 lower jaw teeth form keyfob/lanyard hooks, rear houses a 12.4 mm WLED
// eye-glow channel + straight-bridged keyholes, and a captive 45-deg dovetail
// tactical eye-visor slider clicks across 3 heist-status detents.
// Real-Life Hook: Cradle your gamepad or hang your car keys on an Ammu-Nation Heist Mask plaque—with a captive sliding armored visor that clicks between STEALTH and ASSAULT.
// Problem Solved: Game controllers slide off the couch arm onto the floor, and entryway key hooks look plain.
// How to Use at Home: Hang the plaque on a wall screw or set it on your desk, rest your controller or keyrings on the reinforced chin and cheek bolsters, and slide the captive 45° dovetail ballistic visor up and down.
// What Fits: Gamepad / car keyrings, rear #8 wall keyhole screw & 2× 8×3 mm magnets.
// Best Spot at Home: Game Room Wall, Entryway Key Drop & Desk Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Heist Mask Plaque Parameters] */
// Mask plaque width in mm
mask_width = 114.0; // [88:2:152]
// Mask plaque height/length in mm
mask_length = 96.0; // [76:2:130]
// Base plaque thickness in mm
base_h = 7.8; // [6.5:0.5:12.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt06_heist_mask_controller_key_plaque() {



    visor_y = 14.0;
    rail_h = 3.0;
    shutter_y = mask_length * 0.5 + 22.0;
    zone_xs = [-24.0, 0.0, 24.0];
    zone_colors = [ST_BORG_GREEN, ST_LCARS_AMBER, ST_CMD_RED];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Geometric Heist Mask Plaque, 3 Jaw Key Hooks, Controller Brow Cradle & Captive Visor Track
        difference() {
            union() {
                // 1. Matte Charcoal Low-Poly Geometric Heist Mask Shield & 3 Lower Jaw Keyfob Hooks
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            hull() {
                                translate([0, 16.0])
                                    st_rounded_rect_2d(mask_width, 52.0, 14.0);
                                translate([0, -mask_length * 0.5 + 14.0])
                                    st_rounded_rect_2d(72.0, 26.0, 10.0);
                            }
                        }

                    // 3 Lower Jaw Teeth Keyfob / Lanyard / Cable Hooks at -Y (with upturned retaining pommels!)
                    for (hx = [-24.0, 0.0, 24.0])
                        translate([hx, -mask_length * 0.5 + 10.0, base_h - 0.2]) {
                            linear_extrude(height = 14.0, convexity = 6)
                                st_rounded_rect_2d(12.0, 10.0, 3.5);
                            translate([0, -2.0, 13.8])
                                linear_extrude(height = 4.5, convexity = 6)
                                    st_rounded_rect_2d(14.0, 12.0, 4.0);
                        }

                    // Sculpted Geometric Nose Bridge & Cheekbone Facet Ridges (doubles as controller/phone cradle stop, clear of y = +0.2 rail!)
                    translate([0, -9.5, base_h - 0.2])
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(24.0, 17.0, 4.0);
                            up(16.0)
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(10.0, 12.0, 3.0);
                        }
                }

                // 2. 3-Zone Tactical Visor Status Eye Pads (Stealth Green / Scout Amber / Heist Crimson, flush-inlaid!)
                for (i = [0 : 2])
                    st_color(zone_colors[i])
                        translate([zone_xs[i], visor_y, base_h - 0.55])
                            linear_extrude(height = 0.6)
                                st_rounded_rect_2d(20.0, 14.0, 3.0);

                // 3. Leonida Gold Captive 45-Deg Dovetail Visor Guide Rails & Ammu-Nation Brow Crest
                st_color(ST_LCARS_GOLD) {
                    for (sy = [-1, 1])
                        translate([0, visor_y + sy * 11.2, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(84.0, 5.2);
                                translate([0, -sy * 0.425, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(84.0, 6.05);
                            }

                    translate([0, 35.0, base_h - 0.2])
                        linear_extrude(height = 2.0)
                            st_delta_2d(18.0, 14.0, 0.8);
                }
            }

            // 3 Tactile Detent Notches in Upper & Lower Visor Dovetail Rails
            for (zx = zone_xs)
                for (sy = [-1, 1])
                    translate([zx, visor_y + sy * 8.4, base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.3, $fn = 16);

            // 2 Straight-Bridged Rear Wall-Screw Keyholes (at x = ±36.0, y = 24.0 -> disjoint from WLED & magnets!)
            for (kx = [-36.0, 36.0])
                translate([kx, 24.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // Central Rear 12.4 mm WLED Strip Channel at y = -18.0 (strictly disjoint from keyholes at y = +24.0!)
            translate([0, -18.0, 0])
                er_led_strip_channel(len = 48.0, strip_w = 12.4, depth = 2.8);

            // 2x Underside 8x3 mm Magnet Pockets (at x = ±24.0, y = -6.0 -> solid 7.8 mm roof!)
            for (mx = [-24.0, 24.0])
                translate([mx, -6.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Sliding Tactical Eye-Visor Dovetail Shutter with Dual Eye Slits & Compliant Relief Slots
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(32.0, 16.4, 3.5);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(32.0, 14.2, 3.5);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * 7.6, 0])
                                cylinder(h = 2.6, r = 1.2, $fn = 16);
                    }
                    // Flexure relief slots behind detent bumps
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * 5.2])
                                st_lcars_pill_2d(15.0, 1.3);
                }

            // Raised Neon Cyan Tactical Visor Brow Bar on Shutter
            st_color(ST_WARP_CYAN)
                up(2.6)
                    linear_extrude(height = 1.8)
                        st_rounded_rect_2d(24.0, 6.0, 2.0);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, 41.0], [0, shutter_y - 7.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([mask_width / 114.0, mask_length / 96.0, base_h / 7.8]), max([mask_width / 114.0, mask_length / 96.0, base_h / 7.8])], w = 114.0,
            d = 125.8,
            h = 4.6,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 20.0, 56.0, 40.0], [0.0, -35.0, 60.0, 18.0], [0.0, 9.0, 108.0, 18.0], [0.0, 15.0, 36.0, 50.0], [-36.0, -3.0, 12.0, 42.0], [36.0, -3.0, 12.0, 42.0], [-47.5, 15.0, 7.0, 44.0], [47.5, 15.0, 7.0, 44.0], [0.0, -31.0, 72.0, 10.0], [-32.5, -21.0, 13.0, 18.0], [32.5, -21.0, 13.0, 18.0], [-49.5, 16.0, 11.0, 30.0], [49.5, 16.0, 11.0, 30.0], [0.0, -35.5, 56.0, 19.0], [-44.0, 2.5, 6.0, 35.0], [44.0, 2.5, 6.0, 35.0], [0.0, -5.5, 6.0, 9.0, 24.0], [-24.0, -38.5, 6.0, 5.0, 24.0], [0.0, -38.5, 6.0, 5.0, 24.0], [24.0, -38.5, 6.0, 5.0, 24.0], [-6.5, -4.0, 5.0, 12.0, 10.5], [6.5, -4.0, 5.0, 12.0, 10.5], [0.0, 21.5, 56.0, 37.0, 6.0], [0.0, 10.5, 110.0, 15.0, 6.0], [0.0, -30.5, 72.0, 9.0, 6.0], [-36.0, -3.0, 12.0, 42.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt06_heist_mask_controller_key_plaque();

// ============================================================================
// Twin Warp Nacelle Ventilated Toothbrush & Razor Stand
// ============================================================================
// Bathroom countertop organizer for 2 electric/manual toothbrushes and a
// razor modeled after twin upright Starship Warp Nacelles. Features chimney
// convection drying louvers and a central Starfleet delta drip tray.
// Real-Life Hook: Stand two manual or electric toothbrushes and a razor upright in ventilated, self-draining 'Twin Warp Nacelle' silos on your bathroom counter.
// Problem Solved: Enclosed toothbrush cups collect stagnant water at the bottom that grows pink biofilm around brush handles.
// How to Use at Home: Drop your toothbrushes and razor into the twin open-bottom ventilated Nacelle towers—air circulates 360° through the side Bussard grilles while water drains into the removable/rinseable base tray.
// What Fits: 2× toothbrushes (manual or electric heads), 1× razor or toothpaste tube & 2× 8×3 mm magnets.
// Best Spot at Home: Bathroom Vanity Countertop
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Nacelle Stand Dimensions] */
// Base width in mm
stand_w = 96.0; // [68:2:134]
// Base depth in mm
stand_d = 54.0; // [38:2:76]
// Nacelle tower height in mm
nacelle_h = 56.0; // [40:2:78]
// Toothbrush / electric handle bore diameter in mm
brush_bore_d = 18.0; // [11.7:1.0:27.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st36_warp_nacelle_toothbrush_dock() {



    base_h = 5.8;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Slate Engineering Drip Tray Base & Swept Nacelle Pylons
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(stand_w, stand_d, 10.0);

                // Central Razor / Toothpaste Tube Rest Cradle
                up(base_h - 0.2)
                    linear_extrude(height = 18.0, convexity = 6)
                        st_rounded_rect_2d(24.0, 28.0, 5.0);
            }

            // 2. Starfleet Grey Twin Upright Warp Nacelle Towers
            st_color(ST_HULL_GREY)
                for (nx = [-28.0, 28.0])
                    translate([nx, 0, base_h - 0.2])
                        cylinder(h = nacelle_h, d = brush_bore_d + 8.0, $fn = 48);

            // 3. Command Red Bussard Collector Top Crowns
            st_color(ST_CMD_RED)
                for (nx = [-28.0, 28.0])
                    translate([nx, 0, base_h + nacelle_h - 0.4])
                        cylinder(h = 4.5, d1 = brush_bore_d + 8.0, d2 = brush_bore_d + 5.0, $fn = 48);

            // 4. Warp Plasma Cyan Vertical Field Grille Fins on Both Nacelles
            st_color(ST_WARP_CYAN)
                for (nx = [-28.0, 28.0])
                    for (a = [0, 90, 180, 270])
                        translate([nx, 0, base_h + 6.0])
                            rotate([0, 0, a])
                                translate([(brush_bore_d + 8.0) * 0.5, 0, 0])
                                    linear_extrude(height = nacelle_h - 10.0)
                                        st_lcars_pill_2d(3.2, 4.0);
        }

        // Twin Toothbrush Silos
        for (nx = [-28.0, 28.0])
            translate([nx, 0, 3.6])
                cylinder(h = nacelle_h + 10.0, d = brush_bore_d, $fn = 48);

        // Central Razor / Paste Silo
        up(3.6)
            linear_extrude(height = 24.0)
                st_rounded_rect_2d(16.0, 20.0, 3.0);

        // Self-Supporting 45-Deg Chimney Airflow & Drainage Vents at base of Nacelles
        for (nx = [-28.0, 28.0])
            translate([nx, 0, 6.5])
                rotate([90, 45, 0])
                    cylinder(h = 34.0, d = 8.0, center = true, $fn = 4);

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-28.0, 28.0])
            translate([mx, 18.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([stand_w / 96.0, stand_d / 54.0, nacelle_h / 56.0, brush_bore_d / 18.0]), max([stand_w / 96.0, stand_d / 54.0, nacelle_h / 56.0, brush_bore_d / 18.0])], w = 96.0,
            d = 54.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -5.5, 88.0, 35.0], [0.0, 0.0, 44.0, 50.0], [-40.0, 0.0, 12.0, 40.0], [40.0, 0.0, 12.0, 40.0], [0.0, -6.5, 82.0, 37.0], [-37.0, 23.0, 8.0, 4.0], [37.0, 23.0, 8.0, 4.0], [0.0, 23.0, 46.0, 4.0], [0.0, -5.5, 48.0, 39.0], [-39.0, 0.0, 10.0, 46.0], [39.0, 0.0, 10.0, 46.0], [-38.5, -3.5, 13.0, 35.0], [38.5, -3.5, 13.0, 35.0], [0.0, -18.5, 44.0, 13.0, 4.8], [0.0, 18.5, 44.0, 13.0, 4.8], [-42.5, 0.0, 7.0, 38.0, 4.8], [42.5, 0.0, 7.0, 38.0, 4.8], [0.0, -22.0, 80.0, 6.0, 4.8], [-13.5, 0.0, 7.0, 50.0, 4.8], [13.5, 0.0, 7.0, 50.0, 4.8], [-38.0, 16.5, 8.0, 15.0, 4.8], [38.0, 16.5, 8.0, 15.0, 4.8], [-39.0, -15.5, 10.0, 13.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st36_warp_nacelle_toothbrush_dock();

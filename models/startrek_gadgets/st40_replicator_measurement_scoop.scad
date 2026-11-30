// ============================================================================
// Galley Sliding-Volume Coffee & Protein Powder Click-Scoop
// ============================================================================
// Adjustable kitchen measuring scoop inspired by a Starfleet Galley Ration
// Module. Slide the clicky compliant internal divider dam across 3 stops to
// measure 1 tsp (5 mL), 1 tbsp (15 mL), or 2 tbsp (30 mL) with one tool!
// Real-Life Hook: Slide the captive internal baffle to click-select 1 Tablespoon (15 mL), 2 Tbsp (30 mL), or 1/4 Cup (60 mL) for coffee grounds, protein powder, or pet food.
// Problem Solved: Kitchen drawers overflow with 6 different plastic measuring spoons when you only need one adjustable scoop for your coffee canister.
// How to Use at Home: Slide the captive 45° dovetail volume-divider dam into the calibrated click detent for your desired dose (15 mL, 30 mL, or 60 mL), scoop level across the top rim, and hang it on your coffee machine via the handle magnet.
// What Fits: Coffee beans/grounds, protein powder, laundry detergent, pet kibble & 8×3 mm handle magnet.
// Best Spot at Home: Coffee Canister, Pantry Jar & Gym Supplement Shelf
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Adjustable Scoop Parameters] */
// Overall scoop length including handle in mm
scoop_length = 126.0; // [88:2:176]
// Scoop bowl outer width in mm
bowl_width = 42.0; // [27.3:1.0:63.0]
// Scoop bowl height in mm
bowl_height = 24.0; // [15.6:1.0:36.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st40_replicator_measurement_scoop() {


    dam_y = bowl_width * 0.5 + 24.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Starfleet Galley Scoop Bowl & LCARS Handle with 3 Click-Detent Stops
        difference() {
            union() {
                // White/Silver Scoop Bowl
                st_color(ST_STAR_SILVER)
                    translate([-20.0, 0, 0])
                        linear_extrude(height = bowl_height, convexity = 8)
                            st_rounded_rect_2d(68.0, bowl_width, 10.0);

                // Hull Charcoal Ergonomic LCARS Handle
                st_color(ST_HULL_DARK)
                    translate([34.0, 0, 0])
                        linear_extrude(height = 10.0, convexity = 6)
                            st_rounded_rect_2d(52.0, 22.0, 6.0);

                // LCARS Amber Volume Scale Bars on Handle (5 mL / 15 mL / 30 mL)
                st_color(ST_LCARS_AMBER)
                    translate([0, 0, 9.8])
                        linear_extrude(height = 1.6)
                            for (ix = [18.0, 30.0, 42.0])
                                translate([ix, 0])
                                st_lcars_pill_2d(6.0, 14.0);
            }

            // Interior Measuring Bowl Cavity
            translate([-22.0, 0, 3.0])
                linear_extrude(height = bowl_height + 2.0)
                    st_rounded_rect_2d(58.0, bowl_width - 7.0, 7.0);

            // 3 Pairs of Vertical Click-Detent Guide Grooves inside Bowl Walls (1 tsp, 1 tbsp, 2 tbsp)
            for (gx = [-36.0, -22.0, -6.0])
                for (sy = [-1, 1])
                    translate([gx, sy * ((bowl_width - 7.0) * 0.5 + 0.8), 3.0])
                        cylinder(h = bowl_height + 2.0, r = 1.6, $fn = 16);

            // Handle Hang Hole
            translate([51.0, 0, -0.5])
                cylinder(h = 14.0, d = 6.5, $fn = 24);

            // Underside 8x3 mm Magnet Pocket in Handle for fridge/canister storage
            translate([26.0, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Click-In Volume Divider Dam Plate with Compliant Side Detent Ribs & Flexure Slots
        translate([-20.0, dam_y, 0]) {
            st_color(ST_SCI_BLUE)
                linear_extrude(height = 4.0, convexity = 8)
                    difference() {
                        union() {
                            st_rounded_rect_2d(bowl_height - 3.2, bowl_width - 7.4, 4.0);
                            // Compliant spring side-ears that click into the 3 volume grooves
                            for (sy = [-1, 1])
                                translate([0, sy * ((bowl_width - 7.4) * 0.5)])
                                    circle(r = 1.4, $fn = 16);
                        }
                        // Flexure relief slots behind side-ears so they compress smoothly when sliding into bowl grooves!
                        for (sy = [-1, 1])
                            translate([0, sy * ((bowl_width - 7.4) * 0.5 - 2.6)])
                                st_lcars_pill_2d(min(12.0, (bowl_height - 3.2) * 0.52), 1.4);
                    }

            st_color(ST_LCARS_GOLD)
                up(3.8)
                    linear_extrude(height = 1.6)
                        st_delta_2d(12.0, 16.0, 0.8);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([-20.0, bowl_width * 0.5 - 1.5], [-20.0, dam_y - (bowl_width - 7.4) * 0.5 + 1.5], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([scoop_length / 126.0, bowl_width / 42.0, bowl_height / 24.0]), max([scoop_length / 126.0, bowl_width / 42.0, bowl_height / 24.0])], w = 114.0,
            d = 84.7,
            h = 2.2,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[-20.0, 0.0, 54.0, 38.0], [-20.5, 0.0, 63.0, 28.0], [-20.0, 0.0, 60.0, 34.0], [-20.0, 0.0, 64.0, 20.0], [-20.0, 0.0, 56.0, 36.0], [-20.0, 0.0, 62.0, 30.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st40_replicator_measurement_scoop();

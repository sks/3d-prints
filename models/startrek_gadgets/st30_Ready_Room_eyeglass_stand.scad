// ============================================================================
// Picard Ready Room Nose-Bridge Eyeglass & Sunglass Stand
// ============================================================================
// Nightstand and desk eyeglass rest inspired by Captain Picard's Ready Room.
// Cradles reading glasses or sunglasses upright on a sculpted Starfleet Delta
// nose-bridge spire with a magnetic valet dish for lens cloths, rings, or pins.
// Real-Life Hook: Park your eyeglasses or sunglasses safely upright on 'Captain Picard's Ready Room' nose-bridge stand—with a rear pen and microfiber cloth bay.
// Problem Solved: Setting glasses down on a nightstand or desk scratches anti-reflective lens coatings and bends temple hinges.
// How to Use at Home: Rest the nose bridge of your eyeglasses across the smooth chamfered saddle, fold the temples into the rear upright channel (which also holds your lens cleaning cloth and a pen), and click the base dial.
// What Fits: Eyeglasses, reading glasses, or sunglasses, 1× pen/stylus, lens cloth & 2× 8×3 mm base magnets.
// Best Spot at Home: Bedside Nightstand, Reading Desk & Entryway Console
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Eyeglass Stand Dimensions] */
// Valet base width in mm
stand_w = 84.0; // [58:2:118]
// Valet base depth in mm
stand_d = 68.0; // [48:2:96]
// Nose-bridge delta spire height in mm
spire_h = 54.0; // [38:2:76]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st30_Ready_Room_eyeglass_stand() {



    base_h = 6.6;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Slate Valet Tray Base
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(stand_w, stand_d, 12.0);

            // 2. LCARS Gold Valet Rim & Temple-Arm Rest Bar
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = 2.4, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(stand_w - 3.0, stand_d - 3.0, 10.5);
                            st_rounded_rect_2d(stand_w - 11.0, stand_d - 11.0, 7.5);
                        }

                // Rear folded temple-arm rest saddle
                translate([0, 16.0, base_h - 0.2])
                    linear_extrude(height = 10.0, convexity = 6)
                        st_lcars_pill_2d(36.0, 8.0);
            }

            // 3. Starfleet Silver Sculpted Delta Nose-Bridge Spire (tapered for self-centering!)
            st_color(ST_STAR_SILVER)
                translate([0, -10.0, base_h - 0.2])
                    linear_extrude(height = spire_h, scale = 0.52, convexity = 8)
                        st_delta_2d(26.0, 32.0, 1.5);
        }

        // Shallow Accessory Valet Wells (starts at z = 6.0 mm -> solid floor above underside magnets!)
        translate([0, 0, 6.0])
            linear_extrude(height = base_h + 2.0)
                for (sx = [-24.0, 24.0])
                    translate([sx, -4.0])
                    st_lcars_pill_2d(20.0, 42.0);

        // Self-Supporting 45-Deg V-Saddle Nose-Pad Notch near top of Delta Spire (zero overhang!)
        translate([0, -14.0, base_h + spire_h - 10.0])
            rotate([0, 90, 0])
                rotate([0, 0, 45])
                    cylinder(h = 24.0, d = 10.0, center = true, $fn = 4);

        // 2x Underside 8x3 mm Neodymium Magnet Pockets
        for (mx = [-24.0, 24.0])
            translate([mx, -4.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([stand_w / 84.0, stand_d / 68.0, spire_h / 54.0]), max([stand_w / 84.0, stand_d / 68.0, spire_h / 54.0])], w = 84.0,
            d = 68.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 36.0, 64.0], [0.0, 14.5, 78.0, 25.0], [0.0, -19.5, 74.0, 19.0], [-35.0, 0.0, 10.0, 50.0], [35.0, 0.0, 10.0, 50.0], [0.0, 17.0, 66.0, 30.0], [0.0, -21.0, 66.0, 22.0], [0.0, 16.0, 72.0, 28.0], [0.0, -20.5, 70.0, 21.0], [0.0, -18.5, 78.0, 17.0], [0.0, 16.0, 40.0, 32.0], [0.0, -20.0, 40.0, 24.0], [-33.0, 14.0, 10.0, 28.0], [33.0, 14.0, 10.0, 28.0], [0.0, 16.5, 70.0, 29.0], [-33.0, -18.0, 10.0, 20.0], [0.0, 0.0, 36.0, 64.0, 4.8], [0.0, 14.5, 78.0, 25.0, 4.8], [0.0, -19.5, 74.0, 19.0, 4.8], [-35.0, 0.0, 10.0, 48.0, 4.8], [35.0, 0.0, 10.0, 48.0, 4.8], [0.0, 17.0, 64.0, 30.0, 4.8], [0.0, -21.0, 64.0, 22.0, 4.8], [0.0, 16.5, 70.0, 29.0, 4.8], [0.0, -20.5, 70.0, 21.0, 4.8], [0.0, -18.5, 78.0, 17.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st30_Ready_Room_eyeglass_stand();

// ============================================================================
// Guardian of Forever Compliant-Hub Desk Tape & Washi Dispenser
// ============================================================================
// Desktop Scotch-tape & Washi-tape dispenser modeled after the ancient time
// portal "Guardian of Forever." Features a 3-lobe compliant spring hub that
// clicks into 1-inch (25.4 mm) tape cores and a built-in serrated cutter jaw.
// Real-Life Hook: Pull and tear 1" Scotch tape or decorative Washi tape cleanly with one hand from the 'Guardian of Forever' desktop portal.
// Problem Solved: Lightweight store-bought plastic tape dispensers lift off the desk whenever you pull a strip of tape.
// How to Use at Home: Press a standard 1" (25.4 mm core, up to 19 mm wide) roll of Scotch or Washi tape onto the 3-lobe compliant hub inside the portal ring, pull tape across the 45° serrated front stone cutter teeth, and anchor the base magnetically.
// What Fits: Standard 1" (25.4 mm ID) Scotch tape, masking tape, or Washi tape rolls & 2× 8×3 mm base magnets.
// Best Spot at Home: Home Office Desk, Gift-Wrapping Table & Craft Studio
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tape Dispenser Parameters] */
// Standard 1-inch tape core inner diameter in mm (25.4 mm standard)
tape_core_d = 25.2; // [16.4:1.0:37.8]
// Maximum tape roll outer diameter in mm
max_roll_d = 62.0; // [44:2:86]
// Tape width capacity in mm (fits 19 mm / 3/4" tape)
tape_w = 21.0; // [13.7:1.0:31.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st48_guardian_of_forever_tape_dispenser() {



    portal_r = 42.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Ancient Stone Grey Sculpted Guardian Portal Ring & Cutter Fore-Pylon
            // Printed flat on its side on Z=0 for zero overhangs and maximum tear-blade strength!
            st_color(ST_HULL_GREY)
                linear_extrude(height = tape_w + 4.0, convexity = 10)
                    difference() {
                        union() {
                            difference() {
                                // Faceted ancient portal outer ring
                                circle(r = portal_r, $fn = 14);
                                circle(r = max_roll_d * 0.5 + 2.0, $fn = 56);
                            }
                            // Bottom flat desk-stand plinth
                            translate([6.0, -portal_r + 4.0])
                                st_rounded_rect_2d(84.0, 12.0, 4.0);
                            // Forward tape-cutter anvil arm at +X
                            translate([portal_r + 8.0, -portal_r + 14.0])
                                st_rounded_rect_2d(22.0, 28.0, 4.0);
                        }
                        // Open forward tape-feed & finger-grab mouth through the +X portal wall above the cutter anvil!
                        translate([portal_r - 2.0, -4.0])
                            st_rounded_rect_2d(26.0, 28.0, 5.0);
                    }

            // 2. Hull Slate Base Backplate (z = 0..5.8 mm -> solid roof over magnets!) & 3-Lobe Compliant Tape-Core Hub
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.8, convexity = 8)
                    circle(r = max_roll_d * 0.5 + 4.0, $fn = 56);

                // 3-Lobe Compliant Spring Drum that snaps inside a 25.4 mm tape roll core!
                up(5.6)
                    linear_extrude(height = tape_w - 1.5, convexity = 8)
                        difference() {
                            circle(d = tape_core_d, $fn = 48);
                            circle(d = tape_core_d - 6.0, $fn = 48);
                            zrot_copies(rots = [0, 120, 240])
                                    translate([tape_core_d * 0.5 - 1.5, 0])
                                        square([6.0, 3.0], center = true);
                        }
            }

            // 3. Warp Plasma Cyan Time-Vortex Inner Portal Rim (with matching forward tape-exit opening)
            st_color(ST_WARP_CYAN)
                up(tape_w + 3.8)
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            circle(r = max_roll_d * 0.5 + 5.5, $fn = 56);
                            circle(r = max_roll_d * 0.5 + 2.0, $fn = 56);
                            translate([portal_r - 2.0, -4.0])
                                st_rounded_rect_2d(26.0, 28.0, 5.0);
                        }

            // 4. LCARS Gold Serrated 45-Deg Tape Cutter Teeth on Forward Anvil
            st_color(ST_LCARS_GOLD)
                for (tz = [4.0 : 3.2 : tape_w + 1.0])
                    translate([portal_r + 18.5, -portal_r + 25.0, tz])
                        cylinder(h = 2.8, r = 2.0, $fn = 3);
        }

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-18.0, 24.0])
            translate([mx, -portal_r + 4.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([tape_core_d / 25.2, max_roll_d / 62.0, tape_w / 21.0]), max([tape_core_d / 25.2, max_roll_d / 62.0, tape_w / 21.0])], w = 122.0,
            d = 88.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_GREY,
            offset_xy = [0.0, 0.0],
            zones = [[50.5, -29.5, 17.0, 19.0], [3.0, -38.0, 30.0, 8.0], [37.0, -38.5, 14.0, 7.0], [0.0, 37.0, 18.0, 4.0], [-28.5, -38.0, 9.0, 8.0], [-37.0, 0.0, 4.0, 12.0], [-34.0, -15.5, 4.0, 5.0], [-35.0, 12.5, 4.0, 5.0], [34.0, 15.5, 4.0, 5.0], [56.0, -28.0, 4.0, 24.0], [-12.0, 35.0, 4.0, 4.0], [12.0, 35.0, 4.0, 4.0], [-36.0, -8.0, 4.0, 4.0], [-34.0, 15.5, 4.0, 5.0], [-36.0, 8.0, 4.0, 4.0], [-35.0, -12.5, 4.0, 5.0], [50.5, -29.5, 17.0, 19.0, 24.0], [3.0, -38.0, 30.0, 8.0, 24.0], [37.0, -38.5, 14.0, 7.0, 24.0], [-28.5, -38.0, 9.0, 8.0, 24.0], [55.5, -29.0, 5.0, 22.0, 24.0], [50.0, -25.5, 18.0, 11.0, 24.0], [15.5, -37.0, 5.0, 10.0, 24.0], [49.5, -36.5, 17.0, 7.0, 24.0], [34.0, -38.0, 8.0, 8.0, 24.0], [56.5, -28.0, 5.0, 22.0, 24.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st48_guardian_of_forever_tape_dispenser();

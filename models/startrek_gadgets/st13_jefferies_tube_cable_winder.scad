// ============================================================================
// Jefferies Tube Ratcheting Cord Reel & Travel Winder
// ============================================================================
// Everyday USB / headphone cable travel reel inspired by a Starship Jefferies
// Tube access hatch. Features a captive compliant 12-tooth clicky rotary
// winding spool inside an octagonal conduit housing.
// Real-Life Hook: Reel 1.5 meters of tangled phone charging cord or wired earbuds cleanly inside a ratcheting 'Jefferies Tube' pocket cable winder.
// Problem Solved: Cables stuffed into a backpack pocket knot themselves around keys and fray near the connector strain relief.
// How to Use at Home: Hook the center of your USB-C or headphone cord into the inner hub slot, snap the outer Jefferies Tube shell on, and twist the ratcheting hub to wind both ends neatly inside.
// What Fits: 1–1.5 m USB-C, Lightning, or 3.5 mm audio cable (up to 4.0 mm OD) & 8×3 mm desk magnet.
// Best Spot at Home: Travel Tech Pouch, Backpack & Desktop Charging Hub
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Cable Winder Dimensions] */
// Outer conduit housing span in mm
winder_span = 74.0; // [52:2:104]
// Cable pass-through slot width in mm
cable_throat = 4.6; // [2.8:0.5:7.4]
// Number of ratchet click teeth on the winding hub
ratchet_teeth = 12; // [6:1:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st13_jefferies_tube_cable_winder() {



    base_h = 5.8;
    wall_h = 13.0;
    spool_d = max(43.0, winder_span - 11.0);
    spool_cx = dom_adjacent_center(winder_span, spool_d * 0.5, 15.5);
    finger_off = min(20.0, dom_edge_inset(spool_d, 11.0, 6.0));

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Octagonal Jefferies Tube Bulkhead Housing with Exposed Ratchet & Snap Axle
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h + wall_h, convexity = 8)
                        st_oct_2d(winder_span);

                // Operations Amber Conduit Bulkhead Rim
                st_color(ST_LCARS_AMBER)
                    up(base_h + wall_h - 0.2)
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_oct_2d(winder_span - 3.0);
                                circle(d = winder_span - 12.0, $fn = 56);
                            }
            }

            // Open cable chamber inside housing (cleared all the way to center so ratchet & axle are added cleanly!)
            up(base_h)
                cylinder(h = wall_h + 3.0, d = winder_span - 9.0, $fn = 56);

            // Opposing Left/Right Cable Entry & Exit Slots
            up(base_h + 1.5)
                linear_extrude(height = wall_h + 3.0)
                    square([winder_span + 6.0, cable_throat], center = true);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // Center Snap-Fit Rotary Axle & Exposed 12-Tooth Ratchet Ring inside Housing Floor
        st_color(ST_SCI_BLUE)
            up(base_h - 0.2)
                linear_extrude(height = 3.6, convexity = 8)
                    st_ratchet_wheel_2d(11.6, ratchet_teeth, 1.0);

        st_color(ST_LCARS_GOLD)
            st_rotary_axle_post(base_h, 5.2, 12.5, 8.0, 3.4);

        // PART B: Clicky Rotary Cable Spool with Finger-Turn Thumb Holes, Cord Fork & Detent Nubs
        translate([spool_cx, 0, 0]) {
            difference() {
                union() {
                    // Spool top flange
                    st_color(ST_STAR_SILVER)
                        cylinder(h = 2.8, d = spool_d, $fn = 56);

                    // Spool winding drum + center cable-catch fork
                    st_color(ST_LCARS_GOLD)
                        up(2.6)
                            cylinder(h = 10.5, r = 17.5, $fn = 48);
                }

                // Center axle bore + bottom snap-catch bevel + ratchet clearance chamber at open end of drum
                translate([0, 0, -0.5])
                    cylinder(h = 15.0, r = 5.45, $fn = 36);
                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.1, r2 = 5.45, $fn = 36);
                up(9.2)
                    cylinder(h = 5.0, r = 13.0, $fn = 48);
                // 4 Compliant Flexure Relief Slits behind the detent nubs (30, 150, 210, 330 deg -> clear of 90/270 deg cable slot!)
                zrot_copies(rots = [30, 150, 210, 330])
                    translate([14.35, 0, 9.2])
                        linear_extrude(height = 4.5)
                            st_lcars_pill_2d(1.3, 7.2);

                // Cable center-loop capture slot across the drum (along 90/270 deg Y-axis, clear of the 4 detent nubs)
                rotate([0, 0, 90])
                    up(4.5)
                        linear_extrude(height = 10.0)
                            square([38.0, cable_throat], center = true);

                // Dual finger-spin holes (placed along Y so they never intersect the X-axis sprue at MIN span!)
                for (fy = [-finger_off, finger_off])
                    translate([0, fy, -0.5])
                        cylinder(h = 5.0, d = 11.0, $fn = 28);
            }

            // 4 Inward Compliant Click-Detent Nubs inside the drum rim engaging Part A's 12-tooth ratchet
            st_color(ST_CMD_RED)
                zrot_copies(rots = [30, 150, 210, 330])
                        translate([12.8, 0, 9.0])
                            cylinder(h = 4.0, r = 0.9, $fn = 16);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([dom_sprue_anchor(winder_span * 0.5), 0], [dom_sprue_target(spool_cx, spool_d * 0.5), 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([winder_span / 74.0, cable_throat / 4.6, ratchet_teeth / 12]), max([winder_span / 74.0, cable_throat / 4.6, ratchet_teeth / 12])], w = 155.5,
            d = 80.1,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -16.5, 54.0, 21.0], [0.0, 16.5, 54.0, 21.0], [-19.5, 0.0, 27.0, 26.0], [19.5, 0.0, 27.0, 26.0], [0.0, -19.5, 26.0, 27.0], [0.0, 19.5, 26.0, 27.0], [0.0, -18.0, 40.0, 24.0], [-18.0, 0.0, 24.0, 40.0], [18.0, 0.0, 24.0, 40.0], [0.0, 18.0, 40.0, 24.0], [0.0, -20.5, 16.0, 29.0], [-20.5, 0.0, 29.0, 16.0], [20.5, 0.0, 29.0, 16.0], [0.0, 20.5, 16.0, 29.0], [0.0, -21.5, 6.0, 31.0], [-21.5, 0.0, 31.0, 6.0], [0.0, -16.5, 54.0, 21.0, 4.8], [0.0, 16.5, 54.0, 21.0, 4.8], [-19.0, 0.0, 26.0, 30.0, 4.8], [19.0, 0.0, 26.0, 30.0, 4.8], [0.0, -19.0, 30.0, 26.0, 4.8], [0.0, 19.0, 30.0, 26.0, 4.8], [0.0, -20.5, 16.0, 29.0, 4.8], [-20.5, 0.0, 29.0, 16.0, 4.8], [20.5, 0.0, 29.0, 16.0, 4.8], [0.0, 20.5, 16.0, 29.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st13_jefferies_tube_cable_winder();

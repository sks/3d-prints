// ============================================================================
// ER21: Rocinante / Nostromo Magnetic Fiber & Coax Cable Bulkhead Clamp
// ============================================================================
// Purpose: Heavy-duty magnetic and 3M-mountable 4-channel cable management
//   bulkhead saddle clamp inspired by The Expanse and Alien, featuring
//   compliant S-flexure cable jaws that grip USB-C, HDMI, DisplayPort, and
//   CAT6 bundles without crushing fiber or coax shielding.
// Multi-Color 3MF: Rocinante Slate (#334155), Hull Charcoal (#1e293b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Pin 4 heavy braided power, HDMI, or VR cables to any steel rack leg, PC case, or wall with a magnetic 'Rocinante Bulkhead Clamp'.
// Problem Solved: Stiff braided HDMI 2.1 and power cables pop out of flimsy adhesive plastic clips within hours.
// How to Use at Home: Press two high-pull 8×3 mm neodymium magnets into the base (or use a 3M Command strip / #8 screw) and snap 4 thick cables into the compliant industrial bulkhead jaws.
// What Fits: 4× braided HDMI / DisplayPort / USB-C / power cables (4–7 mm OD), #8 screw & 2× 8×3 mm magnets.
// Best Spot at Home: Steel Standing-Desk Frame, PC Tower Side & Server Rack
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bulkhead Clamp Dimensions] */
// Clamp width (mm)
clamp_w = 136.0; // [100:4:180]
// Clamp depth (mm)
clamp_d = 54.0;  // [42:2:75]
// Total saddle height (mm)
clamp_h = 20.0;  // [16:1:28]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er21_expanse_rocinante_mag_cable_bulkhead_clamp() {



    // 6 Graduated Compliant Omega (Ω) Snap-In Cable Channels:
    //   Outer pair (i = ±2.5): 5.4 mm bore (3.8 mm throat) for USB-C / fiber / sensor cables
    //   Mid pair   (i = ±1.5): 6.8 mm bore (4.8 mm throat) for CAT6 / coax / HDMI cables
    //   Inner pair (i = ±0.5): 8.4 mm bore (6.0 mm throat) for thick DisplayPort / AC power cords
    ch_pitch = 17.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Rocinante Slate Industrial Mounting Flange
            st_color(ER_EXPANSE_SLATE)
                linear_extrude(height = 5.2, convexity = 6)
                    st_chamfer_rect_2d(clamp_w, clamp_d, 7);

            // Color 2: Hull Charcoal Armored 6-Channel Compliant Omega (Ω) Cable Saddle Block
            st_color(ST_HULL_DARK)
                up(4.8)
                    rotate([90, 0, 0])
                        linear_extrude(height = clamp_d - 16, center = true, convexity = 10)
                            difference() {
                                translate([0, (clamp_h - 6.8) * 0.5])
                                    st_rounded_rect_2d(6 * ch_pitch + 12.0, clamp_h - 6.8, 2.5);
                                // 6 Graduated Omega Snap-In Cable Cutouts
                                for (i = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]) {
                                    bd = (abs(i) > 2.0) ? 5.4 : (abs(i) > 1.0) ? 6.8 : 8.4;
                                    tw = (abs(i) > 2.0) ? 3.8 : (abs(i) > 1.0) ? 4.8 : 6.0;
                                    fw = bd + 1.2;
                                    translate([i * ch_pitch, (clamp_h - 6.8) - bd * 0.58 - 1.2])
                                        er_cable_omega_cutout_2d(bore_d = bd, throat_w = tw, flare_w = fw, throat_h = 3.8);
                                }
                                // Vertical flex-relief kerfs between channels so each jaw flexes smoothly!
                                for (i = [-3 : 3])
                                    translate([i * ch_pitch, (clamp_h - 6.8) * 0.65])
                                        square([1.8, (clamp_h - 6.8) * 0.75], center = true);
                            }

            // Color 3: Operations Amber Front/Rear Hazard Chevrons & Tie-Bars
            st_color(ST_LCARS_AMBER)
                up(4.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            for (sy = [-clamp_d * 0.40, clamp_d * 0.40])
                                for (k = [-3 : 3])
                                    translate([k * 16.0, sy])
                                        polygon([
                                            [-4.0, -2.5],
                                            [ 1.0, -2.5],
                                            [ 4.0,  2.5],
                                            [-1.0,  2.5]
                                        ]);
                        }

            // Color 4: Starfleet Silver Crown Armor Plates & Outer Hex Bolt Heads
            st_color(ST_STAR_SILVER) {
                up(clamp_h - 2.2)
                    linear_extrude(height = 1.8, convexity = 8)
                        for (i = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5])
                            for (sx = [-1, 1])
                                translate([i * ch_pitch + sx * 5.0, 0])
                                    st_rounded_rect_2d(2.8, clamp_d - 20, 1.0);
                up(4.8)
                    linear_extrude(height = 2.0, convexity = 6)
                        for (sx = [-clamp_w * 0.44, clamp_w * 0.44])
                            for (sy = [-clamp_d * 0.30, clamp_d * 0.30])
                                translate([sx, sy])
                                    circle(d = 6.0, $fn = 6);
            }
        }

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-clamp_w * 0.36, clamp_w * 0.36])
            for (sy = [-clamp_d * 0.24, clamp_d * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Central 3M Command-Strip Recess on Z = 0
        rotate([0, 0, 90])
            er_command_strip_recess(w = 18.0, l = 52.0, depth = 1.4);

        // Blind Rear Keyholes on Outer Flanks
        for (sx = [-clamp_w * 0.43, clamp_w * 0.43])
            translate([sx, -3.5, 0])
                er_keyhole_thru(total_h = 5.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([clamp_w / 136.0, clamp_d / 54.0, clamp_h / 20.0]), max([clamp_w / 136.0, clamp_d / 54.0, clamp_h / 20.0])], w = 136.0,
            d = 54.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ER_EXPANSE_SLATE,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -18.0, 86.0, 14.0], [0.0, 18.0, 86.0, 14.0], [-36.0, 0.0, 16.0, 20.0], [36.0, 0.0, 16.0, 20.0], [0.0, -22.0, 120.0, 6.0], [0.0, 22.0, 120.0, 6.0], [-60.5, -14.5, 11.0, 9.0], [60.5, -14.5, 11.0, 9.0], [-60.5, 14.5, 11.0, 9.0], [60.5, 14.5, 11.0, 9.0], [-39.0, 0.0, 22.0, 14.0], [39.0, 0.0, 22.0, 14.0], [0.0, -21.0, 124.0, 4.0], [0.0, 21.0, 124.0, 4.0], [0.0, -21.0, 90.0, 8.0], [0.0, 21.0, 90.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er21_expanse_rocinante_mag_cable_bulkhead_clamp();

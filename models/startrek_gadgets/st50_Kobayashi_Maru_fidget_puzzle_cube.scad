// ============================================================================
// Kobayashi Maru Concentric Clicky Rotary Gyro & Tactile Desk Fidget
// ============================================================================
// Everyday stress-relieving tactile desk fidget & coaster medallion inspired
// by the Starfleet Academy "Kobayashi Maru" command simulation. Features
// concentric clicky compliant ratchet rings, S-spring push buttons, and magnets!
// Real-Life Hook: Keep your hands occupied during deep thinking or tough debugging calls with the 'Kobayashi Maru' concentric click-ratchet gyro coaster medallion.
// Problem Solved: Stressful meetings and complex architecture problems make you tap your desk or reach for your phone.
// How to Use at Home: Set the medallion on your desk (it also works as an anti-vacuum drink coaster for your coffee mug!) and spin the counter-rotating inner and outer Starfleet Academy command rings through their compliant click-pawl detents.
// What Fits: Concentric click-ratchet gyro fidget rings, coffee mug coaster well & 2× 8×3 mm base magnets.
// Best Spot at Home: Right Next to Mouse on Work Desk & Meeting Table
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Kobayashi Maru Fidget Parameters] */
// Outer tactical ring diameter in mm
fidget_d = 76.0; // [54:2:106]
// Total medallion thickness in mm
fidget_h = 8.4; // [5.0:0.5:13.4]
// Number of outer ratchet teeth
ratchet_teeth = 16; // [8:1:32]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st50_Kobayashi_Maru_fidget_puzzle_cube() {



    r_out = fidget_d * 0.5;
    base_h = 5.8;
    rotor_r = r_out - 9.0;
    r_ring_in = min(18.0, rotor_r - 4.5);
    r_hub_in = min(10.2, r_ring_in - 3.8);
    spring_r = (r_ring_in + r_hub_in) * 0.5;
    spring_span = (r_ring_in - r_hub_in) + 1.7;
    rotor_cx = dom_adjacent_center(fidget_d, rotor_r, DOM_MARGIN_PART_GAP);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Hull Charcoal Tactical Simulation Base with Command Red 16-Tooth Internal Ratchet & Snap Axle
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    cylinder(h = base_h, r = r_out, $fn = 64);

                // Command Red Outer 16-Tooth Internal Ratchet Ring
                st_color(ST_CMD_RED)
                    up(base_h - 0.2)
                        linear_extrude(height = 4.6, convexity = 8)
                            st_internal_ratchet_2d(r_out, r_out - 6.5, ratchet_teeth, 1.2);

                // Central Snap-Fit Rotary Axle Post
                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h, 5.0, 5.2, 6.6, 0.2);
            }

            // Underside 8x3 mm Neodymium Magnet Pocket under the center axle
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Separate Concentric Click-Pawl Rotor, 4 Compliant S-Spring Torsion Flexures & Starfleet Delta Hub
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // Operations Gold Middle Click-Pawl Rotor Ring + 4 Real S-Spring Torsion Flexures + Inner Hub
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.8, convexity = 10)
                            union() {
                                // Outer rotor ring
                                difference() {
                                    circle(r = rotor_r, $fn = 64);
                                    circle(r = r_ring_in, $fn = 48);
                                }
                                // Inner axle bearing hub
                                circle(r = r_hub_in, $fn = 36);
                                // 4 Outer Compliant Click Pawls engaging Part A's 16-tooth Command Red ratchet ring
                                zrot_copies(rots = [0, 90, 180, 270])
                                        translate([r_out - 15.0, 0])
                                            st_click_pawl_2d(8.2, 1.6, 1.1, -0.8);
                                // 4 Inner Compliant S-Curve Torsion Flexures linking the rotor ring to the center hub!
                                zrot_copies(rots = [45, 135, 225, 315])
                                        translate([spring_r, 0])
                                            st_s_spring_2d(spring_span, 2.2, 1.6);
                            }

                    // Starfleet Silver Central Academy Delta Button on the Inner Hub
                    st_color(ST_STAR_SILVER)
                        translate([0, 0.5, 3.6])
                            linear_extrude(height = 2.0, convexity = 8)
                                st_delta_2d(16.0, 20.0, 0.8);
                }

                // Center rotary axle snap bore
                translate([0, 0, -0.5])
                    cylinder(h = 8.0, r = 5.25, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out - 1.5, 0], [rotor_cx - rotor_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([fidget_d / 76.0, fidget_h / 8.4, ratchet_teeth / 16]), max([fidget_d / 76.0, fidget_h / 8.4, ratchet_teeth / 16])], w = 145.3,
            d = 76.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -17.0, 46.0, 22.0], [0.0, 17.0, 46.0, 22.0], [-19.0, 0.0, 26.0, 34.0], [19.0, 0.0, 26.0, 34.0], [0.0, -20.0, 26.0, 28.0], [0.0, 20.0, 26.0, 28.0], [-20.5, 0.0, 29.0, 20.0], [20.5, 0.0, 29.0, 20.0], [-17.0, 0.0, 22.0, 46.0], [17.0, 0.0, 22.0, 46.0], [0.0, -18.5, 38.0, 25.0], [0.0, 18.5, 38.0, 25.0], [0.0, -21.0, 12.0, 30.0], [0.0, 21.0, 12.0, 30.0], [-21.0, 0.0, 30.0, 12.0], [21.0, 0.0, 30.0, 12.0], [0.0, -17.0, 46.0, 22.0, 4.8], [0.0, 17.0, 46.0, 22.0, 4.8], [-19.0, 0.0, 26.0, 34.0, 4.8], [19.0, 0.0, 26.0, 34.0, 4.8], [0.0, -20.0, 26.0, 28.0, 4.8], [0.0, 20.0, 26.0, 28.0, 4.8], [-20.5, 0.0, 29.0, 20.0, 4.8], [20.5, 0.0, 29.0, 20.0, 4.8], [-17.0, 0.0, 22.0, 46.0, 4.8], [17.0, 0.0, 22.0, 46.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st50_Kobayashi_Maru_fidget_puzzle_cube();

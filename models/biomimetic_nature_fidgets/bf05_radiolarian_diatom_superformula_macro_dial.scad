// ============================================================================
// BF05: Haeckel Radiolarian Diatom Superformula Macro Dial & Eyeglass Rest
// ============================================================================
// Biomimetic desktop eyeglass bridge rest and tactile macro-fidget console
// inspired by Ernst Haeckel's 1904 "Kunstformen der Natur" radiolarian/diatom
// silica frustules and the Johan Gielis 12-lobe Superformula (preset="diatom",
// m = 12, n1 = 1.8, n2 = 1.6, n3 = 1.6). Combines a 12-lobed Gielis diatom
// rotary click wheel with 16 golden-angle phyllotaxis pores, a central
// scratch-free eyeglass nose-bridge saddle, and 2x Cherry MX mechanical switch
// sockets with printable Gielis-crowned keycaps on Z=0.
// Real-Life Hook: Rest your eyeglasses on a sculpted radiolarian nose bridge while spinning a 12-lobe Gielis diatom click dial and tapping two Cherry MX switches.
// Problem Solved: Eyeglasses laid flat on a desk get scratched or buried under papers, and ordinary eyeglass stands waste desk space without offering tactile focus tools.
// How to Use at Home: Snip the Z=0 breakaway sprues, snap the 12-lobed Gielis diatom click wheel onto the left split-fork ratchet axle, and pop two Cherry MX switches with the printable diatom keycaps into the right wing. Rest the nose bridge of your eyeglasses or sunglasses over the central contoured saddle notch.
// What Fits: Reading glasses / eyeglasses / sunglasses, 2× Cherry MX mechanical switches & 2× 8×3 mm base magnets.
// Best Spot at Home: Computer Monitor Stand, Bedside Nightstand & Reading Desk
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Radiolarian Diatom Console & Eyeglass Rest Parameters] */
// Overall diatom console width in mm
console_w = 118.0; // [100.0:2.0:152.0]
// Overall diatom console depth in mm
console_d = 62.0; // [52.0:2.0:84.0]
// Gielis diatom rotary click wheel radius in mm
wheel_r = 17.5; // [14.5:0.5:23.0]
// Standard Cherry MX 1u center-to-center key pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
base_h   = 5.8;
mx_z_top = 16.2;
dial_x   = -34.0;
dial_y   = 0.0;
saddle_x = 2.0;
saddle_y = 6.0;
mx_x     = 36.0;
mx_y     = 0.0;
rotor_cx = -console_w * 0.5 - wheel_r - 8.0;
cap_x    = console_w * 0.5 + 17.5;

module bf05_radiolarian_diatom_superformula_macro_dial() {

    vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: Radiolarian Diatom Plinth, Contoured Eyeglass Nose Saddle & 2x Cherry MX Wing
                difference() {
                    union() {
                        // 1. Deep Hull Charcoal Diatom Frustule Plinth with 12-Lobe Left & Right Gielis Wings
                        dom_theme_color("surface") {
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    dom_rounded_rect_2d(console_w, console_d, 10.0);
                                    translate([dial_x, dial_y])
                                        dom_superformula_preset_2d(preset = "diatom", r = 27.5, steps = 96);
                                }

                            // Rear Temple-Arm Retaining Guard Bumper behind Eyeglass Saddle
                            translate([saddle_x, console_d * 0.5 - 6.0, base_h - 0.2])
                                linear_extrude(height = 6.4, convexity = 6)
                                    dom_rounded_rect_2d(36.0, 6.4, 2.8);
                        }

                        // 2. Botanical Olive Contoured Eyeglass Nose-Bridge Saddle & 360-Deg Cherry MX Tower
                        dom_theme_color("surface_alt") {
                            translate([saddle_x, saddle_y, 0.0])
                                mnt_eyeglass_nose_saddle(
                                    w        = 28.0,
                                    d        = 15.5,
                                    h        = 15.5,
                                    base_z   = base_h,
                                    corner_r = 5.0
                                );

                            translate([mx_x, mx_y, 0.0])
                                io_cherry_mx_cluster_mount(
                                    rows     = 2,
                                    cols     = 1,
                                    pitch    = key_pitch,
                                    z_base   = base_h,
                                    z_top    = mx_z_top,
                                    margin   = 3.4,
                                    corner_r = 4.2
                                );
                        }

                        // 3. Bioluminescent Cyan Diatom Frustule Ring & Phyllotaxis Front Grip Pips
                        dom_theme_color("accent_secondary") {
                            translate([dial_x, dial_y, base_h - 0.2])
                                linear_extrude(height = 1.6, convexity = 8)
                                    dom_superformula_ring_2d(
                                        r     = 25.5,
                                        wall  = 3.2,
                                        m     = 12,
                                        n1    = 1.8,
                                        n2    = 1.6,
                                        n3    = 1.6,
                                        steps = 96
                                    );

                            translate([saddle_x, -16.0, base_h - 0.2])
                                dom_phyllotaxis_acupressure_pad_3d(
                                    count   = 11,
                                    c_scale = 2.4,
                                    pip_r   = 1.3,
                                    pip_h   = 1.3
                                );
                        }
                    }

                    // Contoured Eyeglass Nose-Bridge Saddle Notch at z = base_h + 15.5 mm
                    translate([saddle_x, saddle_y, 0.0])
                        mnt_eyeglass_nose_saddle_notch(
                            w          = 28.0,
                            h_center_z = base_h + 16.5,
                            notch_r    = 7.5
                        );

                    // 2x1 Cherry MX Switch Sockets + 45-Deg Vaulted Wire Tunnel + Side Vent
                    translate([mx_x, mx_y, 0.0])
                        io_cherry_mx_cluster_mask(
                            rows         = 2,
                            cols         = 1,
                            pitch        = key_pitch,
                            z_start      = base_h + 0.2,
                            z_top        = mx_z_top,
                            wire_tunnels = true
                        );
                    translate([mx_x + 10.0, mx_y, 0.0])
                        io_vaulted_wire_tunnel(
                            len    = 20.0,
                            w      = 5.2,
                            h_rect = 2.8,
                            z_base = base_h + 0.25,
                            axis   = "x"
                        );

                    // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 6.2 mm >= 5.8 mm)
                    for (mx_pos = [-34.0, 34.0])
                        translate([mx_pos, 0.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B + Sprue: 12-Lobed Gielis Diatom Rotary Click Wheel on Z = 0 (at -X)
                mech_superformula_dial_pair(
                    dial_pos  = [dial_x, dial_y],
                    rotor_pos = [rotor_cx, 0.0],
                    sprue_p1  = [-console_w * 0.5 + 1.2, 0.0],
                    base_z    = base_h,
                    wheel_r   = wheel_r,
                    wheel_h   = 8.4,
                    preset    = "diatom",
                    r_pitch   = 6.8,
                    teeth     = 12,
                    phyl_pips = 16
                );

                // PART C & D + Sprues: 2x Printable Cherry MX Keycaps on Z = 0 (at +X) with Gielis Diatom Crowns
                io_cherry_mx_keycap_bank_z0(
                    count        = 2,
                    cap_x        = cap_x,
                    start_y      = 11.0,
                    pitch_y      = 22.0,
                    sprue_from_x = console_w * 0.5 - 1.2,
                    cap_colors   = [CLR_EMERALD, CLR_ACCENT_CYAN],
                    sprue_color  = CLR_OLIVE
                );
                dom_theme_color("highlight")
                    translate([0, 0, 7.4])
                        linear_extrude(height = 0.8, convexity = 6)
                            for (ky = [11.0, -11.0])
                                translate([cap_x, ky])
                                dom_superformula_preset_2d(preset = "diatom", r = 4.8, steps = 48);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([console_w / 118.0, console_d / 62.0, wheel_r / 17.5, key_pitch / 19.05]), max([console_w / 118.0, console_d / 62.0, wheel_r / 17.5, key_pitch / 19.05])], w = 200.0,
            d = 62.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 56.0, 58.0], [0.0, -17.0, 106.0, 22.0], [0.0, 17.0, 106.0, 22.0], [-48.5, 0.0, 17.0, 46.0], [48.5, 0.0, 17.0, 46.0], [-96.0, 0.0, 4.0, 10.0], [0.0, -17.5, 102.0, 23.0], [0.0, 17.5, 102.0, 23.0], [-82.0, -12.0, 4.0, 4.0], [-79.0, 11.0, 4.0, 4.0], [-79.0, -11.0, 4.0, 4.0], [-82.0, 12.0, 4.0, 4.0], [0.0, -16.0, 110.0, 20.0], [0.0, 16.0, 110.0, 20.0], [0.0, -16.0, 58.0, 26.0], [0.0, 16.0, 58.0, 26.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf05_radiolarian_diatom_superformula_macro_dial();

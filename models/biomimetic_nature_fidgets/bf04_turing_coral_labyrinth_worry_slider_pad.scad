// ============================================================================
// BF04: Turing Coral Labyrinth Worry-Slider, Cherry MX Clicker & Card Stand
// ============================================================================
// Biomimetic multi-sensory desk console inspired by Alan Turing's 1952
// reaction-diffusion morphogenesis paper ("The Chemical Basis of Morphogenesis")
// and the Johan Gielis 3-lobe Orchid Superformula. Combines a sculpted brain-
// coral meander finger labyrinth worry stone, a captive 45-degree dovetail
// linear slider with a Gielis orchid superformula thumb crest, 2x Cherry MX
// mechanical switch clickers (with 2 printable beveled keycaps on Z=0), and a
// rear upright ISO ID/business card or smartphone display slot.
// Real-Life Hook: Trace your fingertip through a Turing reaction-diffusion coral labyrinth, slide the captive Gielis orchid shuttle, and click two Cherry MX switches while propping up your ID or reference cards.
// Problem Solved: High-stress coding or study calls demand both silent tactile grounding (coral worry-stone labyrinth + smooth dovetail slider) and crisp mechanical clicks.
// How to Use at Home: Snip the Z=0 breakaway sprues, slide the Gielis orchid shuttle into the front 45° dovetail rails, and press two Cherry MX switches plus the printable keycaps into the right 360°-supported switch tower. Trace the left Turing brain-coral meander ridges as a silent worry stone or stand your ID/note cards in the rear slot.
// What Fits: 2× Cherry MX mechanical switches, ISO 7810 ID / business cards (86.8 mm wide) & 2× 8×3 mm base magnets.
// Best Spot at Home: Home Office Desk, Keyboard Tray & Study Nook
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Turing Coral Labyrinth & Slider Console Parameters] */
// Overall console width in mm
console_w = 114.0; // [96.0:2.0:148.0]
// Overall console depth in mm
console_d = 66.0; // [56.0:2.0:88.0]
// Standard Cherry MX 1u center-to-center key pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]
// Business / reference card display slot width in mm
card_bay_w = 94.0; // [92.0:0.5:96.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
base_h    = 5.8;
mx_z_top  = 16.2;
coral_x   = -24.0;
coral_y   = 4.0;
mx_x      = 36.0;
mx_y      = 2.0;
track_x   = -16.0;
track_y   = -17.5;
shutter_y = -console_d * 0.5 - 20.0;
cap_x     = console_w * 0.5 + 17.5;

module bf04_turing_coral_labyrinth_worry_slider_pad() {

    vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");
    vit_assert_range(card_bay_w, "business_card", "card_bay_w");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: Console Deck, Turing Coral Worry Pad, 2x Cherry MX Tower & Rear Card Stand
                difference() {
                    union() {
                        // 1. Deep Forest Charcoal Botanical Console Deck & Rear Card Backstop Ridge
                        dom_theme_color("surface") {
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    dom_rounded_rect_2d(console_w, console_d, 9.0);
                                    translate([coral_x, coral_y])
                                        dom_superformula_2d(r = 25.0, m = 6, n1 = 1.9, n2 = 1.7, n3 = 1.7, steps = 72);
                                }

                            // Rear Upright Business / ID Card Display Rail Backstop (1.9 mm Arachne walls per Rule 8.1)
                            translate([0.0, console_d * 0.5 - 6.8, base_h - 0.2])
                                linear_extrude(height = 8.4, convexity = 6)
                                    dom_rounded_rect_2d(min(console_w - 14.0, card_bay_w + 3.8), 6.2, 2.4);
                        }

                        // 2. Botanical Olive 360-Deg Solid Cherry MX Switch Post Block (2x1 vertical column)
                        dom_theme_color("surface_alt")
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

                        // 3. Bioluminescent Cyan Reaction-Diffusion Turing Brain-Coral Worry Labyrinth
                        dom_theme_color("accent_secondary")
                            translate([coral_x, coral_y, base_h - 0.2])
                                linear_extrude(height = 1.8, convexity = 8)
                                    dom_turing_coral_labyrinth_2d(
                                        w       = 44.0,
                                        d       = 25.0,
                                        rows    = 3,
                                        ridge_w = 1.9,
                                        amp     = 2.0,
                                        waves   = 2.0
                                    );

                        // 4. Golden Highlight Switch Bezel Rim
                        dom_theme_color("highlight")
                            translate([mx_x, mx_y, mx_z_top - 0.2])
                                linear_extrude(height = 1.0, convexity = 6)
                                    difference() {
                                        dom_rounded_rect_2d(21.5, key_pitch + 22.0, 4.0);
                                        dom_rounded_rect_2d(16.2, key_pitch + 16.8, 2.0);
                                    }
                    }

                    // 2x1 Cherry MX Switch Sockets + 45-Deg Vaulted Wire Tunnel + Side Vent Exit
                    translate([mx_x, mx_y, 0.0])
                        io_cherry_mx_cluster_mask(
                            rows       = 2,
                            cols       = 1,
                            pitch      = key_pitch,
                            z_start    = base_h + 0.2,
                            z_top      = mx_z_top,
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

                    // Upright Business / ID Card Display Groove (floor at z = 6.2 mm)
                    translate([0.0, console_d * 0.5 - 6.8, base_h])
                        linear_extrude(height = 11.0)
                            dom_rounded_rect_2d(min(console_w - 18.0, card_bay_w), 2.4, 0.6);

                    // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 6.2 mm >= 5.8 mm)
                    for (mx_pos = [-34.0, 34.0])
                        translate([mx_pos, 0.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B + Sprue: Captive 45-Deg Dovetail Linear Slider with Gielis Orchid Thumb Medallion
                mech_captive_slider_pair(
                    track_pos   = [track_x, track_y],
                    shutter_pos = [track_x, shutter_y],
                    sprue_p1    = [track_x, -console_d * 0.5 + 1.2],
                    base_z      = base_h,
                    rail_len    = 56.0,
                    rail_y      = 11.5,
                    rail_w      = 4.2,
                    rail_h      = 2.5,
                    shutter_w   = 32.0,
                    shutter_t   = 2.4,
                    grip_ribs   = 0
                );
                // Raised Gielis 3-Lobe Orchid Superformula Tactile Thumb Crest on Slider Shutter
                dom_theme_color("highlight")
                    translate([track_x, shutter_y, 2.2])
                        linear_extrude(height = 1.4, convexity = 6)
                            dom_superformula_preset_2d(preset = "orchid", r = 6.8, steps = 54);

                // PART C & D + Sprues: 2x Printable Cherry MX Keycaps on Z = 0
                io_cherry_mx_keycap_bank_z0(
                    count        = 2,
                    cap_x        = cap_x,
                    start_y      = 11.5,
                    pitch_y      = 22.0,
                    sprue_from_x = console_w * 0.5 - 1.2,
                    cap_colors   = [CLR_EMERALD, CLR_ACCENT_AMBER],
                    sprue_color  = CLR_OLIVE
                );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([console_w / 114.0, console_d / 66.0, key_pitch / 19.05, card_bay_w / 94.0]), max([console_w / 114.0, console_d / 66.0, key_pitch / 19.05, card_bay_w / 94.0])], w = 140.2,
            d = 95.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 56.0, 62.0], [0.0, -18.0, 104.0, 24.0], [0.0, 18.0, 104.0, 24.0], [-47.5, 0.0, 15.0, 52.0], [47.5, 0.0, 15.0, 52.0], [0.0, -18.5, 100.0, 25.0], [0.0, 18.5, 100.0, 25.0], [0.0, -17.0, 108.0, 22.0], [0.0, 17.0, 108.0, 22.0], [0.0, -17.5, 60.0, 27.0], [0.0, 17.5, 60.0, 27.0], [-45.5, -16.5, 15.0, 25.0], [45.5, -16.5, 15.0, 25.0], [-45.5, 16.5, 15.0, 25.0], [45.5, 16.5, 15.0, 25.0], [0.0, 0.0, 56.0, 62.0, 4.8], [0.0, -18.0, 104.0, 24.0, 4.8], [0.0, 18.0, 104.0, 24.0, 4.8], [-47.5, 0.0, 15.0, 52.0, 4.8], [47.5, 0.0, 15.0, 52.0, 4.8], [0.0, -18.5, 100.0, 25.0, 4.8], [0.0, 18.5, 100.0, 25.0, 4.8], [0.0, -17.0, 108.0, 22.0, 4.8], [0.0, 17.0, 108.0, 22.0, 4.8], [0.0, -17.0, 58.0, 28.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf04_turing_coral_labyrinth_worry_slider_pad();

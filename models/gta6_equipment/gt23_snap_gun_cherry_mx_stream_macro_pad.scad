// ============================================================================
// GT23: Yasmani's "Snap Gun" 4-Key Cherry MX Game Room Stream Macro Console
// ============================================================================
// GTA 6 PS5 & Game Room Utility #23 (inspired by Equipment #9 Snap Gun & #12
// Dye Pack Jammer). Streamer & game-room 4-key Cherry MX mechanical macro
// console (19.05 mm standard pitch, 14.05 x 14.05 mm switch sockets with 360°
// solid vertical post walls down to Z=0 and 45-deg vaulted wire tunnels) plus
// a 12-tooth rotary Party-Audio Mix thumb wheel and 4 printable keycaps.
// Real-Life Hook: Trigger OBS scene switches, Discord mute, and instant clip saves on a 4-key Cherry MX mechanical macro console with a rotary volume/scrubbing wheel.
// Problem Solved: Alt-tabbing out of a fullscreen game to mute Discord or save a highlight clip gets you eliminated.
// How to Use at Home: Snap 4 Cherry MX mechanical switches into the 19.05 mm pitch plate (with 360° solid vertical post support), wire them to an ESP32-C3 or RP2040 inside the vented base, and use the side rotary ratchet dial for tactile thumb feedback.
// What Fits: 4× Cherry MX switches + keycaps, ESP32-C3 SuperMini, USB-C cable & 2× 8×3 mm magnets.
// Best Spot at Home: Left of Gaming Keyboard & Streamer Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Stream Macro Console Parameters] */
// Standard Cherry MX 1u keyswitch center-to-center pitch in mm (19.05 mm / 0.75 in)
key_pitch = 19.05; // [18.80:0.05:19.30]
// Console width in mm
console_width = 114.0; // [96:2:148]
// Console depth in mm
console_depth = 62.0; // [50:2:84]
// Switch deck height in mm
base_h = 18.0; // [15:1:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt23_snap_gun_cherry_mx_stream_macro_pad() {


    dial_pos = [34.0, 0.0];
    rotor_pos = [console_width * 0.5 + 18.0, 0.0];
    key_xs = [-36.0 - key_pitch * 0.5, -36.0 + key_pitch * 0.5, -16.95 + key_pitch * 0.5, 2.1 + key_pitch * 0.5];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 4-Key Cherry MX Stream Deck (360° Solid Vertical Post Walls to Z=0!) & 12-Tooth Audio Mix Hub
        difference() {
            union() {
                // 1. Matte Charcoal Armored Macro Console Block
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h - 1.8, convexity = 8)
                        st_chamfer_rect_2d(console_width, console_depth, 8.0);

                // 2. Leonida Gold Top Switch Bezel Plate & Split-Fork Rotary Axle Post (flange_h = 1.2)
                st_color(ST_LCARS_GOLD) {
                    up(base_h - 2.0)
                        linear_extrude(height = 2.0, convexity = 8)
                            difference() {
                                st_chamfer_rect_2d(console_width - 4.0, console_depth - 4.0, 6.0);
                                for (kx = [-38.1, -19.05, 0.0, 19.05])
                                    translate([kx, 0])
                                        square([14.05, 14.05], center = true);
                                translate(dial_pos)
                                    circle(r = 13.6, $fn = 44);
                            }

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h - 1.8, 4.2, 6.2, 5.8, flange_h = 1.2);
                }

                // 3. PlayStation / Vice Cyan 12-Tooth Internal Ratchet Ring around Audio Mix Wheel
                st_color(ST_WARP_CYAN)
                    translate([dial_pos[0], dial_pos[1], base_h - 2.0])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(13.5, 10.2, 12, 0.95);
            }

            // 4x Standard 14.05 x 14.05 mm Cherry MX Mechanical Switch Sockets on 19.05 mm Pitch
            // (Each surrounded 360 deg by solid vertical post walls down to Z=0!)
            for (kx = [-38.1, -19.05, 0.0, 19.05])
                translate([kx, 0, 0])
                    er_cherry_mx_socket(z_start = 3.6, plate_z = base_h);

            // Narrow 5.2 mm 45-Deg Vaulted Wire-Routing Tunnel interconnecting the 4 Switch Sockets along X
            translate([-9.5, 0, 3.6])
                rotate([0, 90, 0])
                    linear_extrude(height = 68.0, center = true, convexity = 4)
                        polygon([
                            [ 0.0, -2.6],
                            [-3.2, -2.6],
                            [-5.8,  0.0],
                            [-3.2,  2.6],
                            [ 0.0,  2.6]
                        ]);

            // Rear USB-C Wire Exit Arch on Z=0 at y = +console_depth*0.5
            translate([-9.5, console_depth * 0.35, -0.1])
                rotate([90, 0, 0])
                    linear_extrude(height = console_depth * 0.4, center = true, convexity = 4)
                        polygon([
                            [-4.0, 0.0],
                            [-4.0, 4.0],
                            [ 0.0, 8.0],
                            [ 4.0, 4.0],
                            [ 4.0, 0.0]
                        ]);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (at y = -20.0 -> solid 18 mm roof!)
            for (mx = [-28.0, 28.0])
                translate([mx, -20.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Party-Chat / Game-Audio Mix Rotary Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.0, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.7, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.2, r = 7.2, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.5, 6.0])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.1, r2 = 4.45, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.45, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([console_width * 0.5 - 1.5, 0], [rotor_pos[0] - 6.8, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([key_pitch / 19.05, console_width / 114.0, console_depth / 62.0, base_h / 18.0]), max([key_pitch / 19.05, console_width / 114.0, console_depth / 62.0, base_h / 18.0])], w = 141.7,
            d = 62.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -3.5, 110.0, 21.0], [22.5, 7.5, 53.0, 43.0], [-32.0, 7.5, 34.0, 43.0], [0.0, -11.0, 44.0, 36.0], [-44.0, 0.0, 20.0, 48.0], [44.0, 0.0, 20.0, 48.0], [-40.0, -27.0, 18.0, 4.0], [40.0, -27.0, 18.0, 4.0], [0.0, -27.0, 50.0, 4.0], [-44.5, 0.0, 21.0, 46.0], [44.5, 0.0, 21.0, 46.0], [-43.0, 0.0, 18.0, 52.0], [43.0, 0.0, 18.0, 52.0], [0.0, -4.5, 48.0, 23.0], [-41.5, 5.5, 19.0, 43.0], [41.5, 5.5, 19.0, 43.0], [22.5, 19.5, 51.0, 19.0, 14.0], [0.0, -19.5, 44.0, 19.0, 14.0], [44.5, 0.0, 21.0, 44.0, 14.0], [-32.0, 19.5, 32.0, 19.0, 14.0], [-51.0, 0.0, 8.0, 44.0, 14.0], [-41.0, -19.5, 14.0, 19.0, 14.0], [40.0, 5.5, 24.0, 39.0, 14.0], [40.5, -26.0, 15.0, 6.0, 14.0], [0.0, -12.5, 50.0, 5.0, 14.0], [-49.5, 0.0, 5.0, 50.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt23_snap_gun_cherry_mx_stream_macro_pad();

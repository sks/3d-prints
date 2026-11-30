// ============================================================================
// GT21: Karim's "Dye Pack Jammer" PS5 HDMI 2.1 & USB-C Cable Hub & SSD Bit Dock
// ============================================================================
// GTA 6 PS5 & Game Room Utility #21 (inspired by Equipment #12 Dye Pack Jammer
// & #8 Slim Jim). TV console & entertainment-center cable management bungee
// featuring 2 wide compliant jaws for 7.2 mm PS5 HDMI 2.1 / AC power cords,
// 2 compliant jaws for 4.4 mm DualSense USB-C charging cables, 4 magnetic
// 1/4-inch (6.60 mm AF) hex screwdriver bit sockets for PS5 M.2 SSD bay
// screws, and a 16-tooth rotary ECM cable-tension turret dial.
// Real-Life Hook: Organize your external M.2 NVMe game drive, HDMI 2.1 / USB-C cables, and console cleaning bits in one ventilated PS5 sidecar tower.
// Problem Solved: External SSD game drives dangle from short USB-C cables off the front of the PS5 and run hot during long gaming sessions.
// How to Use at Home: Slide your external M.2 NVMe SSD enclosure (13–17 mm thick) into the convective chimney slot, anchor 3 HDMI/USB-C cables in the compliant jaws, and park 4 controller-repair 1/4" hex bits in the magnetized base.
// What Fits: M.2 2280 NVMe external SSD enclosure (15 mm bay), 3× USB-C/HDMI cables, 4× 1/4" hex bits & 2× 8×3 mm magnets.
// Best Spot at Home: Next to PS5 Console & PC Tower
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 Cable Hub Parameters] */
// Hub width in mm
hub_width = 112.0; // [88:2:148]
// Hub depth in mm
hub_depth = 68.0; // [54:2:92]
// Hub chassis height in mm
hub_h = 20.0; // [15:1:28]
// Standard 1/4-inch hex screwdriver bit socket across-flats in mm (6.60 mm standard)
hex_bit_af = 6.60; // [6.45:0.05:6.80]
// PS5 DualSense USB-C charging cord diameter capacity in mm
usb_cord_d = 4.4; // [3.2:0.2:6.0]
// PS5 Ultra High Speed HDMI 2.1 cable diameter capacity in mm
hdmi_cord_d = 7.2; // [6.0:0.2:9.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt21_dye_pack_jammer_ps5_cable_hub_tower() {


    base_h = 6.2;
    dial_r = 18.0;
    rotor_cx = hub_width * 0.5 + dial_r + 8.0;
    bit_xs = [-16.0, 16.0];
    bit_ys = [-16.0, 16.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Fleeca ECM PS5 Cable Bungee Block, 2x HDMI 2.1 Jaws, 2x USB-C Jaws, 4x Hex Bit Sockets & 16T Hub
        difference() {
            union() {
                // 1. Matte Charcoal Heatsink-Finned PS5 Cable Management Hub Chassis
                st_color(ST_HULL_DARK)
                    linear_extrude(height = hub_h, convexity = 8)
                        st_chamfer_rect_2d(hub_width, hub_depth, 8.0);

                // 2. Fleeca Emerald ECM Signal Strips & Cable-Channel Marker Bars
                st_color(ST_BORG_GREEN)
                    translate([0, 0, hub_h - 0.2])
                        linear_extrude(height = 1.4)
                            for (cx = [-40.0, -24.0, 24.0, 40.0])
                                translate([cx, 14.0])
                                st_lcars_pill_2d(5.0, 16.0);

                // 3. Leonida Gold 16-Tooth ECM Turret Ratchet & Split-Fork Axle Post (flange_h = 0!)
                st_color(ST_LCARS_GOLD) {
                    up(hub_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, 16, 0.85);

                    st_rotary_axle_post(hub_h, 4.4, 7.0, 5.6, flange_h = 0.0);
                }
            }

            // Outer Left & Right Channels: Wide Compliant Jaws for PS5 HDMI 2.1 / Power Cords (7.2 mm, z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = hub_h + 4.0, convexity = 6)
                    for (cx = [-40.0, 40.0])
                        translate([cx, 0])
                        st_pass_through_cable_jaw_2d(hub_depth, hdmi_cord_d, 0.78);

            // Inner Left & Right Channels: Compliant Jaws for DualSense USB-C Charging Cords (4.4 mm, z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = hub_h + 4.0, convexity = 6)
                    for (cx = [-24.0, 24.0])
                        translate([cx, 0])
                        st_pass_through_cable_jaw_2d(hub_depth, usb_cord_d, 0.78);

            // 4x Top 1/4-Inch (6.60 mm AF) Hex Screwdriver Bit Sockets for PS5 M.2 SSD Cover Screws (z >= 6.2 mm!)
            translate([0, 0, base_h])
                linear_extrude(height = hub_h + 6.0)
                    for (bx = bit_xs)
                        for (by = bit_ys)
                            translate([bx, by])
                            st_hex_2d(hex_bit_af);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-16.0, 16.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 16-Tooth Rotary ECM Cable-Lock & Frequency Scrambler Ring (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        cylinder(h = 5.2, r = dial_r, $fn = 64);
                        up(5.0)
                            cylinder(h = 2.4, r1 = 11.0, r2 = 8.0, $fn = 48);
                    }

                    st_color(ST_WARP_CYAN)
                        translate([0, dial_r - 5.5, 5.0])
                            linear_extrude(height = 1.6)
                                st_delta_2d(8.0, 10.0, 0.5);
                }

                st_rotary_ratchet_socket(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 7.4
                );
            }

            st_color(ST_LCARS_AMBER)
                st_rotary_ratchet_nubs(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([hub_width * 0.5 - 1.5, 0], [rotor_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hub_width / 112.0, hub_depth / 68.0, hub_h / 20.0, hex_bit_af / 6.60, usb_cord_d / 4.4, hdmi_cord_d / 7.2]), max([hub_width / 112.0, hub_depth / 68.0, hub_h / 20.0, hex_bit_af / 6.60, usb_cord_d / 4.4, hdmi_cord_d / 7.2])], w = 156.0,
            d = 68.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -19.0, 94.0, 26.0], [0.0, 19.0, 94.0, 26.0], [-38.0, 0.0, 32.0, 50.0], [38.0, 0.0, 32.0, 50.0], [0.0, 0.0, 20.0, 64.0], [0.0, -17.5, 100.0, 23.0], [0.0, 17.5, 100.0, 23.0], [0.0, -16.5, 104.0, 21.0], [0.0, 16.5, 104.0, 21.0], [0.0, -18.0, 24.0, 28.0], [0.0, 18.0, 24.0, 28.0], [-34.0, -17.5, 28.0, 27.0], [34.0, -17.5, 28.0, 27.0], [-34.0, 17.5, 28.0, 27.0], [34.0, 17.5, 28.0, 27.0], [0.0, 0.0, 20.0, 64.0, 18.0], [-51.0, 0.0, 6.0, 50.0, 18.0], [51.0, 0.0, 6.0, 50.0, 18.0], [-31.0, 15.0, 6.0, 34.0, 18.0], [31.0, 15.0, 6.0, 34.0, 18.0], [0.0, -26.5, 40.0, 11.0, 18.0], [0.0, 26.5, 40.0, 11.0, 18.0], [0.0, 8.5, 40.0, 5.0, 18.0], [0.0, -8.5, 36.0, 5.0, 18.0], [-31.5, -26.5, 7.0, 11.0, 18.0], [31.5, -26.5, 7.0, 11.0, 14.0], [-41.5, 0.0, 11.0, 64.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt21_dye_pack_jammer_ps5_cable_hub_tower();

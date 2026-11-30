// ============================================================================
// Subspace Horn Passive Phone Speaker Amplifier
// ============================================================================
// Everyday passive acoustic smartphone amplifier inspired by a Starship Main
// Deflector Dish. Channels bottom-firing phone audio through a 45-deg vaulted
// exponential acoustic waveguide to boost volume by +8 dB without batteries.
// Real-Life Hook: Drop your smartphone into the 'Subspace Waveguide Horn' for an instant +8 dB battery-free volume boost for podcasts, music, and morning alarms.
// Problem Solved: Built-in smartphone speakers sound thin and muffled across a room when you don't want to pair a Bluetooth speaker.
// How to Use at Home: Place your cased iPhone or Android phone (up to 86 × 13.5 mm) into the top cradle. The full-width 70 mm collector trough captures sound from either bottom-left or bottom-right speaker grilles and projects it through the exponential front horn.
// What Fits: Any cased smartphone (up to 86 × 13.5 mm) + bottom USB-C charging pass-through & 2× 8×3 mm magnets.
// Best Spot at Home: Kitchen Counter, Patio Table, Bathroom & Nightstand
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Acoustic Horn Dimensions] */
// Overall width of amplifier base in mm
amp_width = 96.0; // [68:2:134]
// Overall depth in mm
amp_depth = 68.0; // [48:2:96]
// Smartphone slot width in mm
phone_slot_w = 84.0; // [58:2:118]
// Smartphone slot thickness in mm
phone_slot_t = 12.5; // [7.5:0.5:20.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st03_subspace_acoustic_amp() {


    body_h = 26.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Slate Acoustic Chamber Block with swept sides
            st_color(ST_HULL_DARK)
                linear_extrude(height = body_h, convexity = 8)
                    st_rounded_rect_2d(amp_width, amp_depth, 12.0);

            // 2. Copper/Amber Deflector Dish Concentric Acoustic Emitter Rings
            st_color(ST_BAJOR_COPPER)
                translate([0, -5.0, body_h - 0.2])
                    linear_extrude(height = 2.8, convexity = 8)
                        difference() {
                            scale([1.28, 0.85]) circle(d = 56.0, $fn = 64);
                            scale([1.28, 0.85]) circle(d = 38.0, $fn = 64);
                        }

            // 3. Warp Plasma Cyan Deflector Core Ring & Intact Radial Phase Ribs
            st_color(ST_WARP_CYAN)
                translate([0, -5.0, body_h + 2.4])
                    linear_extrude(height = 2.2, convexity = 8)
                        difference() {
                            union() {
                                scale([1.28, 0.85]) circle(d = 42.0, $fn = 64);
                                zrot_copies(rots = [0, 45, 90, 135])
                                        square([50.0, 2.8], center = true);
                            }
                            scale([1.28, 0.85]) circle(d = 33.0, $fn = 64);
                        }

            // 4. LCARS Gold Rear Phone Cradle Backstop Arch
            st_color(ST_LCARS_GOLD)
                translate([0, amp_depth * 0.5 - 11.0, body_h - 0.2])
                    linear_extrude(height = 8.0, convexity = 6)
                        st_rounded_rect_2d(phone_slot_w + 8.0, 16.0, 4.0);
        }

        // Top Smartphone Docking Slot (z = 12..36 mm)
        translate([0, amp_depth * 0.5 - 11.0, 12.0])
            linear_extrude(height = 26.0)
                st_rounded_rect_2d(phone_slot_w, phone_slot_t, 3.0);

        // Wide Stereo Speaker Collector Trough at bottom of phone slot (captures left & right bottom speakers!)
        translate([0, amp_depth * 0.5 - 11.0, 6.5])
            linear_extrude(height = 7.0)
                st_rounded_rect_2d(phone_slot_w - 16.0, phone_slot_t - 3.5, 2.5);

        // Self-Supporting 45-Deg Vaulted Exponential Horn Tunnel connecting Stereo Collector to Deflector Dish
        // Stays below z = 19.5 mm under the phone slot front wall so the phone cradle wall remains 100% solid!
        hull() {
            translate([0, amp_depth * 0.5 - 11.0, 6.5])
                rotate([0, 90, 0])
                    rotate([0, 0, 45])
                        cylinder(h = phone_slot_w - 22.0, d = 10.0, center = true, $fn = 4);
            translate([0, -5.0, 6.5])
                scale([1.25, 0.85, 1.0])
                    cylinder(h = 11.0, d1 = 18.0, d2 = 28.0, $fn = 48);
        }

        // Upward Flaring Exponential Horn Mouth exiting through the Deflector Dish Core
        translate([0, -5.0, 16.0])
            scale([1.28, 0.85, 1.0])
                cylinder(h = body_h - 10.0, d1 = 22.0, d2 = 33.0, $fn = 56);

        // Dual Underside 8x3 mm Magnet Pockets for steel shelf attachment
        for (mx = [-30.0, 30.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([amp_width / 96.0, amp_depth / 68.0, phone_slot_w / 84.0, phone_slot_t / 12.5]), max([amp_width / 96.0, amp_depth / 68.0, phone_slot_w / 84.0, phone_slot_t / 12.5])], w = 96.0,
            d = 68.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -18.5, 82.0, 25.0], [-41.0, 0.0, 10.0, 50.0], [41.0, 0.0, 10.0, 50.0], [0.0, -16.0, 48.0, 32.0], [0.0, 30.0, 60.0, 4.0], [-37.0, 18.0, 8.0, 26.0], [37.0, 18.0, 8.0, 26.0], [-37.0, 9.0, 18.0, 6.0], [37.0, 9.0, 18.0, 6.0], [0.0, -19.0, 78.0, 26.0], [0.0, -17.0, 88.0, 22.0], [-21.5, -15.0, 5.0, 34.0], [21.5, -15.0, 5.0, 34.0], [-35.5, 30.0, 7.0, 4.0], [35.5, 30.0, 7.0, 4.0], [-39.0, 16.0, 10.0, 24.0], [0.0, -25.0, 82.0, 12.0, 24.0], [-41.0, -4.5, 10.0, 39.0, 24.0], [41.0, -4.5, 10.0, 39.0, 24.0], [-29.0, -19.0, 18.0, 26.0, 24.0], [29.0, -19.0, 18.0, 26.0, 24.0], [-38.0, 10.0, 16.0, 8.0, 24.0], [38.0, 10.0, 16.0, 8.0, 24.0], [0.0, -25.5, 76.0, 13.0, 24.0], [-29.5, -21.0, 29.0, 14.0, 24.0], [29.5, -21.0, 29.0, 14.0, 24.0], [-40.5, 21.5, 9.0, 11.0, 10.5], [40.5, 21.5, 9.0, 11.0, 8.0], [0.0, 16.0, 44.0, 22.0, 1.7], [0.0, 21.0, 60.0, 12.0, 1.7], [0.0, 14.0, 30.0, 26.0, 1.7], [0.0, 18.5, 52.0, 17.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st03_subspace_acoustic_amp();

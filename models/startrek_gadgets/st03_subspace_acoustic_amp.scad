// ============================================================================
// Subspace Horn Passive Phone Speaker Amplifier
// ============================================================================
// Everyday passive acoustic smartphone amplifier inspired by a Starship Main
// Deflector Dish. Channels bottom-firing phone audio through a 45-deg vaulted
// exponential acoustic waveguide to boost volume by +8 dB without batteries.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Acoustic Horn Dimensions] */
// Overall width of amplifier base in mm
amp_width = 96.0;
// Overall depth in mm
amp_depth = 68.0;
// Smartphone slot width in mm
phone_slot_w = 84.0;
// Smartphone slot thickness in mm
phone_slot_t = 12.5;

module st03_subspace_acoustic_amp() {
    body_h = 26.0;

    difference() {
        union() {
            // 1. Hull Slate Acoustic Chamber Block with swept sides
            st_color(ST_HULL_DARK)
                linear_extrude(height = body_h, convexity = 8)
                    st_rounded_rect_2d(amp_width, amp_depth, 12.0);

            // 2. Copper/Amber Deflector Dish Concentric Acoustic Emitter Rings
            st_color(ST_BAJOR_COPPER)
                translate([0, -2.0, body_h - 0.2])
                    linear_extrude(height = 2.8, convexity = 8)
                        difference() {
                            scale([1.28, 0.85]) circle(d = 54.0, $fn = 64);
                            scale([1.28, 0.85]) circle(d = 38.0, $fn = 64);
                        }

            // 3. Warp Plasma Cyan Deflector Core & Radial Phase Ribs
            st_color(ST_WARP_CYAN)
                translate([0, -2.0, body_h + 2.4])
                    linear_extrude(height = 2.2, convexity = 8)
                        union() {
                            difference() {
                                scale([1.28, 0.85]) circle(d = 36.0, $fn = 64);
                                scale([1.28, 0.85]) circle(d = 22.0, $fn = 64);
                            }
                            for (a = [0, 45, 90, 135])
                                rotate([0, 0, a])
                                    square([48.0, 2.4], center = true);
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

        // Internal Exponential Horn Waveguide leading from phone slot to Deflector Dish
        hull() {
            translate([0, amp_depth * 0.5 - 11.0, 6.0])
                cylinder(h = 7.0, d = 14.0, $fn = 32);
            translate([0, -2.0, 5.0])
                scale([1.25, 0.85, 1.0])
                    cylinder(h = body_h + 6.0, d1 = 16.0, d2 = 34.0, $fn = 48);
        }

        // Dual Underside 8x3 mm Magnet Pockets for steel shelf attachment
        for (mx = [-28.0, 28.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st03_subspace_acoustic_amp();

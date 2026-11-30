// ============================================================================
// ECB06: Bulkhead Under-Desk Laptop Dock (Matched Left & Right Pair)
// ============================================================================
// Purpose: J-profile cantilevered under-desk laptop dock rail pair (each
//   bracket 45.0 mm W x 245.0 mm D x 42.0 mm H) with triangular Warren-truss
//   side cutouts (3.5 mm strut width) for high torsional stiffness. Features a
//   28.0 mm vertical laptop slot x 235.0 mm depth closed by a 12.0 mm rear
//   backstop wall, a 45.0 x 245.0 x 4.0 mm top mounting flange with 4x 4.5 mm
//   countersunk screw holes (65.0 mm pitch), a 32.0 mm lower support lip with
//   a 1.5 mm deep felt anti-scratch recess (28 x 225 mm) and 5.0 mm x
//   45-degree front entry bevel, an outward 12.4 mm WS2812B WLED edge-glow
//   channel with 0.8 mm translucent Warren-truss diffuser windows, and a rear
//   backstop KW12-3 microswitch / IR laptop-docked sensor pocket for automatic
//   MQTT KVM switching. Printed side-on Z = 0 with zero overhangs.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Free up 100% of your desk surface by sliding your work laptop into under-desk Warren-truss bulkhead rails that automatically wake your monitor KVM switch.
// Problem Solved: A closed work laptop connected to external monitors still eats up prime desk real estate next to your keyboard and mouse.
// How to Use at Home: Mount the matched Left and Right J-brackets under your desktop spaced to your MacBook or ThinkPad width, line the lower lips with 1.5 mm felt tape, and wire a KW12-3 microswitch into the rear backstop. Slide your laptop in—the microswitch detects it and can trigger Home Assistant to switch your monitor input.
// What Fits: Any 13"–16" laptop (up to 28 mm thick), 1.5 mm felt pads, KW12-3 roller microswitch & 8× wood screws.
// Best Spot at Home: Underside of Home Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Laptop Dock Bracket Dimensions] */
// Bracket width / top mounting flange span (mm)
brkt_w = 38.0;      // [32:1:55]
// Bracket total depth (mm)
brkt_d = 245.0;     // [210:5:250]
// Bracket total vertical height (mm)
brkt_h = 37.5;      // [34:0.5:52]
// Top mounting flange thickness (mm)
flange_t = 3.2;     // [2.6:0.2:6.0]
// Internal laptop vertical clearance slot (mm)
slot_h = 28.0;      // [22:1:34]
// Lower support lip width (mm)
lip_w = 28.0;       // [24:1:40]
// Rear backstop wall thickness (mm)
backstop_d = 8.0;   // [6:1:16]
// Screw hole pitch along top flange (mm)
screw_pitch = 65.0; // [50:5:75]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
spine_t = 5.2; // Slim Arachne side spine wall on Z = 0
eff_brkt_h = max(brkt_h, flange_t + slot_h + 4.5);
lip_t = eff_brkt_h - flange_t - slot_h; // 6.3 mm lower support lip thickness (stiff & lightweight)

// Single J-profile bracket oriented flat on its outer spine wall on Z = 0
// X = depth [-brkt_d/2 .. +brkt_d/2] (245.0 mm)
// Y = height [-eff_brkt_h/2 .. +eff_brkt_h/2] (42.0 mm: top flange at +Y, lower lip at -Y)
// Z = width [0 .. brkt_w] (45.0 mm: outer spine on Z = 0)
module ecb06_single_j_bracket() {
    y_top = eff_brkt_h * 0.5;
    y_bot = -eff_brkt_h * 0.5;
    x_front = -brkt_d * 0.5;
    x_rear = brkt_d * 0.5;

    difference() {
        union() {
            // Color 1: Dark Hull J-Profile Cantilevered Rail & Warren-Truss Spine
            st_color(ST_HULL_DARK) {
                // 1. Side Spine Web on Z = 0 (245 x 42 x 7.5 mm)
                linear_extrude(height = spine_t, convexity = 6)
                    st_chamfer_rect_2d(brkt_d, eff_brkt_h, 3.0);

                // 2. Top Mounting Flange (45.0 mm tall in Z x 245.0 mm in X x 4.0 mm thick in Y)
                translate([0, y_top - flange_t * 0.5, brkt_w * 0.5])
                    cube([brkt_d - 6.0, flange_t, brkt_w], center = true);

                // 3. Lower Support Lip (lip_w tall in Z x brkt_d in X x lip_t thick in Y)
                //    with 3.0 mm x 45-deg front entry bevel at x_front (strictly non-self-intersecting!)
                translate([0, y_bot + lip_t * 0.5, 0])
                    linear_extrude(height = lip_w, convexity = 6)
                        polygon([
                            [x_front + 3.0, -lip_t * 0.5],
                            [x_rear - 3.0,  -lip_t * 0.5],
                            [x_rear - 3.0,   lip_t * 0.5],
                            [x_front + 3.0,  lip_t * 0.5],
                            [x_front,        lip_t * 0.5 - 3.0],
                            [x_front,       -lip_t * 0.5 + 1.5]
                        ]);

                // 4. Rear Backstop Wall (12.0 mm thick at x_rear closing the 235 mm laptop slot)
                translate([x_rear - backstop_d * 0.5 - 1.5, 0, lip_w * 0.5])
                    cube([backstop_d, eff_brkt_h - 2.0, lip_w], center = true);
            }

            // Color 2: LCARS Gold Warren-Truss Perimeter Frame & Rear Bulkhead Trim
            st_color(ST_LCARS_GOLD)
                translate([0, 0, spine_t - 0.2])
                    linear_extrude(height = 1.0, convexity = 6)
                        difference() {
                            st_chamfer_rect_2d(brkt_d - 8.0, eff_brkt_h - 2 * flange_t - 4.0, 2.0);
                            st_chamfer_rect_2d(brkt_d - 14.0, eff_brkt_h - 2 * flange_t - 10.0, 1.0);
                        }

            // Color 3: Operations Amber Top Flange Alignment Chevrons
            st_color(ST_LCARS_AMBER)
                translate([0, 0, brkt_w - 0.2])
                    linear_extrude(height = 0.8, convexity = 6)
                        for (ix = [-1, 0, 1])
                            translate([ix * screw_pitch, y_top - flange_t * 0.5])
                            st_lcars_pill_2d(24.0, 2.4);

            // Color 4: Warp Cyan Lower Support Lip Telemetry Strip
            st_color(ST_WARP_CYAN)
                translate([-6.0, y_bot + lip_t * 0.5, lip_w - 0.2])
                    linear_extrude(height = 0.8, convexity = 6)
                        st_lcars_pill_2d(180.0, 3.6);

            // Color 5: Translucent Diffuser White (0.8 mm) Backlit Warren-Truss WLED Edge-Glow Windows
            st_color(ER_DIFFUSER_WHITE)
                for (i = [-2 : 1]) {
                    tx = (i + 0.5) * 32.0 - 4.0;
                    translate([tx, -1.0, 2.4])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 4)
                            offset(r = 1.0) offset(r = -1.0)
                                polygon([[-9.5, -6.5], [9.5, -6.5], [0.0, 7.0]]);
                }
        }

        // 0. Rear Backstop KW12-3 Roller Microswitch / IR Obstacle Sensor Pocket (20.0 mm Y x 6.5 mm X x 10.5 mm Z)
        //    so docking the laptop triggers ESPHome/MQTT KVM switching & WLED status lighting!
        translate([x_rear - backstop_d - 0.5, -2.0, spine_t + 10.0])
            cube([6.5, 20.0, 10.5], center = true);

        // 1. Triangular Warren-Truss Side Cutouts (3.5 mm strut width) in Spine Web (z = 2.8 .. spine_t+2)
        //    leaving z = 0..2.8 mm solid on the bed for isogrid lightweighting + maximum structural rigidity!
        for (i = [-3 : 2]) {
            tx = (i + 0.5) * 32.0 - 4.0;
            // Upward triangle pocket
            translate([tx, -1.0, 2.8])
                linear_extrude(height = spine_t)
                    offset(r = 1.2) offset(r = -1.2)
                        polygon([[-11.0, -7.5], [11.0, -7.5], [0.0, 8.5]]);
            // Downward alternating Warren-truss triangle pocket
            translate([tx + 16.0, -1.0, 2.8])
                linear_extrude(height = spine_t)
                    offset(r = 1.2) offset(r = -1.2)
                        polygon([[-11.0, 8.5], [11.0, 8.5], [0.0, -7.5]]);
        }

        // 2. Lower Support Lip Felt/Silicone Anti-Scratch Recess (1.5 mm deep, 22 mm Z x 225 mm X)
        //    with 45-deg self-supporting lower/upper Z edges
        translate([-6.0, y_bot + lip_t, spine_t + (lip_w - spine_t) * 0.5])
            hull() {
                cube([225.0, 0.1, lip_w - spine_t - 2.0], center = true);
                translate([0, -1.5, 0])
                    cube([222.0, 0.1, lip_w - spine_t - 5.0], center = true);
            }

        // 3. 4x 4.5 mm Countersunk Screw Holes (65.0 mm pitch) through 4.0 mm Top Mounting Flange
        //    using 45-deg teardrop bores so horizontal holes print 100% round without supports
        for (ix = [-1.5, -0.5, 0.5, 1.5]) {
            hx = ix * screw_pitch;
            translate([hx, y_top - flange_t * 0.5, spine_t + (brkt_w - spine_t) * 0.55]) {
                rotate([0, 0, 180])
                    fdm_teardrop_bore_y(len = flange_t + 2.0, d = 4.5);
                // 8.5 mm countersink facing the laptop slot (-Y)
                translate([0, -flange_t * 0.5 - eps, 0])
                    rotate([-90, 0, 0])
                        cylinder(h = 2.0, d1 = 8.5, d2 = 4.5, $fn = 24);
            }
        }
    }
}

module ecb06_bulkhead_under_desk_laptop_dock() {




    y_sep = eff_brkt_h * 0.5 + 6.25;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // Left & Right matched pair on Z = 0
        translate([0, -y_sep, 0])
            ecb06_single_j_bracket();
        translate([0, y_sep, 0])
            mirror([0, 1, 0])
                ecb06_single_j_bracket();

        // Breakaway print sprues joining the matched pair on Z = 0
        st_color(ST_HULL_DARK)
            for (sx = [-80.0, 0.0, 80.0])
                st_breakaway_sprue(
                    [sx, -y_sep + eff_brkt_h * 0.5 - 1.5],
                    [sx,  y_sep - eff_brkt_h * 0.5 + 1.5],
                    w = 2.4,
                    h = 0.8
                );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([brkt_w / 38.0, brkt_d / 245.0, brkt_h / 37.5, flange_t / 3.2, slot_h / 28.0, lip_w / 28.0, backstop_d / 8.0, screw_pitch / 65.0]), max([brkt_w / 38.0, brkt_d / 245.0, brkt_h / 37.5, flange_t / 3.2, slot_h / 28.0, lip_w / 28.0, backstop_d / 8.0, screw_pitch / 65.0])], w = 246.0,
            d = 88.0,
            h = 1.7,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -25.0, 238.0, 34.0], [0.0, 25.0, 238.0, 34.0], [0.0, -25.0, 242.0, 28.0], [0.0, 25.0, 242.0, 28.0], [-0.5, -25.5, 241.0, 31.0], [-0.5, 25.5, 241.0, 31.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb06_bulkhead_under_desk_laptop_dock();


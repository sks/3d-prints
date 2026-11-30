// ============================================================================
// ECB09: Wall-Mounted LCARS Tablet / Telemetry Frame (Split-Bed Nested Plate)
// ============================================================================
// Purpose: Center-wall Starfleet LCARS telemetry display frame for a 10-11"
//   tablet (assembled envelope 296.0 mm W x 215.0 mm H x 14.5 mm D), split
//   vertically at X = 148.0 mm into two 148.0 x 215.0 x 14.5 mm halves with
//   interlocking 8.0 x 4.0 mm dovetail alignment keys along the top and bottom
//   rails, plus a friction-fit right slide-in slot end cap. Features an
//   asymmetric 34.0 mm left LCARS sidebar with 0.6 mm multi-color telemetry
//   blocks, 16.0 mm top/bottom rails, 12.0 mm right edge, 251.0 x 176.0 x
//   8.8 mm internal tablet pocket with 45-deg self-supporting 3.5 mm front
//   screen-retention lip, open 9.2 mm right slide-in slot, internal 6.0 x
//   4.0 mm USB-C ribbon channel, rear perimeter 12.4 mm WS2812B WLED ambilight
//   halo channels, front 0.8 mm translucent sidebar status windows, front
//   LD2410C mmWave human-presence (12.2 mm) & VEML7700 ambient-light (5.2 mm)
//   sensor apertures, and 2x blind rear keyhole mounts. Nested on a single
//   256 x 256 mm build plate via breakaway sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Sciences Blue (#0284c7), Warp Cyan (#22d3ee),
//   and Diffuser White (#f8fafc).
// Real-Life Hook: Mount a 10"–11" iPad or Android tablet on your wall inside a Starfleet LCARS telemetry bezel that auto-wakes when you walk into the room.
// Problem Solved: Smart-home dashboard tablets look awkward stuck to the wall with bare Velcro, and leaving the screen on 24/7 burns out the display.
// How to Use at Home: Print both nested halves on a single 256×256 mm build plate, lock them together around your tablet with the precision dovetail keys, and hang the frame on two wall screws. Wire an LD2410C mmWave human-presence sensor and VEML7700 light sensor behind the left LCARS sidebar so the screen wakes only when you are present.
// What Fits: 10"–11" iPad / Android tablet (251 × 176 × 8.8 mm pocket), USB-C right-angle cable, LD2410C & VEML7700 sensors.
// Best Spot at Home: Hallway Smart-Home Wall, Office Entryway & Kitchen Wall
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Telemetry Frame Dimensions] */
// Assembled frame total width (mm)
frame_w = 296.0;   // [260:4:310]
// Assembled frame total height (mm)
frame_h = 215.0;   // [190:2:230]
// Frame thickness / depth (mm)
frame_d = 12.6;    // [11.6:0.2:18.0]
// Internal tablet pocket width (mm)
pkt_w = 251.0;     // [220:2:265]
// Internal tablet pocket height (mm)
pkt_h = 176.0;     // [155:2:190]
// Internal tablet pocket depth (mm)
pkt_d = 8.8;       // [7.5:0.2:11.0]
// Front screen-retention lip overhang (mm)
lip_w = 3.5;       // [2.5:0.5:5.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
half_w = frame_w * 0.5; // 148.0 mm per half
// Pocket X center in assembled frame: 34.0 mm left sidebar, 12.0 mm right edge -> offset = +11.0 mm
pkt_cx = 11.0;

// 2D interlocking 8.0 x 4.0 mm dovetail alignment key at split seam X = 0
module ecb09_dovetail_key_2d(clearance = 0.0) {
    offset(delta = -clearance)
        polygon([
            [-1.0, -3.0],
            [ 4.0, -4.2],
            [ 4.0,  4.2],
            [-1.0,  3.0]
        ]);
}

// Full assembled 296 x 215 x 12.6 mm frame in centered coordinates (split plane at X = 0)
module ecb09_assembled_frame() {
    z_pkt_bot = 2.0;
    z_pkt_top = z_pkt_bot + pkt_d; // 10.8 mm (leaving 1.8 mm front retention bezel)

    difference() {
        union() {
            // Color 1: Dark Hull Asymmetric LCARS Telemetry Frame Body
            st_color(ST_HULL_DARK)
                linear_extrude(height = frame_d, convexity = 8)
                    st_chamfer_rect_2d(frame_w, frame_h, 6.0);

            // Color 2: LCARS Gold Left 34 mm Sidebar Swept Elbows & Top/Bottom Rail Headers (0.6 mm relief)
            st_color(ST_LCARS_GOLD)
                translate([0, 0, frame_d - 0.6])
                    linear_extrude(height = 1.2, convexity = 8)
                        union() {
                            // Top-left & Bottom-left LCARS sidebar pillars
                            for (sy = [-1, 1])
                                translate([-frame_w * 0.5 + 17.0, sy * 64.0])
                                    st_rounded_rect_2d(24.0, 56.0, 4.0);
                            // Top & bottom rail telemetry bars
                            for (sy = [-1, 1])
                                translate([-32.0, sy * (frame_h * 0.5 - 8.0)])
                                    st_lcars_pill_2d(140.0, 7.5);
                        }

            // Color 3: Operations Amber Left Sidebar Command Pads & Right Rail Pips
            st_color(ST_LCARS_AMBER)
                translate([0, 0, frame_d - 0.6])
                    linear_extrude(height = 1.2, convexity = 8)
                        union() {
                            for (ry = [-22.0, 0.0, 22.0])
                                translate([-frame_w * 0.5 + 17.0, ry])
                                    st_lcars_pill_2d(24.0, 14.0);
                            for (sy = [-1, 1])
                                translate([76.0, sy * (frame_h * 0.5 - 8.0)])
                                    st_lcars_pill_2d(54.0, 7.5);
                        }

            // Color 4: Sciences Blue & Warp Cyan Telemetry Accents
            st_color(ST_SCI_BLUE)
                translate([118.0, 0, frame_d - 0.6])
                    linear_extrude(height = 1.2, convexity = 6)
                        for (sy = [-1, 1])
                            translate([0, sy * (frame_h * 0.5 - 8.0)])
                                st_lcars_pill_2d(22.0, 7.5);

            st_color(ST_WARP_CYAN)
                translate([-frame_w * 0.5 + 17.0, 0, frame_d - 0.6])
                    linear_extrude(height = 1.2, convexity = 6)
                        st_delta_2d(w = 12.0, h = 16.0);

            // Color 5: Translucent Diffuser White (0.8 mm) WLED Sidebar Telemetry Windows & Ambilight Bezel Bars
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, frame_d - 0.6])
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        union() {
                            for (sy = [-64.0, 64.0])
                                translate([-frame_w * 0.5 + 17.0, sy])
                                    st_lcars_pill_2d(14.0, 28.0);
                            for (sy = [-1, 1])
                                translate([22.0, sy * (frame_h * 0.5 - 8.0)])
                                    st_lcars_pill_2d(40.0, 4.2);
                        }
        }

        // 0. Front LD2410C / AM312 mmWave Human-Presence Sensor Aperture (8.0 mm through-bore) & VEML7700 Light Sensor Bore (5.2 mm)
        //    in Left 34 mm LCARS Sidebar (centered on the y = +/-22.0 mm command pads so no floating remnants occur!)
        translate([-frame_w * 0.5 + 17.0, 22.0, z_pkt_bot])
            fdm_poly_cylinder(h = frame_d + 2.0, d = 8.0, n = 24);
        translate([-frame_w * 0.5 + 17.0, -22.0, z_pkt_bot])
            fdm_poly_cylinder(h = frame_d + 2.0, d = 5.2, n = 20);

        // 1. Front Screen Window (pkt_w - 2*lip_w = 244.0 x 169.0 mm)
        translate([pkt_cx, 0, z_pkt_bot])
            linear_extrude(height = frame_d + 2.0)
                st_rounded_rect_2d(pkt_w - 2 * lip_w, pkt_h - 2 * lip_w, 3.0);

        // 2. Internal Tablet Pocket (251.0 x 176.0 x 8.8 mm) with 45-deg self-supporting upper transition
        //    into the 3.5 mm front screen-retention lip so zero internal supports are required!
        translate([pkt_cx, 0, z_pkt_bot])
            linear_extrude(height = pkt_d - lip_w + 0.1)
                st_rounded_rect_2d(pkt_w, pkt_h, 4.0);
        hull() {
            translate([pkt_cx, 0, z_pkt_top - lip_w])
                linear_extrude(height = 0.1)
                    st_rounded_rect_2d(pkt_w, pkt_h, 4.0);
            translate([pkt_cx, 0, z_pkt_top])
                linear_extrude(height = 0.1)
                    st_rounded_rect_2d(pkt_w - 2 * lip_w, pkt_h - 2 * lip_w, 3.0);
        }

        // 3. Open Back Weight-Reduction Window (leaves a 10.0 mm rear retention shelf around the tablet pocket)
        translate([pkt_cx, 0, -eps])
            linear_extrude(height = z_pkt_bot + 1.0)
                st_rounded_rect_2d(pkt_w - 20.0, pkt_h - 20.0, 4.0);

        // 4. Right-Edge Side Slide-In Slot (9.2 mm tall x 176.0 mm wide, with 45-deg self-supporting upper lip bevel)
        translate([frame_w * 0.5 - 8.0, 0, z_pkt_bot])
            linear_extrude(height = pkt_d - lip_w + 0.1)
                square([20.0, pkt_h], center = true);
        hull() {
            translate([frame_w * 0.5 - 8.0, 0, z_pkt_top - lip_w])
                linear_extrude(height = 0.1)
                    square([20.0, pkt_h], center = true);
            translate([frame_w * 0.5 - 8.0, 0, z_pkt_top])
                linear_extrude(height = 0.1)
                    square([20.0, pkt_h - 2 * lip_w], center = true);
        }

        // 5. Internal 6.0 x 4.0 mm (45-deg gabled) USB-C Ribbon Cable Channel inside Left 34 mm Sidebar
        translate([-frame_w * 0.5 + 17.0, 0, z_pkt_bot])
            rotate([90, 0, 0])
                linear_extrude(height = frame_h - 36.0, center = true, convexity = 4)
                    polygon([
                        [-3.0, 0.0],
                        [-3.0, 2.5],
                        [ 0.0, 5.5],
                        [ 3.0, 2.5],
                        [ 3.0, 0.0]
                    ]);
        // Cable entry pass-through from tablet pocket into left USB-C ribbon channel
        translate([-frame_w * 0.5 + 28.0, 0, z_pkt_bot])
            rotate([90, 0, 90])
                linear_extrude(height = 24.0, center = true, convexity = 4)
                    polygon([
                        [-6.0, 0.0],
                        [-6.0, 3.0],
                        [ 0.0, 7.0],
                        [ 6.0, 3.0],
                        [ 6.0, 0.0]
                    ]);

        // 6. 2x Blind Rear Keyhole Slots (9.0 mm entry -> 4.8 mm slot) on Top Rail (Y = +frame_h*0.5 - 12.5)
        for (kx = [-85.0, 75.0])
            translate([kx, frame_h * 0.5 - 14.0, 0])
                er_keyhole_thru(total_h = frame_d, head_d = 9.0, shaft_d = 4.8, slot_len = 6.5);
    }
}

// Left Half (148.0 x 215.0 x 14.5 mm) with male 8.0 x 4.0 mm dovetail alignment keys on top & bottom rails
module ecb09_left_half() {
    union() {
        intersection() {
            translate([half_w * 0.5, 0, 0])
                ecb09_assembled_frame();
            translate([0, 0, frame_d * 0.5])
                cube([half_w, frame_h + 4.0, frame_d + 4.0], center = true);
        }
        // Male 8.0 x 4.0 mm dovetail keys on top and bottom rails at X = +half_w*0.5
        st_color(ST_HULL_DARK)
            linear_extrude(height = frame_d - 2.0, convexity = 4)
                for (sy = [-1, 1])
                    translate([half_w * 0.5 - eps, sy * (frame_h * 0.5 - 8.0)])
                        ecb09_dovetail_key_2d(clearance = 0.15);
    }
}

// Right Half (148.0 x 215.0 x 14.5 mm) with female 8.0 x 4.0 mm dovetail sockets on top & bottom rails
module ecb09_right_half() {
    difference() {
        intersection() {
            translate([-half_w * 0.5, 0, 0])
                ecb09_assembled_frame();
            translate([0, 0, frame_d * 0.5])
                cube([half_w, frame_h + 4.0, frame_d + 4.0], center = true);
        }
        // Female 8.0 x 4.0 mm dovetail sockets on top and bottom rails at X = -half_w*0.5
        translate([0, 0, -eps])
            linear_extrude(height = frame_d + 2 * eps, convexity = 4)
                for (sy = [-1, 1])
                    translate([-half_w * 0.5 - eps, sy * (frame_h * 0.5 - 8.0)])
                    ecb09_dovetail_key_2d(clearance = -0.15);
    }
}

// Friction-Fit Right End Cap closing the side slide-in slot
module ecb09_slide_end_cap() {
    cap_len = 140.0;
    difference() {
        union() {
            st_color(ST_HULL_DARK)
                linear_extrude(height = 3.8, convexity = 6)
                    st_rounded_rect_2d(13.0, cap_len, 2.5);
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 3.6])
                    linear_extrude(height = 1.0, convexity = 6)
                        st_lcars_pill_2d(8.0, cap_len - 16.0);
        }
    }
}

module ecb09_wall_mounted_tablet_telemetry_frame() {




    // Nested C-Frame Single-Plate Layout (242.0 x 247.0 x 14.5 mm <= 256 x 256 mm build volume!):
    // Left Half at [-47.0, -16.0, 0], Right Half at [+47.0, +16.0, 0], End Cap at [0, 0, 0]
    lx = -47.0;
    ly = -16.0;
    rx =  47.0;
    ry =  16.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        translate([lx, ly, 0]) ecb09_left_half();
        translate([rx, ry, 0]) ecb09_right_half();
        // Rotate End Cap 90 deg horizontally along X inside the central window (X = -60..+80, Y = -7..+7)
        translate([10.0, 0, 0])
            rotate([0, 0, 90])
                ecb09_slide_end_cap();

        // Breakaway Print Sprues connecting Left Half, Right Half, and End Cap on Z = 0
        st_color(ST_HULL_DARK) {
            // Left Half top rail (Y = +62..+91.5) to Right Half top rail (Y = +94..+123.5) at X = -10
            st_breakaway_sprue(
                [-10.0, ly + frame_h * 0.5 - 1.5],
                [-10.0, ry + 78.0 + 1.5],
                w = 2.6,
                h = 0.8
            );
            // Left Half bottom rail (Y = -123.5..-94) to Right Half bottom rail (Y = -91.5..-62) at X = +10
            st_breakaway_sprue(
                [10.0, ly - 78.0 - 1.5],
                [10.0, ry - frame_h * 0.5 + 1.5],
                w = 2.6,
                h = 0.8
            );
            // Horizontal End Cap (Y = -7..+7) to Right Half bottom rail (Y = -91.5..-62.0) at X = +10
            st_breakaway_sprue(
                [10.0, -5.0],
                [10.0, ry - 78.0 - 2.0],
                w = 2.4,
                h = 0.8
            );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([frame_w / 296.0, frame_h / 215.0, frame_d / 12.6, pkt_w / 251.0, pkt_h / 176.0, pkt_d / 8.8, lip_w / 3.5]), max([frame_w / 296.0, frame_h / 215.0, frame_d / 12.6, pkt_w / 251.0, pkt_h / 176.0, pkt_d / 8.8, lip_w / 3.5])], w = 242.0,
            d = 247.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[47.0, -81.5, 136.0, 15.0], [-114.5, -16.0, 9.0, 202.0], [-37.0, -113.5, 124.0, 15.0], [-12.0, 81.5, 74.0, 15.0], [9.0, 113.5, 60.0, 15.0], [86.0, 113.5, 58.0, 15.0], [-94.0, 40.5, 8.0, 97.0], [-94.5, -72.5, 9.0, 97.0], [-91.0, 82.5, 48.0, 13.0], [-45.0, -114.5, 140.0, 13.0], [-113.0, -58.0, 8.0, 122.0], [-113.0, 48.0, 8.0, 78.0], [-94.5, 49.0, 9.0, 80.0], [49.0, -79.5, 140.0, 11.0], [88.0, 111.5, 62.0, 11.0], [-83.0, 81.5, 32.0, 15.0], [47.0, -81.5, 136.0, 15.0, 10.5], [-114.5, -16.0, 9.0, 202.0, 10.5], [-37.0, -113.5, 124.0, 15.0, 10.5], [-12.0, 81.5, 74.0, 15.0, 10.5], [9.0, 113.5, 60.0, 15.0, 10.5], [86.0, 113.5, 58.0, 15.0, 10.5], [-94.0, 40.5, 8.0, 97.0, 10.5], [-94.5, -72.5, 9.0, 97.0, 10.5], [-91.0, 83.0, 48.0, 12.0, 10.5], [-45.0, -115.0, 140.0, 12.0, 10.5], [10.0, 0.0, 134.0, 10.0, 1.7], [10.0, 0.0, 136.0, 8.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb09_wall_mounted_tablet_telemetry_frame();


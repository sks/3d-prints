// ============================================================================
// ECB05: Boom Arm Cable Clips & Octagonal Mic Collar Shroud
// ============================================================================
// Purpose: Studio microphone boom-arm cable management set for the standing
//   desk command console. Combines an octagonal chamfered microphone collar
//   shroud (68.0 mm OD x 45.0 mm H, 52.4 mm ID, 6x longitudinal louvers 3.0 x
//   24.0 mm at 45-degree radial spacing with self-supporting diamond peaks,
//   a 14.0 mm wide rear slip-on vertical slot, an illuminated WLED "ON AIR"
//   broadcast status diffuser collar ring, and a front TTP223 capacitive-touch
//   mute sensor pocket behind the Starfleet delta badge) with 4x back-to-back
//   double C-clips (26.0 x 20.0 x 22.0 mm, 2.2 mm wall, primary 15.2 mm ID
//   220-deg boom clamp + secondary 7.5 mm ID XLR/USB-C/WLED cable loop with
//   3.0 mm opening gap), connected on Z = 0 via breakaway print sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), Command Red (#ef4444),
//   and Diffuser White (#f8fafc).
// Real-Life Hook: Turn your podcast boom arm into a broadcast-ready Starfleet comms array with a touch-to-mute 'ON AIR' glowing mic collar and snap-on XLR cable clips.
// Problem Solved: XLR and USB-C microphone cables dangle loosely off boom arms, and you can never tell at a glance if your mic is hot or muted during a meeting.
// How to Use at Home: Slide the octagonal louvered shroud over your 52 mm condenser mic body, tuck a TTP223 capacitive touch pad behind the front Starfleet Delta badge, and snap the 4 double C-clips along your 15 mm boom arm tubes to secure the cable. Tap the Delta badge to mute your mic and light the red 'ON AIR' diffuser ring.
// What Fits: Ø52 mm podcast microphone, 4× Ø15 mm boom arm tubes, XLR/USB-C cable, TTP223 touch sensor & WLED ring.
// Best Spot at Home: Podcast / Streaming Boom Arm & Home Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Mic Shroud & Clip Dimensions] */
// Mic collar shroud outer diameter across corners (mm; slim octagonal shell)
shroud_od = 62.0;  // [56:2:82]
// Mic collar shroud inner bore diameter (mm)
shroud_id = 52.4;  // [44:1:64]
// Mic collar shroud height (mm)
shroud_h = 45.0;   // [36:1:60]
// Rear slip-on slot width (mm)
rear_slot_w = 14.0; // [10:1:20]
// Boom-arm clamp bore diameter (mm)
boom_id = 15.2;    // [12.0:0.5:20.0]
// XLR / USB-C cable loop inner diameter (mm)
cable_id = 7.5;    // [5.5:0.5:10.0]
// Cable clip extrusion height (mm)
clip_h = 22.0;     // [16:1:30]
// Clip wall thickness (mm; 4.6 Arachne loops via fdm_shape_wall_t)
clip_wall = 1.85;  // [1.60:0.05:3.20]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]











/* [Hidden] */
// Back-to-back double C-clip (26.0 x 20.0 x 22.0 mm)
module ecb05_double_c_clip() {
    r1_in = boom_id * 0.5;
    r1_out = r1_in + clip_wall;
    r2_in = cable_id * 0.5;
    r2_out = r2_in + clip_wall;
    c2_x = r1_in + clip_wall + r2_in;

    difference() {
        union() {
            st_color(ST_HULL_DARK)
                linear_extrude(height = clip_h, convexity = 8)
                    difference() {
                        union() {
                            circle(r = r1_out, $fn = 36);
                            translate([c2_x, 0])
                                circle(r = r2_out, $fn = 28);
                            translate([r1_in, 0])
                                square([clip_wall * 2.0, 9.0], center = true);
                        }
                        // Primary boom clamp bore (15.2 mm ID) + 220-deg arc opening at -X
                        circle(r = r1_in, $fn = 36);
                        translate([-r1_out, 0])
                            square([r1_out * 1.3, boom_id * 0.70], center = true);

                        // Secondary XLR/USB-C cable bore (7.5 mm ID) + 3.0 mm opening gap at +X
                        translate([c2_x, 0])
                            circle(r = r2_in, $fn = 28);
                        translate([c2_x + r2_out, 0])
                            square([r2_out * 1.4, 3.0], center = true);
                    }

            // LCARS Gold top identification collar on clip spine
            st_color(ST_LCARS_GOLD)
                translate([r1_in + clip_wall * 0.5, 0, clip_h - 0.8])
                    linear_extrude(height = 0.8, convexity = 6)
                        st_rounded_rect_2d(4.0, 7.5, 1.2);
        }
    }
}

// Octagonal Chamfered Mic Collar Shroud (68.0 mm OD x 45.0 mm H)
module ecb05_mic_collar_shroud() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Sleeve & Base Structural Ring Collar
            st_color(ST_HULL_DARK) {
                // Base solid structural seat (z = 0..4.5 mm) for acoustic stiffness & radial_web lightweighting
                rotate([0, 0, 22.5])
                    cylinder(h = 4.5, d = shroud_od, $fn = 8);
                // Main octagonal sleeve wall
                rotate([0, 0, 22.5])
                    cylinder(h = shroud_h, d = shroud_od, $fn = 8);
            }

            // Color 2: LCARS Gold Upper & Lower Telemetry Bezel Bands
            st_color(ST_LCARS_GOLD)
                for (z_band = [4.5, shroud_h - 4.0])
                    translate([0, 0, z_band])
                        rotate([0, 0, 22.5])
                            difference() {
                                cylinder(h = 2.4, d = shroud_od + 0.8, $fn = 8);
                                translate([0, 0, -eps])
                                    cylinder(h = 3.0, d = shroud_id + 1.0, $fn = 56);
                            }

            // Color 3: Operations Amber Front Starfleet Comms Delta Badge
            st_color(ST_LCARS_AMBER)
                translate([0, shroud_od * 0.46, shroud_h * 0.5])
                    rotate([-90, 0, 0])
                        linear_extrude(height = 1.4, convexity = 6)
                            st_delta_2d(w = 10.0, h = 14.0);

            // Color 4: Warp Cyan Subspace Carrier Pips
            st_color(ST_WARP_CYAN)
                translate([0, 0, shroud_h - 1.0])
                    linear_extrude(height = 1.0, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * (shroud_od * 0.33), shroud_od * 0.33])
                                rotate([0, 0, -sx * 45])
                                st_lcars_pill_2d(12.0, 3.0);

            // Color 5: Command Red "ON AIR" Broadcast Status Ring Crown
            st_color(ST_CMD_RED)
                translate([0, 0, shroud_h - 1.6])
                    rotate([0, 0, 22.5])
                        difference() {
                            cylinder(h = 1.6, d = shroud_od + 0.4, $fn = 8);
                            translate([0, 0, -eps])
                                cylinder(h = 2.0, d = shroud_id + 2.0, $fn = 56);
                        }

            // Color 6: Translucent Diffuser White (0.8 mm) WLED "ON AIR" Glowing Mid-Collar Diffuser Ring
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, shroud_h - 6.8])
                    rotate([0, 0, 22.5])
                        difference() {
                            cylinder(h = 2.6, d = shroud_od + 0.6, $fn = 8);
                            translate([0, 0, -eps])
                                cylinder(h = 3.0, d = shroud_id + 1.0, $fn = 56);
                        }
        }

        // 0. Internal TTP223 Capacitive-Touch Mute Sensor Pocket (12.0 x 15.0 mm) behind Front Starfleet Delta (+Y wall)
        translate([0, shroud_id * 0.5 - 0.5, shroud_h * 0.5])
            cube([12.0, 2.2, 15.0], center = true);

        // 1. Upper Mic Stem Bore (52.4 mm ID from z = 4.5 mm up, tapering to 34.0 mm lower collar throat)
        translate([0, 0, 4.5])
            cylinder(h = shroud_h, d = shroud_id, $fn = 64);
        translate([0, 0, -eps])
            cylinder(h = 4.6, d = 32.0, $fn = 48);

        // 2. 6x Longitudinal Louvers (3.0 mm x 24.0 mm at 45-deg radial spacing, skipping front +Y and rear -Y)
        //    with 45-deg self-supporting pointed ends so zero horizontal overhangs exist
        for (ang = [0, 45, 135, 180, 225, 315])
            rotate([0, 0, ang])
                translate([shroud_od * 0.42, 0, shroud_h * 0.5 + 1.0])
                    rotate([90, 0, 90])
                        linear_extrude(height = 16.0, center = true, convexity = 4)
                            polygon([
                                [-1.5, -10.5],
                                [-1.5,  10.5],
                                [ 0.0,  12.0],
                                [ 1.5,  10.5],
                                [ 1.5, -10.5],
                                [ 0.0, -12.0]
                            ]);

        // 3. 14.0 mm Wide Rear Vertical Slip-On Slot (at -Y)
        translate([0, -shroud_od * 0.35, shroud_h * 0.5])
            cube([rear_slot_w, shroud_od * 0.6, shroud_h + 2.0], center = true);
    }
}

module ecb05_boom_arm_cable_clips_mic_shroud() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        ecb05_mic_collar_shroud();

        // 4x Back-to-Back Double C-Clips arranged on Z = 0 and linked via breakaway sprues
        clip_cx = shroud_od * 0.5 + 17.0;
        for (sx = [-1, 1])
            for (sy = [-1, 1]) {
                cx = sx * clip_cx;
                cy = sy * 22.0;
                translate([cx, cy, 0])
                    rotate([0, 0, (sx > 0) ? 0 : 180])
                        ecb05_double_c_clip();

                // Connect sprue dynamically into both the octagonal shroud wall and the C-clip primary ring
                st_color(ST_HULL_DARK)
                    st_breakaway_sprue(
                        [sx * (shroud_od * 0.5 - 5.5), sy * 13.5],
                        [sx * clip_cx, sy * 22.0 - sy * (boom_id * 0.5 + clip_wall - 1.2)],
                        w = 2.2,
                        h = 0.8
                    );
            }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([shroud_od / 62.0, shroud_id / 52.4, shroud_h / 45.0, rear_slot_w / 14.0, boom_id / 15.2, cable_id / 7.5, clip_h / 22.0, clip_wall / 1.85]), max([shroud_od / 62.0, shroud_id / 52.4, shroud_h / 45.0, rear_slot_w / 14.0, boom_id / 15.2, cable_id / 7.5, clip_h / 22.0, clip_wall / 1.85])], w = 133.1,
            d = 62.9,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-22.5, 0.0, 9.0, 22.0], [22.5, 0.0, 9.0, 22.0], [0.0, 22.5, 22.0, 9.0], [-12.5, -18.5, 7.0, 7.0], [12.5, -18.5, 7.0, 7.0], [-16.5, 15.0, 7.0, 6.0], [16.5, 15.0, 7.0, 6.0], [-18.5, -12.5, 7.0, 7.0], [18.5, -12.5, 7.0, 7.0], [0.0, 20.5, 30.0, 5.0], [-20.0, 10.5, 8.0, 7.0], [20.0, 10.5, 8.0, 7.0], [-12.0, 18.5, 10.0, 5.0], [12.0, 18.5, 10.0, 5.0], [-15.5, -16.0, 7.0, 6.0], [15.5, -16.0, 7.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb05_boom_arm_cable_clips_mic_shroud();


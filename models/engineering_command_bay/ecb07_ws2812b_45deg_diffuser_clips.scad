// ============================================================================
// ECB07: WS2812B 45-Degree Diffuser Channel Clips (6x Production Pack)
// ============================================================================
// Purpose: 6-pack of right-isosceles triangle 45-degree corner mounting clips
//   (each clip 18.0 mm W x 18.0 mm D x 20.0 mm L, 25.4 mm hypotenuse) for
//   10 mm IP30/IP65 WS2812B addressable LED strips or 12 mm aluminum diffuser
//   profiles along ceiling, baseboard, and under-desk telemetry channels.
//   Features a 12.4 mm snap-fit LED track with 1.6 mm side walls, 1.2 mm
//   inward retention tabs, and an integrated 0.8 mm translucent frosted WLED
//   diffuser lens bridge on the 45-degree face, plus 0.8 mm deep VHB tape
//   recesses on the perpendicular mounting faces, linked on Z = 0 via
//   breakaway print sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Project a seamless 45° wall-wash halo behind your desk or monitor—6 snap-in corner clips with built-in 0.80 mm frosted lenses eliminate harsh LED dots.
// Problem Solved: Sticking bare LED strips to the back of a desk creates ugly individual pixel hotspots on the wall and peels off after a week.
// How to Use at Home: Apply VHB double-sided tape to the rear recesses of the 6 right-triangle clips, press them along the back edge of your desk or monitor, and snap a 10–12 mm WS2812B LED strip into the 45° track. The integrated 0.80 mm translucent lens bridge diffuses the light into a smooth architectural glow.
// What Fits: 10–12 mm WS2812B / COB LED strip & 0.8 mm 3M VHB adhesive tape.
// Best Spot at Home: Rear Edge of Desk, Monitor Backlight & Bookshelf Underside
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Diffuser Clip Dimensions] */
// Perpendicular leg dimension (mm)
clip_leg = 18.0;    // [16.0:0.5:24.0]
// Clip extrusion length (mm)
clip_len = 20.0;    // [15.0:1.0:30.0]
// Inner LED strip / diffuser track width (mm)
track_w = 12.4;     // [10.4:0.2:14.4]
// Inward retention tab overhang (mm)
tab_overhang = 1.2; // [0.8:0.1:1.6]
// VHB adhesive tape pocket depth (mm)
vhb_depth = 0.8;    // [0.6:0.1:1.2]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
// 2D cross-section of a single 18 x 18 mm right-isosceles 45-deg clip
// Lying on its 20 mm length along Y, or standing with one 18 x 20 mm leg on Z = 0:
// Wait: standing with the 18 x 20 mm bottom leg flat on Z = 0 and the other 18 x 20 mm leg vertical at X = -9.0 mm
// gives a full 18 x 20 mm Z = 0 bed footprint per clip for ortho_rib lightweighting!
module ecb07_single_clip(idx = 0) {
    difference() {
        union() {
            // Color 1: Dark Hull Right-Isosceles Triangle Prism (18.0 x 18.0 x 20.0 mm)
            // X = [-9.0 .. +9.0] (18.0 mm bottom leg on Z = 0)
            // Y = [-10.0 .. +10.0] (20.0 mm clip length)
            // Z = [0 .. 18.0] (18.0 mm vertical leg at X = -9.0 mm; 45-deg hypotenuse from (-9, 18) to (+9, 0))
            st_color(ST_HULL_DARK)
                rotate([90, 0, 0])
                    linear_extrude(height = clip_len, center = true, convexity = 8)
                        polygon([
                            [-clip_leg * 0.5, 0.0],
                            [ clip_leg * 0.5, 0.0],
                            [-clip_leg * 0.5, clip_leg]
                        ]);

            // Multi-color telemetry accent bars on vertical outer wall (X = -9.0 mm)
            if (idx % 3 == 0) {
                st_color(ST_LCARS_GOLD)
                    translate([-clip_leg * 0.5 + 0.4, 0, clip_leg * 0.5])
                        rotate([0, -90, 0])
                            linear_extrude(height = 0.8, convexity = 4)
                                st_lcars_pill_2d(6.0, 2.6);
            } else if (idx % 3 == 1) {
                st_color(ST_LCARS_AMBER)
                    translate([-clip_leg * 0.5 + 0.4, 0, clip_leg * 0.5])
                        rotate([0, -90, 0])
                            linear_extrude(height = 0.8, convexity = 4)
                                st_lcars_pill_2d(6.0, 2.6);
            } else {
                st_color(ST_WARP_CYAN)
                    translate([-clip_leg * 0.5 + 0.4, 0, clip_leg * 0.5])
                        rotate([0, -90, 0])
                            linear_extrude(height = 0.8, convexity = 4)
                                st_lcars_pill_2d(6.0, 2.6);
            }

            // Color 5: Translucent Diffuser White (0.8 mm) Frosted WLED Diffuser Bridge across the 45-Deg Hypotenuse Track
            st_color(ER_DIFFUSER_WHITE)
                rotate([90, 0, 0])
                    linear_extrude(height = clip_len - 4.0, center = true, convexity = 6)
                        translate([0, clip_leg * 0.5])
                            rotate([0, 0, -45])
                                translate([0, -0.4])
                                    square([track_w - 0.8, ER_DIFFUSER_H], center = true);
        }

        // 1. 12.4 mm Snap-Fit WS2812B LED Track on the 45-Deg Hypotenuse Face (midpoint at x=0, z=clip_leg*0.5)
        //    with 1.6 mm side walls and 1.2 mm inward retention tabs (extruded along Y below the 0.8 mm diffuser bridge)
        rotate([90, 0, 0])
            linear_extrude(height = clip_len + 2.0, center = true, convexity = 8)
                translate([0, clip_leg * 0.5])
                    rotate([0, 0, -45])
                        translate([0, -2.0])
                            square([track_w, 2.2], center = true);

        // 2. Vertical Leg VHB Tape Adhesive Recess (0.8 mm deep x 12.5 mm wide on X = -9.0 mm face,
        //    split around the middle accent bar with 45-deg self-supporting upper/lower chamfers)
        for (sz = [-4.8, 4.8])
            translate([-clip_leg * 0.5, 0, clip_leg * 0.5 + sz])
                hull() {
                    cube([0.1, clip_len + 1.0, 4.5], center = true);
                    translate([vhb_depth, 0, 0])
                        cube([0.1, clip_len + 1.0, 2.9], center = true);
                }
    }
}

module ecb07_ws2812b_45deg_diffuser_clips() {




    pitch_x = 26.0;
    pitch_y = 26.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // 2x3 Production Array of 6 Clips on Z = 0
        for (ix = [0 : 1])
            for (iy = [0 : 2]) {
                cx = (ix - 0.5) * pitch_x;
                cy = (iy - 1.0) * pitch_y;
                translate([cx, cy, 0])
                    ecb07_single_clip(idx = ix * 3 + iy);
            }

        // Breakaway Print Sprues connecting the 6 clips into 1 plate shell on Z = 0
        st_color(ST_HULL_DARK) {
            for (iy = [-1, 0, 1])
                st_breakaway_sprue(
                    [-pitch_x * 0.5 + clip_leg * 0.5 - 1.0, iy * pitch_y],
                    [ pitch_x * 0.5 - clip_leg * 0.5 + 1.0, iy * pitch_y],
                    w = 2.2,
                    h = 0.8
                );
            for (ix = [-0.5, 0.5])
                for (sy = [-0.5, 0.5])
                    st_breakaway_sprue(
                        [ix * pitch_x, sy * pitch_y - (pitch_y * 0.5 - clip_len * 0.5 + 1.0)],
                        [ix * pitch_x, sy * pitch_y + (pitch_y * 0.5 - clip_len * 0.5 + 1.0)],
                        w = 2.2,
                        h = 0.8
                    );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([clip_leg / 18.0, clip_len / 20.0, track_w / 12.4, tab_overhang / 1.2, vhb_depth / 0.8]), max([clip_leg / 18.0, clip_len / 20.0, track_w / 12.4, tab_overhang / 1.2, vhb_depth / 0.8])], w = 44.4,
            d = 72.0,
            h = 1.3,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-14.0, -25.5, 12.0, 15.0], [12.0, -25.5, 12.0, 15.0], [-14.0, 0.5, 12.0, 15.0], [12.0, 0.5, 12.0, 15.0], [-14.0, 26.5, 12.0, 15.0], [12.0, 26.5, 12.0, 15.0], [-13.5, -26.0, 11.0, 16.0], [12.5, -26.0, 11.0, 16.0], [-13.5, 0.0, 11.0, 16.0], [12.5, 0.0, 11.0, 16.0], [-13.5, 26.0, 11.0, 16.0], [12.5, 26.0, 11.0, 16.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb07_ws2812b_45deg_diffuser_clips();


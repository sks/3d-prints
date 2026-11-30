// ============================================================================
// ECB12: Conduit-Style Wall Filament Rack Gusset Bracket
// ============================================================================
// Purpose: Heavy-duty Starfleet Engineering wall filament rack bracket
//   (28.0 mm W x 165.0 mm D x 155.0 mm H) with 6.0 mm perimeter walls, an
//   internal sci-fi triangular truss web (4.0 mm rib thickness), a
//   semicircular conduit rod saddle (26.4 mm ID for 1-inch dowel or 3/4"
//   Schedule 40 PVC) positioned 120.0 mm from the wall face (providing 20.0 mm
//   rear clearance for 200 mm filament spools) with a 12.0 mm vertical front
//   retention lip, a 28.0 x 155.0 x 6.0 mm rear wall mounting flange with 3x
//   5.2 mm countersunk screw holes (10.0 mm counterbore, 62.0 mm pitch),
//   0.8 mm translucent WLED spool-status truss diffuser windows, an integrated
//   saddle Hall-effect / load-cell spool-presence sensor pocket, and a 25.5 mm
//   Bambu RFID / NTAG215 NFC spool tag reader boss. Oriented flat on Z = 0.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Store dozens of 1 kg filament spools overhead on standard 1" (25 mm) EMT conduit pipes—with built-in RFID/NFC spool-tag readers and low-spool sensor pockets.
// Problem Solved: Boxes of 3D printer filament take over closet floors and desk corners, making it impossible to see which colors you have in stock.
// How to Use at Home: Screw two or more triangular Warren-truss gusset brackets into your wall studs and drop two standard 1" (25–26 mm OD) steel conduit pipes into the semicircular saddles. Your 1 kg spools roll smoothly overhead, and the front retention lip prevents them from ever jumping off the rail.
// What Fits: Standard 1" (25–26.4 mm OD) conduit rods, 1 kg filament spools, 3× #10 wall stud screws & NTAG215 RFID tags.
// Best Spot at Home: 3D Printing Workshop Wall & Closet Storage Rack
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Filament Rack Bracket Dimensions] */
// Bracket extrusion width (mm)
rack_w = 22.0;       // [18:2:38]
// Bracket wall-to-tip depth (mm)
rack_d = 165.0;      // [145:5:200]
// Bracket rear spine height (mm)
rack_h = 155.0;      // [130:5:190]
// Perimeter frame & rear flange thickness (mm)
perimeter_t = 4.6;   // [4.0:0.2:8.0]
// Internal triangular truss rib thickness (mm)
truss_t = 3.2;       // [2.6:0.2:6.0]
// Conduit rod saddle inner diameter (mm)
saddle_id = 26.4;    // [25.4:0.2:28.0]
// Wall-face to rod center offset (mm)
rod_offset = 120.0;  // [110:2:140]
// Wall screw hole vertical pitch (mm)
screw_pitch = 62.0;  // [50:2:70]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
// Centered on Z = 0:
// X = [-rack_d*0.5 .. +rack_d*0.5] (165.0 mm: rear wall face at X = -rack_d*0.5 = -82.5, tip at +82.5)
// Y = [-rack_h*0.5 .. +rack_h*0.5] (155.0 mm: top rail at +77.5, bottom toe at -77.5)
// Z = [0 .. rack_w] (28.0 mm tall extrusion)
x_wall = -rack_d * 0.5;
x_tip  =  rack_d * 0.5;
y_top  =  rack_h * 0.5;
y_bot  = -rack_h * 0.5;
x_rod  = x_wall + rod_offset; // -82.5 + 120.0 = +37.5 mm
y_rod  = y_top - 4.0;

// 2D Outer Gusset & Saddle Silhouette
module ecb12_outer_profile_2d() {
    difference() {
        union() {
            // Right-triangle wall gusset with 12.0 mm vertical front retention lip at x_tip
            offset(r = 3.0) offset(r = -3.0)
                polygon([
                    [x_wall,        y_bot],
                    [x_wall,        y_top],
                    [x_tip,         y_top + 8.0],
                    [x_tip,         y_top - 26.0],
                    [x_wall + 14.0, y_bot]
                ]);
            // Semicircular conduit rod saddle boss at (x_rod, y_rod)
            translate([x_rod, y_rod])
                circle(d = saddle_id + 14.0, $fn = 48);
        }
        // Conduit Rod Saddle Bore (26.4 mm ID) + Top Drop-In Opening ahead of the 12.0 mm front retention lip
        translate([x_rod, y_rod]) {
            circle(d = saddle_id, $fn = 48);
            translate([0, saddle_id * 0.5 + 4.0])
                square([saddle_id, saddle_id], center = true);
        }
    }
}

// 2D Triangular Truss Web Cutouts (leaving slim perimeter walls & internal sci-fi Warren-truss ribs)
module ecb12_truss_cutouts_2d() {
    // 4 Open Triangular Warren-truss windows across the entire gusset web
    offset(r = 2.2) offset(r = -2.2)
        polygon([
            [x_wall + perimeter_t + 2.0, y_bot + 16.0],
            [x_wall + perimeter_t + 2.0, y_top - perimeter_t - 26.0],
            [x_wall + 62.0,              y_top - perimeter_t - 26.0]
        ]);
    offset(r = 2.2) offset(r = -2.2)
        polygon([
            [x_wall + perimeter_t + 4.0, y_top - perimeter_t - 21.0],
            [x_wall + perimeter_t + 4.0, y_top - perimeter_t - 1.5],
            [x_wall + 66.0,              y_top - perimeter_t - 1.5]
        ]);
    offset(r = 2.2) offset(r = -2.2)
        polygon([
            [x_wall + 62.0,                   y_top - perimeter_t - 22.0],
            [x_wall + 71.0,                   y_top - perimeter_t - 1.5],
            [x_rod - saddle_id * 0.5 - 7.0,   y_top - perimeter_t - 1.5]
        ]);
    // Front lower truss pocket beneath the saddle & front tip
    offset(r = 2.0) offset(r = -2.0)
        polygon([
            [x_wall + 66.0,                   y_top - perimeter_t - 25.0],
            [x_rod - saddle_id * 0.5 - 8.0,   y_top - perimeter_t - 25.0],
            [x_rod - saddle_id * 0.5 - 8.0,   y_top - perimeter_t - 54.0]
        ]);
}

module ecb12_conduit_style_wall_filament_racks() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Right-Triangle Gusset, Sci-Fi Truss Web & Conduit Rod Saddle
            // (Slim 3.2 mm Z=0 side backing plate for isogrid lightweighting + open truss extrusion above z = 3.0 mm!)
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 3.2, convexity = 6)
                    ecb12_outer_profile_2d();
                translate([0, 0, 3.0])
                    linear_extrude(height = rack_w - 3.0, convexity = 8)
                        difference() {
                            ecb12_outer_profile_2d();
                            ecb12_truss_cutouts_2d();
                        }
            }

            // Color 2: LCARS Gold Top Perimeter Trim & Saddle Retention Collar
            st_color(ST_LCARS_GOLD)
                translate([0, 0, rack_w - 0.6])
                    linear_extrude(height = 0.8, convexity = 8)
                        difference() {
                            offset(r = -1.2) ecb12_outer_profile_2d();
                            offset(r = -4.2) ecb12_outer_profile_2d();
                            ecb12_truss_cutouts_2d();
                        }

            // Color 3: Operations Amber Diagonal Hypotenuse Telemetry Bar
            st_color(ST_LCARS_AMBER)
                translate([-14.0, -10.0, rack_w - 0.6])
                    rotate([0, 0, 40.5])
                        linear_extrude(height = 0.8, convexity = 6)
                            st_lcars_pill_2d(96.0, 3.6);

            // Color 4: Warp Cyan Rear Spine Identification Pips
            st_color(ST_WARP_CYAN)
                translate([0, 0, rack_w - 0.6])
                    linear_extrude(height = 0.8, convexity = 6)
                        for (sy = [-31.0, 31.0])
                            translate([x_wall + 3.0, sy])
                            st_lcars_pill_2d(3.2, 22.0);

            // Color 5: Translucent Diffuser White (0.8 mm) Backlit WLED Spool-Status Truss Window & NFC Reader Ring
            st_color(ER_DIFFUSER_WHITE) {
                translate([0, 0, 2.6])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        offset(r = -1.5)
                            polygon([
                                [x_wall + perimeter_t + 5.0, y_top - perimeter_t - 22.0],
                                [x_wall + perimeter_t + 5.0, y_top - perimeter_t - 2.0],
                                [x_wall + 62.0,              y_top - perimeter_t - 2.0]
                            ]);
                // NFC / Bambu RFID Spool Tag Reader Target Ring around Saddle Boss
                translate([x_rod, y_rod, rack_w - 0.6])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(d = saddle_id + 10.0, $fn = 48);
                            circle(d = saddle_id + 5.0, $fn = 48);
                            translate([0, saddle_id * 0.5 + 4.0])
                                square([saddle_id + 12.0, saddle_id], center = true);
                        }
            }
        }

        // 0. Saddle Bottom Hall-Effect / Micro-Load-Cell Spool-Presence Sensor Pocket (8.0 x 4.0 x 14.0 mm)
        translate([x_rod, y_rod - saddle_id * 0.5 - 1.5, rack_w * 0.5])
            cube([8.0, 4.0, 14.0], center = true);

        // 3x 5.2 mm Countersunk Screw Holes (10.0 mm counterbore, 62.0 mm pitch) through 6.0 mm Rear Wall Spine
        // (45-deg teardrop bores oriented along X so horizontal mounting holes print cleanly without supports!)
        for (iy = [-1, 0, 1]) {
            hy = iy * screw_pitch;
            translate([x_wall + perimeter_t * 0.5, hy, rack_w * 0.5]) {
                rotate([0, 0, -90])
                    fdm_teardrop_bore_y(len = perimeter_t + 2.0, d = 5.2);
                // 10.0 mm countersink on inner (+X) face of rear spine
                translate([perimeter_t * 0.5 + eps, 0, 0])
                    rotate([0, -90, 0])
                        cylinder(h = 2.6, d1 = 10.0, d2 = 5.2, $fn = 24);
            }
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([rack_w / 22.0, rack_d / 165.0, rack_h / 155.0, perimeter_t / 4.6, truss_t / 3.2, saddle_id / 26.4, rod_offset / 120.0, screw_pitch / 62.0]), max([rack_w / 22.0, rack_d / 165.0, rack_h / 155.0, perimeter_t / 4.6, truss_t / 3.2, saddle_id / 26.4, rod_offset / 120.0, screw_pitch / 62.0])], w = 166.0,
            d = 170.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-33.5, 35.0, 93.0, 82.0], [-58.0, 14.0, 46.0, 122.0], [-16.5, 41.0, 129.0, 34.0], [67.0, 67.5, 28.0, 29.0], [-25.5, 27.5, 37.0, 101.0], [-0.5, 40.5, 45.0, 77.0], [-70.5, 3.5, 21.0, 143.0], [58.0, 52.0, 20.0, 22.0], [-42.5, 21.0, 43.0, 112.0], [-23.5, 35.5, 115.0, 47.0], [-64.5, 8.5, 33.0, 133.0], [-74.5, 0.0, 13.0, 150.0], [50.0, 46.0, 14.0, 28.0], [-39.5, 30.0, 83.0, 90.0], [67.0, 65.0, 16.0, 36.0], [-27.0, 34.5, 108.0, 57.0], [-12.5, 7.0, 31.0, 42.0, 18.0], [33.5, 40.0, 31.0, 30.0, 18.0], [66.5, 67.0, 27.0, 30.0, 18.0], [-32.0, -18.5, 24.0, 31.0, 18.0], [-6.0, 10.0, 54.0, 18.0, 18.0], [-48.0, -38.5, 16.0, 25.0, 18.0], [-9.0, 75.5, 62.0, 5.0, 18.0], [-35.5, 53.5, 31.0, 9.0, 18.0], [-15.5, 7.5, 15.0, 61.0, 18.0], [15.5, 55.0, 31.0, 10.0, 18.0], [56.5, 44.0, 13.0, 14.0, 14.0], [-61.5, -55.5, 9.0, 19.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb12_conduit_style_wall_filament_racks();


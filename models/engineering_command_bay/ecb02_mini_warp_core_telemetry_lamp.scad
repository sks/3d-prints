// ============================================================================
// ECB02: Mini "Warp Core" Telemetry Lamp
// ============================================================================
// Purpose: Concentric cylindrical Starfleet Warp Core build-status & Slack/CI
//   telemetry lamp (96 mm Base OD x 220 mm Total Height). Integrates a stepped
//   base pedestal (96 -> 82 mm OD, 32.0 mm tall) with a 45-degree vaulted
//   74 x 24 mm ESP32-C3/D1 Mini electronics bay and 8.0 mm rear power-jack
//   bore, a translucent diffuser column (46.0 mm OD, 40.0 mm ID, 175.0 mm
//   tall), an internal 16.0 x 16.0 x 170.0 mm 4-sided WS2812B LED spine, 6x
//   chamfered bulkhead constriction rings (76.0 mm OD, 8.0 mm thick on 26.0 mm
//   pitch) aligned by 3x 6.0 mm vertical tie-rods at 120-degree intervals
//   (63.0 mm bolt circle), and an 82.0 x 15.0 mm stepped top cap.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Warp Cyan (#22d3ee),
//   LCARS Gold (#f59e0b), and Command Red (#ef4444).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Warp Core Lamp Dimensions] */
// Lower base flange outer diameter (mm)
base_od = 96.0;    // [84:2:120]
// Upper pedestal body outer diameter (mm)
body_od = 82.0;    // [72:2:104]
// Base pedestal height (mm)
base_h = 32.0;     // [28:1:42]
// Translucent diffuser tube outer diameter (mm)
diff_od = 46.0;    // [40:1:54]
// Translucent diffuser tube inner diameter (mm)
diff_id = 40.0;    // [34:1:48]
// Translucent diffuser tube height (mm)
diff_h = 175.0;    // [140:5:190]
// Internal square WS2812B LED spine width (mm)
spine_w = 16.0;    // [14:1:20]
// Internal LED spine height (mm)
spine_h = 170.0;   // [135:5:185]
// Bulkhead constriction ring outer diameter (mm)
ring_od = 76.0;    // [68:2:90]
// Bulkhead constriction ring thickness (mm)
ring_t = 8.0;      // [6:0.5:12]
// Center-to-center ring pitch (mm)
ring_pitch = 26.0; // [22:1:30]
// Tie-rod bolt circle diameter (mm)
rod_bc = 63.0;     // [56:1:72]
// Tie-rod outer diameter (mm)
rod_d = 6.0;       // [5.0:0.5:8.0]
// Stepped top cap outer diameter (mm)
cap_od = 82.0;     // [72:2:96]
// Stepped top cap height (mm)
cap_h = 15.0;      // [12:1:22]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
ring_id = diff_od + 0.4; // 46.4 mm

// Single 8.0 mm thick bulkhead constriction ring with 1.5 mm x 45-deg edge chamfers
// and self-supporting 45-deg underside conical collar to the diffuser tube
module ecb02_constriction_ring() {
    difference() {
        union() {
            // Self-supporting 45-deg lower transition cone from diffuser OD to ring OD
            translate([0, 0, -(ring_od - diff_od) * 0.5 + 1.5])
                cylinder(h = (ring_od - diff_od) * 0.5 - 1.5 + eps, d1 = diff_od - 0.8, d2 = ring_od - 3.0, $fn = 64);
            // Main 8.0 mm ring with 1.5 mm x 45-deg bottom and top chamfers
            cylinder(h = 1.5, d1 = ring_od - 3.0, d2 = ring_od, $fn = 64);
            translate([0, 0, 1.5 - eps])
                cylinder(h = ring_t - 3.0 + 2 * eps, d = ring_od, $fn = 64);
            translate([0, 0, ring_t - 1.5])
                cylinder(h = 1.5, d1 = ring_od, d2 = ring_od - 3.0, $fn = 64);
        }
        translate([0, 0, -(ring_od - diff_od) * 0.5 - 1.0])
            cylinder(h = (ring_od - diff_od) * 0.5 + ring_t + 2.0, d = diff_id, $fn = 56);
    }
}

module ecb02_mini_warp_core_telemetry_lamp() {

    total_h = base_h + diff_h + cap_h - 2.0; // 220.0 mm exact total height

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Stepped Base Pedestal, 3x Tie-Rods (120 deg on 63 mm BC) & Top Cap
            st_color(ST_HULL_DARK) {
                // Base Pedestal (96 mm lower flange -> 82 mm upper body, 32.0 mm tall)
                cylinder(h = 10.0, d = base_od, $fn = 64);
                translate([0, 0, 10.0 - eps])
                    cylinder(h = 7.0 + eps, d1 = base_od, d2 = body_od, $fn = 64);
                translate([0, 0, 17.0 - eps])
                    cylinder(h = base_h - 17.0 + eps, d = body_od, $fn = 64);

                // 3x Vertical 6.0 mm Tie-Rods at 120-deg intervals on 63.0 mm bolt circle
                for (a = [0, 120, 240])
                    rotate([0, 0, a])
                        translate([rod_bc * 0.5, 0, base_h - 2.0])
                            cylinder(h = diff_h + 4.0, d = rod_d, $fn = 24);

                // Stepped Top Cap (82.0 mm OD x 15.0 mm tall) with 45-deg self-supporting under-bevel
                translate([0, 0, total_h - cap_h]) {
                    // 45-deg self-supporting taper from diffuser/tie-rods to 82 mm cap
                    translate([0, 0, -(cap_od - diff_od) * 0.5])
                        cylinder(h = (cap_od - diff_od) * 0.5 + eps, d1 = diff_od - 0.8, d2 = cap_od, $fn = 64);
                    cylinder(h = cap_h - 4.0, d = cap_od, $fn = 64);
                    translate([0, 0, cap_h - 4.0 - eps])
                        cylinder(h = 4.0 + eps, d1 = cap_od, d2 = cap_od - 8.0, $fn = 64);
                }
            }

            // Color 2: Warp Cyan Translucent Diffuser Tube (46.0 mm OD, 40.0 mm ID, 3.0 mm wall, 175.0 mm tall)
            st_color(ST_WARP_CYAN)
                translate([0, 0, base_h - 2.0])
                    difference() {
                        cylinder(h = diff_h, d = diff_od, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = diff_h + 2 * eps, d = diff_id, $fn = 56);
                    }

            // Color 3: LCARS Gold 6x Bulkhead Constriction Rings (26.0 mm pitch) & Internal Square LED Spine
            st_color(ST_LCARS_GOLD) {
                for (i = [0 : 5])
                    translate([0, 0, base_h + 18.0 + i * ring_pitch])
                        ecb02_constriction_ring();

                // Internal Square LED Spine (16.0 x 16.0 x 170.0 mm with four 12.0 mm flat LED faces)
                // Joined to the diffuser inner wall by 4 thin radial fin webs for single-shell rigidity
                translate([0, 0, base_h]) {
                    translate([0, 0, spine_h * 0.5])
                        cube([spine_w, spine_w, spine_h], center = true);
                    for (a = [45, 135, 225, 315])
                        rotate([0, 0, a])
                            translate([diff_id * 0.25, 0, spine_h * 0.5])
                                cube([diff_id * 0.5 + 1.0, 1.4, spine_h], center = true);
                }
            }

            // Color 4: Command Red Base Telemetry Collar & Top Antimatter Cap Ring
            st_color(ST_CMD_RED) {
                translate([0, 0, base_h - 2.2])
                    difference() {
                        cylinder(h = 2.4, d1 = body_od + 1.6, d2 = body_od - 1.0, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 3.0, d = diff_od - 1.0, $fn = 48);
                    }
                translate([0, 0, total_h - 4.2])
                    difference() {
                        cylinder(h = 2.2, d = cap_od + 0.8, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 2.8, d = cap_od - 8.0, $fn = 48);
                    }
            }
        }

        // 1. Hollow Electronics Cavity in Base Pedestal (74.0 mm ID, 24.0 mm tall zone above z = 6.2 mm
        //    with 45-deg self-supporting conical vault so underside magnet pockets have >= 1.1 mm solid septum!)
        difference() {
            union() {
                translate([0, 0, 6.2])
                    cylinder(h = 6.0, d = 74.0, $fn = 64);
                translate([0, 0, 12.2 - eps])
                    cylinder(h = 18.0, d1 = 74.0, d2 = 24.0, $fn = 64);
                // 4 Vertical WS2812B LED Strip Wire Pass-Through Flutes linking the base electronics cavity
                // into the 4 quadrants around the 16 x 16 mm LED spine (so zero trapped air pockets exist!)
                for (a = [0, 90, 180, 270])
                    rotate([0, 0, a])
                        translate([13.5, 0, 16.0])
                            cylinder(h = 22.0, d = 7.0, $fn = 20);
            }
            // Keep central LED spine anchor pedestal solid down to Z = 0
            translate([0, 0, 6.0])
                cylinder(h = 26.0, d = spine_w, $fn = 32);
        }

        // 3. Rear 8.0 mm Power-Jack / USB-C Cable Bore (45-deg self-supporting teardrop profile)
        translate([0, body_od * 0.35, 11.0])
            fdm_teardrop_bore_y(len = body_od * 0.6, d = 8.0);

        // 4. 4x Underside 8x3 mm Neodymium Magnet Pockets on Z = 0 Base Flange
        for (a = [45, 135, 225, 315])
            rotate([0, 0, a])
                translate([base_od * 0.38, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 96.0,
            d = 96.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 82.0, 38.0], [0.0, 0.0, 38.0, 82.0], [0.0, 0.0, 88.0, 24.0], [0.0, 0.0, 24.0, 88.0], [0.0, -34.0, 56.0, 4.0], [-34.0, 0.0, 4.0, 56.0], [34.0, 0.0, 4.0, 56.0], [0.0, 34.0, 56.0, 4.0], [0.0, 0.0, 90.0, 16.0], [0.0, 0.0, 16.0, 90.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb02_mini_warp_core_telemetry_lamp();


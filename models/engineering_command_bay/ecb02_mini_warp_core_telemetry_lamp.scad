// ============================================================================
// ECB02: Mini "Warp Core" Telemetry Lamp
// ============================================================================
// Purpose: Concentric cylindrical Starfleet Enterprise-D (NCC-1701-D) Warp Core
//   build-status & Slack/CI telemetry lamp (96 mm Base OD x 220 mm Total Height).
//   Inspired by TNG Galaxy-class Matter/Antimatter Reaction Assembly (M/ARA)
//   architecture: integrates a stepped base pedestal (96 -> 82 mm OD, 32.0 mm
//   tall) with an illuminated "NCC-1701-D" front registry plaque, recessed
//   power button bezel, 45-degree vaulted 74 x 24 mm ESP32-C3/D1 Mini WLED bay
//   and 8.0 mm rear power-jack bore; a translucent diffuser column (46.0 mm OD,
//   40.0 mm ID, 175.0 mm tall) housing a 16.0 x 16.0 x 170.0 mm 4-sided 10 mm
//   WS2812B LED divider spine; 3 lower + 3 upper chamfered Magnetic Constriction
//   Segments (MCS, 76.0 mm OD, 8.0 mm thick) flanking a central 84.0 mm OD
//   Dilithium Reaction Chamber (M/ARA) with 8 glowing equatorial viewports, 4
//   articulation clamp arms, and dual lateral power transfer conduit stubs;
//   3x 6.0 mm vertical tie-rods on a 63.0 mm bolt circle; an 82.0 x 15.0 mm
//   stepped injector top cap; a 0.8 mm translucent inner dilithium diffuser
//   sleeve & base halo ring; and a front INMP441 MEMS microphone acoustic port
//   (3.2 mm) for sound-reactive WLED audio pulsing.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Warp Cyan (#22d3ee),
//   LCARS Gold (#f59e0b), Command Red (#ef4444), and Diffuser White (#f8fafc).
// Real-Life Hook: A 220 mm Enterprise-D Matter/Antimatter Warp Core tower that pulses on your desk in sync with your code builds, music, or voice.
// Problem Solved: Standard desk lamps look generic and give you zero visual feedback when a long build fails or a meeting is about to start.
// How to Use at Home: Slide 10 mm WS2812B LED strips up the 4-sided internal diffuser spine and drop an ESP32-C3 + INMP441 microphone into the vented pedestal. Set it beside your monitor—it pulses calm Warp Cyan during coding, reacts to music, and flashes Command Red when a CI pipeline fails.
// What Fits: WS2812B LED strip, ESP32-C3 SuperMini, INMP441 MEMS microphone & 5V USB power jack.
// Best Spot at Home: Desk Corner, Homelab Server Rack & Sci-Fi Bookshelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Warp Core Lamp Dimensions] */
// Lower base flange outer diameter (mm)
base_od = 92.0;    // [80:2:120]
// Upper pedestal body outer diameter (mm)
body_od = 78.0;    // [68:2:104]
// Base pedestal height (mm)
base_h = 28.0;     // [24:1:42]
// Translucent diffuser tube outer diameter (mm)
diff_od = 46.0;    // [40:1:54]
// Translucent diffuser tube inner diameter (mm; 1.7 mm cylindrical hoop via fdm_shape_wall_t)
diff_id = 42.6;    // [34:0.2:48]
// Translucent diffuser tube height (mm)
diff_h = 175.0;    // [140:5:190]
// Internal square WS2812B LED spine width (mm)
spine_w = 16.0;    // [14:1:20]
// Internal LED spine height (mm)
spine_h = 170.0;   // [135:5:185]
// Bulkhead constriction ring outer diameter (mm)
ring_od = 70.0;    // [62:2:90]
// Bulkhead constriction ring thickness (mm)
ring_t = 5.4;      // [4.5:0.5:12]
// Center-to-center ring pitch within upper/lower stacks (mm)
ring_pitch = 20.0; // [18:1:28]
// Central Dilithium Reaction Chamber (M/ARA) outer diameter (mm)
mara_od = 78.0;    // [70:2:92]
// Tie-rod bolt circle diameter (mm)
rod_bc = 59.0;     // [52:1:72]
// Tie-rod outer diameter (mm)
rod_d = 4.6;       // [4.0:0.2:8.0]
// Stepped top cap outer diameter (mm)
cap_od = 74.0;     // [66:2:96]
// Stepped top cap height (mm)
cap_h = 12.0;      // [10:1:22]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
ring_id = diff_od + 0.4; // 46.4 mm
mara_z = base_h + 74.0;  // z = 106.0 mm (center of M/ARA chamber at z = 119.0 mm)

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

// Enterprise-D Matter/Antimatter Reaction Assembly (M/ARA) central dilithium chamber
// with 45-deg support-free upper/lower pressure domes, 8 viewport Mullions & 2 lateral power conduits
module ecb02_mara_hull_chamber() {
    difference() {
        union() {
            // Lower 45-deg support-free transition cone from diffuser to M/ARA drum (h = 19.0 mm)
            translate([0, 0, -17.0])
                cylinder(h = 17.0 + eps, d1 = diff_od - 0.8, d2 = mara_od - 4.0, $fn = 64);
            // Lower pressure flange (z = 0..5.0 mm)
            cylinder(h = 2.0, d1 = mara_od - 4.0, d2 = mara_od, $fn = 64);
            translate([0, 0, 2.0 - eps])
                cylinder(h = 3.2 + eps, d = mara_od, $fn = 64);
            // Upper pressure flange (z = 16.8..22.0 mm) with 45-deg overhang step from equatorial window band
            translate([0, 0, 14.8])
                cylinder(h = 2.0 + eps, d1 = mara_od - 4.0, d2 = mara_od, $fn = 64);
            translate([0, 0, 16.8 - eps])
                cylinder(h = 3.2 + 2 * eps, d = mara_od, $fn = 64);
            translate([0, 0, 20.0 - eps])
                cylinder(h = 2.0 + eps, d1 = mara_od, d2 = mara_od - 4.0, $fn = 64);
            // Upper 45-deg top dome tapering back to diffuser column
            translate([0, 0, 22.0 - eps])
                cylinder(h = 12.0 + eps, d1 = mara_od - 4.0, d2 = diff_od - 0.8, $fn = 64);

            // 8 Radial Viewport Mullion Pillars spanning the equatorial reaction window (z = 4.5..17.5 mm)
            for (a = [0 : 45 : 315])
                rotate([0, 0, a + 22.5])
                    translate([mara_od * 0.5 - 3.2, 0, 11.0])
                        cube([4.8, 3.6, 13.6], center = true);

            // Dual Lateral Power Transfer Conduit Housings (-X and +X, self-supporting 45-deg gusseted stubs)
            for (sx = [-1, 1])
                scale([sx, 1, 1])
                    hull() {
                        translate([mara_od * 0.5 - 4.0, -9.0, 4.0])
                            cube([2.0, 18.0, 14.0]);
                        translate([base_od * 0.5 - 3.2, -7.0, 9.0])
                            cube([2.0, 14.0, 9.0]);
                    }
        }
        // Central bore matching diffuser ID so internal LED spine shines straight through
        translate([0, 0, -20.0])
            cylinder(h = 58.0, d = diff_id, $fn = 56);
    }
}

module ecb02_mini_warp_core_telemetry_lamp() {




    total_h = base_h + diff_h + cap_h - 2.0; // 220.0 mm exact total height
    lower_ring_z = [base_h + 12.0, base_h + 12.0 + ring_pitch, base_h + 12.0 + 2 * ring_pitch];
    upper_ring_z = [mara_z + 36.0, mara_z + 36.0 + ring_pitch, mara_z + 36.0 + 2 * ring_pitch];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Stepped Base Pedestal, M/ARA Reaction Drum, 3x Tie-Rods & Top Cap
            st_color(ST_HULL_DARK) {
                // Base Pedestal (96 mm lower flange -> 82 mm upper body, 32.0 mm tall)
                cylinder(h = 10.0, d = base_od, $fn = 64);
                translate([0, 0, 10.0 - eps])
                    cylinder(h = 7.0 + eps, d1 = base_od, d2 = body_od, $fn = 64);
                translate([0, 0, 17.0 - eps])
                    cylinder(h = base_h - 17.0 + eps, d = body_od, $fn = 64);

                // Flat-Faced Front "NCC-1701-D" Registry Pedestal Escutcheon Boss (-Y front face)
                hull() {
                    translate([-24.0, -base_od * 0.5 + 1.5, 0])
                        cube([48.0, 8.0, 14.5]);
                    translate([-20.0, -body_od * 0.5 + 1.0, 18.5])
                        cube([40.0, 6.0, 2.0]);
                }

                // Central M/ARA Dilithium Reaction Chamber & Dual Lateral Power Transfer Conduits
                translate([0, 0, mara_z])
                    ecb02_mara_hull_chamber();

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

            // Color 2: Warp Cyan Translucent Diffuser Tube, M/ARA Equatorial Viewport Window & Lateral Plasma Cores
            st_color(ST_WARP_CYAN) {
                // Main Vertical Translucent Diffuser Column (46.0 mm OD, 40.0 mm ID, 175.0 mm tall)
                translate([0, 0, base_h - 2.0])
                    difference() {
                        cylinder(h = diff_h, d = diff_od, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = diff_h + 2 * eps, d = diff_id, $fn = 56);
                    }
                // Glowing M/ARA Equatorial Reaction Window Band (80.0 mm OD inside the 8 mullion pillars)
                translate([0, 0, mara_z + 5.0])
                    difference() {
                        cylinder(h = 10.0, d = mara_od - 4.0, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 10.0 + 2 * eps, d = diff_id, $fn = 56);
                    }
                // Glowing Lateral Power Transfer Conduit Windows (-X and +X)
                for (sx = [-1, 1])
                    scale([sx, 1, 1])
                        translate([base_od * 0.5 - 2.0, -5.0, mara_z + 10.5])
                            cube([1.6, 10.0, 6.0]);
            }

            // Color 3: LCARS Gold 6x Magnetic Constriction Rings (3 lower + 3 upper), 4x M/ARA Clamp Arms,
            //          "NCC-1701-D" Registry Nameplate & Internal 4-Sided 10 mm WS2812B LED Divider Spine
            st_color(ST_LCARS_GOLD) {
                for (rz = lower_ring_z)
                    translate([0, 0, rz])
                        ecb02_constriction_ring();
                for (rz = upper_ring_z)
                    translate([0, 0, rz])
                        ecb02_constriction_ring();

                // 4x Heavy M/ARA Dilithium Articulation Clamp Arms at 45, 135, 225, 315 deg
                for (a = [45, 135, 225, 315])
                    rotate([0, 0, a])
                        hull() {
                            translate([mara_od * 0.5 - 2.0, -3.2, mara_z + 2.0])
                                cube([3.6, 6.4, 18.0]);
                            translate([mara_od * 0.5 - 3.5, -2.4, mara_z - 1.5])
                                cube([2.0, 4.8, 25.0]);
                        }

                // Raised "NCC-1701-D" Registry Plaque embedded into the Flat Front Base Escutcheon
                translate([0, -base_od * 0.5 + 2.4, 8.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.6)
                            text("NCC-1701-D", size = 4.6, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");

                // Internal Hollow Square LED Spine (16.0 x 16.0 x 170.0 mm with 1.8 mm Arachne hoop walls)
                // Joined to the diffuser inner wall by 4 thin radial fin webs for single-shell rigidity
                translate([0, 0, base_h]) {
                    linear_extrude(height = spine_h, convexity = 6)
                        difference() {
                            square([spine_w, spine_w], center = true);
                            square([spine_w - 3.6, spine_w - 3.6], center = true);
                        }
                    for (a = [45, 135, 225, 315])
                        rotate([0, 0, a])
                            translate([diff_id * 0.25, 0, spine_h * 0.5])
                                cube([diff_id * 0.5 + 1.0, 1.4, spine_h], center = true);
                }
            }

            // Color 4: Command Red Base Telemetry Collar, Recessed Power Button Ring & Top Antimatter Cap Ring
            st_color(ST_CMD_RED) {
                translate([0, 0, base_h - 2.2])
                    difference() {
                        cylinder(h = 2.4, d1 = body_od + 1.6, d2 = body_od - 1.0, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 3.0, d = diff_od - 1.0, $fn = 48);
                    }
                // Front Self-Locking Power Button Status Ring (-Y upper pedestal face)
                translate([0, -body_od * 0.5 + 0.6, 23.5])
                    rotate([90, 0, 0])
                        difference() {
                            cylinder(h = 1.4, d1 = 11.0, d2 = 9.6, $fn = 28);
                            translate([0, 0, -eps])
                                cylinder(h = 2.0, d = 6.0, $fn = 24);
                        }
                translate([0, 0, total_h - 4.2])
                    difference() {
                        cylinder(h = 2.2, d = cap_od + 0.8, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 2.8, d = cap_od - 8.0, $fn = 48);
                    }
            }

            // Color 5: Translucent Diffuser White (0.8 mm) Inner Dilithium Crystal Chamber Lens & Pedestal Halo Band
            st_color(ER_DIFFUSER_WHITE) {
                // Pedestal WLED status halo diffuser ring above the stepped base flange
                translate([0, 0, 15.8])
                    difference() {
                        cylinder(h = 2.0, d = body_od + 1.2, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 2.4, d = body_od - 2.0, $fn = 64);
                    }
                // Inner M/ARA dilithium crystal diffuser sleeve smoothing the 10 mm WS2812B LEDs inside the chamber
                translate([0, 0, mara_z + 3.0])
                    difference() {
                        cylinder(h = 14.0, d = diff_id + 1.2, $fn = 56);
                        translate([0, 0, -eps])
                            cylinder(h = 14.0 + 2 * eps, d = diff_id - 1.6, $fn = 56);
                    }
            }
        }

        // 0. Front INMP441 / MAX4466 MEMS Microphone Acoustic Port (3.2 mm teardrop bore) for Sound-Reactive WLED
        translate([22.0, -body_od * 0.35, 22.0])
            fdm_teardrop_bore_y(len = body_od * 0.45, d = 3.2);

        // 1. Hollow Electronics Cavity in Base Pedestal (thin 3.0 mm cylindrical hoop wall above 3.8 mm slim floor
        //    with localized 5.8 mm magnet bosses + 48-deg self-supporting coaxial vault inside top cap!)
        difference() {
            union() {
                translate([0, 0, 3.8])
                    cylinder(h = 6.5, d = base_od - 6.0, $fn = 64);
                translate([0, 0, 10.2 - eps])
                    cylinder(h = base_h - 11.6, d1 = body_od - 4.4, d2 = 24.0, $fn = 64);
                // 4 Vertical WS2812B LED Strip Wire Pass-Through Flutes + Spine Core Vent (zero trapped air!)
                translate([0, 0, 8.0])
                    cylinder(h = base_h + 4.0, d = spine_w - 4.0, $fn = 24);
                for (a = [0, 90, 180, 270])
                    rotate([0, 0, a])
                        translate([13.5, 0, 14.0])
                            cylinder(h = 22.0, d = 7.0, $fn = 20);
            }
            // Keep central LED spine anchor ring & localized 5.8 mm magnet septum bosses solid
            difference() {
                translate([0, 0, 3.6])
                    cylinder(h = base_h - 3.6, d = spine_w + 1.6, $fn = 32);
                translate([0, 0, 3.4])
                    cylinder(h = base_h, d = spine_w - 4.0, $fn = 24);
            }
            for (a = [0, 90, 180, 270])
                rotate([0, 0, a])
                    translate([base_od * 0.32, 0, 0])
                        cylinder(h = 5.8, d = 15.6, $fn = 32);
        }

        // 1b. Hollow Self-Supporting 48-Deg Conical Vault inside the Stepped Top Cap (open to diffuser bore -> shells == 1!)
        translate([0, 0, total_h - cap_h - (cap_od - diff_od) * 0.5 - 1.0]) {
            cylinder(h = (cap_od - diff_od) * 0.5 + 1.2, d1 = diff_id, d2 = cap_od - 7.0, $fn = 56);
            translate([0, 0, (cap_od - diff_od) * 0.5 + 1.0])
                cylinder(h = cap_h - 3.0, d1 = cap_od - 7.0, d2 = 0.0, $fn = 56);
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
            scale_xy = [min([base_od / 92.0, body_od / 78.0, base_h / 28.0, diff_od / 46.0, diff_id / 42.6, diff_h / 175.0, spine_w / 16.0, spine_h / 170.0, ring_od / 70.0, ring_t / 5.4, ring_pitch / 20.0, mara_od / 78.0, rod_bc / 59.0, rod_d / 4.6, cap_od / 74.0, cap_h / 12.0]), max([base_od / 92.0, body_od / 78.0, base_h / 28.0, diff_od / 46.0, diff_id / 42.6, diff_h / 175.0, spine_w / 16.0, spine_h / 170.0, ring_od / 70.0, ring_t / 5.4, ring_pitch / 20.0, mara_od / 78.0, rod_bc / 59.0, rod_d / 4.6, cap_od / 74.0, cap_h / 12.0])], w = 92.0,
            d = 92.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -1.5, 38.0, 83.0], [0.0, 0.0, 80.0, 38.0], [0.0, 0.0, 86.0, 22.0], [0.0, -36.5, 44.0, 13.0], [-33.5, 0.0, 5.0, 52.0], [33.5, 0.0, 5.0, 52.0], [0.0, 33.5, 52.0, 5.0], [0.0, 0.0, 14.0, 88.0], [0.0, -33.0, 54.0, 4.0], [0.0, 0.0, 88.0, 14.0], [0.0, -0.5, 28.0, 85.0], [0.0, 0.0, 82.0, 34.0], [-34.0, 0.0, 8.0, 46.0], [34.0, 0.0, 8.0, 46.0], [0.0, 34.0, 46.0, 8.0], [0.0, 0.0, 84.0, 28.0], [0.0, -29.5, 8.0, 9.0, 4.8], [-29.5, 0.0, 9.0, 8.0, 4.8], [29.5, 0.0, 9.0, 8.0, 4.8], [0.0, 29.5, 8.0, 9.0, 4.8], [0.0, -29.5, 10.0, 7.0, 4.8], [-29.5, 0.0, 7.0, 10.0, 4.8], [29.5, 0.0, 7.0, 10.0, 4.8], [0.0, 29.5, 10.0, 7.0, 4.8], [0.0, -29.0, 6.0, 10.0, 4.8], [-29.0, 0.0, 10.0, 6.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb02_mini_warp_core_telemetry_lamp();


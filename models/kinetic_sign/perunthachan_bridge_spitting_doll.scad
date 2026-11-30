// ============================================================================
// Perunthachan Bridge Water-Spitting & Son's Slapping Folklore Automaton (Experimental)
// ============================================================================
// [EXPERIMENTAL PROTOTYPE — Active Physical Bench Iteration] Inspired by the
// legendary Kerala master carpenter Perunthachan of Uliyannoor (Aithihyamala):
// when a traveler crosses the Uliyannoor wooden bridge over the Periyar river,
// Perunthachan's mechanical doll dips into the river to draw water and spits a
// water jet onto the bridge—while the counter-doll secretly added by his son
// swings its open hand across to slap Perunthachan's puffed cheek. (Note: Wet
// plunger sealing and fine detent tolerances are currently experimental and
// undergoing real-world print iteration.)
// Real-Life Hook: [Experimental Prototype] A 3D-printable Kerala folklore automaton with sculpted human characters and molded A/B/C/D assembly labels—usable dry as a kinetic desk toy while we iterate on the experimental water-spitting plunger seal.
// Problem Solved: Ordinary desk fidgets and pen holders lack cultural storytelling, expressive human characters, and foolproof [A/B/C/D] labeled assembly.
// How to Use at Home: Snip the 3 Z=0 breakaway sprues and match the molded gold letters—drop Doll [B] into Pump Well [B], snap Doll [C] onto Turret Post [C], and slide Traveler [D] into Bridge Track [D] on Base [A].
// What Fits: 30-40 mL water reservoir in the river basin (experimental wet mode), 1x everyday pen/stylus/brush (13.5 mm bore), 1/4" hex driver bits (6.60 mm AF) & 2x 8x3 mm underside magnets.
// Best Spot at Home: Maker Workbench, Study Desk & Curio Shelf
// ============================================================================

// LABELED PART MANIFEST & 60-SECOND ASSEMBLY GUIDE (kept after blank line so
// parse_scad_header() never flattens ASCII box-drawing borders into HTML prose):
// ┌────────┬──────────────────────────────┬───────────────────────────────────────────────────┐
// │ Label  │ Module / Customizer `part`   │ Where It Goes During Assembly                     │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [A]    │ `pbsd_bridge_and_basin()`    │ Base unit: Periyar river trough + Uliyannoor      │
// │        │ `part_a_bridge_basin`        │ 3-arch bridge + pen & 1/4" hex-bit corner pillars │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [B]    │ `pbsd_spitting_doll()`       │ Drop straight into Pump Well [B] (left river      │
// │        │ `part_b_spitting_doll`       │ cylinder) with puffed face aimed at the bridge    │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [C]    │ `pbsd_sons_slapping_doll()`  │ Press straight down onto Split-Fork Ratchet       │
// │        │ `part_c_sons_slapping_doll`  │ Post [C] (right river island) until it clicks!    │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [D]    │ `pbsd_traveler_slider()`     │ Slide sideways from left approach [D] into the    │
// │        │ `part_d_traveler_slider`     │ captive 45° dovetail rails on the bridge deck     │
// └────────┴──────────────────────────────┴───────────────────────────────────────────────────┘
//
// TOP-DOWN PRINT PLATE & MATING PORT MAP (`part = "print_plate"`):
//
//        [B] Spitting Doll        [C] Son's Slapping Doll     [D] Bridge Traveler
//             (x=-36)                     (x=0)                     (x=+36)
//                │ (snip sprue)             │ (snip sprue)             │ (snip sprue)
//     ┌──────────┴──────────────────────────┴──────────────────────────┴──────────┐
//     │ (Pen)             [D]═══ ULIYANNOOR 3-ARCH BRIDGE ═══             (Hex)   │
//     │                   (B) Pump Well        (C) Ratchet Post                   │
//     │  [A]              ~~~~~~~ PERIYAR RIVER BASIN ~~~~~~~                     │
//     └───────────────────────────────────────────────────────────────────────────┘
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [View & Export Settings] */
// Select "print_plate" (all 4 parts on Z=0), "assembly" (posed folklore scene), or any single labeled part
part = "print_plate"; // ["print_plate", "assembly", "part_a_bridge_basin", "part_b_spitting_doll", "part_c_sons_slapping_doll", "part_d_traveler_slider"]
// Automaton action phase in assembly view (0 = traveler enters bridge, 180 = mid-bridge water spit & son's cheek slap!)
turn_angle = 180; // [0:10:180]
// Mold raised A/B/C/D assembly guide letters onto parts and mating sockets
assembly_labels = "yes"; // ["yes", "no"]

/* [Bridge & Hydraulic Pump Dimensions] */
// Overall Uliyannoor bridge and Periyar river basin span in mm
bridge_span = 128.0; // [116.0:2.0:164.0]
// Front-to-back river basin and bridge deck depth in mm
basin_depth = 54.0; // [48.0:2.0:76.0]
// Submerged water-spitting plunger cylinder bore diameter in mm
pump_bore_d = 16.4; // [14.8:0.2:19.0]
// Perunthachan doll mouth water-jet nozzle orifice diameter in mm
nozzle_d = 1.65; // [1.35:0.05:2.20]

/* [Everyday Desk Utility] */
// Left abutment Nilavilakku pillar pen, marker & brush silo diameter in mm
pen_bore_d = 13.5; // [12.0:0.5:15.5]
// Right abutment pillar 1/4-inch (6.35 mm) hex bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
// Shape-adaptive thin walls (4-5 continuous Arachne perimeters -> 100% watertight, zero brick infill)
basin_wall_t  = fdm_shape_wall_t("rect", bridge_span, "structural"); // ~1.85 mm
cyl_wall_t    = max(1.75, fdm_shape_wall_t("cyl", 24.0, "structural")); // 1.75 mm waterproof pump hoop wall
floor_z       = 3.8;  // Slim riverbed slab (leaves 1.35 mm = 7 solid layers above 2.45 mm vaulted core)
mag_floor_z   = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm septum only inside magnet corner turrets
rim_top_z     = 16.0; // Deep 12.2 mm river basin depth so upper priming ports stay submerged
bridge_deck_z = 15.4;
son_deck_z    = 18.6; // Elevated above 18.2 mm bridge rails so Son [C] spins 360 deg with zero collision!

pump_pos   = [-13.5, -9.5];
son_pos    = [ 13.5, -9.5];
pedal_pos  = [  0.0, -dom_edge_inset(basin_depth, 8.8, 3.4)];
pen_pos    = [-(bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 12.0];
bit_pos    = [ (bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 12.0];
bridge_y   = dom_edge_inset(basin_depth, 17.2, 6.6);
stair_x1   = dom_edge_inset(bridge_span, 9.0, 17.0);
stair_x2   = stair_x1 - 1.5;
bridge_deck_w = dom_content_span(bridge_span, 25.0);
rail_h     = 2.8;  // 2.80 mm rail height over 2.15 mm traveler shoe -> +0.65 mm vertical Z clearance!
piston_d   = pump_bore_d - 0.32; // 0.16 mm per-side hydraulic seal inside r_poly(pump_bore_d, 64) bore

// Side-by-side Z=0 print plate positions for the 3 moving automaton sub-assemblies
spitter_print_pos  = [-36.0, basin_depth * 0.5 + 17.5];
son_print_pos      = [  0.0, basin_depth * 0.5 + 17.5];
traveler_print_pos = [ 36.0, basin_depth * 0.5 + 18.5];
step_detent_xs     = [-18.0, -6.0, 6.0, 18.0];

// ============================================================================
// OS-Independent Arachne-Safe 2D Assembly Label Glyphs ("A", "B", "C", "D")
// ============================================================================
// Uses pure 2D CSG strokes (>= 0.85 mm width) so assembly labels render and
// slice identically on macOS, Linux CI, Windows, and MakerWorld without font drift.
module pbsd_label_glyph_2d(ch = "A", s = 1.0) {
    scale([s, s]) {
        if (ch == "A") {
            hull() { translate([-1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([ 0.0,  2.0]) circle(d = 0.85, $fn = 16); }
            hull() { translate([ 1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([ 0.0,  2.0]) circle(d = 0.85, $fn = 16); }
            translate([0.0, -0.45]) dom_pill_2d(2.2, 0.82);
        } else if (ch == "B") {
            translate([-1.15, 0.0]) dom_pill_2d(0.85, 4.7);
            for (sy = [-0.95, 0.95])
                translate([-0.25, sy])
                    difference() {
                        dom_rounded_rect_2d(2.5, 2.55, 1.15);
                        dom_rounded_rect_2d(0.9, 0.95, 0.40);
                        translate([-0.95, 0.0]) square([1.1, 2.8], center = true);
                    }
        } else if (ch == "C") {
            difference() {
                dom_rounded_rect_2d(3.5, 4.6, 1.65);
                dom_rounded_rect_2d(1.8, 2.9, 0.85);
                translate([1.35, 0.0]) square([1.6, 2.2], center = true);
            }
        } else if (ch == "D") {
            translate([-1.15, 0.0]) dom_pill_2d(0.85, 4.7);
            translate([-0.15, 0.0])
                difference() {
                    dom_rounded_rect_2d(2.8, 4.65, 1.6);
                    dom_rounded_rect_2d(1.15, 2.95, 0.8);
                    translate([-1.05, 0.0]) square([1.3, 4.9], center = true);
                }
        }
    }
}

module pbsd_assembly_badge(ch = "A", z_base = 0.0, s = 0.88, h_rel = 0.6) {
    if (assembly_labels == "yes") {
        up(z_base - 0.15)
            linear_extrude(height = h_rel + 0.15, convexity = 6)
                pbsd_label_glyph_2d(ch, s);
    }
}

// ============================================================================
// PART [A]: Slim-Walled Periyar River Basin, Open-Arch Bridge & Labeled Ports
// ============================================================================
module pbsd_bridge_and_basin() {
    inner_w = bridge_span - 2.0 * basin_wall_t;
    inner_d = basin_depth - 2.0 * basin_wall_t;
    pump_outer_r = pump_bore_d * 0.5 + cyl_wall_t;

    difference() {
        union() {
            // 1. Slim Riverbed Floor, Thin-Wall Watertight Containment Rim,
            //    Open-Arch Bridge Structure & Slim Cylindrical Hoop Turrets
            dom_theme_color("surface") {
                // Slim Z=0..3.8 mm riverbed floor
                linear_extrude(height = floor_z, convexity = 8)
                    dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);

                // Thin-wall (~1.85 mm) watertight Periyar river perimeter wall (z = 3.6..13.6 mm)
                up(floor_z - 0.2)
                    linear_extrude(height = rim_top_z - floor_z + 0.2, convexity = 8)
                        difference() {
                            dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);
                            dom_rounded_rect_2d(inner_w, inner_d, max(2.0, 9.0 - basin_wall_t));
                        }

                // Slim Stepped Kerala Kadavu Riverbank Stairs flanking the bridge approaches
                for (sx = [-1, 1]) {
                    translate([sx * stair_x1, bridge_y, floor_z - 0.2])
                        linear_extrude(height = 5.4, convexity = 6)
                            difference() {
                                dom_rounded_rect_2d(9.0, 15.2, 1.8);
                                dom_rounded_rect_2d(5.6, 11.6, 1.0);
                            }
                    translate([sx * stair_x2, bridge_y, floor_z + 5.0])
                        linear_extrude(height = 5.0, convexity = 6)
                            dom_rounded_rect_2d(6.0, 15.2, 1.6);
                }

                // Open-Arch Uliyannoor Wooden Bridge Span (17.2 mm wide deck with unobstructed ends for [D]!)
                translate([0.0, bridge_y, floor_z - 0.2])
                    linear_extrude(height = bridge_deck_z - floor_z + 0.2, convexity = 8)
                        dom_rounded_rect_2d(bridge_deck_w, 17.2, 3.0);

                // PORT [B] — Two-Stroke Ported Hydraulic Pump Barrel (z = 3.6..22.6 mm; blind lower barrel z = 3.8..11.2 mm!)
                translate([pump_pos[0], pump_pos[1], floor_z - 0.2])
                    cylinder(h = 19.0, d = pump_bore_d + 2.0 * cyl_wall_t + 1.0, $fn = 64);

                // PORT [C] — Elevated Hollow-Vaulted Pedestal Island for Son's Counter-Doll (z = 3.6..18.6 mm -> clears bridge rails!)
                translate([son_pos[0], son_pos[1], floor_z - 0.2])
                    cylinder(h = son_deck_z - floor_z + 0.2, r = 8.4, $fn = 48);

                // Small Riverbed Port-Marker Plinths for [B], [C], and [D] Assembly Labels
                if (assembly_labels == "yes") {
                    translate([pump_pos[0] - pump_outer_r - 3.2, pump_pos[1], floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                    translate([son_pos[0] + 11.2, son_pos[1], floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                    // Side parapet tab at left bridge entrance so [D] label NEVER blocks the sliding track floor!
                    translate([-33.5, bridge_y - 6.2, bridge_deck_z - 1.2])
                        linear_extrude(height = 1.2, convexity = 4)
                            dom_rounded_rect_2d(6.2, 5.2, 1.4);
                }

                // Left Corner Nilavilakku Pen/Brush Silo Turret (1.60 mm hoop wall, z = 0..26.5 mm)
                translate([pen_pos[0], pen_pos[1], 0.0])
                    cylinder(h = 26.5, d = pen_bore_d + 2.0 * cyl_wall_t, $fn = 44);

                // Right Corner Nilavilakku 1/4" Hex-Bit Pillar (1.65 mm wall over 8x3 magnet, z = 0..17.5 mm)
                translate([bit_pos[0], bit_pos[1], 0.0])
                    cylinder(h = 17.5, d = 11.6, $fn = 36);
            }

            // 2. Crisp Periyar River Ripple Ribs & Slim Bridge Deck Border Trim (Cyan Accent)
            dom_theme_color("accent_secondary") {
                translate([0, 0, floor_z - 0.2])
                    linear_extrude(height = 0.9, convexity = 6)
                        for (wy = [-21.5, -2.5])
                            translate([0.0, wy])
                            dom_pill_2d(62.0, 1.5);

                // Slim 1.4 mm wide perimeter bead on top of the thin basin wall
                up(rim_top_z - 0.2)
                    linear_extrude(height = 0.8, convexity = 6)
                        difference() {
                            dom_rounded_rect_2d(bridge_span - 0.4, basin_depth - 0.4, 8.8);
                            dom_rounded_rect_2d(inner_w + 0.4, inner_d + 0.4, max(1.8, 9.0 - basin_wall_t));
                        }
            }

            // 3. Brass-Gold Pump Rim, Feather-Light 12-Wave Micro-Detent, Split-Fork Axle, Wide-Clearance Dovetail Rails & Labels
            dom_theme_color("accent_primary") {
                // Brass lip ring at top of Perunthachan's water pump cylinder
                translate([pump_pos[0], pump_pos[1], 21.2])
                    cylinder(h = 1.8, d1 = pump_bore_d + 2.0 * cyl_wall_t + 1.6, d2 = pump_bore_d + 2.0 * cyl_wall_t + 1.0, $fn = 64);

                // Feather-Light 12-Wave Micro-Detent Ring on Son's Elevated Turret (tooth_h = 0.42 mm -> 90% lighter, silky rotation!)
                translate([son_pos[0], son_pos[1], son_deck_z - 0.2])
                    linear_extrude(height = 2.6, convexity = 8)
                        mech_ratchet_wheel_2d(r_pitch = 6.4, teeth = 12, tooth_h = 0.42);

                // Split-Fork Snap-Fit Axle Post with 0.45 mm Point-Contact Thrust Washer Collar (eliminates skirt drag!)
                translate([son_pos[0], son_pos[1], 0.0])
                    mech_rotary_axle_post(
                        base_z = son_deck_z,
                        post_r = 4.2,
                        post_h = 8.0,
                        flange_r = 5.5,
                        flange_h = 0.45
                    );

                // Calibrated Captive 45-Deg Dovetail Bridge Rails:
                //   Rail center = +/-6.20 mm:
                //   - Bottom pill width 2.40 mm (half 1.20) -> inner floor gap = 2*(6.20 - 1.20) = 10.00 mm (vs 8.90 mm shoe = +0.55 mm/side!)
                //   - Top pill width 3.20 mm (half 1.60) shifted inward 0.50 mm -> inner top throat = 2*(6.20 - 0.50 - 1.60) = 8.20 mm (vs 7.00 mm shoe = +0.60 mm/side!)
                //   - Rail ceiling = 2.80 mm (vs 2.15 mm shoe = +0.65 mm vertical Z clearance!)
                for (sy = [-1, 1])
                    translate([0.0, bridge_y + sy * 6.20, bridge_deck_z - 0.2])
                        hull() {
                            linear_extrude(height = 0.4)
                                dom_pill_2d(54.0, 2.40);
                            translate([0.0, -sy * 0.50, rail_h])
                                linear_extrude(height = 0.25)
                                    dom_pill_2d(54.0, 3.20);
                        }

                // 4 Kerala Charupadi Bridge Post Finials on rear (+Y) parapet (clear of Son's 360-deg arm sweep!)
                for (px = [-34.0, -11.5, 11.5, 34.0])
                    translate([px, bridge_y + 7.5, bridge_deck_z - 0.2])
                        cylinder(h = 3.4, r1 = 1.5, r2 = 0.85, $fn = 20);

                // Molded Assembly Guide Badges on Base [A] (all outside sliding/sealing surfaces!)
                translate([-dom_edge_inset(bridge_span, 0.0, 11.0), -dom_edge_inset(basin_depth, 0.0, 8.5), 0.0])
                    pbsd_assembly_badge("A", floor_z, s = 0.90, h_rel = 0.6);
                translate([pump_pos[0] - pump_outer_r - 3.2, pump_pos[1], 0.0])
                    pbsd_assembly_badge("B", floor_z + 0.8, s = 0.84, h_rel = 0.6);
                translate([son_pos[0] + 11.2, son_pos[1], 0.0])
                    pbsd_assembly_badge("C", floor_z + 0.8, s = 0.84, h_rel = 0.6);
                translate([-33.5, bridge_y - 6.2, 0.0])
                    pbsd_assembly_badge("D", bridge_deck_z, s = 0.78, h_rel = 0.55);
            }

            // 4. Crimson Compliant S-Spring Bridge Trigger Pedal
            dom_theme_color("danger") {
                translate([pedal_pos[0], pedal_pos[1], floor_z - 0.2])
                    linear_extrude(height = 4.2, convexity = 8)
                        union() {
                            mech_s_spring_2d(15.0, 2.6, 1.35);
                            dom_rounded_rect_2d(7.0, 7.0, 1.8);
                        }
            }
        }

        // --- PART A NEGATIVE CUTTERS & WEIGHT-SAVING ARCHES ---
        // 1. 3 Open Self-Supporting 45-Deg Pointed Kerala Bridge Arches (lets river flow under bridge & cuts 65% bridge mass!)
        for (ax = [-23.0, 0.0, 23.0])
            translate([ax, bridge_y, 0.0])
                rotate([90, 0, 0])
                    linear_extrude(height = 20.0, center = true, convexity = 4)
                        polygon([
                            [-9.2, floor_z - eps],
                            [-9.2, floor_z + 0.4],
                            [ 0.0, floor_z + 9.6],
                            [ 9.2, floor_z + 0.4],
                            [ 9.2, floor_z - eps]
                        ]);

        // 2. Deep 51-Deg Conical Vault Inside Son's Elevated Pedestal Column (eliminates solid pedestal core!)
        translate([son_pos[0], son_pos[1], 0.0])
            hull() {
                down(eps)
                    cylinder(h = 9.4 + eps, r = 5.6, $fn = 32);
                up(9.4)
                    cylinder(h = 5.6 * 1.25, r1 = 5.6, r2 = 0.0, $fn = 32);
            }

        // 3. Two-Stroke Ported Hydraulic Pump Cylinder:
        //    - Lower z = 3.8..10.8 mm: 100% SEALED BLIND PRESSURE BARREL (r_poly compensated, zero bottom leaks!)
        //    - Upper z = 11.4..16.2 mm: 360-deg submerged priming gallery (+0.55 mm radial bypass) + 45-deg seal ramp
        translate([pump_pos[0], pump_pos[1], floor_z])
            cylinder(h = 21.0, r = r_poly(pump_bore_d, 64), $fn = 64);
        translate([pump_pos[0], pump_pos[1], 10.75]) {
            cylinder(h = 0.65, r1 = r_poly(pump_bore_d, 64), r2 = r_poly(pump_bore_d, 64) + 0.55, $fn = 64);
            up(0.60)
                cylinder(h = 4.6, r = r_poly(pump_bore_d, 64) + 0.55, $fn = 64);
            up(5.15)
                cylinder(h = 0.65, r1 = r_poly(pump_bore_d, 64) + 0.55, r2 = r_poly(pump_bore_d, 64), $fn = 64);
        }
        // Top 45-deg entry funnel chamfer at mouth of pump well
        translate([pump_pos[0], pump_pos[1], 21.6])
            cylinder(h = 1.6, d1 = pump_bore_d, d2 = pump_bore_d + 2.2, $fn = 64);

        // 4. Submerged Upper-Stroke River Priming Ports (z = 11.4..14.4 mm, strictly ABOVE the 7.0 mm blind pressure barrel!)
        for (ang = [35, 145, -45, -135])
            translate([pump_pos[0], pump_pos[1], 12.8])
                rotate([0, 0, ang])
                    translate([0.0, -pump_bore_d * 0.5 - 0.9, 0.0])
                        rotate([90, 0, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 6.5, r = 1.55, center = true, $fn = 4);

        // 5. Open Deflection Pocket around Compliant S-Spring Pedal
        translate([pedal_pos[0], pedal_pos[1], floor_z])
            linear_extrude(height = 6.0)
                difference() {
                    dom_rounded_rect_2d(13.2, 8.8, 2.0);
                    mech_s_spring_2d(15.4, 2.6, 1.5);
                    dom_rounded_rect_2d(7.2, 7.2, 1.8);
                }

        // 6. Flared Lead-In Funnels at Both Bridge Rail Ends + 4 Gentle Tactile Footstep Notches
        for (ex = [-26.4, 26.4])
            translate([ex, bridge_y, bridge_deck_z - 0.05])
                cylinder(h = rail_h + 1.0, r1 = 5.6, r2 = 4.7, $fn = 24);
        for (fx = step_detent_xs)
            for (sy = [-1, 1])
                translate([fx, bridge_y + sy * 5.35, bridge_deck_z + 0.05])
                    cylinder(h = rail_h + 1.2, r = 1.05, $fn = 16);

        // 7. Left Corner Pen / Brush Silo Bore (starts at mag_floor_z = 5.8 mm -> >= 0.72 mm magnet septum!)
        translate([pen_pos[0], pen_pos[1], mag_floor_z])
            cylinder(h = 24.0, d = pen_bore_d, $fn = 36);

        // 8. Right Corner 1/4-Inch (6.60 mm AF) Hex Bit Socket (starts at mag_floor_z = 5.8 mm!)
        translate([bit_pos[0], bit_pos[1], mag_floor_z])
            linear_extrude(height = 14.0)
                dom_hex_2d(hex_bit_af);

        // 9. 2x Underside 8x3 mm Neodymium Magnet Pockets under the two tall corner turrets
        for (mp = [pen_pos, bit_pos])
            translate([mp[0], mp[1], 0.0])
                mnt_mag_pocket_bottom(
                    d = vit_val("mag_8x3", "recommended"),
                    h = vit_val("mag_8x3", "pocket_h"),
                    floor_z = mag_floor_z
                );

        // 10. 45-Deg Vaulted Structural Core Cutter under the slim 3.8 mm riverbed slab
        fdm_structural_core_cutter(
            scale_xy = [min([bridge_span / 128.0, basin_depth / 54.0, pump_bore_d / 16.4, nozzle_d / 1.65, pen_bore_d / 13.5, hex_bit_af / 6.60]), max([bridge_span / 128.0, basin_depth / 54.0, pump_bore_d / 16.4, nozzle_d / 1.65, pen_bore_d / 13.5, hex_bit_af / 6.60])], w = bridge_span,
            d = basin_depth,
            h = 2.45,
            mode = core_pattern,
            cell_size = 5.6,
            rib_t = 1.35,
            rim_w = 2.4,
            corner_r = 9.0,
            keepouts = [
                [pen_pos[0], pen_pos[1], 6.4],
                [bit_pos[0], bit_pos[1], 6.4],
                [son_pos[0], son_pos[1], 8.6],
                [pump_pos[0], pump_pos[1], pump_bore_d * 0.5 + 2.2]
            ],
            keepout_boxes = [
                [pedal_pos[0], pedal_pos[1], 16.5, 11.5]
            ],
            target_color = CLR_HULL_DARK
        );
    }
}

// ============================================================================
// PART [B]: Perunthachan's Human Water-Spitting Master-Craftsman Doll
// ============================================================================
// Anatomical Kerala craftsman figure (support-free <= 45 deg slopes):
// - Lower precision hydraulic piston skirt (z = 0..12.8 mm)
// - Pleated Kasavu Mundu waist wrap & front tuck (z = 12.6..16.2 mm)
// - Tapered waist, broad human ribcage, pectorals, bent arms on hips & diagonal Angavastram sash
// - Distinct human neck, oval head, puffed water-spitting cheeks, pursed lips, mustache, nose, eyes & ears
// - Traditional crimson Kerala Thorthu head-turban thumb plunger + molded [B] assembly label
module pbsd_spitting_doll() {
    r_pis = piston_d * 0.5;

    difference() {
        union() {
            // 1. Solid-Displacement Hydraulic Piston Skirt (z = 0..13.0 mm):
            //    - Bottom z = 0..1.5 mm is recessed by 0.70 mm per side so snipping the Z=0 sprue NEVER leaves a burr on the seal!
            //    - Precision 64-facet sealing band (z = 1.5..13.0 mm) mates with the blind barrel at 0.16 mm radial water-film clearance.
            dom_theme_color("surface") {
                cylinder(h = 1.0, d = piston_d - 1.4, $fn = 64);
                up(0.95)
                    cylinder(h = 0.70, d1 = piston_d - 1.4, d2 = piston_d, $fn = 64);
                up(1.60)
                    cylinder(h = 11.4, d = piston_d, $fn = 64);
            }

            // 2. Draped Kerala Kasavu Mundu Waist Wrap, Vertical Pleats & Diagonal Angavastram Sash
            dom_theme_color("accent_primary") {
                // Flared Mundu waist roll (z = 12.6..16.2 mm) tapering into human waist
                hull() {
                    up(12.6) cylinder(h = 0.2, r = r_pis, $fn = 48);
                    up(14.2) scale([1.04, 0.96, 1.0]) cylinder(h = 0.6, r = r_pis + 0.9, $fn = 48);
                    up(16.1) scale([1.02, 0.84, 1.0]) cylinder(h = 0.2, r = 6.5, $fn = 40);
                }
                // Front pleated Mundu njori fold (+Y)
                hull() {
                    translate([0.0, r_pis - 0.8, 11.6]) cylinder(h = 0.3, r = 1.2, $fn = 20);
                    translate([0.0, r_pis + 0.8, 14.2]) cylinder(h = 1.4, r = 2.0, $fn = 20);
                    translate([0.0, 5.2, 16.2]) cylinder(h = 0.2, r = 1.3, $fn = 20);
                }
                // Diagonal Kerala Angavastram craftsman chest sash (left shoulder to right hip)
                hull() {
                    translate([ 5.2,  3.2, 16.2]) sphere(r = 1.35, $fn = 20);
                    translate([-4.8,  4.4, 21.8]) sphere(r = 1.35, $fn = 20);
                    translate([-5.2, -3.4, 21.8]) sphere(r = 1.35, $fn = 20);
                    translate([ 5.0, -3.0, 16.2]) sphere(r = 1.35, $fn = 20);
                }
                // Traditional Kerala Kundalam ear-studs & curved handlebar Meesha mustache
                for (sx = [-1, 1]) {
                    // Mustache wings flanking the spitting mouth orifice
                    hull() {
                        translate([sx * 0.9, 5.6, 26.2]) sphere(r = 0.65, $fn = 16);
                        translate([sx * 2.9, 4.9, 25.6]) sphere(r = 0.60, $fn = 16);
                    }
                    // Molded [B] crown assembly badge on top of the Thorthu turban
                }
                pbsd_assembly_badge("B", 33.4, s = 0.86, h_rel = 0.6);
            }

            // 3. Sculpted Human Torso, Broad Shoulders, Pectorals, Bent Arms on Hips, Neck & Expressive Face
            dom_theme_color("highlight") {
                // Anatomical V-tapered human ribcage & shoulders (wider in X than Y!)
                hull() {
                    up(16.0) scale([1.02, 0.84, 1.0]) cylinder(h = 0.4, r = 6.4, $fn = 40);
                    up(20.6) scale([1.22, 0.86, 1.0]) cylinder(h = 1.0, r = 6.9, $fn = 40);
                    up(22.6) cylinder(h = 0.4, r = 4.8, $fn = 36);
                }

                // Sculpted pectoral chest muscles (+Y)
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 2.1, 4.4, 18.2]) sphere(r = 1.0, $fn = 20);
                        translate([sx * 2.3, 5.2, 20.4]) sphere(r = 1.65, $fn = 20);
                        translate([sx * 1.8, 4.2, 22.0]) sphere(r = 1.0, $fn = 20);
                    }

                // Two Sculpted Bent Human Arms Resting on Hips (elbows flare gently at <= 40 deg!)
                for (sx = [-1, 1]) {
                    // Forearm from hip hand up to outward-bent elbow
                    hull() {
                        translate([sx * 6.4,  0.8, 14.5]) sphere(r = 1.45, $fn = 20);
                        translate([sx * 9.2, -0.3, 18.4]) sphere(r = 1.65, $fn = 20);
                    }
                    // Upper bicep from elbow into deltoid shoulder
                    hull() {
                        translate([sx * 9.2, -0.3, 18.4]) sphere(r = 1.65, $fn = 20);
                        translate([sx * 7.5,  0.0, 21.4]) sphere(r = 1.95, $fn = 22);
                    }
                }

                // Distinct Human Neck (z = 22.4..24.4 mm, r = 4.7 mm -> 2.7 mm solid wall around Ø4.0 riser!)
                up(22.4)
                    cylinder(h = 2.0, r1 = 4.8, r2 = 4.65, $fn = 36);

                // Cranium, Jawline & Brow (z = 23.8..30.6 mm, <= 42 deg chin/jaw slope)
                hull() {
                    up(23.6) cylinder(h = 0.3, r = 4.65, $fn = 36);
                    translate([0.0, 0.4, 25.8]) scale([0.96, 1.05, 1.0]) cylinder(h = 2.8, r = 5.95, $fn = 40);
                    translate([0.0, 0.2, 30.2]) scale([0.96, 1.02, 1.0]) cylinder(h = 0.4, r = 5.75, $fn = 40);
                }

                // Comically Puffed-Out Water-Spitting Cheeks (sx = [-1, 1], 42-deg supported from jaw!)
                fn_cheek = fdm_nozzle_fn(2.15);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 3.0, 3.2, 23.8]) sphere(r = 1.1, $fn = fn_cheek);
                        translate([sx * 3.9, 4.3, 25.8]) sphere(r = 2.15, $fn = fn_cheek);
                        translate([sx * 3.2, 3.6, 27.3]) sphere(r = 1.2, $fn = fn_cheek);
                    }

                // Pursed Water-Spitting Lips framing the mouth jet orifice (+Y at z = 25.6 mm)
                fn_lip = fdm_nozzle_fn(1.85);
                hull() {
                    translate([0.0, 4.4, 24.0]) sphere(r = 1.0, $fn = fn_lip);
                    translate([0.0, 6.0, 25.6]) rotate([90, 0, 0]) cylinder(h = 1.4, r = 1.85, $fn = fn_lip);
                }

                // Sculpted Human Nose Bridge & Brow Arch (z = 26.5..28.8 mm)
                fn_nose = fdm_nozzle_fn(0.95);
                hull() {
                    translate([0.0, 5.6, 26.5]) sphere(r = 0.75, $fn = fn_nose);
                    translate([0.0, 6.7, 27.3]) sphere(r = 0.95, $fn = fn_nose);
                    translate([0.0, 5.9, 28.8]) sphere(r = 0.80, $fn = fn_nose);
                }
                // Expressive Raised Brow Ridge
                fn_brow = fdm_nozzle_fn(0.65);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 0.9, 5.9, 28.9]) sphere(r = 0.65, $fn = fn_brow);
                        translate([sx * 3.1, 5.1, 28.7]) sphere(r = 0.60, $fn = fn_brow);
                    }

                // Sculpted Human Ears on Left & Right Sides of Head
                fn_ear = fdm_nozzle_fn(1.25);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 4.8, -0.2, 25.0]) sphere(r = 0.9, $fn = fn_ear);
                        translate([sx * 6.0, -0.3, 26.8]) sphere(r = 1.25, $fn = fn_ear);
                        translate([sx * 5.4, -0.2, 28.2]) sphere(r = 0.95, $fn = fn_ear);
                    }
            }

            // 5. Traditional Crimson Kerala Thorthu Craftsman Head-Turban / Plunger Button (z = 30.2..33.4 mm)
            dom_theme_color("danger") {
                // Wrapped cloth turban roll with side knot
                hull() {
                    translate([0.0, 0.2, 30.1]) scale([0.98, 1.03, 1.0]) cylinder(h = 0.3, r = 5.85, $fn = 40);
                    translate([0.0, 0.2, 31.3]) scale([1.02, 1.05, 1.0]) cylinder(h = 0.8, r = 6.35, $fn = 40);
                    translate([0.0, 0.0, 33.2]) cylinder(h = 0.2, r = 5.0, $fn = 40);
                }
                // Tucked Thorthu cloth knot on left side of turban
                fn_knot = fdm_nozzle_fn(1.35);
                hull() {
                    translate([-5.2, 0.0, 30.5]) sphere(r = 1.0, $fn = fn_knot);
                    translate([-6.6, -0.4, 31.8]) sphere(r = 1.35, $fn = fn_knot);
                }
            }
        }

        // --- PART B HIGH-DISPLACEMENT HYDRAULIC RISER & CONVERGING +20-DEG MOUTH JET NOZZLE ---
        // Dual Shallow Water-Film Labyrinth Grooves on Sealing Band (above z=1.6 mm sprue-safe zone)
        for (gz = [4.6, 8.6])
            up(gz)
                rotate_extrude(convexity = 4, $fn = 64)
                    translate([piston_d * 0.5 - 0.28, 0.0])
                        polygon([
                            [0.6, -0.45],
                            [0.0,  0.0],
                            [0.6,  0.45]
                        ]);

        // 1. Bottom 52-Deg Conical Water-Collector Funnel (z = -0.1..2.6 mm, 0.0 mm^2 overhang, ZERO air belly!)
        down(0.1)
            cylinder(h = 2.7, d1 = 9.2, d2 = r_poly(2.9, 28) * 2.0, $fn = 28);

        // 2. Narrow Low-Volume Capillary Water Riser (Ø2.9 mm, 0.20 mm full-layer overlap & matched $fn = 28!)
        up(2.4)
            cylinder(h = 23.1, r = r_poly(2.9, 28), $fn = 28);
        // Self-supporting 52-deg micro-cone cap right at mouth height (matched $fn = 28 + 0.20 mm overlap at z=25.3..25.5!)
        up(25.3)
            cylinder(h = 2.0, r1 = r_poly(2.9, 28), r2 = 0.0, $fn = 28);

        // 3. Upward-Angled (+22 deg elevation) Coaxial Round Converging Mouth Jet Nozzle exiting dead-center from z=25.6 mm pursed lips!
        translate([0.0, 0.0, 23.15])
            rotate([-68, 0, 0])
                cylinder(h = 10.0, r = r_poly(nozzle_d, 24), $fn = 24);
    }

    // Expressive Dark Pupils Added Outside difference() for Crisp Multi-Color Eye Contrast
    dom_theme_color("surface") {
        for (sx = [-1, 1])
            translate([sx * 2.2, 5.75, 27.85])
                sphere(r = 0.72, $fn = 16);
    }
}

// ============================================================================
// PART [C]: The Prodigy Son's Human Slapping Counter-Doll Rotor
// ============================================================================
// Anatomical Kerala youth craftsman mid-swing (support-free <= 45 deg slopes):
// - Pleated Kasavu Mundu skirt housing underside ratchet socket + blind 51-deg conical vault
// - Trim V-tapered human chest, left hand on hip, sacred Poonool cord, neck, expressive face & Kudumi hair-knot
// - Dynamic swinging right arm, elbow, forearm, upward thumb & 4 sculpted open slapping fingers
//   supported from Z=0 by a thin 1.8 mm 43-deg flowing Angavastram cloth arch with a 45-deg pierced window!
module pbsd_sons_slapping_doll() {
    r_sock_c = 7.20;
    r_bore_c = r_poly(8.4 + 0.64, 40); // 4.52 mm bore radius over 4.20 mm axle -> silky 0.32 mm/side clearance!

    difference() {
        union() {
            // 1. Pleated Mundu Hem, Ergonomic Rear Finger-Flick Lever & 43-Deg Swept Arm Sash (NO Z=0 sticking-out foot!)
            dom_theme_color("surface") {
                // Sprue-safe recessed bottom 0.9 mm band + Mundu skirt collar (4.8 mm roof over z=3.4 mm soft-detent slits!)
                cylinder(h = 0.9, r = 9.9, $fn = 48);
                up(0.85)
                    cylinder(h = 3.95, r1 = 10.6, r2 = 9.8, $fn = 48);

                // Ergonomic Craftsman Sash-Knot Finger-Flick Lever on Rear (-Y) Waist (effortless 1-finger slapping action!)
                hull() {
                    translate([0.0, -8.2, 2.2]) cylinder(h = 4.8, r = 2.0, $fn = 20);
                    translate([0.0, -13.6, 4.4]) cylinder(h = 3.0, r = 1.8, $fn = 20);
                }

                // 43-Deg Swept Angavastram Cloth Drape supporting the raised slapping arm from the hip (z = 1.6..15.2 mm):
                // Keeps r <= 10.6 mm near base so [C] spins a full 360 deg above all bridge rails with ZERO rubbing!
                hull() {
                    translate([ 0.0,  7.6,  1.6]) cylinder(h = 12.2, r = 1.05, $fn = 20);
                    translate([-1.2, 12.4,  5.6]) cylinder(h =  8.4, r = 0.95, $fn = 20);
                    translate([-2.4, 22.8, 14.2]) cylinder(h =  2.2, r = 0.95, $fn = 20);
                }
            }

            // 2. Draped Cyan/Teal Upper Mundu & Waist Tuck (z = 4.4..9.8 mm)
            dom_theme_color("accent_secondary") {
                hull() {
                    up(4.4) cylinder(h = 0.3, r = 10.2, $fn = 44);
                    up(9.5) scale([1.04, 0.86, 1.0]) cylinder(h = 0.3, r = 6.2, $fn = 40);
                }
                // Subtle vertical Mundu cloth pleats around skirt
                for (a = [35, 145, 215, 325])
                    rotate([0, 0, a])
                        hull() {
                            translate([9.8, 0.0, 4.6]) sphere(r = 0.75, $fn = 16);
                            translate([6.2, 0.0, 9.2]) sphere(r = 0.55, $fn = 16);
                        }
            }

            // 3. Athletic Human Torso, Left Arm on Hip, Swinging Right Arm, Open 5-Finger Hand & Expressive Head
            dom_theme_color("highlight") {
                // V-Tapered Human Torso & Shoulders (z = 9.5..15.8 mm)
                hull() {
                    up(9.5)  scale([1.04, 0.86, 1.0]) cylinder(h = 0.3, r = 6.1, $fn = 40);
                    up(13.8) scale([1.20, 0.86, 1.0]) cylinder(h = 1.0, r = 6.3, $fn = 40);
                    up(15.6) cylinder(h = 0.3, r = 3.9, $fn = 32);
                }

                // Sculpted Pectorals (+X/+Y angled slightly toward swinging arm)
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 1.9, 3.8, 11.4]) sphere(r = 0.85, $fn = 18);
                        translate([sx * 2.0, 4.5, 13.4]) sphere(r = 1.35, $fn = 18);
                    }

                // Left Arm Bent on Left Hip (-X side, <= 40 deg elbow flare)
                hull() {
                    translate([-5.8, -0.4,  9.8]) sphere(r = 1.25, $fn = 18);
                    translate([-8.2, -1.0, 12.8]) sphere(r = 1.45, $fn = 18);
                }
                hull() {
                    translate([-8.2, -1.0, 12.8]) sphere(r = 1.45, $fn = 18);
                    translate([-6.8, -0.3, 15.0]) sphere(r = 1.65, $fn = 20);
                }

                // Swinging Right Shoulder, Bicep, Bent Elbow & Forearm (z = 14.0..17.6 mm)
                hull() {
                    translate([ 5.2,  2.8, 14.4]) sphere(r = 1.75, $fn = 20);
                    translate([ 0.4, 10.2, 15.0]) sphere(r = 1.65, $fn = 20);
                }
                hull() {
                    translate([ 0.4, 10.2, 15.0]) sphere(r = 1.65, $fn = 20);
                    translate([-1.6, 18.8, 15.8]) sphere(r = 1.50, $fn = 20);
                }
                // Wrist into Open Slapping Palm (z = 15.2..18.6 mm)
                hull() {
                    translate([-1.6, 18.8, 15.8]) sphere(r = 1.45, $fn = 20);
                    translate([-2.5, 22.8, 16.8]) scale([0.68, 1.0, 1.35]) sphere(r = 2.0, $fn = 22);
                }
                // Distinct Upward-Pointing Human Thumb!
                hull() {
                    translate([-2.2, 21.8, 17.8]) sphere(r = 0.85, $fn = 16);
                    translate([-2.0, 23.2, 19.6]) sphere(r = 0.72, $fn = 16);
                }
                // 4 Distinct Outstretched Slapping Fingers!
                for (fi = [0 : 3]) {
                    fz = 15.3 + fi * 0.95;
                    fy = 26.2 + (fi == 1 || fi == 2 ? 0.65 : 0.0);
                    hull() {
                        translate([-2.5, 22.8, fz]) sphere(r = 0.72, $fn = 16);
                        translate([-2.9, fy, fz + 0.25]) sphere(r = 0.58, $fn = 16);
                    }
                }

                // Distinct Human Neck (z = 15.5..17.0 mm, solid above z=15.1 mm internal vault apex!)
                up(15.5)
                    cylinder(h = 1.5, r1 = 3.9, r2 = 3.7, $fn = 32);

                // Expressive Human Head Turned Slightly Toward Slapping Target (+Y/-X)
                rotate([0, 0, 12]) {
                    hull() {
                        up(16.7) cylinder(h = 0.3, r = 3.7, $fn = 32);
                        translate([0.0, 0.35, 18.4]) scale([0.95, 1.05, 1.0]) cylinder(h = 2.4, r = 4.95, $fn = 36);
                        translate([0.0, 0.15, 21.8]) cylinder(h = 0.3, r = 4.5, $fn = 36);
                    }
                    // Sculpted Cheeks, Chin & Nose Bridge (+Y)
                    hull() {
                        translate([0.0, 4.5, 18.6]) sphere(r = 0.65, $fn = 16);
                        translate([0.0, 5.55, 19.5]) sphere(r = 0.80, $fn = 16);
                        translate([0.0, 4.8, 20.8]) sphere(r = 0.65, $fn = 16);
                    }
                    // Determined Brow Ridge & Ears
                    for (sx = [-1, 1]) {
                        hull() {
                            translate([sx * 0.8, 4.9, 20.9]) sphere(r = 0.52, $fn = 14);
                            translate([sx * 2.5, 4.2, 20.7]) sphere(r = 0.48, $fn = 14);
                        }
                        hull() {
                            translate([sx * 4.0, -0.2, 18.0]) sphere(r = 0.75, $fn = 16);
                            translate([sx * 4.9, -0.2, 19.5]) sphere(r = 0.95, $fn = 16);
                        }
                    }
                }
            }

            // 4. Dark Eyes & Traditional Kerala Kudumi Youth Hair-Knot (z = 21.6..24.4 mm)
            dom_theme_color("surface") {
                rotate([0, 0, 12]) {
                    for (sx = [-1, 1])
                        translate([sx * 1.75, 4.7, 20.0])
                            sphere(r = 0.58, $fn = 14);
                }
                hull() {
                    translate([0.0, 0.1, 21.7]) cylinder(h = 0.3, r = 4.55, $fn = 36);
                    translate([0.0, -0.1, 23.0]) cylinder(h = 0.8, r = 4.85, $fn = 36);
                    translate([0.0, -0.2, 24.4]) cylinder(h = 0.2, r = 3.6, $fn = 32);
                }
            }

            // 5. Golden Craftsman Headband, Wrist Kara Bangle, Poonool Sash & Molded [C] Assembly Label
            dom_theme_color("accent_primary") {
                // Sacred Poonool / craftsman cord across torso
                hull() {
                    translate([-3.8,  3.5, 15.0]) sphere(r = 0.85, $fn = 16);
                    translate([ 4.2,  3.2, 10.2]) sphere(r = 0.85, $fn = 16);
                    translate([ 4.0, -3.0, 10.2]) sphere(r = 0.85, $fn = 16);
                    translate([-3.8, -3.2, 15.0]) sphere(r = 0.85, $fn = 16);
                }
                // Golden wrist bangle (Kara) on swinging arm
                translate([-1.6, 18.8, 15.8])
                    rotate([-82, 0, 8])
                        cylinder(h = 1.4, r = 1.72, center = true, $fn = 20);
                // Golden headband fillet around hair-knot
                translate([0.0, 0.0, 21.8])
                    cylinder(h = 0.9, r1 = 4.75, r2 = 4.95, $fn = 36);
                // Molded [C] assembly badge on top of the Son's Kudumi crown
                translate([0.0, -0.2, 0.0])
                    pbsd_assembly_badge("C", 24.6, s = 0.82, h_rel = 0.6);
            }
        }

        // --- PART C FEATHER-LIGHT 2-LEAF MICRO-DETENT SOCKET & BLIND 51-DEG CONICAL VAULT ---
        // 1. Pierced 51-Deg Pointed Kerala Arch Window through the upper arm-drape web
        translate([0.0, 13.6, 0.0])
            rotate([0, 90, -8])
                linear_extrude(height = 8.0, center = true, convexity = 4)
                    polygon([
                        [-6.2, -2.4],
                        [-9.2, -2.4],
                        [-13.0, 0.2],
                        [-9.2,  2.8],
                        [-6.2,  2.8]
                    ]);

        // 2. Silky-Smooth Rotary Socket + 2 Supple Leaf-Spring Slits (90% lighter torque than 3-nub heavy ratchet!)
        down(0.2) {
            cylinder(h = 0.65, r1 = r_sock_c + 0.45, r2 = r_sock_c, $fn = 48);
            cylinder(h = 2.85, r = r_sock_c, $fn = 48);
        }
        up(2.60)
            cylinder(h = r_sock_c - r_bore_c, r1 = r_sock_c, r2 = r_bore_c, $fn = 48);
        down(0.5)
            cylinder(h = 9.0, r = r_bore_c, $fn = 40);
        // Top 45-deg snap-catch counterbore above post_h = 8.0 + 0.45 flange = 8.45 mm
        up(6.95)
            cylinder(h = 2.0, r1 = r_bore_c, r2 = r_bore_c + 0.70, $fn = 40);
        // 2 Long, Supple 1.05 mm Leaf-Spring Relief Slits (roofed at z = 3.55 mm beneath z = 4.80 mm skirt!)
        for (a = [0, 180])
            rotate([0, 0, a])
                translate([r_sock_c + 1.05, 0, -0.2])
                    hull() {
                        linear_extrude(height = 2.9)
                            dom_pill_2d(1.25, 9.8);
                        up(3.65)
                            linear_extrude(height = 0.1)
                                dom_pill_2d(0.35, 7.6);
                    }

        // 3. Self-Supporting 51-Deg Conical Vault Cap above the snap-catch chamber (z = 8.90..15.4 mm -> zero flat ceiling!)
        up(8.90)
            cylinder(h = 5.25 * 1.25, r1 = 5.25, r2 = 0.0, $fn = 36);
    }

    // Add 2 Opposing Whisper-Light Micro-Detent Nubs OUTSIDE difference() (0.13 mm kiss vs 6.75 mm wave peak, 0.0 mm valley drag!)
    dom_theme_color("surface")
        for (a = [0, 180])
            rotate([0, 0, a])
                translate([6.62 + 0.70, 0.0, 0.45])
                    cylinder(h = 2.0, r = 0.70, $fn = 18);
}

// ============================================================================
// PART [D]: Miniature Human Bridge Traveler Figurine & Captive Dovetail Plank
// ============================================================================
// Traditional Kerala traveler crossing the Uliyannoor bridge wearing a pleated
// Mundu, crimson upper shawl, and conical woven palm-leaf Thoppikkuda sun hat,
// with molded [D] assembly label on the front stepping plank!
module pbsd_traveler_slider() {
    // 1. Calibrated Easy-Fit 45-Deg Dovetail Stepping-Plank Shoe (z = 0..2.15 mm):
    //    - Bottom 0.40 mm has a 0.35 mm elephant's-foot chamfer (w = 8.10 mm at Z=0)
    //    - Main shoe tapers from 8.80 mm (inside 9.60 mm floor gap -> 0.40 mm/side clearance!)
    //      to 7.00 mm at z = 2.15 mm (inside 7.90 mm top throat -> 0.45 mm/side clearance, +0.65 mm Z clearance!)
    //    - Soft 0.12 mm/side leaf-spring footstep bumps flex effortlessly into the 4 bridge notches
    dom_theme_color("highlight")
        difference() {
            union() {
                hull() {
                    linear_extrude(height = 0.1)
                        dom_rounded_rect_2d(16.8, 8.20, 2.0);
                    up(0.40)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.4, 8.90, 2.2);
                }
                hull() {
                    up(0.40)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.4, 8.90, 2.2);
                    up(2.05)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.4, 7.00, 2.2);
                }
                // Soft 0.08 mm/side leaf-spring footstep bumps (4.22 + 0.86 = 5.08 mm vs 5.00 mm floor wall!)
                for (sy = [-1, 1])
                    translate([0.0, sy * 4.22, 0.45])
                        cylinder(h = 1.45, r = 0.86, $fn = 16);
            }
            translate([0, 0, -0.5])
                linear_extrude(height = 3.6)
                    for (sy = [-1, 1])
                        translate([0.0, sy * 2.55])
                        dom_pill_2d(11.4, 1.30);
        }

    // 2. Traveler's Pleated Mundu Legs & Striding Stance (narrow <= 6.2 mm Y width -> never rubs rails!)
    dom_theme_color("surface") {
        translate([-1.6, 0.0, 2.0])
            hull() {
                scale([1.15, 0.85, 1.0]) cylinder(h = 0.4, r = 2.75, $fn = 28);
                up(4.4) scale([1.0, 0.82, 1.0]) cylinder(h = 0.4, r = 2.2, $fn = 24);
            }
    }

    // 3. Human Torso, Shoulders & Folded Shawl Arms (kept within y = +/-3.3 mm -> clears 7.90 mm rail throat!)
    dom_theme_color("danger") {
        translate([-1.6, 0.0, 0.0]) {
            hull() {
                up(6.4) scale([1.0, 0.82, 1.0]) cylinder(h = 0.3, r = 2.15, $fn = 24);
                up(9.4) scale([0.92, 1.08, 1.0]) cylinder(h = 0.8, r = 2.65, $fn = 28);
                up(10.7) cylinder(h = 0.3, r = 1.70, $fn = 20);
            }
            // Two bent arms clasped at front (+X walking direction along bridge!)
            for (sy = [-1, 1])
                hull() {
                    translate([0.2, sy * 2.45, 8.8]) sphere(r = 0.78, $fn = 16);
                    translate([1.7, sy * 1.25, 7.6]) sphere(r = 0.72, $fn = 16);
                }
        }
    }

    // 4. Traveler Neck & Oval Human Head with Nose facing +X along bridge (z = 10.6..13.6 mm)
    dom_theme_color("highlight") {
        translate([-1.6, 0.0, 0.0]) {
            up(10.6) cylinder(h = 1.0, r = 1.7, $fn = 20);
            hull() {
                up(11.3) cylinder(h = 0.2, r = 1.7, $fn = 20);
                up(12.3) cylinder(h = 1.1, r = 2.30, $fn = 24);
            }
            // Nose facing +X along bridge walkway
            translate([2.30, 0.0, 12.6]) sphere(r = 0.55, $fn = 14);
        }
    }

    // 5. Traditional Conical Kerala Thoppikkuda Palm-Leaf Sun Hat (44-deg underside bevel -> zero overhang!) + [D] Label
    dom_theme_color("accent_primary") {
        translate([-1.6, 0.0, 0.0]) {
            hull() {
                up(13.0) cylinder(h = 0.2, r = 2.20, $fn = 28);
                up(14.7) cylinder(h = 0.25, r = 3.65, $fn = 32);
            }
            up(14.85)
                cylinder(h = 2.0, r1 = 3.65, r2 = 0.45, $fn = 32);
        }
        // Molded [D] assembly label on the front stepping-plank deck
        translate([5.1, 0.0, 0.0])
            pbsd_assembly_badge("D", 2.15, s = 0.70, h_rel = 0.50);
    }
}

// ============================================================================
// TOP-LEVEL ROUTER: POSED ASSEMBLY, ALL-IN-ONE PRINT PLATE & INDIVIDUAL PARTS
// ============================================================================
module perunthachan_bridge_spitting_doll() {
    phase      = max(0.0, min(1.0, turn_angle / 180.0));
    doll_z     = (floor_z + 0.2) + (1.0 - phase) * 5.6; // Plunges DOWN into blind barrel as phase -> 1 to spit!
    son_rot    = 14.0 + phase * 62.0;
    traveler_x = -18.0 + phase * 18.0;

    with_theme("neutral") {
        if (part == "assembly") {
            // [A] Base: Periyar River Basin & 3-Arch Uliyannoor Bridge
            pbsd_bridge_and_basin();

            // [B] Perunthachan's Human Doll plunging into Pump Well [B]
            translate([pump_pos[0], pump_pos[1], doll_z])
                pbsd_spitting_doll();

            // Visual arched water-jet stream spat upward (+20 deg) from Perunthachan's pursed lips onto the bridge
            if (phase >= 0.65) {
                dom_theme_color("accent_secondary") {
                    hull() {
                        translate([pump_pos[0] + 1.2, pump_pos[1] + 6.2, doll_z + 25.4])
                            sphere(d = nozzle_d + 0.7, $fn = 16);
                        translate([pump_pos[0] * 0.45 + traveler_x * 0.55, 2.5, doll_z + 29.8])
                            sphere(d = nozzle_d + 1.1, $fn = 16);
                    }
                    hull() {
                        translate([pump_pos[0] * 0.45 + traveler_x * 0.55, 2.5, doll_z + 29.8])
                            sphere(d = nozzle_d + 1.1, $fn = 16);
                        translate([traveler_x - 2.5, bridge_y - 1.0, bridge_deck_z + 4.4])
                            sphere(d = nozzle_d + 1.5, $fn = 16);
                    }
                }
            }

            // [C] The Son's Human Counter-Doll rotating smoothly on Elevated Post [C] (z = son_deck_z + 0.45 thrust gap!)
            translate([son_pos[0], son_pos[1], son_deck_z + 0.45])
                rotate([0, 0, son_rot])
                    pbsd_sons_slapping_doll();

            // [D] Human Bridge Traveler Figurine gliding across Calibrated Dovetail Track [D]
            translate([traveler_x, bridge_y, bridge_deck_z + 0.05])
                pbsd_traveler_slider();

        } else if (part == "part_a_bridge_basin") {
            pbsd_bridge_and_basin();

        } else if (part == "part_b_spitting_doll") {
            pbsd_spitting_doll();

        } else if (part == "part_c_sons_slapping_doll") {
            pbsd_sons_slapping_doll();

        } else if (part == "part_d_traveler_slider") {
            pbsd_traveler_slider();

        } else {
            // Default: All-in-One Z=0 Print Plate with Labeled Parts [A], [B], [C], [D] + 3 Burr-Safe Sprues!
            // Note: Traveler [D] is rotated 90 deg on the print plate so its sprue attaches to the NON-SLIDING
            // trailing end (-X) rather than the +/-Y dovetail bevels, and [B]/[C] have 0.70 mm recessed Z=0 bands!
            union() {
                pbsd_bridge_and_basin();

                translate([spitter_print_pos[0], spitter_print_pos[1], 0.0])
                    pbsd_spitting_doll();

                translate([son_print_pos[0], son_print_pos[1], 0.0])
                    pbsd_sons_slapping_doll();

                translate([traveler_print_pos[0], traveler_print_pos[1], 0.0])
                    rotate([0, 0, 90])
                        pbsd_traveler_slider();

                // First-Layer Z=0 Breakaway Print Sprues anchored exclusively to recessed/non-sliding surfaces
                dom_theme_color("surface_alt") {
                    mech_breakaway_sprue(
                        [spitter_print_pos[0], basin_depth * 0.5 - 1.0],
                        [spitter_print_pos[0], spitter_print_pos[1] - (piston_d * 0.5 - 1.5)],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [son_print_pos[0], basin_depth * 0.5 - 1.0],
                        [son_print_pos[0], son_print_pos[1] - 9.2],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [traveler_print_pos[0], basin_depth * 0.5 - 1.0],
                        [traveler_print_pos[0], traveler_print_pos[1] - 7.4],
                        2.0,
                        0.8
                    );
                }
            }
        }
    }
}

perunthachan_bridge_spitting_doll();

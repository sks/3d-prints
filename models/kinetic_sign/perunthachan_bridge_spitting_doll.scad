// ============================================================================
// Perunthachan Bridge Water-Spitting & Son's Slapping Folklore Automaton
// ============================================================================
// Inspired by the legendary Kerala master carpenter Perunthachan of Uliyannoor
// (Aithihyamala): when a traveler crosses the Uliyannoor wooden bridge over
// the Periyar river, Perunthachan's mechanical doll dips into the river to
// draw water and pops up at mid-span to spit a water jet onto the bridge—while
// the counter-doll secretly added by his prodigy son swings its open hand
// across to slap Perunthachan's puffed cheek!
// Real-Life Hook: A functional 3D-printable Kerala folklore automaton with sculpted human characters and molded A/B/C/D assembly labels that works dry as a clicky kinetic desk toy and pumps a real jet of water across the bridge when you fill the river basin.
// Problem Solved: Ordinary desk fidgets and pen holders lack cultural storytelling, expressive human characters, foolproof labeled assembly, and real hydraulic-mechanical action.
// How to Use at Home: Snip the 3 Z=0 breakaway sprues and match the molded gold letters—drop Doll [B] into Pump Well [B], snap Doll [C] onto Ratchet Post [C], and slide Traveler [D] into Bridge Track [D] on Base [A]. Pour 30 mL of water into the Periyar river basin and press Perunthachan's [B] turban to spit water onto the bridge while clicking the Son [C] around to slap his cheek!
// What Fits: 30-35 mL water reservoir in the river basin, 1x everyday pen/stylus/brush (13.5 mm bore), 1/4" hex driver bits (6.60 mm AF) & 2x 8x3 mm underside magnets.
// Best Spot at Home: Living Room Curio Shelf, Maker Workbench & Study Desk
// ============================================================================
//
// LABELED PART MANIFEST & 60-SECOND ASSEMBLY GUIDE:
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
nozzle_d = 1.8; // [1.4:0.1:2.4]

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
cyl_wall_t    = max(1.60, fdm_shape_wall_t("cyl", 24.0, "structural")); // 1.60 mm hoop wall
floor_z       = 3.8; // Slim riverbed slab (leaves 1.35 mm = 7 solid layers above 2.45 mm vaulted core)
mag_floor_z   = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm septum only inside magnet corner turrets
rim_top_z     = 13.6;
bridge_deck_z = 15.4;

pump_pos   = [-16.0, -8.5];
son_pos    = [ 18.0, -8.5];
pedal_pos  = [  1.0, -18.5];
pen_pos    = [-(bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 12.0];
bit_pos    = [ (bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 12.0];
bridge_y   = 11.5;
rail_h     = 2.5;
piston_d   = pump_bore_d - 0.45;

// Side-by-side Z=0 print plate positions for the 3 moving automaton sub-assemblies
spitter_print_pos  = [-36.0, basin_depth * 0.5 + 17.0];
son_print_pos      = [  0.0, basin_depth * 0.5 + 17.0];
traveler_print_pos = [ 36.0, basin_depth * 0.5 + 17.0];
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
                    translate([sx * 41.5, bridge_y, floor_z - 0.2])
                        linear_extrude(height = 5.4, convexity = 6)
                            difference() {
                                dom_rounded_rect_2d(9.0, 14.4, 1.8);
                                dom_rounded_rect_2d(5.6, 11.0, 1.0);
                            }
                    translate([sx * 40.0, bridge_y, floor_z + 5.0])
                        linear_extrude(height = 5.0, convexity = 6)
                            dom_rounded_rect_2d(6.0, 14.4, 1.6);
                }

                // Open-Arch Uliyannoor Wooden Bridge Span (carved below by 3x 45-deg vaulted river arches!)
                translate([0.0, bridge_y, floor_z - 0.2])
                    linear_extrude(height = bridge_deck_z - floor_z + 0.2, convexity = 8)
                        dom_rounded_rect_2d(78.0, 15.6, 3.0);

                // PORT [B] — Slim Cylindrical Hoop Water-Pump Well (1.60 mm wall, z = 3.6..20.4 mm)
                translate([pump_pos[0], pump_pos[1], floor_z - 0.2])
                    cylinder(h = 16.8, d = pump_bore_d + 2.0 * cyl_wall_t, $fn = 48);

                // PORT [C] — Slim Hollow-Vaulted Pedestal Island for Son's Counter-Doll (r = 8.4 mm, z = 3.6..15.4 mm)
                translate([son_pos[0], son_pos[1], floor_z - 0.2])
                    cylinder(h = bridge_deck_z - floor_z + 0.2, r = 8.4, $fn = 44);

                // Small Riverbed Port-Marker Plinths for [B] and [C] Assembly Labels
                if (assembly_labels == "yes") {
                    translate([pump_pos[0], pump_pos[1] - pump_outer_r - 2.6, floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                    translate([son_pos[0], son_pos[1] - 10.8, floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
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
                for (wy = [-21.5, -2.5])
                    translate([0.0, wy, floor_z - 0.2])
                        linear_extrude(height = 0.9, convexity = 6)
                            dom_pill_2d(62.0, 1.5);

                // Slim 1.4 mm wide perimeter bead on top of the thin basin wall
                up(rim_top_z - 0.2)
                    linear_extrude(height = 0.8, convexity = 6)
                        difference() {
                            dom_rounded_rect_2d(bridge_span - 0.4, basin_depth - 0.4, 8.8);
                            dom_rounded_rect_2d(inner_w + 0.4, inner_d + 0.4, max(1.8, 9.0 - basin_wall_t));
                        }
            }

            // 3. Brass-Gold Pump Rim, Son's 12-Tooth Ratchet, Split-Fork Axle, Dovetail Rails & [A/B/C/D] Port Labels
            dom_theme_color("accent_primary") {
                // Slim brass lip ring at top of Perunthachan's water pump cylinder
                translate([pump_pos[0], pump_pos[1], 19.0])
                    cylinder(h = 1.8, d1 = pump_bore_d + 2.0 * cyl_wall_t + 0.8, d2 = pump_bore_d + 2.0 * cyl_wall_t, $fn = 48);

                // 12-Tooth External Ratchet Gear on Son's Turret Island (z = 15.2..18.2 mm)
                translate([son_pos[0], son_pos[1], bridge_deck_z - 0.2])
                    linear_extrude(height = 3.0, convexity = 8)
                        mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);

                // Split-Fork Compliant Snap-Fit Axle Post on Son's Turret (post_h = 8.0, flange_h = 0 on shelf!)
                translate([son_pos[0], son_pos[1], 0.0])
                    mech_rotary_axle_post(
                        base_z = bridge_deck_z,
                        post_r = 4.4,
                        post_h = 8.0,
                        flange_r = 6.0,
                        flange_h = 0.0
                    );

                // Slim Captive 45-Deg Dovetail Bridge Stepping-Plank Guide Rails (z = 15.2..17.9 mm)
                for (sy = [-1, 1])
                    translate([0.0, bridge_y + sy * 5.2, bridge_deck_z - 0.2])
                        hull() {
                            linear_extrude(height = 0.4)
                                dom_pill_2d(58.0, 2.4);
                            translate([0.0, -sy * 0.75, rail_h])
                                linear_extrude(height = 0.3)
                                    dom_pill_2d(58.0, 3.9);
                        }

                // 4 Slim Kerala Charupadi Bridge Post Finials
                for (px = [-34.0, -11.5, 11.5, 34.0])
                    translate([px, bridge_y + 6.8, bridge_deck_z - 0.2])
                        cylinder(h = 3.8, r1 = 1.8, r2 = 1.0, $fn = 20);

                // Molded Assembly Guide Badges on Base [A] showing exact mating sockets [B], [C], [D]
                translate([-53.0, -18.5, 0.0])
                    pbsd_assembly_badge("A", floor_z, s = 0.90, h_rel = 0.6);
                translate([pump_pos[0], pump_pos[1] - pump_outer_r - 2.6, 0.0])
                    pbsd_assembly_badge("B", floor_z + 0.8, s = 0.84, h_rel = 0.6);
                translate([son_pos[0], son_pos[1] - 10.8, 0.0])
                    pbsd_assembly_badge("C", floor_z + 0.8, s = 0.84, h_rel = 0.6);
                translate([-34.2, bridge_y, 0.0])
                    pbsd_assembly_badge("D", bridge_deck_z, s = 0.84, h_rel = 0.6);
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

        // 2. Deep 51-Deg Conical Vault Inside Son's Pedestal Column (eliminates solid pedestal core!)
        translate([son_pos[0], son_pos[1], 0.0])
            hull() {
                down(eps)
                    cylinder(h = 6.4 + eps, r = 5.6, $fn = 32);
                up(6.4)
                    cylinder(h = 5.6 * 1.24, r1 = 5.6, r2 = 0.0, $fn = 32);
            }

        // 3. Precision Water-Pump Cylinder Bore (floor at z = floor_z = 3.8 mm) + Top Lead-In Chamfer
        translate([pump_pos[0], pump_pos[1], floor_z])
            cylinder(h = 20.0, d = pump_bore_d, $fn = 48);
        translate([pump_pos[0], pump_pos[1], 19.6])
            cylinder(h = 1.4, d1 = pump_bore_d, d2 = pump_bore_d + 1.8, $fn = 48);

        // 4. Dual Bottom 45-Deg Teardrop River-to-Pump Water Intake Ports (z = 3.8..7.2 mm)
        for (ang = [0, -90])
            translate([pump_pos[0], pump_pos[1], floor_z + 1.7])
                rotate([0, 0, ang])
                    translate([0.0, -pump_bore_d * 0.5 - 0.8, 0.0])
                        rotate([90, 0, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 6.0, r = 1.8, center = true, $fn = 4);

        // 5. Open Deflection Pocket around Compliant S-Spring Pedal
        translate([pedal_pos[0], pedal_pos[1], floor_z])
            linear_extrude(height = 6.0)
                difference() {
                    dom_rounded_rect_2d(13.2, 8.8, 2.0);
                    mech_s_spring_2d(15.4, 2.6, 1.5);
                    dom_rounded_rect_2d(7.2, 7.2, 1.8);
                }

        // 6. 4 Tactile Footstep Detent Notches along Bridge Captive Dovetail Rails
        for (fx = step_detent_xs)
            for (sy = [-1, 1])
                translate([fx, bridge_y + sy * 4.0, bridge_deck_z + 0.1])
                    cylinder(h = rail_h + 1.5, r = 1.05, $fn = 16);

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
            w = bridge_span,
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
            // 1. Lower Hydraulic Piston Skirt (z = 0..12.8 mm) with Z=0 elephant's-foot chamfer
            dom_theme_color("surface") {
                hull() {
                    cylinder(h = 0.1, d = piston_d - 0.9, $fn = 48);
                    up(0.6)
                        cylinder(h = 12.2, d = piston_d, $fn = 48);
                }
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
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 3.0, 3.2, 23.8]) sphere(r = 1.1, $fn = 20);
                        translate([sx * 3.9, 4.3, 25.8]) sphere(r = 2.15, $fn = 24);
                        translate([sx * 3.2, 3.6, 27.3]) sphere(r = 1.2, $fn = 20);
                    }

                // Pursed Water-Spitting Lips framing the mouth jet orifice (+Y at z = 25.6 mm)
                hull() {
                    translate([0.0, 4.4, 24.0]) sphere(r = 1.0, $fn = 20);
                    translate([0.0, 6.0, 25.6]) rotate([90, 0, 0]) cylinder(h = 1.4, r = 1.85, $fn = 24);
                }

                // Sculpted Human Nose Bridge & Brow Arch (z = 26.5..28.8 mm)
                hull() {
                    translate([0.0, 5.6, 26.5]) sphere(r = 0.75, $fn = 18);
                    translate([0.0, 6.7, 27.3]) sphere(r = 0.95, $fn = 18);
                    translate([0.0, 5.9, 28.8]) sphere(r = 0.80, $fn = 18);
                }
                // Expressive Raised Brow Ridge
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 0.9, 5.9, 28.9]) sphere(r = 0.65, $fn = 16);
                        translate([sx * 3.1, 5.1, 28.7]) sphere(r = 0.60, $fn = 16);
                    }

                // Sculpted Human Ears on Left & Right Sides of Head
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 4.8, -0.2, 25.0]) sphere(r = 0.9, $fn = 18);
                        translate([sx * 6.0, -0.3, 26.8]) sphere(r = 1.25, $fn = 20);
                        translate([sx * 5.4, -0.2, 28.2]) sphere(r = 0.95, $fn = 18);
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
                hull() {
                    translate([-5.2, 0.0, 30.5]) sphere(r = 1.0, $fn = 18);
                    translate([-6.6, -0.4, 31.8]) sphere(r = 1.35, $fn = 18);
                }
            }
        }

        // --- PART B INTERNAL WATER CHAMBER & MOUTH SQUIRT NOZZLE ---
        // Dual Labyrinth Water-Seal Grooves on Lower Piston Skirt
        for (gz = [4.0, 8.0])
            up(gz)
                rotate_extrude(convexity = 4, $fn = 48)
                    translate([piston_d * 0.5 - 0.45, 0.0])
                        polygon([
                            [0.8, -0.60],
                            [0.0,  0.0],
                            [0.8,  0.60]
                        ]);

        // Wide Hollow Internal Water Chamber (~1.9 mm skirt wall) tapering at >= 48 deg through neck riser
        hull() {
            translate([0.0, 0.0, -0.2])
                cylinder(h = 15.2, d = piston_d - 3.8, $fn = 36);
            translate([0.0, 0.0, 21.8])
                cylinder(h = 4.2, d = 4.0, $fn = 32);
            translate([0.0, 0.0, 28.4])
                cylinder(h = 0.1, d = 0.2, $fn = 24);
        }

        // Forward Mouth Water-Jet Spitting Nozzle Orifice (z = 25.6 mm, exits cleanly through pursed lips!)
        translate([0.0, 0.0, 25.6])
            rotate([-8, 0, 0])
                translate([0.0, 3.6, 0.0])
                    rotate([90, 0, 0])
                        rotate([0, 0, 45])
                            cylinder(h = 10.0, d = nozzle_d * 1.25, center = true, $fn = 4);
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
    difference() {
        union() {
            // 1. Pleated Mundu Hem & Thin 43-Deg Flowing Angavastram Sash Support Arch under Swinging Arm
            dom_theme_color("surface") {
                // Ratchet base collar (4.6 mm height leaves 1.00 mm solid roof over z=3.6 mm relief slits!)
                cylinder(h = 4.6, r1 = 11.4, r2 = 10.4, $fn = 48);

                // Slim Z=0 stabilizing foot ribbon under the Angavastram arm-drape web (1.4 mm thick)
                linear_extrude(height = 1.4, convexity = 6)
                    hull() {
                        translate([ 0.0,  8.2]) circle(r = 2.6, $fn = 20);
                        translate([-1.5, 14.8]) circle(r = 2.0, $fn = 20);
                    }

                // Thin 1.8 mm 43-Deg Swept Angavastram Cloth Drape supporting the raised slapping arm & hand!
                // Sweeps outward from y=14.8 at z=0 to y=26.2 at z=15.0 (Δr/Δz = 0.78 <= 0.93 -> 0.0 mm^2 overhang!)
                hull() {
                    translate([ 0.0,  8.2,  0.0]) cylinder(h = 13.8, r = 1.0, $fn = 20);
                    translate([-1.5, 14.8,  0.0]) cylinder(h =  1.2, r = 0.95, $fn = 20);
                    translate([-1.8, 19.8,  6.8]) cylinder(h =  8.2, r = 0.95, $fn = 20);
                    translate([-2.6, 25.0, 14.2]) cylinder(h =  2.2, r = 0.95, $fn = 20);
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

        // --- PART C UNDERSIDE RATCHET SOCKET, BLIND 51-DEG CONICAL VAULT & PIERCED SASH ARCH ---
        // 1. Pierced 51-Deg Pointed Kerala Arch Window through the thin arm-drape web (separates arm & body visually!)
        translate([0.0, 13.0, 0.0])
            rotate([0, 90, -8])
                linear_extrude(height = 8.0, center = true, convexity = 4)
                    polygon([
                        [-1.6, -3.0],
                        [-5.4, -3.0],
                        [-9.8,  0.2],
                        [-5.4,  3.4],
                        [-1.6,  3.4]
                    ]);

        // 2. Underside 12-Tooth Ratchet Socket + Blind Snap-Catch Counterbore (z = 0..8.5 mm)
        mech_rotary_ratchet_socket(
            r_pitch = 6.8,
            tooth_h = 0.85,
            h_ratchet = 2.8,
            axle_r = 4.4,
            axle_clear = 0.25,
            total_h = 8.0
        );

        // 3. Self-Supporting 51-Deg Conical Vault Cap above the snap-catch chamber (z = 8.45..15.1 mm -> zero flat ceiling!)
        up(8.45)
            cylinder(h = 5.32 * 1.25, r1 = 5.30, r2 = 0.0, $fn = 36);
    }

    // Add 3 Inward Detent Nubs OUTSIDE difference() so the socket cutter never erases them!
    dom_theme_color("surface")
        mech_rotary_ratchet_nubs(
            r_pitch = 6.8,
            tooth_h = 0.85,
            h_nub = 2.7,
            nub_r = 0.85
        );
}

// ============================================================================
// PART [D]: Miniature Human Bridge Traveler Figurine & Captive Dovetail Plank
// ============================================================================
// Traditional Kerala traveler crossing the Uliyannoor bridge wearing a pleated
// Mundu, crimson upper shawl, and conical woven palm-leaf Thoppikkuda sun hat,
// with molded [D] assembly label on the front stepping plank!
module pbsd_traveler_slider() {
    // 1. Captive 45-Deg Dovetail Stepping-Plank Shoe with Compliant Detent Leaf-Springs (z = 0..2.4 mm)
    dom_theme_color("highlight")
        difference() {
            union() {
                hull() {
                    linear_extrude(height = 0.4)
                        dom_rounded_rect_2d(17.6, 8.6, 2.2);
                    up(2.0)
                        linear_extrude(height = 0.4)
                            dom_rounded_rect_2d(17.6, 6.8, 2.2);
                }
                for (sy = [-1, 1])
                    translate([0.0, sy * 3.8, 0.0])
                        cylinder(h = 2.2, r = 0.95, $fn = 16);
            }
            for (sy = [-1, 1])
                translate([0.0, sy * 2.0, -0.5])
                    linear_extrude(height = 3.8)
                        dom_pill_2d(10.5, 1.25);
        }

    // 2. Traveler's Pleated Mundu Legs & Striding Stance (z = 2.2..6.8 mm, shifted to x = -1.6 mm to leave [D] badge space)
    dom_theme_color("surface") {
        translate([-1.6, 0.0, 2.2])
            hull() {
                scale([1.15, 0.90, 1.0]) cylinder(h = 0.4, r = 2.9, $fn = 28);
                up(4.2) scale([1.0, 0.86, 1.0]) cylinder(h = 0.4, r = 2.3, $fn = 24);
            }
    }

    // 3. Human Torso, Shoulders & Folded Shawl Arms (z = 6.4..10.8 mm)
    dom_theme_color("danger") {
        translate([-1.6, 0.0, 0.0]) {
            hull() {
                up(6.4) scale([1.0, 0.86, 1.0]) cylinder(h = 0.3, r = 2.25, $fn = 24);
                up(9.4) scale([0.92, 1.22, 1.0]) cylinder(h = 0.8, r = 2.9, $fn = 28);
                up(10.7) cylinder(h = 0.3, r = 1.75, $fn = 20);
            }
            // Two bent arms clasped at front (+X walking direction along bridge!)
            for (sy = [-1, 1])
                hull() {
                    translate([0.2, sy * 3.2, 8.8]) sphere(r = 0.85, $fn = 16);
                    translate([1.8, sy * 1.4, 7.6]) sphere(r = 0.78, $fn = 16);
                }
        }
    }

    // 4. Traveler Neck & Oval Human Head with Nose facing +X along bridge (z = 10.6..13.6 mm)
    dom_theme_color("highlight") {
        translate([-1.6, 0.0, 0.0]) {
            up(10.6) cylinder(h = 1.0, r = 1.7, $fn = 20);
            hull() {
                up(11.3) cylinder(h = 0.2, r = 1.7, $fn = 20);
                up(12.3) cylinder(h = 1.1, r = 2.35, $fn = 24);
            }
            // Nose facing +X along bridge walkway
            translate([2.35, 0.0, 12.6]) sphere(r = 0.55, $fn = 14);
        }
    }

    // 5. Traditional Conical Kerala Thoppikkuda Palm-Leaf Sun Hat (44-deg underside bevel -> zero overhang!) + [D] Label
    dom_theme_color("accent_primary") {
        translate([-1.6, 0.0, 0.0]) {
            hull() {
                up(13.0) cylinder(h = 0.2, r = 2.25, $fn = 28);
                up(14.7) cylinder(h = 0.25, r = 3.85, $fn = 32);
            }
            up(14.85)
                cylinder(h = 2.1, r1 = 3.85, r2 = 0.45, $fn = 32);
        }
        // Molded [D] assembly label on the front stepping-plank deck
        translate([5.2, 0.0, 0.0])
            pbsd_assembly_badge("D", 2.4, s = 0.72, h_rel = 0.55);
    }
}

// ============================================================================
// TOP-LEVEL ROUTER: POSED ASSEMBLY, ALL-IN-ONE PRINT PLATE & INDIVIDUAL PARTS
// ============================================================================
module perunthachan_bridge_spitting_doll() {
    phase      = max(0.0, min(1.0, turn_angle / 180.0));
    doll_z     = (floor_z + 0.2) + phase * 3.4;
    son_rot    = 18.0 + phase * 66.0;
    traveler_x = -20.0 + phase * 18.0;

    with_theme("neutral") {
        if (part == "assembly") {
            // [A] Base: Periyar River Basin & 3-Arch Uliyannoor Bridge
            pbsd_bridge_and_basin();

            // [B] Perunthachan's Human Doll rising out of Pump Well [B]
            translate([pump_pos[0], pump_pos[1], doll_z])
                pbsd_spitting_doll();

            // Visual arched water-jet stream spat from Perunthachan's pursed lips onto the bridge (assembly preview only)
            if (phase >= 0.65) {
                dom_theme_color("accent_secondary") {
                    hull() {
                        translate([pump_pos[0], pump_pos[1] + 6.4, doll_z + 25.6])
                            sphere(d = nozzle_d + 0.7, $fn = 16);
                        translate([pump_pos[0] * 0.55 + traveler_x * 0.45, 2.0, doll_z + 27.4])
                            sphere(d = nozzle_d + 1.1, $fn = 16);
                    }
                    hull() {
                        translate([pump_pos[0] * 0.55 + traveler_x * 0.45, 2.0, doll_z + 27.4])
                            sphere(d = nozzle_d + 1.1, $fn = 16);
                        translate([traveler_x - 3.5, bridge_y - 1.0, bridge_deck_z + 4.4])
                            sphere(d = nozzle_d + 1.5, $fn = 16);
                    }
                }
            }

            // [C] The Son's Human Counter-Doll rotating on Ratchet Post [C] to slap Perunthachan's puffed cheek!
            translate([son_pos[0], son_pos[1], bridge_deck_z + 0.05])
                rotate([0, 0, son_rot])
                    pbsd_sons_slapping_doll();

            // [D] Human Bridge Traveler Figurine striding across Bridge Track [D]
            translate([traveler_x, bridge_y, bridge_deck_z + 0.15])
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
            // Default: All-in-One Z=0 Print Plate with Labeled Parts [A], [B], [C], [D] + 3 Snip Sprues
            union() {
                pbsd_bridge_and_basin();

                translate([spitter_print_pos[0], spitter_print_pos[1], 0.0])
                    pbsd_spitting_doll();

                translate([son_print_pos[0], son_print_pos[1], 0.0])
                    pbsd_sons_slapping_doll();

                translate([traveler_print_pos[0], traveler_print_pos[1], 0.0])
                    pbsd_traveler_slider();

                // First-Layer Z=0 Breakaway Print Sprues (uniting Parts [A]-[D] into 1 connected shell)
                dom_theme_color("surface_alt") {
                    mech_breakaway_sprue(
                        [spitter_print_pos[0], basin_depth * 0.5 - 1.0],
                        [spitter_print_pos[0], spitter_print_pos[1] - (piston_d * 0.5 - 1.0)],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [son_print_pos[0], basin_depth * 0.5 - 1.0],
                        [son_print_pos[0], son_print_pos[1] - 10.4],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [traveler_print_pos[0], basin_depth * 0.5 - 1.0],
                        [traveler_print_pos[0], traveler_print_pos[1] - 3.6],
                        2.0,
                        0.8
                    );
                }
            }
        }
    }
}

perunthachan_bridge_spitting_doll();

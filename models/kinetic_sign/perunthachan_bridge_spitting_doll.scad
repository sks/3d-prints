// ============================================================================
// Perunthachan Bridge Water-Spitting & Son's Slapping Folklore Automaton
// ============================================================================
// Inspired by the legendary Kerala master carpenter Perunthachan of Uliyannoor
// (Aithihyamala): when a traveler crosses the Uliyannoor wooden bridge over
// the Periyar river, Perunthachan's mechanical doll dips into the river to
// draw water and pops up at mid-span to spit a water jet onto the bridge—while
// the counter-doll secretly added by his prodigy son swings its arm across to
// slap Perunthachan's doll across the face!
// Real-Life Hook: A functional 3D-printable Kerala folklore automaton that works dry as a clicky kinetic desk toy and actually pumps and spits a jet of water across the bridge when you fill the Periyar river basin.
// Problem Solved: Ordinary desk fidgets and pen holders lack cultural storytelling and real hydraulic-mechanical interaction.
// How to Use at Home: Snip the three Z=0 breakaway sprues, drop Perunthachan's plunger doll into the river pump cylinder, snap the Son's slapping doll onto the 12-tooth ratchet axle post, and slide the Traveler stepping plank into the captive 45° dovetail bridge track. Pour 15 mL of water into the Periyar river trough and press Perunthachan's crown button to squirt water across the bridge while clicking the Son's arm around to slap him.
// What Fits: 15-20 mL water reservoir in the river basin, 1x everyday pen/stylus/brush (13.5 mm bore), 1/4" hex driver bits (6.60 mm AF) & 2x 8x3 mm underside magnets.
// Best Spot at Home: Living Room Curio Shelf, Maker Workbench & Study Desk
// ============================================================================

include <domains/std_domains.scad>

/* [Bridge & Hydraulic Pump Dimensions] */
// Overall Uliyannoor bridge and Periyar river basin span in mm
bridge_span = 144.0; // [124.0:2.0:176.0]
// Front-to-back river basin and bridge deck depth in mm
basin_depth = 64.0; // [56.0:2.0:84.0]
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
base_h      = 6.2;
pump_pos    = [-16.0, -8.0];
son_pos     = [ 18.0, -8.0];
pedal_pos   = [  1.0, -21.0];
pen_pos     = [-54.0,  12.0];
bit_pos     = [ 54.0,  12.0];
bridge_y    = 14.5;
rail_h      = 2.6;
piston_d    = pump_bore_d - 0.45;

// Side-by-side Z=0 print plate positions for the 3 moving automaton sub-assemblies
spitter_print_pos  = [-40.0, basin_depth * 0.5 + 18.0];
son_print_pos      = [  0.0, basin_depth * 0.5 + 18.0];
traveler_print_pos = [ 40.0, basin_depth * 0.5 + 18.0];
step_detent_xs     = [-18.0, -6.0, 6.0, 18.0];

module perunthachan_bridge_spitting_doll() {
    with_theme("neutral") {
        difference() { // [STRUCTURAL_WRAP_START]
            union() {
                // ============================================================
                // PART A: Uliyannoor Arch Bridge, Periyar River Water Basin,
                // Submerged Syringe-Pump Cylinder Well & Son's Ratchet Turret
                // ============================================================
                difference() {
                    union() {
                        // 1. Granite Riverbed Foundation, Water Trough Walls,
                        //    Pump Well Cylinder, Bridge Abutments & Arch Piers
                        dom_theme_color("surface") {
                            // Solid Z=0..6.2 mm foundation deck (leaves >= 1.12 mm septum above 8x3 mm magnets)
                            linear_extrude(height = base_h, convexity = 8)
                                dom_rounded_rect_2d(bridge_span, basin_depth, 10.0);

                            // Watertight Periyar River Reservoir Containment Rim (z = 6.0..17.5 mm)
                            up(base_h - 0.2)
                                linear_extrude(height = 11.7, convexity = 8)
                                    difference() {
                                        dom_rounded_rect_2d(bridge_span - 8.0, basin_depth - 6.0, 8.0);
                                        translate([0.0, -4.0])
                                            dom_rounded_rect_2d(84.0, 34.0, 5.0);
                                    }

                            // Stepped Kerala Temple-Tank (Kadavu) Ghat Stairs on Left & Right River Banks
                            for (sx = [-1, 1]) {
                                translate([sx * 41.0, -4.0, base_h - 0.2])
                                    linear_extrude(height = 4.2, convexity = 6)
                                        dom_rounded_rect_2d(10.0, 26.0, 2.0);
                                translate([sx * 43.0, -4.0, base_h - 0.2])
                                    linear_extrude(height = 8.0, convexity = 6)
                                        dom_rounded_rect_2d(6.0, 26.0, 1.8);
                            }

                            // Elevated Uliyannoor Wooden Bridge Deck & Corbeled Piers (z = 6.0..17.5 mm)
                            translate([0.0, bridge_y, base_h - 0.2])
                                linear_extrude(height = 11.7, convexity = 8)
                                    dom_rounded_rect_2d(88.0, 18.0, 4.0);

                            // Submerged Vertical Water-Pump Cylinder Well Boss (z = 6.0..22.8 mm)
                            translate([pump_pos[0], pump_pos[1], base_h - 0.2])
                                cylinder(h = 16.8, d = pump_bore_d + 6.4, $fn = 48);

                            // Son's Counter-Doll Dry Pedestal Island inside River Basin (z = 6.0..17.5 mm)
                            translate([son_pos[0], son_pos[1], base_h - 0.2])
                                cylinder(h = 11.7, r = 10.6, $fn = 44);

                            // Left Abutment Nilavilakku Pen/Brush Silo Tower (z = 6.0..30.0 mm)
                            translate([pen_pos[0], pen_pos[1], base_h - 0.2])
                                cylinder(h = 24.0, d = pen_bore_d + 7.5, $fn = 44);

                            // Right Abutment Nilavilakku 1/4" Hex-Bit Pillar Boss (z = 6.0..19.5 mm)
                            translate([bit_pos[0], bit_pos[1], base_h - 0.2])
                                cylinder(h = 13.5, r = 9.4, $fn = 36);
                        }

                        // 2. Periyar River Ripple Waves & Carved Bridge Arch Reliefs (Cyan Accent)
                        dom_theme_color("accent_secondary") {
                            for (wy = [-17.5, -12.5, -7.5, -2.5])
                                translate([0.0, wy, base_h - 0.2])
                                    linear_extrude(height = 1.4, convexity = 6)
                                        dom_pill_2d(72.0, 2.2);

                            // Bridge walkway plank grooves & water-channel border trim
                            translate([0.0, bridge_y, 17.3])
                                linear_extrude(height = 1.2, convexity = 6)
                                    difference() {
                                        dom_rounded_rect_2d(84.0, 16.4, 3.2);
                                        dom_rounded_rect_2d(78.0, 11.6, 2.4);
                                    }
                        }

                        // 3. Traditional Kerala Brass-Gold Bridge Balustrades, Pump Collar,
                        //    Son's 12-Tooth Ratchet Ring, Split-Fork Axle & Captive 45-Deg Dovetail Rails
                        dom_theme_color("accent_primary") {
                            // Carved brass collar ring on top of Perunthachan's water pump well
                            translate([pump_pos[0], pump_pos[1], 21.2])
                                cylinder(h = 2.2, d1 = pump_bore_d + 7.2, d2 = pump_bore_d + 5.6, $fn = 48);

                            // 12-Tooth External Ratchet Gear on Son's Turret Island (z = 17.3..20.3 mm)
                            translate([son_pos[0], son_pos[1], 17.3])
                                linear_extrude(height = 3.0, convexity = 8)
                                    mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);

                            // Split-Fork Compliant Snap-Fit Axle Post on Son's Turret (flange_h = 0 on shelf!)
                            translate([son_pos[0], son_pos[1], 0.0])
                                mech_rotary_axle_post(
                                    base_z = 17.5,
                                    post_r = 4.4,
                                    post_h = 7.6,
                                    flange_r = 6.0,
                                    flange_h = 0.0
                                );

                            // Captive 45-Deg Dovetail Bridge Stepping-Plank Guide Rails (z = 17.3..20.1 mm)
                            for (sy = [-1, 1])
                                translate([0.0, bridge_y + sy * 5.8, 17.3])
                                    hull() {
                                        linear_extrude(height = 0.4)
                                            dom_pill_2d(62.0, 3.6);
                                        translate([0.0, -sy * 0.75, rail_h])
                                            linear_extrude(height = 0.3)
                                                dom_pill_2d(62.0, 5.1);
                                    }

                            // 4 Kerala Charupadi Bridge Post Finials along rear parapet
                            for (px = [-36.0, -12.0, 12.0, 36.0])
                                translate([px, bridge_y + 8.2, 17.3])
                                    cylinder(h = 4.2, r1 = 2.6, r2 = 1.4, $fn = 24);
                        }

                        // 4. Crimson Compliant S-Spring Bridge Trigger Pedal at Riverbank Edge
                        dom_theme_color("danger") {
                            translate([pedal_pos[0], pedal_pos[1], base_h - 0.2])
                                linear_extrude(height = 5.0, convexity = 8)
                                    union() {
                                        mech_s_spring_2d(16.0, 2.8, 1.4);
                                        dom_rounded_rect_2d(7.6, 7.6, 2.0);
                                    }
                        }
                    }

                    // --- PART A NEGATIVE CUTTERS ---
                    // 1. Precision Water-Pump Cylinder Bore (floor at z = base_h = 6.2 mm)
                    translate([pump_pos[0], pump_pos[1], base_h])
                        cylinder(h = 22.0, d = pump_bore_d, $fn = 48);

                    // Top 45-Deg Piston Entry Lead-In Chamfer at top of pump well (z = 22.2..23.6 mm)
                    translate([pump_pos[0], pump_pos[1], 22.2])
                        cylinder(h = 1.5, d1 = pump_bore_d, d2 = pump_bore_d + 2.2, $fn = 48);

                    // 2. Dual Bottom 45-Deg Teardrop River-to-Pump Water Intake Ports (z = 6.2..9.8 mm)
                    //    Lets river water fill the pump cylinder at bottom of stroke without supports!
                    for (ang = [0, -90])
                        translate([pump_pos[0], pump_pos[1], base_h + 1.8])
                            rotate([0, 0, ang])
                                translate([0.0, -pump_bore_d * 0.5 - 1.0, 0.0])
                                    rotate([90, 0, 0])
                                        rotate([0, 0, 45])
                                            cylinder(h = 8.0, r = 1.9, center = true, $fn = 4);

                    // 3. Open Deflection Pocket around Compliant S-Spring Bridge Trigger Pedal
                    translate([pedal_pos[0], pedal_pos[1], base_h])
                        linear_extrude(height = 7.0)
                            difference() {
                                dom_rounded_rect_2d(14.0, 9.6, 2.2);
                                mech_s_spring_2d(16.5, 2.8, 1.55);
                                dom_rounded_rect_2d(7.8, 7.8, 2.0);
                            }

                    // 4. 4 Tactile Footstep Detent Notches along Bridge Captive Dovetail Rails
                    for (fx = step_detent_xs)
                        for (sy = [-1, 1])
                            translate([fx, bridge_y + sy * 4.0, 17.6])
                                cylinder(h = rail_h + 2.0, r = 1.1, $fn = 16);

                    // 5. Left Abutment Pen / Brush Silo Bore (floor at z = base_h = 6.2 mm)
                    translate([pen_pos[0], pen_pos[1], base_h])
                        cylinder(h = 28.0, d = pen_bore_d, $fn = 36);

                    // 6. Right Abutment 1/4-Inch (6.60 mm AF) Hex Bit Socket (floor at z = base_h = 6.2 mm)
                    translate([bit_pos[0], bit_pos[1], base_h])
                        linear_extrude(height = 16.0)
                            dom_hex_2d(hex_bit_af);

                    // 7. 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm floor!)
                    for (mx = [pen_pos[0], bit_pos[0]])
                        translate([mx, 12.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d = vit_val("mag_8x3", "recommended"),
                                h = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // ============================================================
                // PART B: Perunthachan's Water-Spitting Bridge Doll Plunger
                // (Printed upright on Z=0 with internal 45-deg water conduit &
                //  mouth jet nozzle + lateral cheek lug for Son's slap arm)
                // ============================================================
                translate([spitter_print_pos[0], spitter_print_pos[1], 0.0]) {
                    difference() {
                        union() {
                            // 1. Lower Plunger Piston Skirt (z = 0..13.5 mm) with Z=0 elephant's-foot chamfer
                            dom_theme_color("surface") {
                                cylinder(h = 0.6, d1 = piston_d - 0.9, d2 = piston_d, $fn = 48);
                                up(0.6)
                                    cylinder(h = 12.9, d = piston_d, $fn = 48);
                            }

                            // 2. Traditional Kerala Mundu Waist Collar & Lateral Slap-Target Cheek/Shoulder Lug
                            //    (Flared at <= 45 deg from z = 13.2..16.8 mm for 0.0 mm^2 steep overhang)
                            dom_theme_color("accent_primary") {
                                up(13.2)
                                    cylinder(h = 2.2, d1 = piston_d, d2 = piston_d + 3.2, $fn = 48);
                                up(15.4)
                                    cylinder(h = 2.0, d1 = piston_d + 3.2, d2 = piston_d + 1.2, $fn = 48);

                                // Lateral Cam-Target Shoulder Lug (+X) engaged by the Son's slapping palm
                                up(13.2)
                                    hull() {
                                        cylinder(h = 0.4, d = piston_d - 0.4, $fn = 36);
                                        translate([3.2, 0.0, 2.8])
                                            cylinder(h = 2.4, r = 5.2, $fn = 28);
                                    }
                            }

                            // 3. Sculpted Master-Craftsman Torso & Angavastram Chest Sash (z = 17.2..23.2 mm)
                            dom_theme_color("highlight") {
                                up(17.2)
                                    cylinder(h = 6.0, d1 = piston_d + 1.0, d2 = piston_d - 0.6, $fn = 44);
                            }

                            // 4. Perunthachan Doll Head, Puffed Water-Spitting Cheeks & Kundalam Ears (z = 23.0..30.0 mm)
                            dom_theme_color("surface") {
                                up(23.0)
                                    cylinder(h = 7.0, d1 = piston_d - 0.4, d2 = piston_d + 0.8, $fn = 44);

                                // Prominent puffed cheeks & traditional ear ornaments (45-deg self-supporting)
                                for (sx = [-1, 1])
                                    translate([0.0, 0.0, 23.6])
                                        hull() {
                                            cylinder(h = 0.4, d = piston_d - 0.8, $fn = 32);
                                            translate([sx * (piston_d * 0.5 + 1.0), 0.0, 2.2])
                                                cylinder(h = 2.6, r = 2.4, $fn = 24);
                                        }
                            }

                            // 5. Traditional Kerala Thorthu Top-Knot / Thumb-Plunger Crown Button (z = 29.8..34.2 mm)
                            dom_theme_color("danger") {
                                up(29.8)
                                    cylinder(h = 2.2, d1 = piston_d + 0.6, d2 = piston_d - 1.6, $fn = 44);
                                up(32.0)
                                    cylinder(h = 2.2, d1 = piston_d - 1.6, d2 = 8.4, $fn = 36);
                            }
                        }

                        // --- PART B INTERNAL HYDRAULIC CONDUIT & MOUTH SQUIRT NOZZLE ---
                        // 1. Axisymmetric Labyrinth Water-Seal Grooves on Piston Skirt (z = 4.2 & 8.4 mm)
                        for (gz = [4.2, 8.4])
                            up(gz)
                                rotate_extrude(convexity = 4, $fn = 48)
                                    translate([piston_d * 0.5 - 0.45, 0.0])
                                        polygon([
                                            [0.6, -0.65],
                                            [0.0,  0.0],
                                            [0.6,  0.65]
                                        ]);

                        // 2. Bottom 45-Deg Conical Water Collection Funnel (z = -0.2..3.6 mm -> 0.0 mm^2 overhang!)
                        translate([0.0, 0.0, -0.2])
                            cylinder(h = 3.8, d1 = piston_d - 5.2, d2 = 4.4, $fn = 36);

                        // 3. Central Vertical Water Riser Conduit (d = 4.4 mm, z = 3.4..26.8 mm)
                        translate([0.0, 0.0, 3.4])
                            cylinder(h = 23.4, d = 4.4, $fn = 28);

                        // 4. Self-Supporting 45-Deg Conical Vault Roof at top of Riser (z = 26.7..29.1 mm)
                        translate([0.0, 0.0, 26.7])
                            cylinder(h = 2.4, r1 = 2.2, r2 = 0.0, $fn = 28);

                        // 5. Forward Mouth Water-Jet Spitting Nozzle Orifice (z = 26.0 mm, exits toward +Y)
                        //    45-deg diamond-teardrop cross-section ($fn = 4 rotated 45 deg) prints bridge-free!
                        translate([0.0, 0.0, 26.0])
                            rotate([-10, 0, 0])
                                translate([0.0, piston_d * 0.32, 0.0])
                                    rotate([90, 0, 0])
                                        rotate([0, 0, 45])
                                            cylinder(h = piston_d * 0.85, d = nozzle_d * 1.25, center = true, $fn = 4);
                    }
                }

                // ============================================================
                // PART C: The Son's Slapping Counter-Doll Rotor
                // (Printed right-side-up on Z=0 with underside ratchet socket,
                //  compliant relief slits, non-erased detent nubs & slapping arm)
                // ============================================================
                translate([son_print_pos[0], son_print_pos[1], 0.0]) {
                    difference() {
                        union() {
                            // 1. Rotary Ratchet Base Collar & Outstretched Slapping Arm on Z=0 (z = 0..10.8 mm)
                            //    On the print plate the arm points along +Y so it stays clear of Parts A/B/D;
                            //    when snapped onto Part A's z = 17.5 mm turret, the arm sits at z = 17.5..28.3 mm,
                            //    aligning directly with Perunthachan's face/shoulder as he pops up to spit!
                            dom_theme_color("surface") {
                                cylinder(h = 4.2, r = 12.6, $fn = 48);

                                // Outstretched Slapping Arm & Open Palm Paddle resting flat on Z=0
                                linear_extrude(height = 10.6, convexity = 6)
                                    union() {
                                        hull() {
                                            translate([0.0, 8.0])
                                                circle(r = 4.2, $fn = 24);
                                            translate([-2.5, 19.5])
                                                circle(r = 3.2, $fn = 24);
                                        }
                                        // Open Slapping Palm Paddle at r = 21.5 mm (reaches Perunthachan's cheek!)
                                        hull() {
                                            translate([-2.5, 19.5])
                                                circle(r = 3.2, $fn = 24);
                                            translate([-6.2, 22.0])
                                                circle(r = 3.6, $fn = 24);
                                        }
                                    }
                            }

                            // 2. Son's Waist Mundu & Sculpted Torso Hub (z = 4.0..15.5 mm)
                            dom_theme_color("accent_secondary") {
                                up(4.0)
                                    cylinder(h = 5.8, r1 = 11.4, r2 = 9.4, $fn = 44);
                            }

                            // 3. Son's Sculpted Head & Kerala Craftsman Crown Ring (z = 9.6..20.0 mm)
                            dom_theme_color("accent_primary") {
                                up(9.6)
                                    cylinder(h = 6.2, r1 = 9.2, r2 = 8.4, $fn = 44);
                                up(15.6)
                                    cylinder(h = 4.4, r1 = 8.8, r2 = 7.6, $fn = 40);

                                // Highlight cuff on the slapping hand paddle
                                up(10.4)
                                    linear_extrude(height = 1.6, convexity = 4)
                                        hull() {
                                            translate([-2.5, 19.5])
                                                circle(r = 3.0, $fn = 24);
                                            translate([-6.2, 22.0])
                                                circle(r = 3.4, $fn = 24);
                                        }
                            }
                        }

                        // Full Underside Ratchet Pocket, 45-Deg Cone, Snap-Catch Counterbore & 3 Relief Slits
                        mech_rotary_ratchet_socket(
                            r_pitch = 6.8,
                            tooth_h = 0.85,
                            h_ratchet = 2.8,
                            axle_r = 4.4,
                            axle_clear = 0.25,
                            total_h = 20.0
                        );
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

                // ============================================================
                // PART D: Captive 45-Deg Dovetail Bridge Traveler Stepping-Plank
                // Slider with Dual Leaf-Spring Flexure Relief Slots (Printed on Z=0)
                // ============================================================
                translate([traveler_print_pos[0], traveler_print_pos[1], 0.0]) {
                    dom_theme_color("highlight")
                        difference() {
                            union() {
                                // 45-Deg Beveled Captive Dovetail Slider Shoe (z = 0..2.6 mm)
                                hull() {
                                    linear_extrude(height = 0.4)
                                        dom_rounded_rect_2d(18.0, 9.0, 2.5);
                                    up(2.2)
                                        linear_extrude(height = 0.4)
                                            dom_rounded_rect_2d(18.0, 7.2, 2.5);
                                }
                                // Side Tactile Detent Bumps engaging Bridge Plank Notches
                                for (sy = [-1, 1])
                                    translate([0.0, sy * 4.0, 0.0])
                                        cylinder(h = 2.4, r = 1.0, $fn = 16);
                            }
                            // Compliant Leaf-Spring Flexure Relief Slots behind Detent Bumps
                            for (sy = [-1, 1])
                                translate([0.0, sy * 2.1, -0.5])
                                    linear_extrude(height = 4.0)
                                        dom_pill_2d(11.0, 1.25);
                        }

                    // Bridge Traveler Stepping Pedestal & Handle Knob (z = 2.4..9.4 mm)
                    dom_theme_color("danger")
                        up(2.4)
                            linear_extrude(height = 3.2, convexity = 4)
                                dom_rounded_rect_2d(12.4, 5.4, 1.8);

                    dom_theme_color("accent_primary")
                        up(5.4)
                            cylinder(h = 4.2, r1 = 3.4, r2 = 2.4, $fn = 28);
                }

                // ============================================================
                // First-Layer Z=0 Breakaway Print Sprues (Uniting Parts A-D into 1 Shell)
                // ============================================================
                dom_theme_color("surface_alt") {
                    mech_breakaway_sprue(
                        [spitter_print_pos[0], basin_depth * 0.5 - 1.2],
                        [spitter_print_pos[0], spitter_print_pos[1] - (piston_d * 0.5 - 1.2)],
                        2.2,
                        1.0
                    );
                    mech_breakaway_sprue(
                        [son_print_pos[0], basin_depth * 0.5 - 1.2],
                        [son_print_pos[0], son_print_pos[1] - 11.6],
                        2.2,
                        1.0
                    );
                    mech_breakaway_sprue(
                        [traveler_print_pos[0], basin_depth * 0.5 - 1.2],
                        [traveler_print_pos[0], traveler_print_pos[1] - 3.8],
                        2.2,
                        1.0
                    );
                }
            } // [STRUCTURAL_WRAP_BODY_END]
            // [STRUCTURAL_CORE_START]
            fdm_structural_core_cutter(
                w = 132.0,
                d = 54.0,
                h = 3.4,
                mode = core_pattern,
                cell_size = 5.4,
                rib_t = 1.6,
                target_color = CLR_HULL_DARK,
                offset_xy = [0.0, 0.0],
                zones = [[-16.0, 12.0, 44.0, 28.0], [18.0, 12.0, 44.0, 28.0], [0.0, -8.0, 72.0, 18.0]]
            );
            // [STRUCTURAL_CORE_END]
        } // [STRUCTURAL_WRAP_END]
    }
}

perunthachan_bridge_spitting_doll();

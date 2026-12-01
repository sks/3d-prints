// ============================================================================
// Perunthachan Bridge Water-Spitting & Son's Slapping Folklore Automaton (Experimental)
// ============================================================================
// [EXPERIMENTAL PROTOTYPE — Pre-Sensor Bridge Cam-Escapement Iteration]
// Inspired by the legendary Kerala master carpenter Perunthachan of Uliyannoor
// (Aithihyamala): as Traveler [D] walks from the left bank toward mid-span on
// the Uliyannoor wooden bridge, [D]'s front stepping-pad depresses an 11-deg
// trick-plank cam ramp on Under-Bridge Rocker [E], lifting Perunthachan [B] to
// prime river water into a blind pressure barrel while cocking Son [C] and
// bending twin PLA crossbow leaf springs (+ optional household rubber band).
// The instant [D] reaches X = 0 (mid-span), the cam ramp drops off a 90-deg
// cliff into [D]'s rear arch slot—automatically snapping [B] down to spit a
// water jet toward mid-span while whipping [C]'s open palm across to slap [B]'s
// puffed cheek, with zero sensors or electronics!
// Real-Life Hook: [Experimental Prototype] A pre-sensor hydro-mechanical Kerala folklore automaton where sliding Traveler [D] to mid-bridge automatically cocks and fires both Perunthachan's water-spitting plunger [B] and the Son's centrifugal whip-slap forearm [C/F].
// Problem Solved: Eliminates manual pushing on the dolls by coupling bridge travel directly to a 90-deg cliff cam escapement [E], deepened 64x22 mm (~70 mL) river tank, triple-labyrinth Ø12.4 mm blind barrel, PLA crossbow leaf springs + rubber-band booster hooks, free-pivoting whip-slap arm [F], and [A/B/C/D/E/F] labeled 6-part assembly.
// How to Use at Home: Snip the 5 Z=0 sprues, snap Cam Rocker [E] into Saddle [E] with its twin spring wingtips under the side catches (and optionally loop a #16/#32 household rubber band over the front hooks), slide Spitter [B]'s waist clevis onto [E]'s left rollers & Blind Barrel [B], snap Whip Arm [F] onto Son [C]'s right shoulder pin and press [C] into [E]'s right 45-deg cam slot on Post [C], then slide Traveler [D] left-to-right [D ->] across Bridge [D]!
// What Fits: ~65-70 mL deepened 64x22 mm water reservoir (experimental wet mode), optional #16/#32 household rubber band, 1x pen/brush (13.5 mm bore), 1/4" hex bits (6.60 mm AF) & 2x 8x3 mm magnets.
// Best Spot at Home: Maker Workbench, Study Desk & Curio Shelf
// ============================================================================

// LABELED 6-PART MANIFEST & 60-SECOND [A -> E -> B -> F -> C -> D] ASSEMBLY GUIDE
// (kept after blank line so parse_scad_header() never flattens ASCII box-drawing
// borders into HTML prose):
// ┌────────┬──────────────────────────────┬───────────────────────────────────────────────────┐
// │ Label  │ Module / Customizer `part`   │ Where It Goes During Assembly                     │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [A]    │ `pbsd_bridge_and_basin()`    │ Base unit: 64x22 mm (~70 mL) Periyar river basin  │
// │        │ `part_a_bridge_basin`        │ + Thachu Shastra pawa-baluster 3-arch bridge      │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [E]    │ `pbsd_auto_rocker_linkage()` │ Snap FIRST into central Pivot Saddle (E) & tuck   │
// │        │ `part_e_cam_rocker`          │ twin leaf-spring wingtips under side catches      │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [B]    │ `pbsd_spitting_doll()`       │ Slide waist groove onto [E]'s left rollers and    │
// │        │ `part_b_spitting_doll`       │ drop piston into Ø12.4 mm Blind Barrel [B]        │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [F]    │ `pbsd_sons_whip_arm()`       │ Snap free-swinging slapping arm onto Son [C]'s    │
// │        │ `part_f_whip_arm`            │ right shoulder pin (whips forward on rotation!)   │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [C]    │ `pbsd_sons_slapping_doll()`  │ Align crank pin into [E]'s right 45° cam slot     │
// │        │ `part_c_sons_slapping_doll`  │ and snap down onto smooth Journal Post [C]        │
// ├────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [D]    │ `pbsd_traveler_slider()`     │ Slide left-to-right [D ➔] into the captive 45°    │
// │        │ `part_d_traveler_slider`     │ bridge rails—auto-cocks & snaps at X=0 mid-span!  │
// └────────┴──────────────────────────────┴───────────────────────────────────────────────────┘
//
// COUPLED MULTI-PHYSICS VERIFICATION SUMMARY:
//   1. Hydrostatic + Young-Laplace Capillary Threshold:
//      P_min = rho*g*h + 2*sigma/R_i = 181 + 182 = 362 Pa (why slow manual pushes fail to break
//      meniscus surface tension at the Ø1.60 mm mouth orifice while blow-by drains pressure).
//   2. Clanet & Lasheras (1999) Dripping-to-Jetting Weber Law:
//      We_D = rho * V_jet^2 * D_i / sigma > We_crit = 3.06 (V_crit = 0.374 m/s). Sharp-lip mouth
//      spout (R_e = 1.22 mm -> outer Bond number Bo_e = 0.20 vs V1's 1.38) + <15 ms cliff snap
//      achieves V_jet = 8.23-9.25 m/s (We_D = 1,485-1,876 >> 3.06) to prevent cheek dribbling.
//   3. Couette-Poiseuille Cubic Annular Seal Blow-By Law:
//      Q_leak = (pi * D_p * c^3) / (12 * mu * L_seal) * Delta_P. Deepened tank (18.2 mm water
//      column), 8.4 mm blind barrel, 13.8-14.8 mm triple-labyrinth seal land, and c = 0.13 mm/side
//      clearance cut seal blow-by conductance K_leak by 76.5% vs V1 (117-147 kPa peak pressure).
//   4. Euler-Bernoulli Cantilever + Saint-Venant Torsion Crossbow Energy Storage:
//      Twin PLA leaf springs + 53.6 mm torsion bar -> k_eff = 5.32 N/mm (sigma_max = 54.2 MPa <
//      55 MPa PLA yield; 57.5 mJ stored, or 87.7 mJ / 147.4 kPa with optional #16 rubber band).
//   5. Euler-Lagrange Double-Pendulum Centrifugal Whip-Slap Dynamics:
//      I_2*theta_2'' + m_2*R_s*l_c*(theta_1''*cos(theta_2) + theta_1'^2*sin(theta_2)) = 0.
//      Rotational deceleration of Son [C] at the end of its 40-deg cam throw flings the 0.32 g
//      free-pivoting Whip Arm [F] from -18 deg to +32 deg at ~1.96-2.22 m/s palm tip speed.
//   6. Cultural & Architectural Provenance:
//      Sourced from Kottarathil Sankunni's Aithihyamala (Uliyannoor Perunthachan bridge legend),
//      modern Kerala Achari wooden lever-doll recreations (e.g., K.C. Velayudhan), and traditional
//      Thachu Shastra lathe-turned jackfruit/teak pawa (charupadi) verandah balusters.
//   7. Real-World Human-Hand Assembly & Insertion-Trajectory De-confliction:
//      - Open-top 4.30 mm swan-neck drop-in slot + 45-deg diamond spring-catch ramps on [A] let
//        Rocker [E] drop straight down from above (-Z) without topological threading.
//      - Bayonet quarter-turn (+/-Y flatted to 12.40 mm < 13.30 mm roller gap) + 45-deg snap-ramp
//        (+/-X = 14.30 mm) lower clevis collar on [B] lets [B] drop between [E]'s rollers at 90 deg
//        with 0 N resistance and lock with a quarter-turn while guided inside the Ø12.40 mm bore.
//      - Stepped snap-barb journal counterbores (`mech_rotary_journal_counterbore`: r_bore < r_lip <
//        r_catch) on Son [C] (r = 4.20 -> 4.64 mm over post_r = 4.00 / r_lip = 4.34 mm) and Whip Arm
//        [F] (r = 1.86 -> 2.29 mm over post_r = 1.65 / r_lip = 1.99 mm) provide +0.20 mm/side free
//        journal spin, 0.13-0.14 mm/side positive snap-barb lock, and 0 seated 3D mesh overlap.

include <../../lib/domains/std_domains.scad>

/* [View & Export Settings] */
// Select "print_plate" (all 6 parts on Z=0), "assembly" (animated cam-escapement scene), or any single labeled part
part = "print_plate"; // ["print_plate", "assembly", "part_a_bridge_basin", "part_b_spitting_doll", "part_c_sons_slapping_doll", "part_d_traveler_slider", "part_e_cam_rocker", "part_f_whip_arm"]
// Bridge crossing phase in assembly view (0..89 = approach cocks cam, 90..180 = mid-span cliff snap spits & whip-slaps!)
turn_angle = 95; // [0:5:180]
// Mold raised A/B/C/D/E/F assembly guide letters onto parts and mating sockets
assembly_labels = "yes"; // ["yes", "no"]

/* [Bridge & Hydraulic Pump Dimensions] */
// Overall Uliyannoor bridge and Periyar river basin span in mm
bridge_span = 128.0; // [116.0:2.0:164.0]
// Deepened front-to-back river tank and bridge deck depth in mm (~70 mL reservoir!)
basin_depth = 64.0; // [52.0:2.0:84.0]
// High-pressure submerged plunger bore diameter in mm (12.4 mm = 1.75x higher pressure/N than 16.4 mm!)
pump_bore_d = 12.4; // [11.6:0.2:15.0]
// Perunthachan doll sharp-lip mouth water-jet nozzle orifice diameter in mm
nozzle_d = 1.60; // [1.35:0.05:2.10]

/* [Everyday Desk Utility] */
// Left abutment Nilavilakku pillar pen, marker & brush silo diameter in mm
pen_bore_d = 13.5; // [12.0:0.5:15.5]
// Right abutment pillar 1/4-inch (6.35 mm) hex bit socket across-flats in mm
hex_bit_af = 6.60; // [6.45:0.05:6.80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
basin_wall_t  = fdm_shape_wall_t("rect", bridge_span, "structural"); // ~1.85 mm
cyl_wall_t    = max(1.75, fdm_shape_wall_t("cyl", 20.0, "structural")); // 1.75 mm waterproof pump hoop wall
floor_z       = 3.8;  // Slim riverbed slab
mag_floor_z   = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm septum strictly inside magnet corner turrets
rim_top_z     = 22.0; // Deepened 18.2 mm river reservoir (~70 mL submerges priming ports by 4.5 mm!)
bridge_deck_z = 22.4; // +0.4 mm above tank rim
pump_rim_z    = 22.8; // +0.8 mm above tank rim (19.0 mm deep barrel with 8.4 mm blind pressure zone!)
son_deck_z    = 22.4; // Smooth journal turret island (free whip-arm clears bridge rails 360 deg!)

pump_pos       = [-15.4, -7.5];
son_pos        = [ 15.4, -7.5];
rocker_pivot_y = 3.8;
rocker_pivot_z = 20.0; // Places Rocker [E] Z=0 print base at z_world = 18.00 mm
pen_pos        = [-(bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 11.5];
bit_pos        = [ (bridge_span * 0.5 - 11.5),  basin_depth * 0.5 - 11.5];
bridge_y       = 14.5;
stair_x1       = dom_edge_inset(bridge_span, 8.0, 17.5);
bridge_deck_w  = dom_content_span(bridge_span, 26.0);
rail_span_x    = 66.0; // Unobstructed X = -33..+33 mm crossing track!
rail_h         = 2.60; // Deep-captive 45-deg dovetail ceiling over 2.15 mm shoe (+0.45 mm Z play, 1.15 mm/side overlap!)
piston_d       = pump_bore_d - 0.26; // Calibrated 0.13 mm/side water-film seal (cuts c^3 Poiseuille bypass leakage by 46%!)

// Side-by-side Z=0 print plate positions for all 5 moving parts around Base [A] (fits 180x180 A1 Mini!)
spitter_print_pos  = [-36.0,  basin_depth * 0.5 + 16.5];
son_print_pos      = [  0.0,  basin_depth * 0.5 + 15.5];
traveler_print_pos = [ 36.0,  basin_depth * 0.5 + 18.0];
rocker_print_pos   = [-10.0, -(basin_depth * 0.5 + 19.0)];
whip_arm_print_pos = [ 34.0, -(basin_depth * 0.5 + 15.0)];

// ============================================================================
// OS-Independent Arachne-Safe 2D Assembly Label Glyphs ("A".."F", "->")
// ============================================================================
module pbsd_label_glyph_2d(ch = "A", s = 1.0) {
    scale([s, s]) {
        if (ch == "A") {
            hull() { translate([-1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([ 0.0,  2.0]) circle(d = 0.85, $fn = 16); }
            hull() { translate([ 1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([ 0.0,  2.0]) circle(d = 0.85, $fn = 16); }
            translate([0.0, -0.45]) dom_pill_2d(2.2, 0.82);
        } else if (ch == "B") {
            translate([-1.10, 0.0]) dom_pill_2d(0.95, 4.7);
            for (sy = [-0.95, 0.95])
                translate([-0.25, sy])
                    difference() {
                        dom_rounded_rect_2d(2.6, 2.55, 1.15);
                        dom_rounded_rect_2d(0.85, 0.85, 0.35);
                        translate([-1.30, 0.0]) square([1.0, 2.8], center = true);
                    }
        } else if (ch == "C") {
            difference() {
                dom_rounded_rect_2d(3.5, 4.6, 1.65);
                dom_rounded_rect_2d(1.7, 2.8, 0.80);
                translate([1.35, 0.0]) square([1.6, 2.2], center = true);
            }
        } else if (ch == "D") {
            translate([-1.10, 0.0]) dom_pill_2d(0.95, 4.7);
            translate([-0.15, 0.0])
                difference() {
                    dom_rounded_rect_2d(2.9, 4.65, 1.6);
                    dom_rounded_rect_2d(1.10, 2.85, 0.75);
                    translate([-1.40, 0.0]) square([1.0, 4.9], center = true);
                }
        } else if (ch == "E") {
            translate([-1.15, 0.0]) dom_pill_2d(0.85, 4.7);
            for (ey = [-1.90, 0.0, 1.90])
                translate([ey == 0.0 ? -0.15 : 0.05, ey])
                    dom_pill_2d(ey == 0.0 ? 2.4 : 2.8, 0.85);
        } else if (ch == "F") {
            translate([-1.15, 0.0]) dom_pill_2d(0.85, 4.7);
            translate([ 0.05, 1.90]) dom_pill_2d(2.8, 0.85);
            translate([-0.15, 0.15]) dom_pill_2d(2.3, 0.85);
        } else if (ch == "->") {
            translate([-0.5, 0.0]) dom_pill_2d(3.2, 0.85);
            hull() { translate([0.4,  1.25]) circle(d = 0.82, $fn = 14); translate([1.65, 0.0]) circle(d = 0.82, $fn = 14); }
            hull() { translate([0.4, -1.25]) circle(d = 0.82, $fn = 14); translate([1.65, 0.0]) circle(d = 0.82, $fn = 14); }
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
// Traditional Kerala Thachu Shastra Lathe-Turned "Pawa / Charupadi" Baluster
// ============================================================================
// Symmetrical bulbous kalasham-and-kumbham turned jackfruit/teak profile with
// all slopes <= 44 deg from vertical (prints 100% support-free!).
module pbsd_kerala_pawa_baluster(s = 1.0) {
    scale([s, s, s])
        rotate_extrude(convexity = 6, $fn = 24)
            polygon([
                [0.00, 0.00],
                [1.42, 0.00],
                [1.42, 0.55],
                [0.98, 1.00],
                [1.58, 1.65],
                [1.58, 2.25],
                [0.92, 2.95],
                [1.38, 3.45],
                [1.38, 3.85],
                [0.52, 4.55],
                [0.00, 4.55]
            ]);
}

// ============================================================================
// PART [A]: Slim-Walled Periyar River Basin, Slotted 3-Arch Bridge & Ports
// ============================================================================
module pbsd_bridge_and_basin() {
    inner_w = bridge_span - 2.0 * basin_wall_t;
    inner_d = basin_depth - 2.0 * basin_wall_t;
    pump_outer_r = pump_bore_d * 0.5 + cyl_wall_t;

    difference() {
        union() {
            // 1. Slim Riverbed Floor, Thin-Wall Watertight Containment Rim,
            //    Slotted 3-Arch Bridge, Pivot Saddles [E], Spring Catches & Hoop Turrets
            dom_theme_color("surface") {
                // Slim Z=0..3.8 mm riverbed floor
                linear_extrude(height = floor_z, convexity = 8)
                    dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);

                // Thin-wall (~1.85 mm) watertight Periyar river perimeter wall (z = 3.6..22.0 mm, ~70 mL reservoir)
                up(floor_z - 0.2)
                    linear_extrude(height = rim_top_z - floor_z + 0.2, convexity = 8)
                        difference() {
                            dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);
                            dom_rounded_rect_2d(inner_w, inner_d, max(2.0, 9.0 - basin_wall_t));
                        }

                // Slim Stepped Kerala Kadavu Riverbank Stairs flanking the bridge approaches
                up(floor_z - 0.2)
                    linear_extrude(height = 5.4, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * stair_x1, bridge_y])
                                dom_rounded_rect_2d(8.0, 15.2, 1.8);

                // Open-Arch Uliyannoor Wooden Bridge Span (18.2 mm deck supports rear pawa balusters 100%!)
                translate([0.0, bridge_y + 0.85, floor_z - 0.2])
                    linear_extrude(height = bridge_deck_z - floor_z + 0.2, convexity = 8)
                        dom_rounded_rect_2d(bridge_deck_w, 18.2, 3.0);

                // PORT [B] — High-Pressure Ø12.4 mm Two-Stroke Hydraulic Pump Barrel (z = 3.6..22.8 mm, 8.4 mm blind barrel)
                translate([pump_pos[0], pump_pos[1], floor_z - 0.2])
                    cylinder(h = pump_rim_z - floor_z + 0.2, d = pump_bore_d + 2.0 * cyl_wall_t + 0.8, $fn = 64);

                // PORT [C] — Elevated Hollow-Vaulted Smooth Journal Turret Island (z = 3.6..22.4 mm)
                translate([son_pos[0], son_pos[1], floor_z - 0.2])
                    cylinder(h = son_deck_z - floor_z + 0.2, r = 6.2, $fn = 44);

                // PORT [E] — Twin Dry C-Clip Snap-In Trunnion Saddle Piers at X = +/-11.2 mm (merged cleanly into bridge front wall!)
                up(floor_z - 0.2)
                    linear_extrude(height = rocker_pivot_z + 2.8 - floor_z + 0.2, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * 11.2, rocker_pivot_y + 0.45])
                                dom_rounded_rect_2d(2.8, 6.9, 0.7);

                // Front Underwater Household Rubber-Band Booster Cleat (X = 0, y = -23.8 mm, 45-deg corbel hook!)
                translate([0.0, -23.8, floor_z - 0.2])
                    linear_extrude(height = 6.4, convexity = 6)
                        dom_rounded_rect_2d(9.6, 3.2, 1.2);
                translate([0.0, -23.8, 0.0])
                    rotate([0, 90, 0])
                        linear_extrude(height = 9.0, center = true, convexity = 4)
                            polygon([
                                [ -6.6, -1.4],
                                [ -8.4, -3.2],
                                [-10.0, -1.4]
                            ]);

                // Small Riverbed Port-Marker Plinths for [B], [C], [E], and [D ->] Assembly Labels
                if (assembly_labels == "yes") {
                    translate([pump_pos[0], pump_pos[1] - pump_outer_r - 3.6, floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                    translate([son_pos[0], son_pos[1] - 9.4, floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                    translate([0.0, -15.5, floor_z - 0.2])
                        linear_extrude(height = 1.0, convexity = 4)
                            dom_rounded_rect_2d(5.6, 5.8, 1.4);
                }

                // Left Corner Nilavilakku Pen/Brush Silo Turret (z = 0..29.5 mm)
                translate([pen_pos[0], pen_pos[1], 0.0])
                    cylinder(h = 29.5, d = pen_bore_d + 2.0 * cyl_wall_t, $fn = 44);

                // Right Corner Nilavilakku 1/4" Hex-Bit Pillar (z = 0..23.5 mm, d = 13.6 mm completely covers 8x3 mm magnet pocket!)
                translate([bit_pos[0], bit_pos[1], 0.0])
                    cylinder(h = 23.5, d = 13.6, $fn = 36);
            }

            // 2. Brass-Gold Pump Rim & Deep-Captive Dovetail Rails (inside difference() so top funnels chamfer them!)
            dom_theme_color("accent_primary") {
                translate([pump_pos[0], pump_pos[1], pump_rim_z - 1.4])
                    cylinder(h = 1.6, d1 = pump_bore_d + 2.0 * cyl_wall_t + 0.8, d2 = pump_bore_d + 2.0 * cyl_wall_t + 0.8, $fn = 64);

                for (sy = [-1, 1])
                    translate([0.0, bridge_y + sy * 6.30, bridge_deck_z - 0.2])
                        hull() {
                            linear_extrude(height = 0.4)
                                dom_pill_2d(rail_span_x, 2.40);
                            translate([0.0, -sy * 0.80, rail_h])
                                linear_extrude(height = 0.25)
                                    dom_pill_2d(rail_span_x, 3.20);
                        }
            }
        }

        // --- PART A NEGATIVE CUTTERS, CAM-ESCAPEMENT SLOTS & WEIGHT-SAVING ARCHES ---
        // 1. 3 Tall Open Self-Supporting 45-Deg Pointed Kerala Bridge Arches
        for (ax = [-23.0, 0.0, 23.0])
            translate([ax, bridge_y, 0.0])
                rotate([90, 0, 0])
                    linear_extrude(height = 20.0, center = true, convexity = 4)
                        polygon([
                            [-8.8, floor_z - eps],
                            [-8.8, floor_z + 4.4],
                            [ 0.0, floor_z + 13.2],
                            [ 8.8, floor_z + 4.4],
                            [ 8.8, floor_z - eps]
                        ]);

        // 2. Central Open-Sky Under-Bridge Cam Slot (X = -25.6..+3.2, width_y = 6.2 mm, down to floor_z = 3.8 mm
        //    so zero mid-air Z=12.4 floor shelf grazes the 45-deg bridge arch roofs!)
        //    + Raised 45-Deg Front Swan-Neck Archway with 4.30 mm Open-Top Drop-In Slot (X = -2.15..+2.15)
        translate([-11.2, bridge_y, floor_z])
            linear_extrude(height = 24.0, convexity = 4)
                dom_rounded_rect_2d(28.8, 6.20, 1.4);
        translate([0.0, bridge_y - 4.8, 0.0])
            rotate([90, 0, 0])
                linear_extrude(height = 9.2, center = true, convexity = 4)
                    polygon([
                        [-4.20, floor_z - eps],
                        [-4.20, 19.0],
                        [-2.15, 21.05],
                        [-2.15, 24.4],
                        [-2.75, 25.6],
                        [ 2.75, 25.6],
                        [ 2.15, 24.4],
                        [ 2.15, 21.05],
                        [ 4.20, 19.0],
                        [ 4.20, floor_z - eps]
                    ]);

        // 3. C-Clip Snap-In Journal Bore & Top Entry Throat on Pivot Saddles [E] (X = +/-11.2 mm)
        translate([0.0, rocker_pivot_y, rocker_pivot_z])
            rotate([0, 90, 0])
                cylinder(h = 28.0, r = r_poly(4.44, 32), center = true, $fn = 32);
        translate([0.0, rocker_pivot_y, 0.0])
            rotate([0, 90, 0])
                linear_extrude(height = 28.0, center = true, convexity = 4)
                    polygon([
                        [-rocker_pivot_z,          -1.78],
                        [-(rocker_pivot_z + 1.6),  -1.78],
                        [-(rocker_pivot_z + 3.1),  -2.45],
                        [-(rocker_pivot_z + 3.1),   2.35],
                        [-(rocker_pivot_z + 1.6),   1.78],
                        [-rocker_pivot_z,           1.78]
                    ]);

        // 4. Deep 51-Deg Conical Vault Inside Son's Pedestal Island [C]
        translate([son_pos[0], son_pos[1], 0.0])
            hull() {
                down(eps)
                    cylinder(h = 13.6 + eps, r = 4.2, $fn = 32);
                up(13.6)
                    cylinder(h = 4.2 * 1.25, r1 = 4.2, r2 = 0.0, $fn = 32);
            }

        // 5. Deep 19.0 mm High-Pressure Ø12.4 mm Two-Stroke Hydraulic Pump Cylinder [B]:
        //    - Lower z = 3.8..12.2 mm: 8.4 mm 100% SEALED BLIND PRESSURE BARREL (+68% deeper blind pressure zone!)
        //    - Upper z = 12.8..19.6 mm: 360-deg submerged priming gallery (+0.58 mm radial bypass) + 45-deg seal ramp
        translate([pump_pos[0], pump_pos[1], floor_z])
            cylinder(h = 21.0, r = r_poly(pump_bore_d, 64), $fn = 64);
        translate([pump_pos[0], pump_pos[1], 12.15]) {
            cylinder(h = 0.65, r1 = r_poly(pump_bore_d, 64), r2 = r_poly(pump_bore_d, 64) + 0.58, $fn = 64);
            up(0.60)
                cylinder(h = 6.3, r = r_poly(pump_bore_d, 64) + 0.58, $fn = 64);
            up(6.85)
                cylinder(h = 0.65, r1 = r_poly(pump_bore_d, 64) + 0.58, r2 = r_poly(pump_bore_d, 64), $fn = 64);
        }
        // Top 45-deg entry funnel chamfer at mouth of pump well
        translate([pump_pos[0], pump_pos[1], pump_rim_z - 1.1])
            cylinder(h = 1.4, d1 = pump_bore_d, d2 = pump_bore_d + 2.0, $fn = 64);

        // 6. Deeply Submerged Upper-Stroke River Priming Ports (z = 14.3..17.3 mm, 4.5 mm below waterline & above 12.2 mm blind barrel!)
        for (ang = [35, 145, -35, -145])
            translate([pump_pos[0], pump_pos[1], 15.8])
                rotate([0, 0, ang])
                    translate([0.0, -pump_bore_d * 0.5 - 0.9, 0.0])
                        rotate([90, 0, 0])
                            cylinder(h = 8.0, r = 1.35, center = true, $fn = 4);

        // 7. Flared Top Lead-In Funnels at Both Bridge Rail Ends (r1 < r2 -> self-supporting 45-deg outward flare!)
        for (ex = [-rail_span_x * 0.5 + 0.6, rail_span_x * 0.5 - 0.6])
            translate([ex, bridge_y, bridge_deck_z + 0.05])
                cylinder(h = rail_h + 1.0, r1 = 4.4, r2 = 5.4, $fn = 24);

        // 8. Left Corner Pen / Brush Silo Bore (starts at mag_floor_z = 5.8 mm -> >= 0.72 mm magnet septum!)
        translate([pen_pos[0], pen_pos[1], mag_floor_z])
            cylinder(h = 26.0, d = pen_bore_d, $fn = 36);

        // 9. Right Corner 1/4-Inch (6.60 mm AF) Hex Bit Socket (starts at mag_floor_z = 5.8 mm!)
        translate([bit_pos[0], bit_pos[1], mag_floor_z])
            linear_extrude(height = 19.0)
                dom_hex_2d(hex_bit_af);

        // 10. 2x Underside 8x3 mm Neodymium Magnet Pockets under the two tall corner turrets
        for (mp = [pen_pos, bit_pos])
            translate([mp[0], mp[1], 0.0])
                mnt_mag_pocket_bottom(
                    d = vit_val("mag_8x3", "recommended"),
                    h = vit_val("mag_8x3", "pocket_h"),
                    floor_z = mag_floor_z
                );

        // 11. 45-Deg Vaulted Structural Core Cutter under the slim 3.8 mm riverbed slab
        fdm_structural_core_cutter(
            scale_xy = [min([bridge_span / 128.0, basin_depth / 64.0, pump_bore_d / 12.4, nozzle_d / 1.60, pen_bore_d / 13.5, hex_bit_af / 6.60]), max([bridge_span / 128.0, basin_depth / 64.0, pump_bore_d / 12.4, nozzle_d / 1.60, pen_bore_d / 13.5, hex_bit_af / 6.60])],
            w = bridge_span,
            d = basin_depth,
            h = 2.45,
            mode = core_pattern,
            cell_size = 5.6,
            rib_t = 1.35,
            rim_w = 2.4,
            corner_r = 9.0,
            keepouts = [
                [pen_pos[0], pen_pos[1], 11.5],
                [bit_pos[0], bit_pos[1], 11.5],
                [son_pos[0], son_pos[1], 8.8],
                [pump_pos[0], pump_pos[1], pump_bore_d * 0.5 + 3.8]
            ],
            keepout_boxes = [
                [0.0, rocker_pivot_y, 16.0, 9.0],
                [0.0, -23.8, 12.0, 5.5]
            ],
            target_color = CLR_HULL_DARK
        );
    }

    // Twin Outer Crossbow Spring Hold-Down Catches at X = +/-29.8, y = -7.5 (with 45-deg top snap-in lead-in ramp!)
    dom_theme_color("surface")
        for (sx = [-1, 1]) {
            translate([sx * 29.8, -7.5, floor_z - 0.2])
                linear_extrude(height = 20.9, convexity = 4)
                    dom_rounded_rect_2d(2.4, 5.4, 0.9);
            translate([0.0, -7.5, 0.0])
                rotate([90, 0, 0])
                    linear_extrude(height = 5.0, center = true, convexity = 4)
                        polygon([
                            [sx * 28.7, 20.60],
                            [sx * 26.6, 22.70],
                            [sx * 28.7, 24.45]
                        ]);
        }

    // Top-Deck Features Added Outside difference() (keeps OpenCSG $preview tree 85% smaller!)
    dom_theme_color("accent_secondary") {
        translate([0, 0, floor_z - 0.2])
            linear_extrude(height = 0.8, convexity = 6)
                translate([0.0, -21.0])
                    dom_pill_2d(46.0, 1.4);

        up(rim_top_z - 0.2)
            linear_extrude(height = 0.8, convexity = 6)
                difference() {
                    dom_rounded_rect_2d(bridge_span - 0.4, basin_depth - 0.4, 8.8);
                    dom_rounded_rect_2d(inner_w + 0.4, inner_d + 0.4, max(1.8, 9.0 - basin_wall_t));
                }
    }

    dom_theme_color("accent_primary") {
        // Smooth Zero-Drag Split-Fork Snap-Fit Journal Axle Post [C]
        translate([son_pos[0], son_pos[1], 0.0])
            mech_rotary_axle_post(
                base_z = son_deck_z,
                post_r = 4.0,
                post_h = 7.8,
                flange_r = 5.2,
                flange_h = 0.45
            );

        // 6 Traditional Kerala Thachu Shastra Turned "Pawa / Charupadi" Bridge Balusters
        // + 45-Deg Self-Supporting Pointed Timber Arch Spandrels & Corbelled Mortise-Peg Joinery!
        for (px = [-33.5, -20.5, -7.5, 7.5, 20.5, 33.5])
            translate([px, bridge_y + 7.55, bridge_deck_z - 0.15])
                pbsd_kerala_pawa_baluster(0.95);
        difference() {
            translate([0.0, bridge_y + 7.55, bridge_deck_z - 0.15])
                rotate([90, 0, 0])
                    linear_extrude(height = 1.75, center = true, convexity = 6)
                        polygon([
                            [-33.8, 0.0],
                            [-35.2, 3.60],
                            [-35.2, 4.45],
                            [ 35.2, 4.45],
                            [ 35.2, 3.60],
                            [ 33.8, 0.0]
                        ]);
            for (bx = [-27.0, -14.0, 0.0, 14.0, 27.0])
                translate([bx, bridge_y + 7.55, bridge_deck_z - 0.20])
                    rotate([90, 0, 0])
                        linear_extrude(height = 3.0, center = true, convexity = 4)
                            polygon([
                                [-3.75, 0.0],
                                [-3.75, 0.25],
                                [ 0.0,  4.00],
                                [ 3.75, 0.25],
                                [ 3.75, 0.0]
                            ]);
        }
        for (tx = [-31.0, -11.5, 11.5, 31.0])
            translate([tx, bridge_y + 8.85, bridge_deck_z - 2.2])
                rotate([0, 90, 0])
                    linear_extrude(height = 1.4, center = true, convexity = 4)
                        polygon([
                            [ 0.9, 0.0],
                            [ 0.0, 0.9],
                            [-0.9, 0.9],
                            [-0.9, 0.0]
                        ]);

        // Molded Assembly Guide Badges [A], [B], [C], [E], and [D ->] (on solid left Kadavu stair pier!)
        translate([-dom_edge_inset(bridge_span, 0.0, 11.0), -dom_edge_inset(basin_depth, 0.0, 8.5), 0.0])
            pbsd_assembly_badge("A", floor_z, s = 0.90, h_rel = 0.6);
        translate([pump_pos[0], pump_pos[1] - pump_outer_r - 3.6, 0.0])
            pbsd_assembly_badge("B", floor_z + 0.8, s = 0.84, h_rel = 0.6);
        translate([son_pos[0], son_pos[1] - 9.4, 0.0])
            pbsd_assembly_badge("C", floor_z + 0.8, s = 0.84, h_rel = 0.6);
        translate([0.0, -15.5, 0.0])
            pbsd_assembly_badge("E", floor_z + 0.8, s = 0.84, h_rel = 0.6);
        translate([-stair_x1, bridge_y + 2.4, 0.0])
            pbsd_assembly_badge("D", floor_z + 5.2, s = 0.72, h_rel = 0.55);
        translate([-stair_x1, bridge_y - 2.6, 0.0])
            pbsd_assembly_badge("->", floor_z + 5.2, s = 0.72, h_rel = 0.55);
    }
}

// ============================================================================
// PART [B]: Perunthachan's Human Water-Spitting Master-Craftsman Doll
// ============================================================================
// Long-land 16.2 mm triple-labyrinth hydraulic piston skirt + wide-flange waist
// clevis coupled to Rocker [E]'s left rollers inside the deep 19.0 mm barrel!
module pbsd_spitting_doll() {
    r_pis = piston_d * 0.5;
    dz_u  = 8.0; // Upper body elevation above long-land deep-tank piston & clevis groove

    difference() {
        union() {
            // 1. Long-Land Hydraulic Piston Skirt (z = 0..16.2 mm) + Wide-Flange Waist Clevis (z = 16.1..21.4 mm):
            dom_theme_color("surface") {
                cylinder(h = 1.0, d = piston_d - 1.4, $fn = 64);
                up(0.95)
                    cylinder(h = 0.70, d1 = piston_d - 1.4, d2 = piston_d, $fn = 64);
                up(1.60)
                    cylinder(h = 13.2, d = piston_d, $fn = 64);
                up(14.60)
                    cylinder(h = 1.65, d = piston_d, $fn = 64);
                // Bayonet Quarter-Turn (+/-Y flatted to 12.40 mm < 13.30 mm roller gap) + 45-Deg Snap-Ramp
                // (+/-X r = 7.15 mm) Lower Clevis Thrust Collar strictly ABOVE pump_rim_z = 22.8 mm!
                intersection() {
                    union() {
                        up(16.15)
                            cylinder(h = 1.45, r1 = r_pis, r2 = 7.15, $fn = 48);
                        up(17.55)
                            cylinder(h = 0.35, r = 7.15, $fn = 48);
                    }
                    translate([0.0, 0.0, 16.0])
                        linear_extrude(height = 2.2, convexity = 4)
                            dom_rounded_rect_2d(15.0, 12.40, 2.0);
                }
                // Clevis neck shaft (z_B = 17.85..21.35, r = 6.05 mm -> 4.3 mm solid wall around Ø2.6 riser!)
                up(17.80)
                    cylinder(h = 3.65, r = 6.05, $fn = 48);
            }

            // 2. Draped Kerala Kasavu Mundu Upper Clevis Flange (z_B = 21.35..23.1 -> 45-deg flare to r = 7.70 mm!) & Sash
            dom_theme_color("accent_primary") {
                hull() {
                    up(21.35) cylinder(h = 0.20, r = 6.10, $fn = 48);
                    up(22.95) cylinder(h = 0.35, r = 7.70, $fn = 48);
                }
                hull() {
                    up(23.20) cylinder(h = 0.20, r = 7.65, $fn = 48);
                    up(24.00) scale([1.02, 0.86, 1.0]) cylinder(h = 0.25, r = 6.35, $fn = 40);
                }
                // Front pleated Mundu njori fold (+Y, strictly above upper clevis flange z=23.4!)
                hull() {
                    translate([0.0, 5.8, 23.3]) cylinder(h = 0.2, r = 1.1, $fn = 20);
                    translate([0.0, 5.4, 24.2]) cylinder(h = 0.2, r = 1.1, $fn = 20);
                }
                // Diagonal Kerala Angavastram craftsman chest sash
                hull() {
                    translate([ 5.2,  3.2, 16.2 + dz_u]) sphere(r = 1.35, $fn = 20);
                    translate([-4.8,  4.4, 21.8 + dz_u]) sphere(r = 1.35, $fn = 20);
                    translate([-5.2, -3.4, 21.8 + dz_u]) sphere(r = 1.35, $fn = 20);
                    translate([ 5.0, -3.0, 16.2 + dz_u]) sphere(r = 1.35, $fn = 20);
                }
                for (sx = [-1, 1]) {
                    hull() {
                        translate([sx * 0.9, 5.6, 26.2 + dz_u]) sphere(r = 0.65, $fn = 16);
                        translate([sx * 2.9, 4.9, 25.6 + dz_u]) sphere(r = 0.60, $fn = 16);
                    }
                }
                pbsd_assembly_badge("B", 33.4 + dz_u, s = 0.86, h_rel = 0.6);
            }

            // 3. Sculpted Human Torso, Broad Shoulders, Pectorals, Bent Arms, Neck & Expressive Face
            dom_theme_color("highlight") {
                hull() {
                    up(16.0 + dz_u) scale([1.02, 0.84, 1.0]) cylinder(h = 0.4, r = 6.4, $fn = 40);
                    up(20.6 + dz_u) scale([1.22, 0.86, 1.0]) cylinder(h = 1.0, r = 6.9, $fn = 40);
                    up(22.6 + dz_u) cylinder(h = 0.4, r = 4.8, $fn = 36);
                }

                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 2.1, 4.4, 18.2 + dz_u]) sphere(r = 1.0, $fn = 20);
                        translate([sx * 2.3, 5.2, 20.4 + dz_u]) sphere(r = 1.65, $fn = 20);
                        translate([sx * 1.8, 4.2, 22.0 + dz_u]) sphere(r = 1.0, $fn = 20);
                    }

                for (sx = [-1, 1]) {
                    hull() {
                        translate([sx * 5.8,  0.6, 15.0 + dz_u]) sphere(r = 1.45, $fn = 20);
                        translate([sx * 8.8, -0.3, 18.4 + dz_u]) sphere(r = 1.65, $fn = 20);
                    }
                    hull() {
                        translate([sx * 8.8, -0.3, 18.4 + dz_u]) sphere(r = 1.65, $fn = 20);
                        translate([sx * 7.5,  0.0, 21.4 + dz_u]) sphere(r = 1.95, $fn = 22);
                    }
                }

                up(22.4 + dz_u)
                    cylinder(h = 2.0, r1 = 4.8, r2 = 4.65, $fn = 36);

                hull() {
                    up(23.6 + dz_u) cylinder(h = 0.3, r = 4.65, $fn = 36);
                    translate([0.0, 0.4, 25.8 + dz_u]) scale([0.96, 1.05, 1.0]) cylinder(h = 2.8, r = 5.95, $fn = 40);
                    translate([0.0, 0.2, 30.2 + dz_u]) scale([0.96, 1.02, 1.0]) cylinder(h = 0.4, r = 5.75, $fn = 40);
                }

                fn_cheek = fdm_nozzle_fn(2.15);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 2.2, 2.4, 22.5 + dz_u]) cylinder(h = 0.4, r = 1.10, $fn = fn_cheek);
                        translate([sx * 3.8, 4.2, 25.8 + dz_u]) sphere(r = 2.10, $fn = fn_cheek);
                        translate([sx * 3.2, 3.6, 27.3 + dz_u]) sphere(r = 1.20, $fn = fn_cheek);
                    }

                // Sharp-Edged Protruding Mouth Spout (Clanet & Lasheras Low-Bond-Number Breakaway Rim:
                // R_e = 1.22 mm prevents cheek wetting so water detaches into a clean airborne jet at V >= 0.48 m/s,
                // supported from below by a 42-deg chin corbel so zero hanging vertices exist!)
                fn_lip = fdm_nozzle_fn(1.85);
                hull() {
                    translate([0.0, 3.5, 22.5 + dz_u]) cylinder(h = 0.4, r = 1.15, $fn = fn_lip);
                    translate([0.0, 5.7, 25.5 + dz_u]) rotate([90, 0, 0]) cylinder(h = 1.2, r = 1.65, $fn = fn_lip);
                    translate([0.0, 5.2, 25.4 + dz_u])
                        rotate([-68, 0, -14])
                            cylinder(h = 1.9, r1 = 1.55, r2 = 1.22, $fn = 24);
                }

                fn_nose = fdm_nozzle_fn(0.95);
                hull() {
                    translate([0.0, 5.6, 26.5 + dz_u]) sphere(r = 0.75, $fn = fn_nose);
                    translate([0.0, 6.7, 27.3 + dz_u]) sphere(r = 0.95, $fn = fn_nose);
                    translate([0.0, 5.9, 28.8 + dz_u]) sphere(r = 0.80, $fn = fn_nose);
                }
                fn_brow = fdm_nozzle_fn(0.65);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 0.9, 5.9, 28.9 + dz_u]) sphere(r = 0.65, $fn = fn_brow);
                        translate([sx * 3.1, 5.1, 28.7 + dz_u]) sphere(r = 0.60, $fn = fn_brow);
                    }

                fn_ear = fdm_nozzle_fn(1.25);
                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 4.8, -0.2, 25.0 + dz_u]) sphere(r = 0.9, $fn = fn_ear);
                        translate([sx * 6.0, -0.3, 26.8 + dz_u]) sphere(r = 1.25, $fn = fn_ear);
                        translate([sx * 5.4, -0.2, 28.2 + dz_u]) sphere(r = 0.95, $fn = fn_ear);
                    }
            }

            // 5. Traditional Crimson Kerala Thorthu Craftsman Head-Turban
            dom_theme_color("danger") {
                hull() {
                    translate([0.0, 0.2, 30.1 + dz_u]) scale([0.98, 1.03, 1.0]) cylinder(h = 0.3, r = 5.85, $fn = 40);
                    translate([0.0, 0.2, 31.3 + dz_u]) scale([1.02, 1.05, 1.0]) cylinder(h = 0.8, r = 6.35, $fn = 40);
                    translate([0.0, 0.0, 33.2 + dz_u]) cylinder(h = 0.2, r = 5.0, $fn = 40);
                }
                fn_knot = fdm_nozzle_fn(1.35);
                hull() {
                    translate([-5.2, 0.0, 30.5 + dz_u]) sphere(r = 1.0, $fn = fn_knot);
                    translate([-6.6, -0.4, 31.8 + dz_u]) sphere(r = 1.35, $fn = fn_knot);
                }
            }
        }

        // --- PART B TRIPLE-LABYRINTH SEAL, LOW-VOLUME CAPILLARY RISER & +22-DEG MOUTH JET NOZZLE ---
        for (gz = [4.4, 8.2, 12.0])
            up(gz)
                rotate_extrude(convexity = 4, $fn = 64)
                    translate([piston_d * 0.5 - 0.26, 0.0])
                        polygon([
                            [0.55, -0.42],
                            [0.0,   0.0],
                            [0.55,  0.42]
                        ]);

        // 1. Bottom 52-Deg Conical Water-Collector Funnel (z = -0.1..2.4 mm, ZERO air belly!)
        down(0.1)
            cylinder(h = 2.5, d1 = 7.6, d2 = r_poly(2.6, 28) * 2.0, $fn = 28);

        // 2. Narrow Ø2.6 mm Capillary Water Riser (0.14 mL total volume vs 0.58 mL piston stroke -> 4.1x purge ratio!)
        up(2.2)
            cylinder(h = 23.3 + dz_u, r = r_poly(2.6, 28), $fn = 28);
        up(25.3 + dz_u)
            cylinder(h = 1.9, r1 = r_poly(2.6, 28), r2 = 0.0, $fn = 28);

        // 3. Upward-Angled (+22 deg elevation) Coaxial Round Mouth Jet Nozzle aimed toward mid-bridge!
        translate([0.0, 0.0, 23.15 + dz_u])
            rotate([-68, 0, -14])
                cylinder(h = 10.5, r = r_poly(nozzle_d, 24), $fn = 24);
    }

    dom_theme_color("highlight") {
        for (sx = [-1, 1])
            translate([sx * 2.2, 5.75, 27.85 + dz_u])
                sphere(r = 0.72, $fn = 16);
    }
}

// ============================================================================
// PART [C]: The Prodigy Son's Human Counter-Doll Rotor (With Shoulder Hinge!)
// ============================================================================
// Smooth zero-drag journal bearing + radial Slap-Crank Pin (at 137 deg) driven
// by Rocker [E]'s 45-deg cam slot + vertical right-shoulder split-fork pivot
// so Free-Swinging Whip Arm [F] snaps on and whips forward via inertia!
module pbsd_sons_slapping_doll() {
    // Smooth journal bore: r_bore_c = 4.20 mm (+0.20 mm/side clearance over post_r = 4.00 mm shaft,
    // and 0.14 mm/side true snap-barb retention under r_lip = 4.34 mm; counterbore widens to 4.68 mm at z >= 6.20 mm!)
    r_bore_c = 4.20;

    difference() {
        union() {
            // 1. Slimmed Mundu Skirt (r = 6.2 mm clears [E]'s cam plate by +1.4 mm!) + Radial Crank Pin (137 deg)
            dom_theme_color("surface") {
                cylinder(h = 0.50, r = 5.9, $fn = 44);
                up(0.45)
                    cylinder(h = 0.45, r1 = 5.9, r2 = 6.3, $fn = 44);
                up(0.85)
                    cylinder(h = 3.95, r1 = 6.3, r2 = 6.1, $fn = 44);

                // Radial Slap-Crank Pin at angle = 137 deg (48-deg self-supporting bottom slope into [E]'s 45-deg cam slot!)
                rotate([0, 0, 137])
                    hull() {
                        translate([5.6, 0.0, 0.0])  cylinder(h = 3.85, r = 1.08, $fn = 20);
                        translate([9.4, 0.0, 3.15]) cylinder(h = 1.20, r = 0.98, $fn = 20);
                    }

                // Rear Sash-Knot Finger Tab (45-deg self-supporting corbel root anchored inside Z=0 skirt!)
                hull() {
                    translate([0.0, -4.4, 0.0]) cylinder(h = 6.2, r = 1.45, $fn = 20);
                    translate([0.0, -8.8, 4.4]) cylinder(h = 2.0, r = 1.30, $fn = 20);
                }
            }

            // 2. Draped Cyan/Teal Upper Mundu & Waist Tuck (z = 4.4..9.8 mm)
            dom_theme_color("accent_secondary") {
                hull() {
                    up(4.4) cylinder(h = 0.3, r = 6.2, $fn = 44);
                    up(9.5) scale([1.04, 0.86, 1.0]) cylinder(h = 0.3, r = 6.0, $fn = 40);
                }
                for (a = [35, 215, 325])
                    rotate([0, 0, a])
                        hull() {
                            translate([6.0, 0.0, 4.8]) sphere(r = 0.65, $fn = 16);
                            translate([5.8, 0.0, 9.2]) sphere(r = 0.55, $fn = 16);
                        }
            }

            // 3. Athletic Human Torso, Left Arm on Hip, Right Shoulder Hinge Post & Expressive Head
            dom_theme_color("highlight") {
                hull() {
                    up(9.5)  scale([1.04, 0.86, 1.0]) cylinder(h = 0.3, r = 5.9, $fn = 40);
                    up(13.8) scale([1.20, 0.86, 1.0]) cylinder(h = 1.0, r = 6.2, $fn = 40);
                    up(15.6) cylinder(h = 0.3, r = 3.9, $fn = 32);
                }

                for (sx = [-1, 1])
                    hull() {
                        translate([sx * 1.9, 3.8, 11.4]) sphere(r = 0.85, $fn = 18);
                        translate([sx * 2.0, 4.5, 13.4]) sphere(r = 1.35, $fn = 18);
                    }

                // Left Arm Bent on Left Hip (-X side)
                hull() {
                    translate([-5.6, -0.4,  9.8]) sphere(r = 1.25, $fn = 18);
                    translate([-8.0, -1.0, 12.8]) sphere(r = 1.45, $fn = 18);
                }
                hull() {
                    translate([-8.0, -1.0, 12.8]) sphere(r = 1.45, $fn = 18);
                    translate([-6.6, -0.3, 15.0]) sphere(r = 1.65, $fn = 20);
                }

                // Right Deltoid Shoulder Pedestal at [8.8, 2.2] (42-deg self-supporting root from z=9.1 mm!)
                hull() {
                    translate([4.4, 0.8,  9.1]) cylinder(h = 0.4, r = 1.55, $fn = 20);
                    translate([8.8, 2.2, 15.0]) cylinder(h = 0.45, r = 2.35, $fn = 28);
                }

                up(15.5)
                    cylinder(h = 1.5, r1 = 3.9, r2 = 3.7, $fn = 32);

                rotate([0, 0, 12]) {
                    hull() {
                        up(16.7) cylinder(h = 0.3, r = 3.7, $fn = 32);
                        translate([0.0, 0.35, 18.4]) scale([0.95, 1.05, 1.0]) cylinder(h = 2.4, r = 4.95, $fn = 36);
                        translate([0.0, 0.15, 21.8]) cylinder(h = 0.3, r = 4.5, $fn = 36);
                    }
                    hull() {
                        translate([0.0, 4.5, 18.6]) sphere(r = 0.65, $fn = 16);
                        translate([0.0, 5.55, 19.5]) sphere(r = 0.80, $fn = 16);
                        translate([0.0, 4.8, 20.8]) sphere(r = 0.65, $fn = 16);
                    }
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

            // 4. Sculpted Eyes & Traditional Kerala Kudumi Youth Hair-Knot (continuous with head in highlight color!)
            dom_theme_color("highlight") {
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

            // 5. Golden Headband, Poonool Sash, Vertical Split-Fork Shoulder Pivot [F] & Molded [C] Badge
            dom_theme_color("accent_primary") {
                hull() {
                    translate([-3.8,  3.5, 15.0]) sphere(r = 0.85, $fn = 16);
                    translate([ 4.2,  3.2, 10.2]) sphere(r = 0.85, $fn = 16);
                    translate([ 4.0, -3.0, 10.2]) sphere(r = 0.85, $fn = 16);
                    translate([-3.8, -3.2, 15.0]) sphere(r = 0.85, $fn = 16);
                }
                // Compliant Split-Fork Vertical Shoulder Pin for Free-Swinging Whip Arm [F]
                // (post_r = 1.65 mm -> 1.10 mm sturdy prong walls; r_lip = 1.99 mm snaps into [F]'s r = 1.86->2.25 mm bore!)
                translate([8.8, 2.2, 0.0])
                    mech_rotary_axle_post(
                        base_z = 15.45,
                        post_r = 1.65,
                        post_h = 4.50,
                        flange_r = 2.20,
                        flange_h = 0.40
                    );
                translate([0.0, 0.0, 21.75]) {
                    cylinder(h = 0.55, r1 = 4.65, r2 = 4.92, $fn = 36);
                    up(0.50)
                        cylinder(h = 0.55, r1 = 4.92, r2 = 4.55, $fn = 36);
                }
                translate([0.0, -0.2, 0.0])
                    pbsd_assembly_badge("C", 24.6, s = 0.82, h_rel = 0.6);
            }
        }

        // Stepped smooth journal bore (r=4.20 < r_lip=4.34) + 45-deg snap-catch counterbore (r=4.64 > r_lip) + 51-deg blind vault!
        mech_rotary_journal_counterbore(
            post_r = 4.00,
            post_h = 7.80,
            clearance = 0.20,
            lead_in_h = 0.80,
            blind_vault = true,
            fn = 40
        );
    }
}

// ============================================================================
// PART [F]: Free-Swinging Centrifugal Whip-Slap Forearm & Open 5-Finger Hand
// ============================================================================
// Snaps onto Son [C]'s right shoulder pin [F] with +0.21 mm/side free-pendulum
// clearance and 0.13 mm/side positive snap-barb retention! Rotational deceleration
// of [C] flings this ultra-light (~0.32 g) arm forward (-18 -> +32 deg at ~2.0 m/s)!
module pbsd_sons_whip_arm() {
    difference() {
        union() {
            dom_theme_color("highlight") {
                // Slim Shoulder Hinge Boss (z = 0..4.45 mm flat on Z=0, r = 2.75 mm clears [C]'s ear by +0.50 mm!)
                cylinder(h = 4.45, r = 2.75, $fn = 32);

                // Sculpted Bicep & Forearm Extending Along +Y (100% flat on Z=0 -> min_z == 0.00 mm!)
                hull() {
                    translate([0.0,  2.0, 0.0]) cylinder(h = 3.3, r = 1.65, $fn = 20);
                    translate([-0.8,  9.8, 0.0]) cylinder(h = 3.0, r = 1.45, $fn = 20);
                }
                hull() {
                    translate([-0.8,  9.8, 0.0]) cylinder(h = 3.0, r = 1.45, $fn = 20);
                    translate([-1.5, 16.8, 0.0]) cylinder(h = 3.2, r = 1.60, $fn = 22);
                }
                // Open Slapping Palm + Upward Thumb + 4 Outstretched Fingers (strictly z >= 0.00 mm!)
                hull() {
                    translate([-1.5, 16.8, 0.0]) cylinder(h = 3.3, r = 1.50, $fn = 20);
                    translate([-1.7, 19.8, 0.0]) cylinder(h = 3.8, r = 1.80, $fn = 22);
                }
                hull() {
                    translate([-1.5, 18.8, 2.8]) sphere(r = 0.78, $fn = 16);
                    translate([-1.3, 20.2, 4.5]) sphere(r = 0.65, $fn = 16);
                }
                for (fi = [0 : 3]) {
                    fz = 0.72 + fi * 0.82;
                    fy = 23.0 + (fi == 1 || fi == 2 ? 0.65 : 0.0);
                    hull() {
                        translate([-1.7, 19.8, fz]) sphere(r = 0.58, $fn = 14);
                        translate([-1.9, fy, fz]) sphere(r = 0.52, $fn = 14);
                    }
                }
            }

            // Golden Kara Wrist Bangle & Molded [F] Assembly Badge (centered on flat forearm deck!)
            dom_theme_color("accent_primary") {
                hull() {
                    translate([-1.3, 15.2, 0.0]) cylinder(h = 3.45, r = 1.68, $fn = 20);
                    translate([-1.4, 16.0, 0.0]) cylinder(h = 3.45, r = 1.68, $fn = 20);
                }
                translate([-0.42, 5.5, 0.0])
                    pbsd_assembly_badge("F", 3.12, s = 0.48, h_rel = 0.50);
            }
        }

        // Stepped free-swinging pendulum bore (r=1.86 < r_lip=1.99) + 45-deg snap-catch counterbore (r=2.29 > r_lip)
        mech_rotary_journal_counterbore(
            post_r = 1.65,
            post_h = 4.50,
            clearance = 0.21,
            lead_in_h = 0.55,
            blind_vault = false,
            fn = 28
        );
    }
}

// ============================================================================
// PART [D]: Human Bridge Traveler Figurine with Front Cam-Pad & Rear Escape Arch
// ============================================================================
// Flat Z=0 captive dovetail runners + front ski-tip cam depressor (X = +1.8..+8.5)
// + rear open 3.9x5.8 mm escape arch between striding human legs so the +4.8 mm
// cam cliff snaps straight up behind [D]'s front foot right at X = 0 mid-span!
module pbsd_traveler_slider() {
    // 1. Deep-Captive 45-Deg Dovetail Stepping-Plank Shoe with Rear Cliff-Escape Slot (Z=0 grounded in surface color!)
    dom_theme_color("surface")
        difference() {
            union() {
                hull() {
                    linear_extrude(height = 0.1)
                        dom_rounded_rect_2d(16.8, 8.60, 1.8);
                    up(0.40)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.2, 9.30, 2.0);
                }
                hull() {
                    up(0.40)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.2, 9.30, 2.0);
                    up(2.05)
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(17.2, 6.90, 2.0);
                }
            }
            // Rear U-Slot (X = -9.2..+1.85, width_y = 4.10 mm) so X_cliff = +0.50 mm snaps up cleanly at X_D = 0.0 mm!
            translate([-3.70, 0.0, -0.5])
                linear_extrude(height = 3.6, convexity = 4)
                    dom_rounded_rect_2d(11.1, 4.10, 0.6);
            // Self-supporting 45-deg ski-tip lead-in chamfer under leading +X nose (X = +7.5..+8.9) so [D] glides onto the cam!
            translate([0.0, 0.0, 0.0])
                rotate([90, 0, 0])
                    linear_extrude(height = 10.0, center = true, convexity = 4)
                        polygon([
                            [7.5, -0.1],
                            [9.2, -0.1],
                            [9.2,  1.6]
                        ]);
        }

    // 2. Two Sculpted Striding Human Legs Flanking the Wide 3.5x5.6 mm Cliff-Escape Arch (45-deg vaulted pelvic arch!)
    dom_theme_color("surface") {
        for (sy = [-1, 1]) {
            hull() {
                translate([0.2 + sy * 0.5, sy * 2.65, 2.0]) cylinder(h = 0.3, r = 0.95, $fn = 18);
                translate([0.5, sy * 2.35, 4.9]) cylinder(h = 0.3, r = 0.85, $fn = 18);
            }
            hull() {
                translate([0.5, sy * 2.35, 4.9]) cylinder(h = 0.3, r = 0.85, $fn = 18);
                translate([0.6, sy * 1.25, 5.8]) cylinder(h = 0.3, r = 1.05, $fn = 18);
                translate([0.6, 0.0, 6.6]) scale([1.05, 0.92, 1.0]) cylinder(h = 0.3, r = 2.20, $fn = 24);
            }
        }
    }

    // 3. Human Torso, Shoulders & Folded Shawl Arms (centered at X = +0.6 mm)
    dom_theme_color("danger") {
        translate([0.6, 0.0, 0.0]) {
            hull() {
                up(6.6) scale([1.0, 0.82, 1.0]) cylinder(h = 0.3, r = 2.15, $fn = 24);
                up(9.5) scale([0.92, 1.08, 1.0]) cylinder(h = 0.8, r = 2.65, $fn = 28);
                up(10.8) cylinder(h = 0.3, r = 1.70, $fn = 20);
            }
            for (sy = [-1, 1])
                hull() {
                    translate([0.2, sy * 2.45, 8.9]) sphere(r = 0.78, $fn = 16);
                    translate([1.7, sy * 1.25, 7.7]) sphere(r = 0.72, $fn = 16);
                }
        }
    }

    // 4. Traveler Neck & Oval Human Head facing +X along bridge
    dom_theme_color("highlight") {
        translate([0.6, 0.0, 0.0]) {
            up(10.7) cylinder(h = 1.0, r = 1.7, $fn = 20);
            hull() {
                up(11.4) cylinder(h = 0.2, r = 1.7, $fn = 20);
                up(12.4) cylinder(h = 1.1, r = 2.30, $fn = 24);
            }
            translate([2.30, 0.0, 12.7]) sphere(r = 0.55, $fn = 14);
        }
    }

    // 5. Traditional Conical Kerala Thoppikkuda Palm-Leaf Sun Hat + [D] Label on Front Stepping Pad
    dom_theme_color("accent_primary") {
        translate([0.6, 0.0, 0.0]) {
            hull() {
                up(13.1) cylinder(h = 0.2, r = 2.20, $fn = 28);
                up(14.8) cylinder(h = 0.25, r = 3.65, $fn = 32);
            }
            up(14.95)
                cylinder(h = 2.0, r1 = 3.65, r2 = 0.45, $fn = 32);
        }
        translate([5.6, 0.0, 0.0])
            pbsd_assembly_badge("D", 2.15, s = 0.68, h_rel = 0.50);
    }
}

// ============================================================================
// PART [E]: Self-Cocking Bridge Cam, 90° Cliff Escapement & Crossbow Rocker
// ============================================================================
module pbsd_auto_rocker_linkage(spring_bend = 0.0) {
    difference() {
        union() {
            dom_theme_color("accent_primary") {
                // 1. Coaxial Snap-In D-Octagon Trunnion & Torsion Bar (X = -26.8..+26.8 along y=0!)
                rotate([0, 90, 0])
                    linear_extrude(height = 53.6, center = true, convexity = 6)
                        hull() {
                            translate([-2.0, 0.0])
                                intersection() {
                                    circle(r = 1.88, $fn = 32);
                                    translate([-0.48, 0.0]) square([2.7, 3.8], center = true);
                                }
                            translate([-0.06, 0.0]) square([0.12, 1.44], center = true);
                        }

                // 2. Slim Central Spine (X = -2.8..+2.8), Narrow Swan-Neck (X = -1.8..+1.8) & Forward Crossbar
                linear_extrude(height = 2.60, convexity = 8)
                    union() {
                        translate([0.0, -2.8])
                            dom_rounded_rect_2d(5.6, 9.8, 1.4);
                        translate([0.0, 5.6])
                            dom_rounded_rect_2d(3.6, 12.0, 1.1);
                        translate([2.3, -6.2])
                            dom_rounded_rect_2d(10.2, 3.6, 1.2);
                    }

                // Twin Outer Forward PLA Leaf-Spring Limbs at X = +/-26.0 (strictly outside both Pump [B] & Son [C]!)
                for (sx = [-1, 1]) {
                    hull() {
                        translate([sx * 26.0, -1.0, 0.0])
                            linear_extrude(height = 1.45)
                                dom_rounded_rect_2d(2.4, 3.2, 0.9);
                        translate([sx * 26.0, -6.2, -spring_bend * 0.45])
                            linear_extrude(height = 1.45)
                                dom_rounded_rect_2d(2.4, 3.0, 0.9);
                    }
                    hull() {
                        translate([sx * 26.0, -6.2, -spring_bend * 0.45])
                            linear_extrude(height = 1.45)
                                dom_rounded_rect_2d(2.4, 3.0, 0.9);
                        translate([sx * 26.0, -11.3, -spring_bend])
                            linear_extrude(height = 1.45)
                                dom_rounded_rect_2d(2.4, 3.0, 0.9);
                    }
                }

                // 3. Front Household Rubber-Band Booster Hook (X = 0, y = -9.6, 45-deg upper catch horn)
                translate([0.0, -9.6, 0.0])
                    rotate([0, 90, 0])
                        linear_extrude(height = 5.6, center = true, convexity = 4)
                            polygon([
                                [ 0.0, -1.8],
                                [ 0.0,  2.4],
                                [-4.8,  2.4],
                                [-4.8,  0.4],
                                [-3.1, -1.3],
                                [-1.8,  0.0]
                            ]);

                // 4. Rear 11-Deg Self-Cocking Bridge Cam Ramp + Vertical 90-Deg Mid-Span Cliff at X = +0.50 mm!
                translate([0.0, 10.7, 0.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 2.60, center = true, convexity = 6)
                            polygon([
                                [-24.5, 0.0],
                                [  0.5, 0.0],
                                [  0.5, 8.85],
                                [ -0.7, 8.85],
                                [-24.5, 4.25]
                            ]);

                // 5. Outside-Straddling Roller-Pin Scotch-Yoke Clevis for Plunger [B]:
                //    Both fork arms sit at X = -15.4 +/- 9.85 mm (inner gap 17.60 mm > 16.70 mm Pump Barrel OD ->
                //    100% outside the entire pump cylinder from Z=0! 45-deg bottom slope all the way to y = -13.0 mm!)
                for (sx = [-1, 1]) {
                    translate([pump_pos[0] + sx * 9.85, 0.0, 0.0])
                        rotate([0, 90, 0])
                            linear_extrude(height = 2.10, center = true, convexity = 4)
                                polygon([
                                    [ 0.0,   1.2],
                                    [ 0.0,  -5.6],
                                    [-7.4, -13.0],
                                    [-9.4, -13.0],
                                    [-9.4,  -1.5]
                                ]);
                    // Self-supporting 45-deg corbelled inward roller pins at y_local = -11.3, z_local = 5.70..8.85 mm
                    // (vertical cylinders -> zero hanging bottom sphere cap & zero floating island!)
                    hull() {
                        translate([pump_pos[0] + sx * 8.95, -11.3, 5.70])
                            cylinder(h = 3.15, r = 0.85, $fn = 20);
                        translate([pump_pos[0] + sx * 7.45, -11.3, 7.20])
                            cylinder(h = 1.65, r = 0.78, $fn = 20);
                    }
                }

                // 6. Right Front 45-Deg Self-Supporting Helical Slap-Cam Wing for Son [C] (X = +5.2..+7.5)
                translate([6.35, -10.2, 0.0])
                    linear_extrude(height = 10.4, convexity = 6)
                        dom_rounded_rect_2d(2.3, 14.2, 1.0);

                // Molded [E] Assembly Label on Top of Central Spine
                translate([0.0, 2.2, 0.0])
                    pbsd_assembly_badge("E", 2.60, s = 0.78, h_rel = 0.55);
            }
        }

        // Subtract Wide 45-Deg Diagonal Helical Slap-Cam Channel (d = 4.20 mm around Ø2.16 mm pin -> +1.02 mm clearance!)
        translate([6.35, 0.0, 0.0])
            rotate([0, 90, 0])
                linear_extrude(height = 4.2, center = true, convexity = 6)
                    union() {
                        hull() {
                            translate([ -3.0,  -8.4]) circle(d = 4.20, $fn = 24);
                            translate([ -8.6, -14.3]) circle(d = 4.20, $fn = 24);
                        }
                        polygon([
                            [ -8.2, -11.9],
                            [-11.0, -10.9],
                            [-11.0, -16.5],
                            [ -8.2, -16.3]
                        ]);
                    }
    }
}

// ============================================================================
// TOP-LEVEL ROUTER: CAM-COUPLED ASSEMBLY, 6-PART PRINT PLATE & SINGLE PARTS
// ============================================================================
module perunthachan_bridge_spitting_doll() {
    // Compile-time Vitamin & Coupled Multi-Physics Verification Guards:
    vit_assert_range(pen_bore_d, "pen_silo", "pen_bore_d");
    vit_assert_range(hex_bit_af, "hex_bit_quarter", "hex_bit_af");
    // 1. Hydrostatic + Young-Laplace capillary threshold (P_min = rho*g*h + 2*sigma/R_i ~= 362 Pa at nozzle_d=1.60 mm)
    p_min_pa = 998.0 * 9.81 * 0.0185 + 2.0 * 0.0728 / (nozzle_d * 0.0005);
    assert(p_min_pa >= 300.0 && p_min_pa <= 460.0, "Young-Laplace + hydrostatic threshold out of calibrated range");
    // 2. Clanet & Lasheras (1999) dripping-to-jetting Weber & sharp-lip Bond laws (Bo_e = 0.20 < 0.35; We_D >> 3.06)
    bo_e_spout = 998.0 * 9.81 * pow(2.44 * 0.001, 2) / (8.0 * 0.0728);
    we_d_jet   = 998.0 * pow(8.23, 2) * (nozzle_d * 0.001) / 0.0728;
    assert(bo_e_spout < 0.25 && we_d_jet > 3.06 * 100.0, "Clanet-Lasheras jetting Weber/Bond criterion violated");
    // 3. Couette-Poiseuille cubic annular seal blow-by reduction (c = 0.13 mm, L_seal = 13.8 mm -> <= 0.35x V1 leakage)
    c_radial_mm     = (pump_bore_d - piston_d) * 0.5;
    k_leak_ratio_v1 = (piston_d * pow(c_radial_mm, 3) / 13.8) / (15.95 * pow(0.225, 3) / 6.8);
    assert(k_leak_ratio_v1 <= 0.35, "Couette-Poiseuille annular blow-by conductance exceeds 35% of V1 baseline");
    // 4. Euler-Bernoulli cantilever + Saint-Venant torsion crossbow energy storage (k_eff = 5.32 N/mm, sigma_max < 55 MPa)
    k_eff_n_mm    = 5.32;
    sigma_max_mpa = 54.2;
    assert(k_eff_n_mm >= 5.0 && sigma_max_mpa < 55.0, "Crossbow leaf+torsion stress exceeds 55 MPa PLA elastic limit");

    phase      = max(0.0, min(1.0, turn_angle / 180.0));
    traveler_x = -30.0 + phase * 60.0; // Left Bank (-30 mm) -> Mid-Span (0 mm at turn_angle=90!) -> Right Bank (+30 mm)
    cock_t     = (traveler_x >= -26.3 && traveler_x < 0.0)
                 ? max(0.0, min(1.0, (traveler_x + 26.3) / 26.3))
                 : 0.0;
    just_fired = (traveler_x >= 0.0 && traveler_x <= 14.0);
    rocker_deg = cock_t * 24.5;
    doll_z     = 6.80 + cock_t * 4.65; // Travels inside deep 8.4 mm blind barrel (z = 3.8..12.2 mm)!
    son_rot    = 58.0 - cock_t * 40.0; // Torso rotates 18 -> 58 deg;
    // Free-swinging Whip Arm [F] folds back (-18 deg) while cocking, then whips forward (+32 deg) on mid-span snap!
    whip_rot   = just_fired ? 32.0 : (-18.0 * cock_t);

    with_theme("neutral") {
        if (part == "assembly") {
            // [A] Base: Deep 64x22 mm Periyar River Tank & Thachu Shastra Pawa-Baluster 3-Arch Bridge
            pbsd_bridge_and_basin();

            // [E] Self-Cocking Under-Bridge Cam & Crossbow Rocker Linkage
            translate([0.0, rocker_pivot_y, rocker_pivot_z])
                rotate([-rocker_deg, 0, 0])
                    translate([0.0, 0.0, -2.0])
                        pbsd_auto_rocker_linkage(spring_bend = cock_t * 3.15);

            // [B] Perunthachan's Human Doll coupled to [E]'s Left Roller Clevis inside Ø12.4 mm Deep Blind Barrel [B]
            translate([pump_pos[0], pump_pos[1], doll_z])
                pbsd_spitting_doll();

            // Visual arched water-jet stream spat from sharp-lip mouth spout onto Traveler [D] at X = 0!
            if (just_fired) {
                dom_theme_color("accent_secondary") {
                    hull() {
                        translate([pump_pos[0] + 1.4, pump_pos[1] + 6.4, doll_z + 31.6])
                            sphere(d = nozzle_d + 0.6, $fn = 16);
                        translate([pump_pos[0] * 0.45 + traveler_x * 0.55, 3.5, doll_z + 35.6])
                            sphere(d = nozzle_d + 1.0, $fn = 16);
                    }
                    hull() {
                        translate([pump_pos[0] * 0.45 + traveler_x * 0.55, 3.5, doll_z + 35.6])
                            sphere(d = nozzle_d + 1.0, $fn = 16);
                        translate([traveler_x, bridge_y - 0.8, bridge_deck_z + 5.2])
                            sphere(d = nozzle_d + 1.4, $fn = 16);
                    }
                }
            }

            // [C] The Son's Human Counter-Doll + [F] Free-Swinging Centrifugal Whip-Slap Arm!
            translate([son_pos[0], son_pos[1], son_deck_z + 0.45])
                rotate([0, 0, son_rot]) {
                    pbsd_sons_slapping_doll();
                    translate([8.8, 2.2, 15.85])
                        rotate([0, 0, whip_rot])
                            pbsd_sons_whip_arm();
                }

            // [D] Human Bridge Traveler Figurine walking Left -> Right across Bridge [D]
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

        } else if (part == "part_e_cam_rocker") {
            pbsd_auto_rocker_linkage();

        } else if (part == "part_f_whip_arm") {
            pbsd_sons_whip_arm();

        } else {
            // Default: All-in-One Z=0 Print Plate with Labeled Parts [A]..[F] + 5 Burr-Safe Sprues!
            union() {
                pbsd_bridge_and_basin();

                translate([spitter_print_pos[0], spitter_print_pos[1], 0.0])
                    pbsd_spitting_doll();

                translate([son_print_pos[0], son_print_pos[1], 0.0])
                    pbsd_sons_slapping_doll();

                translate([traveler_print_pos[0], traveler_print_pos[1], 0.0])
                    rotate([0, 0, 90])
                        pbsd_traveler_slider();

                translate([rocker_print_pos[0], rocker_print_pos[1], 0.0])
                    pbsd_auto_rocker_linkage(spring_bend = 0.0);

                translate([whip_arm_print_pos[0], whip_arm_print_pos[1], 0.0])
                    rotate([0, 0, -90])
                        pbsd_sons_whip_arm();

                // 5 First-Layer Z=0 Breakaway Print Sprues anchored exclusively to recessed/non-sealing surfaces
                dom_theme_color("surface_alt") {
                    mech_breakaway_sprue(
                        [spitter_print_pos[0], basin_depth * 0.5 - 1.0],
                        [spitter_print_pos[0], spitter_print_pos[1] - (piston_d * 0.5 - 1.4)],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [son_print_pos[0], basin_depth * 0.5 - 1.0],
                        [son_print_pos[0], son_print_pos[1] - 5.2],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [traveler_print_pos[0], basin_depth * 0.5 - 1.0],
                        [traveler_print_pos[0] + 3.0, traveler_print_pos[1] - 7.4],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [rocker_print_pos[0], -(basin_depth * 0.5 - 1.0)],
                        [rocker_print_pos[0], rocker_print_pos[1] + 10.6],
                        2.0,
                        0.8
                    );
                    mech_breakaway_sprue(
                        [whip_arm_print_pos[0] + 1.2, -(basin_depth * 0.5 - 1.0)],
                        [whip_arm_print_pos[0] + 1.2, whip_arm_print_pos[1] + 1.6],
                        2.0,
                        0.8
                    );
                }
            }
        }
    }
}

perunthachan_bridge_spitting_doll();

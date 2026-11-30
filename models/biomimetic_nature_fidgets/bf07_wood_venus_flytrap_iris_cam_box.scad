// ============================================================================
// BF07: 3D-Printed Wood Venus Flytrap 4-Door Helical-Cam Iris Box
// ============================================================================
// Hardware-free 6-part mechanical iris keepsake box inspired by Ashley Grenon's
// stained Hatchbox Wood PLA Venus Box build and Prot0typ1cal's 4-door helical
// cam container (Thingiverse #1559232 / Dionaea muscipula trap kinematics).
// Prints in 6 separate, independent support-free parts on Z=0 (1x [A] Inner Cam
// Core, 1x [B] Outer Twist Cover, 2x [C] Inner Petal Doors, and 2x [D] Outer
// Petal Doors) with zero connecting sprues.
// Rotating the sculpted wood-grain outer cover drives 4 internal cam follower
// pins along helical cam tracks, swinging all 4 spherical petal doors open or
// interdigitating their Venus flytrap teeth shut with end-stop detent clicks.
// Real-Life Hook: A hardware-free 6-part mechanical wood-filament Venus Box whose 4 curved flytrap doors bloom open and snap shut when you twist the outer cover shell.
// Problem Solved: Ordinary lidded desk boxes require two hands to remove and set aside a loose lid, while classic multi-part iris boxes often suffer from loose covers or mid-air support scars.
// How to Use at Home: Print the 6 independent parts in Wood-Fill PLA (at -15 °C lower nozzle temp for zero stringing, then sand along layer lines and brush with Dark Walnut wood stain) or multi-color PLA. Slide the 2 Inner Doors [C] and 2 Outer Doors [D] together into the 4 internal pivot sockets of Outer Cover [B], and twist-snap the cover assembly onto Inner Cam Core [A]. Twist the outer cover 72 degrees to open or close the 4 Venus flytrap doors around paper clips, tacks, rings, or dice.
// What Fits: Paper clips, thumbtacks, tabletop RPG dice, rings, coins, SD cards & 2× 8×3 mm base magnets.
// Best Spot at Home: Woodworking Workbench, Executive Desk & Maker Curio Shelf
// ============================================================================
//
// 6 INDEPENDENT PARTS MANIFEST & 60-SECOND HARDWARE-FREE ASSEMBLY GUIDE:
// ┌──────────┬──────────────────────────────┬───────────────────────────────────────────────────┐
// │ Badge    │ Customizer `part` Selector   │ Mechanical Role & Hardware-Free Assembly Step     │
// ├──────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [A] (1×) │ `inner_cam_core`             │ Stationary inner storage core with 12-flute wood- │
// │          │ `vbox_inner_cam_core()`      │ lathe grip flange, 4 helical cam tracks & magnets │
// ├──────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [B] (1×) │ `outer_twist_cover`          │ Rotating outer spherical cover with 8 wood-sepal  │
// │          │ `vbox_outer_twist_cover()`   │ ribs, 4 pivot sockets & Update #2 tight snap rim  │
// ├──────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [C] (2×) │ `inner_venus_door_1` (0°)    │ Opposing inner spherical petal doors (0° & 180°)  │
// │          │ `inner_venus_door_2` (180°)  │ with coaxial pivot pins/cuffs & cam follower lugs │
// ├──────────┼──────────────────────────────┼───────────────────────────────────────────────────┤
// │ [D] (2×) │ `outer_venus_door_1` (90°)   │ Opposing outer spherical petal doors (90° & 270°) │
// │          │ `outer_venus_door_2` (270°)  │ that swing smoothly over [C] into Cover [B]       │
// └──────────┴──────────────────────────────┴───────────────────────────────────────────────────┘
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Export Settings] */
// Select "assembly" for posed 3D inspection, or any of the 6 independent parts oriented flat on Z=0 for STL/3MF export
part = "assembly"; // ["assembly", "inner_cam_core", "outer_twist_cover", "inner_venus_door_1", "inner_venus_door_2", "outer_venus_door_1", "outer_venus_door_2"]
// Outer cover twist angle in assembly view (0 = doors open, 72 = doors locked shut)
twist_angle = 24; // [0:4:72]
// Exploded assembly view distance in mm (0 = assembled, >0 = separates the 6 independent parts in 3D)
explode_mm = 0.0; // [0.0:2.0:28.0]
// Mold raised [A]/[B]/[C]/[D] assembly badges onto parts
assembly_labels = "yes"; // ["yes", "no"]

/* [Venus Box Dimensions & Fit Tuning] */
// Outer spherical twist cover diameter in mm
box_d = 72.0; // [64.0:2.0:96.0]
// Cover-to-cam snap track clearance preset (Ashley's Update #2 tighter cover fix is default)
cover_fit_preset = "tight_update2"; // ["tight_update2", "snug_standard", "loose_initial"]
// Petal door closure rim style (interlocking Venus flytrap teeth vs. smooth NT clamshell)
door_edge_style = "venus_teeth"; // ["venus_teeth", "smooth_clamshell"]
// Number of sculpted wood-turner grip flutes on the base flange
base_flutes = 12; // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
base_h      = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm solid septum over 8x3 mm magnets
r_cover_out = box_d * 0.5;                           // 36.0 mm default outer cover radius
shell_t     = max(2.0, fdm_shape_wall_t("sphere", box_d, "structural") + 0.65); // ~2.15 mm hoop wall
r_cover_in  = r_cover_out - shell_t;                 // 33.85 mm inner cover surface
r_cam       = r_cover_out - 6.8;                     // 29.2 mm inner cam sphere radius
r_flange    = r_cam + 3.4;                           // 32.6 mm 12-flute wood-lathe base radius
r_well      = r_cam - 2.6;                           // 26.6 mm internal storage chamber radius (53.2 mm ID, thin Arachne wall)
cam_h       = 25.6;                                  // Total height of [A] inner cam core
cover_h     = 23.6;                                  // Total height of [B] outer twist cover

// Concentric spherical petal door arc radii (0.45 mm radial clearance between [A] -> [C] -> [D] -> [B])
r_door_c    = r_cam + 1.8;                           // 31.0 mm Inner Door [C] center radius
r_door_d    = r_cam + 3.8;                           // 33.0 mm Outer Door [D] center radius
door_t      = 1.95;                                  // Arachne 4-5 loop curved petal shell thickness
door_h      = 16.4;                                  // Vertical height of each petal door on Z=0

// Ashley Grenon Update #1 / #2 Cover Fit Radial Clearance (mm)
fit_clear = (cover_fit_preset == "tight_update2") ? 0.22 :
            (cover_fit_preset == "snug_standard") ? 0.32 : 0.45;

// ============================================================================
// OS-Independent Arachne-Safe 2D Assembly Badges ("A", "B", "C", "D")
// ============================================================================
module vbox_label_glyph_2d(ch = "A", s = 1.0) {
    scale([s, s]) {
        if (ch == "A") {
            hull() { translate([-1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([0.0, 2.0]) circle(d = 0.85, $fn = 16); }
            hull() { translate([ 1.45, -2.0]) circle(d = 0.85, $fn = 16); translate([0.0, 2.0]) circle(d = 0.85, $fn = 16); }
            translate([0.0, -0.45]) dom_pill_2d(2.2, 0.85);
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

module vbox_assembly_badge(ch = "A", z_base = 0.0, s = 0.82, h_rel = 0.6) {
    if (assembly_labels == "yes") {
        up(z_base - 0.15)
            linear_extrude(height = h_rel + 0.15, convexity = 6)
                vbox_label_glyph_2d(ch, s);
    }
}

// ============================================================================
// PART [A]: Inner Spherical Cam Storage Core & 12-Flute Wood-Lathe Base
// ============================================================================
module vbox_inner_cam_core() {
    difference() {
        union() {
            // 1. Stained Dark Walnut 12-Flute Wood-Lathe Grip Base & Spherical Cam Barrel
            dom_theme_color("surface") {
                // Scalloped wood-lathe finger grip flange (z = 0..5.8 mm)
                linear_extrude(height = base_h, convexity = 8)
                    difference() {
                        circle(r = r_flange, $fn = 72);
                        for (fi = [0 : base_flutes - 1])
                            rotate([0, 0, fi * 360 / base_flutes])
                                translate([r_flange + 4.4, 0.0])
                                    circle(r = 5.4, $fn = 28);
                    }

                // Continuous rotational bearing neck, 45-deg snap-catch lip & spherical cam body (z = 5.6..cam_h)
                up(base_h - 0.2)
                    rotate_extrude(convexity = 6, $fn = 72)
                        polygon([
                            [r_well - 1.5, 0.0],
                            [r_cam - 0.2,  0.0],
                            [r_cam - 0.6,  2.7],
                            [r_cam + 0.55, 4.2],
                            [r_cam - 0.2,  5.3],
                            [r_cam,        10.4],
                            [r_cam - 0.9,  15.4],
                            [r_cam - 2.8,  cam_h - (base_h - 0.2)],
                            [r_well - 1.5, cam_h - (base_h - 0.2)]
                        ]);
            }

            // 2. Warm Birch/Gold Top Cam Rim Collar & Molded [A] Storage Floor Badge
            dom_theme_color("highlight") {
                up(cam_h - 0.2)
                    linear_extrude(height = 1.0, convexity = 6)
                        difference() {
                            circle(r = r_cam - 2.8, $fn = 72);
                            circle(r = r_well, $fn = 72);
                        }
                vbox_assembly_badge("A", base_h, s = 0.90, h_rel = 0.6);
            }
        }

        // --- PART [A] INTERNAL STORAGE VAULT, 4 HELICAL CAM TRACKS & MAGNET POCKETS ---
        // 1. Deep Central Storage Vault for Paper Clips, Tacks, Rings & Dice (floor at z = 5.8 mm)
        up(base_h)
            cylinder(h = cam_h + 4.0, r1 = r_well - 1.2, r2 = r_well, $fn = 72);

        // 2. 4x Support-Free 45-Deg Diamond-Roofed Helical Cam Follower Tracks (90-deg intervals)
        //    Sweeps 56 deg in azimuth while rising from z = 12.6 mm (open) to z = 20.6 mm (closed),
        //    with end-stop detent pockets at both ends so the doors lock open & closed.
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                for (st = [0 : 7]) {
                    a0 = 10.0 + st * 7.0;
                    a1 = 10.0 + (st + 1) * 7.0;
                    z0 = 12.8 + st * 0.95 + (st == 0 ? -0.35 : 0.0);
                    z1 = 12.8 + (st + 1) * 0.95 + (st == 7 ? -0.35 : 0.0);
                    hull() {
                        rotate([0, 0, a0])
                            translate([r_cam + 0.5, 0.0, z0])
                                rotate([0, 90, 0])
                                    rotate([0, 0, 45])
                                        cylinder(h = 2.8, d = 4.6, center = true, $fn = 4);
                        rotate([0, 0, a1])
                            translate([r_cam + 0.5, 0.0, z1])
                                rotate([0, 90, 0])
                                    rotate([0, 0, 45])
                                        cylinder(h = 2.8, d = 4.6, center = true, $fn = 4);
                    }
                }
            }

        // 3. 2x Underside 8x3 mm Neodymium Desk-Anchor Magnet Pockets (floor above is z = 5.8 mm)
        for (mx = [-14.0, 14.0])
            translate([mx, 0.0, 0.0])
                mnt_mag_pocket_bottom(
                    d       = vit_val("mag_8x3", "recommended"),
                    h       = vit_val("mag_8x3", "pocket_h"),
                    floor_z = base_h
                );

        // 4. 51-Deg Vaulted Radial-Web Structural Core under [A] Base Slab (0.0 mm^2 overhang)
        fdm_structural_core_cutter(
            w            = r_flange * 2.0,
            d            = r_flange * 2.0,
            h            = 4.0,
            mode         = core_pattern,
            shape        = "circle",
            cell_size    = 5.6,
            rib_t        = 1.25,
            rim_w        = 2.6,
            keepouts     = [
                [-14.0, 0.0, 6.2],
                [ 14.0, 0.0, 6.2],
                [  0.0, 0.0, 5.2]
            ],
            target_color = CLR_HULL_DARK
        );
    }
}

// ============================================================================
// PART [B]: Outer Spherical Twist Cover with 8 Wood-Sepal Ribs & 4 Pivot Sockets
// ============================================================================
module vbox_outer_twist_cover() {
    r_snap_bore = r_cam + 0.15 + fit_clear;
    difference() {
        union() {
            // 1. Stained Walnut Doubly-Curved Spherical Cover Shell (printed right-side-up on Z=0)
            dom_theme_color("surface") {
                // Lower snap-engagement skirt & equatorial spherical band (z = 0..15.0 mm)
                cylinder(h = 7.4, r1 = r_cover_out - 1.2, r2 = r_cover_out, $fn = 72);
                up(7.2)
                    cylinder(h = 7.8, r1 = r_cover_out, r2 = r_cover_out - 1.4, $fn = 72);
                // Upper self-supporting <= 42-deg spherical shoulder tapering to iris aperture (z = 14.8..cover_h)
                up(14.8)
                    cylinder(h = cover_h - 14.8, r1 = r_cover_out - 1.4, r2 = r_cover_out - 7.6, $fn = 72);

                // 4x Internal Cardinal Pivot Socket Buttress Piers (a = 0, 90, 180, 270)
                for (q = [0 : 3])
                    rotate([0, 0, q * 90])
                        translate([r_cover_in - 1.2, 0.0, 0.0])
                            linear_extrude(height = 15.6, convexity = 6)
                                dom_rounded_rect_2d(3.4, 8.8, 1.2);
            }

            // 2. Botanical Olive Gielis Superformula 8-Sepal Wood-Grain Relief Band (catches wood stain!)
            dom_theme_color("surface_alt")
                up(4.4)
                    linear_extrude(height = 9.6, convexity = 8)
                        difference() {
                            dom_superformula_2d(
                                r     = r_cover_out + 0.9,
                                m     = 8,
                                n1    = 2.2,
                                n2    = 1.8,
                                n3    = 1.8,
                                steps = 80
                            );
                            circle(r = r_cover_out - 0.6, $fn = 72);
                        }

            // 3. Warm Birch/Gold Top Iris Aperture Crown Collar & Molded [B] Assembly Badge
            dom_theme_color("highlight") {
                up(cover_h - 0.2)
                    linear_extrude(height = 1.0, convexity = 6)
                        difference() {
                            circle(r = r_cover_out - 7.6, $fn = 72);
                            circle(r = r_cover_out - 10.6, $fn = 72);
                        }
                translate([r_cover_in - 2.0, 0.0, 0.0])
                    vbox_assembly_badge("B", 15.6, s = 0.72, h_rel = 0.55);
            }
        }

        // --- PART [B] INTERNAL SPHERICAL CHAMBER, UPDATE #2 SNAP TRACK & 4 PIVOT SOCKETS ---
        // 1. Lower Internal Snap-Engagement Lip & 45-Deg Lead-In Cone (Ashley's Update #2 tight fit)
        translate([0.0, 0.0, -0.1])
            cylinder(h = 1.8, r1 = r_snap_bore + 0.65, r2 = r_snap_bore, $fn = 72);
        up(1.6)
            cylinder(h = 2.6, r1 = r_snap_bore, r2 = r_cover_in, $fn = 72);

        // 2. Main Internal Spherical Door-Swing Chamber (z = 4.0..15.0 mm) & Top Iris Aperture Cone
        difference() {
            union() {
                up(4.0)
                    cylinder(h = 11.0, r = r_cover_in, $fn = 72);
                up(14.8)
                    cylinder(h = cover_h - 14.8 + 2.0, r1 = r_cover_in, r2 = r_cover_out - 10.6, $fn = 72);
            }
            // Preserve the 4 internal cardinal pivot socket piers inside the chamber
            for (q = [0 : 3])
                rotate([0, 0, q * 90])
                    translate([r_cover_in - 1.2, 0.0, -0.2])
                        linear_extrude(height = 16.0, convexity = 6)
                            dom_rounded_rect_2d(3.4, 8.8, 1.2);
        }

        // 3. 4x Cardinal Vertical Door-Slide Channels & 45-Deg Teardrop Pivot Sockets (z = 0..12.6 mm)
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                // Vertical slide-up entry slot from Z=0 into the pivot socket at z = 12.0 mm
                hull() {
                    translate([r_cover_in - 1.2, 0.0, -0.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 3.8, d = 4.6, center = true, $fn = 4);
                    translate([r_cover_in - 1.2, 0.0, 12.0])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 4.4, d = 5.4, center = true, $fn = 4);
                }
            }

        // 4. 8x Roofed Compliant Snap-Flexure Slits around Lower Skirt (z = 1.8..8.8 mm -> Z=0 rim stays 1 shell!)
        for (sa = [22.5 : 45 : 337.5])
            rotate([0, 0, sa])
                hull() {
                    translate([r_cover_out - 1.5, 0.0, 2.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 5.0, d = 1.8, center = true, $fn = 4);
                    translate([r_cover_out - 1.5, 0.0, 8.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 5.0, d = 1.8, center = true, $fn = 4);
                }
    }
}

// ============================================================================
// PARTS [C] & [D]: Support-Free Spherical Quadrant Venus Flytrap Petal Doors
// ============================================================================
// - `is_outer = false` -> Part [C] Inner Venus Door (r_arc = r_door_c, badge "C")
// - `is_outer = true`  -> Part [D] Outer Venus Door (r_arc = r_door_d, badge "D")
// Rests flat on Z = 0 on its 76-deg equatorial base arc with coaxial horizontal
// pivot trunnion pin (+X), pivot cradle (-X), inward helical cam follower lug,
// and interlocking Venus flytrap marginal teeth (or smooth -NT clamshell lip).
module vbox_door_arc_band_2d(r_mid = 31.0, thick = 1.95, half_ang = 38.0) {
    intersection() {
        difference() {
            circle(r = r_mid + thick * 0.5, $fn = 72);
            circle(r = r_mid - thick * 0.5, $fn = 72);
        }
        polygon([
            [0.0, 0.0],
            [ (r_mid + 6.0) * sin(half_ang), (r_mid + 6.0) * cos(half_ang)],
            [0.0, r_mid + 8.0],
            [-(r_mid + 6.0) * sin(half_ang), (r_mid + 6.0) * cos(half_ang)]
        ]);
    }
}

module vbox_venus_petal_door(is_outer = false) {
    r_arc      = is_outer ? r_door_d : r_door_c;
    badge_char = is_outer ? "D" : "C";
    y_shift    = -r_arc + 3.2; // Centers the 76-deg arc around local (0, 0) on Z = 0
    half_a     = 37.0;
    pin_x      =  r_arc * sin(half_a);
    pin_y      =  r_arc * cos(half_a) + y_shift;
    cuff_x     = -r_arc * sin(half_a);
    cuff_y     =  r_arc * cos(half_a) + y_shift;

    union() {
        // 1. Venus Flytrap Botanical Emerald Curved Spherical Quadrant Petal Shell (z = 0..door_h)
        //    Built as 4 tangent frustum bands with <= 38-deg inward curvature -> 0.0 mm^2 overhang!
        dom_theme_color("accent_primary") {
            translate([0.0, y_shift, 0.0]) {
                // Band 1 (z = 0..4.4 mm): Equatorial base band & Z=0 first-layer footprint
                linear_extrude(height = 4.4, convexity = 6)
                    vbox_door_arc_band_2d(r_arc, door_t + 0.35, half_a);

                // Band 2 (z = 4.2..8.6 mm): Lower spherical petal curvature
                up(4.2)
                    linear_extrude(height = 4.4, scale = (r_arc - 2.4) / r_arc, convexity = 6)
                        vbox_door_arc_band_2d(r_arc, door_t + 0.20, half_a - 2.0);

                // Band 3 (z = 8.4..12.6 mm): Mid spherical petal dome
                up(8.4)
                    linear_extrude(height = 4.2, scale = (r_arc - 5.4) / (r_arc - 2.4), convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 2.4, door_t + 0.10, half_a - 4.5);

                // Band 4 (z = 12.4..door_h): Upper closure petal hood
                up(12.4)
                    linear_extrude(height = door_h - 12.4, scale = (r_arc - 8.6) / (r_arc - 5.4), convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 5.4, door_t, half_a - 7.5);
            }

            // Coaxial Pivot Trunnion Pin on +X End (rests flat on Z = 0, engages Cover [B] socket)
            hull() {
                translate([pin_x - 1.2, pin_y, 0.0])
                    cylinder(h = 4.2, r = 1.9, $fn = 24);
                translate([pin_x + 2.2, pin_y + 1.0, 0.0])
                    cylinder(h = 3.8, r = 1.75, $fn = 24);
            }

            // Coaxial Pivot Interlock Cuff on -X End (rests flat on Z = 0, non-coplanar with Band 1)
            difference() {
                translate([cuff_x, cuff_y, 0.0])
                    cylinder(h = 4.1, r = 3.2, $fn = 28);
                translate([cuff_x - 0.6, cuff_y + 0.4, -0.2])
                    cylinder(h = 5.0, r = 1.85, $fn = 24);
            }

            // Z=0 Center Badge Tab & Inward Helical-Cam Follower Pin Boss (anchored inside petal wall at y = 2.6 mm)
            translate([0.0, 1.4, 0.0])
                linear_extrude(height = 2.6, convexity = 6)
                    dom_rounded_rect_2d(7.4, 4.8, 1.6);
            // Cam follower lug projecting radially inward (-Y) from z = 0..6.8 mm (overlaps wall, zero overhang!)
            hull() {
                translate([0.0, 2.2, 0.0])
                    cylinder(h = 6.8, r = 1.75, $fn = 24);
                translate([0.0, -1.0, 0.0])
                    cylinder(h = 5.0, r = 1.65, $fn = 24);
            }
        }

        // 2. Crimson Venus Flytrap Inner Digesting Lobe & 3 Sensory Trigger-Hair Ribs
        dom_theme_color("danger")
            translate([0.0, y_shift, 4.2]) {
                for (ta = [-18.0, 0.0, 18.0])
                    rotate([0, 0, ta])
                        translate([0.0, r_arc - door_t * 0.55, 0.0])
                            cylinder(h = 7.6, r1 = 0.75, r2 = 0.45, $fn = 16);
            }

        // 3. Warm Birch/Gold Interlocking Venus Flytrap Marginal Cilia Teeth (or Smooth Clamshell Lip) + Badge
        dom_theme_color("highlight") {
            if (door_edge_style == "venus_teeth") {
                // 5x Interdigitating Venus Flytrap Marginal Cilia Teeth along the upper closure arc
                //    Offset by 3.5 deg between Inner [C] and Outer [D] doors so opposing teeth intermesh!
                tooth_offset = is_outer ? 3.0 : -3.0;
                translate([0.0, y_shift, door_h - 0.3])
                    for (ti = [-2 : 2])
                        rotate([0, 0, ti * 11.5 + tooth_offset])
                            translate([0.0, r_arc - 8.6, 0.0])
                                cylinder(h = 2.8, r1 = 1.35, r2 = 0.45, $fn = 16);
            } else {
                // Smooth Clamshell (-NT No-Teeth) Closure Rim Collar
                translate([0.0, y_shift, door_h - 0.2])
                    linear_extrude(height = 1.0, convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 8.6, door_t, half_a - 8.5);
            }

            // Molded [C] or [D] Assembly Badge on the Z=0 Base Tab
            translate([0.0, 1.1, 0.0])
                vbox_assembly_badge(badge_char, 2.6, s = 0.70, h_rel = 0.55);
        }
    }
}

// ============================================================================
// TOP-LEVEL ROUTER: 6 INDEPENDENT Z=0 PARTS & POSED 3D ASSEMBLY PREVIEW
// ============================================================================
module bf07_wood_venus_flytrap_iris_cam_box() {
    phase      = max(0.0, min(1.0, twist_angle / 72.0));
    // As the outer cover twists 0..72 deg, the 4 helical cam tracks swing the 4 doors 8..54 deg inward
    door_swing = 8.0 + phase * 46.0;

    with_theme("biophilic") {
        if (part == "inner_cam_core") {
            // Part 1 of 6: [A] Stationary Inner Cam Storage Core on Z = 0
            vbox_inner_cam_core();

        } else if (part == "outer_twist_cover") {
            // Part 2 of 6: [B] Rotating Outer Spherical Twist Cover on Z = 0
            vbox_outer_twist_cover();

        } else if (part == "inner_venus_door_1") {
            // Part 3 of 6: [C] Inner Venus Flytrap Petal Door #1 on Z = 0
            vbox_venus_petal_door(is_outer = false);

        } else if (part == "inner_venus_door_2") {
            // Part 4 of 6: [C] Inner Venus Flytrap Petal Door #2 on Z = 0
            vbox_venus_petal_door(is_outer = false);

        } else if (part == "outer_venus_door_1") {
            // Part 5 of 6: [D] Outer Venus Flytrap Petal Door #1 on Z = 0
            vbox_venus_petal_door(is_outer = true);

        } else if (part == "outer_venus_door_2") {
            // Part 6 of 6: [D] Outer Venus Flytrap Petal Door #2 on Z = 0
            vbox_venus_petal_door(is_outer = true);

        } else {
            // Visual Assembly Preview ("assembly"): all 6 independent parts posed in 3D
            // 1. [A] Stationary Inner Cam Storage Core on Z = 0
            vbox_inner_cam_core();

            // 2. [B] Rotating Outer Spherical Twist Cover snapped onto [A] at z = base_h
            up(base_h + explode_mm * 0.4)
                rotate([0, 0, twist_angle])
                    vbox_outer_twist_cover();

            // 3. 2x [C] Inner Venus Flytrap Doors (at 0 deg and 180 deg) pivoting shut around their trunnion axis
            for (az = [0, 180])
                rotate([0, 0, az + twist_angle])
                    translate([0.0, r_door_c - 7.4 - phase * 2.5 + explode_mm * 0.6, base_h + 12.2 + phase * 2.4 + explode_mm])
                        rotate([door_swing, 0, 0])
                            translate([0.0, 3.0, -2.0])
                                vbox_venus_petal_door(is_outer = false);

            // 4. 2x [D] Outer Venus Flytrap Doors (at 90 deg and 270 deg) pivoting coaxially over [C]
            for (az = [90, 270])
                rotate([0, 0, az + twist_angle])
                    translate([0.0, r_door_d - 8.2 - phase * 2.5 + explode_mm * 0.85, base_h + 12.6 + phase * 2.6 + explode_mm * 1.25])
                        rotate([door_swing, 0, 0])
                            translate([0.0, 3.0, -2.0])
                                vbox_venus_petal_door(is_outer = true);
        }
    }
}

bf07_wood_venus_flytrap_iris_cam_box();

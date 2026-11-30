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
// Outer spherical twist cover diameter in mm (12-point star base flange extends to 1.18x box_d)
box_d = 72.0; // [64.0:2.0:96.0]
// Cover-to-cam snap track clearance preset (Ashley's Update #2 tighter cover fix is default)
cover_fit_preset = "tight_update2"; // ["tight_update2", "snug_standard", "loose_initial"]
// Petal door closure rim style (interlocking Venus flytrap teeth vs. smooth NT clamshell)
door_edge_style = "venus_teeth"; // ["venus_teeth", "smooth_clamshell"]
// Number of sculpted wood-turner star-wheel grip scallops on the base flange
base_flutes = 12; // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
base_h      = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm solid septum over 8x3 mm magnets
r_cover_out = box_d * 0.5;                           // 36.0 mm default outer spherical cover radius
shell_t     = max(2.1, fdm_shape_wall_t("sphere", box_d, "structural") + 0.75); // ~2.25 mm hoop wall
r_cover_in  = r_cover_out - shell_t;                 // 33.75 mm inner cover spherical surface
r_cam       = r_cover_out - 6.0;                     // 30.0 mm outer spherical cam dome radius
r_flange    = r_cam + 12.6;                          // 42.6 mm wide 12-point star-wheel base radius (wider than cover!)
r_well      = r_cam - 6.2;                           // 23.8 mm internal storage barrel radius (47.6 mm ID, 6.2 mm cam wall)
r_snap_ring = r_cam + 3.45;                          // 33.45 mm slotted cantilever snap-latch collar radius
cam_h       = 33.6;                                  // Total height of [A] inner cam core (4 cam towers)
cover_h     = 26.8;                                  // Total height of [B] outer twist cover

// Concentric spherical petal door arc radii (0.45 mm radial clearance between [A] -> [C] -> [D] -> [B])
r_door_c    = r_cam + 1.45;                          // 31.45 mm Inner Door [C] center radius
r_door_d    = r_cam + 3.15;                          // 33.15 mm Outer Door [D] center radius
door_t      = 1.85;                                  // Arachne 4-loop curved petal shell thickness
door_h      = 19.2;                                  // Vertical height of each petal door on Z=0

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
// PART [A]: Inner Spherical Cam Core, 4 Cam Towers, 8 Snap Prongs & 12-Point Star Base
// ============================================================================
// Faithfully models the complete Venus Box CAM core architecture:
//   1. Wide 12-point scalloped star-wheel finger-grip base flange (r_flange = 42.6 mm,
//      extending 6.6 mm outside the spherical cover so COVER rests on the star shelf).
//   2. Annular snap-retention moat & 8 slotted cantilever spring-latch castellations
//      (with 16 rounded vertical post ends and a 45-deg outward snap barb) that
//      flex elastically when outer_twist_cover snaps on.
//   3. Doubly-curved spherical cam dome (r_cam = 30.0 mm, z = 5.6..33.6 mm) sculpted
//      into 4 raised spherical cam towers separated by 4 deep U-shaped rim saddles.
//   4. 4 deep (5.4 mm radial depth) 45-deg vaulted helical cam follower channels
//      with lower (open) and upper (closed) horizontal detent lock seats.
module vbox_star_wheel_2d(r_tip = 42.6, flutes = 12) {
    r_cut_c = r_tip + 6.4;
    r_cut   = (r_tip * 3.1415926 / flutes) * 0.92;
    difference() {
        circle(r = r_tip, $fn = 96);
        for (fi = [0 : flutes - 1])
            rotate([0, 0, fi * 360 / flutes + 180 / flutes])
                translate([r_cut_c, 0.0])
                    circle(r = r_cut, $fn = 36);
    }
}

module vbox_inner_cam_core() {
    difference() {
        union() {
            // 1. Stained Dark Walnut 12-Point Star-Wheel Base, 8 Snap-Latch Prongs & 4-Tower Spherical Cam Dome
            dom_theme_color("surface") {
                // Wide 12-point scalloped star-wheel finger-grip flange (z = 0..5.8 mm) with beveled top rim
                hull() {
                    linear_extrude(height = base_h - 1.2, convexity = 8)
                        vbox_star_wheel_2d(r_flange, base_flutes);
                    up(base_h - 1.2)
                        linear_extrude(height = 1.2, convexity = 8)
                            offset(r = -1.0)
                                vbox_star_wheel_2d(r_flange, base_flutes);
                }

                // Raised Cover-Bearing Seat Shoulder & 8-Segment Slotted Cantilever Snap-Latch Collar (z = 5.6..12.4 mm)
                // Annular snap collar sits outside the inner cam dome (r = r_cam + 1.6..r_snap_ring)
                difference() {
                    up(base_h - 0.2)
                        rotate_extrude(convexity = 6, $fn = 80)
                            polygon([
                                [r_cam - 1.5,         0.0],
                                [r_snap_ring + 0.4,   0.0],
                                [r_snap_ring - 0.1,   3.0],
                                [r_snap_ring + 0.75,  4.5],
                                [r_snap_ring - 0.35,  6.6],
                                [r_cam + 1.55,        6.6],
                                [r_cam + 1.55,        1.8],
                                [r_cam - 1.5,         1.8]
                            ]);

                    // 8x Radial Spring-Flexure Slots dividing the snap collar into 8 compliant cantilever prongs
                    for (si = [0 : 7])
                        rotate([0, 0, si * 45 + 22.5])
                            translate([r_snap_ring, 0.0, base_h + 4.0])
                                cube([6.0, 2.4, 6.8], center = true);
                }

                // Doubly-Curved Spherical Cam Dome Body (z = 5.6..cam_h = 33.6 mm, equator at z = 18.0 mm)
                // Every outer wall slope stays <= 42 deg from vertical -> 100% support-free!
                up(base_h - 0.2)
                    rotate_extrude(convexity = 6, $fn = 80)
                        polygon([
                            [r_well - 1.6,  0.0],
                            [r_cam - 1.4,   0.0],
                            [r_cam - 0.5,   4.4],
                            [r_cam,         9.6],
                            [r_cam + 0.2,  13.6],
                            [r_cam - 0.4,  17.8],
                            [r_cam - 1.7,  22.0],
                            [r_cam - 3.6,  25.6],
                            [r_cam - 5.4,  cam_h - (base_h - 0.2)],
                            [r_well - 1.6, cam_h - (base_h - 0.2)]
                        ]);
            }

            // 2. Botanical Olive 12-Point Star-Wheel Wood-Inlay Bezel & Snap-Collar Accent Ring
            dom_theme_color("surface_alt") {
                up(base_h - 0.2)
                    linear_extrude(height = 1.0, convexity = 8)
                        difference() {
                            offset(r = -1.2)
                                vbox_star_wheel_2d(r_flange, base_flutes);
                            circle(r = r_snap_ring + 0.6, $fn = 80);
                        }
            }

            // 3. Warm Birch/Gold 4-Tower Cam Rim Crown & Molded [A] Storage Floor Badge
            dom_theme_color("highlight") {
                difference() {
                    up(cam_h - 0.2)
                        linear_extrude(height = 1.0, convexity = 6)
                            difference() {
                                circle(r = r_cam - 5.4, $fn = 80);
                                circle(r = r_well, $fn = 80);
                            }
                    // Trim crown across the 4 U-shaped quadrant door-arm saddles
                    for (q = [0 : 3])
                        rotate([0, 0, q * 90 + 45])
                            translate([r_cam - 4.0, 0.0, cam_h + 0.3])
                                rotate([0, 90, 0])
                                    cylinder(h = 18.0, r = 9.8, center = true, $fn = 40);
                }
                vbox_assembly_badge("A", base_h, s = 0.92, h_rel = 0.6);
            }
        }

        // --- PART [A] INTERNAL STORAGE VAULT, 4 U-SADDLES, 4 DEEP HELICAL CAM SLOTS & MAGNETS ---
        // 1. Deep Central Cylindrical Storage Vault (44.4 mm ID, depth 28.0 mm, floor at z = 5.8 mm)
        up(base_h)
            cylinder(h = cam_h + 4.0, r1 = r_well - 1.0, r2 = r_well, $fn = 80);

        // 2. 4x Deep Swooping U-Shaped Quadrant Rim Saddles (a = 45, 135, 225, 315; z = 25.0..35.0 mm)
        //    Sculpts the upper cam sphere into 4 distinct raised cam towers (like CAM.step!)
        //    and gives the 4 doors' inward cam-follower arms full swing clearance at the top rim!
        for (q = [0 : 3])
            rotate([0, 0, q * 90 + 45])
                hull() {
                    translate([r_cam - 3.6, 0.0, cam_h - 0.8])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 15.0, d = 12.5, center = true, $fn = 4);
                    translate([r_cam - 3.6, 0.0, cam_h + 6.0])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 15.0, d = 19.5, center = true, $fn = 4);
                }

        // 3. 4x Deep (4.2 mm radial depth) Support-Free 45-Deg Vaulted Helical Cam Follower Channels
        //    Sweeps 52 deg across each cam tower from z = 14.2 mm (Open lock detent) up to
        //    z = 25.6 mm (Closed lock detent), leaving a solid 2.0 mm inner storage barrel wall
        //    and a solid retaining end-stop wall before each U-shaped saddle!
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                // Lower horizontal Open-Lock Detent Seat (a = -27..-20 deg at z = 14.2 mm)
                hull() {
                    for (ad = [-27.0, -20.0])
                        rotate([0, 0, ad])
                            translate([r_cam - 1.0, 0.0, 14.2])
                                rotate([0, 90, 0])
                                    rotate([0, 0, 45])
                                        cylinder(h = 6.2, d = 5.2, center = true, $fn = 4);
                }
                // Main Helical Cam Ramp (a = -20..+18 deg, rising z = 14.2..25.6 mm)
                for (st = [0 : 9]) {
                    a0 = -20.0 + st * 3.8;
                    a1 = -20.0 + (st + 1) * 3.8;
                    z0 = 14.2 + st * 1.14;
                    z1 = 14.2 + (st + 1) * 1.14;
                    hull() {
                        rotate([0, 0, a0])
                            translate([r_cam - 1.0, 0.0, z0])
                                rotate([0, 90, 0])
                                    rotate([0, 0, 45])
                                        cylinder(h = 6.2, d = 5.2, center = true, $fn = 4);
                        rotate([0, 0, a1])
                            translate([r_cam - 1.0, 0.0, z1])
                                rotate([0, 90, 0])
                                    rotate([0, 0, 45])
                                        cylinder(h = 6.2, d = 5.2, center = true, $fn = 4);
                    }
                }
                // Upper horizontal Closed-Lock Detent Seat (a = +18..+25 deg at z = 25.6->25.2 mm)
                hull() {
                    rotate([0, 0, 18.0])
                        translate([r_cam - 1.0, 0.0, 25.6])
                            rotate([0, 90, 0])
                                rotate([0, 0, 45])
                                    cylinder(h = 6.2, d = 5.2, center = true, $fn = 4);
                    rotate([0, 0, 25.0])
                        translate([r_cam - 1.0, 0.0, 25.2])
                            rotate([0, 90, 0])
                                rotate([0, 0, 45])
                                    cylinder(h = 6.2, d = 5.2, center = true, $fn = 4);
                }
            }

        // 4. 2x Underside 8x3 mm Neodymium Desk-Anchor Magnet Pockets (floor above is z = 5.8 mm)
        for (mx = [-15.0, 15.0])
            translate([mx, 0.0, 0.0])
                mnt_mag_pocket_bottom(
                    d       = vit_val("mag_8x3", "recommended"),
                    h       = vit_val("mag_8x3", "pocket_h"),
                    floor_z = base_h
                );

        // 5. 51-Deg Vaulted Radial-Web Structural Core under [A] 12-Point Star Base (0.0 mm^2 overhang)
        fdm_structural_core_cutter(
            w            = (r_flange - 5.0) * 2.0,
            d            = (r_flange - 5.0) * 2.0,
            h            = 4.0,
            mode         = core_pattern,
            shape        = "circle",
            cell_size    = 5.8,
            rib_t        = 1.25,
            rim_w        = 2.8,
            keepouts     = [
                [-15.0, 0.0, 6.4],
                [ 15.0, 0.0, 6.4],
                [  0.0, 0.0, 5.4]
            ],
            target_color = CLR_HULL_DARK
        );
    }
}

// ============================================================================
// PART [B]: Outer Spherical Twist Cover with 8 Wood-Sepal Ribs & 4 Pivot Sockets
// ============================================================================
module vbox_outer_twist_cover() {
    r_snap_bore = r_snap_ring + 0.15 + fit_clear;
    difference() {
        union() {
            // 1. Stained Walnut Doubly-Curved Spherical Cover Dome (printed right-side-up on Z=0)
            dom_theme_color("surface") {
                // Lower snap-engagement skirt & equatorial spherical band (z = 0..16.4 mm)
                cylinder(h = 8.2, r1 = r_cover_out - 0.8, r2 = r_cover_out, $fn = 80);
                up(8.0)
                    cylinder(h = 8.4, r1 = r_cover_out, r2 = r_cover_out - 1.6, $fn = 80);
                // Upper self-supporting <= 42-deg spherical dome tapering to iris aperture (z = 16.2..cover_h)
                up(16.2)
                    cylinder(h = cover_h - 16.2, r1 = r_cover_out - 1.6, r2 = r_cover_out - 9.2, $fn = 80);

                // 4x Internal Cardinal Pivot Socket Buttress Piers (a = 0, 90, 180, 270)
                for (q = [0 : 3])
                    rotate([0, 0, q * 90])
                        translate([r_cover_in - 1.3, 0.0, 0.0])
                            linear_extrude(height = 17.2, convexity = 6)
                                dom_rounded_rect_2d(3.6, 9.2, 1.3);
            }

            // 2. Botanical Olive Gielis Superformula 8-Sepal Wood-Grain Relief Band (catches wood stain!)
            dom_theme_color("surface_alt")
                up(4.8)
                    linear_extrude(height = 10.6, convexity = 8)
                        difference() {
                            dom_superformula_2d(
                                r     = r_cover_out + 0.9,
                                m     = 8,
                                n1    = 2.2,
                                n2    = 1.8,
                                n3    = 1.8,
                                steps = 80
                            );
                            circle(r = r_cover_out - 0.6, $fn = 80);
                        }

            // 3. Warm Birch/Gold Top Iris Aperture Crown Collar & Molded [B] Assembly Badge
            dom_theme_color("highlight") {
                up(cover_h - 0.2)
                    linear_extrude(height = 1.0, convexity = 6)
                        difference() {
                            circle(r = r_cover_out - 9.2, $fn = 80);
                            circle(r = r_cover_out - 12.2, $fn = 80);
                        }
                translate([r_cover_in - 2.1, 0.0, 0.0])
                    vbox_assembly_badge("B", 17.2, s = 0.72, h_rel = 0.55);
            }
        }

        // --- PART [B] INTERNAL SPHERICAL CHAMBER, UPDATE #2 SNAP TRACK & 4 PIVOT SOCKETS ---
        // 1. Lower Internal Snap-Engagement Groove mating with [A]'s 8 slotted snap prongs
        translate([0.0, 0.0, -0.1])
            cylinder(h = 2.0, r1 = r_snap_bore + 0.65, r2 = r_snap_bore, $fn = 80);
        up(1.8)
            cylinder(h = 2.8, r1 = r_snap_bore, r2 = r_snap_bore + 0.85, $fn = 80);
        up(4.4)
            cylinder(h = 2.2, r1 = r_snap_bore + 0.85, r2 = r_cover_in, $fn = 80);

        // 2. Main Internal Spherical Door-Swing Chamber (z = 6.4..16.4 mm) & Top Iris Aperture Cone
        difference() {
            union() {
                up(6.4)
                    cylinder(h = 10.0, r = r_cover_in, $fn = 80);
                up(16.2)
                    cylinder(h = cover_h - 16.2 + 2.0, r1 = r_cover_in, r2 = r_cover_out - 12.2, $fn = 80);
            }
            // Preserve the 4 internal cardinal pivot socket piers inside the chamber
            for (q = [0 : 3])
                rotate([0, 0, q * 90])
                    translate([r_cover_in - 1.3, 0.0, -0.2])
                        linear_extrude(height = 17.6, convexity = 6)
                            dom_rounded_rect_2d(3.6, 9.2, 1.3);
        }

        // 3. 4x Cardinal Vertical Door-Slide Channels & 45-Deg Teardrop Pivot Sockets (z = 0..13.8 mm)
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                hull() {
                    translate([r_cover_in - 1.3, 0.0, -0.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 4.0, d = 4.8, center = true, $fn = 4);
                    translate([r_cover_in - 1.3, 0.0, 13.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 4.6, d = 5.8, center = true, $fn = 4);
                }
            }

        // 4. 8x Roofed Compliant Snap-Flexure Slits around Lower Skirt (z = 1.8..9.6 mm -> Z=0 rim stays 1 shell!)
        for (sa = [22.5 : 45 : 337.5])
            rotate([0, 0, sa])
                hull() {
                    translate([r_cover_out - 1.5, 0.0, 2.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 5.0, d = 1.8, center = true, $fn = 4);
                    translate([r_cover_out - 1.5, 0.0, 9.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cylinder(h = 5.0, d = 1.8, center = true, $fn = 4);
                }
    }
}

// ============================================================================
// PARTS [C] & [D]: Spherical Quadrant Venus Doors with Gimbal Ring Arms & Cam Pin
// ============================================================================
// Faithfully models the interlocking INDOOR / OUTDOOR Venus Box petal doors:
//   - Spherical quadrant petal shell (z = 0..door_h) curving smoothly to the upper jaw rim
//   - Extended +X equatorial gimbal arm with a coaxial pivot trunnion pin (engages COVER)
//   - Extended -X equatorial gimbal eye ring (receives the adjacent door's +X pivot pin!)
//   - Deep inward-projecting helical cam-follower arm & pin (rides inside CAM's 5.4 mm slot)
//   - 6 curved Venus flytrap marginal cilia teeth (or smooth -NT clamshell rim)
module vbox_door_arc_band_2d(r_mid = 31.4, thick = 1.85, half_ang = 41.0) {
    intersection() {
        difference() {
            circle(r = r_mid + thick * 0.5, $fn = 80);
            circle(r = r_mid - thick * 0.5, $fn = 80);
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
    y_shift    = -r_arc + 3.4; // Centers the 82-deg equatorial arc around local (0, 0) on Z = 0
    half_a     = 40.5;
    pin_x      =  r_arc * sin(half_a);
    pin_y      =  r_arc * cos(half_a) + y_shift;
    cuff_x     = -r_arc * sin(half_a);
    cuff_y     =  r_arc * cos(half_a) + y_shift;

    union() {
        // 1. Venus Flytrap Botanical Emerald Curved Spherical Quadrant Petal Shell (z = 0..door_h)
        dom_theme_color("accent_primary") {
            translate([0.0, y_shift, 0.0]) {
                // Band 1 (z = 0..4.8 mm): Equatorial base band & Z=0 first-layer footprint
                linear_extrude(height = 4.8, convexity = 6)
                    vbox_door_arc_band_2d(r_arc, door_t + 0.35, half_a);

                // Band 2 (z = 4.6..9.6 mm): Lower spherical petal curvature
                up(4.6)
                    linear_extrude(height = 5.0, scale = (r_arc - 2.8) / r_arc, convexity = 6)
                        vbox_door_arc_band_2d(r_arc, door_t + 0.20, half_a - 2.0);

                // Band 3 (z = 9.4..14.4 mm): Mid spherical petal dome
                up(9.4)
                    linear_extrude(height = 5.0, scale = (r_arc - 6.4) / (r_arc - 2.8), convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 2.8, door_t + 0.10, half_a - 4.5);

                // Band 4 (z = 14.2..door_h): Upper closure petal hood
                up(14.2)
                    linear_extrude(height = door_h - 14.2, scale = (r_arc - 10.4) / (r_arc - 6.4), convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 6.4, door_t, half_a - 7.5);
            }

            // Extended +X Equatorial Gimbal Arm & Coaxial Pivot Trunnion Pin (slides through neighbor's ring into Cover [B])
            hull() {
                translate([pin_x - 1.4, pin_y + 0.4, 0.0])
                    cylinder(h = 4.6, r = 2.4, $fn = 24);
                translate([pin_x + 1.8, pin_y - 0.8, 0.0])
                    cylinder(h = 4.4, r = 2.2, $fn = 24);
            }
            hull() {
                translate([pin_x + 1.4, pin_y - 0.8, 0.0])
                    cylinder(h = 4.0, r = 1.95, $fn = 24);
                translate([pin_x + 4.8, pin_y - 1.8, 0.0])
                    cylinder(h = 3.8, r = 1.80, $fn = 24);
            }

            // Extended -X Equatorial Gimbal Eye Ring / Cuff (receives adjacent door's trunnion pin on Z = 0)
            difference() {
                hull() {
                    translate([cuff_x + 1.2, cuff_y + 0.4, 0.0])
                        cylinder(h = 4.5, r = 2.4, $fn = 24);
                    translate([cuff_x - 2.2, cuff_y - 1.0, 0.0])
                        cylinder(h = 4.5, r = 4.2, $fn = 32);
                }
                translate([cuff_x - 2.4, cuff_y - 1.1, -0.2])
                    cylinder(h = 5.2, r = 2.25, $fn = 28);
            }

            // Swept Inward Helical-Cam Follower Arm & Pin Boss (engages CAM [A]'s 5.4 mm-deep helical slot!)
            translate([0.0, 1.4, 0.0])
                linear_extrude(height = 2.6, convexity = 6)
                    dom_rounded_rect_2d(8.2, 5.0, 1.6);
            // Cam follower arm & cylindrical pin projecting radially inward (-Y) to y = -3.8 mm
            hull() {
                translate([-3.2, 1.8, 0.0])
                    cylinder(h = 7.8, r = 1.95, $fn = 24);
                translate([-5.2, -3.2, 0.0])
                    cylinder(h = 5.6, r = 1.85, $fn = 24);
            }
        }

        // 2. Crimson Venus Flytrap Inner Digesting Lobe & 3 Sensory Trigger-Hair Ribs
        dom_theme_color("danger")
            translate([0.0, y_shift, 4.6]) {
                for (ta = [-18.0, 0.0, 18.0])
                    rotate([0, 0, ta])
                        translate([0.0, r_arc - door_t * 0.55, 0.0])
                            cylinder(h = 8.8, r1 = 0.78, r2 = 0.45, $fn = 16);
            }

        // 3. Warm Birch/Gold Interlocking Venus Flytrap Marginal Cilia Teeth (or Smooth Clamshell Lip) + Badge
        dom_theme_color("highlight") {
            if (door_edge_style == "venus_teeth") {
                // 6x Curved Interdigitating Venus Flytrap Marginal Cilia Teeth along the upper jaw rim
                tooth_offset = is_outer ? 2.6 : -2.6;
                translate([0.0, y_shift, door_h - 0.3])
                    for (ti = [-2.5 : 1.0 : 2.5])
                        rotate([0, 0, ti * 9.8 + tooth_offset])
                            translate([0.0, r_arc - 10.4, 0.0])
                                hull() {
                                    cylinder(h = 0.6, r = 1.35, $fn = 16);
                                    translate([0.0, -1.8, 3.2])
                                        sphere(r = 0.55, $fn = 16);
                                }
            } else {
                // Smooth Clamshell (-NT No-Teeth) Closure Rim Collar
                translate([0.0, y_shift, door_h - 0.2])
                    linear_extrude(height = 1.0, convexity = 6)
                        vbox_door_arc_band_2d(r_arc - 10.4, door_t, half_a - 8.5);
            }

            // Molded [C] or [D] Assembly Badge on the Z=0 Base Tab
            translate([0.8, 1.1, 0.0])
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

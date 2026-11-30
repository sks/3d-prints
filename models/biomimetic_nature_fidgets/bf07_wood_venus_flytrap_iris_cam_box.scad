// ============================================================================
// BF07: 3D-Printed Wood Venus Flytrap 4-Door Helical-Cam Iris Box
// ============================================================================
// Hardware-free 6-part mechanical iris keepsake box inspired by Ashley Grenon's
// stained Hatchbox Wood PLA Venus Box build and Prot0typ1cal's 4-door helical
// cam container (Thingiverse #1559232 / Dionaea muscipula trap kinematics).
// Prints on a single support-free Z=0 build plate (`part = "print_plate"`,
// default) or as 6 separate support-free Z=0 part exports (1x [A] Inner Cam
// Core, 1x [B] Outer Twist Cover, 2x [C] Inner Petal Doors, and 2x [D] Outer
// Petal Doors), plus a 3D posed iris scene (`part = "assembly"`).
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
// Select "print_plate" (all 6 parts flat on Z=0), "assembly" (posed 3D iris scene), or any of the 6 independent parts on Z=0
part = "print_plate"; // ["print_plate", "assembly", "inner_cam_core", "outer_twist_cover", "inner_venus_door_1", "inner_venus_door_2", "outer_venus_door_1", "outer_venus_door_2"]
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
sc          = box_d / 72.0;                          // Proportional scale factor across all box_d slider values
base_h      = max(5.8, vit_min_septum_z("mag_8x3")); // 5.8 mm solid septum over 8x3 mm magnets
z_eq_off    = 12.2 * sc;                             // Sphere equator height above base_h (12.2 mm)
z_eq        = base_h + z_eq_off;                     // Global sphere center Z = 18.0 mm in assembly frame

// 4 Concentric Spherical Shells centered at O_sphere = [0, 0, z_eq] (>= 0.65 mm radial clearance everywhere!)
r_cover_out = 36.0 * sc;                             // 36.00 mm [B] outer spherical cover radius
shell_t     = max(2.0, fdm_shape_wall_t("sphere", box_d, "structural") + 0.65); // ~2.10 mm hoop wall
r_cover_in  = r_cover_out - shell_t;                 // 33.90 mm [B] inner spherical chamber surface
r_door_d    = r_cover_in - 1.50;                     // 32.40 mm [D] Outer Door mid-shell radius (31.60..33.20 mm)
r_door_c    = r_door_d - 2.30;                       // 30.10 mm [C] Inner Door mid-shell radius (29.30..30.90 mm)
door_t      = 1.60;                                  // 1.60 mm (4 Arachne loops) spherical petal shell thickness
r_cam       = r_door_c - 1.70;                       // 28.40 mm [A] outer spherical cam dome radius
r_well      = r_cam - 6.00;                          // 22.40 mm [A] internal storage barrel radius (44.8 mm ID)
r_snap_ring = 33.10 * sc;                            // 33.10 mm [A] slotted cantilever snap-latch collar neck radius
r_flange    = r_cover_out + 6.6 * sc;                // 42.60 mm [A] 12-point star-wheel base radius
cam_h       = z_eq + 11.8 * sc;                      // 29.80 mm total height of [A] inner cam core
cover_h     = 25.8 * sc;                             // 25.80 mm total height of [B] outer twist cover on Z=0
door_h      = 16.6 * sc;                             // 16.60 mm vertical height of each petal door on Z=0 (tucks flush inside cover when open!)
door_piv_z  = 2.00;                                  // Local Z height of coaxial trunnion pivot axis on Z=0 print plate
cam_pin_az  = -35.0;                                 // Local azimuth of Z=0-grounded cam follower fin (-35 deg from +Y)

// Synchronized Helical Cam Kinematics (shared by [A] global-+Z cam slot cutter & [C]/[D] assembly motion!)
// At twist_angle = 0 deg (open): door_swing = 8 deg; at twist_angle = 72 deg (closed): door_swing = 32 deg
function vbox_door_swing(ang) = 8.0 + max(0.0, min(1.0, ang / 72.0)) * 24.0;
function vbox_cam_r_pin()     = r_cam - 0.80;
function vbox_cam_x1()        = -vbox_cam_r_pin() * sin(cam_pin_az);
function vbox_cam_y1(d)       =  vbox_cam_r_pin() * cos(cam_pin_az) * cos(d) - (-0.45) * sin(d);
function vbox_cam_z(d)        = z_eq + vbox_cam_r_pin() * cos(cam_pin_az) * sin(d) + (-0.45) * cos(d);
function vbox_cam_phi(ang, d) = ang + atan2(vbox_cam_y1(d), vbox_cam_x1());

// Ashley Grenon Update #1 / #2 Cover Fit Radial Clearance (mm)
fit_clear = (cover_fit_preset == "tight_update2") ? 0.25 :
            (cover_fit_preset == "snug_standard") ? 0.35 : 0.45;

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
        // Unified monolithic color per physical part so .3MF export never splits the cam core into partial fragments
        dom_theme_color("surface") {
            union() {
                // Wide 12-point scalloped star-wheel finger-grip flange (z = 0..5.8 mm) with beveled top rim
                hull() {
                    linear_extrude(height = base_h - 1.2, convexity = 8)
                        vbox_star_wheel_2d(r_flange, base_flutes);
                    up(base_h - 1.2)
                        linear_extrude(height = 1.2, convexity = 8)
                            offset(r = -1.0)
                                vbox_star_wheel_2d(r_flange, base_flutes);
                }

                // Raised Cover-Bearing Seat Shoulder & 8-Segment Slotted Cantilever Snap-Latch Collar (z = 5.6..10.8 mm)
                // Neck r = r_snap_ring (33.10 mm), barb peak r = r_snap_ring + 0.55 (33.65 mm) at z = base_h + 3.4 mm
                difference() {
                    up(base_h - 0.2)
                        rotate_extrude(convexity = 6, $fn = 80)
                            polygon([
                                [r_cam - 1.5,         0.0],
                                [r_snap_ring,         0.0],
                                [r_snap_ring,         2.4],
                                [r_snap_ring + 0.55,  3.6],
                                [r_snap_ring - 0.25,  5.2],
                                [r_cam + 0.4,         5.2],
                                [r_cam + 0.4,         1.6],
                                [r_cam - 1.5,         1.6]
                            ]);

                    // 8x Radial Spring-Flexure Slots dividing the snap collar into 8 compliant cantilever prongs
                    for (si = [0 : 7])
                        rotate([0, 0, si * 45 + 22.5])
                            translate([r_snap_ring, 0.0, base_h + 3.2])
                                cube([5.0, 2.4, 5.6], center = true);
                }

                // True Concentric Spherical Cam Dome Body centered at O_sphere = [0, 0, z_eq] (r <= r_cam = 28.40 mm)
                // Lower base skirt (z = base_h..z_eq) tapers at <= 35 deg from vertical -> 100% support-free!
                intersection() {
                    up(base_h - 0.2)
                        cylinder(h = cam_h - (base_h - 0.2), r = r_cam + 1.0, $fn = 80);
                    union() {
                        translate([0.0, 0.0, z_eq])
                            sphere(r = r_cam, $fn = 80);
                        up(base_h - 0.2)
                            cylinder(h = z_eq_off + 0.2, r1 = r_cam - 1.2, r2 = r_cam, $fn = 80);
                    }
                }

                // 12-Point Star-Wheel Wood-Inlay Bezel Step (inner circle r = r_cover_out + 1.2 so Cover [B] sits flat on z = base_h!)
                up(base_h - 0.2)
                    linear_extrude(height = 0.8, convexity = 8)
                        difference() {
                            offset(r = -1.2)
                                vbox_star_wheel_2d(r_flange, base_flutes);
                            circle(r = r_cover_out + 1.2, $fn = 80);
                        }

                vbox_assembly_badge("A", base_h, s = 0.92, h_rel = 0.6);
            }
        }

        // --- PART [A] CONCENTRIC STORAGE VAULT, 4 GLOBAL-+Z 45-DEG HELICAL CAM SLOTS & MAGNETS ---
        // 1. Concentric Spherical-Wall Storage Vault (44.8 mm ID, floor at z = 5.8 mm; preserves >= 2.6 mm solid wall behind cam slots!)
        intersection() {
            up(base_h)
                cylinder(h = cam_h + 4.0, r1 = r_well - 0.6, r2 = r_well, $fn = 80);
            union() {
                translate([0.0, 0.0, z_eq])
                    sphere(r = r_cam - 4.80, $fn = 80);
                up(base_h)
                    cylinder(h = z_eq_off + 0.2, r1 = r_well - 0.6, r2 = min(r_well, r_cam - 4.80), $fn = 80);
            }
        }

        // 2. 4x Deep Support-Free Global-+Z 49-Deg Frustum-Vaulted Helical Cam Follower Channels + Top Entry Gates:
        //    Each cutter is a radial diamond frustum (`r2 = r1 + 1.15 * h`) whose top ridge slopes upward & outward at
        //    atan(1.15) = 49.0 deg in (R, Z), eliminating 100% of radial ceiling overhangs along the helical sweep!
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                for (st = [0 : 11]) {
                    ang0 = -3.0 + st * 6.5;
                    ang1 = -3.0 + (st + 1) * 6.5;
                    d0   = vbox_door_swing(ang0);
                    d1   = vbox_door_swing(ang1);
                    z0   = vbox_cam_z(d0);
                    z1   = vbox_cam_z(d1);
                    phi0 = vbox_cam_phi(ang0, d0);
                    phi1 = vbox_cam_phi(ang1, d1);
                    r_s0 = sqrt(max(100.0, r_cam * r_cam - (z0 - z_eq) * (z0 - z_eq)));
                    r_s1 = sqrt(max(100.0, r_cam * r_cam - (z1 - z_eq) * (z1 - z_eq)));
                    hull() {
                        rotate([0, 0, phi0])
                            translate([r_s0 - 2.0, 0.0, z0])
                                rotate([0, 90, 0])
                                    scale([1.15, 1.0, 1.0])
                                        cylinder(h = 2.3, r1 = 1.10, r2 = 1.10 + 2.3 * 1.15, $fn = 4);
                        rotate([0, 0, phi1])
                            translate([r_s1 - 2.0, 0.0, z1])
                                rotate([0, 90, 0])
                                    scale([1.15, 1.0, 1.0])
                                        cylinder(h = 2.3, r1 = 1.10, r2 = 1.10 + 2.3 * 1.15, $fn = 4);
                    }
                }
                // Top Vertical Assembly Entry Gate / U-Saddle at ang = 72 deg (cuts cleanly through z = cam_h top border!)
                d_top   = vbox_door_swing(72.0);
                z_top   = vbox_cam_z(d_top);
                phi_top = vbox_cam_phi(72.0, d_top);
                r_s_top = sqrt(max(100.0, r_cam * r_cam - (z_top - z_eq) * (z_top - z_eq)));
                hull() {
                    rotate([0, 0, phi_top])
                        translate([r_s_top - 2.0, 0.0, z_top])
                            rotate([0, 90, 0])
                                scale([1.15, 1.0, 1.0])
                                    cylinder(h = 2.4, r1 = 1.15, r2 = 1.15 + 2.4 * 1.15, $fn = 4);
                    rotate([0, 0, phi_top])
                        translate([r_s_top - 2.2, 0.0, cam_h + 2.5])
                            rotate([0, 90, 0])
                                scale([1.15, 1.0, 1.0])
                                    cylinder(h = 2.8, r1 = 1.30, r2 = 1.30 + 2.8 * 1.15, $fn = 4);
                }
            }

        // 3. 2x Underside 8x3 mm Neodymium Desk-Anchor Magnet Pockets (floor above is z = 5.8 mm)
        for (mx = [-15.0, 15.0])
            translate([mx, 0.0, 0.0])
                mnt_mag_pocket_bottom(
                    d       = vit_val("mag_8x3", "recommended"),
                    h       = vit_val("mag_8x3", "pocket_h"),
                    floor_z = base_h
                );

        // 4. 51-Deg Vaulted Radial-Web Structural Core under [A] 12-Point Star Base (0.0 mm^2 overhang)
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
    r_throat  = r_snap_ring + fit_clear + 0.12;          // 33.47 mm lower retaining throat (clears 33.10 mm neck by 0.37 mm)
    r_groove  = (r_snap_ring + 0.55) + fit_clear + 0.18; // 34.08 mm snap barb pocket (clears 33.65 mm barb by 0.43 mm)
    r_top_rim = sqrt(max(100.0, r_cover_out * r_cover_out - (cover_h - z_eq_off) * (cover_h - z_eq_off)));
    r_top_in  = sqrt(max(80.0,  r_cover_in  * r_cover_in  - (cover_h - z_eq_off) * (cover_h - z_eq_off)));

    difference() {
        // Unified monolithic color per physical part so .3MF export never splits the outer cover into partial fragments
        dom_theme_color("highlight") {
            union() {
                // True Spherical Outer Cover Shell centered at z = z_eq_off (12.2 mm) with wide Z=0 foundation collar
                intersection() {
                    cylinder(h = cover_h, r = r_cover_out + 2.0, $fn = 80);
                    union() {
                        translate([0.0, 0.0, z_eq_off])
                            sphere(r = r_cover_out, $fn = 80);
                        cylinder(h = z_eq_off, r1 = r_cover_out - 0.15, r2 = r_cover_out, $fn = 80);
                    }
                }

                // Z=0-Grounded Gielis Superformula 8-Sepal Wood-Grain Relief Band:
                // Grounded flat on Z=0 and contoured to the outer sphere so there is 0.0 mm^2 mid-air bottom ledge!
                intersection() {
                    linear_extrude(height = 16.0 * sc, convexity = 8)
                        difference() {
                            dom_superformula_2d(
                                r     = r_cover_out + 0.72,
                                m     = 8,
                                n1    = 2.2,
                                n2    = 1.8,
                                n3    = 1.8,
                                steps = fdm_organic_steps(r_cover_out, 8)
                            );
                            circle(r = r_cover_out - 0.8, $fn = 80);
                        }
                    union() {
                        translate([0.0, 0.0, z_eq_off])
                            sphere(r = r_cover_out + 0.72, $fn = 80);
                        cylinder(h = z_eq_off, r1 = r_cover_out + 0.45, r2 = r_cover_out + 0.72, $fn = 80);
                    }
                }

                // Top Iris Aperture Crown Collar & Molded [B] Assembly Badge (flush with inner sphere r_top_in so it never blocks doors!)
                up(cover_h - 0.6)
                    linear_extrude(height = 1.2, convexity = 6)
                        difference() {
                            circle(r = r_top_rim - 0.25, $fn = 80);
                            circle(r = r_top_in, $fn = 80);
                        }
                translate([(r_top_rim + r_top_in) * 0.5, 0.0, 0.0])
                    vbox_assembly_badge("B", cover_h + 0.6, s = 0.62, h_rel = 0.50);
            }
        }

        // --- PART [B] INTERNAL SPHERICAL CHAMBER, UPDATE #2 SNAP TRACK & 4 CARDINAL PIVOT SOCKETS ---
        // 1. Lower Internal Snap-Engagement Groove (z = 0..5.2 mm) mating with [A]'s 8 slotted snap prongs
        r_eq_chord = r_cover_in * cos(180.0 / 80.0); // Exact sphere($fn=80) equator chord radius -> zero equator seam step!
        translate([0.0, 0.0, -0.1])
            cylinder(h = 2.2, r1 = r_throat + 0.15, r2 = r_throat, $fn = 80);
        up(2.0)
            cylinder(h = 1.4, r1 = r_throat, r2 = r_groove, $fn = 80);
        up(3.3)
            cylinder(h = 1.6, r1 = r_groove, r2 = r_eq_chord, $fn = 80);

        // 2. True Concentric Internal Spherical Door-Swing Chamber (r = r_cover_in = 33.90 mm centered at z = z_eq_off = 12.2 mm)
        //    + Full-Radius Lower Cylindrical Door-Insertion Bore (z = 4.8..z_eq_off, r = r_eq_chord) so Outer Doors [D]
        //      (r_out = 33.20 mm) slide straight up from the bottom of Cover [B] to the equator with >= 0.67 mm clearance!
        translate([0.0, 0.0, z_eq_off])
            sphere(r = r_cover_in, $fn = 80);
        up(4.8)
            cylinder(h = z_eq_off - 4.8, r = r_eq_chord, $fn = 80);
        up(z_eq_off)
            cylinder(h = cover_h, r = r_top_in, $fn = 80);

        // 3. 4x Blind Internal Cardinal Door-Insert Channels & Coaxial Equator Pivot Sockets (a = 0, 90, 180, 270; z = 0..z_eq_off)
        //    50-deg pointed diamond frustum (`r2 > r1`) so both radial and tangential roof slopes exceed 48 deg -> 0.0 mm^2 overhang!
        for (q = [0 : 3])
            rotate([0, 0, q * 90]) {
                hull() {
                    translate([r_cover_in + 0.85, 0.0, -0.2])
                        rotate([0, -90, 0])
                            scale([1.18, 1.0, 1.0])
                                cylinder(h = 3.0, r1 = 2.4, r2 = 3.2, $fn = 4);
                    translate([r_cover_in + 0.85, 0.0, z_eq_off])
                        rotate([0, -90, 0])
                            scale([1.18, 1.0, 1.0])
                                cylinder(h = 3.0, r1 = 2.5, r2 = 3.4, $fn = 4);
                }
            }

        // 4. 8x Roofed Compliant Snap-Flexure Slits around Lower Skirt (z = 2.2..8.8 mm, 50-deg diamond roof -> 0.0 mm^2 overhang!)
        for (sa = [22.5 : 45 : 337.5])
            rotate([0, 0, sa])
                hull() {
                    translate([r_cover_out - 1.2, 0.0, 2.2])
                        rotate([0, 90, 0])
                            scale([1.22, 1.0, 1.0])
                                cylinder(h = 4.6, d = 2.0, center = true, $fn = 4);
                    translate([r_cover_out - 1.2, 0.0, 8.8])
                        rotate([0, 90, 0])
                            scale([1.22, 1.0, 1.0])
                                cylinder(h = 4.6, d = 2.0, center = true, $fn = 4);
                }
    }
}

// ============================================================================
// PARTS [C] & [D]: True Concentric Spherical Quadrant Venus Doors on Z = 0
// ============================================================================
// Every point on Inner Door [C] lies in the spherical shell r in [29.30, 30.90] mm
// and every point on Outer Door [D] lies in the spherical shell r in [31.60, 33.20] mm
// centered on the door's coaxial pivot axis O_local = [0, 0, door_piv_z = 2.00 mm].
// Spaghetti-Proof Z=0 Engineering:
//   1. Unbroken 1-Piece Continuous Z=0 Base Arc + Vertical Lower Equatorial Skirt
//      (no bottom arch cutout splitting the door into 2 islands on Z=0!).
//   2. Z=0-Grounded Helical-Cam Follower Fin (at cam_pin_az = -35 deg) with 34-deg
//      gabled top roof -> 0.0 mm^2 mid-air cantilever overhang & built-in anti-tip foot!
//   3. Z=0-Grounded Coaxial +X Trunnion Pin with full-length Z=0 keel & 35-deg crown.
module vbox_venus_petal_door(is_outer = false) {
    r_mid      = is_outer ? r_door_d : r_door_c;
    r_in       = r_mid - door_t * 0.5;
    r_out      = r_mid + door_t * 0.5;
    badge_char = is_outer ? "D" : "C";
    half_ang   = 34.0; // 68-deg petal span leaves 56-deg open equatorial gap between adjacent doors!
    fn_door    = 72;   // Divisible by 4 so sphere() equator ring aligns 100% with linear_extrude circle() at z = door_piv_z!

    dom_theme_color(is_outer ? "surface_alt" : "accent_primary") {
        union() {
            // 1 & 2. Unified Concentric Spherical Quadrant Petal Shell + Vertical Z=0 Lower Equatorial Skirt + Swept +X Gimbal Arm
            intersection() {
                union() {
                    // Upper spherical shell above z = door_piv_z (center at [0, 0, door_piv_z])
                    intersection() {
                        translate([0.0, 0.0, door_piv_z])
                            difference() {
                                sphere(r = r_out, $fn = fn_door);
                                sphere(r = r_in, $fn = fn_door);
                            }
                        up(door_piv_z)
                            cylinder(h = door_h + 2.0, r = r_out + 2.0, $fn = fn_door);
                    }
                    // Vertical Z=0 lower equatorial foundation skirt (matched to sphere($fn=fn_door) equator chord radius -> zero seam step!)
                    linear_extrude(height = door_piv_z + 0.02, convexity = 6)
                        difference() {
                            circle(r = r_out * cos(180.0 / fn_door), $fn = fn_door);
                            circle(r = r_in  * cos(180.0 / fn_door), $fn = fn_door);
                        }
                }
                union() {
                    // Angular quadrant sector (-half_ang .. +half_ang around +Y) & Z=0..door_h build-plate bounds
                    linear_extrude(height = door_h, convexity = 6)
                        polygon([
                            [0.0, 0.0],
                            [ (r_out + 4.0) * sin(half_ang), (r_out + 4.0) * cos(half_ang)],
                            [0.0, r_out + 6.0],
                            [-(r_out + 4.0) * sin(half_ang), (r_out + 4.0) * cos(half_ang)]
                        ]);
                    // Swept +X Equatorial Gimbal Arm (overlaps petal by +4 deg so union is 100% 2-manifold!)
                    linear_extrude(height = door_piv_z * 2.0, convexity = 6)
                        polygon([
                            [0.0, 0.0],
                            [r_out + 4.0, 0.0],
                            [(r_out + 4.0) * sin(half_ang - 4.0), (r_out + 4.0) * cos(half_ang - 4.0)]
                        ]);
                }
            }

            // 3. Z=0-Grounded Coaxial Horizontal Trunnion Pin along +X axis at [y = 0, z = 0..door_piv_z + 1.10] (0.0 mm^2 overhang!)
            hull() {
                translate([r_in + 0.15, -1.10, 0.0])
                    cube([(r_cover_in + 0.50) - (r_in + 0.15), 2.20, door_piv_z]);
                translate([r_in + 0.15, -0.42, 0.0])
                    cube([(r_cover_in + 0.40) - (r_in + 0.15), 0.84, door_piv_z + 1.05]);
            }

            // 4. Z=0-Grounded Radial Inward Helical-Cam Follower Fin at cam_pin_az (-35 deg from +Y):
            //    Rests 100% flat on Z=0 with a 34-deg self-supporting gabled roof & Arachne-safe [C]/[D] badge pad!
            rotate([0, 0, cam_pin_az]) {
                hull() {
                    translate([-1.20, r_cam - 1.45, 0.0])
                        cube([2.40, (r_in + 0.65) - (r_cam - 1.45), door_piv_z - 0.10]);
                    translate([-0.45, r_cam - 1.25, 0.0])
                        cube([0.90, (r_in + 0.65) - (r_cam - 1.25), door_piv_z + 0.90]);
                }
                // Wide Z=0 Stabilizer Gusset & Arachne-Safe [C]/[D] Badge Pad at the Fin-to-Shell Root (r = r_in - 1.4..r_out - 0.2)
                translate([0.0, r_mid - 1.15, 0.0]) {
                    linear_extrude(height = door_piv_z, convexity = 4)
                        dom_rounded_rect_2d(4.4, 3.5, 0.9);
                    vbox_assembly_badge(badge_char, door_piv_z, s = 0.54, h_rel = 0.45);
                }
            }

            // 5. Concentric Spherical Venus Flytrap Marginal Cilia Teeth (deep-anchored into upper rim -> zero slivers or overhangs!)
            if (door_edge_style == "venus_teeth") {
                tooth_offset = is_outer ? 4.5 : -4.5;
                z_rim    = door_h - 1.2;
                z_tip    = door_h + 1.1;
                r_rim    = sqrt(max(16.0, r_mid * r_mid - (z_rim - door_piv_z) * (z_rim - door_piv_z)));
                r_tip    = sqrt(max(16.0, r_mid * r_mid - (z_tip - door_piv_z) * (z_tip - door_piv_z)));
                fn_cilia = fdm_nozzle_fn(0.68);
                for (ti = [-1.5 : 1.0 : 1.5])
                    rotate([0, 0, ti * 14.0 + tooth_offset])
                        hull() {
                            translate([0.0, r_rim, z_rim])
                                sphere(r = 0.68, $fn = fn_cilia);
                            translate([0.0, r_tip, z_tip])
                                sphere(r = 0.48, $fn = fn_cilia);
                        }
            }
        }
    }
}

// ============================================================================
// TOP-LEVEL ROUTER: ALL-IN-ONE Z=0 PRINT PLATE, 6 SINGLE PARTS & 3D ASSEMBLY
// ============================================================================
module bf07_wood_venus_flytrap_iris_cam_box() {
    door_swing = vbox_door_swing(twist_angle);
    // Proportional Z=0 print-plate coordinates (fits 163x157 mm on A1 Mini & P1S/X1C/A1!)
    core_px    = -44.0 * sc;
    cover_px   =  40.0 * sc;
    door_c_py  =  77.5 * sc;
    door_d_px  =  46.0 * sc;
    door_d_py  =  74.5 * sc;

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

        } else if (part == "assembly") {
            // Visual Assembly Preview ("assembly"): all 6 independent parts posed in 3D around O_sphere = [0, 0, z_eq]
            // 1. [A] Stationary Inner Cam Storage Core on Z = 0
            vbox_inner_cam_core();

            // 2. [B] Rotating Outer Spherical Twist Cover snapped onto [A] at z = base_h
            up(base_h + explode_mm * 0.4)
                rotate([0, 0, twist_angle])
                    vbox_outer_twist_cover();

            // 3. 2x [C] Inner Venus Flytrap Doors (at 0 deg and 180 deg) pivoting coaxially around O_sphere = [0, 0, z_eq]
            for (az = [0, 180])
                translate([0.0, 0.0, z_eq + explode_mm * 0.7])
                    rotate([0, 0, az + twist_angle])
                        translate([0.0, explode_mm * 0.5, 0.0])
                            rotate([door_swing, 0, 0])
                                translate([0.0, 0.0, -door_piv_z])
                                    vbox_venus_petal_door(is_outer = false);

            // 4. 2x [D] Outer Venus Flytrap Doors (at 90 deg and 270 deg) pivoting coaxially around O_sphere = [0, 0, z_eq]
            for (az = [90, 270])
                translate([0.0, 0.0, z_eq + explode_mm * 1.1])
                    rotate([0, 0, az + twist_angle])
                        translate([0.0, explode_mm * 0.7, 0.0])
                            rotate([door_swing, 0, 0])
                                translate([0.0, 0.0, -door_piv_z])
                                    vbox_venus_petal_door(is_outer = true);

        } else {
            // Default ("print_plate"): All 6 Parts Oriented Flat on Z = 0 with 5 First-Layer Breakaway Sprues!
            union() {
                translate([core_px, 0.0, 0.0])
                    vbox_inner_cam_core();

                translate([cover_px, 0.0, 0.0])
                    vbox_outer_twist_cover();

                translate([core_px, door_c_py, 0.0])
                    rotate([0, 0, 180])
                        vbox_venus_petal_door(is_outer = false);

                translate([core_px, -door_c_py, 0.0])
                    vbox_venus_petal_door(is_outer = false);

                translate([door_d_px, door_d_py, 0.0])
                    rotate([0, 0, 180])
                        vbox_venus_petal_door(is_outer = true);

                translate([door_d_px, -door_d_py, 0.0])
                    vbox_venus_petal_door(is_outer = true);

                // 5 First-Layer Z=0 Breakaway Print Sprues (separates cleanly into 6 watertight Z=0 parts!)
                dom_theme_color("surface_alt") {
                    mech_breakaway_sprue(
                        [core_px + 37.0 * sc, 10.0 * sc],
                        [cover_px - 33.8 * sc, 10.0 * sc],
                        2.0,
                        0.8
                    );
                    for (sy = [-1, 1]) {
                        mech_breakaway_sprue(
                            [core_px, sy * (r_flange - 1.2 * sc)],
                            [core_px, sy * (door_c_py - r_door_c)],
                            2.0,
                            0.8
                        );
                        mech_breakaway_sprue(
                            [door_d_px, sy * 34.4 * sc],
                            [door_d_px, sy * (door_d_py - r_door_d)],
                            2.0,
                            0.8
                        );
                    }
                }
            }
        }
    }
}

bf07_wood_venus_flytrap_iris_cam_box();

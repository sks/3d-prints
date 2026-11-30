// ============================================================================
// GOLDEN SNITCH KEEPSAKE BOX WITH SECRET CHAMBER, RING ALCOVE & HINGED DOOR
// Standalone Wizarding Orb on Ornate Pedestal — Bambu Lab Print-Ready Edition
// Real-Life Hook: A metallic Silk-Gold keepsake orb with a secret filament-hinged chamber and ring alcove—printed with zero exterior support scars.
// Problem Solved: Engagement rings, spare keys, and tiny keepsakes get lost in cluttered dresser drawers, and spherical 3D prints usually suffer from ugly support marks on the bottom.
// How to Use at Home: Print the ornate orb and filigree wings in Silk Gold and Silver PLA, thread a short piece of raw 1.75 mm filament through the hinge knuckles to lock the secret door, and snap the wings into the equatorial sockets. Keep it on your nightstand or bookshelf as a display piece that secretly guards a ring, USB drive, or spare key.
// What Fits: Wedding/engagement ring, SD cards, spare house key, or folded secret note.
// Best Spot at Home: Nightstand, Bookshelf & Proposal Gift Box
// ============================================================================

include <../../lib/fdm_std.scad>

/* [Export Settings] */
// Select "assembly" for visual preview, or individual parts oriented flat on Z=0 for STL/3MF export
part = "assembly"; // ["assembly", "body", "door", "wing_left", "wing_right"]

/* [Main Proportions (mm)] */
// Golden Snitch outer sphere radius (mm)
r_outer = 58.0;            // [45.0:1.0:75.0]
// Curvature-adaptive structural shell thickness (mm; doubly-curved sphere membrane hoop)
wall_t = 2.4;              // [1.8:0.2:5.0]
// Pedestal collar height meeting sphere tangentially at 45 deg (mm)
pedestal_h = 29.5;         // [22.0:0.5:40.0]
// Sphere center Z above build plate (mm)
sphere_z = 70.0;           // [55.0:1.0:90.0]

/* [Bambu Lab Calibrated Clearances (0.4mm Nozzle)] */
// Snug slip/press tenon fit per side (mm)
wing_peg_clearance = 0.20; // [0.10:0.02:0.35]
// Radial & axial clearance around circular door (mm)
door_gap = 0.38;           // [0.25:0.02:0.55]
// Clearance between door knuckle and body hinge lugs (mm)
hinge_axial_gap = 0.32;    // [0.20:0.02:0.50]
// Standard 1.75mm filament piece used as hinge pin (mm)
filament_pin_d = 1.75;     // [1.70:0.05:2.00]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
sphere_fn = $preview ? 56 : 112;

// Door & Hinge internal datum parameters (scaled with r_outer / 58.0)
r_sc = r_outer / 58.0;
door_az = 16;              // Right-side doorway azimuth (deg)
r_door_cap = 21.5 * r_sc;  // Outer circular door radius
r_door_bore = 19.0 * r_sc; // Inner doorway opening radius
door_x_back = 50.5 * r_sc; // Flat inner face X in door-local frame
door_x_step = 52.1 * r_sc; // Rebate stop plane X in door-local frame
hinge_x = 53.6 * r_sc;     // Hinge axis X (hinge_x - r_knuckle == door_x_back -> flat on Z=0!)
hinge_y = 23.8 * r_sc;     // Hinge axis Y on rear edge of circular door
r_knuckle = 3.1 * r_sc;    // Hinge barrel outer radius (3.1mm -> 53.6 - 3.1 = 50.5)
knuckle_h = 10.4;          // Center door knuckle height

// Wing Joint internal datum parameters
socket_w = 10.6;
socket_h = 3.6;
socket_depth = 8.2;

// ============================================================================
// RENDER ROUTER (All printable parts sit flat on Z = 0)
// ============================================================================
if (part == "body") {
    snitch_body_and_pedestal();
} else if (part == "door") {
    // Rotate door so its flat inner face (x = door_x_back), hinge arm, and pull ring rest on Z = 0
    st_color("#DAA520")
        translate([0, 0, -door_x_back])
            rotate([0, -90, 0])
                snitch_door_local();
} else if (part == "wing_left") {
    st_color("#E3E6EA")
        snitch_wing(mirror_wing = true);
} else if (part == "wing_right") {
    st_color("#E3E6EA")
        snitch_wing(mirror_wing = false);
} else {
    // Visual Assembly Preview (with door swung open 108 deg like reference photo)
    snitch_body_and_pedestal();

    st_color("#DAA520")
        up(sphere_z)
            rotate([0, 0, door_az])
                translate([hinge_x, hinge_y, 0])
                    rotate([0, 0, -108])
                        translate([-hinge_x, -hinge_y, 0])
                            snitch_door_local();

    // Right Silver Filigree Wing (sweeping outward +X and upward like reference photo)
    st_color("#E3E6EA")
        wing_world_transform(side = 1)
            translate([6.2, socket_h / 2, 0])
                rotate([90, 0, 0])
                    snitch_wing(mirror_wing = false);

    // Left Silver Filigree Wing (sweeping outward -X and upward like reference photo)
    st_color("#E3E6EA")
        wing_world_transform(side = -1)
            translate([-6.2, socket_h / 2, 0])
                rotate([90, 0, 0])
                    snitch_wing(mirror_wing = true);
}

// ============================================================================
// 1. SNITCH BODY, ORNATE PEDESTAL & DUAL COMPARTMENTS
// ============================================================================
module snitch_body_and_pedestal() {
    difference() {
        union() {
            st_color("#D4AF37") {
                // A. Main Golden Snitch Sphere
                up(sphere_z)
                    sphere(r = r_outer, $fn = sphere_fn);

                // C. North-Pole Wizarding Crown Medallion
                crown_medallion();

                // D. Raised Spiral Scrollwork & Alcove Rim Trim
                up(sphere_z)
                    snitch_raised_scrollwork();

                // E. Sculpted 45-deg Self-Supporting Wing Shoulder Bosses
                wing_boss(side = 1);
                wing_boss(side = -1);

                // F. Coaxial Body Hinge Lugs (upper & lower)
                up(sphere_z)
                    rotate([0, 0, door_az])
                        body_hinge_lugs();
            }

            // B. Ornate Flared Pedestal (meets sphere tangentially at 45 deg -> no lower supports)
            st_color("#DAA520")
                ornate_pedestal();
        }

        // --- CUTOUTS ---
        // 1. Upper Front-Right Open Ring & Note Alcove (flat tray + arched vault)
        upper_ring_alcove_cutout();

        // 2. Main Lower/Central Secret Chamber (45-deg vaulted roof + protective wall around alcove)
        secret_chamber_cutout();

        // 3. Circular Rebated Side Doorway + Hinge Arm Swing Notch + Coaxial Pin Bore
        up(sphere_z)
            rotate([0, 0, door_az])
                doorway_and_hinge_cutouts();

        // 4. Classic Engraved Snitch Equatorial & Meridian Seams (fast rotate_extrude rings)
        up(sphere_z)
            snitch_seam_grooves();

        // 5. Blind Angled Wing Mounting Sockets
        wing_socket_cutout(side = 1);
        wing_socket_cutout(side = -1);

        // 6. Self-Supporting 51.3-Deg Bottom-Open Conical Pedestal Vault + Outer Radial Web Core
        //    Eliminates solid pedestal brick (Z = 0..27 mm) with 0.0 mm^2 overhang & shells == 1!
        color("#DAA520") {
            down(eps)
                cylinder(h = 5.5 + eps, r = 21.5, $fn = 48);
            up(5.5 - eps)
                cylinder(h = 27.0 + eps, r1 = 21.5, r2 = 0.0, $fn = 48);
        }
        fdm_structural_core_cutter(
            scale_xy = [min([r_outer / 58.0, wall_t / 2.4, pedestal_h / 29.5, sphere_z / 70.0, wing_peg_clearance / 0.20, door_gap / 0.38, hinge_axial_gap / 0.32, filament_pin_d / 1.75]), max([r_outer / 58.0, wall_t / 2.4, pedestal_h / 29.5, sphere_z / 70.0, wing_peg_clearance / 0.20, door_gap / 0.38, hinge_axial_gap / 0.32, filament_pin_d / 1.75])], w = 74.0,
            d = 74.0,
            h = 4.8,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.35,
            rim_w = 2.6,
            keepout_r = 22.8,
            shape = "circle",
            target_color = "#DAA520"
        );
    }
}

module ornate_pedestal() {
    // Turned chalice base profile — every upward overhang <= 45 deg, flat Z = 0 bottom
    rotate_extrude(convexity = 6, $fn = sphere_fn)
        polygon(points = [
            [0,    0],
            [38.5, 0],
            [38.5, 2.8],
            [35.8, 5.5],
            [35.8, 7.2],
            [29.2, 13.8],
            [28.5, 16.5],
            [41.5, pedestal_h],
            [32.0, pedestal_h + 4.5],
            [0,    pedestal_h + 4.5]
        ]);

    // 12 Wizarding Relief Scroll Ribs around pedestal waist (seated on Z=2.8 step -> self-supporting)
    for (a = [0 : 30 : 330]) {
        rotate([0, 0, a])
            hull() {
                translate([34.5, 0, 4.2])
                    scale([0.7, 1.15, 1.0])
                        sphere(r = 2.6, $fn = 20);
                translate([28.8, 0, 14.5])
                    scale([0.8, 0.9, 1.2])
                        sphere(r = 2.2, $fn = 20);
            }
        // Subtle twin scroll curls at base of each rib
        for (s = [-1, 1])
            rotate([0, 0, a + s * 7.5])
                translate([35.2, 0, 5.4])
                    scale([0.65, 1.0, 1.1])
                        sphere(r = 2.1, $fn = 18);
    }
}

module crown_medallion() {
    // Subtle flat-topped seal boss at top pole (matching reference photo, 1 solid shell)
    intersection() {
        up(sphere_z)
            sphere(r = r_outer + 1.3, $fn = sphere_fn);
        up(sphere_z + r_outer - 3.0)
            difference() {
                cylinder(h = 5.0, r1 = 15.5, r2 = 12.5, $fn = 64);
                up(4.1)
                    rotate_extrude(convexity = 4, $fn = 64)
                        translate([8.8, 0])
                            circle(r = 0.65, $fn = 16);
            }
    }
}

// ============================================================================
// 2. DUAL COMPARTMENTS (Support-Minimized 45-Deg Vaulted Geometry)
// ============================================================================
module upper_ring_alcove_shape(expand = 0) {
    // Open upper front-right trinket/ring alcove (inspired by reference photo)
    // Flat horizontal ring shelf at Z = sphere_z + 11 (81 mm), vaulted 45-deg arched ceiling
    alcove_az = -48; // Front-right (facing viewer)
    floor_z = sphere_z + 11.0 - expand;
    w_half = 16.5 + expand;

    intersection() {
        // Bound outer opening cleanly when expand == 0; allow outward punch when cutting
        up(sphere_z)
            sphere(r = (expand == 0) ? (r_outer + 8) : (r_outer - wall_t + expand), $fn = 64);

        rotate([0, 0, alcove_az])
            hull() {
                // Flat shelf base from x = 15 out past shell
                translate([15 - expand, -w_half, floor_z])
                    cube([52 + expand, 2 * w_half, 14.0 + expand]);
                // 45-deg arched vault ridge so alcove roof prints cleanly without supports
                translate([17 - expand, 0, floor_z + 14.0 + w_half * 0.92])
                    rotate([0, 90, 0])
                        cylinder(h = 50 + expand, r = 3.5 + expand, $fn = 28);
            }
    }
}

module upper_ring_alcove_cutout() {
    difference() {
        // Carve alcove out through the outer sphere surface, keeping inner core intact
        intersection() {
            rotate([0, 0, -48])
                hull() {
                    translate([16.5, -16.2, sphere_z + 11.5])
                        cube([55, 32.4, 13.5]);
                    translate([18.5, 0, sphere_z + 39.5])
                        rotate([0, 90, 0])
                            cylinder(h = 55, r = 4.2, $fn = 32);
                }
            // Round the back wall concentrically inside the sphere
            up(sphere_z)
                cylinder(h = 140, r = r_outer + 5, center = true, $fn = 64);
        }

        // Subtle 2.2mm curved front retaining lip on the shelf so rings/coins stay put
        difference() {
            up(sphere_z)
                sphere(r = r_outer + 1.0, $fn = sphere_fn);
            up(sphere_z)
                sphere(r = r_outer - 3.6, $fn = sphere_fn);
            up(sphere_z + 13.8)
                cylinder(h = 60, r = r_outer + 5, $fn = 64);
        }
    }
}

module secret_chamber_cutout() {
    // Thin-shelled lower/central secret chamber accessed through the right-side hinged round door.
    // Follows the doubly-curved sphere membrane wall concentrically (r_in = r_outer - wall_t - 1.2)
    // capped by a self-supporting 46-deg conical ceiling vault -> ZERO internal supports & >50% less filament!
    shell_eff = max(fdm_shape_wall_t("sphere", r_outer * 2.0, "structural"), wall_t);
    r_in = r_outer - shell_eff - 1.2; // 54.4 mm at default wall_t=2.4 -> >= 2.7 mm even under 0.9 mm seam grooves
    z_floor = 33.5;
    z_cone = sphere_z - 1.0;          // 69.0 mm
    h_vault = (sphere_z + r_outer - shell_eff - 0.8) - z_cone; // ~55.8 mm -> atan(55.8/54.4) = 45.7 deg!

    difference() {
        // Concentric thin-shell lower sphere + self-supporting 45.7-deg upper conical vault above flat floor
        intersection() {
            up(sphere_z)
                sphere(r = r_in, $fn = 72);
            union() {
                up(z_floor)
                    cylinder(h = z_cone - z_floor + eps, r = r_in + 2.0, $fn = 72);
                up(z_cone)
                    cylinder(h = h_vault, r1 = r_in, r2 = 0.0, $fn = 72);
            }
        }

        // Preserve annular doorway seating collar around the circular rebated door (x >= 47.2 * r_sc)
        up(sphere_z)
            rotate([0, 0, door_az])
                rotate([0, 90, 0])
                    up(47.2 * r_sc)
                        cylinder(h = 14.0 * r_sc, r = r_door_cap + 3.5, $fn = 48);

        // Preserve solid backing pads behind left & right angled wing sockets so sockets remain blind
        for (side = [-1, 1])
            wing_world_transform(side = side)
                translate([side * (6.2 - socket_depth * 0.5 - 1.0), 0, 0])
                    cube([socket_depth + 4.4, socket_h + 4.8, socket_w + 4.8], center = true);

        // Slim 2.6 mm solid partition wall beneath & behind the upper ring alcove
        // anchored at a 45-deg self-supporting taper (zero overhang, zero solid brick!)
        rotate([0, 0, -48])
            hull() {
                translate([13.8, -19.2, sphere_z + 8.6])
                    cube([52, 38.4, 42.0]);
                translate([34.0, -13.0, z_floor - 1.0])
                    cube([32, 26.0, sphere_z - 12.0 - (z_floor - 1.0) + 18.0]);
            }
    }
}

// ============================================================================
// 3. CIRCULAR HINGED SIDE DOOR, COAXIAL HINGE & PULL RING
// ============================================================================
module doorway_and_hinge_cutouts() {
    // 1. Through-bore into secret chamber with subtle 45-deg teardrop peak at top for clean bridging
    rotate([0, 90, 0])
        up(28.0 * r_sc)
            linear_extrude(height = door_x_step - 28.0 * r_sc + eps, convexity = 4)
                union() {
                    circle(r = r_door_bore, $fn = 64);
                    // Gentle pointed arch crest (-X in rotated 2D = +Z in body frame)
                    polygon(points = [
                        [-r_door_bore * 0.70,  r_door_bore * 0.71],
                        [-r_door_bore * 0.70, -r_door_bore * 0.71],
                        [-r_door_bore * 1.10,  0]
                    ]);
                }

    // 2. Outer circular 45-deg beveled rebate counterbore where spherical door cap seats flush
    bevel_h = r_door_cap - r_door_bore;
    rotate([0, 90, 0]) {
        up(door_x_step - door_gap)
            cylinder(h = bevel_h + eps, r1 = r_door_bore, r2 = r_door_cap, $fn = 72);
        up(door_x_step - door_gap + bevel_h)
            cylinder(h = 15.0 * r_sc, r = r_door_cap, $fn = 72);
    }

    // 3. Clearance slot on rear rim for the door's center hinge knuckle & bridge arm
    translate([door_x_back - door_gap, hinge_y - 6.0 * r_sc, -(knuckle_h / 2 + hinge_axial_gap)])
        cube([12.0 * r_sc, 10.5 * r_sc, knuckle_h + 2 * hinge_axial_gap]);

    // 4. Coaxial vertical 1.75mm filament pin hole through both upper & lower body hinge lugs
    translate([hinge_x, hinge_y, 0])
        cylinder(h = 34.0, r = r_poly(filament_pin_d + 0.12, 24), center = true, $fn = 24);
}

module body_hinge_lugs() {
    // Upper and lower hinge barrels anchored into the sphere with 45-deg self-supporting undersides
    lug_z_inner = knuckle_h / 2 + hinge_axial_gap;
    lug_h = 6.6;

    // Upper lug (bottom face sits above center knuckle slot; supported by door bridge or tiny tree tip,
    // plus angled gusset into sphere body)
    hull() {
        translate([hinge_x, hinge_y, lug_z_inner])
            cylinder(h = lug_h, r = r_knuckle, $fn = 28);
        translate([hinge_x - 8.5 * r_sc, hinge_y - 2.2, lug_z_inner])
            cube([3.0, 4.4, lug_h]);
    }

    // Lower lug with 45-deg tapered bottom gusset into sphere (zero overhang!)
    hull() {
        translate([hinge_x, hinge_y, -lug_z_inner - lug_h])
            cylinder(h = lug_h, r = r_knuckle, $fn = 28);
        translate([hinge_x - 8.5 * r_sc, hinge_y - 2.2, -lug_z_inner - lug_h])
            cube([3.0, 4.4, lug_h]);
        translate([hinge_x - 8.0 * r_sc, hinge_y - 1.5, -lug_z_inner - lug_h - 4.8])
            cube([2.0, 3.0, 0.8]);
    }
}

module snitch_door_local() {
    // Designed in door-local frame (+X = outward normal).
    // Every back surface lies strictly at x >= door_x_back (50.5 mm) so rotating [0,-90,0]
    // places the door, hinge arm, and pull ring completely flat on Z = 0!
    r_cap_solid = r_door_cap - door_gap;
    r_plug_solid = r_door_bore - door_gap;
    bevel_h = r_cap_solid - r_plug_solid;

    difference() {
        union() {
            // A. Outer spherical cap + 45-deg beveled rebate cone (zero overhang when printed flat on Z=0!)
            intersection() {
                sphere(r = r_outer, $fn = sphere_fn);
                rotate([0, 90, 0]) {
                    up(door_x_step)
                        cylinder(h = bevel_h + eps, r1 = r_plug_solid, r2 = r_cap_solid, $fn = 72);
                    up(door_x_step + bevel_h)
                        cylinder(h = 10.0, r = r_cap_solid, $fn = 72);
                }
            }

            // B. Stepped inner circular rebate plug (flat back at x = door_x_back)
            rotate([0, 90, 0])
                up(door_x_back)
                    cylinder(
                        h = door_x_step - door_x_back + eps,
                        r1 = r_plug_solid - 0.4,
                        r2 = r_plug_solid,
                        $fn = 72
                    );

            // C. Center Hinge Knuckle + Solid Bridge Arm (flush with x = door_x_back!)
            hull() {
                translate([hinge_x, hinge_y, -knuckle_h / 2])
                    cylinder(h = knuckle_h, r = r_knuckle, $fn = 32);
                translate([door_x_back, 14.5, -knuckle_h / 2])
                    cube([3.2, 5.5, knuckle_h]);
            }

            // D. Connected Front Pull-Ring Eyelet Tab (overlaps 4.5mm into door body -> 1 shell!)
            hull() {
                translate([door_x_back, -r_plug_solid + 3.5, -2.6])
                    cube([3.0, 4.0, 5.2]);
                translate([door_x_back, -r_cap_solid - 3.2, 0])
                    rotate([0, 90, 0])
                        cylinder(h = 3.0, r = 4.2, $fn = 28);
            }
            translate([door_x_back, -r_cap_solid - 3.2, 0])
                rotate([0, 90, 0])
                    cylinder(h = 3.2, r = 4.6, $fn = 32);
        }

        // Pull-ring through-hole (vertical when door prints flat on Z = 0!)
        translate([door_x_back - 1.0, -r_cap_solid - 3.2, 0])
            rotate([0, 90, 0])
                cylinder(h = 6.0, r = 2.2, $fn = 24);

        // Coaxial hinge pin bore with subtle +X teardrop point for horizontal print roundness
        translate([hinge_x, hinge_y, 0])
            linear_extrude(height = knuckle_h + 2.0, center = true, convexity = 4)
                union() {
                    rp = r_poly(filament_pin_d + 0.30, 24);
                    circle(r = rp, $fn = 24);
                    polygon(points = [
                        [0,  rp],
                        [0, -rp],
                        [rp * 1.28, 0]
                    ]);
                }

        // Continuation of Snitch equatorial seam grooves across the outer door face
        rotate([0, 0, -door_az])
            snitch_seam_grooves();
    }
}

// ============================================================================
// 4. FAST AXISYMMETRIC SEAMS & RAISED WIZARDING SCROLLWORK
// ============================================================================
module snitch_seam_grooves() {
    // Replaces expensive 3D sphere-shell intersections with instant rotate_extrude rings!
    groove_d = 0.9;
    groove_w = 1.3;

    // Twin equatorial bands
    rotate([0, 4, 0])
        for (z_off = [-4.2, 4.2]) {
            r_at_z = sqrt(r_outer * r_outer - z_off * z_off);
            up(z_off)
                rotate_extrude(convexity = 4, $fn = sphere_fn)
                    translate([r_at_z - groove_d, -groove_w / 2])
                        square([groove_d + 2.5, groove_w]);
        }

    // Front & rear circular meridian medallions
    r_med = 31.0;
    y_med = sqrt(r_outer * r_outer - r_med * r_med);
    for (s = [-1, 1])
        rotate([90, 0, 8])
            up(s * y_med - 1.5)
                rotate_extrude(convexity = 4, $fn = 80)
                    translate([r_med - groove_w / 2, 0])
                        square([groove_w, 3.0]);
}

module scroll_spiral_2d(turns = 1.65, r_start = 3.5, r_end = 15.5, w = 1.5, dir = 1) {
    steps = 26;
    for (i = [0 : steps - 1]) {
        t1 = i / steps;
        t2 = (i + 1) / steps;
        a1 = dir * t1 * turns * 360;
        a2 = dir * t2 * turns * 360;
        rad1 = r_start + (r_end - r_start) * t1;
        rad2 = r_start + (r_end - r_start) * t2;
        hull() {
            translate([rad1 * cos(a1), rad1 * sin(a1)]) circle(d = w, $fn = 12);
            translate([rad2 * cos(a2), rad2 * sin(a2)]) circle(d = w, $fn = 12);
        }
    }
}

module snitch_raised_scrollwork() {
    // Projects crisp 0.75mm proud golden spiral filigree swirls onto the front-left & lower cheeks
    intersection() {
        difference() {
            sphere(r = r_outer + 0.75, $fn = sphere_fn);
            sphere(r = r_outer - 0.8, $fn = sphere_fn);
        }
        union() {
            // Upper front-left spiral medallion (balances the upper front-right ring alcove, like photo)
            rotate([0, 0, -132])
                rotate([0, 62, 0])
                    linear_extrude(height = r_outer + 3, convexity = 6)
                        scroll_spiral_2d(turns = 1.75, r_start = 3.0, r_end = 15.0, w = 1.6, dir = 1);

            // Lower front-right cheek curl (beside doorway, visible in reference photo)
            rotate([0, 0, -24])
                rotate([0, 108, 0])
                    linear_extrude(height = r_outer + 3, convexity = 6)
                        scroll_spiral_2d(turns = 1.45, r_start = 2.5, r_end = 9.5, w = 1.5, dir = -1);

            // Lower front-left cheek curl
            rotate([0, 0, -156])
                rotate([0, 108, 0])
                    linear_extrude(height = r_outer + 3, convexity = 6)
                        scroll_spiral_2d(turns = 1.45, r_start = 2.5, r_end = 9.5, w = 1.5, dir = 1);
        }
    }
}

// ============================================================================
// 5. SCULPTED WING SOCKETS & FAST 2D-GROUPED FILIGREE FEATHER WINGS
// ============================================================================
module wing_world_transform(side = 1) {
    // Upper-back-side shoulder mount angled upward 46 deg so boss & socket print cleanly!
    translate([side * (r_outer - 6.5), 6.0, sphere_z + 22.0])
        rotate([0, 0, side * 12])
            rotate([0, -side * 38, 0])
                children();
}

module wing_boss(side = 1) {
    intersection() {
        up(sphere_z)
            sphere(r = r_outer + 9.0, $fn = 64);
        wing_world_transform(side = side)
            hull() {
                translate([-side * 8.0, 0, -3.0])
                    scale([1.0, 1.25, 0.9])
                        sphere(r = 8.2, $fn = 28);
                translate([side * 5.2, 0, 0])
                    rotate([0, side * 90, 0])
                        cylinder(h = 2.0, r = 6.8, center = true, $fn = 28);
            }
    }
}

module wing_socket_cutout(side = 1) {
    // Blind mortise (8.2mm deep) that stays inside shoulder boss + shell without piercing chamber
    wing_world_transform(side = side)
        translate([side * (6.2 - socket_depth / 2), 0, 0])
            cube([socket_depth + 2.2, socket_h, socket_w], center = true);
}

module snitch_wing(mirror_wing = false) {
    // Flat-printable on Z = 0 (zero supports).
    // All shapes of equal thickness are unioned in 2D BEFORE extrusion -> renders in ~0.08s!
    peg_w = socket_w - 2 * wing_peg_clearance;
    peg_h = socket_h - 2 * wing_peg_clearance;
    peg_l = socket_depth - 0.5;
    num_feathers = 12;

    mirror([mirror_wing ? 1 : 0, 0, 0])
    union() {
        // Layer 1 (h = peg_h ~ 3.2 mm): Chamfered mounting tenon + swept leading-edge main spar
        linear_extrude(height = peg_h, convexity = 6) {
            // Chamfered mounting tenon
            hull() {
                translate([-peg_l + 1.2, 0])
                    square([1.0, peg_w - 1.4], center = true);
                translate([-peg_l + 2.6, 0])
                    square([1.0, peg_w], center = true);
                translate([3.5, 0])
                    square([1.0, peg_w * 0.85], center = true);
            }
            // Swept leading-edge spar
            for (i = [0 : 21]) {
                t1 = i / 22;
                t2 = (i + 1) / 22;
                hull() {
                    translate(spar_pt(t1)) circle(r = 3.3 * (1 - 0.68 * t1), $fn = 20);
                    translate(spar_pt(t2)) circle(r = 3.3 * (1 - 0.68 * t2), $fn = 20);
                }
            }
        }

        // Layer 2 (h = 2.4 mm): Inner lacy filigree arch & spiral scrollwork (like reference wings)
        linear_extrude(height = 2.4, convexity = 6) {
            for (i = [0 : 13]) {
                t1 = i / 14;
                t2 = (i + 1) / 14;
                hull() {
                    translate(inner_arch_pt(t1)) circle(r = 1.55 * (1 - 0.30 * t1), $fn = 16);
                    translate(inner_arch_pt(t2)) circle(r = 1.55 * (1 - 0.30 * t2), $fn = 16);
                }
            }
            // Filigree struts & spiral curls bridging spar to inner arch
            for (v = [0.18, 0.38, 0.58, 0.78, 0.94]) {
                p_top = spar_pt(v * 0.52);
                p_bot = inner_arch_pt(v);
                p_mid = [(p_top[0] + p_bot[0]) / 2 + 2.2, (p_top[1] + p_bot[1]) / 2];
                hull() {
                    translate(p_top) circle(r = 0.95, $fn = 14);
                    translate(p_mid) circle(r = 0.85, $fn = 14);
                }
                hull() {
                    translate(p_mid) circle(r = 0.85, $fn = 14);
                    translate(p_bot) circle(r = 0.95, $fn = 14);
                }
                // Delicate filigree curl ring inside lattice
                translate([p_mid[0] - 1.6, p_mid[1] + 0.6])
                    difference() {
                        circle(r = 2.6 * (1 - 0.25 * v), $fn = 20);
                        circle(r = 1.2 * (1 - 0.25 * v), $fn = 18);
                    }
            }
        }

        // Layer 3 (h = 2.1 mm): Primary overlapping feather blades (even indices — 1 extruded 2D union!)
        linear_extrude(height = 2.1, convexity = 6)
            for (f = [0 : 2 : num_feathers - 1])
                feather_blade_2d(f, num_feathers);

        // Layer 4 (h = 1.5 mm): Secondary overlapping feather blades (odd indices — 1 extruded 2D union!)
        linear_extrude(height = 1.5, convexity = 6)
            for (f = [1 : 2 : num_feathers - 1])
                feather_blade_2d(f, num_feathers);
    }
}

module feather_blade_2d(f, total) {
    u = f / (total - 1);
    root_pos = (u < 0.35) ? inner_arch_pt(0.30 + u * 1.8) : spar_pt(0.28 + 0.68 * u);
    feather_len = 34 * sin(24 + u * 128) + 13;
    feather_angle = -36 + u * 20;

    translate(root_pos)
        rotate([0, 0, feather_angle])
            hull() {
                circle(r = 2.3, $fn = 16);
                translate([feather_len * 0.48, -1.4])
                    circle(r = 2.9 * (1 - 0.32 * u), $fn = 16);
                translate([feather_len, -3.2])
                    circle(r = 0.75, $fn = 14);
            }
}

function spar_pt(t) = [t * 112, 24 * sin(t * 112) + 8 * t * t];
function inner_arch_pt(t) = [4 + t * 48, -9 * sin(t * 150) + 4 * t];

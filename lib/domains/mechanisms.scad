// ============================================================================
// Domain Mechanisms & Compliant Sub-Aggregates (lib/domains/mechanisms.scad)
// ============================================================================
// Reusable FDM-calibrated compliant mechanisms and drop-in multi-part widgets:
//   - Breakaway Z=0 print sprues with necked-down score joints
//   - Split-fork snap-fit rotary axles (+0.34 mm barb, 45-deg V-root)
//   - Flush underside rotary ratchet sockets & non-erased detent nubs
//   - Tangential J-loop click pawls & S-curve compliant return springs
//   - Captive 45-deg dovetail guide rails & flexure-relieved shutters
//   - Composite one-call rotary click-dial & captive slider sub-aggregates
// ============================================================================

include <shapes_2d.scad>

// ============================================================================
// 1. 2D RATCHET GEARS, TANGENTIAL PAWLS & COMPLIANT SPRINGS
// ============================================================================

module _mech_capsule_2d(p1, r1, p2, r2, fn = 16) {
    dx   = p2[0] - p1[0];
    dy   = p2[1] - p1[1];
    dist = norm([dx, dy]);
    if (dist <= abs(r1 - r2) + 1e-4) {
        if (r1 >= r2)
            translate(p1) circle(r = r1, $fn = fn);
        else
            translate(p2) circle(r = r2, $fn = fn);
    } else {
        ang = atan2(dy, dx);
        ca  = max(-0.999, min(0.999, (r1 - r2) / dist));
        alp = acos(ca);
        n_h = max(4, round(fn * 0.5));
        pts = concat(
            [for (i = [0 : n_h]) let(a = ang + alp + i * (360.0 - 2.0 * alp) / n_h) [p1[0] + r1 * cos(a), p1[1] + r1 * sin(a)]],
            [for (i = [0 : n_h]) let(a = ang - alp + i * (2.0 * alp) / n_h) [p2[0] + r2 * cos(a), p2[1] + r2 * sin(a)]]
        );
        _polygon(pts);
    }
}

//! @component mech_ratchet_wheel_2d
//! @domain Mechanisms
//! @summary External rounded-tooth 2D ratchet click gear profile for smooth bidirectional tactile detents.
//! @snippet_z0 linear_extrude(height = 2.8) mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
//! @snippet_bosl2 linear_extrude(height = 2.8) mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
module mech_ratchet_wheel_2d(r_pitch = 16, teeth = 12, tooth_h = 1.6) {
    union() {
        circle(r = r_pitch - tooth_h * 0.45, $fn = max(36, teeth * 4));
        zrot_copies(n = teeth)
            _mech_capsule_2d(
                [r_pitch - tooth_h * 0.5, 0], tooth_h * 0.75,
                [r_pitch + tooth_h * 0.45, 0], tooth_h * 0.38,
                16
            );
    }
}

module mech_internal_ratchet_2d(r_outer = 26, r_inner = 20, teeth = 12, tooth_h = 1.3) {
    union() {
        difference() {
            circle(r = r_outer, $fn = 64);
            circle(r = r_inner + tooth_h * 0.35, $fn = 64);
        }
        zrot_copies(n = teeth)
            _mech_capsule_2d(
                [r_inner + tooth_h * 0.4, 0], tooth_h * 0.65,
                [r_inner - tooth_h * 0.45, 0], tooth_h * 0.38,
                16
            );
    }
}

//! @component mech_click_pawl_2d
//! @domain Mechanisms
//! @summary Tangential J-loop compliant clicker pawl with open radial relief air gap so the beam bends transversely without jamming.
//! @snippet_z0 zrot_copies(n = 3) linear_extrude(height = 3.0) mech_click_pawl_2d(arm_len = 12.0);
//! @snippet_bosl2 zrot_copies(n = 3) linear_extrude(height = 3.0) mech_click_pawl_2d(arm_len = 12.0);
module mech_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    bw     = max(1.15, min(1.45, arm_w * 0.82));
    x_beam = max(2.4, arm_len - 1.30);
    x_top  = max(2.0, arm_len - 1.85);
    x_root = max(1.2, arm_len - 3.20);
    y_top  = max(3.3, min(4.1, arm_len * 0.36));
    y_tip  = -sign(tip_drop) * min(0.6, abs(tip_drop) * 0.30);
    union() {
        _mech_capsule_2d([1.2, 0], (bw + 0.35) * 0.5, [x_root, y_top * 0.65], (bw + 0.30) * 0.5, 16);
        _mech_capsule_2d([x_root, y_top * 0.65], (bw + 0.30) * 0.5, [x_root + 0.3, y_top], (bw + 0.15) * 0.5, 16);
        _mech_capsule_2d([x_root + 0.3, y_top], (bw + 0.15) * 0.5, [x_top, y_top - 0.2], bw * 0.5, 16);
        // Tangential cantilever flexure beam outside rotor hub with open radial air gap behind it
        _mech_capsule_2d([x_top, y_top - 0.2], bw * 0.5, [x_beam, y_tip], bw * 0.5, 16);
        _mech_capsule_2d([x_beam, y_tip], bw * 0.5, [arm_len, y_tip], tip_r, 20);
    }
}

//! @component mech_s_spring_2d
//! @domain Mechanisms
//! @summary S-curve compliant return spring beam in 2D connecting [-span_x/2, 0] to [+span_x/2, 0].
//! @snippet_z0 linear_extrude(height = 3.6) mech_s_spring_2d(span_x = 16.0, amp_y = 4.5, beam_w = 1.6);
//! @snippet_bosl2 linear_extrude(height = 3.6) mech_s_spring_2d(span_x = 16.0, amp_y = 4.5, beam_w = 1.6);
module mech_s_spring_2d(span_x = 16, amp_y = 4.5, beam_w = 1.6) {
    q = span_x * 0.25;
    union() {
        _mech_capsule_2d([-span_x * 0.5, 0], (beam_w + 0.6) * 0.5, [-q, amp_y], beam_w * 0.5, 16);
        _mech_capsule_2d([-q, amp_y], beam_w * 0.5, [q, -amp_y], beam_w * 0.5, 16);
        _mech_capsule_2d([q, -amp_y], beam_w * 0.5, [span_x * 0.5, 0], (beam_w + 0.6) * 0.5, 16);
    }
}

module mech_spring_finger_2d(len = 14.0, depth = 2.4, wall = 1.6) {
    union() {
        for (sy = [-len * 0.42, len * 0.42])
            translate([0, sy])
                square([wall * 1.4, wall * 1.5], center = true);
        _mech_capsule_2d([0, -len * 0.42], wall * 0.5, [-depth, -len * 0.16], wall * 0.5, 16);
        _mech_capsule_2d([-depth, -len * 0.16], wall * 0.5, [-depth, len * 0.16], (wall + 0.4) * 0.5, 16);
        _mech_capsule_2d([-depth, len * 0.16], wall * 0.5, [0, len * 0.42], wall * 0.5, 16);
    }
}

module mech_dovetail_tab_2d(neck_w = 8.0, tip_w = 11.5, head_w = undef, len = 6.0, clearance = 0.0) {
    tw = ((head_w != undef) ? head_w : tip_w) - 2 * clearance;
    nw = neck_w - 2 * clearance;
    polygon(points = [
        [0,   -nw * 0.5],
        [len, -tw * 0.5],
        [len,  tw * 0.5],
        [0,    nw * 0.5]
    ]);
}

// ============================================================================
// 2. 3D BREAKAWAY SPRUE, SPLIT-FORK SNAP AXLES & RATCHET SOCKETS
// ============================================================================

//! @component mech_breakaway_sprue
//! @domain Mechanisms
//! @summary First-layer Z=0 breakaway print sprue with necked-down score joints (`w_neck`) uniting side-by-side parts into 1 shell on the build plate.
//! @snippet_z0 mech_breakaway_sprue(p1 = [38, 0], p2 = [46, 0], w = 2.4, h = 0.8);
//! @snippet_bosl2 mech_breakaway_sprue(p1 = [38, 0], p2 = [46, 0], w = 2.4, h = 0.8);
module mech_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
    if (is_undef(disable_sprues) || !disable_sprues) {
        w_neck = max(1.0, w * 0.56);
        p_mid1 = p1 * 0.75 + p2 * 0.25;
        p_mid2 = p1 * 0.25 + p2 * 0.75;
        linear_extrude(height = h, convexity = 4)
            union() {
                _mech_capsule_2d(p1, w_neck * 0.5, p_mid1, w * 0.5, 16);
                _mech_capsule_2d(p_mid1, w * 0.5, p_mid2, w * 0.5, 16);
                _mech_capsule_2d(p_mid2, w * 0.5, p2, w_neck * 0.5, 16);
            }
    }
}

//! @component mech_rotary_axle_post
//! @domain Mechanisms
//! @summary Compliant split-fork snap-fit rotary axle post (+0.34 mm barb, 45-deg V-root compression slot). Also available via BOSL2 `mech_rotary_axle_attachable()`.
//! @snippet_z0 mech_rotary_axle_post(base_z = 6.0, post_r = 4.4, post_h = 8.4, flange_r = 6.2, flange_h = 0.0);
//! @snippet_bosl2 attach(TOP, BOTTOM) mech_rotary_axle_attachable(post_r = 4.4, post_h = 8.4, flange_h = 0.0);
module mech_rotary_axle_post(base_z = 0, post_r = 4.8, post_h = 8.0, flange_r = 7.2, flange_h = 2.4) {
    total_post_h = flange_h + post_h;
    slot_depth   = min(total_post_h - 0.8, max(2.4, post_h * 0.70));
    slot_w       = max(1.1, min(1.5, post_r * 0.28));
    up(base_z)
        difference() {
            union() {
                if (flange_h > 0)
                    cylinder(h = flange_h, r1 = flange_r, r2 = post_r, $fn = 36);
                cylinder(h = total_post_h - 1.0, r = post_r, $fn = 36);
                // Calibrated snap-fit retaining barb (+0.34 mm radial lip) + 45-deg top lead-in bevel
                up(total_post_h - 1.5) {
                    cylinder(h = 0.5, r1 = post_r, r2 = post_r + 0.34, $fn = 36);
                    up(0.5)
                        cylinder(h = 1.0, r1 = post_r + 0.34, r2 = post_r - 0.55, $fn = 36);
                }
            }
            // Compliant split-fork slot with 45-deg self-supporting V-root
            up(total_post_h - slot_depth)
                rotate([90, 0, 0])
                    linear_extrude(height = (post_r + 1.5) * 2, center = true, convexity = 4)
                        polygon([
                            [-slot_w * 0.5, slot_depth + 1.0],
                            [-slot_w * 0.5, slot_w * 0.5],
                            [ 0.0,          0.0],
                            [ slot_w * 0.5, slot_w * 0.5],
                            [ slot_w * 0.5, slot_depth + 1.0]
                        ]);
        }
}

// BOSL2 attachable() wrapper around mech_rotary_axle_post for angled or face-relative mounting
module mech_rotary_axle_attachable(
    post_r = 4.8,
    post_h = 8.0,
    flange_r = 7.2,
    flange_h = 0.0,
    anchor = BOTTOM,
    spin = 0,
    orient = UP
) {
    total_h = flange_h + post_h;
    r_env   = (flange_h > 0) ? max(flange_r, post_r + 0.34) : (post_r + 0.34);
    anchors = [
        named_anchor("bearing-seat", [0, 0, -total_h * 0.5 + flange_h], UP, 0),
        named_anchor("snap-tip", [0, 0, total_h * 0.5], UP, 0)
    ];
    attachable(anchor, spin, orient, r = r_env, l = total_h, anchors = anchors) {
        down(total_h * 0.5)
            mech_rotary_axle_post(
                base_z = 0,
                post_r = post_r,
                post_h = post_h,
                flange_r = flange_r,
                flange_h = flange_h
            );
        children();
    }
}

//! @component mech_rotary_journal_counterbore
//! @domain Mechanisms
//! @summary Stepped zero-drag smooth rotary journal cutter (`r_bore = post_r + clearance < r_lip = post_r + 0.34`) + 45-deg barb-clear snap-catch counterbore (`r_catch > r_lip`) + optional 51-deg blind conical vault.
//! @snippet_z0 difference() { cylinder(h=15, r=6.2); mech_rotary_journal_counterbore(post_r=4.0, post_h=7.8, clearance=0.20, blind_vault=true); }
//! @snippet_bosl2 difference() { cyl(h=15, r=6.2, anchor=BOTTOM); mech_rotary_journal_counterbore(post_r=4.0, post_h=7.8, clearance=0.20, blind_vault=true); }
module mech_rotary_journal_counterbore(
    post_r = 4.0,
    post_h = 7.8,
    clearance = 0.20,
    lead_in_h = 0.75,
    blind_vault = true,
    fn = 36
) {
    assert(clearance >= 0.14 && clearance <= 0.26,
        "mech_rotary_journal_counterbore: clearance must be in [0.14..0.26 mm] so r_bore < r_lip (post_r + 0.34) retains the snap barb!");
    r_bore       = post_r + clearance;
    r_catch      = post_r + 0.64; // > r_lip = post_r + 0.34 by +0.30 mm/side (zero 3D barb overlap when seated!)
    ramp_h       = max(0.50, r_catch - r_bore);
    z_ramp_start = max(lead_in_h + 0.80, post_h - 2.25);
    z_catch_top  = post_h + 0.75;
    down(0.20)
        cylinder(h = lead_in_h + 0.20, r1 = r_bore + lead_in_h, r2 = r_bore, $fn = fn);
    up(lead_in_h - 0.05)
        cylinder(h = z_ramp_start - lead_in_h + 0.10, r = r_bore, $fn = fn);
    up(z_ramp_start)
        cylinder(h = ramp_h, r1 = r_bore, r2 = r_catch, $fn = fn);
    up(z_ramp_start + ramp_h - 0.05)
        cylinder(h = z_catch_top - (z_ramp_start + ramp_h) + 0.10, r = r_catch, $fn = fn);
    if (blind_vault) {
        up(z_catch_top)
            cylinder(h = r_catch * 1.25, r1 = r_catch, r2 = 0.0, $fn = fn);
    }
}

//! @component mech_rotary_ratchet_socket
//! @domain Mechanisms
//! @summary Underside Z=0 rotary ratchet pocket cutter tapering at 45 deg into a snap-catch bore with 3 arched flexure relief slits behind detent nubs.
//! @snippet_z0 difference() { cylinder(h=8, r=14); mech_rotary_ratchet_socket(r_pitch=6.8, axle_r=4.4, total_h=8); } mech_rotary_ratchet_nubs(r_pitch=6.8);
//! @snippet_bosl2 // Or use one-call mech_rotary_click_dial_rotor() which sequences socket + nubs automatically!
module mech_rotary_ratchet_socket(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.4,
    axle_clear = 0.25,
    total_h = 8.0,
    angles = [0, 120, 240]
) {
    r_sock = r_pitch + tooth_h * 0.55 + 0.65;
    r_bore = axle_r + axle_clear;
    cone_h = min(max(0.4, r_sock - r_bore), max(1.4, total_h - h_ratchet - 1.7));
    snap_z = max(h_ratchet + cone_h + 0.4, total_h - 1.3);
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.3, r = r_sock, $fn = 48);
    translate([0, 0, h_ratchet + 0.05])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 48);
    translate([0, 0, -0.5])
        cylinder(h = total_h + 1.0, r = r_bore, $fn = 36);
    if (total_h > h_ratchet + cone_h + 0.6) {
        translate([0, 0, snap_z])
            cylinder(h = total_h - snap_z + 0.5, r1 = r_bore, r2 = r_bore + 0.65, $fn = 36);
    }
    slit_bot = rect([1.3, 8.2], rounding = 0.64, $fn = 20);
    slit_top = rect([0.4, 6.4], rounding = 0.19, $fn = 20);
    slit_n   = len(slit_bot);
    slit_pts = concat(
        [for (p = slit_bot) [p[0], p[1], -0.2]],
        [for (p = slit_bot) [p[0], p[1], h_ratchet]],
        [for (p = slit_top) [p[0], p[1], h_ratchet + 0.9]]
    );
    slit_faces = concat(
        [for (i = [1 : slit_n - 2]) [0, i + 1, i]],
        [
            for (i = [0 : slit_n - 1])
                let(j = (i + 1) % slit_n)
                each [
                    [i, j, slit_n + j], [i, slit_n + j, slit_n + i],
                    [slit_n + i, slit_n + j, 2 * slit_n + j], [slit_n + i, 2 * slit_n + j, 2 * slit_n + i]
                ]
        ],
        [for (i = [1 : slit_n - 2]) [2 * slit_n, 2 * slit_n + i, 2 * slit_n + i + 1]]
    );
    for (a = angles)
        rotate([0, 0, a])
            translate([r_sock + 1.45, 0, 0])
                polyhedron(points = slit_pts, faces = slit_faces, convexity = 4);
}

module mech_rotary_ratchet_nubs(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_nub = 2.7,
    nub_r = 0.85,
    angles = [0, 120, 240]
) {
    r_nub_center = r_pitch + tooth_h * 0.55 + 0.55;
    for (a = angles)
        rotate([0, 0, a])
            translate([r_nub_center, 0, 0])
                cylinder(h = h_nub, r = nub_r, $fn = 16);
}

// ============================================================================
// 3. CAPTIVE 45-DEG DOVETAIL RAILS & COMPLIANT SHUTTERS
// ============================================================================

//! @component mech_dovetail_rail_pair
//! @domain Mechanisms
//! @summary Matched pair of 45-deg overhanging captive dovetail guide rails with tactile end-stop detent bumps.
//! @snippet_z0 mech_dovetail_rail_pair(len = 58.0, rail_y = 15.8, base_z = 4.8);
//! @snippet_bosl2 mech_captive_slider_pair(track_pos = [0, 0], shutter_pos = [0, 42], base_z = 4.8);
module mech_dovetail_rail_pair(
    len = 58.0,
    rail_y = 15.8,
    base_z = 4.6,
    rail_w = 4.5,
    rail_h = 2.4,
    overhang = 0.8,
    detent_xs = [-16.0, 14.0],
    detent_r = 0.95
) {
    for (sy = [-1, 1])
        translate([0, sy * rail_y, base_z - 0.2]) {
            hull() {
                linear_extrude(height = 0.2)
                    dom_pill_2d(len, rail_w);
                translate([0, -sy * overhang * 0.5, rail_h])
                    linear_extrude(height = 0.2)
                        dom_pill_2d(len, rail_w + overhang);
            }
            for (dx = detent_xs)
                translate([dx, -sy * (rail_w * 0.5 + 0.25), 0])
                    cylinder(h = rail_h + 0.2, r = detent_r, $fn = 16);
        }
}

module mech_dovetail_shutter_plate(
    w = 46.0,
    h_bot = 26.0,
    thickness = 2.4,
    bevel = 1.1,
    corner_r = 3.5,
    relief_len = 18.0,
    relief_w = 1.4,
    relief_inset = 3.0
) {
    difference() {
        hull() {
            linear_extrude(height = 0.3)
                dom_rounded_rect_2d(w, h_bot, corner_r);
            translate([0, 0, thickness - 0.3])
                linear_extrude(height = 0.3)
                    dom_rounded_rect_2d(w, h_bot - bevel * 2, corner_r);
        }
        translate([0, 0, -0.5])
            linear_extrude(height = thickness + 1.0)
                for (sy = [-1, 1])
                    translate([0, sy * (h_bot * 0.5 - relief_inset)])
                        dom_pill_2d(relief_len, relief_w);
    }
}

// ============================================================================
// 4. COMPOSITE DROP-IN SUB-AGGREGATES (ZERO BOILERPLATE, GUARANTEED DFM)
// ============================================================================

// Stationary Part-A mount for a clicky rotary dial (split-fork axle + external ratchet ring)
module mech_rotary_click_dial_mount(
    base_z = 6.2,
    r_pitch = 6.8,
    teeth = 12,
    tooth_h = 0.85,
    ratchet_h = 2.8,
    axle_r = 4.2,
    axle_h = 8.4,
    axle_color = undef,
    ring_color = undef
) {
    ax_c = is_undef(axle_color) ? dom_token("surface", CLR_HULL_DARK) : axle_color;
    rg_c = is_undef(ring_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : ring_color;
    assert(r_pitch >= axle_r + 1.8, "r_pitch must exceed axle_r + 1.8 mm so ratchet teeth clear the snap axle");
    fdm_color(ax_c)
        mech_rotary_axle_post(
            base_z = base_z - 0.2,
            post_r = axle_r,
            post_h = axle_h,
            flange_r = axle_r + 1.2,
            flange_h = 0.0
        );
    fdm_color(rg_c)
        up(base_z - 0.2)
            linear_extrude(height = ratchet_h + 0.2, convexity = 8)
                difference() {
                    mech_ratchet_wheel_2d(r_pitch = r_pitch, teeth = teeth, tooth_h = tooth_h);
                    circle(r = axle_r + 0.35, $fn = 36);
                }
}

//! @component mech_rotary_click_dial_rotor
//! @domain Mechanisms
//! @summary Complete right-side-up Z=0 rotary click wheel sub-aggregate with knurled grip ribs, top accent bezel, underside ratchet socket, and non-erased detent nubs.
//! @snippet_z0 translate([64, 0, 0]) mech_rotary_click_dial_rotor(wheel_r = 12.5, wheel_h = 8.4, r_pitch = 6.8, axle_r = 4.2);
//! @snippet_bosl2 mech_rotary_click_dial_pair(dial_pos = [0, 12], rotor_pos = [68, 12], sprue_p1 = [54, 12], base_z = 6.2);
module mech_rotary_click_dial_rotor(
    wheel_r = 13.0,
    wheel_h = 8.4,
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.2,
    axle_clear = 0.25,
    knurl_count = 16,
    knurl_w = 2.2,
    knurl_d = 1.6,
    angles = [0, 120, 240],
    body_color = undef,
    accent_color = undef
) {
    bd_c  = is_undef(body_color) ? dom_token("surface", CLR_HULL_DARK) : body_color;
    ac_c  = is_undef(accent_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : accent_color;
    min_r = r_pitch + tooth_h * 0.55 + 0.65 + 3.4;
    assert(wheel_r >= min_r, str("wheel_r (", wheel_r, " mm) must be >= ", min_r, " mm to enclose flexure relief slits"));
    union() {
        difference() {
            union() {
                fdm_color(bd_c)
                    linear_extrude(height = wheel_h, convexity = 8)
                        union() {
                            circle(r = wheel_r, $fn = 56);
                            if (knurl_count > 0)
                                zrot_copies(n = knurl_count)
                                    right(wheel_r - 0.3)
                                        dom_rounded_rect_2d(knurl_d, knurl_w, 0.6);
                        }
                if (ac_c != "none") {
                    fdm_color(ac_c)
                        up(wheel_h - 0.2)
                            linear_extrude(height = 1.0, convexity = 6)
                                difference() {
                                    circle(r = wheel_r - 1.4, $fn = 48);
                                    circle(r = max(axle_r + 1.8, wheel_r - 4.2), $fn = 48);
                                }
                }
            }
            mech_rotary_ratchet_socket(
                r_pitch = r_pitch,
                tooth_h = tooth_h,
                h_ratchet = h_ratchet,
                axle_r = axle_r,
                axle_clear = axle_clear,
                total_h = wheel_h + 0.8,
                angles = angles
            );
        }
        // Inward compliant detent nubs placed OUTSIDE difference() so they are never erased
        fdm_color(bd_c)
            mech_rotary_ratchet_nubs(
                r_pitch = r_pitch,
                tooth_h = tooth_h,
                h_nub = h_ratchet - 0.1,
                nub_r = 0.85,
                angles = angles
            );
    }
}

//! @component mech_rotary_click_dial_pair
//! @domain Mechanisms
//! @summary One-call composite rotary click-dial assembly: mounts axle + ratchet ring on Part A, places knurled rotor on Z=0, and links them via a breakaway sprue (inherits `$dom_theme` automatically).
//! @snippet_z0 mech_rotary_click_dial_pair(dial_pos=[0, 12], rotor_pos=[68, 12], sprue_p1=[54, 12], base_z=6.2);
//! @snippet_bosl2 with_theme("vice") mech_rotary_click_dial_pair(dial_pos=[0, 12], rotor_pos=[68, 12], sprue_p1=[54, 12], base_z=6.2);
module mech_rotary_click_dial_pair(
    dial_pos = [0.0, 0.0],
    rotor_pos = [64.0, 0.0],
    sprue_p1 = [44.0, 0.0],
    base_z = 6.2,
    wheel_r = 13.0,
    wheel_h = 8.4,
    r_pitch = 6.8,
    teeth = 12,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.2,
    knurl_count = 16,
    sprue_w = 2.4,
    sprue_h = 0.8,
    body_color = undef,
    accent_color = undef
) {
    bd_c     = is_undef(body_color) ? dom_token("surface", CLR_HULL_DARK) : body_color;
    ac_c     = is_undef(accent_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : accent_color;
    dir_v    = rotor_pos - sprue_p1;
    dir_norm = max(0.001, norm(dir_v));
    sprue_p2 = rotor_pos - (dir_v / dir_norm) * (wheel_r - 0.8);

    translate([dial_pos[0], dial_pos[1], 0])
        mech_rotary_click_dial_mount(
            base_z = base_z,
            r_pitch = r_pitch,
            teeth = teeth,
            tooth_h = tooth_h,
            ratchet_h = h_ratchet,
            axle_r = axle_r,
            axle_h = wheel_h,
            axle_color = bd_c,
            ring_color = ac_c
        );

    translate([rotor_pos[0], rotor_pos[1], 0])
        mech_rotary_click_dial_rotor(
            wheel_r = wheel_r,
            wheel_h = wheel_h,
            r_pitch = r_pitch,
            tooth_h = tooth_h,
            h_ratchet = h_ratchet,
            axle_r = axle_r,
            knurl_count = knurl_count,
            body_color = bd_c,
            accent_color = ac_c
        );

    fdm_color(bd_c)
        mech_breakaway_sprue(p1 = sprue_p1, p2 = sprue_p2, w = sprue_w, h = sprue_h);
}

//! @component mech_click_pawl_rotor_3d
//! @domain Mechanisms
//! @summary Parametric Z=0 internal-ratchet click-pawl rotor whose pawl arm_len, carrier hub radius, upper knurled drum radius, and 45-deg axle/snap-catch counterbores auto-scale from `r_inner` and `axle_r` using CSS box-model padding tokens (`DOM_PAD_*`).
//! @snippet_z0 mech_click_pawl_rotor_3d(r_inner = 13.0, axle_r = 4.4, total_h = 8.8);
//! @snippet_bosl2 translate([rotor_cx, 0, 0]) mech_click_pawl_rotor_3d(r_inner = 13.0, axle_r = 4.4, total_h = 8.8);
module mech_click_pawl_rotor_3d(
    r_inner = 13.0,
    tooth_h = 0.95,
    pawl_count = 3,
    pawl_h = 3.2,
    arm_w = 1.45,
    tip_r = 0.95,
    tip_drop = 1.1,
    axle_r = 4.4,
    total_h = 8.8,
    knurl_count = 12,
    knurl_l = 1.6,
    knurl_w = 2.0,
    pawl_color = undef,
    drum_color = undef
) {
    pw_c    = is_undef(pawl_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : pawl_color;
    dr_c    = is_undef(drum_color) ? dom_token("highlight", CLR_SILVER) : drum_color;
    arm_len = dom_pawl_arm_len(r_inner, tooth_h, tip_r);
    r_hub   = dom_pawl_hub_r(arm_len, arm_w, DOM_PAD_PAWL_FLEX_GAP);
    r_drum  = dom_pawl_drum_r(r_hub, DOM_PAD_PAWL_DRUM_INSET);
    r_bore  = axle_r + DOM_PAD_AXLE_CLEAR;
    r_cham  = axle_r + 1.4 + DOM_PAD_FLANGE_CLEAR;
    r_snap  = r_bore + DOM_PAD_SNAP_CATCH;
    mech_assert_pawl_ratchet_fit(
        r_inner = r_inner,
        tooth_h = tooth_h,
        arm_len = arm_len,
        r_hub = r_hub,
        arm_w = arm_w,
        tip_r = tip_r
    );
    difference() {
        union() {
            fdm_color(pw_c)
                linear_extrude(height = pawl_h, convexity = 8)
                    union() {
                        circle(r = r_hub, $fn = 48);
                        zrot_copies(n = pawl_count)
                            mech_click_pawl_2d(arm_len = arm_len, arm_w = arm_w, tip_r = tip_r, tip_drop = tip_drop);
                    }
            fdm_color(dr_c)
                translate([0, 0, pawl_h - 0.2])
                    linear_extrude(height = total_h - (pawl_h - 0.2), convexity = 8)
                        union() {
                            circle(r = r_drum, $fn = 48);
                            if (knurl_count > 0)
                                zrot_copies(n = knurl_count)
                                    translate([r_drum - 0.2, 0])
                                        dom_rounded_rect_2d(knurl_l, knurl_w, 0.5);
                        }
        }
        translate([0, 0, -0.5])
            cylinder(h = total_h + 2.0, r = r_bore, $fn = 36);
        translate([0, 0, -0.1])
            cylinder(h = 1.7, r1 = r_cham, r2 = r_bore, $fn = 36);
        translate([0, 0, total_h - 1.3])
            cylinder(h = 1.8, r1 = r_bore, r2 = r_snap, $fn = 36);
    }
}

//! @component mech_internal_ratchet_mount
//! @domain Mechanisms
//! @summary Stationary Part-A mount for an internal-ratchet click-pawl dial (internal ratchet ring + conical-fillet split-fork axle post).
//! @snippet_z0 mech_internal_ratchet_mount(base_z = 6.2, r_inner = 11.5, teeth = 12, axle_r = 4.4);
//! @snippet_bosl2 mech_internal_ratchet_click_pair(dial_pos=[0,0], rotor_pos=[56,0], sprue_p1=[38,0], r_inner=11.5);
module mech_internal_ratchet_mount(
    base_z = 6.2,
    r_inner = 11.5,
    wall_pad = DOM_PAD_RATCHET_WALL,
    teeth = 12,
    tooth_h = 0.95,
    ratchet_h = 3.8,
    axle_r = 4.4,
    axle_h = 6.8,
    flange_h = 1.2,
    ring_color = undef,
    axle_color = undef
) {
    rg_c    = is_undef(ring_color) ? dom_token("accent_secondary", CLR_ACCENT_CYAN) : ring_color;
    ax_c    = is_undef(axle_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : axle_color;
    r_outer = dom_ir_outer_r(r_inner, wall_pad);
    fdm_color(rg_c)
        up(base_z - 0.2)
            linear_extrude(height = ratchet_h, convexity = 8)
                mech_internal_ratchet_2d(r_outer = r_outer, r_inner = r_inner, teeth = teeth, tooth_h = tooth_h);
    fdm_color(ax_c)
        mech_rotary_axle_post(
            base_z = base_z,
            post_r = axle_r,
            post_h = axle_h,
            flange_r = axle_r + 1.4,
            flange_h = flange_h
        );
}

//! @component mech_internal_ratchet_click_pair
//! @domain Mechanisms
//! @summary One-call self-coupled internal-ratchet + tangential J-loop click-pawl rotor pair: auto-derives `r_outer`, `arm_len`, `r_hub`, `r_drum`, counterbores, and sprue endpoints from `r_inner` and `axle_r` so mating parts never jam or drift out of sync.
//! @snippet_z0 mech_internal_ratchet_click_pair(dial_pos=[0,0], rotor_pos=[56,0], sprue_p1=[38,0], base_z=6.2, r_inner=11.5);
//! @snippet_bosl2 with_theme("retro") mech_internal_ratchet_click_pair(dial_pos=[0,0], rotor_pos=[56,0], sprue_p1=[38,0], r_inner=11.5);
module mech_internal_ratchet_click_pair(
    dial_pos = [0.0, 0.0],
    rotor_pos = [56.0, 0.0],
    sprue_p1 = [38.0, 0.0],
    base_z = 6.2,
    r_inner = 11.5,
    wall_pad = DOM_PAD_RATCHET_WALL,
    teeth = 12,
    tooth_h = 0.95,
    ratchet_h = 3.8,
    axle_r = 4.4,
    rotor_h = 7.4,
    arm_w = 1.45,
    tip_r = 0.95,
    knurl_count = 12,
    sprue_w = 2.2,
    sprue_h = 1.0,
    ring_color = undef,
    pawl_color = undef,
    drum_color = undef,
    sprue_color = undef
) {
    sp_c     = is_undef(sprue_color) ? dom_token("surface_alt", CLR_SLATE_GREY) : sprue_color;
    arm_len  = dom_pawl_arm_len(r_inner, tooth_h, tip_r);
    r_hub    = dom_pawl_hub_r(arm_len, arm_w, DOM_PAD_PAWL_FLEX_GAP);
    dir_v    = rotor_pos - sprue_p1;
    dir_norm = max(0.001, norm(dir_v));
    sprue_p2 = rotor_pos - (dir_v / dir_norm) * (r_hub - 0.6);

    translate([dial_pos[0], dial_pos[1], 0])
        mech_internal_ratchet_mount(
            base_z = base_z,
            r_inner = r_inner,
            wall_pad = wall_pad,
            teeth = teeth,
            tooth_h = tooth_h,
            ratchet_h = ratchet_h,
            axle_r = axle_r,
            axle_h = rotor_h - 0.6,
            ring_color = ring_color,
            axle_color = pawl_color
        );

    translate([rotor_pos[0], rotor_pos[1], 0])
        mech_click_pawl_rotor_3d(
            r_inner = r_inner,
            tooth_h = tooth_h,
            arm_w = arm_w,
            tip_r = tip_r,
            axle_r = axle_r,
            total_h = rotor_h,
            knurl_count = knurl_count,
            pawl_color = pawl_color,
            drum_color = drum_color
        );

    fdm_color(sp_c)
        mech_breakaway_sprue(p1 = sprue_p1, p2 = sprue_p2, w = sprue_w, h = sprue_h);
}

//! @component mech_turret_pedestal_ratchet_mount
//! @domain Mechanisms
//! @summary Central tapered pedestal column + external ratchet gear + split-fork snap axle (`flange_h=0`) that elevates a wide gyro/shuriken rotor flush with or above a recessed hex-bit/pen turret ring (`turret_top_z`).
//! @snippet_z0 mech_turret_pedestal_ratchet_mount(base_z = 6.2, turret_top_z = 19.0, rotor_r = 28.0, well_inner_r = 21.0);
//! @snippet_bosl2 mech_turret_pedestal_ratchet_mount(base_z = 6.2, turret_top_z = 19.0, r_pitch = 7.8, teeth = 16, axle_r = 4.6);
module mech_turret_pedestal_ratchet_mount(
    base_z = 6.2,
    turret_top_z = 19.0,
    r_pitch = 7.8,
    teeth = 16,
    tooth_h = 0.85,
    ratchet_h = 3.0,
    axle_r = 4.6,
    axle_h = 8.2,
    rotor_r = undef,
    well_inner_r = undef,
    pedestal_color = undef,
    ratchet_color = undef
) {
    pd_c  = is_undef(pedestal_color) ? dom_token("surface", CLR_HULL_DARK) : pedestal_color;
    rt_c  = is_undef(ratchet_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : ratchet_color;
    hub_z = max(base_z, turret_top_z);
    if (!is_undef(rotor_r) && !is_undef(well_inner_r)) {
        mech_assert_turret_well_fit(
            rotor_r = rotor_r,
            well_inner_r = well_inner_r,
            hub_z = hub_z,
            well_top_z = turret_top_z
        );
    }
    if (hub_z > base_z + 0.2) {
        fdm_color(pd_c)
            cylinder(h = hub_z, r1 = r_pitch + 7.8, r2 = r_pitch + 5.2, $fn = 48);
    }
    fdm_color(rt_c) {
        up(hub_z - 0.2)
            linear_extrude(height = ratchet_h, convexity = 8)
                mech_ratchet_wheel_2d(r_pitch = r_pitch, teeth = teeth, tooth_h = tooth_h);
        mech_rotary_axle_post(
            base_z = hub_z,
            post_r = axle_r,
            post_h = axle_h,
            flange_r = axle_r + 1.4,
            flange_h = 0.0
        );
    }
}

//! @component mech_tslot_throttle_slot_cutter
//! @domain Mechanisms
//! @summary Negative cutter for a captive linear T-slot throttle track (8.4 mm upper throat + 11.2 mm 45-deg vaulted underside undercut). Subtract inside Part A's `difference()` block, then call `mech_tslot_throttle_detents()` OUTSIDE `difference()`.
//! @snippet_z0 difference() { cube([100,48,6],center=true); mech_tslot_throttle_slot_cutter(slot_len=76, track_y=-10, base_h=6.2); } mech_tslot_throttle_detents(stops=7, pitch=9, track_y=-10, base_h=6.2);
//! @snippet_bosl2 mech_tslot_throttle_slot_cutter(slot_len = 76.0, track_x = 0.0, track_y = -10.0, base_h = 6.2);
module mech_tslot_throttle_slot_cutter(
    slot_len = 76.0,
    track_x = 0.0,
    track_y = -10.0,
    base_h = 6.2,
    throat_w = 8.4,
    undercut_w = 11.2
) {
    translate([track_x, track_y, -0.5])
        linear_extrude(height = base_h + 2.0)
            dom_pill_2d(slot_len, throat_w);
    hull() {
        translate([track_x, track_y, -0.2])
            linear_extrude(height = 1.6)
                dom_pill_2d(slot_len, undercut_w);
        translate([track_x, track_y, 2.8])
            linear_extrude(height = 0.1)
                dom_pill_2d(slot_len, throat_w);
    }
}

//! @component mech_tslot_throttle_detents
//! @domain Mechanisms
//! @summary Opposing clicky detent teeth along a T-slot throttle throat. Always call OUTSIDE Part A's `difference()` block so `mech_tslot_throttle_slot_cutter()` never erases the teeth!
//! @snippet_z0 mech_tslot_throttle_detents(stops = 7, pitch = 9.0, track_x = 0.0, track_y = -10.0, base_h = 6.2);
//! @snippet_bosl2 mech_tslot_throttle_detents(stops = 9, pitch = 9.5, track_y = -9.0, base_h = 5.8);
module mech_tslot_throttle_detents(
    stops = 7,
    pitch = 9.0,
    track_x = 0.0,
    track_y = -10.0,
    base_h = 6.2,
    throat_w = 8.4,
    tooth_r = 0.85,
    tooth_color = undef
) {
    tc = is_undef(tooth_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : tooth_color;
    x0 = -((stops - 1) * pitch) * 0.5;
    fdm_color(tc)
        for (i = [0 : stops - 1])
            for (sy = [-1, 1])
                translate([track_x + x0 + i * pitch, track_y + sy * (throat_w * 0.5 + 0.15), 2.8])
                    cylinder(h = base_h - 2.8, r = min(tooth_r, pitch * 0.15), $fn = 16);
}

//! @component mech_tslot_tuning_fork_knob_3d
//! @domain Mechanisms
//! @summary Snap-captive open-ended tuning-fork T-slot slider knob on Z=0 with a 45-deg diamond lead-in barb and full-length 3.6 mm split flexure slot so the legs pinch into the 8.4 mm throat from the top.
//! @snippet_z0 translate([0, 44, 0]) mech_tslot_tuning_fork_knob_3d(base_h = 6.2);
//! @snippet_bosl2 translate([0, knob_y, 0]) mech_tslot_tuning_fork_knob_3d(base_h = 6.2, handle_w = 16.0, handle_d = 20.0);
module mech_tslot_tuning_fork_knob_3d(
    base_h = 6.2,
    throat_w = 8.4,
    shoe_len = 16.0,
    handle_w = 16.0,
    handle_d = 20.0,
    handle_h = 3.2,
    shoe_color = undef,
    handle_color = undef
) {
    sh_c        = is_undef(shoe_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : shoe_color;
    hd_c        = is_undef(handle_color) ? dom_token("danger", CLR_SIGNAL_RED) : handle_color;
    shoe_neck_w = throat_w - 2.0 * DOM_PAD_TSLOT_CLEAR;
    shoe_barb_w = shoe_neck_w + 2.0 * DOM_PAD_TSLOT_BARB;
    fdm_color(sh_c)
        difference() {
            union() {
                linear_extrude(height = base_h + 2.0, convexity = 8)
                    dom_pill_2d(shoe_len, shoe_neck_w);
                for (sy = [-1, 1])
                    translate([0, sy * (shoe_neck_w * 0.5 + 0.25), 2.8])
                        cylinder(h = base_h - 1.0, r = 0.80, $fn = 16);
                hull() {
                    linear_extrude(height = 0.3)
                        dom_pill_2d(shoe_len - 4.0, shoe_neck_w);
                    up(1.1)
                        linear_extrude(height = 0.3)
                            dom_pill_2d(shoe_len - 4.0, shoe_barb_w);
                    up(2.2)
                        linear_extrude(height = 0.1)
                            dom_pill_2d(shoe_len - 4.0, shoe_neck_w);
                }
            }
            rotate([90, 0, 90])
                linear_extrude(height = shoe_len + 4.0, center = true, convexity = 4)
                    polygon([
                        [-1.8, -0.5],
                        [ 1.8, -0.5],
                        [ 1.8,  base_h - 0.8],
                        [ 0.0,  base_h + 1.0],
                        [-1.8,  base_h - 0.8]
                    ]);
        }
    if (hd_c != "none" && handle_h > 0) {
        fdm_color(hd_c)
            up(base_h + 1.8)
                linear_extrude(height = handle_h, convexity = 6)
                    dom_rounded_rect_2d(handle_w, handle_d, 4.0);
    }
}

//! @component mech_captive_slider_pair
//! @domain Mechanisms
//! @summary One-call composite captive 45-deg dovetail linear slider: adds guide rails on Part A, places beveled flexure-relieved shutter on Z=0, and links via breakaway sprue (inherits `$dom_theme` automatically).
//! @snippet_z0 mech_captive_slider_pair(track_pos=[0, 0], shutter_pos=[0, 44], sprue_p1=[0, 24], base_z=4.8);
//! @snippet_bosl2 with_theme("retro") mech_captive_slider_pair(track_pos=[0, 0], shutter_pos=[0, 44], sprue_p1=[0, 24], base_z=4.8);
module mech_captive_slider_pair(
    track_pos = [0.0, 0.0],
    shutter_pos = [0.0, 44.0],
    sprue_p1 = [0.0, 24.0],
    base_z = 4.8,
    rail_len = 58.0,
    rail_y = 15.8,
    rail_w = 4.5,
    rail_h = 2.6,
    shutter_w = 36.0,
    shutter_h_bot = undef,
    shutter_t = 2.2,
    grip_ribs = 3,
    sprue_w = 2.4,
    sprue_h = 0.8,
    body_color = undef,
    accent_color = undef
) {
    bd_c     = is_undef(body_color) ? dom_token("surface", CLR_HULL_DARK) : body_color;
    ac_c     = is_undef(accent_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : accent_color;
    sh_h     = is_undef(shutter_h_bot) ? (rail_y * 2 - rail_w - 0.5) : shutter_h_bot;
    dir_v    = shutter_pos - sprue_p1;
    dir_norm = max(0.001, norm(dir_v));
    sprue_p2 = shutter_pos - (dir_v / dir_norm) * (sh_h * 0.5 - 1.0);

    fdm_color(bd_c) {
        translate([track_pos[0], track_pos[1], 0])
            mech_dovetail_rail_pair(
                len = rail_len,
                rail_y = rail_y,
                base_z = base_z,
                rail_w = rail_w,
                rail_h = rail_h
            );
        translate([shutter_pos[0], shutter_pos[1], 0])
            mech_dovetail_shutter_plate(
                w = shutter_w,
                h_bot = sh_h,
                thickness = shutter_t
            );
        mech_breakaway_sprue(p1 = sprue_p1, p2 = sprue_p2, w = sprue_w, h = sprue_h);
    }

    if (ac_c != "none" && grip_ribs > 0) {
        fdm_color(ac_c)
            translate([shutter_pos[0], shutter_pos[1], shutter_t - 0.2])
                linear_extrude(height = 1.0, convexity = 4)
                    for (i = [0 : grip_ribs - 1])
                        translate([(i - (grip_ribs - 1) * 0.5) * 4.6, 0])
                            dom_pill_2d(1.8, sh_h * 0.52);
    }
}

// ============================================================================
// 5. REAL-WORLD PHYSICAL ASSEMBLY & SWEPT-VOLUME KEEP-OUT ASSERTIONS
// ============================================================================

// Minimum radial keep-out radius around a rotary axle center `(axle_xy)` so stationary
// deck features (stage hoods, dioramas, card ledges, silos, vessel walls) never collide
// with the 360-deg swept volume of `Part B` (`rotor_r`).
function mech_rotary_swept_keepout_r(rotor_r, clearance = 1.2) = rotor_r + clearance;

// Compile-time guard asserting that a stationary feature at `feature_xy` (with bounding
// radius `feature_r` toward the axle) lies strictly outside a rotor's 360-deg swept disc.
module mech_assert_rotary_clearance(
    axle_xy = [0.0, 0.0],
    rotor_r = 20.0,
    feature_xy = [0.0, 30.0],
    feature_r = 5.0,
    clearance = 1.0,
    name = "stationary_feature"
) {
    dist_xy = norm([feature_xy[0] - axle_xy[0], feature_xy[1] - axle_xy[1]]);
    min_dist = rotor_r + feature_r + clearance;
    assert(
        dist_xy >= min_dist,
        str(
            "Assembled rotary swept-path collision: '", name, "' at [",
            feature_xy[0], ", ", feature_xy[1], "] (dist=", dist_xy,
            " mm from axle [", axle_xy[0], ", ", axle_xy[1],
            "]) intrudes into rotor_r=", rotor_r, " mm + feature_r=", feature_r,
            " mm + clearance=", clearance, " mm (requires dist >= ", min_dist, " mm)"
        )
    );
}

// Compile-time guard asserting that a stationary feature box `[feature_w, feature_d]` at
// `feature_xy` lies outside the full linear travel envelope of a captive dovetail slider.
module mech_assert_slider_clearance(
    track_xy = [0.0, 0.0],
    rail_len = 60.0,
    shutter_w = 40.0,
    shutter_d = 16.0,
    feature_xy = [0.0, 28.0],
    feature_w = 20.0,
    feature_d = 10.0,
    travel = undef,
    clearance = 1.0,
    name = "stationary_feature"
) {
    tr_mm = is_undef(travel) ? min(20.0, max(8.0, rail_len * 0.22)) : travel;
    dx = abs(feature_xy[0] - track_xy[0]);
    dy = abs(feature_xy[1] - track_xy[1]);
    req_dx = tr_mm + shutter_w * 0.5 + feature_w * 0.5 + clearance;
    req_dy = shutter_d * 0.5 + feature_d * 0.5 + clearance;
    assert(
        (dx >= req_dx) || (dy >= req_dy),
        str(
            "Assembled linear-slider collision: '", name, "' at [",
            feature_xy[0], ", ", feature_xy[1], "] overlaps slider travel corridor around [",
            track_xy[0], ", ", track_xy[1], "] (dx=", dx, " < ", req_dx,
            " and dy=", dy, " < ", req_dy, ")"
        )
    );
}

// Compile-time physical mating-fit assertion for a 45-deg captive dovetail rail pair and shutter
module mech_assert_dovetail_fit(
    rail_y_off = 6.4,
    rail_w = 3.4,
    overhang = DOM_DOVETAIL_OVERHANG,
    shutter_bot_d = 8.8,
    shutter_top_d = 7.0,
    name = "dovetail_slider"
) {
    ch_bot = 2.0 * (rail_y_off - rail_w * 0.5);
    ch_top = 2.0 * (rail_y_off - overhang * 0.5 - (rail_w + overhang) * 0.5);
    assert(
        shutter_bot_d <= ch_bot - 0.20,
        str("Impossible dovetail fit on '", name, "': shutter_bot_d (", shutter_bot_d, " mm) exceeds rail bottom channel (", ch_bot, " mm)")
    );
    assert(
        shutter_top_d <= ch_top - 0.20,
        str("Impossible dovetail fit on '", name, "': shutter_top_d (", shutter_top_d, " mm) exceeds rail top opening (", ch_top, " mm)")
    );
    assert(
        shutter_bot_d >= ch_top + 0.30,
        str("Non-captive dovetail on '", name, "': shutter_bot_d (", shutter_bot_d, " mm) is not wider than rail top opening (", ch_top, " mm) + 0.30 mm")
    );
}

// Compile-time physical mating-fit assertion for an internal ratchet + tangential J-loop click-pawl rotor
module mech_assert_pawl_ratchet_fit(
    r_inner = 11.5,
    tooth_h = 0.95,
    arm_len = 10.0,
    r_hub = 7.6,
    arm_w = 1.45,
    tip_r = 0.95,
    name = "click_pawl_rotor"
) {
    bw     = max(1.15, min(1.45, arm_w * 0.82));
    x_beam = max(2.4, arm_len - 1.30);
    r_peak = r_inner - tooth_h * 0.45 - tooth_h * 0.38;
    assert(
        r_hub <= x_beam - bw * 0.5 - 0.20,
        str("Buried click pawl on '", name, "': r_hub (", r_hub, " mm) leaves no radial flexure air gap behind x_beam (", x_beam, " mm); use dom_pawl_hub_r(arm_len)")
    );
    assert(
        arm_len + tip_r >= r_peak + 0.15 && arm_len + tip_r <= r_inner + 0.35,
        str("Mismatched click pawl tip radius on '", name, "': arm_len + tip_r (", arm_len + tip_r, " mm) outside engagement band [", r_peak + 0.15, ", ", r_inner + 0.35, "] mm; use dom_pawl_arm_len(r_inner)")
    );
}

// Compile-time physical mating-fit assertion for a wide rotor over a recessed turret well
module mech_assert_turret_well_fit(
    rotor_r = 28.0,
    well_inner_r = 21.0,
    hub_z = 19.0,
    well_top_z = 19.0,
    name = "turret_gyro_rotor"
) {
    assert(
        (rotor_r <= well_inner_r - 0.5) || (hub_z >= well_top_z - 0.3),
        str(
            "Impossible turret well assembly on '", name, "': rotor_r (", rotor_r,
            " mm) cannot drop into well_inner_r (", well_inner_r, " mm) when hub_z (",
            hub_z, " mm) is below well_top_z (", well_top_z, " mm); elevate hub_z with mech_turret_pedestal_ratchet_mount()"
        )
    );
}

// ============================================================================
// 6. TRAVELING SINUSOIDAL WAVE-CAM RACKS & CIRCULAR HARMONIC WAVE CAROUSELS
// ============================================================================
// Reusable linear and circular wave-motion primitives and drop-in sub-aggregates:
//   - `mech_wave_cam_z()`          : 5-lobe cosine-Gaussian linear traveling wave profile
//   - `mech_circular_wave_z()`     : 360-deg multi-crest polar harmonic wave profile
//   - `mech_pinion_gear_2d()`      : Rounded involute pinion gear profile for wave-drive knobs
//   - `mech_wave_tunnel_cutout_3d()`: Self-supporting 51.3-deg divider wave tunnel cutter
//   - `mech_wave_cam_rails_mount()`: Captive 45-deg dovetail wave guide rails + bay detents
//   - `mech_wave_cam_rack_bar()`   : Z=0 multi-crest sinusoidal wave-cam & linear rack slider bar
//   - `mech_rotary_wave_pinion_knob()`: Z=0 clicky rotary pinion knob driving a wave-cam rack bar
//   - `mech_circular_wave_track_3d()`: 360-deg annular harmonic wave-cam track for rotary turrets
//   - `mech_circular_wave_chamber_cutter()`: 45-deg vaulted underside wave-chamber cutter
// ============================================================================

// Smooth 5-lobe cosine-Gaussian linear traveling wave height z(dx) in mm:
// - Primary pop-up wave crest at dx = 0 lifts the active item by +lift_h
// - Neighboring bays at dx = ±wavelength ride secondary harmonic wave swells (~54% lift)
// - Outer bays at dx = ±2*wavelength ride tertiary harmonic wave ripples (~15% lift)
function mech_wave_cam_z(dx, lift_h = 12.0, wavelength = 17.4, decay = 0.48, floor_ratio = 0.12) =
    let(
        u   = dx / max(1.0, wavelength),
        env = exp(-decay * u * u),
        osc = 0.5 * (1.0 + cos(u * 360.0))
    )
    max(0.0, lift_h * env * (floor_ratio + (1.0 - floor_ratio) * osc));

// Continuous 360-deg polar multi-crest harmonic wave height z(angle_deg) in mm:
// - Dominant primary pop-up crest (+lift_h) centered at `phase_deg` (default 270 deg = -Y front)
// - `(lobes - 1)` secondary harmonic wave swells (~38.5% lift) spaced around the annulus
// - Smooth 0.0 mm troughs between crests so spinning a turret creates a continuous wave
function mech_circular_wave_z(angle_deg, lift_h = 10.0, lobes = 3, phase_deg = 270.0) =
    let(
        d   = angle_deg - phase_deg,
        env = 0.18 + 0.82 * (0.5 * (1.0 + cos(d))),
        osc = 0.5 * (1.0 + cos(max(1, lobes) * d))
    )
    max(0.0, lift_h * env * osc);

//! @component mech_pinion_gear_2d
//! @domain Mechanisms
//! @summary Rounded involute 2D pinion drive gear profile for rotary knobs that drive linear wave-cam rack bars.
//! @snippet_z0 linear_extrude(height = 5.2) mech_pinion_gear_2d(r_pitch = 17.5, teeth = 18, tooth_h = 1.35);
//! @snippet_bosl2 linear_extrude(height = 5.2) mech_pinion_gear_2d(r_pitch = 17.5, teeth = 18, tooth_h = 1.35);
module mech_pinion_gear_2d(r_pitch = 17.5, teeth = 18, tooth_h = 1.35) {
    union() {
        circle(r = r_pitch - tooth_h * 0.55, $fn = max(48, teeth * 4));
        zrot_copies(n = teeth)
            _mech_capsule_2d(
                [r_pitch - tooth_h * 0.55, 0], tooth_h * 0.78,
                [r_pitch + tooth_h * 0.50, 0], tooth_h * 0.40,
                16
            );
    }
}

//! @component mech_wave_tunnel_cutout_3d
//! @domain Mechanisms
//! @summary Self-supporting 51.3-deg gabled pass-through tunnel cutter for vertical divider walls over a traveling wave-cam bar (0.0 mm^2 steep overhang).
//! @snippet_z0 translate([wx, wave_track_y, base_h - 0.2]) mech_wave_tunnel_cutout_3d(tunnel_w = 14.4, lift_h = 13.5);
//! @snippet_bosl2 translate([0, wave_track_y, base_h - 0.2]) mech_wave_tunnel_cutout_3d(tunnel_w = 14.4, lift_h = 13.5, front_open = true);
module mech_wave_tunnel_cutout_3d(
    tunnel_w = 14.4,
    lift_h = 13.5,
    clear_h = 3.2,
    span_t = 8.0,
    front_open = false,
    front_reach = 26.0
) {
    hw = tunnel_w * 0.5;
    vh = lift_h + clear_h;
    if (front_open) {
        translate([0, hw + 0.1, 0])
            rotate([90, 0, 90])
                linear_extrude(height = span_t, center = true, convexity = 4)
                    polygon([
                        [-front_reach, -1.0],
                        [ 0.0,         -1.0],
                        [ 0.0,          vh + 0.2],
                        [-16.0,         vh + 0.2 + 16.0 * 1.25],
                        [-front_reach,  vh + 0.2 + 16.0 * 1.25]
                    ]);
    } else {
        rotate([90, 0, 90])
            linear_extrude(height = span_t, center = true, convexity = 4)
                polygon([
                    [-hw, -1.0],
                    [ hw, -1.0],
                    [ hw,  vh],
                    [ 0.0, vh + hw * 1.25],
                    [-hw,  vh]
                ]);
    }
}

//! @component mech_wave_cam_rails_mount
//! @domain Mechanisms
//! @summary Stationary Part-A captive 45-deg dovetail guide rails + tactile bay-indexing detent bumps for a linear traveling wave-cam bar.
//! @snippet_z0 mech_wave_cam_rails_mount(track_len = 102.0, track_y = -26.5, base_z = 3.8, bay_count = 6, bay_pitch = 17.4);
//! @snippet_bosl2 with_theme("vice") mech_wave_cam_rails_mount(track_len = 102.0, track_y = -26.5, base_z = 3.8);
module mech_wave_cam_rails_mount(
    track_len = 102.0,
    track_y = 0.0,
    base_z = 3.8,
    bar_d = 11.0,
    rail_w = 2.6,
    rail_h = 2.6,
    overhang = 0.85,
    pinion_window_w = 41.0,
    bay_count = 6,
    bay_pitch = 17.4,
    detent_r = 0.90,
    rail_color = undef
) {
    rl_c   = is_undef(rail_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : rail_color;
    ry_off = bar_d * 0.5 + 1.4;

    fdm_color(rl_c) {
        // 1. Rear full-width captive 45-deg dovetail rail + tactile bay-indexing detent bumps
        translate([0, track_y + ry_off, base_z - 0.2]) {
            hull() {
                linear_extrude(height = 0.3)
                    dom_pill_2d(track_len, rail_w);
                translate([0, -overhang * 0.5, rail_h])
                    linear_extrude(height = 0.3)
                        dom_pill_2d(track_len, rail_w + overhang);
            }
            if (bay_count > 0)
                for (b = [0 : bay_count - 1])
                    translate([(b - (bay_count - 1) * 0.5) * bay_pitch, -(rail_w * 0.5 + 0.05), 0])
                        cylinder(h = rail_h + 0.2, r = detent_r, $fn = 16);
        }

        // 2. Front captive 45-deg dovetail rail (split around central pinion gear window when pinion_window_w > 0)
        if (pinion_window_w <= 0.0) {
            translate([0, track_y - ry_off, base_z - 0.2])
                hull() {
                    linear_extrude(height = 0.3)
                        dom_pill_2d(track_len, rail_w);
                    translate([0, overhang * 0.5, rail_h])
                        linear_extrude(height = 0.3)
                            dom_pill_2d(track_len, rail_w + overhang);
                }
        } else {
            seg_len = max(8.0, (track_len - pinion_window_w) * 0.5);
            seg_cx  = pinion_window_w * 0.5 + seg_len * 0.5;
            for (sx = [-1, 1])
                translate([sx * seg_cx, track_y - ry_off, base_z - 0.2])
                    hull() {
                        linear_extrude(height = 0.3)
                            dom_pill_2d(seg_len, rail_w);
                        translate([0, overhang * 0.5, rail_h])
                            linear_extrude(height = 0.3)
                                dom_pill_2d(seg_len, rail_w + overhang);
                    }
        }
    }
}

//! @component mech_wave_cam_rack_bar
//! @domain Mechanisms
//! @summary Support-free Z=0 Traveling Multi-Crest Sinusoidal Wave-Cam & Linear Rack Pop-Up Slider Bar with captive 45-deg dovetail runner, front rack teeth, rear flexure detent, and harmonic wave swells.
//! @snippet_z0 translate([0, 58, 0]) mech_wave_cam_rack_bar(bar_len = 104.0, lift_h = 13.5, wavelength = 17.4);
//! @snippet_bosl2 with_theme("vice") translate([0, 58, 0]) mech_wave_cam_rack_bar(bar_len = 104.0, lift_h = 13.5, wavelength = 17.4);
module mech_wave_cam_rack_bar(
    bar_len = 104.0,
    bar_d = 11.0,
    runner_h = 2.6,
    lift_h = 13.5,
    wavelength = 17.4,
    rack_pitch = 6.108,
    rack_teeth = 15,
    ridge_w = 6.2,
    steps = 96,
    body_color = undef,
    wave_color = undef,
    crest_color = undef,
    swell_color = undef
) {
    bd_c   = is_undef(body_color)  ? dom_token("surface", CLR_HULL_DARK)          : body_color;
    wv_c   = is_undef(wave_color)  ? dom_token("accent_primary", CLR_ACCENT_GOLD) : wave_color;
    cr_c   = is_undef(crest_color) ? dom_token("danger", CLR_SIGNAL_RED)          : crest_color;
    sw_c   = is_undef(swell_color) ? dom_token("accent_secondary", CLR_ACCENT_AMBER) : swell_color;
    z_root = runner_h - 0.2;
    x_span = max(12.0, bar_len - 5.0);
    half_n = floor(max(0, rack_teeth - 1) * 0.5);

    union() {
        // 1. Captive 45-deg dovetail base runner, front linear gear rack gullets & rear flexure detent spring
        fdm_color(bd_c)
            render(convexity = 6)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.3)
                                dom_rounded_rect_2d(bar_len, bar_d, 2.4);
                            up(runner_h - 0.3)
                                linear_extrude(height = 0.3)
                                    dom_rounded_rect_2d(bar_len, bar_d - 2.2, 2.0);
                        }
                        translate([0, bar_d * 0.5 - 0.35, 0])
                            cylinder(h = runner_h - 0.3, r = 0.78, $fn = 16);
                    }

                    if (rack_teeth > 0 && rack_pitch > 1.5)
                        for (ti = [-half_n : max(-half_n, half_n - 1)])
                            translate([(ti + 0.5) * rack_pitch, -bar_d * 0.5 - 0.1, -0.2])
                                cylinder(h = runner_h + 0.6, r = min(1.45, rack_pitch * 0.25), $fn = 16);

                    // Symmetric dual-side leaf-spring flexure relief slots when rack_teeth == 0 (fits both
                    // mech_wave_cam_rails_mount and dual-detent st_dovetail_rail_pair without jamming!)
                    for (sy = (rack_teeth > 0 ? [1] : [-1, 1]))
                        translate([0, sy * (bar_d * 0.5 - 2.2), -0.5])
                            linear_extrude(height = runner_h + 1.0)
                                dom_pill_2d(min(16.0, bar_len * 0.36), 1.30);
                }

        // 2. Sculpted multi-crest sinusoidal traveling wave ridge (0.0 mm^2 overhang on Z=0)
        fdm_color(wv_c)
            rotate([90, 0, 0])
                linear_extrude(height = ridge_w, center = true, convexity = 8)
                    polygon(concat(
                        [[-x_span * 0.5, z_root - 0.3]],
                        [for (s = [0 : steps])
                            let(px = -x_span * 0.5 + s * (x_span / steps))
                            [px, z_root + mech_wave_cam_z(px, lift_h, wavelength)]
                        ],
                        [[ x_span * 0.5, z_root - 0.3]]
                    ));

        // 3. Active primary pop-up wave crest saddle cap (at dx = 0)
        if (cr_c != "none") {
            cr_hw = min(6.5, wavelength * 0.38);
            fdm_color(cr_c)
                rotate([90, 0, 0])
                    linear_extrude(height = ridge_w + 0.4, center = true, convexity = 6)
                        polygon(concat(
                            [[-cr_hw, z_root + mech_wave_cam_z(-cr_hw, lift_h, wavelength) - 1.1]],
                            [for (s = [0 : 20])
                                let(px = -cr_hw + s * (2.0 * cr_hw / 20.0))
                                [px, z_root + 0.1 + mech_wave_cam_z(px, lift_h, wavelength)]
                            ],
                            [[ cr_hw, z_root + mech_wave_cam_z( cr_hw, lift_h, wavelength) - 1.1]]
                        ));
        }

        // 4. Secondary harmonic wave swell markers (at dx = ±wavelength when bar_len spans >= 2.2*wavelength)
        if (sw_c != "none" && x_span * 0.5 >= wavelength + 4.5) {
            sw_hw = min(4.8, wavelength * 0.28);
            fdm_color(sw_c)
                for (sx = [-1, 1])
                    rotate([90, 0, 0])
                        linear_extrude(height = ridge_w + 0.2, center = true, convexity = 6)
                            polygon(concat(
                                [[sx * wavelength - sw_hw, z_root + mech_wave_cam_z(sx * wavelength - sw_hw, lift_h, wavelength) - 0.9]],
                                [for (s = [0 : 16])
                                    let(px = (sx * wavelength - sw_hw) + s * (2.0 * sw_hw / 16.0))
                                    [px, z_root + 0.08 + mech_wave_cam_z(px, lift_h, wavelength)]
                                ],
                                [[sx * wavelength + sw_hw, z_root + mech_wave_cam_z(sx * wavelength + sw_hw, lift_h, wavelength) - 0.9]]
                            ));
        }
    }
}

//! @component mech_rotary_wave_pinion_knob
//! @domain Mechanisms
//! @summary Right-side-up Z=0 clicky rotary pinion knob with outer rounded gear teeth (driving a wave-cam rack bar), underside ratchet socket, and non-erased compliant detent nubs.
//! @snippet_z0 translate([76, -14, 0]) mech_rotary_wave_pinion_knob(wheel_r = 17.5, pinion_teeth = 18, r_pitch = 8.5, axle_r = 4.4);
//! @snippet_bosl2 with_theme("vice") translate([76, -14, 0]) mech_rotary_wave_pinion_knob(wheel_r = 17.5, pinion_teeth = 18);
module mech_rotary_wave_pinion_knob(
    wheel_r = 17.5,
    pinion_teeth = 18,
    pinion_h = 5.2,
    tooth_h_pinion = 1.35,
    hub_r1 = 11.4,
    hub_r2 = 8.2,
    hub_h = 2.4,
    r_pitch = 8.5,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.4,
    axle_clear = 0.25,
    angles = [0, 120, 240],
    body_color = undef,
    pointer_color = undef,
    nub_color = undef
) {
    bd_c  = is_undef(body_color)    ? dom_token("highlight", CLR_SILVER)          : body_color;
    pt_c  = is_undef(pointer_color) ? dom_token("danger", CLR_SIGNAL_RED)         : pointer_color;
    nb_c  = is_undef(nub_color)     ? dom_token("accent_secondary", CLR_ACCENT_AMBER) : nub_color;
    tot_h = pinion_h + hub_h - 0.2;

    union() {
        difference() {
            union() {
                fdm_color(bd_c) {
                    linear_extrude(height = pinion_h, convexity = 8)
                        mech_pinion_gear_2d(r_pitch = wheel_r, teeth = pinion_teeth, tooth_h = tooth_h_pinion);
                    up(pinion_h - 0.2)
                        cylinder(h = hub_h, r1 = hub_r1, r2 = hub_r2, $fn = 48);
                }

                if (pt_c != "none")
                    fdm_color(pt_c)
                        translate([0, wheel_r - 5.5, pinion_h - 0.2])
                            linear_extrude(height = 1.6)
                                offset(r = 0.6, $fn = 16)
                                    _polygon([[0, 3.8], [-3.4, -3.4], [3.4, -3.4]]);
            }

            mech_rotary_ratchet_socket(
                r_pitch = r_pitch,
                tooth_h = tooth_h,
                h_ratchet = h_ratchet,
                axle_r = axle_r,
                axle_clear = axle_clear,
                total_h = tot_h,
                angles = angles
            );
        }

        fdm_color(nb_c)
            mech_rotary_ratchet_nubs(
                r_pitch = r_pitch,
                tooth_h = tooth_h,
                h_nub = h_ratchet - 0.1,
                nub_r = 0.85,
                angles = angles
            );
    }
}

//! @component mech_circular_wave_track_3d
//! @domain Mechanisms
//! @summary Stationary or rotor-mounted 360-deg multi-crest harmonic wave-cam annulus (0.0 mm^2 overhang on Z=0) that elevates tools/bits/pens in a continuous wave with a primary pop-up summit at `phase_deg`.
//! @snippet_z0 mech_circular_wave_track_3d(r_in = 9.4, r_out = 20.2, base_z = 5.6, low_h = 1.2, lift_h = 12.0, lobes = 3);
//! @snippet_bosl2 with_theme("startrek") mech_circular_wave_track_3d(r_in = 9.4, r_out = 20.2, base_z = 5.6, lift_h = 12.0, lobes = 3);
module mech_circular_wave_track_3d(
    r_in = 9.4,
    r_out = 20.2,
    base_z = 5.6,
    low_h = 1.2,
    lift_h = 10.0,
    lobes = 3,
    phase_deg = 270.0,
    step_deg = 6,
    track_color = undef,
    crest_color = undef
) {
    tr_c = is_undef(track_color) ? dom_token("accent_secondary", CLR_ACCENT_AMBER) : track_color;
    n    = max(12, round(360.0 / max(1.0, step_deg)));
    pts  = [
        for (i = [0 : n - 1])
            let(
                a  = i * 360.0 / n,
                c  = cos(a),
                s  = sin(a),
                zt = base_z + low_h + mech_circular_wave_z(a, lift_h, lobes, phase_deg)
            )
            each [
                [r_in * c,  r_in * s,  base_z],
                [r_out * c, r_out * s, base_z],
                [r_out * c, r_out * s, zt],
                [r_in * c,  r_in * s,  zt]
            ]
    ];
    faces = [
        for (i = [0 : n - 1])
            let(j = (i + 1) % n)
            each [
                [4 * i + 0, 4 * i + 1, 4 * j + 1], [4 * i + 0, 4 * j + 1, 4 * j + 0],
                [4 * i + 1, 4 * i + 2, 4 * j + 2], [4 * i + 1, 4 * j + 2, 4 * j + 1],
                [4 * i + 2, 4 * i + 3, 4 * j + 3], [4 * i + 2, 4 * j + 3, 4 * j + 2],
                [4 * i + 3, 4 * i + 0, 4 * j + 0], [4 * i + 3, 4 * j + 0, 4 * j + 3]
            ]
    ];

    fdm_color(tr_c)
        render(convexity = 8)
            polyhedron(points = pts, faces = faces, convexity = 8);

    if (!is_undef(crest_color) && crest_color != "none") {
        m      = 4;
        rc_in  = r_in - 0.1;
        rc_out = r_out + 0.1;
        c_pts  = [
            for (k = [0 : m])
                let(
                    a  = phase_deg - 12.0 + k * 6.0,
                    c  = cos(a),
                    s  = sin(a),
                    zk = base_z + low_h + mech_circular_wave_z(a, lift_h, lobes, phase_deg)
                )
                each [
                    [rc_in * c,  rc_in * s,  zk - 1.0],
                    [rc_out * c, rc_out * s, zk - 1.0],
                    [rc_out * c, rc_out * s, zk + 0.15],
                    [rc_in * c,  rc_in * s,  zk + 0.15]
                ]
        ];
        c_faces = concat(
            [[0, 3, 2], [0, 2, 1]],
            [
                for (k = [0 : m - 1])
                    let(j = k + 1)
                    each [
                        [4 * k + 0, 4 * k + 1, 4 * j + 1], [4 * k + 0, 4 * j + 1, 4 * j + 0],
                        [4 * k + 1, 4 * k + 2, 4 * j + 2], [4 * k + 1, 4 * j + 2, 4 * j + 1],
                        [4 * k + 2, 4 * k + 3, 4 * j + 3], [4 * k + 2, 4 * j + 3, 4 * j + 2],
                        [4 * k + 3, 4 * k + 0, 4 * j + 0], [4 * k + 3, 4 * j + 0, 4 * j + 3]
                    ]
            ],
            [[4 * m + 0, 4 * m + 1, 4 * m + 2], [4 * m + 0, 4 * m + 2, 4 * m + 3]]
        );
        fdm_color(crest_color)
            render(convexity = 6)
                polyhedron(points = c_pts, faces = c_faces, convexity = 6);
    }
}

//! @component mech_circular_wave_chamber_cutter
//! @domain Mechanisms
//! @summary Self-supporting 45-deg vaulted underside annular wave-cam clearance chamber cutter for rotary turrets that spin 360 deg over `mech_circular_wave_track_3d`.
//! @snippet_z0 mech_circular_wave_chamber_cutter(r_chamber = 20.6, r_axle_bore = 6.25, lift_h = 15.0);
//! @snippet_bosl2 mech_circular_wave_chamber_cutter(r_chamber = 20.6, r_axle_bore = 6.25, lift_h = 15.0);
module mech_circular_wave_chamber_cutter(
    r_chamber = 20.6,
    r_axle_bore = 6.25,
    lift_h = 10.0,
    clear_margin = 2.0
) {
    cam_clear_h = lift_h + clear_margin;
    cone_h      = max(0.6, (r_chamber - r_axle_bore) * 1.01);
    translate([0, 0, -0.2])
        cylinder(h = cam_clear_h + 0.2, r = r_chamber, $fn = 56);
    up(cam_clear_h - 0.05)
        cylinder(h = cone_h, r1 = r_chamber, r2 = r_axle_bore, $fn = 56);
}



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

//! @component mech_ratchet_wheel_2d
//! @domain Mechanisms
//! @summary External rounded-tooth 2D ratchet click gear profile for smooth bidirectional tactile detents.
//! @snippet_z0 linear_extrude(height = 2.8) mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
//! @snippet_bosl2 linear_extrude(height = 2.8) mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
module mech_ratchet_wheel_2d(r_pitch = 16, teeth = 12, tooth_h = 1.6) {
    union() {
        circle(r = r_pitch - tooth_h * 0.45, $fn = max(36, teeth * 4));
        zrot_copies(n = teeth)
            hull() {
                right(r_pitch - tooth_h * 0.5)
                    circle(r = tooth_h * 0.75, $fn = 16);
                right(r_pitch + tooth_h * 0.45)
                    circle(r = tooth_h * 0.38, $fn = 16);
            }
    }
}

module mech_internal_ratchet_2d(r_outer = 26, r_inner = 20, teeth = 12, tooth_h = 1.3) {
    union() {
        difference() {
            circle(r = r_outer, $fn = 64);
            circle(r = r_inner + tooth_h * 0.35, $fn = 64);
        }
        zrot_copies(n = teeth)
            hull() {
                right(r_inner + tooth_h * 0.4)
                    circle(r = tooth_h * 0.65, $fn = 16);
                right(r_inner - tooth_h * 0.45)
                    circle(r = tooth_h * 0.38, $fn = 16);
            }
    }
}

//! @component mech_click_pawl_2d
//! @domain Mechanisms
//! @summary Tangential J-loop compliant clicker pawl with open radial relief air gap so the beam bends transversely without jamming.
//! @snippet_z0 zrot_copies(n = 3) linear_extrude(height = 3.0) mech_click_pawl_2d(arm_len = 12.0);
//! @snippet_bosl2 zrot_copies(n = 3) linear_extrude(height = 3.0) mech_click_pawl_2d(arm_len = 12.0);
module mech_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    bw     = max(1.2, min(1.6, arm_w * 0.88));
    x_beam = max(2.4, arm_len - 0.75);
    x_root = max(1.2, arm_len - 3.2);
    y_top  = max(3.8, min(5.4, arm_len * 0.56));
    y_tip  = -sign(tip_drop) * min(0.8, abs(tip_drop) * 0.35);
    union() {
        hull() {
            translate([1.2, 0])
                circle(d = bw + 0.4, $fn = 16);
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.4, $fn = 16);
        }
        hull() {
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.4, $fn = 16);
            translate([x_root + 0.6, y_top])
                circle(d = bw + 0.2, $fn = 16);
        }
        hull() {
            translate([x_root + 0.6, y_top])
                circle(d = bw + 0.2, $fn = 16);
            translate([x_beam, y_top - 0.3])
                circle(d = bw, $fn = 16);
        }
        // Tangential cantilever flexure beam outside rotor hub with open radial air gap behind it
        hull() {
            translate([x_beam, y_top - 0.3])
                circle(d = bw, $fn = 16);
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
        }
        hull() {
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
            translate([arm_len, y_tip])
                circle(r = tip_r, $fn = 20);
        }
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
        hull() {
            translate([-span_x * 0.5, 0]) circle(d = beam_w + 0.6, $fn = 16);
            translate([-q, amp_y]) circle(d = beam_w, $fn = 16);
        }
        hull() {
            translate([-q, amp_y]) circle(d = beam_w, $fn = 16);
            translate([ q, -amp_y]) circle(d = beam_w, $fn = 16);
        }
        hull() {
            translate([ q, -amp_y]) circle(d = beam_w, $fn = 16);
            translate([ span_x * 0.5, 0]) circle(d = beam_w + 0.6, $fn = 16);
        }
    }
}

module mech_spring_finger_2d(len = 14.0, depth = 2.4, wall = 1.6) {
    union() {
        for (sy = [-len * 0.42, len * 0.42])
            translate([0, sy])
                square([wall * 1.4, wall * 1.5], center = true);
        hull() {
            translate([0, -len * 0.42])
                circle(d = wall, $fn = 16);
            translate([-depth, -len * 0.16])
                circle(d = wall, $fn = 16);
        }
        hull() {
            translate([-depth, -len * 0.16])
                circle(d = wall, $fn = 16);
            translate([-depth,  len * 0.16])
                circle(d = wall + 0.4, $fn = 16);
        }
        hull() {
            translate([-depth,  len * 0.16])
                circle(d = wall, $fn = 16);
            translate([0,  len * 0.42])
                circle(d = wall, $fn = 16);
        }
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
                hull() {
                    translate(p1) circle(d = w_neck, $fn = 16);
                    translate(p_mid1) circle(d = w, $fn = 16);
                }
                hull() {
                    translate(p_mid1) circle(d = w, $fn = 16);
                    translate(p_mid2) circle(d = w, $fn = 16);
                }
                hull() {
                    translate(p_mid2) circle(d = w, $fn = 16);
                    translate(p2) circle(d = w_neck, $fn = 16);
                }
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
                    cylinder(h = flange_h, r = flange_r, $fn = 36);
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
    cone_h = max(0.4, r_sock - r_bore);
    snap_z = max(h_ratchet + cone_h + 0.4, total_h - 1.5);
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.3, r = r_sock, $fn = 48);
    translate([0, 0, h_ratchet + 0.05])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 48);
    translate([0, 0, -0.5])
        cylinder(h = total_h + 1.0, r = r_bore, $fn = 36);
    if (total_h > h_ratchet + cone_h + 0.8) {
        translate([0, 0, snap_z])
            cylinder(h = total_h - snap_z + 0.5, r1 = r_bore, r2 = r_bore + 0.65, $fn = 36);
    }
    for (a = angles)
        rotate([0, 0, a])
            translate([r_sock + 1.45, 0, -0.2])
                hull() {
                    linear_extrude(height = h_ratchet + 0.2)
                        dom_pill_2d(1.3, 8.2);
                    translate([0, 0, h_ratchet + 0.9])
                        linear_extrude(height = 0.1)
                            dom_pill_2d(0.4, 6.4);
                }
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
                translate([0, -sy * overhang, rail_h])
                    linear_extrude(height = 0.2)
                        dom_pill_2d(len, rail_w + overhang * 2);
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
        for (sy = [-1, 1])
            translate([0, sy * (h_bot * 0.5 - relief_inset), -0.5])
                linear_extrude(height = thickness + 1.0)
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


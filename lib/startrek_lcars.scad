// ============================================================================
// Star Trek LCARS, Starfleet & Mechanical Gadget Library (startrek_lcars.scad)
// ============================================================================
// Backward-compatible facade re-exporting `lib/domains/std_domains.scad` +
// `lib/themes/startrek_motifs.scad` under legacy `st_*` module aliases so all
// existing models continue compiling identically without changes.
//
// For new theme-neutral or custom-themed models, prefer:
//   include <domains/std_domains.scad>
// ============================================================================

include <themes/startrek_motifs.scad>

// --- 1. 2D Shape Aliases ---
module st_rounded_rect_2d(w, h, r = 3.0) {
    dom_rounded_rect_2d(w = w, h = h, r = r);
}

module st_lcars_pill_2d(w, h) {
    dom_pill_2d(w = w, h = h);
}

module st_hex_2d(af) {
    dom_hex_2d(af = af);
}

module st_oct_2d(span) {
    dom_oct_2d(span = span);
}

// --- 2. Compliant Ratchet & Spring Aliases ---
module st_ratchet_wheel_2d(r_pitch = 16, teeth = 12, tooth_h = 1.6) {
    mech_ratchet_wheel_2d(r_pitch = r_pitch, teeth = teeth, tooth_h = tooth_h);
}

module st_internal_ratchet_2d(r_outer = 26, r_inner = 20, teeth = 12, tooth_h = 1.3) {
    mech_internal_ratchet_2d(r_outer = r_outer, r_inner = r_inner, teeth = teeth, tooth_h = tooth_h);
}

module st_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    mech_click_pawl_2d(arm_len = arm_len, arm_w = arm_w, tip_r = tip_r, tip_drop = tip_drop);
}

module st_s_spring_2d(span_x = 16, amp_y = 4.5, beam_w = 1.6) {
    mech_s_spring_2d(span_x = span_x, amp_y = amp_y, beam_w = beam_w);
}

// --- 3. Magnet Pockets, Sprues, Snap Axles, Dovetails & Cable Jaws ---
module st_mag_pocket_bottom(d = 8.28, h = 3.2) {
    mnt_mag_pocket_bottom(d = d, h = h);
}

module st_mag_pocket_top(z_top, d = 8.28, h = 3.2) {
    mnt_mag_pocket_top(z_top = z_top, d = d, h = h);
}

module st_mag_pocket_side_y(d = 8.28, depth = 3.2) {
    mnt_mag_pocket_side_y(d = d, depth = depth);
}

module st_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
    mech_breakaway_sprue(p1 = p1, p2 = p2, w = w, h = h);
}

module st_rotary_axle_post(base_z = 0, post_r = 4.8, post_h = 8.0, flange_r = 7.2, flange_h = 2.4) {
    mech_rotary_axle_post(
        base_z = base_z,
        post_r = post_r,
        post_h = post_h,
        flange_r = flange_r,
        flange_h = flange_h
    );
}

module st_rotary_ratchet_socket(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.4,
    axle_clear = 0.25,
    total_h = 8.0,
    angles = [0, 120, 240]
) {
    mech_rotary_ratchet_socket(
        r_pitch = r_pitch,
        tooth_h = tooth_h,
        h_ratchet = h_ratchet,
        axle_r = axle_r,
        axle_clear = axle_clear,
        total_h = total_h,
        angles = angles
    );
}

module st_rotary_ratchet_nubs(
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_nub = 2.7,
    nub_r = 0.85,
    angles = [0, 120, 240]
) {
    mech_rotary_ratchet_nubs(
        r_pitch = r_pitch,
        tooth_h = tooth_h,
        h_nub = h_nub,
        nub_r = nub_r,
        angles = angles
    );
}

module st_dovetail_rail_pair(
    len = 58.0,
    rail_y = 15.8,
    base_z = 4.6,
    rail_w = 4.5,
    rail_h = 2.4,
    overhang = 0.8,
    detent_xs = [-16.0, 14.0],
    detent_r = 0.95
) {
    mech_dovetail_rail_pair(
        len = len,
        rail_y = rail_y,
        base_z = base_z,
        rail_w = rail_w,
        rail_h = rail_h,
        overhang = overhang,
        detent_xs = detent_xs,
        detent_r = detent_r
    );
}

module st_dovetail_shutter_plate(
    w = 46.0,
    h_bot = 26.0,
    thickness = 2.4,
    bevel = 1.1,
    corner_r = 3.5,
    relief_len = 18.0,
    relief_w = 1.4,
    relief_inset = 3.0
) {
    mech_dovetail_shutter_plate(
        w = w,
        h_bot = h_bot,
        thickness = thickness,
        bevel = bevel,
        corner_r = corner_r,
        relief_len = relief_len,
        relief_w = relief_w,
        relief_inset = relief_inset
    );
}

module st_pass_through_cable_jaw_2d(dock_depth = 52.0, cord_d = 4.4, throat_ratio = 0.78) {
    mnt_pass_through_cable_jaw_2d(
        dock_depth = dock_depth,
        cord_d = cord_d,
        throat_ratio = throat_ratio
    );
}

// --- 4. DIY IoT, WLED & NFC Hardware Aliases ---
module st_ntag215_sticker_recess(d = 19.0, depth = 0.55) {
    io_ntag215_recess(d = d, depth = depth);
}

module st_wled_channel_vaulted(len = 48.0, w = 4.2, h_wall = 1.2) {
    io_wled_channel_vaulted(len = len, w = w, h_wall = h_wall);
}

module st_iot_sensor_pocket_vaulted(len = 16.5, w = 3.8, h_wall = 1.2) {
    io_iot_sensor_pocket_vaulted(len = len, w = w, h_wall = h_wall);
}



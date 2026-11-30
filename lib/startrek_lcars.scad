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

module st_click_pawl_rotor_3d(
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
    pawl_color = undef,
    drum_color = undef
) {
    mech_click_pawl_rotor_3d(
        r_inner = r_inner,
        tooth_h = tooth_h,
        pawl_count = pawl_count,
        pawl_h = pawl_h,
        arm_w = arm_w,
        tip_r = tip_r,
        tip_drop = tip_drop,
        axle_r = axle_r,
        total_h = total_h,
        knurl_count = knurl_count,
        pawl_color = pawl_color,
        drum_color = drum_color
    );
}

module st_internal_ratchet_click_pair(
    dial_pos = [0.0, 0.0],
    rotor_pos = [56.0, 0.0],
    sprue_p1 = [38.0, 0.0],
    base_z = 6.2,
    r_inner = 11.5,
    teeth = 12,
    tooth_h = 0.95,
    axle_r = 4.4,
    rotor_h = 7.4,
    ring_color = undef,
    pawl_color = undef,
    drum_color = undef,
    sprue_color = undef
) {
    mech_internal_ratchet_click_pair(
        dial_pos = dial_pos,
        rotor_pos = rotor_pos,
        sprue_p1 = sprue_p1,
        base_z = base_z,
        r_inner = r_inner,
        teeth = teeth,
        tooth_h = tooth_h,
        axle_r = axle_r,
        rotor_h = rotor_h,
        ring_color = ring_color,
        pawl_color = pawl_color,
        drum_color = drum_color,
        sprue_color = sprue_color
    );
}

module st_turret_pedestal_ratchet_mount(
    base_z = 6.2,
    turret_top_z = 19.0,
    r_pitch = 7.8,
    teeth = 16,
    tooth_h = 0.85,
    axle_r = 4.6,
    axle_h = 8.2,
    rotor_r = undef,
    well_inner_r = undef,
    pedestal_color = undef,
    ratchet_color = undef
) {
    mech_turret_pedestal_ratchet_mount(
        base_z = base_z,
        turret_top_z = turret_top_z,
        r_pitch = r_pitch,
        teeth = teeth,
        tooth_h = tooth_h,
        axle_r = axle_r,
        axle_h = axle_h,
        rotor_r = rotor_r,
        well_inner_r = well_inner_r,
        pedestal_color = pedestal_color,
        ratchet_color = ratchet_color
    );
}

module st_tslot_throttle_slot_cutter(slot_len = 76.0, track_x = 0.0, track_y = -10.0, base_h = 6.2, throat_w = 8.4) {
    mech_tslot_throttle_slot_cutter(slot_len = slot_len, track_x = track_x, track_y = track_y, base_h = base_h, throat_w = throat_w);
}

module st_tslot_throttle_detents(stops = 7, pitch = 9.0, track_x = 0.0, track_y = -10.0, base_h = 6.2, throat_w = 8.4, tooth_color = undef) {
    mech_tslot_throttle_detents(stops = stops, pitch = pitch, track_x = track_x, track_y = track_y, base_h = base_h, throat_w = throat_w, tooth_color = tooth_color);
}

module st_tslot_tuning_fork_knob_3d(base_h = 6.2, throat_w = 8.4, shoe_len = 16.0, handle_w = 16.0, handle_d = 20.0, handle_h = 3.2, shoe_color = undef, handle_color = undef) {
    mech_tslot_tuning_fork_knob_3d(base_h = base_h, throat_w = throat_w, shoe_len = shoe_len, handle_w = handle_w, handle_d = handle_d, handle_h = handle_h, shoe_color = shoe_color, handle_color = handle_color);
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

// --- 5. Traveling Sinusoidal Wave-Cam & Circular Harmonic Wave Aliases ---
function st_wave_cam_z(dx, lift_h = 12.0, wavelength = 17.4, decay = 0.48, floor_ratio = 0.12) =
    mech_wave_cam_z(dx = dx, lift_h = lift_h, wavelength = wavelength, decay = decay, floor_ratio = floor_ratio);

function st_circular_wave_z(angle_deg, lift_h = 10.0, lobes = 3, phase_deg = 270.0) =
    mech_circular_wave_z(angle_deg = angle_deg, lift_h = lift_h, lobes = lobes, phase_deg = phase_deg);

module st_pinion_gear_2d(r_pitch = 17.5, teeth = 18, tooth_h = 1.35) {
    mech_pinion_gear_2d(r_pitch = r_pitch, teeth = teeth, tooth_h = tooth_h);
}

module st_wave_tunnel_cutout_3d(
    tunnel_w = 14.4,
    lift_h = 13.5,
    clear_h = 3.2,
    span_t = 8.0,
    front_open = false,
    front_reach = 26.0
) {
    mech_wave_tunnel_cutout_3d(
        tunnel_w = tunnel_w,
        lift_h = lift_h,
        clear_h = clear_h,
        span_t = span_t,
        front_open = front_open,
        front_reach = front_reach
    );
}

module st_wave_cam_rails_mount(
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
    rail_color = ST_LCARS_GOLD
) {
    mech_wave_cam_rails_mount(
        track_len = track_len,
        track_y = track_y,
        base_z = base_z,
        bar_d = bar_d,
        rail_w = rail_w,
        rail_h = rail_h,
        overhang = overhang,
        pinion_window_w = pinion_window_w,
        bay_count = bay_count,
        bay_pitch = bay_pitch,
        detent_r = detent_r,
        rail_color = rail_color
    );
}

module st_wave_cam_rack_bar(
    bar_len = 104.0,
    bar_d = 11.0,
    runner_h = 2.6,
    lift_h = 13.5,
    wavelength = 17.4,
    rack_pitch = 6.108,
    rack_teeth = 15,
    ridge_w = 6.2,
    steps = 96,
    body_color = ST_HULL_DARK,
    wave_color = ST_LCARS_GOLD,
    crest_color = ST_CMD_RED,
    swell_color = ST_LCARS_AMBER
) {
    mech_wave_cam_rack_bar(
        bar_len = bar_len,
        bar_d = bar_d,
        runner_h = runner_h,
        lift_h = lift_h,
        wavelength = wavelength,
        rack_pitch = rack_pitch,
        rack_teeth = rack_teeth,
        ridge_w = ridge_w,
        steps = steps,
        body_color = body_color,
        wave_color = wave_color,
        crest_color = crest_color,
        swell_color = swell_color
    );
}

module st_rotary_wave_pinion_knob(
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
    body_color = ST_STAR_SILVER,
    pointer_color = ST_CMD_RED,
    nub_color = ST_LCARS_AMBER
) {
    mech_rotary_wave_pinion_knob(
        wheel_r = wheel_r,
        pinion_teeth = pinion_teeth,
        pinion_h = pinion_h,
        tooth_h_pinion = tooth_h_pinion,
        hub_r1 = hub_r1,
        hub_r2 = hub_r2,
        hub_h = hub_h,
        r_pitch = r_pitch,
        tooth_h = tooth_h,
        h_ratchet = h_ratchet,
        axle_r = axle_r,
        axle_clear = axle_clear,
        angles = angles,
        body_color = body_color,
        pointer_color = pointer_color,
        nub_color = nub_color
    );
}

module st_circular_wave_track_3d(
    r_in = 9.4,
    r_out = 20.2,
    base_z = 5.6,
    low_h = 1.2,
    lift_h = 10.0,
    lobes = 3,
    phase_deg = 270.0,
    step_deg = 6,
    track_color = ST_LCARS_AMBER,
    crest_color = undef
) {
    mech_circular_wave_track_3d(
        r_in = r_in,
        r_out = r_out,
        base_z = base_z,
        low_h = low_h,
        lift_h = lift_h,
        lobes = lobes,
        phase_deg = phase_deg,
        step_deg = step_deg,
        track_color = track_color,
        crest_color = crest_color
    );
}

module st_circular_wave_chamber_cutter(
    r_chamber = 20.6,
    r_axle_bore = 6.25,
    lift_h = 10.0,
    clear_margin = 2.0
) {
    mech_circular_wave_chamber_cutter(
        r_chamber = r_chamber,
        r_axle_bore = r_axle_bore,
        lift_h = lift_h,
        clear_margin = clear_margin
    );
}




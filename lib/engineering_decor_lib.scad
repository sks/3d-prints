// ============================================================================
// Star Trek Main Engineering & Sci-Fi Room Decor Library (engineering_decor_lib.scad)
// ============================================================================
// Backward-compatible facade re-exporting `lib/domains/std_domains.scad`,
// `lib/startrek_lcars.scad`, and `lib/themes/scifi_bulkhead_motifs.scad` under
// legacy `er_*` / `st_*` module aliases so all existing models compile cleanly.
//
// For new models, prefer importing bounded domain headers directly:
//   include <domains/std_domains.scad>
// ============================================================================

include <startrek_lcars.scad>
include <themes/scifi_bulkhead_motifs.scad>
include <themes/seasonal_essence_dioramas.scad>

// Convenience 2D pill & chamfered-rectangle aliases
module st_pill_2d(w, h) {
    dom_pill_2d(w = w, h = h);
}

module st_chamfer_rect_2d(w, h, c = 4.0) {
    dom_chamfer_rect_2d(w = w, h = h, c = c);
}

// --- Wall-Mounting, LED, Cherry MX & Cable Hardware Facade Aliases ---
module er_command_strip_recess(w = 17.0, l = 50.0, depth = 1.0) {
    mnt_command_strip_recess(w = w, l = l, depth = depth);
}

module er_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0) {
    mnt_keyhole_thru(
        plate_h = plate_h,
        total_h = total_h,
        head_d = head_d,
        shaft_d = shaft_d,
        slot_len = slot_len
    );
}

module er_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0) {
    io_led_strip_channel(len = len, strip_w = strip_w, depth = depth);
}

module er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = undef) {
    io_cherry_mx_socket(z_start = z_start, depth = depth, plate_z = plate_z);
}

module er_cherry_mx_keycap(w = 17.4, d = 17.4, h = 7.6) {
    io_cherry_mx_keycap(w = w, d = d, h = h);
}

module er_cable_omega_cutout_2d(bore_d = 6.8, throat_w = 4.8, flare_w = 7.6, throat_h = 3.2) {
    mnt_cable_omega_cutout_2d(
        bore_d = bore_d,
        throat_w = throat_w,
        flare_w = flare_w,
        throat_h = throat_h
    );
}

module st_spring_finger_2d(len = 14.0, depth = 2.4, wall = 1.6) {
    mech_spring_finger_2d(len = len, depth = depth, wall = wall);
}

module er_dovetail_tab_2d(neck_w = 8.0, tip_w = 11.5, head_w = undef, len = 6.0, clearance = 0.0) {
    mech_dovetail_tab_2d(
        neck_w = neck_w,
        tip_w = tip_w,
        head_w = head_w,
        len = len,
        clearance = clearance
    );
}

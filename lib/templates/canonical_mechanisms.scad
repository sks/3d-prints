// Canonical compliant library module implementations used by audit_and_fix_mechanisms.py (--fix)

module st_click_pawl_2d(arm_len = 12, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.8) {
    bw     = max(1.15, min(1.45, arm_w * 0.82));
    x_beam = max(2.4, arm_len - 1.30);
    x_top  = max(2.0, arm_len - 1.85);
    x_root = max(1.2, arm_len - 3.20);
    y_top  = max(3.3, min(4.1, arm_len * 0.36));
    y_tip  = -sign(tip_drop) * min(0.6, abs(tip_drop) * 0.30);
    union() {
        // 1. Inner anchor root connecting [1.2, 0] (for x=0 wall mounts) to [x_root, y_top] (for rotor hub discs)
        hull() {
            translate([1.2, 0])
                circle(d = bw + 0.35, $fn = 16);
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.30, $fn = 16);
        }
        hull() {
            translate([x_root, y_top * 0.65])
                circle(d = bw + 0.30, $fn = 16);
            translate([x_root + 0.3, y_top])
                circle(d = bw + 0.15, $fn = 16);
        }
        // 2. Outer shoulder stepping outside the solid rotor hub perimeter at y = y_top (strictly < r_tooth_peak)
        hull() {
            translate([x_root + 0.3, y_top])
                circle(d = bw + 0.15, $fn = 16);
            translate([x_top, y_top - 0.2])
                circle(d = bw, $fn = 16);
        }
        // 3. Tangential cantilever flexure beam (runs outside the rotor hub with open radial air gap behind it!)
        hull() {
            translate([x_top, y_top - 0.2])
                circle(d = bw, $fn = 16);
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
        }
        // 4. Radial detent tooth nub at the free end of the tangential beam
        hull() {
            translate([x_beam, y_tip])
                circle(d = bw, $fn = 16);
            translate([arm_len, y_tip])
                circle(r = tip_r, $fn = 20);
        }
    }
}

module st_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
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

module st_rotary_axle_post(base_z = 0, post_r = 4.8, post_h = 8.0, flange_r = 7.2, flange_h = 2.4) {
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
            // Compliant split-fork slot with 45-deg self-supporting V-root so prongs flex inward on snap-assembly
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

module st_rotary_ratchet_socket(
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
    // Top 45-deg snap-barb catch shoulder so st_rotary_axle_post locks in place!
    if (total_h > h_ratchet + cone_h + 0.6) {
        translate([0, 0, snap_z])
            cylinder(h = total_h - snap_z + 0.5, r1 = r_bore, r2 = r_bore + 0.65, $fn = 36);
    }
    // Compliant flexure relief slits 1.45 mm behind each detent nub (with 45-deg self-supporting roof!)
    for (a = angles)
        rotate([0, 0, a])
            translate([r_sock + 1.45, 0, -0.2])
                hull() {
                    linear_extrude(height = h_ratchet + 0.2)
                        st_lcars_pill_2d(1.3, 8.2);
                    translate([0, 0, h_ratchet + 0.9])
                        linear_extrude(height = 0.1)
                            st_lcars_pill_2d(0.4, 6.4);
                }
}

module er_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0) {
    h_eff      = (total_h != undef) ? total_h : plate_h;
    lip_h      = 1.4;
    undercut_h = min(3.6, max(2.4, h_eff - 2.0));
    apex_h     = min(5.6, max(3.3, h_eff - 1.0));
    uc_w       = head_d + 0.4;
    union() {
        // 1. Lower circular screw-head entry pocket (at y = 0) with 45-deg self-supporting conical roof
        down(eps)
            cylinder(h = undercut_h + eps, d = head_d, $fn = 28);
        up(undercut_h - eps)
            cylinder(h = (apex_h - undercut_h) + eps, d1 = head_d, d2 = 2.4, $fn = 28);

        // 2. Narrow rear shaft slot through the Z=0..lip_h retaining wall (y = 0 .. +slot_len)
        down(eps)
            hull() {
                cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
                back(slot_len)
                    cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
            }

        // 3. Straight-bridged rectangular screw-head undercut track (z = lip_h .. undercut_h)
        // + 45-deg gabled ceiling (eliminates curved mid-air perimeters so slicers bridge straight across X!)
        translate([0, slot_len * 0.5 + shaft_d * 0.15, lip_h])
            rotate([90, 0, 180])
                linear_extrude(height = slot_len + shaft_d * 0.5, center = true, convexity = 4)
                    polygon([
                        [-uc_w * 0.5, 0.0],
                        [-uc_w * 0.5, undercut_h - lip_h],
                        [ -1.2,       apex_h - lip_h],
                        [  1.2,       apex_h - lip_h],
                        [ uc_w * 0.5, undercut_h - lip_h],
                        [ uc_w * 0.5, 0.0]
                    ]);
    }
}

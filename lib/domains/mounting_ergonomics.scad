// ============================================================================
// Domain Mounting, Magnetic Docks & Everyday Ergonomics
// (lib/domains/mounting_ergonomics.scad)
// ============================================================================
// Support-free wall/desk mounting cutters, septum-checked magnet pockets,
// MagSafe docks, compliant cable jaws, and everyday object cradles:
//   - Straight-bridged T-slot wall keyholes (`mnt_keyhole_thru`) & Command strips
//   - 45-deg vaulted neodymium magnet pockets with compile-time septum assertions
//   - BOSL2 attachable Apple MagSafe puck & cord recess (`mnt_magsafe_puck_recess`)
//   - Open-throat Omega & pass-through compliant cable jaws
//   - Eyeglass nose-bridge saddles, pen silos, hex-bit racks, battery & card bays
// ============================================================================

include <electronics_io.scad>

// ============================================================================
// 1. WALL KEYHOLES, 3M COMMAND STRIPS & SEPTUM-SAFE MAGNET POCKETS
// ============================================================================

//! @component mnt_keyhole_thru
//! @domain Mounting & Ergonomics
//! @summary Blind rear wall-screw keyhole on Z=0 with a straight-bridged rectangular T-slot (`z=1.4..3.6 mm`) and 45-deg gabled ceiling (`0.0 mm²` mid-air arc stringing).
//! @snippet_z0 translate([0, 28, 0]) mnt_keyhole_thru(plate_h = 8.0, head_d = 8.8, shaft_d = 4.6);
//! @snippet_bosl2 translate([0, 28, 0]) mnt_keyhole_thru(plate_h = 8.0);
module mnt_keyhole_thru(plate_h = 8.0, total_h = undef, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0) {
    h_eff      = (total_h != undef) ? total_h : plate_h;
    lip_h      = 1.4;
    undercut_h = min(3.6, max(2.4, h_eff - 2.0));
    apex_h     = min(5.6, max(3.3, h_eff - 1.0));
    uc_w       = head_d + 0.4;
    union() {
        down(eps)
            cylinder(h = undercut_h + eps * 2, d = head_d, $fn = 28);
        up(undercut_h)
            cylinder(h = (apex_h - undercut_h), d1 = head_d, d2 = 2.4, $fn = 28);

        down(eps) {
            cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
            translate([-shaft_d * 0.5, 0.0, 0.0])
                cube([shaft_d, slot_len, lip_h + 0.2]);
            back(slot_len)
                cylinder(h = lip_h + 0.2, d = shaft_d, $fn = 24);
        }

        translate([0, slot_len * 0.5 + shaft_d * 0.15, lip_h])
            rotate([90, 0, 180])
                linear_extrude(height = slot_len + shaft_d * 0.5, center = true, convexity = 4)
                    polygon([
                        [-uc_w * 0.5, 0.0],
                        [-uc_w * 0.5, undercut_h - lip_h],
                        [ -1.2,       (apex_h - lip_h) + 0.04],
                        [  1.2,       (apex_h - lip_h) + 0.04],
                        [ uc_w * 0.5, undercut_h - lip_h],
                        [ uc_w * 0.5, 0.0]
                    ]);
    }
}

//! @component mnt_command_strip_recess
//! @domain Mounting & Ergonomics
//! @summary Renter-friendly 3M Command-Strip shallow underside recess on Z=0 (`17 x 50 x 1.0 mm`).
//! @snippet_z0 for (sx = [-36, 36]) translate([sx, 0, 0]) mnt_command_strip_recess();
//! @snippet_bosl2 mnt_command_strip_recess(w = 17.0, l = 50.0, depth = 1.0);
module mnt_command_strip_recess(w = 17.0, l = 50.0, depth = 1.0) {
    down(eps)
        linear_extrude(height = depth + eps)
            dom_rounded_rect_2d(w, l, 2.5);
}

//! @component mnt_mag_pocket_bottom
//! @domain Mounting & Ergonomics
//! @summary Underside press-fit neodymium magnet pocket on Z=0 with 45-deg conical roof and optional compile-time `floor_z` septum guard (`>= 5.8 mm` for 8x3 mm).
//! @snippet_z0 mnt_mag_pocket_bottom(d = 8.28, h = 3.2, floor_z = 6.0);
//! @snippet_bosl2 mnt_mag_pocket_bottom(d = vit_val("mag_8x3", "recommended"), h = 3.2, floor_z = base_h);
module mnt_mag_pocket_bottom(d = 8.28, h = 3.2, floor_z = undef) {
    min_sep = vit_min_septum_z(d);
    if (!is_undef(floor_z)) {
        assert(
            floor_z >= min_sep,
            str("floor_z (", floor_z, " mm) above magnet pocket (d=", d, " mm) must be >= ", min_sep, " mm to preserve >=0.60 mm solid septum")
        );
    }
    r = st_poly_r(d * 0.5, 32);
    r_top = min(1.5, r * 0.36);
    union() {
        down(eps)
            cylinder(h = h, r = r, $fn = 32);
        up(h - 2 * eps)
            cylinder(h = (r - r_top) * 0.72, r1 = r, r2 = r_top, $fn = 32);
    }
}

module mnt_mag_pocket_top(z_top, d = 8.28, h = 3.2) {
    r = st_poly_r(d * 0.5, 32);
    up(z_top - h)
        cylinder(h = h + eps * 2, r = r, $fn = 32);
}

module mnt_mag_pocket_side_y(d = 8.28, depth = 3.2) {
    rotate([-90, 0, 0])
        down(eps)
            linear_extrude(height = depth + eps * 2)
                zrot(180)
                    teardrop2d(d = d, ang = 45, $fn = 28);
}

//! @component mnt_magsafe_puck_recess
//! @domain Mounting & Ergonomics
//! @summary BOSL2 attachable Apple MagSafe charger puck recess (`56.4 x 4.2 mm`) with integrated `6.5 mm` cord strain-relief exit groove.
//! @snippet_z0 rotate([90 - 62, 0, 0]) mnt_magsafe_puck_recess(puck_d = 56.4, depth = 4.2);
//! @snippet_bosl2 attach(FRONT, TOP, inside=true) mnt_magsafe_puck_recess(puck_d = 56.4);
module mnt_magsafe_puck_recess(
    puck_d = 56.4,
    depth = 4.2,
    cord_w = 6.5,
    cord_len = 42.0,
    anchor = TOP,
    spin = 0,
    orient = UP
) {
    vit_assert_range(puck_d, "magsafe_puck", "puck_d");
    attachable(anchor, spin, orient, d = puck_d, l = depth) {
        down(depth * 0.5)
            union() {
                fdm_poly_cylinder(h = depth + 0.4, d = puck_d, n = 64);
                fwd(puck_d * 0.5 + cord_len * 0.35)
                    linear_extrude(height = depth + 0.4)
                        dom_pill_2d(cord_w, cord_len);
            }
        children();
    }
}

// ============================================================================
// 2. OPEN-THROAT CABLE JAWS & EVERYDAY ERGONOMIC CRADLES / SILOS
// ============================================================================

//! @component mnt_pass_through_cable_jaw_2d
//! @domain Mounting & Ergonomics
//! @summary 2D front-to-back pass-through cable parking jaw with narrowed `0.78*d` snap throat and flanking flexure relief slits.
//! @snippet_z0 linear_extrude(height = 12.0) mnt_pass_through_cable_jaw_2d(dock_depth = 52.0, cord_d = 4.4);
//! @snippet_bosl2 linear_extrude(height = 12.0) mnt_cable_omega_cutout_2d(bore_d = 6.8);
module mnt_pass_through_cable_jaw_2d(dock_depth = 52.0, cord_d = 4.4, throat_ratio = 0.78) {
    union() {
        translate([0, -dock_depth * 0.28])
            square([cord_d * throat_ratio, dock_depth * 0.56], center = true);
        translate([0, -1.0])
            circle(d = cord_d + 0.4, $fn = 28);
        translate([0, dock_depth * 0.26])
            square([cord_d + 0.2, dock_depth * 0.56], center = true);
        for (sx = [-1, 1])
            translate([sx * (cord_d * (throat_ratio + 0.02)), -dock_depth * 0.17])
                dom_pill_2d(1.3, 15.0);
    }
}

module mnt_cable_omega_cutout_2d(bore_d = 6.8, throat_w = 4.8, flare_w = 7.6, throat_h = 3.2) {
    y1 = bore_d * 0.32 + throat_h * 0.35 - 0.2;
    y2 = bore_d * 0.32 + throat_h * 0.85 + 0.3;
    union() {
        circle(d = bore_d, $fn = 28);
        translate([0, bore_d * 0.32])
            square([throat_w, throat_h], center = true);
        _polygon([
            [-throat_w * 0.5, y1],
            [ throat_w * 0.5, y1],
            [ flare_w * 0.5,  y2],
            [-flare_w * 0.5,  y2]
        ]);
    }
}

//! @component mnt_pen_silo_bore
//! @domain Mounting & Ergonomics
//! @summary Calibrated pen, marker, and hobby-knife vertical silo bore (`11..15 mm`) with flared top entry chamfer and septum-safe floor elevation.
//! @snippet_z0 translate([31, 6, 0]) mnt_pen_silo_bore(z_floor = 6.2, z_top = 46.0, bore_d = 13.5);
//! @snippet_bosl2 mnt_pen_silo_bore(z_floor = 6.2, z_top = 46.0, bore_d = vit_val("pen_silo", "recommended"));
module mnt_pen_silo_bore(z_floor = 6.2, z_top = 46.0, bore_d = 13.5, mouth_chamfer = 1.2) {
    vit_assert_range(bore_d, "pen_silo", "bore_d");
    assert(z_top > z_floor + 4.0, "z_top must exceed z_floor + 4.0 mm");
    h_bore = z_top - z_floor;
    up(z_floor) {
        fdm_poly_cylinder(h = h_bore + 1.0, d = bore_d, n = 48);
        if (mouth_chamfer > 0)
            up(h_bore - mouth_chamfer)
                cylinder(
                    h = mouth_chamfer + 0.5,
                    d1 = bore_d,
                    d2 = bore_d + mouth_chamfer * 1.8,
                    $fn = 48
                );
    }
}

//! @component mnt_eyeglass_nose_saddle
//! @domain Mounting & Ergonomics
//! @summary Contoured eyeglass / sunglass nose-pad bridge saddle (`mnt_eyeglass_nose_saddle` + `mnt_eyeglass_nose_saddle_notch`) for scratch-free frame resting.
//! @snippet_z0 mnt_eyeglass_nose_saddle(w = 34.0, d = 16.0, h = 14.0, base_z = 6.2);
//! @snippet_bosl2 mnt_eyeglass_nose_saddle(w = 34.0, d = 16.0, h = 14.0, base_z = 6.2);
module mnt_eyeglass_nose_saddle(w = 34.0, d = 16.0, h = 14.0, base_z = 6.2, corner_r = 5.0) {
    up(base_z - 0.2)
        linear_extrude(height = h + 0.2, convexity = 6)
            dom_rounded_rect_2d(w, d, corner_r);
}

module mnt_eyeglass_nose_saddle_notch(w = 34.0, h_center_z = 21.0, notch_r = 7.5) {
    up(h_center_z)
        rotate([0, 90, 0])
            cylinder(h = w + 4.0, r = notch_r, center = true, $fn = 40);
}

//! @component mnt_hex_bit_rack_mask
//! @domain Mounting & Ergonomics
//! @summary Grid cutter of 1/4-inch (`6.60 mm` AF) hex screwdriver bit sockets with flared lead-in chamfers.
//! @snippet_z0 mnt_hex_bit_rack_mask(cols = 6, rows = 1, pitch = 9.5, z_top = 14.0, depth = 10.5);
//! @snippet_bosl2 mnt_hex_bit_rack_mask(cols = 4, rows = 2, pitch = 9.5, z_top = 14.0);
module mnt_hex_bit_rack_mask(
    cols = 4,
    rows = 1,
    pitch = 9.5,
    z_top = 14.0,
    depth = 10.5,
    bit_af = 6.60
) {
    vit_assert_range(bit_af, "hex_bit_quarter", "bit_af");
    for (r = [0 : rows - 1])
        for (c = [0 : cols - 1]) {
            bx = (c - (cols - 1) * 0.5) * pitch;
            by = (r - (rows - 1) * 0.5) * pitch;
            translate([bx, by, z_top - depth]) {
                linear_extrude(height = depth + 0.5)
                    dom_hex_2d(bit_af);
                hull() {
                    up(depth - 0.8)
                        linear_extrude(height = 0.1)
                            dom_hex_2d(bit_af);
                    up(depth + 0.2)
                        linear_extrude(height = 0.1)
                            dom_hex_2d(bit_af + 1.0);
                }
            }
        }
}

//! @component mnt_battery_silo_bank_mask
//! @domain Mounting & Ergonomics
//! @summary Calibrated AA / AAA / 18650 cylindrical battery silo array cutter using sourced IEC cell tolerances.
//! @snippet_z0 mnt_battery_silo_bank_mask(cell = "battery_aa", cols = 4, rows = 1, z_top = 24.0, depth = 18.0);
//! @snippet_bosl2 mnt_battery_silo_bank_mask(cell = "battery_aaa", cols = 4, rows = 2, z_top = 20.0, depth = 14.0);
module mnt_battery_silo_bank_mask(
    cell = "battery_aa",
    cols = 2,
    rows = 1,
    pitch = undef,
    z_top = 24.0,
    depth = 18.0,
    bore_d = undef
) {
    d_eff = is_undef(bore_d) ? vit_val(cell, "recommended") : bore_d;
    vit_assert_range(d_eff, cell, "bore_d");
    p_eff = is_undef(pitch) ? (d_eff + 3.0) : pitch;
    for (r = [0 : rows - 1])
        for (c = [0 : cols - 1]) {
            bx = (c - (cols - 1) * 0.5) * p_eff;
            by = (r - (rows - 1) * 0.5) * p_eff;
            translate([bx, by, z_top - depth]) {
                fdm_poly_cylinder(h = depth + 0.6, d = d_eff, n = 40);
                up(depth - 0.8)
                    cylinder(h = 1.2, d1 = d_eff, d2 = d_eff + 1.4, $fn = 40);
            }
        }
}

module mnt_card_bay_mask(
    card_w = 55.2,
    card_l = 86.8,
    stack_h = 12.0,
    z_floor = 5.8,
    thumb_notch_r = 11.0
) {
    vit_assert_range(card_w, "iso_id1_card", "card_w");
    up(z_floor) {
        linear_extrude(height = stack_h + 1.0, convexity = 4)
            dom_rounded_rect_2d(card_w, card_l, 3.2);
        if (thumb_notch_r > 0)
            fwd(card_l * 0.5)
                cylinder(h = stack_h + 1.0, r = thumb_notch_r, $fn = 36);
    }
}

//! @component mnt_tealight_airgap_cradle_3d
//! @domain Mounting & Ergonomics
//! @summary Fire-safe convective air-gapped IKEA GLIMMA / Dollar Store 38mm tealight & diya cradle with 8 radial thermal stand-off fin ribs, bottom air-intake vents, and low-profile open-top retaining crown.
//! @snippet_z0 mnt_tealight_airgap_cradle_3d(bore_d = 39.2, z_floor = 7.4, wall_h = 7.4, airgap_h = 1.4);
//! @snippet_bosl2 mnt_tealight_airgap_cradle_3d(bore_d = vit_val("tealight_candle", "recommended"), z_floor = 7.4);
module mnt_tealight_airgap_cradle_3d(
    bore_d = 39.2,
    z_floor = 7.4,
    wall_t = 1.85,
    wall_h = 7.4,
    airgap_h = 1.4,
    vent_count = 8,
    rib_w = 1.6,
    cup_color = undef,
    rib_color = undef
) {
    vit_assert_range(bore_d, "tealight_candle", "tealight_bore_d");
    assert(wall_h <= 9.5, "Tealight retaining wall_h above stand-off ribs must stay <= 9.5 mm so the 15.5 mm cup rim & flame sit clear of plastic");
    assert(airgap_h >= 1.0, "Tealight bottom convective airgap_h must be >= 1.0 mm to prevent conductive PLA softening");
    c_cup = is_undef(cup_color) ? dom_token("danger", CLR_CRIMSON) : cup_color;
    c_rib = is_undef(rib_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : rib_color;
    r_in  = bore_d * 0.5;
    r_out = r_in + wall_t;

    // 1. Ventilated low-profile retaining crown with 8 convective air-intake clefts & opposing finger-pinch slots
    fdm_color(c_cup)
        up(z_floor - 0.2)
            difference() {
                cylinder(h = airgap_h + wall_h + 0.2, r1 = r_out + 0.4, r2 = r_out, $fn = 64);
                up(0.2)
                    cylinder(h = airgap_h + wall_h + 1.0, r = r_in, $fn = 64);
                // Radial bottom-reaching convective air-intake & cooling vents
                for (vi = [0 : vent_count - 1])
                    rotate([0, 0, vi * 360 / vent_count + 180 / vent_count])
                        translate([r_in, 0, 0.2 + (airgap_h + wall_h + 1.0) * 0.5])
                            cube([wall_t * 3.0, (vi % (vent_count / 2) == 0) ? 7.6 : 3.8, airgap_h + wall_h + 1.2], center = true);
            }

    // 2. Radial thermal stand-off fin ribs elevating the aluminum cup above a 1.4 mm convective air cushion
    fdm_color(c_rib)
        up(z_floor - 0.2)
            linear_extrude(height = airgap_h + 0.2, convexity = 6)
                for (vi = [0 : vent_count - 1])
                    rotate([0, 0, vi * 360 / vent_count])
                        translate([(r_in + 6.8) * 0.5, 0])
                            dom_rounded_rect_2d(r_in - 7.2, rib_w, 0.6);
}

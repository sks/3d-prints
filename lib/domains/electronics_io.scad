// ============================================================================
// Domain Electronics, Controls, Displays & Maker I/O (lib/domains/electronics_io.scad)
// ============================================================================
// Synchronized mount/bezel + negative mask modules for off-the-shelf maker
// electronics, mechanical switches, displays, connectors, and WLED lighting:
//   - Cherry MX 1u switches, 360-deg supported matrices, vaulted wire tunnels & keycaps
//   - 0.96" SSD1306 I2C OLED bezels & cutouts (BOSL2 attachable + planar)
//   - Alps EC11 rotary encoders, USB-C vaulted ports & ESP32 M2.5 standoffs
//   - 12.4 mm WS2812B/COB WLED channels, 0.8 mm PLA diffusers & NTAG215 NFC recesses
//   - Calibrated Full-Size SD + MicroSD card slot banks
// ============================================================================

include <mechanisms.scad>

// ============================================================================
// 1. CHERRY MX MECHANICAL SWITCHES, CLUSTERS, WIRE TUNNELS & KEYCAPS
// ============================================================================

//! @component io_cherry_mx_socket
//! @domain Electronics & I/O
//! @summary Precision 14.05 x 14.05 mm Cherry MX switch cutout with 1.5 mm top snap-latch rim and 45-deg self-supporting under-plate chamber.
//! @snippet_z0 difference() { cube([20, 20, 16]); translate([10, 10, 0]) io_cherry_mx_socket(z_start=3.6, plate_z=16.0); }
//! @snippet_bosl2 attach(TOP, TOP, inside=true) io_cherry_mx_socket_attachable(depth=12.4);
module io_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = undef) {
    z_top = (plate_z != undef) ? plate_z : (z_start + depth);
    latch_h = 1.5;
    undercut_top = z_top - latch_h;
    undercut_bot = max(2.4, z_start);
    union() {
        translate([0, 0, undercut_top - 0.2])
            linear_extrude(height = latch_h + 1.5)
                square([14.05, 14.05], center = true);
        if (undercut_top > undercut_bot + 1.2) {
            hull() {
                translate([0, 0, undercut_top + 0.15])
                    linear_extrude(height = 0.1)
                        square([13.95, 13.95], center = true);
                translate([0, 0, undercut_top - 1.15])
                    linear_extrude(height = 0.1)
                        square([14.5, 15.8], center = true);
                translate([0, 0, undercut_bot])
                    linear_extrude(height = 0.1)
                        square([14.5, 15.8], center = true);
            }
        }
    }
}

// BOSL2 attachable() Cherry MX socket mask for angled control decks
module io_cherry_mx_socket_attachable(depth = 12.4, anchor = TOP, spin = 0, orient = UP) {
    attachable(anchor, spin, orient, size = [14.5, 15.8, depth]) {
        down(depth * 0.5)
            io_cherry_mx_socket(z_start = 0.0, depth = depth, plate_z = depth);
        children();
    }
}

//! @component io_vaulted_wire_tunnel
//! @domain Electronics & I/O
//! @summary Self-supporting 45-degree gabled internal wire-routing tunnel along X or Y (`0.0 mm²` steep overhang).
//! @snippet_z0 io_vaulted_wire_tunnel(len = 60.0, w = 5.6, h_rect = 3.2, z_base = 6.2, axis = "x");
//! @snippet_bosl2 io_vaulted_wire_tunnel(len = 60.0, w = 5.6, h_rect = 3.2, z_base = 6.2, axis = "y");
module io_vaulted_wire_tunnel(len = 40.0, w = 5.6, h_rect = 3.2, z_base = 6.2, axis = "x") {
    rot_v = (axis == "y") ? [90, 0, 0] : [90, 0, 90];
    translate([0, 0, z_base])
        rotate(rot_v)
            linear_extrude(height = len, center = true, convexity = 4)
                polygon([
                    [-w * 0.5, 0.0],
                    [-w * 0.5, h_rect],
                    [ 0.0,     h_rect + w * 0.55],
                    [ w * 0.5, h_rect],
                    [ w * 0.5, 0.0]
                ]);
}

//! @component io_cherry_mx_cluster_mount
//! @domain Electronics & I/O
//! @summary Positive 360-deg solid vertical switch-post housing block for a `rows x cols` Cherry MX matrix, paired with `io_cherry_mx_cluster_mask()`.
//! @snippet_z0 difference() { io_cherry_mx_cluster_mount(rows=2, cols=3, pitch=19.05, z_base=6.0, z_top=16.6); io_cherry_mx_cluster_mask(rows=2, cols=3, pitch=19.05, z_start=6.2, z_top=16.6); }
//! @snippet_bosl2 io_cherry_mx_cluster_mount(rows=1, cols=4, pitch=19.05, z_base=5.8, z_top=16.4);
module io_cherry_mx_cluster_mount(
    rows = 1,
    cols = 2,
    pitch = 19.05,
    z_base = 6.0,
    z_top = 16.6,
    margin = 3.2,
    corner_r = 4.0
) {
    assert(rows >= 1 && cols >= 1, "rows and cols must be >= 1");
    assert(z_top >= z_base + 5.0, "z_top must be at least 5.0 mm above z_base for Cherry MX latch support");
    span_w = (cols - 1) * pitch + 14.5 + margin * 2;
    span_d = (rows - 1) * pitch + 15.8 + margin * 2;
    translate([0, 0, z_base - 0.2])
        linear_extrude(height = z_top - z_base + 0.2, convexity = 6)
            dom_rounded_rect_2d(span_w, span_d, corner_r);
}

// Negative socket + 45-deg vaulted X/Y wire-tunnel cutter synchronized with io_cherry_mx_cluster_mount()
module io_cherry_mx_cluster_mask(
    rows = 1,
    cols = 2,
    pitch = 19.05,
    z_start = 6.2,
    z_top = 16.6,
    wire_tunnels = true,
    tunnel_w = 5.6,
    tunnel_h_rect = 3.0
) {
    span_w = (cols - 1) * pitch + 14.5;
    span_d = (rows - 1) * pitch + 15.8;
    union() {
        for (r = [0 : rows - 1])
            for (c = [0 : cols - 1]) {
                sx = (c - (cols - 1) * 0.5) * pitch;
                sy = (r - (rows - 1) * 0.5) * pitch;
                translate([sx, sy, 0])
                    io_cherry_mx_socket(z_start = z_start, plate_z = z_top);
            }
        if (wire_tunnels) {
            if (cols > 1)
                for (r = [0 : rows - 1]) {
                    sy = (r - (rows - 1) * 0.5) * pitch;
                    translate([0, sy, 0])
                        io_vaulted_wire_tunnel(
                            len = span_w - 2.0,
                            w = tunnel_w,
                            h_rect = tunnel_h_rect,
                            z_base = z_start + 0.05,
                            axis = "x"
                        );
                }
            if (rows > 1)
                for (c = [0 : cols - 1]) {
                    sx = (c - (cols - 1) * 0.5) * pitch;
                    translate([sx, 0, 0])
                        io_vaulted_wire_tunnel(
                            len = span_d - 2.0,
                            w = tunnel_w,
                            h_rect = tunnel_h_rect,
                            z_base = z_start + 0.10,
                            axis = "y"
                        );
                }
        }
    }
}

//! @component io_cherry_mx_keycap
//! @domain Electronics & I/O
//! @summary Printable beveled 1u Cherry MX keycap on Z=0 with calibrated d=5.5 mm stem boss, '+' first-layer chamfer, and 45-deg internal dome.
//! @snippet_z0 translate([60, 0, 0]) io_cherry_mx_keycap(w = 17.4, d = 17.4, h = 7.6);
//! @snippet_bosl2 io_cherry_mx_keycap_bank_z0(count = 2, cap_x = 58, sprue_from_x = 38);
module io_cherry_mx_keycap(w = 17.4, d = 17.4, h = 7.6) {
    stem_h = 4.0;
    difference() {
        union() {
            hull() {
                linear_extrude(height = 1.0)
                    dom_rounded_rect_2d(w, d, 2.2);
                translate([0, 0, h - 0.8])
                    linear_extrude(height = 0.8)
                        dom_rounded_rect_2d(w - 2.6, d - 2.6, 2.0);
            }
        }
        difference() {
            hull() {
                translate([0, 0, -eps])
                    linear_extrude(height = 2.2)
                        dom_rounded_rect_2d(w - 2.8, d - 2.8, 1.4);
                translate([0, 0, stem_h + 1.3])
                    linear_extrude(height = 0.2)
                        dom_rounded_rect_2d(6.8, 6.8, 1.2);
            }
            // Calibrated d = 5.5 mm stem boss clears Cherry MX top housing cleanly (+ flared z=0..0.85 mm base foot for >=15 mm^2 bed contact)
            translate([0, 0, -eps]) {
                cylinder(h = stem_h + 1.6, d = 5.5, $fn = 28);
                cylinder(h = 0.85, d1 = 6.2, d2 = 5.5, $fn = 28);
            }
        }
        translate([0, 0, -eps])
            linear_extrude(height = stem_h - 0.3) {
                square([4.22, 1.36], center = true);
                square([1.36, 4.22], center = true);
            }
        // Separate X-arm and Y-arm hulls preserve the true '+' cross roof without convex-hulling into an octagon
        hull() {
            translate([0, 0, stem_h - 0.4])
                linear_extrude(height = 0.1)
                    square([4.22, 1.36], center = true);
            translate([0, 0, stem_h + 0.25])
                linear_extrude(height = 0.1)
                    square([3.2, 0.4], center = true);
        }
        hull() {
            translate([0, 0, stem_h - 0.4])
                linear_extrude(height = 0.1)
                    square([1.36, 4.22], center = true);
            translate([0, 0, stem_h + 0.25])
                linear_extrude(height = 0.1)
                    square([0.4, 3.2], center = true);
        }
        // Full '+' cross lead-in chamfer on Z=0 (separate X & Y hulls so concave '+' quadrants stay solid on Z=0!)
        hull() {
            translate([0, 0, -eps])
                linear_extrude(height = 0.1)
                    square([4.65, 1.80], center = true);
            translate([0, 0, 0.45])
                linear_extrude(height = 0.1)
                    square([4.22, 1.36], center = true);
        }
        hull() {
            translate([0, 0, -eps])
                linear_extrude(height = 0.1)
                    square([1.80, 4.65], center = true);
            translate([0, 0, 0.45])
                linear_extrude(height = 0.1)
                    square([1.36, 4.22], center = true);
        }
    }
}

// Lay out N printable Cherry MX keycaps along Y on Z=0 with optional breakaway sprues
module io_cherry_mx_keycap_bank_z0(
    count = 2,
    cap_x = 56.0,
    start_y = 0.0,
    pitch_y = 21.0,
    w = 17.4,
    d = 17.4,
    h = 7.6,
    sprue_from_x = undef,
    sprue_w = 2.2,
    sprue_h = 0.8,
    cap_colors = undef,
    sprue_color = undef
) {
    c_list = is_undef(cap_colors) ? [dom_token("danger", CLR_SIGNAL_RED)] : cap_colors;
    sp_col = is_undef(sprue_color) ? dom_token("surface", CLR_HULL_DARK) : sprue_color;
    for (i = [0 : count - 1]) {
        cy = start_y - i * pitch_y;
        c_tok = c_list[i % len(c_list)];
        fdm_color(c_tok)
            translate([cap_x, cy, 0])
                io_cherry_mx_keycap(w = w, d = d, h = h);
        if (!is_undef(sprue_from_x)) {
            s_sign = (cap_x >= sprue_from_x) ? -1.0 : 1.0;
            fdm_color(sp_col)
                mech_breakaway_sprue(
                    p1 = [sprue_from_x, cy],
                    p2 = [cap_x + s_sign * (w * 0.5 - 0.8), cy],
                    w = sprue_w,
                    h = sprue_h
                );
        }
    }
}

// ============================================================================
// 2. USB-C PORTS, SSD1306 OLED DISPLAYS, EC11 ENCODERS & ESP32 BOARDS
// ============================================================================

//! @component io_usbc_port_mask
//! @domain Electronics & I/O
//! @summary Self-supporting 45-degree vaulted horizontal USB-C port & overmold clearance mask (BOSL2 attachable).
//! @snippet_z0 translate([0, 50, 10]) io_usbc_port_mask(port_w = 14.0, port_h = 6.5, depth = 12.0);
//! @snippet_bosl2 attach(BACK, CENTER) io_usbc_port_mask(port_w = 14.0, port_h = 6.5, depth = 12.0);
module io_usbc_port_mask(
    port_w = 14.0,
    port_h = 6.5,
    depth = 12.0,
    anchor = CENTER,
    spin = 0,
    orient = UP
) {
    roof_h = port_w * 0.50;
    tot_h  = port_h + roof_h;
    attachable(anchor, spin, orient, size = [port_w, depth, tot_h]) {
        rotate([90, 0, 0])
            linear_extrude(height = depth, center = true, convexity = 4)
                polygon([
                    [-port_w * 0.5, -tot_h * 0.5],
                    [-port_w * 0.5, -tot_h * 0.5 + port_h],
                    [ 0.0,           tot_h * 0.5],
                    [ port_w * 0.5, -tot_h * 0.5 + port_h],
                    [ port_w * 0.5, -tot_h * 0.5]
                ]);
        children();
    }
}

//! @component io_oled_096_bezel
//! @domain Electronics & I/O
//! @summary Synchronized 0.96-inch SSD1306 I2C OLED display bezel frame (`io_oled_096_bezel`) and viewport/PCB cutout (`io_oled_096_mask`), BOSL2 attachable.
//! @snippet_z0 io_oled_096_bezel(wall = 2.4, h = 1.6);
//! @snippet_bosl2 attach(TOP, BOTTOM) io_oled_096_bezel(wall = 2.4, h = 1.6);
module io_oled_096_bezel(
    viewport_w = 26.0,
    viewport_h = 15.0,
    wall = 2.5,
    h = 1.6,
    corner_r = 2.5,
    anchor = BOTTOM,
    spin = 0,
    orient = UP
) {
    ow = viewport_w + wall * 2;
    oh = viewport_h + wall * 2;
    attachable(anchor, spin, orient, size = [ow, oh, h]) {
        down(h * 0.5)
            linear_extrude(height = h, convexity = 4)
                difference() {
                    dom_rounded_rect_2d(ow, oh, corner_r);
                    dom_rounded_rect_2d(viewport_w, viewport_h, max(0.8, corner_r - 1.0));
                }
        children();
    }
}

module io_oled_096_mask(
    viewport_w = 26.0,
    viewport_h = 15.0,
    pcb_w = 28.0,
    pcb_h = 28.2,
    bezel_t = 2.0,
    pcb_depth = 5.5,
    anchor = TOP,
    spin = 0,
    orient = UP
) {
    tot_h = bezel_t + pcb_depth;
    attachable(anchor, spin, orient, size = [pcb_w, pcb_h, tot_h]) {
        union() {
            up(tot_h * 0.5 - bezel_t - 0.2)
                linear_extrude(height = bezel_t + 0.6, convexity = 4)
                    dom_rounded_rect_2d(viewport_w, viewport_h, 1.2);
            down(tot_h * 0.5)
                linear_extrude(height = pcb_depth + 0.2, convexity = 4)
                    dom_rounded_rect_2d(pcb_w, pcb_h, 1.5);
        }
        children();
    }
}

//! @component io_ec11_encoder_mask
//! @domain Electronics & I/O
//! @summary Alps EC11 rotary encoder 7.25 mm threaded bushing bore + under-panel square body pocket (BOSL2 attachable).
//! @snippet_z0 translate([30, 20, 12]) io_ec11_encoder_mask(panel_t = 2.6, body_depth = 7.5);
//! @snippet_bosl2 attach(TOP, TOP, inside=true) io_ec11_encoder_mask(panel_t = 2.6, body_depth = 7.5);
module io_ec11_encoder_mask(
    bushing_d = 7.25,
    panel_t = 2.8,
    body_w = 13.2,
    body_d = 14.6,
    body_depth = 7.5,
    anchor = TOP,
    spin = 0,
    orient = UP
) {
    tot_h = panel_t + body_depth;
    attachable(anchor, spin, orient, size = [body_w, body_d, tot_h]) {
        union() {
            up(tot_h * 0.5 - panel_t - 0.3)
                fdm_poly_cylinder(h = panel_t + 0.8, d = bushing_d);
            if (body_depth > 0)
                down(tot_h * 0.5)
                    linear_extrude(height = body_depth + 0.2, convexity = 4)
                        dom_rounded_rect_2d(body_w, body_d, 1.2);
        }
        children();
    }
}

//! @component io_esp32_standoffs
//! @domain Electronics & I/O
//! @summary 4-post M2.5 PCB standoff array (`48.0 x 25.4 mm` default) with elephant's-foot base chamfers and self-tapping polyhole bores.
//! @snippet_z0 io_esp32_standoffs(base_z = 6.0, h = 5.0, pitch_x = 48.0, pitch_y = 25.4);
//! @snippet_bosl2 io_esp32_standoffs(base_z = 6.0, h = 5.0);
module io_esp32_standoffs(
    base_z = 6.0,
    h = 5.0,
    pitch_x = 48.0,
    pitch_y = 25.4,
    boss_od = 6.2,
    screw = "M2.5"
) {
    tap_d = fdm_metric_clearance_d(screw, "tap");
    for (sx = [-1, 1])
        for (sy = [-1, 1])
            translate([sx * pitch_x * 0.5, sy * pitch_y * 0.5, base_z - 0.2])
                difference() {
                    rotate_extrude($fn = 28)
                        polygon([
                            [0.0, 0.0],
                            [boss_od * 0.5 + 0.8, 0.0],
                            [boss_od * 0.5, 1.0],
                            [boss_od * 0.5, h + 0.2],
                            [0.0, h + 0.2]
                        ]);
                    translate([0, 0, 0.8])
                        fdm_poly_cylinder(h = h + 0.6, d = tap_d);
                }
}

// ============================================================================
// 3. WLED CHANNELS, DIFFUSER LENSES, NFC STICKERS & SD/MICROSD SLOT BANKS
// ============================================================================

//! @component io_led_strip_channel
//! @domain Electronics & I/O
//! @summary 12.4 mm WS2812B / SK6812 / COB addressable LED strip recess cutter (`io_led_strip_channel`) and 48-deg vaulted wire channel (`io_wled_channel_vaulted`).
//! @snippet_z0 io_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0);
//! @snippet_bosl2 io_wled_channel_vaulted(len = 64.0, w = 4.2, h_wall = 1.2);
module io_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0) {
    down(eps)
        linear_extrude(height = depth + eps, convexity = 4)
            dom_rounded_rect_2d(len, strip_w, 1.5);
}

module io_wled_channel_vaulted(len = 48.0, w = 4.2, h_wall = 1.2) {
    h_roof = w * 0.58;
    hull() {
        down(eps)
            linear_extrude(height = h_wall + eps)
                dom_pill_2d(len, w);
        up(h_wall + h_roof)
            linear_extrude(height = 0.1)
                dom_pill_2d(max(1.0, len - w * 0.8), 0.2);
    }
}

module io_iot_sensor_pocket_vaulted(len = 16.5, w = 3.8, h_wall = 1.2) {
    io_wled_channel_vaulted(len = len, w = w, h_wall = h_wall);
}

module io_diffuser_window(len = 96.0, w = 11.8, h = FDM_DIFFUSER_H, corner_r = 1.5) {
    fdm_color(CLR_DIFFUSER_WHITE)
        linear_extrude(height = h, convexity = 4)
            dom_rounded_rect_2d(len, w, corner_r);
}

module io_ntag215_recess(d = 19.0, depth = 0.55) {
    down(eps)
        cylinder(h = depth + eps, d = d, $fn = 36);
}

//! @component io_sd_slot_bank_mask
//! @domain Electronics & I/O
//! @summary Calibrated top-entry Full-Size SD (`25.0 x 2.65 mm`) and MicroSD (`11.8 x 1.65 mm`) memory card slot bank cutter with flared lead-in chamfers.
//! @snippet_z0 translate([0, 22, 0]) io_sd_slot_bank_mask(sd_count = 1, microsd_count = 2, z_top = 18.0);
//! @snippet_bosl2 io_sd_slot_bank_mask(sd_count = 2, microsd_count = 2, z_top = 18.0);
module io_sd_slot_bank_mask(
    sd_count = 1,
    microsd_count = 1,
    pitch_y = 5.2,
    z_top = 18.0,
    sd_depth = 12.0,
    microsd_depth = 8.5
) {
    sd_w  = vit_val("sd_full", "slot_w");
    sd_t  = vit_val("sd_full", "slot_t");
    msd_w = vit_val("microsd", "slot_w");
    msd_t = vit_val("microsd", "slot_t");
    total_rows = sd_count + microsd_count;

    union() {
        for (i = [0 : sd_count - 1]) {
            ry = (i - (total_rows - 1) * 0.5) * pitch_y;
            translate([0, ry, z_top - sd_depth]) {
                linear_extrude(height = sd_depth + 0.5)
                    dom_rounded_rect_2d(sd_w, sd_t, 0.5);
                hull() {
                    translate([0, 0, sd_depth - 0.8])
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(sd_w, sd_t, 0.5);
                    translate([0, 0, sd_depth + 0.2])
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(sd_w + 1.4, sd_t + 1.2, 0.8);
                }
            }
        }
        for (j = [0 : microsd_count - 1]) {
            ry = ((sd_count + j) - (total_rows - 1) * 0.5) * pitch_y;
            translate([0, ry, z_top - microsd_depth]) {
                linear_extrude(height = microsd_depth + 0.5)
                    dom_rounded_rect_2d(msd_w, msd_t, 0.4);
                hull() {
                    translate([0, 0, microsd_depth - 0.7])
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(msd_w, msd_t, 0.4);
                    translate([0, 0, microsd_depth + 0.2])
                        linear_extrude(height = 0.1)
                            dom_rounded_rect_2d(msd_w + 1.2, msd_t + 1.0, 0.6);
                }
            }
        }
    }
}

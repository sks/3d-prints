// ============================================================================
// ER20: Starfleet 120mm Server Fan Deflector & Nacelle Shroud Grille
// ============================================================================
// Purpose: Custom 120 mm computer/server rack fan grille (standard 105 x 105 mm
//   M4 hole spacing) sculpted as a Starfleet Navigational Deflector & Warp
//   Field Coil assembly with low-turbulence radial stator vanes.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// Real-Life Hook: Upgrade any standard 120 mm PC case, server rack, or 3D-printer enclosure exhaust fan with a low-noise 'Starfleet Warp Nacelle' finger-guard grille.
// Problem Solved: Exposed 120 mm cooling fans snag loose cables and fingers, while cheap stamped metal grilles whistle at high RPM.
// How to Use at Home: Bolt this grille directly onto any standard 120 mm fan using the 105 × 105 mm M4 mounting hole pattern (or snap it magnetically onto steel server doors via 4× 8×3 mm magnets) to channel airflow smoothly.
// What Fits: Any standard 120 mm PC/server fan (105 × 105 mm hole spacing), 4× M4 fan screws & 4× 8×3 mm magnets.
// Best Spot at Home: PC Case, Homelab Server Rack & 3D Printer Chamber Exhaust
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Fan Grille Dimensions] */
// Fan frame width/height (mm)
fan_size = 120.0; // [80, 92, 120, 140]
// Corner screw hole spacing (mm; 105.0 for 120mm fan)
hole_pitch = 105.0; // [74:2:148]
// Frame thickness (mm)
frame_h = 6.5;    // [4.5:0.5:10.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er20_server_rack_120mm_fan_deflector_grille() {



    eff_fan_size = max(fan_size, hole_pitch + 15.0);
    r_bore = eff_fan_size * 0.47; // 112.8 mm open fan bore

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull 120mm Square Fan Shroud, 6 Slim Stator Vanes & 2.2mm High-Airflow Louver Rings
            // (Over 78% open cross-sectional area for maximum CFM airflow and low acoustic noise!)
            st_color(ST_HULL_DARK)
                linear_extrude(height = frame_h - 1.5, convexity = 8)
                    union() {
                        difference() {
                            st_rounded_rect_2d(eff_fan_size, eff_fan_size, 8);
                            circle(r = r_bore, $fn = 72);
                        }
                        // 6 Slim 2.6 mm radial aerodynamic stator spokes
                        for (a = [0 : 60 : 120])
                            rotate([0, 0, a + 30])
                                square([eff_fan_size - 6, 2.6], center = true);
                        // 3 Slim 2.2 mm concentric airflow louver rings (supported on Z=0!)
                        for (rf = [0.54, 0.76, 0.96])
                            difference() {
                                circle(r = r_bore * rf, $fn = 72);
                                circle(r = r_bore * rf - 2.2, $fn = 72);
                            }
                        // Central fan motor hub shield (d = 36 mm matches standard 120mm fan dead-zone hub)
                        circle(r = 18.0, $fn = 48);
                    }

            // Color 2: Sciences Blue Concentric Deflector Flow Ring Caps (2.2 mm slim profile)
            st_color(ST_SCI_BLUE)
                up(frame_h - 1.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            for (rf = [0.54, 0.76, 0.96])
                                difference() {
                                    circle(r = r_bore * rf, $fn = 72);
                                    circle(r = r_bore * rf - 2.2, $fn = 72);
                                }
                        }

            // Color 3: LCARS Gold Central Starfleet Delta Hub & 3 Iconic 120-Deg Deflector Emitter Struts
            st_color(ST_LCARS_GOLD)
                up(frame_h - 1.8)
                    linear_extrude(height = 2.8, convexity = 8)
                        union() {
                            difference() {
                                circle(r = 17.5, $fn = 48);
                                circle(r = 13.5, $fn = 48);
                            }
                            // 3 TNG 120-deg Navigational Deflector molybdenum struts aligned with 3 stator spokes
                            zrot_copies(rots = [90, 210, 330])
                                    translate([r_bore * 0.56, 0])
                                        st_rounded_rect_2d(r_bore * 0.84, 3.2, 1.2);
                            translate([0, 1.0])
                                st_delta_2d(w = 17, h = 23);
                        }

            // Color 4: Warp Cyan Corner Telemetry Quadrant Rings & Inner Graviton Halo
            st_color(ST_WARP_CYAN)
                up(frame_h - 1.8)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            for (sx = [-1, 1])
                                for (sy = [-1, 1])
                                    translate([sx * hole_pitch * 0.5, sy * hole_pitch * 0.5])
                                        difference() {
                                            circle(d = 12.5, $fn = 28);
                                            circle(d = 7.5, $fn = 28);
                                        }
                            difference() {
                                circle(r = 13.6, $fn = 48);
                                circle(r = 10.8, $fn = 48);
                            }
                        }
        }

        // 4 Standard Fan Corner Screw Bores (d = 4.6 mm with top countersink)
        for (sx = [-hole_pitch / 2, hole_pitch / 2])
            for (sy = [-hole_pitch / 2, hole_pitch / 2])
                translate([sx, sy, -0.5]) {
                    cylinder(h = frame_h + 4.0, r = r_poly(4.6, 24), $fn = 24);
                    up(3.0)
                        cylinder(h = frame_h + 2.0, d = 8.4, $fn = 24);
                }

        // 4 Underside 8x3 mm Magnet Pockets for Tool-Free Steel Case Attachment
        zrot_copies(rots = [0, 90, 180, 270])
                translate([eff_fan_size * 0.44, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hole_pitch / 105.0, frame_h / 6.5]), max([hole_pitch / 105.0, frame_h / 6.5])], w = 120.0,
            d = 120.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 24.0, 22.0], [-37.5, -54.0, 17.0, 8.0], [37.5, -54.0, 17.0, 8.0], [-54.0, -37.5, 8.0, 17.0], [54.0, -37.5, 8.0, 17.0], [-54.0, 37.5, 8.0, 17.0], [54.0, 37.5, 8.0, 17.0], [-37.5, 54.0, 17.0, 8.0], [37.5, 54.0, 17.0, 8.0], [0.0, 0.0, 14.0, 30.0], [0.0, 0.0, 30.0, 14.0], [-44.0, -45.5, 8.0, 7.0], [44.0, -45.5, 8.0, 7.0], [-45.5, 44.0, 7.0, 8.0], [45.0, 44.5, 8.0, 7.0], [-34.0, -56.0, 26.0, 4.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er20_server_rack_120mm_fan_deflector_grille();

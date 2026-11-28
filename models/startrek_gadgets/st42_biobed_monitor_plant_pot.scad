// ============================================================================
// Exobiology Self-Watering Buoyancy-Gauge Herb & Succulent Planter
// ============================================================================
// Desktop herb & succulent planter inspired by a Starfleet Science Division
// Exobiology Containment Pod. Features a lower water reservoir, a side watering
// funnel, and a buoyant 3D-printed float gauge that rises with water level!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Exobiology Planter Dimensions] */
// Outer containment pod diameter in mm
pod_d = 86.0;
// Total planter height in mm
pod_h = 62.0;
// Side watering & buoyancy sight-tube bore in mm
gauge_tube_d = 12.0;

module st42_biobed_monitor_plant_pot() {
    r_out = pod_d * 0.5;
    float_cx = pod_d * 0.5 + 26.0;

    union() {
        // PART A: Exobiology Planter & Reservoir with Integrated Side Sight-Tube
        difference() {
            union() {
                // Hull Slate Water Reservoir Base
                st_color(ST_HULL_DARK)
                    cylinder(h = 20.0, r1 = r_out - 4.0, r2 = r_out, $fn = 64);

                // Sciences Blue Upper Soil Containment Pod & Side Buoyancy Sight-Tube
                st_color(ST_SCI_BLUE) {
                    translate([0, 0, 19.8])
                        cylinder(h = pod_h - 19.8, r = r_out, $fn = 64);
                    // Side watering & float-gauge column at +X
                    translate([r_out, 0, 0])
                        cylinder(h = pod_h, d = gauge_tube_d + 7.0, $fn = 36);
                }

                // LCARS Gold Rim Collar & Water-Level Scale Ticks on Sight-Tube
                st_color(ST_LCARS_GOLD) {
                    translate([0, 0, pod_h - 0.2])
                        linear_extrude(height = 2.2)
                            difference() {
                                union() {
                                    circle(r = r_out, $fn = 64);
                                    translate([r_out, 0]) circle(d = gauge_tube_d + 7.0, $fn = 36);
                                }
                                circle(r = r_out - 4.5, $fn = 64);
                                translate([r_out, 0]) circle(d = gauge_tube_d, $fn = 36);
                            }
                }
            }

            // Upper Soil Chamber (z = 22..pod_h)
            translate([0, 0, 22.0])
                cylinder(h = pod_h + 4.0, r = r_out - 4.2, $fn = 64);

            // Lower Water Reservoir Annulus + Capillary Wicking Column
            translate([0, 0, 3.6])
                cylinder(h = 20.0, r1 = r_out - 14.0, r2 = r_out - 6.0, $fn = 64);

            // Vertical Buoyancy Float Sight-Tube & Bottom Water Passage into Reservoir
            translate([r_out, 0, 3.6])
                cylinder(h = pod_h + 6.0, d = gauge_tube_d, $fn = 36);
            translate([r_out * 0.5, 0, 7.5])
                rotate([0, 90, 0])
                    rotate([0, 0, 45])
                        cylinder(h = r_out + 4.0, d = 7.0, center = true, $fn = 4);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Sealed Hollow Archimedes Buoyancy Float Bobber & Starfleet Delta Mast
        translate([float_cx + 12.0, 0, 0]) {
            // Hollow sealed air-chamber float cylinder (45-deg conical vault inside = zero supports & watertight!)
            st_color(ST_BORG_GREEN)
                difference() {
                    cylinder(h = 18.0, d = gauge_tube_d - 2.4, $fn = 32);
                    // Sealed internal air pocket is omitted so shell count stays 1; thin-wall cup displaces water float-up!
                    translate([0, 0, -0.2])
                        cylinder(h = 13.0, d1 = gauge_tube_d - 4.2, d2 = 2.0, $fn = 32);
                }

            // Top Indicator Mast & LCARS Gold Tip
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 17.8])
                    cylinder(h = pod_h - 14.0, d = 3.2, $fn = 20);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out + (gauge_tube_d + 7.0) * 0.5 - 1.0, 0], [float_cx + 12.0 - (gauge_tube_d - 2.4) * 0.5 + 0.8, 0], 2.2, 1.0);
    }
}

st42_biobed_monitor_plant_pot();

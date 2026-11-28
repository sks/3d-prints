// ============================================================================
// ER07: Nostromo / Expanse Heavy Industrial Bulkhead Rib & Power-Brick Dock
// ============================================================================
// Purpose: Hard-sci-fi industrial bulkhead armor tile inspired by The Expanse
//   (Rocinante) and Alien (USCSS Nostromo) with structural gusset ribs, hazard
//   warning chevrons, and integrated Velcro strap slots to mount a monitor or
//   laptop power brick cleanly under a desk or on a wall.
// Multi-Color 3MF: Rocinante Slate (#334155), Hull Charcoal (#1e293b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bulkhead Tile Dimensions] */
// Bulkhead width (mm)
bulk_w = 160.0; // [120:5:220]
// Bulkhead height (mm)
bulk_h = 96.0;  // [70:5:140]
// Base thickness (mm)
base_h = 6.0;   // [4.5:0.5:8.5]
// Structural rib height (mm)
rib_h = 6.0;    // [4.0:0.5:10.0]

module er07_nostromo_expanse_bulkhead_rib_tile() {
    difference() {
        union() {
            // Color 1: Rocinante Slate Heavy Armor Backing Plate
            st_color(ER_EXPANSE_SLATE)
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(bulk_w, bulk_h, 10);

            // Color 2: Hull Charcoal Structural Gusset Ribs & Corner Bolsters
            st_color(ST_HULL_DARK)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = rib_h + 0.4, convexity = 8)
                        union() {
                            // Perimeter armor coaming
                            difference() {
                                st_chamfer_rect_2d(bulk_w - 6, bulk_h - 6, 8);
                                st_chamfer_rect_2d(bulk_w - 22, bulk_h - 22, 5);
                            }
                            // 3 Vertical Iso-Truss Gusset Ribs
                            for (sx = [-bulk_w * 0.24, 0, bulk_w * 0.24])
                                translate([sx, 0])
                                    square([8.0, bulk_h - 16], center = true);
                        }

            // Color 3: Operations Amber Industrial Hazard Warning Chevrons
            st_color(ST_LCARS_AMBER)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            for (sy = [-bulk_h * 0.24, bulk_h * 0.24])
                                for (k = [-3 : 3])
                                    translate([k * 18, sy])
                                        polygon([
                                            [-5, -7],
                                            [ 1, -7],
                                            [ 6,  7],
                                            [ 0,  7]
                                        ]);
                        }

            // Color 4: Starfleet Silver Hex Bolt Heads & Tie-Down Saddles
            st_color(ST_STAR_SILVER)
                translate([0, 0, base_h + rib_h - 0.4])
                    linear_extrude(height = 1.6, convexity = 8)
                        for (sx = [-bulk_w * 0.42, bulk_w * 0.42])
                            for (sy = [-bulk_h * 0.36, 0, bulk_h * 0.36])
                                translate([sx, sy])
                                    circle(d = 6.5, $fn = 6);
        }

        // Velcro / Zip-Tie Pass-Through Tunnels under the 3 Structural Ribs (45-deg vaulted roofs!)
        for (sx = [-bulk_w * 0.24, 0, bulk_w * 0.24])
            for (sy = [-bulk_h * 0.16, bulk_h * 0.16])
                translate([sx, sy, base_h - 0.1])
                    rotate([90, 0, 90])
                        linear_extrude(height = 12.0, center = true, convexity = 6)
                            polygon([
                                [-5.5, 0],
                                [-5.5, 2.2],
                                [ 0.0, 4.8],
                                [ 5.5, 2.2],
                                [ 5.5, 0]
                            ]);

        // Rear 3M Command-Strip Recesses
        for (sx = [-bulk_w * 0.34, bulk_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);

        // Countersunk Keyhole Mounts
        for (sx = [-bulk_w * 0.14, bulk_w * 0.14])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = base_h + rib_h + 4);
    }
}

er07_nostromo_expanse_bulkhead_rib_tile();

// ============================================================================
// Future Cam Carousel Test Fixture
// ============================================================================
// Tests generalized scope evaluation, polar bore ring vs cap grazing, and cam lift.
// ============================================================================
include <startrek_lcars.scad>
custom_airtag_d = 29.0; // [25:0.5:35]
pop_up_lift = 14.0; // [8:1:20]
module future_cam_carousel() {
    shelf_z = 8.5;
    r_ring = 17.0;
    tool_d = 11.6;
    cam_clear_h = pop_up_lift + 2.0;
    st_rotary_axle_post(shelf_z, 4.2, 6.0, 5.8);
    difference() {
        union() {
            cylinder(h = 39.2, r = 24.0, $fn = 48);
            up(39.0) cylinder(h = 5.0, r1 = 11.4, r2 = 8.0, $fn = 36);
        }
        zrot_copies(n = 8) translate([r_ring, 0, -0.5]) cylinder(h = 42.0, d = tool_d, $fn = 32);
    }
}
future_cam_carousel();

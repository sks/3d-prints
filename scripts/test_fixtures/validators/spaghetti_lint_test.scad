// ============================================================================
// Spaghetti Lint Test Fixture
// ============================================================================
// Fixture testing static anti-spaghetti lint rules.
// ============================================================================
include <fdm_std.scad>
part = "assembly"; // ["assembly", "body", "door"]
module spaghetti_lint_test() {
    difference() {
        cube([20, 20, 20]);
        translate([10, 10, 10]) rotate([0, 90, 0]) rotate([0, 0, 45]) cylinder(h = 24, d = 8, center = true, $fn = 4);
    }
    hull() {
        translate([0, 0, 0]) linear_extrude(height = 0.1) {
            square([4.65, 1.80], center = true);
            square([1.80, 4.65], center = true);
        }
        translate([0, 0, 0.5]) linear_extrude(height = 0.1) {
            square([4.22, 1.36], center = true);
            square([1.36, 4.22], center = true);
        }
    }
}
spaghetti_lint_test();

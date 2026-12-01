// Invalid Theme Demo
// Validates linter catches unknown theme or semantic role.
include <domains/std_domains.scad>
w = 80.0; // [60:2:120]
with_theme("cyberpunk_unknown") {
    dom_theme_color("unknown_role") cube([w, 40, 6]);
}

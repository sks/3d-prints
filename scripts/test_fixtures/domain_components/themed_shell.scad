// Themed App Shell
// Validates W3C design tokens and $dom_theme dynamic context.
include <domains/std_domains.scad>
w = 80.0; // [60:2:120]
with_theme("vice") {
    dom_enclosure_tray_shell(w = w, d = 56.0, h = 18.0) {
        dom_theme_color("danger") up($shell_deck_z - 0.2) cylinder(h = 2.0, d = 8.0);
    }
}

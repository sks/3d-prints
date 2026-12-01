// Clean DDD Demo
// Uses include <domains/std_domains.scad> and theme-neutral fdm_color tokens.
include <domains/std_domains.scad>
include <themes/vice_and_retro_palettes.scad>
w = 40.0; // [20:1:60]
union() {
    fdm_color(CLR_HULL_DARK) cube([w, w, 4]);
    fdm_color(VICE_OCEAN_CYAN) translate([0, 0, 3.8]) cube([10, 10, 1]);
    fdm_color(RETRO_LCD_GREEN) translate([12, 0, 3.8]) cube([10, 10, 1]);
}

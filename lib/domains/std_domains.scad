// ============================================================================
// Standard Domain-Driven OpenSCAD Umbrella Library (lib/domains/std_domains.scad)
// ============================================================================
// Single theme-neutral import for new parametric 3D-printable designs:
//   include <domains/std_domains.scad>
//
// Brings in:
//   1. Layer 1: BOSL2 geometry, attachments (`attachable`, `attach`) & structs
//   2. Layer 2: Bambu Lab FDM physics, `CLR_*` neutral palette, `fdm_color()`,
//               polyholes, ISO fasteners, 5-mode `fdm_structural_core_cutter`,
//               and `vit_spec()` Value Objects (`vitamins_specs.scad`)
//   3. Layer 3: Reusable bounded-context domain modules:
//               - `design_tokens.scad` (`dom_theme`, `with_theme`, `dom_theme_color`)
//               - `shapes_2d.scad` (`dom_*`)
//               - `mechanisms.scad` (`mech_*` + composite rotary/slider pairs)
//               - `electronics_io.scad` (`io_*` + Cherry MX matrices, OLED, USB-C)
//               - `mounting_ergonomics.scad` (`mnt_*` + keyholes, magnets, cradles)
//               - `layouts_shells.scad` (`dom_enclosure_tray_shell`, `dom_grid_layout`, `dom_print_plate_sprue_row`)
//               - `organic_curves.scad` (`dom_superformula_2d`, `dom_bezier_petal_2d`, `dom_logarithmic_spiral_2d`, `dom_catenary_arch_2d`, `dom_organic_*_3d`)
// ============================================================================

include <organic_curves.scad>
include <facial_anatomy.scad>

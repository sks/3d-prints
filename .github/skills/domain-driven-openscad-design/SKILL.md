---
name: domain-driven-openscad-design
description: 5-Layer Domain-Driven Design (DDD) and Web-Framework Design System architecture for OpenSCAD (.scad) models—covering W3C semantic Design Tokens, React-style $dom_theme Context Providers (with_theme / dom_theme_color), Headless vs. Styled component tiers, slotted CAD App Shells (dom_enclosure_tray_shell, dom_grid_layout, dom_print_plate_sprue_row), BOSL2 attachables, sourced Vitamin Value Objects (vit_spec), and make new-model CLI scaffolding. Load whenever creating, scaffolding, refactoring, or architecting OpenSCAD models or shared libraries.
---

# Domain-Driven OpenSCAD & Web-Framework Design System Standards

Whenever creating a **new** `.scad` design or extending shared OpenSCAD libraries in this repository, you **must** compose from the 5-Layer DDD + Web-Framework Design System (`lib/domains/std_domains.scad`) rather than writing raw, unthemed boilerplate or importing sci-fi facade headers into non-sci-fi collections.

---

## 1. The 5-Layer OpenSCAD Architecture (`lib/domains/std_domains.scad`)

1. **Layer 1 — Geometry, Attachment & Struct Kernel (`lib/BOSL2/`)**:
   - `BOSL2/std.scad` & `structs.scad` (`attachable()`, `attach()`, `struct_set()`, `struct_val()`).
2. **Layer 2 — FDM Physics, Structural Cores & Vitamin Value Objects (`lib/fdm_std.scad` + `lib/domains/vitamins_specs.scad`)**:
   - Calibrated Bambu Lab clearances, `CLR_*` primitive palette, `fdm_color()`, `disable_sprues`, `fdm_structural_core_cutter()`, and `28` immutable BOSL2 struct Value Objects (`vit_spec(id)`, `vit_val(id, key)`, `vit_min_septum_z("mag_8x3")`, `vit_assert_range(val, id, "param")`).
3. **Layer 3 — Design Tokens, Bounded-Context Components & App Shells (`lib/domains/`)**:
   - **`design_tokens.scad`**: W3C semantic roles (`"surface"`, `"surface_alt"`, `"accent_primary"`, `"accent_secondary"`, `"highlight"`, `"danger"`, `"diffuser"`, `"corner_r"`), React-style `$dom_theme` Context Provider (`with_theme("vice" | "retro" | "startrek" | "scifi" | "neutral")`), `dom_theme_color(role)`, and strict prop validator `dom_props_schema()`.
   - **`shapes_2d.scad`**: `dom_rounded_rect_2d`, `dom_pill_2d`, `dom_chamfer_rect_2d`, `dom_hex_2d`, `dom_oct_2d`.
   - **`mechanisms.scad`**: Tier-1 headless primitives (`mech_rotary_axle_post`, `mech_rotary_axle_attachable`, `mech_rotary_ratchet_socket`, `mech_rotary_ratchet_nubs`, `mech_click_pawl_2d`, `mech_breakaway_sprue`) + Tier-2 theme-aware composite widgets (`mech_rotary_click_dial_pair`, `mech_captive_slider_pair`).
   - **`electronics_io.scad`**: Synchronized `mount() + mask()` pairs (`io_cherry_mx_cluster_mount` / `_mask`, `io_cherry_mx_keycap_bank_z0`, `io_vaulted_wire_tunnel`, `io_oled_096_bezel` / `_mask`, `io_usbc_port_mask`, `io_ec11_encoder_mask`, `io_esp32_standoffs`, `io_sd_slot_bank_mask`, `io_led_strip_channel`, `io_wled_channel_vaulted`).
   - **`mounting_ergonomics.scad`**: `mnt_keyhole_thru`, `mnt_command_strip_recess`, septum-guarded `mnt_mag_pocket_bottom(..., floor_z=...)`, BOSL2 `attachable()` `mnt_magsafe_puck_recess`, `mnt_pass_through_cable_jaw_2d`, `mnt_eyeglass_nose_saddle`, `mnt_pen_silo_bore`, `mnt_hex_bit_rack_mask`, `mnt_battery_silo_bank_mask`, `mnt_card_bay_mask`.
   - **`layouts_shells.scad`**: Slotted CAD App Shell (`dom_enclosure_tray_shell`), CSS-Grid distributor (`dom_grid_layout`), and Flexbox-like `Z = 0` sprue row (`dom_print_plate_sprue_row`).
   - **`organic_curves.scad`**: Natural & biomimetic mathematical curves (`dom_superformula_2d` Johan Gielis Botanical Superformula, `dom_bezier_petal_2d` & `dom_bezier_wave_ribbon_2d` Cubic Bézier petals/leaves/ribbons, `dom_logarithmic_spiral_2d` Golden/Nautilus spiral, `dom_catenary_arch_2d` & `dom_catenary_arch_window_3d` self-supporting $\le 44^\circ$ catenary/ogee archways, `dom_organic_ribbed_vessel_3d` doubly-curved gourd/egg/chalice shells, `dom_organic_cornucopia_wall_3d` S-curved horn-of-plenty walls, `dom_organic_flame_spire_3d` helically twisted flame/sprout spires, and `dom_organic_figure_3d` contoured 3D figures).
4. **Layer 4 — Aesthetic Motif Packs (`lib/themes/`) & Anti-Corruption Legacy Facades**:
   - `lib/themes/{startrek_motifs,scifi_bulkhead_motifs,vice_and_retro_palettes}.scad`.
   - `lib/startrek_lcars.scad` and `lib/engineering_decor_lib.scad` exist strictly as 100% backward-compatible facades for legacy models—do **not** import them in new non-Star-Trek designs.
5. **Layer 5 — Product Aggregates & Scaffolding CLI (`models/` + `scripts/new_model.py`)**:
   - Scaffold every new model or collection with `make new-model` / `make new-section`.

---

## 2. Mandatory Rules for All New `.scad` Designs

1. **Always `include <domains/std_domains.scad>` (Never `use <...>`)**:
   - OpenSCAD's `use <...>` isolates dynamic variables, silently breaking BOSL2 `$parent_geom` / `$tag` attachments, `$dom_theme` Context Providers, `$shell_*` container variables, and `-D render_color` / `-D disable_sprues` CLI exports. `make lint` rejects `use <...>` on any BOSL2, domain, or theme file.
2. **Use `with_theme("<theme>")` + `dom_theme_color("<role>")` to Eliminate Color Prop-Drilling**:
   - Wrap new designs in `with_theme("neutral" | "startrek" | "scifi" | "vice" | "retro")` so nested composite widgets (`mech_rotary_click_dial_pair`, `mech_captive_slider_pair`, `dom_enclosure_tray_shell`, `dom_print_plate_sprue_row`) inherit semantic filament colors automatically while staying 100% compatible with `discover_scad_colors()` single-color `.3MF` slicing.
3. **Choose the Right Component Tier (Headless vs. Styled vs. App Shell)**:
   - **Standard Enclosures, Trays, Caddies & Plaques**: Use `dom_enclosure_tray_shell(...)` with **Slot 0 (`children(0)`)** for positive deck features (reading `$shell_deck_z`, `$shell_inner_w`, `$shell_inner_d`) and **Slot 1 (`children(1)`)** for negative port/silo masks. Hardware cutouts (`magnets`, `keyholes`, `command_strips`) automatically register their keepout envelopes in `fdm_structural_core_cutter()`.
   - **Multi-Part `Z = 0` Mechanisms**: Use Tier-2 composite sub-aggregates (`mech_rotary_click_dial_pair`, `mech_captive_slider_pair`, `io_cherry_mx_keycap_bank_z0`, or `dom_print_plate_sprue_row`) so breakaway sprues and ratchet-nub boolean ordering are correct by construction.
   - **Custom Sculpted / Organic Silhouettes**: Sculpt the custom hull and subtract Tier-1 headless cutters (`io_cherry_mx_socket`, `mnt_pen_silo_bore`, `mnt_keyhole_thru`, `mnt_mag_pocket_bottom(..., floor_z = base_h)`).
4. **Enforce Sourced Tolerances via Vitamin Value Objects (`vit_spec`)**:
   - Never hardcode magic clearance floats when a vitamin exists in `vit_catalog_ids()`. Read `vit_val("<id>", "recommended")`, compute floor heights via `vit_min_septum_z("mag_8x3")`, and validate Customizer sliders at module entry with `vit_assert_range(param, "<id>", "param")`.
5. **Design for Zero Filament Wastage by Default (`material-strength-and-lightweighting` §8)**:
   - Size outer shells with `fdm_shape_wall_t(...)` (`1.80–1.95 mm` flat walls, `1.45–1.65 mm` cylindrical hoops; never `4–14 mm` solid border bricks), keep wide floor slabs slim (`3.4–3.8 mm`) with **localized `5.8 mm` bosses/piers** strictly over `8×3 mm` magnets, open tall side elevations with `<= 45°` arches (`dom_catenary_arch_window_3d`), and core decorative pillars/figurines from `Z = 0` with self-supporting `>= 51°` conical vaults (`shells == 1`, `0.0 mm²` overhang).
   - On multi-part assemblies (`3+` parts), mold `0.6 mm` raised/flush Arachne-safe (`>= 0.85 mm` stroke) `[A] / [B] / [C]` assembly badges gated on `assembly_labels = "yes"` and document the `[A] -> [B]` mapping in the header comment.

---

## 3. Scaffolding & Verification Commands

```bash
# 1. Scaffold a new DDD model (archetypes: app_shell, tray, rotary_dial, slider, cherry_mx_pad, wall_plaque):
make new-model SECTION=<section_dir> ID=<model_slug> TITLE="<Title>" ARCHETYPE=app_shell THEME=vice

# 2. Run static linter (checks BOSL2 include/use, Customizer ranges, and theme/color tokens):
make lint

# 3. Validate 3D manifoldness, septum thickness, keyhole lips, lightweighting, and sprue-snip separation:
python3 scripts/validate_scad.py models/<section_dir>/<model_slug>.scad --discover-modes
python3 scripts/audit_gadget_usability.py models/<section_dir>/<model_slug>.scad
python3 scripts/audit_and_fix_mechanisms.py models/<section_dir>/<model_slug>.scad

# 4. Run full unit & domain-component 3D test suite:
make test
```

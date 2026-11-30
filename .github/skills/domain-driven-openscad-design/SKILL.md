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
   - **`mechanisms.scad`**: Tier-1 headless primitives (`mech_rotary_axle_post`, `mech_rotary_axle_attachable`, `mech_rotary_journal_counterbore`, `mech_rotary_ratchet_socket`, `mech_rotary_ratchet_nubs`, `mech_click_pawl_2d`, `mech_breakaway_sprue`), Tier-2 theme-aware composite widgets (`mech_rotary_click_dial_pair`, `mech_captive_slider_pair`), and compile-time real-world swept-volume clearance guards (`mech_rotary_swept_keepout_r`, `mech_assert_rotary_clearance`, `mech_assert_slider_clearance`).
   - **`electronics_io.scad`**: Synchronized `mount() + mask()` pairs (`io_cherry_mx_cluster_mount` / `_mask`, `io_cherry_mx_keycap_bank_z0`, `io_vaulted_wire_tunnel`, `io_oled_096_bezel` / `_mask`, `io_usbc_port_mask`, `io_ec11_encoder_mask`, `io_esp32_standoffs`, `io_sd_slot_bank_mask`, `io_led_strip_channel`, `io_wled_channel_vaulted`).
   - **`mounting_ergonomics.scad`**: `mnt_keyhole_thru`, `mnt_command_strip_recess`, septum-guarded `mnt_mag_pocket_bottom(..., floor_z=...)`, BOSL2 `attachable()` `mnt_magsafe_puck_recess`, `mnt_pass_through_cable_jaw_2d`, `mnt_eyeglass_nose_saddle`, `mnt_pen_silo_bore`, `mnt_hex_bit_rack_mask`, `mnt_battery_silo_bank_mask`, `mnt_card_bay_mask`.
   - **`layouts_shells.scad`**: Slotted CAD App Shell (`dom_enclosure_tray_shell`), CSS-Grid distributor (`dom_grid_layout`), and Flexbox-like `Z = 0` sprue row (`dom_print_plate_sprue_row`).
   - **`organic_curves.scad`**: Natural & biomimetic mathematical curves, composite Gielis superformula fidget sub-aggregates (`dom_superformula_spec` / `dom_superformula_2d` / `dom_superformula_preset_2d` / `dom_superformula_ring_2d` Johan Gielis Botanical Superformula, `mech_superformula_click_rotor` & `mech_superformula_dial_pair`, `dom_phyllotaxis_pts` / `dom_phyllotaxis_layout` / `dom_phyllotaxis_acupressure_pad_3d` Vogel $137.508^\circ$ golden-angle phyllotaxis, `dom_bezier_petal_2d` & `dom_bezier_wave_ribbon_2d` Cubic Bézier petals/leaves/ribbons, `dom_logarithmic_spiral_2d` / `dom_nautilus_chamber_tray_2d` / `mech_spiral_torsion_spring_2d` Golden/Nautilus spirals & torsion flexures, `dom_epicycloid_lobe_2d` / `dom_turing_coral_labyrinth_2d` / `dom_cymatic_wave_pad_3d`, `dom_catenary_arch_2d` & `dom_catenary_arch_window_3d`, `dom_organic_*_3d`), and closed-form strength-per-gram mechanics primitives (`dom_corrugated_wall_2d`, `dom_constant_stress_cantilever_2d`, `dom_mattheck_fillet_2d`).
4. **Layer 4 — Aesthetic Motif Packs (`lib/themes/`) & Anti-Corruption Legacy Facades**:
   - `lib/themes/{startrek_motifs,scifi_bulkhead_motifs,vice_and_retro_palettes}.scad`.
   - `lib/startrek_lcars.scad` and `lib/engineering_decor_lib.scad` exist strictly as 100% backward-compatible facades for legacy models—do **not** import them in new non-Star-Trek designs.
5. **Layer 5 — Product Aggregates & Scaffolding CLI (`models/` + `scripts/new_model.py`)**:
   - Scaffold every new model or collection with `make new-model` / `make new-section`.

---

## 2. Mandatory Rules for All New `.scad` Designs

1. **Always Use Relative `include <../../lib/domains/std_domains.scad>` in `models/<section>/` (Never Bare `include <domains/...>` or `use <...>`)**:
   - **Blank-Screen Prevention Law**: Every `.scad` file under `models/<section_dir>/<model_slug>.scad` **must** use the relative path `include <../../lib/domains/std_domains.scad>` (or `include <../../lib/themes/...>`).
   - **Why**: Python CLI runners (`validate_scad.py`, `render_scad.py`) inject `OPENSCADPATH=lib`, which masks a bare `include <domains/std_domains.scad>`. However, when a user opens the `.scad` file directly in the **OpenSCAD Desktop GUI**, **VS Code OpenSCAD Preview**, or **`openscad-render` without `OPENSCADPATH`**, a bare `include <domains/std_domains.scad>` fails with `WARNING: Can't find include file 'domains/std_domains.scad'` and `WARNING: Ignoring unknown module 'with_theme'`, outputting `Current top level object is empty.` and rendering a **100% BLANK SCREEN**!
   - OpenSCAD's `use <...>` isolates dynamic variables, silently breaking BOSL2 `$parent_geom` / `$tag` attachments, `$dom_theme` Context Providers, `$shell_*` container variables, and `-D render_color` / `-D disable_sprues` CLI exports. `make lint` rejects both `use <...>` and bare `include <domains/...>` / `include <themes/...>` paths without `../../lib/`.
   - **FreeCAD `.CSG` Export & 2D-First Boolean Law (Enforced by `make lint`)**:
     - Never write empty `union();` / `union() {}` statements, and when wrapping a non-attaching module in BOSL2 `attachable()`, pass only `1` child (supported via `lib/fdm_std.scad` and upstream `BelfrySCAD/BOSL2#2121`) rather than a dummy `union(){}` second child (which exports as `union();` in `.csg` and crashes FreeCAD's `importCSG.py` with `ValueError: Null input shape`).
     - Never place a loop-invariant Z-axis `linear_extrude()` inside a `for (...)` loop (`for (sx = [-1, 1]) translate([sx * x, y, z]) linear_extrude(height = h) ...`); always hoist `translate([0, 0, z]) linear_extrude(height = h)` outside the 2D `for` loop so shapes combine in 2D first and FreeCAD's 2-child `Part::Fuse` never hits an un-recomputed `RefineLinearExtrude` node.
     - Note for FreeCAD Desktop on macOS/Linux: set FreeCAD's OpenSCAD import transfer mechanism (`User parameter:BaseApp/Preferences/Mod/OpenSCAD -> transfermechanism`) to `0` (temp directory) rather than `2` (stdin pipe without `cwd`), so relative `include <../../lib/domains/std_domains.scad>` paths resolve properly.
2. **Use `with_theme("<theme>")` + `dom_theme_color("<role>")` to Eliminate Color Prop-Drilling**:
   - Wrap new designs in `with_theme("neutral" | "startrek" | "scifi" | "vice" | "retro" | "biophilic")` so nested composite widgets (`mech_rotary_click_dial_pair`, `mech_superformula_dial_pair`, `mech_captive_slider_pair`, `dom_enclosure_tray_shell`, `dom_print_plate_sprue_row`) inherit semantic filament colors automatically while staying 100% compatible with `discover_scad_colors()` single-color `.3MF` slicing.
3. **Choose the Right Component Tier (Headless vs. Styled vs. App Shell)**:
   - **Standard Enclosures, Trays, Caddies & Plaques**: Use `dom_enclosure_tray_shell(...)` with **Slot 0 (`children(0)`)** for positive deck features (reading `$shell_deck_z`, `$shell_inner_w`, `$shell_inner_d`) and **Slot 1 (`children(1)`)** for negative port/silo masks. Hardware cutouts (`magnets`, `keyholes`, `command_strips`) automatically register their keepout envelopes in `fdm_structural_core_cutter()`.
   - **Multi-Part `Z = 0` Mechanisms**: Use Tier-2 composite sub-aggregates (`mech_rotary_click_dial_pair`, `mech_captive_slider_pair`, `io_cherry_mx_keycap_bank_z0`, or `dom_print_plate_sprue_row`) so breakaway sprues and ratchet-nub boolean ordering are correct by construction.
   - **Custom Sculpted / Organic Silhouettes**: Sculpt the custom hull and subtract Tier-1 headless cutters (`io_cherry_mx_socket`, `mnt_pen_silo_bore`, `mnt_keyhole_thru`, `mnt_mag_pocket_bottom(..., floor_z = base_h)`).
4. **Enforce Sourced Tolerances via Vitamin Value Objects (`vit_spec`)**:
   - Never hardcode magic clearance floats when a vitamin exists in `vit_catalog_ids()`. Read `vit_val("<id>", "recommended")`, compute floor heights via `vit_min_septum_z("mag_8x3")`, and validate Customizer sliders at module entry with `vit_assert_range(param, "<id>", "param")`.
5. **Design for Zero Filament Wastage by Default (`material-strength-and-lightweighting` §8)**:
   - Size outer shells with `fdm_shape_wall_t(...)` (`1.80–1.95 mm` flat walls, `1.45–1.65 mm` cylindrical hoops; never `4–14 mm` solid border bricks), keep wide floor slabs slim (`3.4–3.8 mm`) with **localized `5.8 mm` bosses/piers** strictly over `8×3 mm` magnets (already built into `dom_enclosure_tray_shell()` by default!), use localized `12 × 4.8 mm` side-magnet pilasters instead of thickening entire box walls, open tall side elevations/dividers with `<= 45°` arches (`dom_catenary_arch_window_3d`), and core decorative pillars/figurines/caps from `Z = 0` or coaxial bores with self-supporting `>= 48–51°` conical vaults (`shells == 1`, `0.0 mm²` overhang).
   - Anchor `mech_breakaway_sprue` endpoints parametrically to outer diameters (`od * 0.5 - margin`), update elevated accent `up(...)` Z heights whenever slimming `base_h`, and verify mean thickness $\bar{t} = 2V/A$.
   - On multi-part assemblies (`3+` parts), mold `0.6 mm` raised/flush Arachne-safe (`>= 0.85 mm` stroke) `[A] / [B] / [C]` assembly badges gated on `assembly_labels = "yes"` and document the `[A] -> [B]` mapping in the header comment.
6. **Use CSS Box-Model Padding/Margin Tokens (`DOM_PAD_*`, `DOM_MARGIN_*`, `dom_*`) & Nozzle-Sagitta Tessellation (`fdm_nozzle_fn`, `fdm_organic_steps`)**:
   - Derive feature coordinates, sibling part centers, sprue endpoints, and coupled mechanism radii using `dom_content_span`, `dom_edge_inset`, `dom_adjacent_center`, `dom_sprue_anchor`, `dom_sprue_target`, `dom_distribute_1d`, `dom_ir_outer_r`, `dom_pawl_arm_len`, `dom_pawl_hub_r`, `dom_pawl_drum_r` (or `mech_click_pawl_rotor_3d`), and `dom_dovetail_*` so models scale cleanly from `MIN` to `MAX` Customizer slider bounds without detaching sprues or colliding features.
   - Pass `scale_xy = [min([p1/d1, ...]), max([p1/d1, ...])]` to `fdm_structural_core_cutter(...)` when pre-baked `zones` are used.
   - Size local `$fn` on sculpted spheres/cylinders with `fdm_nozzle_fn(r, tol_mm = 0.04)` (matching `$fn` across paired 3D `hull()` spheres and coaxial `r_poly()` seals), overlap stacked internal cutters by `>= 0.20 mm` (`1` full layer), start sculpted `Z = 0` parts with a flat `0.8–1.0 mm` sprue-recessed collar, and use `fdm_organic_steps(r, lobes)` for 2D parametric curves so exported `.3MF` / `.STL` meshes stay lightweight and 100% manifold without post-export decimation.
   - **Anti-Spaghetti Printability Gate (Enforced by `make lint`, `validate_scad.py`, and `audit_gadget_usability.py`)**: Never default `part` to `"assembly"` (default to `"print_plate"` or a `Z = 0` part), never add a `45°` axial roll to horizontal `cylinder(..., $fn = 4)` diamond cutters, never wrap two perpendicular `square(...)` cross bars in a single `hull()`, ensure every `Z = 0` island has `>= 12.0–15.0 mm²` bed contact (`min_z0_island_area_mm2`), and ensure every part has `mid_air_islands == 0` (zero unanchored local Z-minima starting in empty air above `Z = 0`).

---

## 3. Scaffolding & Verification Commands

```bash
# 1. Scaffold a new DDD model (archetypes: app_shell, tray, rotary_dial, slider, cherry_mx_pad, wall_plaque):
make new-model SECTION=<section_dir> ID=<model_slug> TITLE="<Title>" ARCHETYPE=app_shell THEME=vice

# 2. Run static linter (checks BOSL2 include/use, Customizer ranges, and theme/color tokens):
make lint

# 3. Validate 3D manifoldness, no-OPENSCADPATH GUI rendering, septum thickness, keyhole lips, lightweighting, and sprue-snip separation:
env -u OPENSCADPATH openscad --summary=geometry -o /tmp/gui_check.stl models/<section_dir>/<model_slug>.scad && rm -f /tmp/gui_check.stl
python3 scripts/validate_scad.py models/<section_dir>/<model_slug>.scad --discover-modes
python3 scripts/audit_gadget_usability.py models/<section_dir>/<model_slug>.scad
python3 scripts/audit_and_fix_mechanisms.py models/<section_dir>/<model_slug>.scad

# 4. Render full 10-angle PNGs + STL + 3MF into build/site/ and run full test suite:
make site-section SCAD_FILES=models/<section_dir>
make test
```

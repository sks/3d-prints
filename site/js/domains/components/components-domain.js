/**
 * DDD OpenSCAD Component & Vitamin Explorer Domain Model (Pure Domain Logic).
 *
 * Indexes reusable OpenSCAD bounded-context modules (`lib/domains/*.scad`) and
 * sourced hardware Value Objects (`vit_spec` / `SOURCED_HARDWARE_SPECS`),
 * supporting domain filtering, fuzzy/substring search, and switching between
 * `Z = 0 Drop-In` and `BOSL2 attach()` code snippets.
 */

export const COMPONENT_DOMAINS = [
  { id: "all", label: "All Domains" },
  { id: "Design Tokens & Layouts", label: "🎨 Design Tokens & App Shells" },
  { id: "Mechanisms", label: "⚙ Mechanisms & Sub-Aggregates" },
  { id: "Organic Curves", label: "🌿 Organic & Nature Curves" },
  { id: "Electronics & I/O", label: "⌨ Electronics & Maker I/O" },
  { id: "Mounting & Ergonomics", label: "🧲 Mounting & Ergonomics" },
  { id: "Shapes 2D", label: "📐 Shapes 2D" },
  { id: "Sourced Vitamins", label: "📏 Sourced Vitamins" },
];

export const DEFAULT_DOMAIN_COMPONENTS = [
  {
    id: "with_theme",
    domain: "Design Tokens & Layouts",
    source_path: "lib/domains/design_tokens.scad",
    legacy_alias: "",
    summary:
      "React-style <ThemeContext.Provider> dynamic scope wrapper setting $dom_theme ('neutral', 'startrek', 'scifi', 'vice', 'retro') for all nested widgets without prop-drilling color arguments.",
    snippet_z0:
      'with_theme("vice") {\n  mech_rotary_click_dial_pair(dial_pos=[0,0], rotor_pos=[64,0], sprue_p1=[38,0]);\n}',
    snippet_bosl2:
      'with_theme("retro", overrides=["corner_r", 9.0]) {\n  dom_enclosure_tray_shell(w=96, d=64, h=22);\n}',
    used_by_models: [
      { id: "gt01_binoculars_eyeglass_pen_dock", title: "GT01: Kingfisher Binoculars Eyeglass Rest" },
      { id: "rf01_pocket_brick_handheld_fidget_pad", title: "RF01: 90s Pocket Brick Handheld Fidget Pad" },
    ],
  },
  {
    id: "dom_enclosure_tray_shell",
    domain: "Design Tokens & Layouts",
    source_path: "lib/domains/layouts_shells.scad",
    legacy_alias: "",
    summary:
      "Next.js/Vue-inspired CAD App Shell owning Z=0 walls, septum-safe floor, top accent rim, magnets/keyholes, co-located core keepouts, $shell_* container variables, and indexed slots (children(0) = positive deck, children(1) = negative cutters).",
    snippet_z0:
      'with_theme("vice") dom_enclosure_tray_shell(w=104, d=68, h=22, magnets=2, keyholes=true) {\n  dom_theme_color("surface") up($shell_deck_z - 0.2) cylinder(h=8, d=10);\n  translate([0, 34, $shell_deck_z + 4.5]) io_usbc_port_mask();\n}',
    snippet_bosl2:
      'with_theme("startrek") dom_enclosure_tray_shell(w=110, d=72, h=18, core_mode="isogrid", keyholes=true);',
    used_by_models: [
      { id: "ecb01_lcars_desktop_control_deck", title: "ECB01: Angled LCARS Desktop Control Deck" },
    ],
  },
  {
    id: "mech_rotary_click_dial_pair",
    domain: "Mechanisms",
    source_path: "lib/domains/mechanisms.scad",
    legacy_alias: "st_rotary_axle_post + st_rotary_ratchet_socket",
    summary:
      "One-call composite rotary click-dial assembly: mounts split-fork axle + ratchet ring on Part A, places knurled rotor on Z=0, and links them via a necked breakaway sprue.",
    snippet_z0:
      "mech_rotary_click_dial_pair(dial_pos=[0, 12], rotor_pos=[68, 12], sprue_p1=[54, 12], base_z=6.2);",
    snippet_bosl2:
      "attach(TOP, BOTTOM) mech_rotary_axle_attachable(post_r = 4.2, post_h = 8.4, flange_h = 0.0);",
    used_by_models: [
      { id: "gt01_binoculars_eyeglass_pen_dock", title: "GT01: Kingfisher Binoculars Eyeglass Rest" },
      { id: "rf01_pocket_brick_handheld_fidget_pad", title: "RF01: 90s Pocket Brick Handheld Fidget Pad" },
      { id: "st21_red_alert_pomodoro_dial", title: "ST21: Red Alert Pomodoro Dial" },
    ],
  },
  {
    id: "mech_captive_slider_pair",
    domain: "Mechanisms",
    source_path: "lib/domains/mechanisms.scad",
    legacy_alias: "st_dovetail_rail_pair + st_dovetail_shutter_plate",
    summary:
      "One-call composite captive 45-deg dovetail linear slider: adds guide rails on Part A, places beveled flexure-relieved shutter on Z=0, and links via breakaway sprue.",
    snippet_z0:
      "mech_captive_slider_pair(track_pos=[0, 0], shutter_pos=[0, 44], sprue_p1=[0, 24], base_z=4.8);",
    snippet_bosl2:
      "mech_dovetail_rail_pair(len = 58.0, rail_y = 15.8, base_z = 4.8);",
    used_by_models: [
      { id: "st25_bridge_status_door_slider", title: "ST25: Bridge Status Door Slider" },
      { id: "st28_vulcan_idic_webcam_slider", title: "ST28: Vulcan IDIC Webcam Slider" },
    ],
  },
  {
    id: "io_cherry_mx_cluster_mount",
    domain: "Electronics & I/O",
    source_path: "lib/domains/electronics_io.scad",
    legacy_alias: "er_cherry_mx_socket",
    summary:
      "Synchronized 360-deg solid vertical post block (`io_cherry_mx_cluster_mount`), socket + 45-deg vaulted wire-tunnel cutter (`io_cherry_mx_cluster_mask`), and Z=0 keycap bank.",
    snippet_z0:
      "difference() {\n  io_cherry_mx_cluster_mount(rows=2, cols=3, pitch=19.05, z_base=6.0, z_top=16.6);\n  io_cherry_mx_cluster_mask(rows=2, cols=3, pitch=19.05, z_start=6.3, z_top=16.6);\n}",
    snippet_bosl2:
      "attach(TOP, TOP, inside=true) io_cherry_mx_socket_attachable(depth = 12.4);",
    used_by_models: [
      { id: "ecb01_lcars_desktop_control_deck", title: "ECB01: Angled LCARS Desktop Control Deck" },
      { id: "rf01_pocket_brick_handheld_fidget_pad", title: "RF01: 90s Pocket Brick Handheld Fidget Pad" },
      { id: "er23_chief_engineer_6key_cherry_mx_macro_console", title: "ER23: Chief Engineer 6-Key Cherry MX Console" },
    ],
  },
  {
    id: "io_oled_096_bezel",
    domain: "Electronics & I/O",
    source_path: "lib/domains/electronics_io.scad",
    legacy_alias: "",
    summary:
      "Synchronized 0.96-inch SSD1306 I2C OLED display bezel frame and viewport/PCB cutout (`io_oled_096_mask`), BOSL2 attachable for sloped control consoles.",
    snippet_z0: "io_oled_096_bezel(wall = 2.4, h = 1.6);",
    snippet_bosl2: "attach(TOP, BOTTOM, overlap = 0.2) io_oled_096_bezel(wall = 2.4, h = 1.6);",
    used_by_models: [
      { id: "ecb01_lcars_desktop_control_deck", title: "ECB01: Angled LCARS Desktop Control Deck" },
      { id: "er15_daystrom_raspberry_pi_lcars_server_bay", title: "ER15: Daystrom Raspberry Pi Server Bay" },
    ],
  },
  {
    id: "mnt_keyhole_thru",
    domain: "Mounting & Ergonomics",
    source_path: "lib/domains/mounting_ergonomics.scad",
    legacy_alias: "er_keyhole_thru",
    summary:
      "Blind rear wall-screw keyhole on Z=0 with a straight-bridged rectangular T-slot (`z=1.4..3.6 mm`) and 45-deg gabled ceiling (`0.0 mm²` mid-air arc stringing).",
    snippet_z0: "translate([0, 28, 0]) mnt_keyhole_thru(plate_h = 8.0, head_d = 8.8, shaft_d = 4.6);",
    snippet_bosl2: "translate([0, 28, 0]) mnt_keyhole_thru(plate_h = 8.0);",
    used_by_models: [
      { id: "er01_lcars_wall_header_tile", title: "ER01: LCARS Wall Header Tile" },
      { id: "er02_msd_starship_cutaway_plaque", title: "ER02: Starship MSD Cutaway Plaque" },
    ],
  },
  {
    id: "mnt_mag_pocket_bottom",
    domain: "Mounting & Ergonomics",
    source_path: "lib/domains/mounting_ergonomics.scad",
    legacy_alias: "st_mag_pocket_bottom",
    summary:
      "Underside press-fit neodymium magnet pocket on Z=0 with 45-deg conical roof and compile-time `floor_z` septum assertion (`>= 5.8 mm` for 8x3 mm magnets).",
    snippet_z0: "mnt_mag_pocket_bottom(d = 8.28, h = 3.2, floor_z = 6.2);",
    snippet_bosl2: 'mnt_mag_pocket_bottom(d = vit_val("mag_8x3", "recommended"), h = 3.2, floor_z = base_h);',
    used_by_models: [
      { id: "ecb01_lcars_desktop_control_deck", title: "ECB01: Angled LCARS Desktop Control Deck" },
      { id: "gt01_binoculars_eyeglass_pen_dock", title: "GT01: Kingfisher Binoculars Eyeglass Rest" },
    ],
  },
  {
    id: "mnt_magsafe_puck_recess",
    domain: "Mounting & Ergonomics",
    source_path: "lib/domains/mounting_ergonomics.scad",
    legacy_alias: "",
    summary:
      "BOSL2 attachable Apple MagSafe charger puck recess (`56.4 x 4.2 mm`) with integrated `6.5 mm` cord strain-relief exit groove.",
    snippet_z0: "rotate([90 - 62, 0, 0]) mnt_magsafe_puck_recess(puck_d = 56.4, depth = 4.2);",
    snippet_bosl2: "attach(FRONT, TOP, inside=true) mnt_magsafe_puck_recess(puck_d = 56.4);",
    used_by_models: [
      { id: "st02_tricorder_magsafe_stand", title: "ST02: Tricorder MagSafe Stand" },
      { id: "gt11_key_cloner_magsafe_rfid_dock", title: "GT11: Key Cloner MagSafe Dock" },
    ],
  },
  {
    id: "mech_superformula_dial_pair",
    domain: "Mechanisms",
    source_path: "lib/domains/organic_curves.scad",
    legacy_alias: "",
    summary:
      "One-call composite Gielis Superformula rotary click-dial assembly: mounts split-fork axle + ratchet gear on Part A, places Gielis superformula rotor (with optional Fibonacci phyllotaxis pips) on Z=0, and links via breakaway sprue.",
    snippet_z0:
      'with_theme("biophilic") mech_superformula_dial_pair(dial_pos=[0, 0], rotor_pos=[68, 0], sprue_p1=[44, 0], base_z=6.0, preset="starfish", wheel_r=16.5);',
    snippet_bosl2:
      'with_theme("biophilic") mech_superformula_dial_pair(dial_pos=[0, 0], rotor_pos=[68, 0], sprue_p1=[44, 0], base_z=6.0, preset="diatom", phyl_pips=12);',
    used_by_models: [
      { id: "bf01_gielis_starfish_planetary_spinner_bit_dock", title: "BF01: Gielis Starfish Planetary Spinner & Hex-Bit Dock" },
      { id: "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", title: "BF02: Phyllotaxis Sunflower Acupressure Gyro Caddy" },
    ],
  },
  {
    id: "dom_superformula_2d",
    domain: "Organic Curves",
    source_path: "lib/domains/organic_curves.scad",
    legacy_alias: "",
    summary:
      "Johan Gielis 2D Botanical Superformula profile r(theta) = (|cos(m1*theta/4)/a|^n2 + |sin(m2*theta/4)/b|^n3)^(-1/n1) for natural flower corollas, starfish, diatoms, snowflakes, and organic bases.",
    snippet_z0:
      "linear_extrude(height = 3.2) dom_superformula_2d(r = 28.0, m = 8, n1 = 1.4, n2 = 1.1, n3 = 2.2);",
    snippet_bosl2:
      'linear_extrude(height = 3.2) dom_superformula_preset_2d(preset = "starfish", r = 26.0);',
    used_by_models: [
      { id: "bf01_gielis_starfish_planetary_spinner_bit_dock", title: "BF01: Gielis Starfish Planetary Spinner & Hex-Bit Dock" },
      { id: "ce01_diwali_lotus_diya_rangoli_wled_turret", title: "CE01: Diwali Blooming Lotus Diya & Rangoli Mandala" },
    ],
  },
  {
    id: "dom_phyllotaxis_layout",
    domain: "Organic Curves",
    source_path: "lib/domains/organic_curves.scad",
    legacy_alias: "",
    summary:
      "Fibonacci golden-angle (137.508 deg) Vogel phyllotaxis spiral distributor positioning child geometry and exposing $phyl_idx, $phyl_r, $phyl_ang, $phyl_x, and $phyl_y.",
    snippet_z0:
      "dom_phyllotaxis_layout(count = 13, c_scale = 3.2) cylinder(h = 2.4, r1 = 1.2, r2 = 2.0, $fn = 16);",
    snippet_bosl2:
      "dom_phyllotaxis_acupressure_pad_3d(count = 21, c_scale = 2.4, pip_r = 1.35, pip_h = 1.2);",
    used_by_models: [
      { id: "sp03_fibonacci_seed_propagation_station", title: "SP03: Fibonacci Seed-Depth Dibbler & Propagation Station" },
      { id: "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", title: "BF02: Phyllotaxis Sunflower Acupressure Gyro Caddy" },
    ],
  },
  {
    id: "vit_spec",
    domain: "Sourced Vitamins",
    source_path: "lib/domains/vitamins_specs.scad",
    legacy_alias: "",
    summary:
      "Immutable BOSL2 struct Value Object catalog (`28` calibrated specs: magnets, MagSafe, AirTag, Cherry MX, EC11, SSD1306 OLED, USB-C, ESP32, batteries, Decora, SD/MicroSD).",
    snippet_z0: 'spec = vit_spec("mag_8x3");\nbase_h = vit_val(spec, "min_septum_z"); // 5.80 mm',
    snippet_bosl2: 'vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");',
    used_by_models: [
      { id: "ecb01_lcars_desktop_control_deck", title: "ECB01: Angled LCARS Desktop Control Deck" },
      { id: "gt01_binoculars_eyeglass_pen_dock", title: "GT01: Kingfisher Binoculars Eyeglass Rest" },
      { id: "rf01_pocket_brick_handheld_fidget_pad", title: "RF01: 90s Pocket Brick Handheld Fidget Pad" },
    ],
  },
];

export function normalizeComponentsPayload(payload) {
  const rawList = Array.isArray(payload?.components) && payload.components.length
    ? payload.components
    : DEFAULT_DOMAIN_COMPONENTS;

  return rawList.map((item) => ({
    id: String(item.id || ""),
    domain: String(item.domain || "Mechanisms"),
    source_path: String(item.source_path || "lib/domains/std_domains.scad"),
    legacy_alias: String(item.legacy_alias || ""),
    summary: String(item.summary || ""),
    snippet_z0: String(item.snippet_z0 || `${item.id}();`),
    snippet_bosl2: String(item.snippet_bosl2 || item.snippet_z0 || `${item.id}();`),
    spec_badge: String(item.spec_badge || ""),
    used_by_models: Array.isArray(item.used_by_models) ? item.used_by_models : [],
  }));
}

export function filterDomainComponents(components = [], { domain = "all", query = "" } = {}) {
  const q = String(query || "").trim().toLowerCase();
  return components.filter((comp) => {
    if (domain && domain !== "all" && comp.domain !== domain) {
      return false;
    }
    if (!q) return true;
    const haystack = [
      comp.id,
      comp.domain,
      comp.legacy_alias,
      comp.summary,
      comp.source_path,
      comp.spec_badge,
      ...(comp.used_by_models || []).map((m) => `${m.id} ${m.title}`),
    ]
      .join(" ")
      .toLowerCase();
    return q.split(/\s+/).every((tok) => haystack.includes(tok));
  });
}

export function resolveComponentSnippet(component, apiMode = "z0") {
  if (!component) return "";
  const header = "include <domains/std_domains.scad>\n\n";
  const body = apiMode === "bosl2" ? component.snippet_bosl2 || component.snippet_z0 : component.snippet_z0;
  return `${header}${body}`;
}

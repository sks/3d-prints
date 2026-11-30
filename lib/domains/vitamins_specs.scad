// ============================================================================
// Domain Value Objects: Sourced Hardware & Everyday Vitamin Specifications
// (lib/domains/vitamins_specs.scad)
// ============================================================================
// Immutable BOSL2 struct Value Objects (`vit_spec`, `vit_val`, `vit_assert_range`,
// `vit_min_septum_z`) encoding real-world everyday item and electronic hardware
// tolerances synchronized with `SOURCED_HARDWARE_SPECS` in `scripts/scad_utils.py`.
// ============================================================================

include <../fdm_std.scad>

// List of all registered vitamin specification IDs
function vit_catalog_ids() = [
    "mag_8x3",
    "mag_6x2",
    "magsafe_puck",
    "airtag",
    "iso_id1_card",
    "business_card",
    "sticky_pad_3x3",
    "hex_bit_quarter",
    "battery_aa",
    "battery_aaa",
    "battery_18650",
    "cherry_mx_1u",
    "ec11_encoder",
    "oled_096_ssd1306",
    "usbc_port",
    "esp32_devkitc",
    "esp32_c3_supermini",
    "rpi_4_5",
    "nvme_2280_enclosure",
    "fan_120mm",
    "nema_decora",
    "ntag215_sticker",
    "ws2812b_strip",
    "sd_full",
    "microsd",
    "pen_silo",
    "stylus_apple",
    "scotch_tape_1in",
    "tealight_candle"
];

//! @component vit_spec
//! @domain Sourced Vitamins
//! @summary Returns an immutable BOSL2 struct Value Object containing nominal dimensions, printable clearance bounds, and septum invariants for a sourced COTS vitamin.
//! @snippet_z0 spec = vit_spec("mag_8x3"); floor_z = vit_val(spec, "min_septum_z");
//! @snippet_bosl2 d_bore = vit_val("magsafe_puck", "recommended");
function vit_spec(id) =
    (id == "mag_8x3") ? struct_set([], [
        "id", "mag_8x3", "name", "8x3 mm Neodymium Disc Magnet", "category", "magnet",
        "nominal_d", 8.0, "nominal_h", 3.0, "recommended", 8.28, "pocket_h", 3.20,
        "fit_min", 8.15, "fit_max", 8.40, "cone_apex_z", 5.08, "min_septum_z", 5.80,
        "source", "Supermagnete Ø8x3 mm press-fit + 45° conical vault roof"
    ]) :
    (id == "mag_6x2") ? struct_set([], [
        "id", "mag_6x2", "name", "6x2 mm Neodymium Disc Magnet", "category", "magnet",
        "nominal_d", 6.0, "nominal_h", 2.0, "recommended", 6.28, "pocket_h", 2.20,
        "fit_min", 6.15, "fit_max", 6.40, "cone_apex_z", 3.63, "min_septum_z", 4.60,
        "source", "Supermagnete Ø6x2 mm press-fit + 45° conical vault roof"
    ]) :
    (id == "magsafe_puck") ? struct_set([], [
        "id", "magsafe_puck", "name", "Apple MagSafe Charger Puck", "category", "charging",
        "nominal_d", 56.0, "nominal_h", 4.0, "recommended", 56.4, "pocket_h", 4.20,
        "fit_min", 56.0, "fit_max", 57.5, "cord_w", 6.5,
        "source", "Apple Accessory Design Guidelines MagSafe Puck (56.0 x 4.0 mm)"
    ]) :
    (id == "airtag") ? struct_set([], [
        "id", "airtag", "name", "Apple AirTag Tracker", "category", "everyday",
        "nominal_d", 31.9, "nominal_h", 8.0, "recommended", 32.35, "pocket_h", 6.80,
        "fit_min", 32.0, "fit_max", 32.8,
        "source", "Apple AirTag (31.9 x 8.0 mm) compliant snap pocket"
    ]) :
    (id == "iso_id1_card") ? struct_set([], [
        "id", "iso_id1_card", "name", "ISO/IEC 7810 ID-1 Credit/Badge Card", "category", "everyday",
        "nominal_w", 53.98, "nominal_l", 85.60, "nominal_t", 0.76,
        "recommended", 55.2, "recommended_w", 55.2, "recommended_l", 86.8,
        "fit_min", 54.5, "fit_max", 56.5,
        "source", "ISO/IEC 7810 ID-1 standard card (53.98 x 85.60 x 0.76 mm)"
    ]) :
    (id == "business_card") ? struct_set([], [
        "id", "business_card", "name", "Standard 3.5x2 in Business / Trading Card", "category", "everyday",
        "nominal_w", 88.9, "nominal_l", 50.8, "recommended", 94.0,
        "fit_min", 92.0, "fit_max", 96.5,
        "source", "US/EU Business & Trading Card bay width"
    ]) :
    (id == "sticky_pad_3x3") ? struct_set([], [
        "id", "sticky_pad_3x3", "name", "3x3-inch Post-it Sticky Note Pad", "category", "everyday",
        "nominal_w", 76.2, "recommended", 78.0, "fit_min", 77.0, "fit_max", 80.5,
        "source", "3M Post-it 3x3 in (76.2 x 76.2 mm) pad bay"
    ]) :
    (id == "hex_bit_quarter") ? struct_set([], [
        "id", "hex_bit_quarter", "name", "1/4-inch (6.35 mm) Hex Screwdriver Bit", "category", "tools",
        "nominal_af", 6.35, "recommended", 6.60, "fit_min", 6.45, "fit_max", 6.80, "depth", 11.0,
        "source", "DIN 3126 / ISO 1173 1/4-inch hex drive bit"
    ]) :
    (id == "battery_aa") ? struct_set([], [
        "id", "battery_aa", "name", "AA Cylindrical Cell (IEC LR6)", "category", "power",
        "nominal_d", 14.2, "nominal_h", 50.5, "recommended", 14.8, "throat_w", 13.8,
        "fit_min", 14.5, "fit_max", 15.3,
        "source", "IEC 60086-2 LR6 AA cell envelope"
    ]) :
    (id == "battery_aaa") ? struct_set([], [
        "id", "battery_aaa", "name", "AAA Cylindrical Cell (IEC LR03)", "category", "power",
        "nominal_d", 10.5, "nominal_h", 44.5, "recommended", 11.0, "throat_w", 10.1,
        "fit_min", 10.7, "fit_max", 11.4,
        "source", "IEC 60086-2 LR03 AAA cell envelope"
    ]) :
    (id == "battery_18650") ? struct_set([], [
        "id", "battery_18650", "name", "18650 Lithium-Ion Cylindrical Cell", "category", "power",
        "nominal_d", 18.4, "nominal_h", 65.2, "recommended", 19.0, "throat_w", 17.6,
        "fit_min", 18.7, "fit_max", 19.6,
        "source", "Standard protected/unprotected 18650 Li-ion cell"
    ]) :
    (id == "cherry_mx_1u") ? struct_set([], [
        "id", "cherry_mx_1u", "name", "Cherry MX Mechanical Keyswitch (1u)", "category", "electronics",
        "cutout_w", 14.05, "latch_t", 1.50, "under_w", 14.50, "under_d", 15.80,
        "recommended", 19.05, "pitch", 19.05, "fit_min", 18.80, "fit_max", 19.30,
        "stem_boss_od", 5.50, "cross_w", 4.22, "cross_t", 1.36,
        "source", "Cherry MX Series Developer Datasheet (14.0 mm plate cutout, 19.05 mm 1u pitch)"
    ]) :
    (id == "ec11_encoder") ? struct_set([], [
        "id", "ec11_encoder", "name", "EC11 Rotary Encoder with Push Switch", "category", "electronics",
        "bushing_d", 7.0, "recommended", 7.25, "fit_min", 7.10, "fit_max", 7.50,
        "body_w", 12.4, "body_d", 13.5, "shaft_d", 6.0,
        "source", "Alps Alpine EC11 7mm threaded bushing rotary encoder"
    ]) :
    (id == "oled_096_ssd1306") ? struct_set([], [
        "id", "oled_096_ssd1306", "name", "0.96-inch SSD1306 I2C OLED Breakout", "category", "electronics",
        "pcb_w", 27.5, "pcb_h", 27.8, "viewport_w", 26.0, "viewport_h", 15.0,
        "hole_pitch_x", 23.0, "hole_pitch_y", 23.5, "recommended", 27.5,
        "fit_min", 26.5, "fit_max", 28.5,
        "source", "4-pin I2C 0.96-in 128x64 SSD1306 OLED module"
    ]) :
    (id == "usbc_port") ? struct_set([], [
        "id", "usbc_port", "name", "USB Type-C Receptacle & Overmold Plug Clearance", "category", "electronics",
        "plug_w", 8.4, "plug_h", 2.6, "overmold_w", 12.6, "overmold_h", 6.8,
        "recommended", 14.0, "port_w", 14.0, "port_h", 9.0,
        "fit_min", 12.4, "fit_max", 16.0,
        "source", "USB-IF Type-C Cable & Overmold Housing Envelope"
    ]) :
    (id == "esp32_devkitc") ? struct_set([], [
        "id", "esp32_devkitc", "name", "ESP32 DevKitC / NodeMCU-32S Development Board", "category", "electronics",
        "pcb_l", 51.5, "pcb_w", 28.0, "hole_pitch_x", 48.0, "hole_pitch_y", 25.4,
        "screw", "M2.5", "recommended", 48.0, "fit_min", 47.5, "fit_max", 48.5,
        "source", "Espressif ESP32-DevKitC V4 mechanical footprint (48.0 x 25.4 mm M2.5 mounts)"
    ]) :
    (id == "esp32_c3_supermini") ? struct_set([], [
        "id", "esp32_c3_supermini", "name", "ESP32-C3 SuperMini Compact MCU", "category", "electronics",
        "pcb_l", 22.52, "pcb_w", 18.0, "pocket_l", 23.5, "pocket_w", 18.8, "pocket_h", 3.2,
        "recommended", 23.5, "fit_min", 23.0, "fit_max", 24.5,
        "source", "ESP32-C3 SuperMini USB-C Wi-Fi/BLE breakout"
    ]) :
    (id == "rpi_4_5") ? struct_set([], [
        "id", "rpi_4_5", "name", "Raspberry Pi 4B / 5B Standard Hat Footprint", "category", "electronics",
        "pcb_l", 85.0, "pcb_w", 56.0, "hole_pitch_x", 58.0, "hole_pitch_y", 49.0,
        "screw", "M2.5", "recommended", 58.0, "fit_min", 57.6, "fit_max", 58.4,
        "source", "Raspberry Pi Mechanical Specification (58.0 x 49.0 mm M2.5 mounting grid)"
    ]) :
    (id == "nvme_2280_enclosure") ? struct_set([], [
        "id", "nvme_2280_enclosure", "name", "M.2 2280 NVMe External USB-C SSD Enclosure", "category", "electronics",
        "enclosure_l", 105.0, "enclosure_w", 36.0, "recommended", 15.0,
        "fit_min", 13.0, "fit_max", 17.5,
        "source", "Standard aluminum M.2 2280 NVMe USB-C SSD enclosure thickness bay"
    ]) :
    (id == "fan_120mm") ? struct_set([], [
        "id", "fan_120mm", "name", "120 mm PC / Server Cooling Fan", "category", "electronics",
        "frame_w", 120.0, "hole_pitch", 105.0, "screw", "M4", "bore_d", 114.0,
        "recommended", 105.0, "fit_min", 104.5, "fit_max", 105.5,
        "source", "ATX / Server 120x120x25 mm cooling fan (105.0 mm M4 hole centers)"
    ]) :
    (id == "nema_decora") ? struct_set([], [
        "id", "nema_decora", "name", "NEMA WD-6 Decora Rocker Wall Switch", "category", "mounting",
        "aperture_w", 33.6, "aperture_h", 67.0, "screw_pitch_y", 96.82,
        "recommended", 33.6, "fit_min", 33.1, "fit_max", 34.4,
        "source", "NEMA WD-6 Decora rectangular wall-plate aperture & 3.812-in screw spacing"
    ]) :
    (id == "ntag215_sticker") ? struct_set([], [
        "id", "ntag215_sticker", "name", "NTAG215 / NTAG213 25mm NFC Tag Sticker", "category", "electronics",
        "recommended", 26.5, "coin_d", 27.2, "compact_d", 19.0, "depth", 0.55,
        "fit_min", 18.5, "fit_max", 28.0,
        "source", "NTAG215 adhesive wet-inlay & PVC coin NFC tag"
    ]) :
    (id == "ws2812b_strip") ? struct_set([], [
        "id", "ws2812b_strip", "name", "WS2812B / SK6812 / COB Addressable LED Strip", "category", "electronics",
        "pcb_w", 10.0, "ip65_w", 12.0, "recommended", 12.4, "channel_depth", 3.0,
        "diffuser_h", 0.80, "fit_min", 10.4, "fit_max", 13.0,
        "source", "10mm/12mm IP30/IP65 WS2812B & COB WLED strip + 4-layer 0.8mm PLA diffuser"
    ]) :
    (id == "sd_full") ? struct_set([], [
        "id", "sd_full", "name", "Full-Size SD Memory Card", "category", "everyday",
        "nominal_w", 24.0, "nominal_t", 2.1, "slot_w", 25.0, "slot_t", 2.65, "slot_depth", 13.0,
        "recommended", 25.0, "fit_min", 24.5, "fit_max", 25.8,
        "source", "SD Association Full-Size SD Card (24.0 x 32.0 x 2.1 mm)"
    ]) :
    (id == "microsd") ? struct_set([], [
        "id", "microsd", "name", "MicroSD (TransFlash) Memory Card", "category", "everyday",
        "nominal_w", 11.0, "nominal_t", 1.0, "slot_w", 11.8, "slot_t", 1.65, "slot_depth", 8.5,
        "recommended", 11.8, "fit_min", 11.4, "fit_max", 12.4,
        "source", "SD Association MicroSD Card (11.0 x 15.0 x 1.0 mm)"
    ]) :
    (id == "pen_silo") ? struct_set([], [
        "id", "pen_silo", "name", "Everyday Pen / Marker / Hobby Knife Silo", "category", "everyday",
        "recommended", 12.8, "fit_min", 11.0, "fit_max", 15.0,
        "source", "Standard ballpoint, rollerball, Sharpie & craft knife barrel bore"
    ]) :
    (id == "stylus_apple") ? struct_set([], [
        "id", "stylus_apple", "name", "Apple Pencil / Tablet Stylus Cradle", "category", "everyday",
        "nominal_d", 8.9, "recommended", 9.8, "fit_min", 9.2, "fit_max", 11.0,
        "source", "Apple Pencil (2nd Gen / Pro 8.9 mm barrel + magnetic flat)"
    ]) :
    (id == "scotch_tape_1in") ? struct_set([], [
        "id", "scotch_tape_1in", "name", "1-inch (25.4 mm) Scotch / Washi Tape Core", "category", "everyday",
        "nominal_d", 25.4, "tape_w", 19.0, "recommended", 25.2, "bay_w", 21.0,
        "fit_min", 24.8, "fit_max", 25.6,
        "source", "Standard 1-inch ID desktop & washi tape core"
    ]) :
    (id == "tealight_candle") ? struct_set([], [
        "id", "tealight_candle", "name", "IKEA GLIMMA / Dollar Store Standard Tealight Candle Cup", "category", "everyday",
        "nominal_d", 38.0, "cup_h", 15.5, "led_h", 18.0, "recommended", 39.2,
        "airgap_h", 1.4, "max_wall_h", 8.5, "fit_min", 38.5, "fit_max", 41.0,
        "source", "IKEA GLIMMA (500.979.95 / 803.889.45) & Dollar Store 38.0 x 15.5 mm aluminum-cup / LED tealight"
    ]) :
    assert(false, str("Unknown vitamin spec ID: '", id, "'. Check vit_catalog_ids()."));

// Read a key from either a BOSL2 struct Value Object or a string vitamin ID
function vit_val(spec_or_id, key, default = undef) =
    let(s = is_string(spec_or_id) ? vit_spec(spec_or_id) : spec_or_id)
    struct_val(s, key, default);

// Minimum safe top cavity floor Z height above an underside magnet pocket (>= 0.60 mm solid septum)
function vit_min_septum_z(mag_id_or_d = "mag_8x3") =
    is_string(mag_id_or_d)
        ? vit_val(mag_id_or_d, "min_septum_z", 5.80)
        : ((mag_id_or_d >= 7.2) ? 5.80 : 4.60);

// Validate a Customizer parameter value against a vitamin Value Object's [fit_min, fit_max] bounds
module vit_assert_range(val, id, param_name = undef) {
    s   = vit_spec(id);
    lo  = struct_val(s, "fit_min");
    hi  = struct_val(s, "fit_max");
    lbl = is_undef(param_name) ? id : param_name;
    assert(
        val >= lo && val <= hi,
        str(lbl, " (", val, " mm) outside calibrated fit range [", lo, ", ", hi, "] mm for ", struct_val(s, "name"))
    );
}

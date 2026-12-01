#!/usr/bin/env python3
"""Data models, printer bed presets, color palettes, and sourced hardware specifications."""

from __future__ import annotations

import os
import re
from dataclasses import asdict, dataclass, field

DEFAULT_CONTAINER_IMAGE = os.environ.get("OPENSCAD_IMAGE", "openscad/openscad:dev")

PRINTER_BEDS: dict[str, tuple[float, float, float]] = {
    "bambu-p1s": (256.0, 256.0, 256.0),
    "bambu-p1p": (256.0, 256.0, 256.0),
    "bambu-x1c": (256.0, 256.0, 256.0),
    "bambu-a1": (256.0, 256.0, 256.0),
    "bambu-a1-mini": (180.0, 180.0, 180.0),
    "prusa-mk4": (250.0, 210.0, 220.0),
    "ender3": (220.0, 220.0, 250.0),
}

EXCLUDED_DISCOVERY_DIRS = {"build", "output", "node_modules", "__pycache__", "lib", "site", "scripts"}

Vertex = tuple[float, float, float]
Triangle = tuple[Vertex, Vertex, Vertex]


@dataclass
class MeshMetrics:
    tris: int = 0
    vertices: int = 0
    shells: int = 0
    open_edges: int = 0
    non_manifold_edges: int = 0
    degenerate_tris: int = 0
    is_watertight: bool = False
    volume_mm3: float = 0.0
    volume_cm3: float = 0.0
    total_area_mm2: float = 0.0
    bed_area_mm2: float = 0.0
    steep_overhang_mm2: float = 0.0
    min_cavity_roof_mm: float | None = None
    mid_air_islands: int = 0
    min_z0_island_area_mm2: float | None = None
    bbox_min: tuple[float, float, float] = (0.0, 0.0, 0.0)
    bbox_max: tuple[float, float, float] = (0.0, 0.0, 0.0)
    size_mm: tuple[float, float, float] = (0.0, 0.0, 0.0)

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class ValidationResult:
    target_id: str
    source_file: str
    variant: str
    defines: list[str] = field(default_factory=list)
    stl_path: str | None = None
    compile_ok: bool = False
    dfm_ok: bool = False
    passed: bool = False
    elapsed_sec: float = 0.0
    warnings: list[str] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)
    dfm_issues: list[str] = field(default_factory=list)
    supports_hint: str = "Unknown"
    metrics: MeshMetrics = field(default_factory=MeshMetrics)

    def to_dict(self) -> dict:
        d = asdict(self)
        d["metrics"] = self.metrics.to_dict()
        return d


def resolve_bed_size(bed_str: str | None, printer: str | None) -> tuple[float, float, float]:
    if bed_str:
        parts = [float(x.strip()) for x in bed_str.split(",")]
        if len(parts) != 3 or any(v <= 0 for v in parts):
            raise ValueError(f"Invalid --bed '{bed_str}'; expected positive X,Y,Z in mm (e.g. 256,256,256)")
        return (parts[0], parts[1], parts[2])
    if printer:
        key = printer.strip().lower()
        if key not in PRINTER_BEDS:
            valid = ", ".join(sorted(PRINTER_BEDS))
            raise ValueError(f"Unknown printer preset '{printer}'. Valid presets: {valid}")
        return PRINTER_BEDS[key]
    return PRINTER_BEDS["bambu-p1s"]


KNOWN_SCAD_COLORS: dict[str, tuple[str, str, str]] = {
    "ST_HULL_DARK": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "ST_HULL_GREY": ("hull_grey", "Starfleet Grey", "#64748b"),
    "ST_STAR_SILVER": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "ST_LCARS_GOLD": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "ST_LCARS_AMBER": ("lcars_amber", "Operations Amber", "#f97316"),
    "ST_CMD_RED": ("cmd_red", "Command Red", "#ef4444"),
    "ST_SCI_BLUE": ("sci_blue", "Sciences Blue", "#0284c7"),
    "ST_WARP_CYAN": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "ST_LCARS_VIOLET": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "ST_BORG_GREEN": ("borg_green", "Borg Emerald", "#10b981"),
    "ST_BAJOR_COPPER": ("bajor_copper", "Bajoran Copper", "#d97706"),
    "ER_EXPANSE_SLATE": ("expanse_slate", "Rocinante Slate", "#334155"),
    "ER_NOSTROMO_OLIVE": ("nostromo_olive", "Nostromo Olive", "#4d7c0f"),
    "ER_TRON_CYAN": ("tron_cyan", "Tron Legacy Cyan", "#06b6d4"),
    "ER_N7_CRIMSON": ("n7_crimson", "Alliance N7 Crimson", "#dc2626"),
    "ER_DIFFUSER_WHITE": ("diffuser_white", "Opal Diffuser White", "#f8fafc"),
    "AMB_BASE_COLOR": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "AMB_TEXT_COLOR": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "CLR_HULL_DARK": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "CLR_SLATE_GREY": ("hull_grey", "Starfleet Grey", "#64748b"),
    "CLR_SLATE_FRAME": ("slate_frame", "Slate Frame", "#334155"),
    "CLR_SILVER": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "CLR_ACCENT_GOLD": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "CLR_ACCENT_AMBER": ("lcars_amber", "Operations Amber", "#f97316"),
    "CLR_SIGNAL_RED": ("cmd_red", "Command Red", "#ef4444"),
    "CLR_CRIMSON": ("n7_crimson", "Alliance N7 Crimson", "#dc2626"),
    "CLR_OCEAN_BLUE": ("sci_blue", "Sciences Blue", "#0284c7"),
    "CLR_ACCENT_CYAN": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "CLR_TRON_CYAN": ("tron_cyan", "Tron Legacy Cyan", "#06b6d4"),
    "CLR_VIOLET": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "CLR_EMERALD": ("borg_green", "Borg Emerald", "#10b981"),
    "CLR_OLIVE": ("nostromo_olive", "Nostromo Olive", "#4d7c0f"),
    "CLR_COPPER": ("bajor_copper", "Bajoran Copper", "#d97706"),
    "CLR_DIFFUSER_WHITE": ("diffuser_white", "Opal Diffuser White", "#f8fafc"),
    "VICE_ARMOR_DARK": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "VICE_SLATE": ("slate_frame", "Slate Frame", "#334155"),
    "VICE_STEEL_SILVER": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "VICE_OCEAN_CYAN": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "VICE_SUNSET_GOLD": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "VICE_SUNSET_AMBER": ("lcars_amber", "Operations Amber", "#f97316"),
    "VICE_NEON_PINK": ("kawaii_pink", "Kawaii Blush Pink", "#ff5c8a"),
    "VICE_WANTED_RED": ("cmd_red", "Command Red", "#ef4444"),
    "VICE_DIFFUSER": ("diffuser_white", "Opal Diffuser White", "#f8fafc"),
    "RETRO_SHELL_DARK": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "RETRO_CART_GREY": ("hull_grey", "Starfleet Grey", "#64748b"),
    "RETRO_SILVER": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "RETRO_LCD_GREEN": ("borg_green", "Borg Emerald", "#10b981"),
    "RETRO_ACTION_RED": ("cmd_red", "Command Red", "#ef4444"),
    "RETRO_GOLD": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "RETRO_MECHA_BLUE": ("sci_blue", "Sciences Blue", "#0284c7"),
    "RETRO_CYBER_CYAN": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "RETRO_ATOMIC_VIOLET": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "#1e293b": ("hull_dark", "Hull Charcoal", "#1e293b"),
    "#334155": ("slate_frame", "Slate Frame", "#334155"),
    "#64748b": ("hull_grey", "Starfleet Grey", "#64748b"),
    "#e2e8f0": ("star_silver", "Starfleet Silver", "#e2e8f0"),
    "#e3e6ea": ("silver_wings", "Filigree Silver", "#E3E6EA"),
    "#f8fafc": ("ivory_white", "Ivory White", "#f8fafc"),
    "#f59e0b": ("lcars_gold", "LCARS Gold", "#f59e0b"),
    "#eab308": ("sun_gold", "Sun Gold", "#eab308"),
    "#d4af37": ("metallic_gold", "Metallic Gold", "#D4AF37"),
    "#daa520": ("antique_gold", "Antique Gold", "#DAA520"),
    "#f97316": ("lcars_amber", "Operations Amber", "#f97316"),
    "#d97706": ("bajor_copper", "Bajoran Copper", "#d97706"),
    "#ef4444": ("cmd_red", "Command Red", "#ef4444"),
    "#dc2626": ("n7_crimson", "Alliance N7 Crimson", "#dc2626"),
    "#f43f5e": ("planet_crimson", "Planet Crimson", "#f43f5e"),
    "#0284c7": ("sci_blue", "Sciences Blue", "#0284c7"),
    "#0d9488": ("carrier_teal", "Carrier Teal", "#0d9488"),
    "#06b6d4": ("tron_cyan", "Tron Legacy Cyan", "#06b6d4"),
    "#22d3ee": ("warp_cyan", "Warp Cyan", "#22d3ee"),
    "#a855f7": ("lcars_violet", "Dilithium Violet", "#a855f7"),
    "#10b981": ("borg_green", "Borg Emerald", "#10b981"),
    "#4d7c0f": ("nostromo_olive", "Nostromo Olive", "#4d7c0f"),
    "#1e1e24": ("obsidian_ink", "Obsidian Ink", "#1e1e24"),
    "#ffffff": ("pure_white", "Pure White", "#ffffff"),
    "#ff9933": ("india_saffron", "India Saffron", "#ff9933"),
    "#138808": ("india_green", "India Emerald Green", "#138808"),
    "#000080": ("ashoka_navy", "Ashoka Chakra Navy", "#000080"),
    "#ff5c8a": ("kawaii_pink", "Kawaii Blush Pink", "#ff5c8a"),
    "#ff758f": ("pastel_blush", "Pastel Blush Pink", "#ff758f"),
    "#ffcc00": ("golden_yellow", "Golden Yellow", "#ffcc00"),
    "#9b1b30": ("roaring_crimson", "Roaring Crimson", "#9b1b30"),
    "#b22234": ("old_glory_red", "Old Glory Red", "#b22234"),
    "#3c3b6e": ("union_navy", "Union Star Navy", "#3c3b6e"),
    "#00008b": ("aussie_royal_blue", "Southern Cross Navy", "#00008b"),
    "#ff0000": ("outback_red", "Outback Scarlet Red", "#ff0000"),
    "#ce1124": ("st_george_red", "St George Cross Red", "#ce1124"),
    "#f4a261": ("lion_golden_tan", "Royal Lion Golden Tan", "#f4a261"),
    "#fff3e0": ("cream_muzzle", "Warm Cream Muzzle", "#fff3e0"),
    "#800f2f": ("royal_burgundy", "Royal Burgundy", "#800f2f"),
    "#fcdc04": ("uganda_sun_yellow", "Uganda Sunshine Yellow", "#fcdc04"),
    "#d90000": ("uganda_flag_red", "Uganda Brotherhood Red", "#d90000"),
    "#4a4e69": ("crane_beak_slate", "Crane Spear-Beak Slate", "#4a4e69"),
}

BAMBU_FILAMENT_SUGGESTIONS: dict[str, str] = {
    "hull_dark": "Bambu Matte Charcoal PLA (11101)",
    "slate_frame": "Bambu Matte Ash Grey PLA (11102)",
    "expanse_slate": "Bambu Matte Ash Grey PLA (11102)",
    "hull_grey": "Bambu Basic Blue Grey PLA (10602)",
    "star_silver": "Bambu Silk Silver PLA (13109)",
    "silver_wings": "Bambu Silk Silver PLA (13109)",
    "ivory_white": "Bambu Matte Ivory White PLA (11100)",
    "diffuser_white": "Bambu Basic Jade White PLA (10100)",
    "lcars_gold": "Bambu Silk Gold PLA (13401)",
    "sun_gold": "Bambu Silk Gold PLA (13401)",
    "metallic_gold": "Bambu Silk Gold PLA (13401)",
    "antique_gold": "Bambu Bronze / Gold Silk PLA (13401)",
    "lcars_amber": "Bambu Basic Orange PLA (10300)",
    "bajor_copper": "Bambu Silk Copper PLA (13801)",
    "cmd_red": "Bambu Matte Scarlet Red PLA (11200)",
    "n7_crimson": "Bambu Matte Crimson Red PLA (11200)",
    "planet_crimson": "Bambu Matte Scarlet Red PLA (11200)",
    "sci_blue": "Bambu Basic Marine Blue PLA (10601)",
    "carrier_teal": "Bambu Basic Turquoise / Cyan PLA (10603)",
    "tron_cyan": "Bambu Basic Cyan PLA (10603)",
    "warp_cyan": "Bambu Translucent / Basic Cyan PLA (10603)",
    "lcars_violet": "Bambu Basic Purple PLA (10700)",
    "borg_green": "Bambu Basic Bambu Green PLA (10501)",
    "nostromo_olive": "Bambu Matte Dark Green PLA (11501)",
}

# Canonical sourced real-world everyday item & hardware specifications:
# param_name -> (min_mm, max_mm, nominal_mm, description)
SOURCED_HARDWARE_SPECS: dict[str, tuple[float, float, float, str]] = {
    "magsafe_puck_d": (56.0, 57.5, 56.4, "Apple MagSafe charger puck (56.0 mm nominal OD)"),
    "card_inner_w": (54.5, 56.5, 55.2, "ISO/IEC 7810 ID-1 credit card width (53.98 mm + clearance)"),
    "card_inner_l": (86.0, 88.5, 86.8, "ISO/IEC 7810 ID-1 credit card length (85.60 mm + clearance)"),
    "airtag_d": (32.0, 32.8, 32.35, "Apple AirTag diameter (31.9 mm nominal + snap clearance)"),
    "hex_bit_af": (6.45, 6.80, 6.60, "1/4-inch (6.35 mm) hex screwdriver bit socket across-flats"),
    "aa_bore_d": (14.5, 15.3, 14.8, "AA battery diameter (14.2-14.5 mm nominal + clearance)"),
    "aaa_bore_d": (10.7, 11.4, 11.0, "AAA battery diameter (10.5 mm nominal + clearance)"),
    "pad_inner_span": (77.0, 80.5, 78.0, "3x3-inch (76.2 x 76.2 mm) Post-it sticky note pad"),
    "card_bay_w": (92.0, 96.5, 94.0, "3.5x2-inch (88.9 x 50.8 mm) business/playing card width"),
    "tape_core_d": (24.8, 25.6, 25.2, "Standard 1-inch (25.4 mm) Scotch/Washi tape core ID"),
    "vial_bore_d": (16.2, 17.2, 16.5, "Standard 16.0 mm lip-balm / pocket mist tube"),
    "gauge_tube_d": (18.0, 26.0, 20.0, "Archimedes buoyancy float sight-tube bore (>=18 mm for PLA float)"),
    "pen_bore_d": (11.0, 15.0, 12.6, "Standard pen / marker / hobby-knife silo bore"),
    "stylus_d": (9.2, 11.0, 9.8, "Apple Pencil / tablet stylus cradle diameter (8.9 mm nominal)"),
    "thumb_bore_d": (21.0, 25.0, 22.5, "Ergonomic adult thumb ring bore"),
    "key_pitch": (18.8, 19.3, 19.05, "Standard Cherry MX 1u keyswitch center-to-center pitch (19.05 mm / 0.75 in)"),
    "hole_pitch": (104.5, 105.5, 105.0, "Standard 120 mm PC/server fan M4 screw hole spacing (105.0 mm)"),
    "decora_w": (33.1, 34.4, 33.6, "NEMA Decora rocker switch aperture width (33.3 mm + clearance)"),
    "decora_h": (66.4, 67.8, 67.0, "NEMA Decora rocker switch aperture height (66.7 mm + clearance)"),
    "screw_pitch_y": (96.3, 97.3, 96.8, "NEMA Decora wall-plate 6-32 screw spacing (3.812 in = 96.82 mm)"),
    "slot_w": (13.0, 17.5, 15.0, "M.2 2280 NVMe external SSD enclosure thickness bay (13-17 mm)"),
}

SOURCED_HARDWARE_PATTERNS: list[tuple[re.Pattern[str], tuple[float, float, float, str]]] = [
    (re.compile(r"(?:^|_)magsafe(?:_puck)?_d$"), SOURCED_HARDWARE_SPECS["magsafe_puck_d"]),
    (re.compile(r"(?:^|_)airtag_d$"), SOURCED_HARDWARE_SPECS["airtag_d"]),
    (re.compile(r"(?:^|_)hex_bit_af$"), SOURCED_HARDWARE_SPECS["hex_bit_af"]),
    (re.compile(r"(?:^|_)aa_bore_d$"), SOURCED_HARDWARE_SPECS["aa_bore_d"]),
    (re.compile(r"(?:^|_)aaa_bore_d$"), SOURCED_HARDWARE_SPECS["aaa_bore_d"]),
    (re.compile(r"(?:^|_)tape_core_d$"), SOURCED_HARDWARE_SPECS["tape_core_d"]),
    (re.compile(r"(?:^|_)pen_bore_d$"), SOURCED_HARDWARE_SPECS["pen_bore_d"]),
    (re.compile(r"(?:^|_)key_pitch$"), SOURCED_HARDWARE_SPECS["key_pitch"]),
    (re.compile(r"(?:^|_)decora_w$"), SOURCED_HARDWARE_SPECS["decora_w"]),
    (re.compile(r"(?:^|_)decora_h$"), SOURCED_HARDWARE_SPECS["decora_h"]),
    (
        re.compile(r"(?:^|_)tealight(?:_bore|_cup)?_d$"),
        (38.5, 41.0, 39.2, "IKEA GLIMMA / Dollar Store standard 38.0 x 15.5 mm tealight candle cup (+0.6 mm radial clearance)"),
    ),
]


def match_sourced_hardware_spec(param_name: str) -> tuple[float, float, float, str] | None:
    """Return (min_mm, max_mm, nominal_mm, description) if param_name matches a sourced hardware spec."""
    exact = SOURCED_HARDWARE_SPECS.get(param_name)
    if exact is not None:
        return exact
    low = param_name.lower()
    for pat, spec in SOURCED_HARDWARE_PATTERNS:
        if pat.search(low):
            return spec
    return None


SOURCED_HARDWARE_BORE_SPECS: list[tuple[str, float, float, str]] = [
    ("1/4\" Hex Screwdriver Bit (6.35 mm AF)", 6.45, 6.85, "hex_bit_af = 6.60 mm"),
    ("6x2 mm Neodymium Disc Magnet", 6.15, 6.42, "st_mag_pocket_bottom(6.28, 2.2)"),
    ("8x3 mm Neodymium Disc Magnet", 8.15, 8.45, "st_mag_pocket_bottom(8.28, 3.2)"),
    ("AAA Battery Silo (10.5 mm nominal)", 10.65, 11.25, "aaa_bore_d = 10.8..11.0 mm (+0.3..0.5 mm clearance)"),
    ("AA Battery Silo (14.2 mm nominal)", 14.55, 15.10, "aa_bore_d = 14.8 mm (+0.6 mm clearance)"),
    ("16340 / CR123A Cell Silo (16.0 mm nominal)", 16.30, 16.80, "cell_16340_bore_d = 16.5 mm"),
    ("18650 Lithium Cell Silo (18.0 mm nominal)", 18.30, 18.85, "cell_18650_bore_d = 18.5 mm"),
    ("CR2032 / CR2025 Button Cell (20.0 mm nominal)", 20.15, 20.65, "cr2032_bore_d = 20.4 mm"),
    ("21700 Lithium Cell Silo (21.0 mm nominal)", 21.30, 21.85, "cell_21700_bore_d = 21.5 mm"),
    ("C Battery Silo (26.2 mm nominal)", 26.50, 27.20, "c_bore_d = 26.8 mm"),
    ("Apple AirTag Pocket (31.9 mm nominal)", 32.15, 32.65, "airtag_d = 32.35 mm"),
    ("D Battery Silo (34.2 mm nominal)", 34.45, 35.10, "d_bore_d = 34.7 mm"),
    ("IKEA GLIMMA / Dollar Store Tealight Candle Cup (38.0 mm nominal)", 38.50, 40.60, "tealight_bore_d = 39.2 mm"),
    ("Apple MagSafe Charger Puck (56.0 mm nominal)", 56.15, 56.75, "magsafe_puck_d = 56.4 mm"),
]


def match_3mf_cavity_hardware_spec(
    diameter_mm: float | None,
    size_xy_mm: tuple[float, float] | None = None,
) -> str | None:
    """Match a detected 3MF cavity diameter or rectangular pocket to a known real-world hardware standard."""
    if diameter_mm is not None:
        for label, lo, hi, scad_hint in SOURCED_HARDWARE_BORE_SPECS:
            if lo <= diameter_mm <= hi:
                return f"{label} -> {scad_hint}"
    if size_xy_mm is not None:
        sx, sy = sorted(size_xy_mm)
        if 17.2 <= sx <= 18.2 and 26.2 <= sy <= 27.2:
            return "9V (PP3) Battery Bay (17.5x26.5 mm nominal) -> bay_9v = [17.7, 26.7] mm"
        if 13.9 <= sx <= 14.3 and 13.9 <= sy <= 14.3:
            return "Cherry MX Switch Socket (14.0x14.0 mm) -> 14.05 x 14.05 mm on 19.05 mm pitch"
        if 54.5 <= sx <= 56.0 and 86.0 <= sy <= 88.0:
            return "ISO 7810 Credit/ID Card Bay (53.98x85.60 mm) -> 55.2 x 86.8 mm"
    return None

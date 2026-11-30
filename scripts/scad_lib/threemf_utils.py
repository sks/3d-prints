#!/usr/bin/env python3
"""Barrel re-exporting 3MF packaging (`threemf_packaging.py`) and 3MF reverse-engineering (`threemf_inspector.py`)."""

from __future__ import annotations

from .threemf_inspector import (
    detect_3mf_cavities,
    generate_scad_reference_from_3mf_inspection,
    inspect_3mf_package,
    parse_3mf,
)
from .threemf_packaging import (
    build_3mf_zip_bundle,
    build_combined_multi_part_plate_3mf,
    generate_3mf_guide_markdown,
    inspect_3mf_colors,
    normalize_single_color_3mf,
)

__all__ = [
    "build_3mf_zip_bundle",
    "build_combined_multi_part_plate_3mf",
    "detect_3mf_cavities",
    "generate_3mf_guide_markdown",
    "generate_scad_reference_from_3mf_inspection",
    "inspect_3mf_colors",
    "inspect_3mf_package",
    "normalize_single_color_3mf",
    "parse_3mf",
]

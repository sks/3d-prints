"""Parse colocated real-life functional storytelling & home-use metadata from OpenSCAD (.scad) headers.

Every `.scad` model in `models/` colocates its customer-facing functional story inside its leading
`//` header banner using five structured comment tags:
  - `// Real-Life Hook: <tagline>`
  - `// Problem Solved: <problem_solved>`
  - `// How to Use at Home: <how_to_use>`
  - `// What Fits: <what_fits>`
  - `// Best Spot at Home: <best_room>`
"""

from __future__ import annotations

from pathlib import Path
from typing import Any, Sequence

from .scad_parser import discover_scad_files

_HEADER_FIELD_MAP: tuple[tuple[str, str], ...] = (
    ("Real-Life Hook:", "tagline"),
    ("Problem Solved:", "problem_solved"),
    ("How to Use at Home:", "how_to_use"),
    ("What Fits:", "what_fits"),
    ("Best Spot at Home:", "best_room"),
)

_REPO_ROOT = Path(__file__).resolve().parent.parent.parent


def parse_scad_real_life_story(scad_source: str | Path) -> dict[str, str]:
    """Extract colocated real-life story tags from an OpenSCAD file path or source string."""
    if isinstance(scad_source, Path):
        text = scad_source.read_text(encoding="utf-8", errors="replace") if scad_source.exists() else ""
    else:
        text = str(scad_source or "")

    parsed: dict[str, str] = {}
    started_header = False
    for line in text.splitlines():
        stripped = line.strip()
        if not stripped:
            if started_header:
                break
            continue
        if not stripped.startswith("//"):
            break
        started_header = True
        body = stripped[2:].strip()
        for prefix, key in _HEADER_FIELD_MAP:
            if body.startswith(prefix):
                val = body[len(prefix) :].strip()
                if val:
                    parsed[key] = val
                break
    return parsed


def _find_model_scad_path(model_id: str, repo_root: Path = _REPO_ROOT) -> Path | None:
    """Locate `models/**/<model_id>.scad` in the repository."""
    if not model_id:
        return None
    models_dir = repo_root / "models"
    if not models_dir.exists():
        return None
    matches = list(models_dir.rglob(f"{model_id}.scad"))
    return matches[0] if matches else None


def load_colocated_real_life_stories(repo_root: Path = _REPO_ROOT) -> dict[str, dict[str, str]]:
    """Discover all `.scad` models under `models/` and return their colocated real-life stories."""
    stories: dict[str, dict[str, str]] = {}
    models_dir = repo_root / "models"
    if not models_dir.exists():
        return stories
    for scad_path in discover_scad_files([models_dir], repo_root):
        parsed = parse_scad_real_life_story(scad_path)
        if parsed:
            stories[scad_path.stem] = parsed
    return stories


def resolve_real_life_story(
    model_id: str,
    title: str = "",
    description: str = "",
    scad_code: str = "",
    scad_path: Path | None = None,
    mechanisms: Sequence[dict[str, Any]] | None = None,
    utilities: Sequence[dict[str, Any]] | None = None,
) -> dict[str, str]:
    """Return a customer-facing real-life functionality & home-use story parsed from the `.scad` file.

    Always returns a dictionary with:
    - ``tagline``: Engaging marketing-persona hook ("Why You'll Love Printing & Keeping It at Home")
    - ``problem_solved``: Concrete everyday problem or frustration this design solves
    - ``how_to_use``: Step-by-step instructions on how to print, assemble, and use it in daily life
    - ``what_fits``: Calibrated real-world items & optional hardware that fit the design
    - ``best_room``: Best rooms or surfaces at home to keep and use this print
    """
    parsed: dict[str, str] = {}
    if scad_code:
        parsed = parse_scad_real_life_story(scad_code)
    if len(parsed) < 5 and scad_path is not None and scad_path.exists():
        from_path = parse_scad_real_life_story(scad_path)
        parsed = {**from_path, **parsed}
    if len(parsed) < 5 and model_id:
        found_path = _find_model_scad_path(model_id)
        if found_path is not None:
            from_disk = parse_scad_real_life_story(found_path)
            parsed = {**from_disk, **parsed}

    required_keys = ("tagline", "problem_solved", "how_to_use", "what_fits", "best_room")
    if all(parsed.get(k) for k in required_keys):
        return {k: parsed[k] for k in required_keys}

    # Fallback synthesis for synthetic unit-test models without full colocated headers
    util_labels = [u.get("label", "") for u in (utilities or []) if u.get("label")]
    mech_labels = [m.get("label", "") for m in (mechanisms or []) if m.get("label")]
    clean_title = title or model_id.replace("_", " ").title()
    util_summary = ", ".join(util_labels[:3]) if util_labels else "everyday desk tools, cables, and accessories"
    mech_summary = " and ".join(mech_labels[:2]) if mech_labels else "tactile print-and-snap mechanical motion"

    return {
        "tagline": parsed.get("tagline")
        or f"Upgrade your home or workspace with the {clean_title}—combining {util_summary} with {mech_summary}.",
        "problem_solved": parsed.get("problem_solved")
        or (
            f"Eliminates desktop and home clutter around {util_summary} while replacing flimsy static plastic trays "
            f"with an engineered, tactile {mech_summary} mechanism you'll actually enjoy using every day."
        ),
        "how_to_use": parsed.get("how_to_use")
        or (
            f"Print flat on your Bambu Lab PEI plate with zero supports, snip any 0.4 mm first-layer breakaway tabs, "
            f"and snap the moving parts together. Keep it within arm's reach to organize {util_summary}."
        ),
        "what_fits": parsed.get("what_fits")
        or (util_summary.capitalize() + " + standard 8×3 mm neodymium base magnets."),
        "best_room": parsed.get("best_room") or "Home Office Desk, Maker Workbench & Living Room Shelf",
    }

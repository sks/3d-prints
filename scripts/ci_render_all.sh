#!/usr/bin/env bash
# ==============================================================================
# CI Batch Render & Validation Entrypoint
# Renders all .scad files in the repository (parts, modes, and assemblies) into
# STL, 3MF, and multi-angle PNG previews, and produces JSON + Markdown
# validation reports using a container-based OpenSCAD CLI (or in-container
# `openscad` when the CI job itself already runs inside an OpenSCAD container).
#
# Usage:
#   ./scripts/ci_render_all.sh [options] [scad_or_dir ...]
#
# Options:
#   --output-dir DIR       Output artifact directory (default: build/ci)
#   --image IMAGE          OpenSCAD container image (default: openscad/openscad:dev)
#   --formats LIST         Comma-separated formats: stl,3mf,png (default: stl,3mf,png)
#   --bed X,Y,Z            Target build volume in mm (default: 256,256,256)
#   --strict-dfm           Fail exit code on DFM advisories (Z!=0, >1 shell, bed size)
#                          in addition to compile/syntax/manifold failures
#   --local-openscad       Use host `openscad` directly instead of container wrapper
#   -h, --help             Show usage help
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

OUTPUT_DIR="${OUTPUT_DIR:-${REPO_ROOT}/build/ci}"
IMAGE="${OPENSCAD_IMAGE:-openscad/openscad:dev}"
FORMATS="${RENDER_FORMATS:-stl,3mf,png}"
ANGLES="${RENDER_ANGLES:-compact}"
BED="${PRINTER_BED:-256,256,256}"
STRICT_DFM=0
FORCE_LOCAL=0
TARGETS=()

usage() {
    sed -n '2,23p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --image)
            IMAGE="$2"
            shift 2
            ;;
        --formats)
            FORMATS="$2"
            shift 2
            ;;
        --angles)
            ANGLES="$2"
            shift 2
            ;;
        --bed)
            BED="$2"
            shift 2
            ;;
        --strict-dfm)
            STRICT_DFM=1
            shift
            ;;
        --local-openscad)
            FORCE_LOCAL=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            TARGETS+=("$1")
            shift
            ;;
    esac
done

cd "${REPO_ROOT}"
mkdir -p "${OUTPUT_DIR}/reports"

# Ensure upstream open-source OpenSCAD libraries (BOSL2, MCAD) are present in lib/
if [[ ! -f "${REPO_ROOT}/lib/BOSL2/std.scad" ]] && [[ -x "${SCRIPT_DIR}/install_libs.sh" ]]; then
    "${SCRIPT_DIR}/install_libs.sh"
fi
export OPENSCADPATH="${REPO_ROOT}/lib${OPENSCADPATH:+:${OPENSCADPATH}}"

# Decide whether we are already inside an OpenSCAD container (e.g. GitHub Actions
# `container: openscad/openscad:dev`) or should invoke containerized OpenSCAD via Docker/Podman.
CONTAINER_FLAGS=()
if [[ "${FORCE_LOCAL}" -eq 1 ]]; then
    echo "==> Mode: Local OpenSCAD CLI"
elif [[ -f "/.dockerenv" || -f "/run/.containerenv" ]] && command -v openscad >/dev/null 2>&1; then
    echo "==> Mode: Running inside OpenSCAD container ($(openscad --version 2>&1 | head -n1))"
else
    echo "==> Mode: Containerized OpenSCAD CLI (${IMAGE})"
    CONTAINER_FLAGS=(--use-container --container-image "${IMAGE}")
fi

echo "==> Step 1/2: Rendering all .scad models (${FORMATS}, angles=${ANGLES}) -> ${OUTPUT_DIR}"
python3 "${SCRIPT_DIR}/render_scad.py" \
    --output-dir "${OUTPUT_DIR}" \
    --formats "${FORMATS}" \
    --angles "${ANGLES}" \
    --discover-modes \
    "${CONTAINER_FLAGS[@]}" \
    "${TARGETS[@]}"

VALIDATE_EXTRA_FLAGS=()
if [[ "${STRICT_DFM}" -eq 0 ]]; then
    VALIDATE_EXTRA_FLAGS+=(--compile-only)
fi

echo ""
echo "==> Step 2/2: Validating .scad geometry & DFM printability"
VALIDATE_RC=0
python3 "${SCRIPT_DIR}/validate_scad.py" \
    --discover-modes \
    --bed "${BED}" \
    --json-report "${OUTPUT_DIR}/reports/validation.json" \
    --markdown-report "${OUTPUT_DIR}/reports/validation.md" \
    "${VALIDATE_EXTRA_FLAGS[@]}" \
    "${CONTAINER_FLAGS[@]}" \
    "${TARGETS[@]}" || VALIDATE_RC=$?

# Publish Markdown summaries to GitHub Actions Step Summary when running on GitHub Actions
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    {
        cat "${OUTPUT_DIR}/reports/validation.md"
        echo ""
        cat "${OUTPUT_DIR}/reports/RENDER_SUMMARY.md"
    } >> "${GITHUB_STEP_SUMMARY}"
fi

echo ""
echo "==> CI artifacts written to: ${OUTPUT_DIR}"
exit "${VALIDATE_RC}"

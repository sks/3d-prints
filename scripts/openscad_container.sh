#!/usr/bin/env bash
# ==============================================================================
# Containerized OpenSCAD CLI Wrapper
# Runs `openscad` inside an OCI container (Docker or Podman) with workspace
# volume mounting, host UID/GID mapping, and automatic headless Xvfb wrapping
# when rendering PNG images.
#
# Usage:
#   ./scripts/openscad_container.sh --version
#   ./scripts/openscad_container.sh -o build/ambigram.stl models/ambigram/ambigram.scad
#   ./scripts/openscad_container.sh --render --imgsize=1000,650 -o build/preview.png models/ambigram/ambigram.scad
#
# Environment Variables:
#   OPENSCAD_IMAGE    Container image (default: openscad/openscad:dev)
#   CONTAINER_ENGINE  Container CLI: docker | podman (auto-detected if unset)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
IMAGE="${OPENSCAD_IMAGE:-openscad/openscad:dev}"

if [[ -n "${CONTAINER_ENGINE:-}" ]]; then
    ENGINE="${CONTAINER_ENGINE}"
elif command -v docker >/dev/null 2>&1; then
    ENGINE="docker"
elif command -v podman >/dev/null 2>&1; then
    ENGINE="podman"
else
    echo "Error: neither 'docker' nor 'podman' was found in PATH." >&2
    exit 127
fi

NEEDS_XVFB=0
MAPPED_ARGS=()
for arg in "$@"; do
    case "${arg}" in
        *.png|*.PNG)
            NEEDS_XVFB=1
            ;;
    esac
    # Convert absolute paths inside WORKSPACE_ROOT to /workspace/...
    if [[ "${arg}" == "${WORKSPACE_ROOT}/"* ]]; then
        MAPPED_ARGS+=("/workspace/${arg#"${WORKSPACE_ROOT}/"}")
    elif [[ "${arg}" == "${WORKSPACE_ROOT}" ]]; then
        MAPPED_ARGS+=("/workspace")
    else
        MAPPED_ARGS+=("${arg}")
    fi
done

USER_FLAGS=()
if [[ "${ENGINE}" == "docker" ]]; then
    USER_FLAGS=(-u "$(id -u):$(id -g)")
fi

QUOTED_ARGS=""
for a in "${MAPPED_ARGS[@]}"; do
    printf -v q '%q' "${a}"
    QUOTED_ARGS+=" ${q}"
done

if [[ "${NEEDS_XVFB}" -eq 1 ]]; then
    INNER_CMD="if command -v xvfb-run >/dev/null 2>&1 && [ -z \"\${DISPLAY:-}\" ]; then xvfb-run -a -s '-screen 0 1280x1024x24' openscad${QUOTED_ARGS}; else openscad${QUOTED_ARGS}; fi"
else
    INNER_CMD="openscad${QUOTED_ARGS}"
fi

exec "${ENGINE}" run --rm \
    "${USER_FLAGS[@]}" \
    -e HOME=/tmp \
    -e XDG_RUNTIME_DIR=/tmp \
    -e OPENSCADPATH=/workspace/lib \
    -v "${WORKSPACE_ROOT}:/workspace" \
    -w /workspace \
    --entrypoint sh \
    "${IMAGE}" \
    -c "${INNER_CMD}"

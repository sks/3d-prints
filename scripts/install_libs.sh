#!/usr/bin/env bash
# ==============================================================================
# Open-Source OpenSCAD Library Installer (BOSL2 & MCAD)
# Fetches and installs pinned upstream OpenSCAD libraries into `lib/` so any
# `.scad` model in the workspace can import them via `OPENSCADPATH=lib`:
#
#   include <BOSL2/std.scad>
#   include <BOSL2/gears.scad>
#   include <BOSL2/joiners.scad>
#   include <BOSL2/screws.scad>
#   use <MCAD/involute_gears.scad>
#
# Usage:
#   ./scripts/install_libs.sh [--force] [--check]
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
LIB_DIR="${REPO_ROOT}/lib"

BOSL2_REPO="https://github.com/BelfrySCAD/BOSL2.git"
MCAD_REPO="https://github.com/openscad/MCAD.git"

FORCE=0
CHECK_ONLY=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --force)
            FORCE=1
            shift
            ;;
        --check)
            CHECK_ONLY=1
            shift
            ;;
        -h|--help)
            sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 2
            ;;
    esac
done

if [[ "${CHECK_ONLY}" -eq 1 ]]; then
    if [[ -f "${LIB_DIR}/BOSL2/std.scad" && -f "${LIB_DIR}/MCAD/boxes.scad" ]]; then
        echo "OK: BOSL2 and MCAD are installed in ${LIB_DIR}"
        exit 0
    else
        echo "MISSING: Run ./scripts/install_libs.sh to install BOSL2 and MCAD into ${LIB_DIR}" >&2
        exit 1
    fi
fi

mkdir -p "${LIB_DIR}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

install_bosl2() {
    local target="${LIB_DIR}/BOSL2"
    if [[ -f "${target}/std.scad" && "${FORCE}" -eq 0 ]]; then
        echo "==> BOSL2 submodule already initialized at ${target} (use --force to refresh)"
        return 0
    fi
    if [[ -d "${REPO_ROOT}/.git" && -f "${REPO_ROOT}/.gitmodules" ]]; then
        echo "==> Initializing git submodule lib/BOSL2 (BelfrySCAD/BOSL2, BSD-2-Clause)"
        git -C "${REPO_ROOT}" submodule update --init --recursive lib/BOSL2
        return 0
    fi
    echo "==> Fetching BelfrySCAD/BOSL2 (BSD-2-Clause) -> ${target}"
    git clone --depth 1 --quiet "${BOSL2_REPO}" "${TMP_DIR}/BOSL2"
    rm -rf "${target}"
    mkdir -p "${target}"
    cp "${TMP_DIR}/BOSL2/"*.scad "${target}/"
    for meta in LICENSE README.md VERSION; do
        if [[ -f "${TMP_DIR}/BOSL2/${meta}" ]]; then
            cp "${TMP_DIR}/BOSL2/${meta}" "${target}/"
        fi
    done
    git -C "${TMP_DIR}/BOSL2" rev-parse HEAD > "${target}/.commit_sha"
    echo "    Installed BOSL2 ($(wc -l < "${target}/std.scad" | tr -d ' ') lines in std.scad, commit $(head -c 10 "${target}/.commit_sha"))"
}

install_mcad() {
    local target="${LIB_DIR}/MCAD"
    if [[ -f "${target}/boxes.scad" && "${FORCE}" -eq 0 ]]; then
        echo "==> MCAD already installed at ${target} (use --force to refresh)"
        return 0
    fi
    echo "==> Fetching openscad/MCAD (LGPL-2.1) -> ${target}"
    git clone --depth 1 --quiet "${MCAD_REPO}" "${TMP_DIR}/MCAD"
    rm -rf "${target}"
    mkdir -p "${target}"
    cp "${TMP_DIR}/MCAD/"*.scad "${target}/"
    if [[ -d "${TMP_DIR}/MCAD/bitmap" ]]; then
        cp -R "${TMP_DIR}/MCAD/bitmap" "${target}/"
    fi
    for meta in LICENSE README.markdown lgpl-2.1.txt; do
        if [[ -f "${TMP_DIR}/MCAD/${meta}" ]]; then
            cp "${TMP_DIR}/MCAD/${meta}" "${target}/"
        fi
    done
    git -C "${TMP_DIR}/MCAD" rev-parse HEAD > "${target}/.commit_sha"
    echo "    Installed MCAD (commit $(head -c 10 "${target}/.commit_sha"))"
}

install_bosl2
install_mcad

echo "==> OpenSCAD library path ready: OPENSCADPATH=${LIB_DIR}"

#!/usr/bin/env bash
set -euo pipefail

PATCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="${1:-$(cd "$PATCH_DIR/../../../.." && pwd)}"

declare -A REPOS=(
    ["bionic.patch"]="bionic"
    ["external_wpa_supplicant_8.patch"]="external/wpa_supplicant_8"
    ["frameworks_av.patch"]="frameworks/av"
    ["frameworks_native.patch"]="frameworks/native"
    ["hardware_interfaces.patch"]="hardware/interfaces"
    ["hardware_libhardware.patch"]="hardware/libhardware"
    ["kernel.patch"]="kernel/lenovo/p70"
    ["packages_apps_FMRadio.patch"]="packages/apps/FMRadio"
    ["system_bt.patch"]="system/bt"
    ["system_core.patch"]="system/core"
)

ORDERED_PATCHES=(
    "bionic.patch"
    "external_wpa_supplicant_8.patch"
    "frameworks_av.patch"
    "frameworks_native.patch"
    "hardware_interfaces.patch"
    "hardware_libhardware.patch"
    "kernel.patch"
    "packages_apps_FMRadio.patch"
    "system_bt.patch"
    "system_core.patch"
)

MODE="${MODE:-apply}"
if [ "${1:-}" = "--revert" ] || [ "${2:-}" = "--revert" ]; then
    MODE="revert"
    if [ "${1:-}" = "--revert" ]; then
        TOP="$(cd "$PATCH_DIR/../../../.." && pwd)"
    fi
fi

for pname in "${ORDERED_PATCHES[@]}"; do
    repo_rel="${REPOS[$pname]}"
    repo_dir="$TOP/$repo_rel"
    patch_file="$PATCH_DIR/$pname"

    if [ ! -d "$repo_dir/.git" ]; then
        echo "[SKIP] $repo_rel not found at $repo_dir"
        continue
    fi

    if [ "$MODE" = "revert" ]; then
        if git -C "$repo_dir" apply --reverse --check "$patch_file" 2>/dev/null; then
            git -C "$repo_dir" apply --reverse "$patch_file"
            echo "[REVERTED] $repo_rel"
        else
            echo "[SKIP] $repo_rel already reverted"
        fi
    else
        if git -C "$repo_dir" apply --reverse --check "$patch_file" 2>/dev/null; then
            echo "[OK] $repo_rel already patched"
        else
            git -C "$repo_dir" apply --check "$patch_file"
            git -C "$repo_dir" apply "$patch_file"
            echo "[APPLIED] $repo_rel"
        fi
    fi
done

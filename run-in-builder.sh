#!/usr/bin/env bash
set -euo pipefail

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec podman run --rm --userns=keep-id \
  -w /los17 \
  -v "$BASE/los17:/los17:Z" \
  -v "$BASE/device/lenovo/p70:/los17/device/lenovo/p70:Z" \
  -v "$BASE/vendor/lenovo/p70:/los17/vendor/lenovo/p70:Z" \
  -v "$BASE/hardware/lenovo/p70:/los17/hardware/lenovo/p70:Z" \
  -v "$BASE/kernel:/los17/kernel/lenovo/p70:Z" \
  -v "$BASE/ccache:/ccache:Z" \
  los16-builder bash -lc "$*"

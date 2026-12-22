#!/usr/bin/env bash
# Copyright (c) 2026 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later
#
# UN1CA r9s / SM-G990E (One UI 8.0 / Android 16) — build entrypoint.
#
# Sources config/build.conf, then buildenv.sh r9s, then runs make_rom.sh.
# All UNICA_* variables from config/build.conf can be overridden via environment.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# 1. Source build configuration
# ---------------------------------------------------------------------------
if [ -f "$SCRIPT_DIR/config/build.conf" ]; then
    # shellcheck disable=SC1091
    source "$SCRIPT_DIR/config/build.conf"
else
    echo "[error] config/build.conf not found" >&2
    exit 1
fi

# ---------------------------------------------------------------------------
# 2. Source build environment (selects target r9s)
# ---------------------------------------------------------------------------
# shellcheck disable=SC1091
source "$SCRIPT_DIR/buildenv.sh" r9s

# ---------------------------------------------------------------------------
# 3. Point to local firmware if UNICA_FIRMWARE_PATH is set
# ---------------------------------------------------------------------------
if [ -n "${UNICA_FIRMWARE_PATH:-}" ] && [ -d "$UNICA_FIRMWARE_PATH" ]; then
    export UNICA_FORCE_FW_DOWNLOAD=false
    echo "[info] Using local firmware: $UNICA_FIRMWARE_PATH"
fi

# ---------------------------------------------------------------------------
# 4. Run the ROM build (force + build flashable zip)
# ---------------------------------------------------------------------------
"$SCRIPT_DIR/scripts/make_rom.sh" -f -z

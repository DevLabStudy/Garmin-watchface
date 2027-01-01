#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE="${1:-fenix7}"
PRG="$ROOT/store/screenshots/$DEVICE.prg"

if [[ ! -s "$PRG" ]]; then
    echo "Missing build: $PRG" >&2
    echo "Run CONNECTIQ_DEVELOPER_KEY=/path/to/key.der $ROOT/store/capture-screenshots.sh $DEVICE first." >&2
    exit 2
fi
if ! command -v monkeydo >/dev/null 2>&1; then
    echo "monkeydo was not found in PATH." >&2
    exit 127
fi

echo "Launching $PRG on $DEVICE."
monkeydo "$PRG" "$DEVICE"

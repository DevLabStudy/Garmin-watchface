#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STORE_DIR="$ROOT/store"
BUILD_DIR="$STORE_DIR/build"
KEY="${1:-${CONNECTIQ_DEVELOPER_KEY:-}}"

to_posix_path() {
    local path="$1"
    local drive

    path="${path//\\\\/\\}"
    if [[ "$path" =~ ^([A-Za-z]):[\\/](.*)$ ]]; then
        drive="${BASH_REMATCH[1],,}"
        printf '/%s/%s\n' "$drive" "${BASH_REMATCH[2]//\\//}"
    else
        printf '%s\n' "$path"
    fi
}

if [[ -z "$KEY" ]]; then
    for settings_file in \
        "$ROOT/.vscode/settings.json" \
        "$(to_posix_path "${APPDATA:-}")/Code/User/settings.json" \
        "${HOME:-}/.config/Code/User/settings.json"
    do
        [[ -f "$settings_file" ]] || continue
        KEY="$(sed -nE 's/^[[:space:]]*"[^"]*(developer[^"]*key|private[^"]*key)[^"]*"[[:space:]]*:[[:space:]]*"([^"]*\.der)"[[:space:]]*,?[[:space:]]*$/\2/ip' "$settings_file" | head -n 1)"
        [[ -n "$KEY" ]] && break
    done
fi

if [[ -z "$KEY" ]]; then
    echo "Usage: $0 /path/to/developer-key.der" >&2
    echo "Alternatively set CONNECTIQ_DEVELOPER_KEY." >&2
    exit 2
fi
KEY="$(to_posix_path "$KEY")"
if [[ ! -f "$KEY" ]]; then
    echo "Developer key does not exist: $KEY" >&2
    exit 2
fi
if ! command -v monkeyc >/dev/null 2>&1; then
    echo "monkeyc was not found in PATH." >&2
    exit 127
fi

mkdir -p "$BUILD_DIR"
OUTPUT="$BUILD_DIR/Garmin-watchface.iq"

monkeyc -e -r -f "$ROOT/monkey.jungle" -o "$OUTPUT" -y "$KEY" -w
test -s "$OUTPUT"

bytes="$(wc -c < "$OUTPUT" | tr -d '[:space:]')"
echo "Store package created: $OUTPUT ($bytes bytes)"

#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STORE_DIR="$ROOT/store"
OUTPUT_DIR="$STORE_DIR/screenshots"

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

find_developer_key() {
    if [[ -n "${CONNECTIQ_DEVELOPER_KEY:-}" ]]; then
        printf '%s\n' "$CONNECTIQ_DEVELOPER_KEY"
        return
    fi

    local settings_files=(
        "$ROOT/.vscode/settings.json"
        "$(to_posix_path "${APPDATA:-}")/Code/User/settings.json"
        "${HOME:-}/.config/Code/User/settings.json"
    )
    local settings_file value

    for settings_file in "${settings_files[@]}"; do
        [[ -f "$settings_file" ]] || continue
        value="$(sed -nE 's/^[[:space:]]*"[^"]*(developer[^"]*key|private[^"]*key)[^"]*"[[:space:]]*:[[:space:]]*"([^"]*\.der)"[[:space:]]*,?[[:space:]]*$/\2/ip' "$settings_file" | head -n 1)"
        if [[ -n "$value" ]]; then
            printf '%s\n' "$value"
            return
        fi
    done

    return 1
}

KEY="${CONNECTIQ_DEVELOPER_KEY:-}"
if [[ -z "$KEY" ]]; then
    KEY="$(find_developer_key || true)"
fi

if [[ -z "$KEY" ]]; then
    echo "Developer key not found. Pass it with CONNECTIQ_DEVELOPER_KEY or add it to VS Code Monkey C settings." >&2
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

if [[ "$#" -eq 0 ]]; then
    set -- fenix7 venusq
fi

mkdir -p "$OUTPUT_DIR"

for device in "$@"; do
    output="$OUTPUT_DIR/$device.prg"
    echo "Building $device -> $output"
    monkeyc -d "$device" -f "$ROOT/monkey.jungle" -o "$output" -y "$KEY" -w
    test -s "$output"
done

echo "PRG screenshots builds are ready in $OUTPUT_DIR."

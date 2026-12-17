#!/usr/bin/env bash
set -euo pipefail

CONFIG_PATH="$HOME/.config/umbriel/config.toml"
SECTION='[output."DP-2"]'

if [ ! -f "$CONFIG_PATH" ]; then
    echo "Umbriel config not found: $CONFIG_PATH" >&2
    exit 1
fi

if ! grep -qxF "$SECTION" "$CONFIG_PATH"; then
    echo "Output section $SECTION not found in $CONFIG_PATH" >&2
    exit 1
fi

current_transform=$(awk -v section="$SECTION" '
    /^\[/ { in_section = ($0 == section); next }
    in_section && /^[[:space:]]*transform[[:space:]]*=/ { print; exit }
' "$CONFIG_PATH")

if [[ "$current_transform" == *'"270"'* || "$current_transform" == *"'270'"* ]]; then
    next_transform="normal"
    obs_profile="norm"
else
    next_transform="270"
    obs_profile="vert"
fi

tmp_config="$(mktemp "${CONFIG_PATH}.tmp.XXXXXX")"
trap 'rm -f "$tmp_config"' EXIT

awk -v section="$SECTION" -v transform="$next_transform" '
    function emit_transform() {
        if (in_section && !found) {
            print "transform = \"" transform "\""
            found = 1
        }
    }
    /^\[/ {
        emit_transform()
        in_section = ($0 == section)
        found = 0
        print
        next
    }
    in_section && /^[[:space:]]*transform[[:space:]]*=/ {
        print "transform = \"" transform "\""
        found = 1
        next
    }
    { print }
    END {
        if (in_section && !found) {
            print "transform = \"" transform "\""
        }
    }
' "$CONFIG_PATH" > "$tmp_config"

mv "$tmp_config" "$CONFIG_PATH"
trap - EXIT

umbriel msg config-reload

if command -v obs-cmd >/dev/null 2>&1; then
    obs-cmd replay stop
    sleep 1.5
    obs-cmd profile switch "$obs_profile"
    sleep 3
    obs-cmd scene switch "$obs_profile"
    sleep 1
    obs-cmd replay start
fi

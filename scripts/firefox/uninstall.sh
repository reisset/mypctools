#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/print.sh"

MARKER="$HOME/.local/share/firefox-prefs/profile"

profile=$(cat "$MARKER" 2>/dev/null)
if [[ -n "$profile" && -f "$profile/user.js" ]]; then
    rm "$profile/user.js"
    print_success "Removed user.js"
fi
rm -rf "$(dirname "$MARKER")"
echo "Firefox keeps the preferences it already applied. Reset them in about:config, or make a new profile."

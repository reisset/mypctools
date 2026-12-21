#!/usr/bin/env bash
# Firefox: copies user.js into the default profile. A copy, not a link: the
# Snap can't read files under hidden folders in $HOME. Firefox needn't be
# closed; it applies user.js at its next launch.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/print.sh"

MARKER="$HOME/.local/share/firefox-prefs/profile"

# The profile Firefox opens: its install's Default= in profiles.ini, else any
# profile it has run in. Native Arch, then the classic location, then Snap.
find_profile() {
    local ini dir rel candidate
    for ini in "$HOME/.config/mozilla/firefox/profiles.ini" \
               "$HOME/.mozilla/firefox/profiles.ini" \
               "$HOME/snap/firefox/common/.mozilla/firefox/profiles.ini"; do
        [[ -f "$ini" ]] || continue
        dir="$(dirname "$ini")"
        rel=$(awk -F= '/^\[Install/ { s=1; next } /^\[/ { s=0 } s && $1=="Default" { print $2; exit }' "$ini")
        if [[ -n "$rel" && -f "$dir/$rel/prefs.js" ]]; then
            echo "$dir/$rel"
            return 0
        fi
        for candidate in "$dir"/*.default*; do
            if [[ -f "$candidate/prefs.js" ]]; then
                echo "$candidate"
                return 0
            fi
        done
    done
    return 1
}

if ! profile=$(find_profile); then
    print_error "No Firefox profile found. Open Firefox once, then re-run."
    exit 1
fi

cp "$SCRIPT_DIR/user.js" "$profile/user.js" || { print_error "Could not write $profile/user.js"; exit 1; }
mkdir -p "$(dirname "$MARKER")"
echo "$profile" >"$MARKER"
print_success "Preferences installed to $profile"

echo ""
echo "Applied at Firefox's next launch. Then, by hand:"
echo "  1. Sign in to Firefox Sync and Proton Pass"
echo "  2. Settings > Search: DuckDuckGo"
echo "  3. uBlock Origin > Settings > Restore from file: $SCRIPT_DIR/ublock-backup.txt"

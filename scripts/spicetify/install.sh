#!/usr/bin/env bash
# Spicetify: StarryNight or text theme for native Spotify (not Flatpak/Snap).
# Re-run after a Spotify update: updates undo both the theme and the
# permissions below.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/print.sh"

SPICETIFY_DIR="$HOME/.spicetify"
THEMES_DIR="$HOME/.config/spicetify/Themes"
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

SPOTIFY_PATH=""
for dir in /opt/spotify /usr/share/spotify /usr/lib/spotify; do
    [[ -d "$dir" ]] && { SPOTIFY_PATH="$dir"; break; }
done
if [[ -z "$SPOTIFY_PATH" ]]; then
    print_error "Native Spotify not found. Install spotify (AUR) or spotify-client (Debian/Ubuntu); Flatpak and Snap don't work."
    exit 1
fi
print_success "Found Spotify at $SPOTIFY_PATH"

THEME=$(simple_choose "Theme:" "StarryNight" "text")
if [[ "$THEME" == "StarryNight" ]]; then
    SCHEME=$(simple_choose "Color scheme:" "Base" "Cotton Candy" "Forest" "Galaxy" "Orange" "Sky" "Sunrise")
else
    SCHEME=$(simple_choose "Color scheme:" "Spotify" "Spicetify" "CatppuccinMocha" "Dracula" "Gruvbox" "Nord" "TokyoNight")
fi

# spicetify patches Spotify's files in place. Packages ship them root:root,
# so g+w alone grants nothing: hand the group to the user first.
print_status "Making Spotify writable for spicetify (needs sudo)..."
group=$(id -gn)
sudo chgrp "$group" "$SPOTIFY_PATH" && sudo chgrp -R "$group" "$SPOTIFY_PATH/Apps" \
    && sudo chmod g+w "$SPOTIFY_PATH" && sudo chmod -R g+w "$SPOTIFY_PATH/Apps"
if [[ ! -w "$SPOTIFY_PATH" || ! -w "$SPOTIFY_PATH/Apps" ]]; then
    print_error "Spotify's directory is still not writable"
    exit 1
fi

if [[ ! -x "$SPICETIFY_DIR/spicetify" ]]; then
    print_status "Installing spicetify..."
    # The vendor installer writes install.log to the current directory
    (cd "$TEMP_DIR" && curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh)
fi
export PATH="$SPICETIFY_DIR:$PATH"
command -v spicetify &>/dev/null || { print_error "spicetify is missing after its install"; exit 1; }

# Stock Spotify ships Apps/xpui.spa, which apply replaces with an unpacked
# xpui/. Back up only then: spicetify refuses to back up a patched install.
if [[ -f "$SPOTIFY_PATH/Apps/xpui.spa" ]]; then
    spicetify backup || { print_error "spicetify backup failed"; exit 1; }
fi

print_status "Downloading $THEME..."
git clone --depth=1 --quiet https://github.com/spicetify/spicetify-themes.git "$TEMP_DIR/themes" \
    || { print_error "Failed to download themes"; exit 1; }
mkdir -p "$THEMES_DIR"
cp -r "$TEMP_DIR/themes/$THEME" "$THEMES_DIR/" || { print_error "Failed to install $THEME"; exit 1; }

if ! spicetify config current_theme "$THEME" || ! spicetify config color_scheme "$SCHEME"; then
    print_error "Failed to configure spicetify"
    exit 1
fi
spicetify apply || { print_error "spicetify apply failed"; exit 1; }

echo ""
print_success "Spicetify $THEME ($SCHEME) applied. Restart Spotify."

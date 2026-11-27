#!/usr/bin/env bash
# Restores vanilla Spotify. spicetify itself stays in ~/.spicetify.

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/print.sh"

export PATH="$HOME/.spicetify:$PATH"
if ! command -v spicetify &>/dev/null; then
    print_warning "spicetify not found, nothing to restore"
    exit 0
fi

spicetify restore || { print_error "Failed to restore Spotify"; exit 1; }
print_success "Spotify restored"

# Undo the installer's group grant (packages ship root:root)
for dir in /opt/spotify /usr/share/spotify /usr/lib/spotify; do
    [[ -d "$dir" ]] || continue
    sudo chgrp root "$dir" && sudo chgrp -R root "$dir/Apps" \
        && sudo chmod g-w "$dir" && sudo chmod -R g-w "$dir/Apps" \
        && print_success "Spotify permissions restored"
    break
done

echo "Restart Spotify. To remove spicetify too: rm -rf ~/.spicetify ~/.config/spicetify"

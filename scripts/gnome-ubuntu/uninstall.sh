#!/usr/bin/env bash
# Disables the extensions and resets every setting install.sh changed.
# The packages stay installed.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/print.sh"
source "$SCRIPT_DIR/settings.sh"

for uuid in "${EXTENSIONS[@]}"; do
    gnome-extensions disable "$uuid" 2>/dev/null || print_warning "Could not disable $uuid"
done

reset_settings
print_success "GNOME settings reset to defaults"

rm -f "$HOME/.local/share/icons/Yaru/scalable/actions/view-app-grid-user-symbolic.svg"
gtk-update-icon-cache -f "$HOME/.local/share/icons/Yaru" &>/dev/null
rm -f "$HOME/.config/autostart/gnome-ubuntu-settings.desktop"
rm -rf "$HOME/.local/share/gnome-ubuntu"

echo ""
print_success "Ubuntu GNOME defaults removed. Log out and back in to finish."
echo "The themes and extensions are still installed. To remove them:"
echo "  paru -Rs gnome-shell-extension-{no-overview,dash-to-dock,appindicator,desktop-icons-ng,tiling-assistant} yaru-{gtk,gnome-shell,icon}-theme ttf-ubuntu-font-family gnome-tweaks"

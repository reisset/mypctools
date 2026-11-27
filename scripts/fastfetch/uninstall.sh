#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/print.sh"

CONFIG_FILE="$HOME/.config/fastfetch/config.jsonc"

if [[ -L "$CONFIG_FILE" ]]; then
    rm "$CONFIG_FILE"
    print_success "Removed the fastfetch config"
elif [[ -f "$CONFIG_FILE" ]]; then
    print_warning "The config is not our link (edited by hand?)"
    confirm "Remove it anyway?" n && rm "$CONFIG_FILE" && print_success "Removed the fastfetch config"
fi
rmdir "$HOME/.config/fastfetch" 2>/dev/null
echo "The fastfetch package is still installed."

#!/usr/bin/env bash
# Fastfetch: package and config

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/distro-detect.sh"
source "$SCRIPT_DIR/../../lib/symlink.sh"

if command -v fastfetch &>/dev/null; then
    print_success "fastfetch already installed"
else
    print_status "Installing fastfetch..."
    pkg_install fastfetch
    command -v fastfetch &>/dev/null || { print_error "Failed to install fastfetch"; exit 1; }
fi

safe_symlink "$SCRIPT_DIR/config.jsonc" "$HOME/.config/fastfetch/config.jsonc" "config.jsonc" || exit 1

echo ""
print_success "Installation complete! Run 'fastfetch' to see it."

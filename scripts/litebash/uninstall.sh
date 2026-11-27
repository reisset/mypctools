#!/usr/bin/env bash
# LiteBash Shell Uninstaller
# v1.2.0 - Removed set -e for reliability

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LITEBASH_DIR="$HOME/.local/share/litebash"
# shellcheck disable=SC2034  # used by lib/tools-install.sh
LOCAL_BIN="$HOME/.local/bin"

source "$SCRIPT_DIR/../../lib/print.sh"

# Source shared tool lib
source "$SCRIPT_DIR/../../lib/tools-install.sh"

# Sudo check
echo "This uninstaller requires sudo privileges to function properly."
echo ""
sudo -v || { print_error "Sudo access required. Aborting."; exit 1; }

# Remove bashrc entry
print_status "Removing LiteBash from ~/.bashrc..."
if [ -f "$HOME/.bashrc.pre-litebash" ]; then
    # Restore the original .bashrc that the installer backed up
    cp "$HOME/.bashrc.pre-litebash" "$HOME/.bashrc"
    rm "$HOME/.bashrc.pre-litebash"
    print_success "Restored ~/.bashrc from pre-litebash backup"
elif [ -f "$HOME/.bashrc" ]; then
    cp "$HOME/.bashrc" "$HOME/.bashrc.litebash-backup-$(date +%Y%m%d-%H%M%S)"
    sed -i '/# LiteBash/d' "$HOME/.bashrc"
    sed -i '/litebash\/litebash.sh/d' "$HOME/.bashrc"
    # Remove the PATH export line written by the clean-rewrite installer
    sed -i '/^export PATH="\$HOME\/.local\/bin:\$PATH"$/d' "$HOME/.bashrc"
    print_success "Removed from ~/.bashrc"
fi

# Remove litebash directory
if [ -d "$LITEBASH_DIR" ]; then
    print_status "Removing $LITEBASH_DIR..."
    rm -rf "$LITEBASH_DIR"
    print_success "Removed LiteBash config directory"
fi

# Remove starship config (only if it points to our shared config)
uninstall_starship_config

# Ask about removing tools
echo ""
if confirm "Remove installed CLI tools?" n; then
    uninstall_local_tools
    print_pkg_removal_instructions
else
    print_status "Tools left in place."
fi

echo ""
print_success "Shell config removed."
echo "Restart your shell to complete uninstallation."

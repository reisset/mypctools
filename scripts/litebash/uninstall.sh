#!/usr/bin/env bash
# LiteBash uninstaller: removes the shell config, and the CLI tools if asked.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC2034  # used by lib/tools-install.sh
LOCAL_BIN="$HOME/.local/bin"
source "$SCRIPT_DIR/../../lib/tools-install.sh"

if [[ -f "$HOME/.bashrc.pre-litebash" ]]; then
    mv "$HOME/.bashrc.pre-litebash" "$HOME/.bashrc"
    print_success "Restored the ~/.bashrc from before LiteBash"
elif [[ -f "$HOME/.bashrc" ]]; then
    remove_rc_entry "$HOME/.bashrc" LiteBash litebash/litebash.sh
    print_success "Removed LiteBash from ~/.bashrc"
fi

rm -rf "$HOME/.local/share/litebash"
# LiteFish uses the same starship.toml
[[ -e "$HOME/.local/share/litefish/litefish.fish" ]] || uninstall_starship_config

echo ""
if confirm "Remove installed CLI tools?" n; then
    uninstall_local_tools
    print_pkg_removal_instructions
else
    print_status "Tools left in place."
fi

echo ""
print_success "LiteBash removed. Restart your shell."

#!/usr/bin/env bash
# LiteFish uninstaller: removes the fish config and the hand-off. The CLI
# tools and the fish package stay (LiteBash uses the same tools).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC2034  # used by lib/tools-install.sh
LOCAL_BIN="$HOME/.local/bin"
source "$SCRIPT_DIR/../../lib/tools-install.sh"

if [[ -f "$HOME/.bashrc" ]]; then
    remove_rc_entry "$HOME/.bashrc" LiteFish litefish/handoff.sh
    print_success "Removed the fish hand-off from ~/.bashrc"
fi

fish_rc="$HOME/.config/fish/config.fish"
if [[ -f "$fish_rc.pre-litefish" ]]; then
    mv "$fish_rc.pre-litefish" "$fish_rc"
    print_success "Restored the config.fish from before LiteFish"
elif [[ -f "$fish_rc" ]]; then
    remove_rc_entry "$fish_rc" LiteFish litefish/litefish.fish
    print_success "Removed LiteFish from config.fish"
fi

rm -rf "$HOME/.local/share/litefish"
# LiteBash uses the same starship.toml
[[ -e "$HOME/.local/share/litebash/litebash.sh" ]] || uninstall_starship_config

echo ""
print_success "Removed LiteFish. New terminals open bash again."

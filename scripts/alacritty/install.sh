#!/usr/bin/env bash
# Alacritty Terminal Installer

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/terminal-install.sh"

# Only need sudo for first-time package install; skip during config-only re-sync
if ! command -v alacritty &>/dev/null; then
    init_sudo
fi

# Create alacritty config (symlink to repo config)
create_config() {
    local config_dir="$HOME/.config/alacritty"
    mkdir -p "$config_dir"

    print_status "Linking alacritty config..."

    local config_file
    case "$THEME" in
        hackthebox) config_file="alacritty-hackthebox.toml" ;;
        catppuccin-mocha) config_file="alacritty-catppuccin-mocha.toml" ;;
        tokyo-night) config_file="alacritty-tokyo-night.toml" ;;
        ubuntu) config_file="alacritty-ubuntu.toml" ;;
        *) config_file="alacritty-catppuccin-mocha.toml" ;;
    esac

    safe_symlink "$SCRIPT_DIR/configs/$config_file" "$config_dir/alacritty.toml" "alacritty.toml ($config_file)"
}

# alacritty < 0.13 (Debian 12, Raspberry Pi OS bookworm) reads only YAML and
# silently ignores alacritty.toml.
check_version() {
    local ver
    ver=$(alacritty --version 2>/dev/null | awk '{print $2}')
    [ -n "$ver" ] || return 0
    if [ "$(printf '%s\n' 0.13.0 "$ver" | sort -V | head -1)" != "0.13.0" ]; then
        print_warning "alacritty $ver is too old to read alacritty.toml (needs 0.13+), so this config will be ignored"
    fi
}

# Main
main() {
    local failed=0

    select_theme "$HOME/.config/alacritty/.theme"

    install_terminal alacritty || return 1
    check_version
    install_font || failed=1
    create_config || failed=1
    set_default_terminal "alacritty" "Alacritty.desktop"

    echo ""
    if [ $failed -eq 1 ]; then
        print_warning "Installed with errors (see above)."
    else
        print_success "Installation complete!"
    fi
    echo ""
    echo "Start alacritty terminal to see the new config."
    echo "You may need to log out and back in for font changes to take effect."

    return $failed
}

main "$@"

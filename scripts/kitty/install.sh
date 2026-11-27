#!/usr/bin/env bash
# Kitty Terminal Installer

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/terminal-install.sh"

# Only need sudo for first-time package install; skip during config-only re-sync
if ! command -v kitty &>/dev/null; then
    init_sudo
fi

# Create kitty config (symlink to repo config)
create_config() {
    local config_dir="$HOME/.config/kitty"
    mkdir -p "$config_dir"

    print_status "Linking kitty config..."

    local config_file
    case "$THEME" in
        hackthebox) config_file="kitty-hackthebox.conf" ;;
        catppuccin-mocha) config_file="kitty-catppuccin-mocha.conf" ;;
        tokyo-night) config_file="kitty-tokyo-night.conf" ;;
        ubuntu) config_file="kitty-ubuntu.conf" ;;
        *) config_file="kitty-catppuccin-mocha.conf" ;;
    esac

    safe_symlink "$SCRIPT_DIR/configs/$config_file" "$config_dir/kitty.conf" "kitty.conf ($config_file)"
}

# Main
main() {
    local failed=0

    select_theme "$HOME/.config/kitty/.theme"

    install_terminal kitty || return 1
    install_font || failed=1
    create_config || failed=1
    set_default_terminal "kitty" "kitty.desktop"

    echo ""
    if [ $failed -eq 1 ]; then
        print_warning "Installed with errors (see above)."
    else
        print_success "Installation complete!"
    fi
    echo ""
    echo "Start kitty terminal to see the new config."
    echo "You may need to log out and back in for font changes to take effect."

    return $failed
}

main "$@"

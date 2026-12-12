#!/usr/bin/env bash
# The terminal bundles (ghostty, kitty): package, JetBrains Mono, and a themed
# config linked from scripts/<name>/configs/<name>-<theme>.<ext>. Both terminals
# draw Nerd Font icons themselves, so no Nerd Font is installed.

_TERMINAL_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_TERMINAL_LIB_DIR/distro-detect.sh"
source "$_TERMINAL_LIB_DIR/symlink.sh"

THEMES=(catppuccin-mocha tokyo-night hackthebox ubuntu)

# select_theme <theme_file> — sets THEME: asks, or on headless re-runs
# (update, the CLI) reads back the choice terminal_install saved.
select_theme() {
    local theme_file="$1" choice

    if is_noninteractive; then
        THEME=$(cat "$theme_file" 2>/dev/null)
        [[ " ${THEMES[*]} " == *" $THEME "* ]] || THEME="${THEMES[0]}"
    else
        choice=$(simple_choose "Select theme:" "Catppuccin Mocha" "Tokyo Night" "HackTheBox" "Ubuntu")
        case "$choice" in
            "Tokyo Night") THEME="tokyo-night" ;;
            HackTheBox)    THEME="hackthebox" ;;
            Ubuntu)        THEME="ubuntu" ;;
            *)             THEME="catppuccin-mocha" ;;
        esac
    fi
    print_status "Theme: $THEME"
}

# Checked first so update's headless re-runs never need sudo once it's there
install_font() {
    if fc-list 2>/dev/null | grep -qi "jetbrains mono"; then
        print_success "JetBrains Mono already installed"
        return 0
    fi

    local pkg=ttf-jetbrains-mono
    [[ "$PKG_MGR" == "apt" ]] && pkg=fonts-jetbrains-mono
    print_status "Installing JetBrains Mono..."
    if ! pkg_install "$pkg"; then
        print_warning "Failed to install JetBrains Mono"
        return 1
    fi
    print_success "Installed JetBrains Mono"
}

# terminal_install <name> <config file> — the whole install.
# Package and binary share <name> on Arch and Debian/Ubuntu.
terminal_install() {
    local name="$1" config="$2" config_dir="$HOME/.config/$1" failed=0

    select_theme "$config_dir/.theme"

    if command -v "$name" &>/dev/null; then
        print_success "$name already installed"
    else
        print_status "Installing $name..."
        pkg_install "$name"
        if ! command -v "$name" &>/dev/null; then
            print_error "Failed to install $name"
            return 1
        fi
    fi

    install_font || failed=1
    if safe_symlink "$_TERMINAL_LIB_DIR/../scripts/$name/configs/$name-$THEME.${config##*.}" \
        "$config_dir/$config" "$config ($THEME)"; then
        # Saved only once the config is linked: it's the bundle's installed
        # marker (Ghostty writes its own config.ghostty on first launch, so
        # that file can't be) and what headless re-runs read back
        echo "$THEME" > "$config_dir/.theme"
    else
        failed=1
    fi

    echo ""
    if [[ $failed -eq 1 ]]; then
        print_warning "Installed with errors (see above)."
    else
        print_success "Installation complete! Restart $name to load the config."
    fi
    return $failed
}

# terminal_uninstall <name> <config file> — removes the config, keeps the
# package and font.
terminal_uninstall() {
    local name="$1" config_dir="$HOME/.config/$1"
    rm -f "$config_dir/$2" "$config_dir/.theme"
    rmdir "$config_dir" 2>/dev/null
    print_success "Removed the $name config"
    echo "The $name package and JetBrains Mono are still installed."
}

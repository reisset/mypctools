#!/usr/bin/env bash
# Shared functions for terminal emulator installers

FONT_DIR="$HOME/.local/share/fonts"

_TERMINAL_INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_TERMINAL_INSTALL_DIR/print.sh"
source "$_TERMINAL_INSTALL_DIR/symlink.sh"
source "$_TERMINAL_INSTALL_DIR/distro-detect.sh"
source "$_TERMINAL_INSTALL_DIR/github.sh"

# install_terminal <name> — installs the terminal's package if it's missing.
# The package and binary share a name on both Arch and Debian/Ubuntu.
install_terminal() {
    local name="$1"
    if command -v "$name" &>/dev/null; then
        print_success "$name already installed"
        return 0
    fi

    print_status "Installing $name..."
    pkg_install "$name"
    if ! command -v "$name" &>/dev/null; then
        print_error "Failed to install $name"
        return 1
    fi
    print_success "Installed $name"
}

# select_theme <theme_file> — sets THEME. The choice is saved to <theme_file>
# so headless AutoSync re-runs keep it.
select_theme() {
    local theme_file="$1"

    if is_noninteractive; then
        # Headless (AutoSync or CLI): restore persisted theme or use default
        if [ -n "$theme_file" ] && [ -f "$theme_file" ]; then
            THEME=$(cat "$theme_file")
            print_status "Using persisted theme: $THEME"
        else
            THEME="catppuccin-mocha"
        fi
        return 0
    fi

    local theme_display
    echo ""
    echo "Select theme:"
    echo "  1) Catppuccin Mocha (default)"
    echo "  2) Tokyo Night"
    echo "  3) HackTheBox"
    echo "  4) Ubuntu"
    echo ""
    read -rp "[1/2/3/4]: " theme_choice
    case "$theme_choice" in
        2) theme_display="Tokyo Night" ;;
        3) theme_display="HackTheBox" ;;
        4) theme_display="Ubuntu" ;;
        *) theme_display="Catppuccin Mocha" ;;
    esac

    case "$theme_display" in
        "Tokyo Night") THEME="tokyo-night" ;;
        "HackTheBox") THEME="hackthebox" ;;
        "Ubuntu") THEME="ubuntu" ;;
        *) THEME="catppuccin-mocha" ;;
    esac
    print_status "Selected theme: $THEME"

    # Persist for future AutoSync runs
    if [ -n "$theme_file" ]; then
        mkdir -p "$(dirname "$theme_file")"
        echo "$THEME" > "$theme_file"
    fi
}

# Install Ubuntu Mono Nerd Font
install_font() {
    if fc-list 2>/dev/null | grep -qi "ubuntumono.*nerd"; then
        print_success "UbuntuMono Nerd Font already installed"
        return 0
    fi

    print_status "Installing UbuntuMono Nerd Font..."

    # Arch packages it; Debian/Ubuntu don't
    if [ "$PKG_MGR" = "pacman" ]; then
        if pkg_install ttf-ubuntu-mono-nerd; then
            print_success "Installed UbuntuMono Nerd Font via pacman"
            return 0
        fi
        print_warning "pacman install failed, falling back to GitHub download..."
    fi

    # Minimal Debian installs can lack xz (to unpack the archive) and fontconfig
    if [ "$PKG_MGR" = "apt" ] && ! { command -v xz && command -v fc-cache; } &>/dev/null; then
        pkg_install xz-utils fontconfig
    fi

    local url
    if ! url=$(github_asset_url ryanoasis/nerd-fonts 'UbuntuMono\.tar\.xz'); then
        print_warning "Please install a Nerd Font manually (e.g. ttf-ubuntu-mono-nerd on Arch)"
        return 1
    fi

    # Its own directory, and only the .ttf files: the archive also carries
    # README/LICENSE files that would collide with other fonts' copies.
    local dest="$FONT_DIR/UbuntuMonoNerd" tmp_dir rc
    tmp_dir=$(mktemp -d)
    mkdir -p "$dest"
    print_status "Downloading font..."
    curl -fsSL -o "$tmp_dir/font.tar.xz" "$url" \
        && tar xJf "$tmp_dir/font.tar.xz" -C "$dest" --wildcards '*.ttf'
    rc=$?
    rm -rf "$tmp_dir"

    if [[ $rc -ne 0 ]]; then
        print_warning "Failed to download font"
        return 1
    fi

    fc-cache -f "$dest" >/dev/null 2>&1
    print_success "Installed UbuntuMono Nerd Font"
}

# Set terminal as default
# Usage: set_default_terminal "terminal_name" "desktop_file_id"
set_default_terminal() {
    local terminal_name="$1"
    local desktop_file="$2"

    local xdg_terminals="$HOME/.config/xdg-terminals.list"
    local backup_file="$HOME/.config/xdg-terminals.list.${terminal_name}-backup"

    echo ""
    # Defaults to no: this is a system-wide change, and it is also reached on
    # every AutoSync re-run of the terminal bundles.
    if ! confirm "Set $terminal_name as default terminal?" n; then
        print_status "Skipping default terminal setup"
        return 0
    fi

    # Detect desktop environment (case-insensitive)
    local desktop="${XDG_CURRENT_DESKTOP:-unknown}"
    local desktop_lower="${desktop,,}"
    print_status "Detected desktop: $desktop"

    # GNOME on Debian/Ubuntu - uses update-alternatives (not available on Arch)
    if [[ "$desktop_lower" == *"gnome"* ]] && [[ "$desktop_lower" != *"cosmic"* ]] && [[ "${DISTRO_TYPE:-}" == "debian" ]]; then
        print_status "GNOME/Debian detected - using update-alternatives"
        if command -v update-alternatives &>/dev/null; then
            local terminal_path
            terminal_path=$(command -v "$terminal_name")
            if update-alternatives --list x-terminal-emulator 2>/dev/null | grep -q "$terminal_name"; then
                sudo update-alternatives --set x-terminal-emulator "$terminal_path"
                print_success "Set $terminal_name as default via update-alternatives"
            else
                sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator "$terminal_path" 50
                sudo update-alternatives --set x-terminal-emulator "$terminal_path"
                print_success "Registered and set $terminal_name as default terminal"
            fi
        else
            print_warning "update-alternatives not found - cannot set default on GNOME"
            print_warning "You may need to set $terminal_name as default manually in Settings"
        fi
        return 0
    fi

    # COSMIC - uses custom keybinding
    if [[ "$desktop_lower" == *"cosmic"* ]]; then
        print_status "COSMIC detected - setting up custom keybinding"
        local cosmic_shortcuts_dir="$HOME/.config/cosmic/com.system76.CosmicSettings.Shortcuts/v1"
        mkdir -p "$cosmic_shortcuts_dir"

        cat > "$cosmic_shortcuts_dir/custom" << EOF
{
    (modifiers: [Super], key: "Return"): Spawn("$terminal_name"),
}
EOF
        print_success "Set Super+Enter to launch $terminal_name"
        print_status "Note: Log out and back in for changes to take effect"
        return 0
    fi

    # Hyprland/wlroots/X11 - use xdg-terminal-exec spec
    print_status "Using xdg-terminals.list (xdg-terminal-exec spec)"

    if [ -f "$xdg_terminals" ] && [ ! -f "$backup_file" ]; then
        cp "$xdg_terminals" "$backup_file"
        print_status "Backed up original terminal config"
    fi

    if [ -f "$xdg_terminals" ]; then
        local tmp_file
        tmp_file=$(mktemp)
        { echo "$desktop_file"; grep -v "^${desktop_file}$" "$xdg_terminals" 2>/dev/null || true; } > "$tmp_file"
        mv "$tmp_file" "$xdg_terminals"
    else
        echo "$desktop_file" > "$xdg_terminals"
    fi

    print_success "Set $terminal_name as default terminal"
}

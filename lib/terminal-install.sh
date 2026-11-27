#!/usr/bin/env bash
# The terminal bundles (kitty, alacritty): package, UbuntuMono Nerd Font, and a
# themed config linked from scripts/<name>/configs/<name>-<theme>.<ext>.

_TERMINAL_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_TERMINAL_LIB_DIR/distro-detect.sh"
source "$_TERMINAL_LIB_DIR/symlink.sh"
source "$_TERMINAL_LIB_DIR/github.sh"

THEMES=(catppuccin-mocha tokyo-night hackthebox ubuntu)

# select_theme <theme_file> — sets THEME, and saves it to <theme_file> so
# headless re-runs (update, the CLI) keep the choice.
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
        mkdir -p "$(dirname "$theme_file")"
        echo "$THEME" > "$theme_file"
    fi
    print_status "Theme: $THEME"
}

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
    local dest="$HOME/.local/share/fonts/UbuntuMonoNerd" tmp_dir rc
    tmp_dir=$(mktemp -d)
    mkdir -p "$dest"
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

# terminal_install <name> <config file> [min version] — the whole install.
# Package and binary share <name> on Arch and Debian/Ubuntu. Below
# [min version], the config is linked anyway, with a warning.
terminal_install() {
    local name="$1" config="$2" min="${3:-}" config_dir="$HOME/.config/$1" failed=0 ver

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

    if [[ -n "$min" ]]; then
        ver=$("$name" --version 2>/dev/null | awk '{print $2}')
        if [[ -n "$ver" && "$(printf '%s\n' "$min" "$ver" | sort -V | head -1)" != "$min" ]]; then
            print_warning "$name $ver is too old for this config (needs $min+), so it will be ignored"
        fi
    fi

    install_font || failed=1
    safe_symlink "$_TERMINAL_LIB_DIR/../scripts/$name/configs/$name-$THEME.${config##*.}" \
        "$config_dir/$config" "$config ($THEME)" || failed=1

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
    echo "The $name package and UbuntuMono Nerd Font are still installed."
}

#!/usr/bin/env bash
# Fastfetch Config Installer

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/terminal-install.sh"

# Install fastfetch
install_fastfetch() {
    if command -v fastfetch &>/dev/null; then
        print_success "fastfetch already installed"
        return 0
    fi

    print_status "Installing fastfetch..."
    case "$PKG_MGR" in
        pacman) pkg_install fastfetch ;;
        apt)    pkg_install fastfetch &>/dev/null || install_fastfetch_deb ;;
    esac

    if command -v fastfetch &>/dev/null; then
        print_success "Installed fastfetch"
    else
        print_error "Failed to install fastfetch"
        return 1
    fi
}

# Only Debian 13+ packages fastfetch: install the .deb from its GitHub releases
install_fastfetch_deb() {
    print_status "fastfetch isn't packaged for this release, installing the .deb from GitHub..."
    local arch url tmp rc
    arch=$(dpkg --print-architecture 2>/dev/null || echo "amd64")
    # fastfetch publishes aarch64 .debs; dpkg reports that arch as arm64
    [ "$arch" = "arm64" ] && arch="aarch64"
    url=$(github_asset_url fastfetch-cli/fastfetch "fastfetch-linux-${arch}\.deb") || return 1

    tmp=$(mktemp --suffix=.deb)
    # apt reads local .debs as its unprivileged _apt user
    chmod 644 "$tmp"
    # apt-get rather than dpkg -i, so any dependencies get resolved too
    curl -fsSL -o "$tmp" "$url" && pkg_install "$tmp"
    rc=$?
    rm -f "$tmp"
    return $rc
}

# Link config
create_config() {
    local config_dir="$HOME/.config/fastfetch"
    mkdir -p "$config_dir"

    print_status "Linking fastfetch config..."
    safe_symlink "$SCRIPT_DIR/config.jsonc" "$config_dir/config.jsonc" "config.jsonc"
}

# Main
main() {
    install_fastfetch || { echo ""; return 1; }
    create_config

    echo ""
    print_success "Installation complete!"
    echo ""
    echo "Run 'fastfetch' to see the result."
}

main "$@"

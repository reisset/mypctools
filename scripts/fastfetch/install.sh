#!/usr/bin/env bash
# Fastfetch: package and config

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/distro-detect.sh"
source "$SCRIPT_DIR/../../lib/symlink.sh"
source "$SCRIPT_DIR/../../lib/github.sh"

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

if command -v fastfetch &>/dev/null; then
    print_success "fastfetch already installed"
else
    print_status "Installing fastfetch..."
    case "$PKG_MGR" in
        pacman) pkg_install fastfetch ;;
        apt)    pkg_install fastfetch &>/dev/null || install_fastfetch_deb ;;
    esac
    command -v fastfetch &>/dev/null || { print_error "Failed to install fastfetch"; exit 1; }
fi

safe_symlink "$SCRIPT_DIR/config.jsonc" "$HOME/.config/fastfetch/config.jsonc" "config.jsonc" || exit 1

echo ""
print_success "Installation complete! Run 'fastfetch' to see it."

#!/usr/bin/env bash
# mypctools installer
# curl -fsSL https://raw.githubusercontent.com/reisset/mypctools/main/install.sh | bash
#
# Clones the repo to ~/.local/share/mypctools and links its launcher into
# ~/.local/bin. Re-running is safe; it also replaces the old Go binary.

set -e

REPO="reisset/mypctools"
INSTALL_DIR="$HOME/.local/share/mypctools"
BIN_DIR="$HOME/.local/bin"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

info() { echo -e "${BLUE}[*]${NC} $1"; }
success() { echo -e "${GREEN}[✓]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

echo ""
echo "╔═══════════════════════════════════════╗"
echo "║         mypctools installer           ║"
echo "╚═══════════════════════════════════════╝"
echo ""

# Install git/curl if missing: stock Ubuntu Server and Raspberry Pi OS images
# often ship without git.
#
# This runs before the repo clone, so lib/distro-detect.sh isn't available yet
# and the package manager is detected inline. The script is executed as
# `curl | bash`, so stdin is the pipe: never prompt here. sudo is fine, it
# reads the password from /dev/tty.
ensure_deps() {
    local missing=() c
    for c in git curl; do
        command -v "$c" &>/dev/null || missing+=("$c")
    done
    [[ ${#missing[@]} -eq 0 ]] && return 0

    info "Installing missing dependencies: ${missing[*]}"
    if command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm --needed "${missing[@]}" || error "Failed to install: ${missing[*]}"
    elif command -v apt-get &>/dev/null; then
        # Lock::Timeout waits out unattended-upgrades on a freshly booted machine
        sudo apt-get update -qq || info "apt-get update failed, trying the install anyway"
        sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l \
            apt-get -o DPkg::Lock::Timeout=300 install -y "${missing[@]}" \
            || error "Failed to install: ${missing[*]}"
    else
        error "Missing ${missing[*]}, and neither pacman nor apt was found. Install them and re-run."
    fi

    for c in "${missing[@]}"; do
        command -v "$c" &>/dev/null || error "$c is still unavailable after installing it"
    done
}
ensure_deps

mkdir -p "$BIN_DIR"

# This checkout is a read-only mirror, so it is force-synced rather than merged:
# a plain pull cannot recover if the remote history has been rewritten.
if [[ -d "$INSTALL_DIR/.git" ]]; then
    info "Updating mypctools..."
    if [[ "$(git -C "$INSTALL_DIR" rev-parse --is-shallow-repository)" == "true" ]]; then
        git -C "$INSTALL_DIR" fetch --unshallow --tags --force --prune --quiet origin
    else
        git -C "$INSTALL_DIR" fetch --tags --force --prune --quiet origin
    fi
    git -C "$INSTALL_DIR" reset --hard --quiet origin/main
else
    info "Cloning mypctools..."
    rm -rf "$INSTALL_DIR"
    git clone --quiet "https://github.com/$REPO.git" "$INSTALL_DIR"
fi
success "Repository ready at $INSTALL_DIR"

# -n replaces an existing link instead of following it; a plain file (the old
# Go binary) is replaced too.
ln -sfn "$INSTALL_DIR/mypctools" "$BIN_DIR/mypctools"
success "Linked $BIN_DIR/mypctools"

# Ensure ~/.local/bin is on PATH: write it rather than only advising, or
# mypctools is "command not found" immediately after this installer runs.
add_path_line() {
    local rc="$1" line="$2"
    [[ -f "$rc" ]] || return 0
    grep -q '\.local/bin' "$rc" 2>/dev/null && return 0
    printf '\n# Added by mypctools\n%s\n' "$line" >> "$rc"
    info "Added ~/.local/bin to PATH in $rc"
}

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    add_path_line "$HOME/.bashrc" 'export PATH="$HOME/.local/bin:$PATH"'
    add_path_line "$HOME/.zshrc" 'export PATH="$HOME/.local/bin:$PATH"'
    add_path_line "$HOME/.config/fish/config.fish" 'fish_add_path "$HOME/.local/bin"'
    echo ""
    info "Not on PATH in this shell yet. Either restart it, or run:"
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi

echo ""
success "Installation complete!"
echo ""
info "Run 'mypctools' to open the menu, or 'mypctools --help'"
echo ""

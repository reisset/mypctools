#!/usr/bin/env bash
# LiteFish installer — fish with the LiteBash tools. Bash stays the login
# shell; a line in ~/.bashrc hands terminal windows to fish (handoff.sh).
#
# No `set -e`, like LiteBash: the config and the hand-off must still happen
# when an optional tool fails. Failures are reported in the exit code.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LITEFISH_DIR="$HOME/.local/share/litefish"
# shellcheck disable=SC2034  # used by lib/tools-install.sh
LOCAL_BIN="$HOME/.local/bin"

source "$SCRIPT_DIR/../../lib/distro-detect.sh"
source "$SCRIPT_DIR/../../lib/tools-install.sh"

init_sudo

main() {
    local failed=0

    check_network

    install_shell_tools || failed=1

    print_status "Installing fish..."
    pkg_install fish
    if ! command -v fish &>/dev/null; then
        print_error "Failed to install fish"
        return 1
    fi

    print_status "Linking LiteFish config..."
    link_files "$LITEFISH_DIR" \
        "$SCRIPT_DIR/litefish.fish" \
        "$SCRIPT_DIR/handoff.sh" \
        "$SCRIPT_DIR/../shared/shell/TOOLS.md" || failed=1
    install_starship_config || failed=1

    # CachyOS's config.fish loads cachyos-config.fish, which sets its own
    # greeting and aliases after ours: same offer LiteBash makes for .bashrc
    mkdir -p "$HOME/.config/fish"
    setup_rc_file "$HOME/.config/fish/config.fish" "LiteFish" "litefish/litefish.fish" 'cachyos-config'
    setup_rc_file "$HOME/.bashrc" "LiteFish" "litefish/handoff.sh" ''

    echo ""
    if [[ $failed -eq 1 ]]; then
        print_warning "Installed with errors (see above)."
    else
        print_success "Installation complete!"
    fi
    echo ""
    echo "Open a new terminal to start fish."
    echo "Type 'tools' to see the quick reference."

    return $failed
}

main "$@"

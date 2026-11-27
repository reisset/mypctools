#!/usr/bin/env bash
# LiteBash installer — bash with modern CLI tools.
#
# No `set -e`: config, .bashrc and the shell change must still happen when an
# optional tool fails. Failures are collected and reported in the exit code.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LITEBASH_DIR="$HOME/.local/share/litebash"
# shellcheck disable=SC2034  # used by lib/tools-install.sh
LOCAL_BIN="$HOME/.local/bin"

source "$SCRIPT_DIR/../../lib/print.sh"

trap 'print_error "Interrupted — partial install may have occurred."; exit 130' INT TERM

init_sudo

source "$SCRIPT_DIR/../../lib/distro-detect.sh"
source "$SCRIPT_DIR/../../lib/shell-setup.sh"
source "$SCRIPT_DIR/../../lib/tools-install.sh"

# LiteZsh was retired: clear what it left behind. The login shell moves back
# to bash below, like any other litebash install.
remove_litezsh() {
    [[ -d "$HOME/.local/share/litezsh" ]] || return 0
    rm -rf "$HOME/.local/share/litezsh"
    [[ -f "$HOME/.zshrc" ]] && sed -i '/^# LiteZsh$/d; /litezsh\/litezsh\.zsh/d' "$HOME/.zshrc"
    print_status "Removed the retired LiteZsh config"
}

main() {
    local failed=0

    check_network
    remove_litezsh

    install_shell_tools || failed=1

    print_status "Linking LiteBash config..."
    link_files "$LITEBASH_DIR" \
        "$SCRIPT_DIR/litebash.sh" \
        "$SCRIPT_DIR/functions.sh" \
        "$SCRIPT_DIR/../shared/shell/aliases.sh" \
        "$SCRIPT_DIR/../shared/shell/TOOLS.md" || failed=1
    install_starship_config || failed=1

    setup_rc_file "$HOME/.bashrc" "LiteBash" "litebash/litebash.sh" \
        '(oh-my-bash|bash-it|OSH_THEME|BASH_IT|cachyos-config|powerline-shell)'

    set_default_shell "$(command -v bash)" || failed=1

    echo ""
    if [[ $failed -eq 1 ]]; then
        print_warning "Installed with errors (see above)."
    else
        print_success "Installation complete!"
    fi
    echo ""
    echo "Restart your shell or run: source ~/.bashrc"
    echo "Type 'tools' to see the quick reference."

    return $failed
}

main "$@"

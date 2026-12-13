#!/usr/bin/env bash
# Output and prompt helpers shared by every script. Pure bash.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    NC='\033[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' NC=''
fi

print_status() { echo -e "${BLUE}[*]${NC} $1"; }
print_success() { echo -e "${GREEN}[✓]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[!]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1" >&2; }
print_header() { echo -e "\n${BLUE}━━━ $1 ━━━${NC}\n"; }

check_network() {
    if ! curl -fsI https://github.com >/dev/null 2>&1; then
        print_error "No network access to GitHub — check your connection and retry."
        exit 1
    fi
}

# Ask for sudo up front and keep it alive in the background, so a long install
# doesn't stop for a password halfway through.
init_sudo() {
    # -n first: sudo-rs (Ubuntu 26.04) fails -v without a terminal even when no password is needed
    sudo -n true 2>/dev/null || sudo -v || { print_error "Sudo access required."; exit 1; }
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
    _INIT_SUDO_PID=$!
    trap 'kill "$_INIT_SUDO_PID" 2>/dev/null' EXIT
}

# True when prompts must be skipped: an explicit flag from a headless caller
# (the CLI, which has a tty but must not ask), or no terminal on stdin
# (update, which re-runs AutoSync bundles with stdin closed).
is_noninteractive() {
    [[ -n "${MYPCTOOLS_NONINTERACTIVE:-}" || ! -t 0 ]]
}

# confirm <question> <default: y|n> — returns 0 for yes, 1 for no.
# Non-interactive, an empty answer, and EOF all take the default.
confirm() {
    local question="$1" default="${2:-n}" suffix reply
    if [[ "$default" == "y" ]]; then suffix="[Y/n]"; else suffix="[y/N]"; fi

    if is_noninteractive; then
        [[ "$default" == "y" ]]
        return
    fi

    read -rp "$question $suffix " reply || reply=""
    [[ "${reply:-$default}" =~ ^[Yy]$ ]]
}

# choice=$(simple_choose "Prompt:" "opt1" "opt2"...) — numbered menu on stderr,
# the chosen option on stdout. Non-interactive and EOF take the first option.
simple_choose() {
    local prompt="$1" opt choice i=1
    shift
    local options=("$@")

    echo -e "${BLUE}$prompt${NC}" >&2
    for opt in "${options[@]}"; do
        echo "  $i) $opt" >&2
        ((i++))
    done

    if is_noninteractive; then
        echo "${options[0]}"
        return 0
    fi

    while true; do
        # A failed read means EOF — without this the loop spins forever.
        if ! read -rp "Enter number: " choice; then
            echo "${options[0]}"
            return 0
        fi
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#options[@]} )); then
            echo "${options[$((choice-1))]}"
            return 0
        fi
        echo "Invalid selection. Enter 1-${#options[@]}." >&2
    done
}

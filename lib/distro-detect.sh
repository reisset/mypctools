#!/usr/bin/env bash
# mypctools/lib/distro-detect.sh
# Detects the distro family and provides the package install helpers.
# Sets DISTRO_TYPE (arch|debian), DISTRO_NAME, PKG_MGR (pacman|apt), PKG_INSTALL.

_DISTRO_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_DISTRO_LIB_DIR/print.sh"

detect_distro() {
    DISTRO_TYPE="unknown"
    DISTRO_NAME="Unknown"

    if [[ -f /etc/os-release ]]; then
        local os_id os_id_like
        os_id=$(grep -m1 '^ID=' /etc/os-release | cut -d= -f2 | tr -d '"' | tr '[:upper:]' '[:lower:]')
        os_id_like=$(grep -m1 '^ID_LIKE=' /etc/os-release | cut -d= -f2 | tr -d '"' | tr '[:upper:]' '[:lower:]')
        DISTRO_NAME=$(grep -m1 '^NAME=' /etc/os-release | cut -d= -f2- | tr -d '"')

        case "$os_id" in
            arch|manjaro|endeavouros|garuda|artix|cachyos)
                DISTRO_TYPE="arch" ;;
            ubuntu|pop|debian|raspbian|linuxmint|elementary|zorin)
                DISTRO_TYPE="debian" ;;
            *)
                # Derivatives: space-tokenized to avoid substring false-positives
                if [[ " $os_id_like " == *" arch "* ]]; then
                    DISTRO_TYPE="arch"
                elif [[ " $os_id_like " == *" debian "* || " $os_id_like " == *" ubuntu "* ]]; then
                    DISTRO_TYPE="debian"
                fi
                ;;
        esac
    fi

    # Unrecognised ID: go by whichever package manager exists
    if [[ "$DISTRO_TYPE" == "unknown" ]]; then
        if command -v pacman &>/dev/null; then
            DISTRO_TYPE="arch"
        elif command -v apt-get &>/dev/null; then
            DISTRO_TYPE="debian"
        fi
    fi

    case "$DISTRO_TYPE" in
        arch)
            PKG_MGR="pacman"
            PKG_INSTALL="sudo pacman -S --noconfirm --needed"
            ;;
        debian)
            PKG_MGR="apt"
            # Lock::Timeout: a fresh Ubuntu boot runs unattended-upgrades, which
            # holds the dpkg lock for minutes; wait instead of failing at once.
            # noninteractive + NEEDRESTART_MODE=l stop debconf and needrestart
            # (Ubuntu Server) from opening dialogs in the middle of an install.
            PKG_INSTALL="sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get -o DPkg::Lock::Timeout=300 install -y"
            ;;
        *)
            print_error "Unsupported distro '$DISTRO_NAME' — neither pacman nor apt found. Aborting."
            exit 1
            ;;
    esac

    export DISTRO_TYPE DISTRO_NAME PKG_MGR PKG_INSTALL
}

# Refresh the package index, once per run. Debian only: on Arch, `pacman -Sy`
# followed by `pacman -S` is a partial upgrade, which Arch does not support and
# which can break installed packages when a shared library moves. Arch installs
# use the current database; pkg_install says so if it turns out to be stale.
pkg_refresh() {
    [[ "$PKG_MGR" == "apt" && -z "${_PKG_REFRESHED:-}" ]] || return 0
    _PKG_REFRESHED=1

    print_status "Updating package index..."
    local i out
    # DPkg::Lock::Timeout does not cover `apt-get update`, so retry while
    # another apt process holds the lists lock.
    for i in {1..30}; do
        out=$(sudo apt-get -q update 2>&1) && return 0
        if ! grep -q "Could not get lock" <<<"$out"; then
            echo "$out" >&2
            print_warning "Package index update failed (continuing anyway)"
            return 1
        fi
        [[ $i -eq 1 ]] && print_status "Another package manager is running — waiting for it to finish..."
        sleep 10
    done
    print_warning "Gave up waiting for the apt lock after 5 minutes (continuing anyway)"
    return 1
}

# pkg_install <pkg>... — installs everything in one transaction. If that fails
# (one name missing on this release fails the whole apt or pacman run), retries
# each package alone so the rest still install. Non-zero if any package failed.
pkg_install() {
    [[ $# -gt 0 ]] || return 0
    pkg_refresh

    $PKG_INSTALL "$@" && return 0

    if [[ $# -gt 1 ]]; then
        print_warning "Batch install failed — retrying one package at a time..."
        local pkg failed=()
        for pkg in "$@"; do
            $PKG_INSTALL "$pkg" || failed+=("$pkg")
        done
        [[ ${#failed[@]} -eq 0 ]] && return 0
        print_warning "Could not install: ${failed[*]}"
    fi

    if [[ "$PKG_MGR" == "pacman" ]]; then
        print_warning "If downloads failed (404), the package database is stale: run 'sudo pacman -Syu', then retry."
    fi
    return 1
}

detect_distro

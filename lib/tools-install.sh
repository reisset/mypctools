#!/usr/bin/env bash
# Packages, CLI tools and shell-config helpers for LiteBash and LiteFish.
# The caller sets LOCAL_BIN; the install functions also need lib/distro-detect.sh.

_TOOLS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARED_STARSHIP_TOML="$(readlink -f "$_TOOLS_LIB_DIR/../scripts/shared/prompt/starship.toml")"

source "$_TOOLS_LIB_DIR/print.sh"
source "$_TOOLS_LIB_DIR/symlink.sh"

# Tools older versions installed into ~/.local/bin from GitHub releases
LOCAL_TOOLS=(fzf eza zoxide lazygit tldr starship)

# Tools litebash no longer installs; install_shell_tools deletes our old copies
RETIRED_TOOLS=(glow dysk dust yazi)

# Debian/Ubuntu ship bat and fd as batcat and fdfind
create_debian_symlinks() {
    if [ "$PKG_MGR" = "apt" ]; then
        [ -f /usr/bin/batcat ] && [ ! -e "$LOCAL_BIN/bat" ] && ln -sf /usr/bin/batcat "$LOCAL_BIN/bat"
        [ -f /usr/bin/fdfind ] && [ ! -e "$LOCAL_BIN/fd" ] && ln -sf /usr/bin/fdfind "$LOCAL_BIN/fd"
    fi
}

# Base packages plus every CLI tool, then a check that each one actually runs
# from PATH. Returns non-zero, naming what's missing, if anything isn't there.
install_shell_tools() {
    mkdir -p "$LOCAL_BIN"
    export PATH="$LOCAL_BIN:$PATH"

    # Same tools on both; Debian/Ubuntu name fd and the GitHub CLI differently
    local pkgs
    case "$PKG_MGR" in
        pacman) pkgs=(curl unzip tar git jq bat fzf ripgrep fd btop micro github-cli
                      eza zoxide lazygit tealdeer starship) ;;
        apt)    pkgs=(curl unzip tar git jq bat fzf ripgrep fd-find btop micro gh
                      eza zoxide lazygit tealdeer starship) ;;
    esac

    print_status "Installing packages..."
    pkg_install "${pkgs[@]}"
    create_debian_symlinks

    # Old GitHub copies shadow the package on PATH and never update
    local tool
    for tool in "${LOCAL_TOOLS[@]}"; do
        if [ -f "$LOCAL_BIN/$tool" ] && [ -x "/usr/bin/$tool" ]; then
            rm -f "$LOCAL_BIN/$tool"
            print_status "Removed the old ~/.local/bin/$tool (the package replaces it)"
        fi
    done
    for tool in "${RETIRED_TOOLS[@]}"; do
        if [ -f "$LOCAL_BIN/$tool" ]; then
            rm -f "$LOCAL_BIN/$tool"
            print_status "Removed $tool (no longer part of LiteBash)"
        fi
    done

    local missing=() bin
    for bin in curl unzip tar git jq bat rg fd btop micro gh "${LOCAL_TOOLS[@]}"; do
        command -v "$bin" &>/dev/null || missing+=("$bin")
    done
    if [ ${#missing[@]} -gt 0 ]; then
        print_warning "Missing after install: ${missing[*]}"
        return 1
    fi
    print_success "All CLI tools installed"
}

# link_files <dest_dir> <src>... — symlink each source into dest_dir.
# Non-zero if any link could not be created.
link_files() {
    local dest="$1" src rc=0
    shift
    mkdir -p "$dest"
    for src in "$@"; do
        safe_symlink "$src" "$dest/$(basename "$src")" || rc=1
    done
    return $rc
}

# setup_rc_file <rc_file> <name> <entry> <conflict_regex>
# Makes <rc_file> source ~/.local/share/<entry> (e.g. litebash/litebash.sh).
# If it loads a framework that would fight the bundle (oh-my-bash, bash-it,
# distro configs), offers to replace it, keeping the original as
# <rc_file>.pre-<bundle> — the uninstaller restores from there. An empty
# <conflict_regex> skips that check. The line it writes is valid fish too.
setup_rc_file() {
    local rc="$1" name="$2" entry="$3" conflicts="$4"
    local line="[ -f ~/.local/share/$entry ] && source ~/.local/share/$entry"
    local backup="$rc.pre-${entry%%/*}"
    # shellcheck disable=SC2088  # display only
    local rc_name="~${rc#"$HOME"}"

    if [[ -n "$conflicts" && -f "$rc" ]] && grep -qE "$conflicts" "$rc"; then
        print_warning "$rc_name loads a config that conflicts with $name (framework or distro defaults)"
        # Defaults to yes: declining appends $name to a config it fights with.
        if confirm "Replace $rc_name? The original is kept as ${backup##*/}" y; then
            # Never overwrite the first backup: it's the one uninstall restores
            [[ -e "$backup" ]] && backup="$backup.$(date +%Y%m%d-%H%M%S)"
            cp "$rc" "$backup"
            printf 'export PATH="$HOME/.local/bin:$PATH"\n\n# %s\n%s\n' "$name" "$line" > "$rc"
            print_success "Wrote a clean $rc_name (backup: ${backup##*/})"
            return 0
        fi
        print_warning "Keeping $rc_name — $name is added to it, but expect conflicts"
    fi

    if grep -qF "$entry" "$rc" 2>/dev/null; then
        print_status "$name already in $rc_name"
        return 0
    fi
    printf '\n# %s\n%s\n' "$name" "$line" >> "$rc"
    print_success "Added $name to $rc_name"
}

# remove_rc_entry <rc_file> <bundle_name> <entry>
# Undoes setup_rc_file: drops the "# <bundle_name>" line, the line naming
# <entry> and the blank line before them. Writes back with cat, so an rc file
# that is a symlink (a dotfiles repo) stays one.
remove_rc_entry() {
    local rc="$1" name="$2" entry="$3"
    [[ -f "$rc" ]] || return 0
    local tmp
    tmp=$(mktemp) || return 1
    if awk -v header="# $name" -v entry="$entry" '
        index($0, entry) { next }
        $0 == header     { blank = 0; next }
        blank            { print ""; blank = 0 }
        $0 == ""         { blank = 1; next }
                         { print }
        END              { if (blank) print "" }
    ' "$rc" > "$tmp"; then
        cat "$tmp" > "$rc"
    fi
    rm -f "$tmp"
}

install_starship_config() {
    safe_symlink "$SHARED_STARSHIP_TOML" "$HOME/.config/starship.toml" "starship.toml"
}

# Make bash the login shell (CachyOS defaults to fish)
set_bash_login_shell() {
    local bash_path current
    bash_path=$(command -v bash)
    current=$(getent passwd "$USER" | cut -d: -f7)
    if [[ "${current##*/}" == "bash" ]]; then
        print_success "bash is already the default shell"
        return 0
    fi

    print_status "Setting bash as default shell..."
    if sudo chsh -s "$bash_path" "$USER" && [[ "$(getent passwd "$USER" | cut -d: -f7)" == "$bash_path" ]]; then
        print_success "Set bash as default shell"
        return 0
    fi
    print_warning "Could not change the default shell. Run: chsh -s $bash_path"
    return 1
}

# Remove what install_shell_tools put in ~/.local/bin
uninstall_local_tools() {
    local tool
    for tool in "${LOCAL_TOOLS[@]}"; do
        if [ -f "$LOCAL_BIN/$tool" ]; then
            rm -f "$LOCAL_BIN/$tool"
            print_status "Removed $tool"
        fi
    done

    # The Debian bat/fd symlinks
    [ -L "$LOCAL_BIN/bat" ] && rm -f "$LOCAL_BIN/bat"
    [ -L "$LOCAL_BIN/fd" ] && rm -f "$LOCAL_BIN/fd"
    print_success "Removed tools from ~/.local/bin"
}

# Print the command that removes LiteBash's system packages, listing only
# those actually installed: apt aborts the whole removal on an unknown name.
print_pkg_removal_instructions() {
    local candidates=() installed=() pkg cmd
    if command -v pacman &>/dev/null; then
        candidates=(eza bat fzf ripgrep fd btop micro github-cli zoxide lazygit tealdeer starship)
        for pkg in "${candidates[@]}"; do
            pacman -Qq "$pkg" &>/dev/null && installed+=("$pkg")
        done
        cmd="sudo pacman -Rs"
    elif command -v dpkg-query &>/dev/null; then
        candidates=(eza bat fzf ripgrep fd-find btop micro gh zoxide lazygit tealdeer starship)
        for pkg in "${candidates[@]}"; do
            dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" && installed+=("$pkg")
        done
        cmd="sudo apt remove"
    fi
    [ ${#installed[@]} -gt 0 ] || return 0
    print_status "To remove the system packages, run:"
    echo "  $cmd ${installed[*]}"
}

# Remove starship.toml only if it is still our link
uninstall_starship_config() {
    local cfg="$HOME/.config/starship.toml"
    if [[ -L "$cfg" && "$(readlink -f "$cfg")" == "$SHARED_STARSHIP_TOML" ]]; then
        rm -f "$cfg"
        print_success "Removed starship.toml"
    fi
}

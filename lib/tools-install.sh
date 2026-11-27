#!/usr/bin/env bash
# mypctools/lib/tools-install.sh
# Packages, CLI tools and shell-config helpers for litebash.
#
# Caller sets LOCAL_BIN. Installers also source lib/distro-detect.sh, which the
# install functions here need; uninstallers only use the uninstall helpers.

_TOOLS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARED_STARSHIP_TOML="$(readlink -f "$_TOOLS_LIB_DIR/../scripts/shared/prompt/starship.toml")"
ARCH="${ARCH:-$(uname -m)}"

source "$_TOOLS_LIB_DIR/print.sh"
source "$_TOOLS_LIB_DIR/symlink.sh"
source "$_TOOLS_LIB_DIR/github.sh"

# Tools that may end up in ~/.local/bin when no distro package provides them
LOCAL_TOOLS=(fzf eza zoxide lazygit tldr starship)

# Tools litebash no longer installs; install_shell_tools deletes our old copies
RETIRED_TOOLS=(glow dysk dust yazi)

# Try the distro package before a GitHub release. Packages don't rot when
# upstream renames a release asset, and don't spend the GitHub API quota.
# Usage: _tools_pkg_first <binary> <pacman-pkg> <apt-pkg>
_tools_pkg_first() {
    local binary="$1" pkg

    if command -v "$binary" &>/dev/null; then
        print_success "$binary already installed"
        return 0
    fi

    case "$PKG_MGR" in
        pacman) pkg="$2" ;;
        apt)    pkg="$3" ;;
    esac
    [ -n "$pkg" ] || return 1

    # Quiet: on older Debian/Ubuntu releases many of these aren't packaged,
    # and the GitHub fallback handles that.
    pkg_install "$pkg" &>/dev/null
    if command -v "$binary" &>/dev/null; then
        print_success "Installed $binary via $PKG_MGR"
        return 0
    fi
    return 1
}

# Install <binary> into LOCAL_BIN from the newest GitHub release asset whose
# name ends with <regex>: either the raw binary, or an archive containing it.
# Usage: _tools_github <owner/repo> <binary> <regex>
_tools_github() {
    local repo="$1" binary="$2" pattern="$3" url tmp_dir rc

    print_status "Installing $binary from GitHub ($repo)..."
    url=$(github_asset_url "$repo" "$pattern") || return 1

    tmp_dir=$(mktemp -d)
    (
        cd "$tmp_dir" || exit 1
        file="${url##*/}"
        curl -fsSL -o "$file" "$url" || exit 1
        case "$file" in
            *.tar.gz|*.tgz) tar xzf "$file" || exit 1 ;;
            *.tar.xz)       tar xJf "$file" || exit 1 ;;
            *.zip)          unzip -q "$file" || exit 1 ;;
            *)              mv "$file" "$binary" ;;
        esac
        found=$(find . -type f -name "$binary" | head -1)
        [ -n "$found" ] || exit 1
        mkdir -p "$LOCAL_BIN"
        install -m 755 "$found" "$LOCAL_BIN/$binary"
    )
    rc=$?
    rm -rf "$tmp_dir"

    # Catch a build that can't run here (e.g. linked against a newer glibc)
    # now, rather than at first use.
    if [ $rc -eq 0 ] && ! "$LOCAL_BIN/$binary" --version &>/dev/null; then
        rm -f "$LOCAL_BIN/$binary"
        rc=1
    fi

    if [ $rc -eq 0 ]; then
        print_success "Installed $binary"
    else
        print_warning "Failed to install $binary"
    fi
    return $rc
}

# Install starship via its official script (see Design Decisions in CLAUDE.md)
_tools_install_starship() {
    print_status "Installing starship..."
    if curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$LOCAL_BIN"; then
        print_success "Installed starship"
    else
        print_warning "Failed to install starship"
        return 1
    fi
}

# The CLI tools beyond the base packages. Failures are reported by the
# caller's final check, so each line only has to try.
install_all_tools() {
    # lazygit (a goreleaser project) labels arm64 assets "arm64"
    local goarch="$ARCH"
    [ "$ARCH" = "aarch64" ] && goarch="arm64"
    # eza publishes no aarch64 musl build
    local eza_libc="musl"
    [ "$ARCH" = "aarch64" ] && eza_libc="gnu"

    # Packaged fzf before 0.48 (Ubuntu 22.04/24.04, Debian 12) has no
    # --bash/--zsh shell integration; a current one in LOCAL_BIN takes precedence.
    if ! fzf --bash &>/dev/null; then
        local fzf_arch="amd64"
        [ "$ARCH" = "aarch64" ] && fzf_arch="arm64"
        _tools_github junegunn/fzf fzf "-linux_${fzf_arch}\.tar\.gz"
    fi

    _tools_pkg_first eza eza eza \
        || _tools_github eza-community/eza eza "eza_${ARCH}-unknown-linux-${eza_libc}\.tar\.gz"
    _tools_pkg_first zoxide zoxide zoxide \
        || _tools_github ajeetdsouza/zoxide zoxide "-${ARCH}-unknown-linux-musl\.tar\.gz"
    _tools_pkg_first lazygit lazygit lazygit \
        || _tools_github jesseduffield/lazygit lazygit "_linux_${goarch}\.tar\.gz"
    _tools_pkg_first tldr tealdeer tealdeer \
        || _tools_github tealdeer-rs/tealdeer tldr "tealdeer-linux-${ARCH}-musl"
    _tools_pkg_first starship starship starship \
        || _tools_install_starship
}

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

    # Arch packages every tool; on Debian/Ubuntu the extras vary by release,
    # so they go through install_all_tools' per-tool GitHub fallback instead.
    local pkgs
    case "$PKG_MGR" in
        pacman) pkgs=(curl unzip tar git jq bat fzf ripgrep fd btop micro github-cli
                      eza zoxide lazygit tealdeer starship) ;;
        apt)    pkgs=(curl unzip tar git jq bat fzf ripgrep fd-find btop micro gh) ;;
    esac

    print_status "Installing packages..."
    pkg_install "${pkgs[@]}"
    create_debian_symlinks
    install_all_tools

    local tool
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
# <rc_file>.pre-<bundle> — the uninstaller restores from there.
setup_rc_file() {
    local rc="$1" name="$2" entry="$3" conflicts="$4"
    local line="[ -f ~/.local/share/$entry ] && source ~/.local/share/$entry"
    local backup="$rc.pre-${entry%%/*}"
    # shellcheck disable=SC2088  # display only
    local rc_name="~/${rc##*/}"

    if [[ -f "$rc" ]] && grep -qE "$conflicts" "$rc"; then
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

# Link the shared starship config
install_starship_config() {
    mkdir -p "$HOME/.config"
    safe_symlink "$SHARED_STARSHIP_TOML" "$HOME/.config/starship.toml" "starship.toml"
}

# Uninstall all tools from ~/.local/bin + symlinks
uninstall_local_tools() {
    print_status "Removing GitHub-installed tools from ~/.local/bin..."

    for tool in "${LOCAL_TOOLS[@]}"; do
        if [ -f "$LOCAL_BIN/$tool" ]; then
            rm -f "$LOCAL_BIN/$tool"
            print_status "Removed $tool"
        fi
    done

    # Remove Debian symlinks
    [ -L "$LOCAL_BIN/bat" ] && rm -f "$LOCAL_BIN/bat"
    [ -L "$LOCAL_BIN/fd" ] && rm -f "$LOCAL_BIN/fd"

    print_success "Removed tools from ~/.local/bin"
}

# Print the command that removes this bundle's system packages, listing only
# those actually installed: apt aborts the whole removal on an unknown name.
# Usage: print_pkg_removal_instructions [extra packages...]
print_pkg_removal_instructions() {
    local candidates=() installed=() pkg cmd
    if command -v pacman &>/dev/null; then
        candidates=(eza bat fzf ripgrep fd btop micro github-cli zoxide lazygit tealdeer starship "$@")
        for pkg in "${candidates[@]}"; do
            pacman -Qq "$pkg" &>/dev/null && installed+=("$pkg")
        done
        cmd="sudo pacman -Rs"
    elif command -v dpkg-query &>/dev/null; then
        candidates=(eza bat fzf ripgrep fd-find btop micro gh zoxide lazygit tealdeer starship "$@")
        for pkg in "${candidates[@]}"; do
            dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" && installed+=("$pkg")
        done
        cmd="sudo apt remove"
    fi
    [ ${#installed[@]} -gt 0 ] || return 0
    print_status "To remove the system packages, run:"
    echo "  $cmd ${installed[*]}"
}

# Remove starship config only if it points to our shared config
uninstall_starship_config() {
    if [ -L "$HOME/.config/starship.toml" ]; then
        local target
        target=$(readlink -f "$HOME/.config/starship.toml" 2>/dev/null)
        local shared_resolved
        shared_resolved=$(readlink -f "$SHARED_STARSHIP_TOML" 2>/dev/null)
        if [[ "$target" == "$shared_resolved" ]]; then
            rm -f "$HOME/.config/starship.toml"
            print_success "Removed starship.toml"
        else
            print_status "starship.toml points elsewhere, leaving in place"
        fi
    elif [ -f "$HOME/.config/starship.toml" ]; then
        print_status "starship.toml is a regular file (not managed by us), leaving in place"
    fi
}

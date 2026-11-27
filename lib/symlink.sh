#!/usr/bin/env bash
# safe_symlink <source> <target> [name] — link <target> to <source>. A file
# already at <target> is moved aside to <target>.backup.<date> first; one of
# our own links (e.g. the previous theme) is just replaced. Needs lib/print.sh.

_SYMLINK_REPO="$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")"

safe_symlink() {
    local source target="$2" name="${3:-$(basename "$2")}" backup
    source=$(readlink -f "$1" 2>/dev/null)

    if [[ ! -e "$source" ]]; then
        print_warning "Source not found: $1"
        return 1
    fi

    if [[ -L "$target" && "$(readlink -f "$target")" == "$source" ]]; then
        print_success "$name already configured"
        return 0
    fi

    if [[ -L "$target" && "$(readlink -f "$target")" == "$_SYMLINK_REPO"/* ]]; then
        rm "$target"
    elif [[ -e "$target" || -L "$target" ]]; then
        backup="$target.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$target" "$backup"
        print_status "Backed up existing $name to: $(basename "$backup")"
    fi

    mkdir -p "$(dirname "$target")"
    if ln -sf "$source" "$target"; then
        print_success "Linked $name"
    else
        print_warning "Failed to link $name"
        return 1
    fi
}

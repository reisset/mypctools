#!/usr/bin/env bash
# LiteBash - Speed-focused bash environment
# Part of mypctools: https://github.com/reisset/mypctools

# Ensure ~/.local/bin is in PATH
[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# Source config files
LITEBASH_DIR="$HOME/.local/share/litebash"
[ -f "$LITEBASH_DIR/aliases.sh" ] && source "$LITEBASH_DIR/aliases.sh"
[ -f "$LITEBASH_DIR/functions.sh" ] && source "$LITEBASH_DIR/functions.sh"

# Quick reference (points to local copy)
alias tools='bat --paging=never "$LITEBASH_DIR/TOOLS.md" 2>/dev/null || command cat "$LITEBASH_DIR/TOOLS.md"'

# FZF defaults
export FZF_DEFAULT_OPTS="--multi"

# Initialize tools
command -v zoxide &>/dev/null && eval "$(zoxide init bash)" && {
    # Override zoxide's cd to enable auto-ls
    __zoxide_cd() {
        \builtin cd -- "$@" && _auto_ls
    }
}
# The installer guarantees fzf 0.48+, which ships its own shell integration
command -v fzf &>/dev/null && eval "$(fzf --bash 2>/dev/null)"
command -v starship &>/dev/null && eval "$(starship init bash)"

# Set default editor
export EDITOR=micro

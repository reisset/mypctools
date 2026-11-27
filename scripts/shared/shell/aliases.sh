# shellcheck shell=bash
# LiteBash aliases. Each replacement applies only when its tool is installed.
# grep and find keep their names: rg and fd take different flags, so
# `grep -r` would silently become rg's --replace.

# _auto_ls runs after every cd (functions.sh and the zoxide override)
if command -v eza &>/dev/null; then
    alias ls='eza -lh --group-directories-first --icons=auto'
    alias ll='eza -alh --group-directories-first --icons=auto'
    alias lt='eza --tree --level=2 --long --icons --git'
    # Explicit '.': with no path, eza reads file names from a piped stdin,
    # which would swallow the input of e.g. `... | while read d; do cd "$d"; done`
    _auto_ls() { eza -lh --group-directories-first --icons=auto .; }
else
    alias ll='ls -alh'
    _auto_ls() { command ls -lh --color=auto; }
fi

command -v bat &>/dev/null && alias cat='bat --paging=never'
command -v btop &>/dev/null && alias top='btop'
if command -v micro &>/dev/null; then
    alias vim='micro'
    alias nano='micro'
fi

# Git shortcuts
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias lg='lazygit'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Utilities
alias c='clear'
alias h='history'
alias q='exit'
alias md='mkdir -p'
alias rd='rmdir'
alias please='sudo'

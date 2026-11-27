#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/print.sh"

if command -v npm &>/dev/null; then
    npm uninstall --global --prefix "$HOME/.local" --loglevel=error @owloops/claude-powerline
fi
rm -f "$HOME/.config/claude-powerline/config.json"
rmdir "$HOME/.config/claude-powerline" 2>/dev/null
# The bash statusline older versions installed
rm -f "$HOME/.claude/statusline.sh"

settings="$HOME/.claude/settings.json"
if [[ -f "$settings" ]] && command -v jq &>/dev/null && jq -e '.statusLine' "$settings" &>/dev/null; then
    tmp=$(mktemp)
    jq 'del(.statusLine)' "$settings" > "$tmp" && cat "$tmp" > "$settings"
    rm -f "$tmp"
fi

# Older versions also added the alias for zsh and fish
for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.config/fish/config.fish"; do
    [[ -f "$rc" ]] && sed -i '/^# Claude Code shortcut$/d; /^alias cdsp[= ]/d' "$rc"
done

print_success "Removed the statusline and the cdsp alias. Restart your shell."

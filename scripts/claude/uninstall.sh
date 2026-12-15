#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/print.sh"

rm -f "$HOME/.claude/statusline.sh"
# The claude-powerline statusline older versions installed
rm -rf "$HOME/.local/lib/node_modules/@owloops/claude-powerline" "$HOME/.config/claude-powerline" "$HOME/.claude/powerline"
rm -f "$HOME/.local/bin/claude-powerline"
rmdir "$HOME/.local/lib/node_modules/@owloops" 2>/dev/null

if [[ -e "$HOME/.claude/CLAUDE.md" ]]; then
    if cmp -s "$SCRIPT_DIR/CLAUDE.global.md" "$HOME/.claude/CLAUDE.md"; then
        rm -f "$HOME/.claude/CLAUDE.md"
    else
        print_warning "Kept ~/.claude/CLAUDE.md: it was edited"
    fi
fi
for agent in "$SCRIPT_DIR"/agents/*.md; do
    rm -f "$HOME/.claude/agents/$(basename "$agent")"
done
rmdir "$HOME/.claude/agents" 2>/dev/null

settings="$HOME/.claude/settings.json"
if [[ -f "$settings" ]] && command -v jq &>/dev/null && jq -e '.statusLine or .env.CLAUDE_CODE_SUBAGENT_MODEL' "$settings" &>/dev/null; then
    tmp=$(mktemp)
    jq 'del(.statusLine, .env.CLAUDE_CODE_SUBAGENT_MODEL) | if .env == {} then del(.env) else . end' "$settings" > "$tmp" && cat "$tmp" > "$settings"
    rm -f "$tmp"
fi

# Older versions also added the alias for zsh and fish
for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.config/fish/config.fish"; do
    [[ -f "$rc" ]] && sed -i '/^# Claude Code shortcut$/d; /^alias cdsp[= ]/d' "$rc"
done

print_success "Removed the Claude config, statusline and cdsp alias. Restart your shell."

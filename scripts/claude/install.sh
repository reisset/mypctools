#!/usr/bin/env bash
# Claude Code: global CLAUDE.md, Explore/maker agents, statusline and the cdsp alias

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/distro-detect.sh"

# jq merges settings.json below, and statusline.sh needs it at runtime
if ! command -v jq &>/dev/null; then
    pkg_install jq
    command -v jq &>/dev/null || { print_error "jq is required but could not be installed"; exit 1; }
fi

mkdir -p "$HOME/.claude"

# Skills older versions copied in; Claude Code now ships official equivalents
for skill in bloat-remover docx-expert pdf-expert pptx-expert writing-clearly-and-concisely xlsx-expert; do
    if [[ -e "$HOME/.claude/skills/$skill" ]]; then
        rm -rf "$HOME/.claude/skills/$skill"
        print_status "Removed legacy skill: $skill"
    fi
done

# copy_config <source> <dest> <mode>: updates overwrite dest; a copy edited on
# this machine is moved aside first, the same way safe_symlink does.
copy_config() {
    local backup
    if [[ -e "$2" ]] && ! cmp -s "$1" "$2"; then
        backup="$2.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$2" "$backup"
        print_status "Backed up existing $(basename "$2") to: $(basename "$backup")"
    fi
    install -m "$3" "$1" "$2"
}

# The repo copy is named CLAUDE.global.md so Claude Code doesn't load it as this
# directory's own CLAUDE.md.
copy_config "$SCRIPT_DIR/CLAUDE.global.md" "$HOME/.claude/CLAUDE.md" 644
mkdir -p "$HOME/.claude/agents"
install -m 644 "$SCRIPT_DIR"/agents/*.md "$HOME/.claude/agents/"
print_success "Installed CLAUDE.md and agents"

copy_config "$SCRIPT_DIR/statusline.sh" "$HOME/.claude/statusline.sh" 755 || exit 1

# Write through cat rather than mv, so the file keeps its permissions (and
# stays a symlink, if it is one)
settings="$HOME/.claude/settings.json"
[[ -s "$settings" ]] || echo '{}' > "$settings"
tmp=$(mktemp)
if ! jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh", "padding": 0, "refreshInterval": 60} | .env.CLAUDE_CODE_SUBAGENT_MODEL = "sonnet"' "$settings" > "$tmp"; then
    rm -f "$tmp"
    print_error "Could not update $settings (is it valid JSON?)"
    exit 1
fi
cat "$tmp" > "$settings"
rm -f "$tmp"

# The claude-powerline statusline older versions installed
rm -rf "$HOME/.local/lib/node_modules/@owloops/claude-powerline" "$HOME/.config/claude-powerline" "$HOME/.claude/powerline"
rm -f "$HOME/.local/bin/claude-powerline"
rmdir "$HOME/.local/lib/node_modules/@owloops" 2>/dev/null
print_success "Installed the statusline"

if ! grep -q "alias cdsp=" "$HOME/.bashrc" 2>/dev/null; then
    printf "\n# Claude Code shortcut\nalias cdsp='claude --dangerously-skip-permissions'\n" >> "$HOME/.bashrc"
    print_success "Added the cdsp alias to ~/.bashrc"
fi

echo ""
print_success "Done. Restart your shell and Claude Code."

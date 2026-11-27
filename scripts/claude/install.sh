#!/usr/bin/env bash
# Claude Code: statusline and the cdsp alias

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

install -m 755 "$SCRIPT_DIR/statusline.sh" "$HOME/.claude/statusline.sh"

# Write through cat rather than mv, so the file keeps its permissions (and
# stays a symlink, if it is one)
settings="$HOME/.claude/settings.json"
[[ -s "$settings" ]] || echo '{}' > "$settings"
tmp=$(mktemp)
if ! jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh", "padding": 0}' "$settings" > "$tmp"; then
    rm -f "$tmp"
    print_error "Could not update $settings (is it valid JSON?)"
    exit 1
fi
cat "$tmp" > "$settings"
rm -f "$tmp"
print_success "Installed the statusline"

if ! grep -q "alias cdsp=" "$HOME/.bashrc" 2>/dev/null; then
    printf "\n# Claude Code shortcut\nalias cdsp='claude --dangerously-skip-permissions'\n" >> "$HOME/.bashrc"
    print_success "Added the cdsp alias to ~/.bashrc"
fi

echo ""
print_success "Done. Restart your shell and Claude Code."

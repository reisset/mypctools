#!/usr/bin/env bash
# Claude Code: global CLAUDE.md, Explore/maker agents, claude-powerline statusline and the cdsp alias

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/distro-detect.sh"

# jq merges settings.json below; Node runs the statusline
need=()
command -v jq &>/dev/null || need+=(jq)
if ! command -v node &>/dev/null || ! command -v npm &>/dev/null; then
    need+=(nodejs npm)
fi
[[ ${#need[@]} -eq 0 ]] || pkg_install "${need[@]}"
command -v jq &>/dev/null || { print_error "jq is required but could not be installed"; exit 1; }
{ command -v node && command -v npm; } &>/dev/null || { print_error "Node.js is required but could not be installed"; exit 1; }

mkdir -p "$HOME/.claude"

# Skills older versions copied in; Claude Code now ships official equivalents
for skill in bloat-remover docx-expert pdf-expert pptx-expert writing-clearly-and-concisely xlsx-expert; do
    if [[ -e "$HOME/.claude/skills/$skill" ]]; then
        rm -rf "$HOME/.claude/skills/$skill"
        print_status "Removed legacy skill: $skill"
    fi
done

# The repo copy is named CLAUDE.global.md so Claude Code doesn't load it as this
# directory's own CLAUDE.md. Updates overwrite ~/.claude/CLAUDE.md; a copy
# edited on this machine is moved aside first, the same way safe_symlink does.
claude_md="$HOME/.claude/CLAUDE.md"
if [[ -e "$claude_md" ]] && ! cmp -s "$SCRIPT_DIR/CLAUDE.global.md" "$claude_md"; then
    backup="$claude_md.backup.$(date +%Y%m%d_%H%M%S)"
    mv "$claude_md" "$backup"
    print_status "Backed up existing CLAUDE.md to: $(basename "$backup")"
fi
install -m 644 "$SCRIPT_DIR/CLAUDE.global.md" "$claude_md"
mkdir -p "$HOME/.claude/agents"
install -m 644 "$SCRIPT_DIR"/agents/*.md "$HOME/.claude/agents/"
print_success "Installed CLAUDE.md and agents"

# Runs on every update (autosync), so updating mypctools updates claude-powerline too.
# @1 because a new major can change the config format. --engine-strict makes npm
# refuse a release that needs a newer Node than the distro ships, keeping the
# working one, instead of installing one that can't run.
if ! npm install --global --prefix "$HOME/.local" --engine-strict --no-fund --no-audit --loglevel=error @owloops/claude-powerline@1; then
    print_error "Could not install claude-powerline"
    exit 1
fi

# The stock look. ~/.claude/claude-powerline.json (what /powerline writes) takes
# precedence over this file, so a machine's own tweaks survive updates.
mkdir -p "$HOME/.config/claude-powerline"
install -m 644 "$SCRIPT_DIR/claude-powerline.json" "$HOME/.config/claude-powerline/config.json"

# Prove it runs before pointing Claude Code at it
if ! echo '{}' | "$HOME/.local/bin/claude-powerline" >/dev/null 2>&1; then
    print_error "claude-powerline is installed but doesn't run (Node $(node --version))"
    exit 1
fi

# Write through cat rather than mv, so the file keeps its permissions (and
# stays a symlink, if it is one)
settings="$HOME/.claude/settings.json"
[[ -s "$settings" ]] || echo '{}' > "$settings"
tmp=$(mktemp)
if ! jq '.statusLine = {"type": "command", "command": "~/.local/bin/claude-powerline", "padding": 0} | .env.CLAUDE_CODE_SUBAGENT_MODEL = "sonnet"' "$settings" > "$tmp"; then
    rm -f "$tmp"
    print_error "Could not update $settings (is it valid JSON?)"
    exit 1
fi
cat "$tmp" > "$settings"
rm -f "$tmp"

# The bash statusline older versions installed
rm -f "$HOME/.claude/statusline.sh"
print_success "Installed the statusline"

if ! grep -q "alias cdsp=" "$HOME/.bashrc" 2>/dev/null; then
    printf "\n# Claude Code shortcut\nalias cdsp='claude --dangerously-skip-permissions'\n" >> "$HOME/.bashrc"
    print_success "Added the cdsp alias to ~/.bashrc"
fi

echo ""
print_success "Done. Restart your shell and Claude Code."

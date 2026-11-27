# Claude Code Setup

Personal Claude Code config: custom statusline and a shell alias.

Part of [mypctools](https://github.com/reisset/mypctools) - run from the main TUI or directly:

```bash
./scripts/claude/install.sh
```

Then restart your shell to get the `cdsp` alias.

## What Gets Installed

- `~/.claude/statusline.sh` - Custom status bar (model, context %, git branch)
- `cdsp` alias - Shortcut for `claude --dangerously-skip-permissions`

Older versions also copied document skills into `~/.claude/skills/`. Claude Code now ships official equivalents, so the installer removes them.

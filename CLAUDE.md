# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Context

mypctools is a personal set of bash script bundles for setting up fresh Linux machines, with a small bash launcher (`mypctools`) for a menu and CLI. It is used to bootstrap a new machine (CachyOS, Ubuntu, Raspberry Pi), install a few script bundles, and then largely not opened again: favour future-proofing, unattended operation and fewer moving parts over features.

## UI/UX Principles

Default to minimal and concise for all UI text. Never add verbose descriptions to standard menu items. Less is more.

## Workflow

When implementing UI changes from a plan, show a preview of text content (labels, menu items, copy) BEFORE writing code. Ask for approval on wording before implementing.

## Architecture

```
mypctools/
├── mypctools                   # Launcher: menu, CLI, update (bash, symlinked into ~/.local/bin)
├── scripts/                    # Script bundles with install/uninstall.sh each
│   ├── shared/                 # starship.toml, aliases.sh, TOOLS.md
│   ├── litebash/               # bash + modern CLI tools (shell config only)
│   ├── litefish/               # fish config + .bashrc hand-off; same tools as litebash
│   ├── ghostty/, kitty/        # one-line wrappers around terminal_install, plus theme configs
│   ├── fastfetch/              # Custom fastfetch config
│   ├── gnome-ubuntu/           # Ubuntu GNOME defaults for Arch (paru); settings.sh holds every setting
│   ├── claude/                 # CLAUDE.md + agents, claude-powerline statusline, cdsp alias
│   └── spicetify/              # Spotify theming
├── lib/                        # Bash libraries
│   ├── print.sh                # Output, confirm/simple_choose, init_sudo (pure bash)
│   ├── distro-detect.sh        # Sets DISTRO_TYPE (arch|debian), PKG_MGR; pkg_install / pkg_refresh
│   ├── tools-install.sh        # LiteBash/LiteFish: CLI tools, rc file, login shell, uninstall helpers
│   ├── terminal-install.sh     # terminal_install / terminal_uninstall for ghostty and kitty
│   └── symlink.sh              # safe_symlink(): idempotent, backs up what it replaces
├── .github/workflows/lint.yml  # bash -n + ShellCheck on every push to main
├── install.sh                  # curl|bash installer
└── uninstall.sh
```

## Key Patterns

**Adding a new script bundle**: Create `scripts/<name>/` with `install.sh` and optionally `uninstall.sh`, then add one line to `BUNDLES` in `mypctools`. Set autosync to `yes` only for config-only bundles (safe to re-run silently); leave `no` for bundles that install packages or have side-effects.

**Installing packages**: always `pkg_install <pkg>...` (lib/distro-detect.sh), never `$PKG_INSTALL` or `sudo apt`/`pacman` directly. It batches into one transaction, falls back to one package at a time (one unknown name fails a whole apt run), refreshes the apt index once per run, and waits out the dpkg lock.

**litebash/litefish tooling**: `lib/tools-install.sh` provides `install_shell_tools` (packages + CLI tools + a final check that each binary exists), `link_files`, `setup_rc_file` (with `remove_rc_entry` as its undo) and `set_bash_login_shell`. The canonical `starship.toml` lives in `scripts/shared/prompt/`; aliases live in `scripts/shared/shell/aliases.sh`. Both bundles install the same tools and share `starship.toml` and `TOOLS.md`; each uninstaller keeps `starship.toml` while the other bundle is installed.

**Terminal bundles**: `terminal_install <name> <config>` links `scripts/<name>/configs/<name>-<theme>.<ext>`, then saves the theme to `~/.config/<name>/.theme`. A new theme is one config file per terminal plus an entry in `THEMES` and `select_theme`. Ghostty's installed marker is that `.theme` file, not `config.ghostty`, because Ghostty writes its own `config.ghostty` on first launch.

## Distro Support

Targets **CachyOS** (primary Arch flavor) and **Debian/Ubuntu**. The Debian-family floor is Debian 13 / Ubuntu 26.04, where every tool the bundles need is a distro package (amd64 and arm64). Debian 12, Ubuntu 24.04 and older are unsupported: don't add fallbacks or version checks for them. Fedora is intentionally removed and will not be re-added. `DISTRO_TYPE` values: `arch`, `debian`. LiteBash sets bash as the login shell (CachyOS defaults to fish); LiteFish leaves the login shell alone. LiteZsh was retired and won't come back.

## Code Style

- Simple bash over clever one-liners
- Comments only where code isn't self-explanatory
- Bundle scripts exit non-zero on failure; the launcher reports it and carries on
- Use `lib/print.sh` for colored output in script installers
- No version numbers or changelogs inside scripts: git and CHANGELOG.md hold the history

## Design Decisions

**No compiled launcher**: mypctools was a Go/Bubble Tea TUI until November 2026. A binary can't update through git, so every TUI change needed a tag, a release, checksums and a self-updater, and the in-app "Pull Updates" only ever refreshed the scripts. The bash launcher lives in the repo, so updating the repo updates everything. Don't reintroduce a build or release step.

**Runtime clone is a mirror, never merged**: `install.sh` clones to `~/.local/share/mypctools` and symlinks its `mypctools` into `~/.local/bin`. `mypctools update` force-syncs that clone (fetch, unshallow if needed, `reset --hard origin/main`), never `git pull --ff-only`: a plain ff-pull cannot recover if remote history is ever rewritten. `update` refuses to run anywhere else, so it can't wipe a dev checkout; running `./mypctools` from a checkout uses that checkout's scripts, which is how to test changes.

**No system maintenance**: system update, cleanup and the service manager were removed in v0.42.0 — they were never used and were the riskiest thing here (`pacman -Syu`, orphan removal, systemd control). Typing `paru -Syu` beats launching a menu to run it. Don't add them back.

**Packages only**: on the baseline every CLI tool is packaged, so the GitHub-release fallbacks and starship's install script were deleted in November 2026. Release-asset regexes rot silently (three arm64 patterns were broken for months), unauthenticated API calls are limited to 60/hr, and a binary in `~/.local/bin` never updates. The one GitHub download left is spicetify, which no official repo packages: it installs through its vendor's `curl | sh` script and clones its themes from GitHub (`scripts/spicetify/install.sh`).

**Terminals draw their own icons**: the starship prompt, fastfetch and eza use Nerd Font icons. Ghostty and Kitty ship those symbols built in, so the terminal bundles install only JetBrains Mono, which is packaged on every supported distro (Ghostty also has it built in). Alacritty was retired in December 2026: it needs a Nerd Font installed, Debian 13 / Ubuntu 26.04 package none, and the UbuntuMono download plus `lib/github.sh` existed only for that. Ghostty needs OpenGL 4.3 (below that it shows a black window) and is packaged on Arch and Ubuntu 26.04 (universe) but not Debian 13; Kitty is the bundle for those cases. Kitty uses its built-in icons only when no installed font has them, and CachyOS ships Nerd Fonts whose icons come out small, so the Kitty configs `symbol_map` the private-use area to `Symbols Nerd Font Mono`, which Kitty resolves to its bundled copy. Don't add a Nerd Font download back.

**Never `pacman -Sy` on its own**: `-Sy` followed by `-S` is a partial upgrade, which Arch does not support and which can break installed packages when a shared library moves. Arch installs use the current database; if it's stale, `pkg_install` tells the user to run `pacman -Syu`. Debian refreshes with `apt-get update`, which is safe.

**Claude statusline is claude-powerline**: the `claude` bundle npm-installs `@owloops/claude-powerline` into `~/.local` and copies `scripts/claude/claude-powerline.json` (the stock look) to `~/.config/claude-powerline/config.json`. It autosyncs even though it installs packages: Node only when missing, and the npm reinstall on each update is what keeps claude-powerline current. A machine's own `~/.claude/claude-powerline.json` (what the `/powerline` wizard writes) takes precedence, so per-machine looks survive updates. Keep the stock config free of Nerd Font glyphs (the `powerline` and `capsule` styles use them); `tui` and `minimal` render in any terminal. It's kept on purpose for its look: the built-in statusline works but isn't as slick, and Node is the accepted price. Don't propose replacing it. It installs `@1` with `--engine-strict`, then the `echo '{}'` smoke test, so a release that needs a newer Node than the distro ships is refused and the working one stays, and a broken install fails loudly; see `scripts/claude/install.sh`.

**Global CLAUDE.md and agents live in the repo**: `scripts/claude/CLAUDE.global.md` installs to `~/.claude/CLAUDE.md`; it is not named `CLAUDE.md` because Claude Code would load it as that directory's project memory. `agents/*.md` install to `~/.claude/agents/`, and settings gets `env.CLAUDE_CODE_SUBAGENT_MODEL=sonnet`, the default for agents without a model (a model in an agent's frontmatter still wins). Autosync overwrites these, so edit the repo copies; a locally edited `~/.claude/CLAUDE.md` is moved to `.backup.<date>`, not lost. `Explore` deliberately overrides the built-in agent.

**Runtime shell files change on every update**: `litebash.sh`, `aliases.sh`, `functions.sh`, `litefish.fish` and `handoff.sh` are symlinked into the runtime clone, so an edit reaches every machine at its next update, before any installer re-runs. Guard for tools that may be missing (`command -v`). The flip side: local edits to those files are wiped by `update`, so personal additions belong in `~/.bashrc` or `~/.config/fish/config.fish`.

**LiteFish hands off from .bashrc, never chsh**: `handoff.sh`, sourced from `~/.bashrc`, `exec`s fish only for an interactive bash on a terminal that isn't `bash -c` and isn't already under LiteFish (`LITEFISH_ACTIVE`), after checking that fish starts. Where bash is the login shell it stays so, and `$SHELL`, scripts, Claude Code's shell snapshot and Ubuntu's login PATH keep working, and a missing or broken fish falls back to bash instead of locking anyone out. Ghostty and Kitty load their shell integration into the shell they start, which is bash here, so `litefish.fish` sources their fish integration itself (only under `LITEFISH_ACTIVE`). Where fish is already the login shell (a fresh CachyOS without LiteBash), there is no hand-off: `config.fish` loads LiteFish and the terminals inject their fish integration themselves. Treat `handoff.sh` like the login shell: test a change with a pty (`script -qc 'bash -i'`) before pushing, with a stand-in `fish` script first on PATH, since real fish 4 waits under `script` for a terminal reply that never comes. Known gap: if LiteBash later replaces a `.bashrc` that loads a distro config, the hand-off line goes with it; re-run LiteFish.

**Headless is signalled explicitly, not inferred**: `is_noninteractive()` in `lib/print.sh` is true when `MYPCTOOLS_NONINTERACTIVE=1` **or** stdin is not a tty. Testing the tty alone is not enough — the CLI has a real terminal (so `sudo` can prompt) but must not ask questions. Every prompt goes through `confirm` or `simple_choose`, both of which take a default on EOF.

## Launcher (`mypctools`)

- One file of bash; all logic in functions, `main "$@"` on the last line so an update can't rewrite it mid-parse.
- `BUNDLES` registry: `id|name|description|marker|autosync`. Installed = the marker path (relative to `$HOME`) exists.
- Menu runs scripts attached to the terminal with prompts allowed; the `install`/`uninstall` CLI sets `MYPCTOOLS_NONINTERACTIVE=1`, validates every name before running anything, and exits non-zero if any bundle failed.
- `update` re-runs installed autosync bundles headless after pulling, and reports any that failed. It runs the `BUNDLES` list it started with, so a bundle added in that update syncs from the next one, and a removed one is skipped.
- **Releasing**: push to main. CI lints it; machines pick it up at their next `mypctools update`.

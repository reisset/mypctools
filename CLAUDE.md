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
│   ├── alacritty/              # alacritty terminal config (X11 + Wayland)
│   ├── kitty/                  # kitty terminal config (X11 + Wayland)
│   ├── fastfetch/              # Custom fastfetch config
│   ├── gnome-ubuntu/           # Ubuntu GNOME defaults for Arch (uses paru)
│   ├── claude/                 # Claude Code statusline + cdsp alias
│   └── spicetify/              # Spotify theming
├── lib/                        # Bash libraries
│   ├── print.sh                # Zero-dependency print functions (pure ANSI)
│   ├── distro-detect.sh        # Sets DISTRO_TYPE (arch|debian), PKG_MGR; pkg_install / pkg_refresh
│   ├── tools-install.sh        # litebash tools, rc-file and symlink helpers
│   ├── github.sh               # github_asset_url(): release asset lookup with retries
│   ├── shell-setup.sh          # set_default_shell
│   ├── symlink.sh              # safe_symlink() with backup and idempotency
│   └── terminal-install.sh     # Shared lib for terminal emulator installers
├── .github/workflows/lint.yml  # bash -n + ShellCheck on every push to main
├── install.sh                  # curl|bash installer
└── uninstall.sh
```

## Key Patterns

**Adding a new script bundle**: Create `scripts/<name>/` with `install.sh` and optionally `uninstall.sh`, then add one line to `BUNDLES` in `mypctools`. Set autosync to `yes` only for config-only bundles (safe to re-run silently); leave `no` for bundles that install packages or have side-effects.

**Installing packages**: always `pkg_install <pkg>...` (lib/distro-detect.sh), never `$PKG_INSTALL` or `sudo apt`/`pacman` directly. It batches into one transaction, falls back to one package at a time (one unknown name fails a whole apt run), refreshes the apt index once per run, and waits out the dpkg lock.

**litebash tooling**: `lib/tools-install.sh` provides `install_shell_tools` (packages + CLI tools + a final check that each binary exists), `link_files` and `setup_rc_file`. The canonical `starship.toml` lives in `scripts/shared/prompt/`; aliases live in `scripts/shared/shell/aliases.sh`.

## Distro Support

Targets **CachyOS** (primary Arch flavor) and **Debian/Ubuntu**. Fedora is intentionally removed and will not be re-added. `DISTRO_TYPE` values: `arch`, `debian`. Bash only: LiteZsh was retired (bash is the default shell on both families; CachyOS defaults to fish, which litebash switches away from).

## Code Style

- Simple bash over clever one-liners
- Comments only where code isn't self-explanatory
- On failure, return to menu — don't exit the entire app
- Use `lib/print.sh` for colored output in script installers

## Design Decisions

**No compiled launcher**: mypctools was a Go/Bubble Tea TUI until November 2026. A binary can't update through git, so every TUI change needed a tag, a release, checksums and a self-updater, and the in-app "Pull Updates" only ever refreshed the scripts. The bash launcher lives in the repo, so updating the repo updates everything. Don't reintroduce a build or release step.

**Runtime clone is a mirror, never merged**: `install.sh` clones to `~/.local/share/mypctools` and symlinks its `mypctools` into `~/.local/bin`. `mypctools update` force-syncs that clone (fetch, unshallow if needed, `reset --hard origin/main`), never `git pull --ff-only`: a plain ff-pull cannot recover if remote history is ever rewritten. `update` refuses to run anywhere else, so it can't wipe a dev checkout; running `./mypctools` from a checkout uses that checkout's scripts, which is how to test changes.

**No system maintenance**: system update, cleanup and the service manager were removed in v0.42.0 — they were never used and were the riskiest thing here (`pacman -Syu`, orphan removal, systemd control). Typing `paru -Syu` beats launching a menu to run it. Don't add them back.

**Package-first, GitHub second**: CLI tools install from the distro package manager and only scrape a GitHub release when no package provides them (`_tools_pkg_first` in `lib/tools-install.sh`). Release-asset regexes rot silently — three arm64 patterns were broken for months — and unauthenticated API calls are limited to 60/hr.

**Never `pacman -Sy` on its own**: `-Sy` followed by `-S` is a partial upgrade, which Arch does not support and which can break installed packages when a shared library moves. Arch installs use the current database; if it's stale, `pkg_install` tells the user to run `pacman -Syu`. Debian refreshes with `apt-get update`, which is safe.

**Runtime shell files change on every update**: `litebash.sh`, `aliases.sh` and `functions.sh` are symlinked into the runtime clone, so an edit reaches every machine at its next update, before any installer re-runs. Guard for tools that may be missing (`command -v`).

**Headless is signalled explicitly, not inferred**: `is_noninteractive()` in `lib/print.sh` is true when `MYPCTOOLS_NONINTERACTIVE=1` **or** stdin is not a tty. Testing the tty alone is not enough — the CLI has a real terminal (so `sudo` can prompt) but must not ask questions. Every prompt goes through `confirm` or `simple_choose`, both of which take a default on EOF.

## Launcher (`mypctools`)

- One file of bash; all logic in functions, `main "$@"` on the last line so an update can't rewrite it mid-parse.
- `BUNDLES` registry: `id|name|description|marker|autosync`. Installed = the marker path (relative to `$HOME`) exists.
- Menu runs scripts attached to the terminal with prompts allowed; the `install`/`uninstall` CLI sets `MYPCTOOLS_NONINTERACTIVE=1`, validates every name before running anything, and exits non-zero if any bundle failed.
- `update` re-runs installed autosync bundles headless after pulling, and reports any that failed.
- **Releasing**: push to main. CI lints it; machines pick it up at their next `mypctools update`.

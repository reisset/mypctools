# CLAUDE.md

Personal bash script bundles for setting up fresh Linux machines (CachyOS, Ubuntu, Raspberry Pi), plus a small bash launcher (`mypctools`) with a menu and CLI. It bootstraps a machine and is then rarely opened: favour unattended operation and fewer moving parts over features.

## Working here

- UI text: minimal and concise. For planned UI changes, show the wording (labels, menu items, copy) and get approval BEFORE writing code.
- Simple bash over clever one-liners. Comment only what the code can't say.
- No version numbers or changelogs inside scripts: git and CHANGELOG.md hold the history.
- **Pushing to main is the release**: CI lints it (`bash -n`, ShellCheck at warning level) and machines pick it up at their next `mypctools update`.
- To test a change, run `./mypctools` from the checkout: it uses that checkout's scripts.

## Layout

```
mypctools                   # Launcher: BUNDLES registry, menu, CLI, update
install.sh, uninstall.sh    # curl|bash installer and its undo
lib/
  print.sh                  # Output, confirm/simple_choose, init_sudo, is_noninteractive
  distro-detect.sh          # DISTRO_TYPE (arch|debian), PKG_MGR; pkg_install / pkg_refresh
  tools-install.sh          # LiteBash/LiteFish: CLI tools, rc files, login shell, uninstall helpers
  terminal-install.sh       # terminal_install / terminal_uninstall, THEMES
  symlink.sh                # safe_symlink: idempotent, backs up what it replaces
scripts/
  shared/                   # prompt/starship.toml, shell/aliases.sh (bash only), shell/TOOLS.md
  litebash/, litefish/      # bash or fish config, same CLI tools
  ghostty/, kitty/          # one-line wrappers around terminal_install, plus theme configs
  fastfetch/, spicetify/
  gnome-ubuntu/             # Ubuntu GNOME look for Arch (paru); settings.sh holds every setting
  firefox/                  # user.js copied into the default profile, uBlock backup
  claude/                   # CLAUDE.global.md, agents, statusline.sh, defaults.json, cdsp alias
```

## Patterns

- **New bundle**: `scripts/<name>/install.sh` (optionally `uninstall.sh`) plus a line in `BUNDLES`. Autosync is `yes` only if `update` can re-run it silently: it applies config, and installs a package only when that's missing.
- **Bundle scripts** use `lib/print.sh` for output and exit non-zero on failure; the launcher reports it and carries on.
- **Packages**: always `pkg_install <pkg>...`, never `$PKG_INSTALL`, `apt` or `pacman` directly. It handles batching, the apt index and the dpkg lock.
- **Prompts**: always `confirm` or `simple_choose`, which take a default when headless. The CLI has a real terminal (so `sudo` can ask) but must not prompt, so it sets `MYPCTOOLS_NONINTERACTIVE=1`; testing for a tty isn't enough.
- **New theme**: one config per terminal, `scripts/<name>/configs/<name>-<theme>.<ext>`, plus `THEMES` and `select_theme`.
- **Shared by LiteBash and LiteFish**: `starship.toml` and `TOOLS.md`. Each uninstaller keeps `starship.toml` while the other bundle is installed.

## Decisions (don't undo)

**Distros**: CachyOS/Arch, and Debian 13+ / Ubuntu 26.04+ (amd64 and arm64), where every tool is a distro package. No fallbacks or version checks for older releases. Fedora won't be re-added.

**Removed, don't bring back**: the compiled Go launcher and any build or release step (a binary can't update through git), system update/cleanup/service management (never used, risky), LiteZsh, Alacritty (needs a Nerd Font download), claude-powerline.

**Packages only**: no GitHub-release downloads; asset patterns rot, the API is rate-limited, and `~/.local/bin` binaries never update. The one exception is spicetify, which no official repo packages.

**Never `pacman -Sy` on its own**: followed by `-S` it's a partial upgrade, which can break installed packages. If the database is stale, `pkg_install` tells the user to run `pacman -Syu`.

**The installed copy is a mirror**: `~/.local/share/mypctools` is force-synced (`reset --hard origin/main`), never pulled, so rewritten history can't strand it. `update` refuses to run anywhere else, so it can't wipe a dev checkout. It uses the `BUNDLES` list it started with: a bundle added in an update syncs from the next one.

**Shell files are live**: `litebash.sh`, `aliases.sh`, `functions.sh`, `litefish.fish` and `handoff.sh` are symlinked into the mirror, so an edit reaches every machine before any installer re-runs. Guard for missing tools (`command -v`). Local edits are wiped; personal additions belong in `~/.bashrc` or `config.fish`.

**Launcher**: all logic in functions, `main "$@"` on the last line, so an update can't rewrite it mid-parse.

**Login shell**: LiteBash sets bash (CachyOS defaults to fish). LiteFish never runs `chsh`: `handoff.sh`, sourced from `~/.bashrc`, `exec`s fish for interactive terminals only, so scripts, `$SHELL` and Claude Code keep bash, and a broken fish can't lock anyone out. Where fish is already the login shell, `config.fish` loads LiteFish directly.
- Treat `handoff.sh` like the login shell: test changes with a pty (`script -qc 'bash -i'`) before pushing, with a stand-in `fish` script first on PATH, since real fish 4 hangs under `script`.
- Known gap: if LiteBash later replaces a `.bashrc` that loads a distro config, the hand-off line goes with it; re-run LiteFish.

**Terminals draw their own icons**: Ghostty and Kitty have Nerd Font icons built in, so only JetBrains Mono is installed.
- Ghostty needs OpenGL 4.3 (a black window below that) and isn't packaged on Debian 13; Kitty covers those cases.
- Ghostty's installed marker is `.theme`, because it writes its own `config.ghostty` on first launch.
- Kitty prefers an installed Nerd Font, whose icons come out small (CachyOS ships some), hence the `symbol_map` line in its configs.

**Firefox**: `user.js` is copied, not linked: the Snap can't read hidden folders in `$HOME`. It needs a profile, so Firefox must have been opened once; the bundle never installs or launches Firefox. Search engine, Sync and uBlock settings stay manual steps.
- Encrypted DNS is Firefox's DoH (`user.js`), not a system resolver: system-wide DoT either goes unauthenticated (opportunistic) or breaks captive portals, still sends queries to the network's DHCP server, and needs sudo. Don't add a DNS bundle back.

**Claude bundle**: edit the repo copies, never the installed ones: autosync overwrites them, backing up an edited `CLAUDE.md` or `statusline.sh` (not agents) to `.backup.<date>`.
- `CLAUDE.global.md` has that name so Claude Code doesn't load it as project memory.
- `statusline.sh` needs only `jq` and `git`; don't replace it with a plugin or anything needing Node.
- `defaults.json` holds preferences: `settings` goes to `~/.claude/settings.json`, `state` to `~/.claude.json`. They only fill in what a machine hasn't set. Keep permissions, plugins and anything secret out of it.
- `Explore` deliberately overrides the built-in agent. `CLAUDE_CODE_SUBAGENT_MODEL=sonnet` is the default for agents that don't name a model.

# Changelog

All notable changes to mypctools.

---

## 2026-12-15 — Our own Claude statusline

### Changed
- **The Claude statusline is our own `statusline.sh` again**, replacing claude-powerline: two lines with folder, git, PR, model and effort, then context, 5h/7d limits and lines changed. It shortens itself to fit the terminal.
- An edited `~/.claude/statusline.sh` is backed up before an update overwrites it.

### Removed
- **claude-powerline**, its config and its cache; the next `mypctools update` cleans them up. The Claude bundle no longer needs Node, but doesn't uninstall it.

---

## 2026-12-12 — LiteFish

### Added
- **LiteFish**: fish with the LiteBash tools, starship prompt and shortcuts, plus fish's own suggestions and Ctrl+R history search. The git shortcuts become abbreviations that expand as you type.
- **The login shell doesn't change.** Where it's bash, a line in `~/.bashrc` hands terminal windows and interactive SSH logins to fish, so scripts, `bash -c` and Claude Code keep running bash, and a missing fish falls back to bash. `bash --norc` gives plain bash. Where it's already fish (a fresh CachyOS), fish loads LiteFish directly.
- On CachyOS, LiteFish offers to replace a `config.fish` that loads `cachyos-config.fish`; the original is kept as `config.fish.pre-litefish`.

### Fixed
- Uninstalling LiteBash no longer leaves a blank line behind in `~/.bashrc`, and keeps a symlinked `~/.bashrc` a symlink.
- LiteBash, LiteFish and GNOME Ubuntu no longer stop at "Sudo access required" on Ubuntu 26.04 with passwordless sudo (its `sudo-rs` refuses `sudo -v` without a terminal).

---

## 2026-12-12 — Ghostty, fonts from packages

### Added
- **Ghostty bundle** with the same four themes as Kitty. The colors are written into the config, and Ghostty's SSH helper installs its terminal description on hosts that lack it (like the Pi) at the first `ssh`.

### Changed
- **The terminal font is JetBrains Mono, from packages** (`ttf-jetbrains-mono` / `fonts-jetbrains-mono`). Ghostty and Kitty draw Nerd Font icons themselves, so no Nerd Font is installed.

### Removed
- **The Alacritty bundle.** It needed a Nerd Font, which Debian 13 and Ubuntu 26.04 don't package. Alacritty still opens, with its defaults; `rm -r ~/.config/alacritty` cleans up.
- **The UbuntuMono Nerd Font download and `lib/github.sh`.** Machines that downloaded it can delete `~/.local/share/fonts/UbuntuMonoNerd`.

---

## 2026-11-29 — Debian 13 baseline, packages only

### Changed
- **The Debian-family floor is Debian 13 / Ubuntu 26.04**, where every CLI tool is a distro package on amd64 and arm64. Older releases are unsupported.
- **Reinstalling LiteBash removes old `~/.local/bin` copies** of fzf, eza, zoxide, lazygit, tldr and starship when a package now replaces them, since they shadowed the package and never updated.
- **claude-powerline installs `@1` with `--engine-strict`**, then a smoke test (`echo '{}'`) before settings point Claude Code at it. A release that needs a newer Node is refused and the working one stays.

### Removed
- The GitHub-release fallbacks for CLI tools, starship's install script and the fastfetch `.deb` download.
- The `[min version]` check in `terminal_install`.

---

## 2026-11-29 — Claude global instructions and agents

### Added
- **The Claude bundle installs a global `~/.claude/CLAUDE.md`** (from `scripts/claude/CLAUDE.global.md`). A copy edited on a machine is moved to `CLAUDE.md.backup.<date>` before the stock one is written.
- **Two subagents, `Explore` and `maker`**, install to `~/.claude/agents/`. `Explore` overrides the built-in one.
- `settings.json` gets `env.CLAUDE_CODE_SUBAGENT_MODEL=sonnet`, the default model for agents that don't set one.
- Existing machines get all of this at their next `mypctools update`; uninstall removes it again (an edited `CLAUDE.md` is kept).

---

## 2026-11-27 — claude-powerline statusline

### Changed
- **The Claude statusline is now [claude-powerline](https://github.com/Owloops/claude-powerline)**, replacing our bash `statusline.sh`. The stock look (dark theme, compact TUI box: model, folder, git, context bar) ships as `scripts/claude/claude-powerline.json` and installs to `~/.config/claude-powerline/config.json`; it uses no Nerd Font glyphs, so it renders in any terminal, over SSH too.
- The Claude bundle installs Node and npm if missing, then claude-powerline into `~/.local` with npm (no sudo). Each `mypctools update` re-runs it, which also updates claude-powerline.
- To change one machine's look, write `~/.claude/claude-powerline.json` there (by hand, or with the claude-powerline plugin's `/powerline` wizard): it overrides the stock config and survives updates.

---

## 2026-11-27 — Sweep

### Changed
- **Kitty and Alacritty share one installer** (`terminal_install` in lib/terminal-install.sh). Their scripts are now a single call each; the two copies were line-for-line identical apart from the name.
- **GNOME Ubuntu's settings are one list** (scripts/gnome-ubuntu/settings.sh) that install applies and uninstall resets. The dock and tiling settings were written out twice, once for install and again in the login autostart.
- The Claude statusline makes one `jq` call and one `git` call instead of 5 and up to 6.
- The Claude bundle adds `cdsp` to `~/.bashrc` only (zsh and fish were dropped with LiteZsh); uninstall still cleans all three.
- Spicetify asks for the theme and color scheme up front, then runs unattended.

### Removed
- **"Set as default terminal?"** in the Kitty and Alacritty installers: it defaulted to No, was desktop-specific, and on COSMIC it overwrote the user's whole custom-shortcuts file.
- The bundle READMEs for LiteBash and Claude: stale, and the LiteBash one advised editing files that `update` resets.
- Unused helpers (`print_info`, `command_exists`, `ensure_sudo`, `lib/shell-setup.sh`), per-file version headers, and the Go-era changelog entries below.

### Fixed
- **GNOME Ubuntu's Reinstall did nothing.** The installer exited early when already installed unless given `--force`, which the menu can't pass. Re-running is safe, so the guard is gone.
- **GNOME Ubuntu's uninstall left 18 settings changed**, including the Alt+Tab remap, sleep and power-button settings, and the desktop-icon layout, and never disabled the no-overview extension. It now resets every key the installer sets.
- GNOME Ubuntu no longer needs python3 to enable extensions.
- **LiteBash's uninstall could remove mypctools from PATH**: without the `.bashrc` backup, it deleted every `export PATH="$HOME/.local/bin:$PATH"` line, including the installer's. It also no longer asks for sudo, which it never used.

---

## 2026-11-27 — Bash launcher

No more version numbers: pushing to main is the release, and `mypctools update` picks it up.

### Changed
- **The Go TUI is replaced by a ~300-line bash launcher that lives in the repo.** A compiled binary can't update through git, so every TUI change needed a tag, a GitHub release, checksums and a self-updater, and the in-app "Pull Updates" only ever refreshed the scripts: the binary stayed old until you ran a separate `mypctools update` or re-ran the installer. The launcher updates with the repo, so `mypctools update` (or `u` in the menu) now updates everything. Same commands: the menu, `install`/`uninstall <bundle>...`, `list`, `update`. Update also reports AutoSync bundles that fail to re-sync, which the TUI hid. **Existing machines: re-run the one-line installer once** to swap the binary for the launcher.
- `install.sh` no longer downloads or verifies a binary (no arch check, release lookup or `sha256sum` dependency); it clones the repo and links the launcher.
- **Package installs are batched, and their errors visible.** `pkg_install` (lib/distro-detect.sh) installs in one transaction instead of up to 21 separate pacman/apt runs, and falls back to one package at a time when the batch fails: one unknown name fails a whole apt run, and on Ubuntu 22.04/24.04 and Debian 12 a combined install with one missing package installed nothing. stderr is no longer discarded, so a failure shows its reason. Every installer now goes through it.
- **litebash's installer logic lives in lib/tools-install.sh** (`install_shell_tools`, `link_files`, `setup_rc_file`). litebash now asks before replacing a conflicting `.bashrc` (headless runs still default to yes), and a second replacement no longer overwrites the original backup that uninstall restores.
- **GitHub release lookups share one helper** (lib/github.sh) with retries and `GITHUB_TOKEN` support. Asset patterns are anchored at the end of the file name, since some projects publish `.sbom.json` files beside their tarballs that the old pattern could match. The old rate-limit check could never fire, because `curl -f` discards the 403 body.
- GitHub-installed binaries are run once (`--version`) before being kept, so a build that can't run on this system fails at install instead of at first use.
- **CI lint workflow**: `bash -n` and ShellCheck (warning level) on every push to main, the only gate before a change reaches every machine.

### Removed
- **LiteZsh.** Bash is the default shell on Debian, Ubuntu and Arch, and bash plus fzf, zoxide and starship covers what zsh added. Installing LiteBash clears LiteZsh's leftovers and switches the login shell back to bash.
- **Screensaver bundle** (hypridle + tte), never used.
- **glow, dysk, dust and yazi** from LiteBash: niche, and each needed a GitHub download on most Debian/Ubuntu releases. glow only rendered the `tools` cheat sheet, which bat now does. LiteBash deletes the copies it put in `~/.local/bin`.
- **Bundled Claude Code skills** (`bloat-remover`, `docx-expert`, `pdf-expert`, `pptx-expert`, `xlsx-expert`, `writing-clearly-and-concisely`). Claude Code now ships official equivalents, so the copies were redundant. The claude bundle is AutoSync, so its installer now deletes those six names from `~/.claude/skills` on the next sync; other skills in that directory are left alone.
- **`grep` → `rg` and `find` → `fd` aliases.** The flags differ, so habit produced wrong output rather than an error: `grep -r pat .` ran rg's `-r` (`--replace`), and `grep -E` ran rg's `--encoding`. `rg` and `fd` remain available under their own names.

### Fixed
- **Arch installs did a partial upgrade.** litebash ran `pacman -Sy` and then `pacman -S`, which Arch does not support: it can upgrade a shared library underneath installed packages that still expect the old one. Arch installs now use the current database and suggest `pacman -Syu` if a download fails.
- **fzf key bindings (Ctrl-R, Ctrl-T, Alt-C) never loaded on Ubuntu 22.04/24.04 or Debian 12**, whose fzf (0.29, 0.44, 0.38) predates `--bash`. The fallback called `fzf --completion --key-bindings`, which aren't fzf options, and Debian's own fallback scripts live in `/usr/share/doc`, which minimized Ubuntu installs strip. LiteBash now installs a current fzf into `~/.local/bin` when the packaged one is too old, and `litebash.sh` just runs `fzf --bash`.
- **apt failed instantly on a freshly booted Ubuntu**, where unattended-upgrades holds the dpkg lock for minutes. Installs now wait up to 5 minutes (`DPkg::Lock::Timeout`), and the index refresh retries on its own, since that option does not cover `apt-get update`.
- **eza is not packaged on Debian 12 or Ubuntu 22.04**, so `ls`/`ll`/`lt` were "command not found" and every `cd` printed an eza error. eza now falls back to its GitHub release, and each replacement alias, plus the listing after `cd`, is skipped when its tool is missing.
- **Installers reported success after failures.** A failed base package (eza, bat, fzf…) only printed a warning, and the run still ended "Installation complete!" with exit 0; kitty and alacritty printed "Installed" even when the package install failed. litebash now checks that every tool exists at the end, and all of these exit non-zero, naming what's missing.
- **Unattended apt runs could stop at a dialog**: debconf, or needrestart's "restart services?" prompt on Ubuntu Server, which the CLI would block on since it has a real terminal. apt now runs with `DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l`.
- **alacritty below 0.13 silently ignores `alacritty.toml`**, and Debian 12 and Raspberry Pi OS bookworm ship 0.11. The installer now warns about it.
- **The Nerd Font install could stop at a prompt**: `unzip` without `-o` asked about overwriting README/LICENSE files already in `~/.local/share/fonts`, and the terminal bundles never installed `unzip`. The font now comes from the `.tar.xz` release, `.ttf` files only, into its own directory.
- **`cd` could swallow piped input.** Current eza reads file names from a piped stdin when given no path, so the listing after every `cd` ate the input of loops like `… | while read d; do cd "$d"; done`. It now passes `.` explicitly.
- fastfetch's `.deb` fallback installs through apt-get instead of `dpkg -i`, so dependencies resolve.
- The uninstallers' "remove system packages" command lists only packages that are actually installed; apt aborts the whole command on a single unknown name.
- `litebash.sh`'s header linked to an unrelated GitHub repository.
- **Spicetify never applied on a fresh install, yet reported success.** 0.38.0's narrowing from `a+wr` to `g+w` assumed the user was in the Spotify directory's group, but packages ship it `root:root`, so `g+w` granted nothing and `spicetify apply` failed on write. With no exit-code checks the installer still printed "Theme applied!" and exited 0, so the TUI logged it as completed. The installer now hands the directory's group to the user before adding group-write, verifies it is actually writable, and exits non-zero when any step fails. The uninstaller restores the `root` group.
- **Spicetify backup check looked in the wrong place.** spicetify 2.x keeps backups under `~/.local/state/spicetify`, so the `~/.config/spicetify/Backup` check never matched. The installer now backs up only when Spotify is unpatched (`Apps/xpui.spa` present), since spicetify refuses to back up an already-patched install.
- The vendor spicetify installer no longer leaves `install.log` in the working directory.

---

## Before November 2026

Versions 0.1.0 to 0.42.1 were the Go TUI. Their notes are in git history: `git show 2a0116c:CHANGELOG.md`.

# Changelog

What changed for users, newest first. Details are in git history.

## 2026-12-21 — Firefox
- Added **Firefox**: installs `user.js` into the default profile and keeps it in step on `mypctools update`. The uBlock Origin backup to restore is `scripts/firefox/ublock-backup.txt`.
- Firefox looks up sites over encrypted DNS (DoH to Quad9), falling back to the network's DNS where that fails.

## 2026-12-15 — Our own Claude statusline
- The Claude statusline is our own `statusline.sh`, replacing claude-powerline. The next `mypctools update` removes the old one. Node is no longer needed, but isn't uninstalled.
- The Claude bundle sets default preferences (Concise output, ← opens agents, theme and display options) where a machine has no choice of its own.
- An edited `~/.claude/statusline.sh` is backed up before an update overwrites it.

## 2026-12-12 — LiteFish
- Added **LiteFish**: fish with the LiteBash tools, prompt and shortcuts. The login shell doesn't change; `bash --norc` gives plain bash.
- If `config.fish` loads CachyOS's defaults, LiteFish offers to replace it and keeps the original as `config.fish.pre-litefish`.
- Fixed "Sudo access required" on Ubuntu 26.04 with passwordless sudo.

## 2026-12-12 — Ghostty, fonts from packages
- Added **Ghostty**, with the same four themes as Kitty.
- The terminal font is JetBrains Mono, from packages. Machines with the old download can delete `~/.local/share/fonts/UbuntuMonoNerd`.
- Removed **Alacritty**. It still opens, with its defaults; `rm -r ~/.config/alacritty` cleans up.

## 2026-11-29 — Debian 13 baseline, Claude agents
- The minimum is Debian 13 / Ubuntu 26.04, and every CLI tool comes from a distro package. Reinstalling LiteBash removes old `~/.local/bin` copies.
- The Claude bundle installs a global `CLAUDE.md` and the `Explore` and `maker` agents, and makes Sonnet the default subagent model.

## 2026-11-27 — Bash launcher
- The Go TUI is replaced by a bash launcher that updates with the repo. **Machines still on the old one: re-run the one-line installer once.**
- Package installs run in one batch, show their errors, wait for the apt lock and never stop at a dialog. Installers exit non-zero when something is missing.
- Removed LiteZsh, the screensaver, glow, dysk, dust, yazi, the bundled Claude skills, the "default terminal" prompt, and the `grep` → `rg` and `find` → `fd` aliases.
- Fixed: partial upgrades on Arch; `cd` swallowing piped input; Spicetify reporting success without applying; GNOME Ubuntu's Reinstall doing nothing and its uninstall leaving settings behind; LiteBash's uninstall removing mypctools from PATH.

## Before November 2026
Versions 0.1.0 to 0.42.1 were the Go TUI: `git show 2a0116c:CHANGELOG.md`.

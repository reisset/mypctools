<div align="center">

# mypctools

**Bash scripts for setting up fresh Linux machines.**

[![License](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge&labelColor=0a0a0c)](LICENSE)

</div>

---

## Quick Start

```bash
curl -fsSL https://raw.githubusercontent.com/reisset/mypctools/main/install.sh | bash
mypctools
```

Or skip the menu and install bundles directly:

```bash
mypctools install litefish ghostty fastfetch claude
mypctools list      # bundles, and what's installed
mypctools update    # update mypctools and re-sync configs
```

Uninstall: `curl -fsSL https://raw.githubusercontent.com/reisset/mypctools/main/uninstall.sh | bash`

---

## Bundles

- **LiteBash** — Bash with modern CLI tools (eza, bat, fzf, ripgrep, fd, zoxide, lazygit, starship). Sets bash as default.
- **LiteFish** — Fish with the same tools and prompt. New terminals open fish; the login shell stays as it is.
- **Ghostty / Kitty** — Terminal configs with JetBrains Mono. Themes: Catppuccin Mocha, Tokyo Night, HackTheBox, Ubuntu. Kitty is for Debian 13 (no Ghostty package) and GPUs too old for Ghostty.
- **Fastfetch** — Tree-style layout, Nerd Font icons.
- **GNOME Ubuntu** — Ubuntu GNOME defaults (Yaru, dock, fonts) for Arch. Run it from a GNOME session.
- **Firefox** — `user.js` for the default profile: no telemetry, AI features or sponsored content, HTTPS-only, encrypted DNS (Quad9), ProtonPass instead of the password manager. Re-synced on update. Open Firefox once first.
- **Spicetify** — StarryNight or text theme for native Spotify (not Flatpak or Snap).
- **Claude** — Claude Code global `CLAUDE.md`, Explore/maker agents, statusline, default preferences and `cdsp` alias.

---

## Requirements

CachyOS, Debian 13+ or Ubuntu 26.04+, on x86_64 or arm64.

---

<div align="center">
MIT — <a href="https://github.com/reisset">Reisset</a>
</div>

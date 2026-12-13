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
mypctools list
mypctools update
```

Uninstall: `curl -fsSL https://raw.githubusercontent.com/reisset/mypctools/main/uninstall.sh | bash`

---

## My Scripts

- **LiteBash** — Bash with modern CLI tools (eza, bat, fzf, ripgrep, fd, zoxide, lazygit, starship). Sets bash as default.
- **LiteFish** — Fish with the same tools and prompt. New terminals open fish; the login shell stays as it is.
- **Ghostty / Kitty** — Terminal configs with JetBrains Mono. Themes: Catppuccin Mocha, Tokyo Night, HackTheBox, Ubuntu. Kitty is for Debian (no Ghostty package) and GPUs too old for Ghostty.
- **Fastfetch** — Tree-style layout, nerd font icons.
- **GNOME Ubuntu** — Ubuntu GNOME defaults (Yaru, dock, fonts) for Arch.
- **Spicetify** — StarryNight theme for native Spotify.
- **Claude Setup** — Claude Code global `CLAUDE.md`, Explore/maker agents, statusline ([claude-powerline](https://github.com/Owloops/claude-powerline)) and `cdsp` alias.

---

## Requirements

Linux (CachyOS or Debian/Ubuntu), x86_64 or arm64.

---

<div align="center">
MIT — <a href="https://github.com/reisset">Reisset</a>
</div>

#!/usr/bin/env bash
# Alacritty: package, Nerd Font and a themed alacritty.toml.
# 0.13 is the first release that reads TOML; Debian 12 ships 0.11.
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/terminal-install.sh"
terminal_install alacritty alacritty.toml 0.13

#!/usr/bin/env bash
# Alacritty: package, Nerd Font and a themed alacritty.toml.
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/terminal-install.sh"
terminal_install alacritty alacritty.toml

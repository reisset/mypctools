#!/usr/bin/env bash
# Ghostty: package, JetBrains Mono and a themed config.ghostty
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/terminal-install.sh"
terminal_install ghostty config.ghostty

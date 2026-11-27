#!/usr/bin/env bash
# mypctools uninstaller

INSTALL_DIR="$HOME/.local/share/mypctools"
BIN_PATH="$HOME/.local/bin/mypctools"

[[ -e "$BIN_PATH" || -L "$BIN_PATH" ]] && rm "$BIN_PATH" && echo "  Removed mypctools command"
[[ -d "$INSTALL_DIR" ]] && rm -rf "$INSTALL_DIR" && echo "  Removed $INSTALL_DIR"

echo "mypctools is uninstalled. Bundles you installed stay; uninstall them first if you want them gone."

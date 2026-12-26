#!/usr/bin/env bash
# Homebrew : installation, puis paquets, applications et fonts du Brewfile.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

install_brew || exit 1

brew bundle --file="$MACOS_DIR/Brewfile"

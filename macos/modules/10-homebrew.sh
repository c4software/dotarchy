#!/usr/bin/env bash
# Homebrew : installation, puis paquets, applications et fonts du Brewfile.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  install_brew || exit 1
  brew bundle --file="$MACOS_DIR/Brewfile"
}

# brewfile <brew|cask> : les noms de ce type dans le Brewfile
brewfile() { sed -n "s/^$1 \"\([^\"]*\)\".*/\1/p" "$MACOS_DIR/Brewfile"; }

check() {
  load_brew || { todo "Homebrew manque"; return 0; }
  has_brew $(brewfile brew)
  has_cask $(brewfile cask)
}

run "$@"

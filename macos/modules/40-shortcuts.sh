#!/usr/bin/env bash
# Raccourcis : terminal, navigateur et Finder au clavier (Hammerspoon), sans tuiles.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  need_brew

  brew install --cask hammerspoon
  put "$MACOS_DIR/configs/hammerspoon/init.lua" ~/.hammerspoon/init.lua

  # Relancé pour relire la config
  if killall Hammerspoon 2>/dev/null; then sleep 1; fi
  open -a Hammerspoon
}

check() {
  has_cask hammerspoon
  same_file "$MACOS_DIR/configs/hammerspoon/init.lua" ~/.hammerspoon/init.lua
}

run "$@"

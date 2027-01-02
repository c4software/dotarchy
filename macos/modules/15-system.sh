#!/usr/bin/env bash
# Système : Dock, Finder, répétition des touches.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# - Dock masqué, affiché sans délai.
# - Finder : extensions, fichiers cachés et chemin visibles ; pas de .DS_Store
#   sur les partages réseau.
# - Une touche gardée enfoncée se répète, vite, au lieu d'ouvrir le menu des
#   accents (déplacements dans Neovim). Effectif à la prochaine session.
settings='com.apple.dock autohide bool true
com.apple.dock autohide-delay float 0
com.apple.dock autohide-time-modifier float 0.2
NSGlobalDomain AppleShowAllExtensions bool true
com.apple.finder AppleShowAllFiles bool true
com.apple.finder ShowPathbar bool true
com.apple.desktopservices DSDontWriteNetworkStores bool true
NSGlobalDomain ApplePressAndHoldEnabled bool false
NSGlobalDomain InitialKeyRepeat int 15
NSGlobalDomain KeyRepeat int 2'

setup() {
  write_defaults "$settings"
  killall Dock Finder 2>/dev/null || true
}

check() {
  has_defaults "$settings"
}

run "$@"

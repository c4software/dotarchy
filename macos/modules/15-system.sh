#!/usr/bin/env bash
# Système : Dock, Finder, répétition des touches.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# Dock masqué, affiché sans délai
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.2

# Finder : extensions, fichiers cachés et chemin visibles
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
# Pas de .DS_Store sur les partages réseau
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Une touche gardée enfoncée se répète, vite, au lieu d'ouvrir le menu des
# accents (déplacements dans Neovim). Effectif à la prochaine session.
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain KeyRepeat -int 2

killall Dock Finder 2>/dev/null || true

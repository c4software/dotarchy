#!/usr/bin/env bash
# AeroSpace : fenêtres en tuiles, bureaux et raccourcis proches d'Hyprland.
# Désactivé par défaut
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
need_brew

# Nom complet : Homebrew n'accorde sa confiance qu'à ce cask, pas à tout le tap
brew install --cask nikitabobko/tap/aerospace

# AeroSpace refuse de choisir s'il trouve aussi ~/.aerospace.toml
[ -f ~/.aerospace.toml ] && echo "⚠ ~/.aerospace.toml existe aussi : à retirer, sinon AeroSpace signale un conflit." >&2
put "$MACOS_DIR/configs/aerospace/aerospace.toml" ~/.config/aerospace/aerospace.toml

# Mission Control groupe par application : sinon les fenêtres des bureaux
# cachés d'AeroSpace y sont minuscules
defaults write com.apple.dock expose-group-apps -bool true
killall Dock 2>/dev/null || true

if pgrep -xq AeroSpace; then
  aerospace reload-config
else
  open -a AeroSpace
  echo "Autoriser AeroSpace dans Réglages Système → Confidentialité et sécurité → Accessibilité."
fi

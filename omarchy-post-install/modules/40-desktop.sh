#!/usr/bin/env bash
# Bureau : plugin alt-tab, configuration Hyprland, veille du shell.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  # Installation plugin alt-tab
  omarchy plugin add https://github.com/c4software/hyprland-alttab --enable

  # Move default configuration for hyprland
  echo "Move default configuration for Hyprland"
  cp "$SCRIPT_DIR"/configs/hypr/* ~/.config/hypr/

  # Require customisation.lua from hyprland.lua if not already present
  grep -q '^require("hypr.customisation")' ~/.config/hypr/hyprland.lua || echo 'require("hypr.customisation")' >>~/.config/hypr/hyprland.lua

  # Idle : screensaver après 4h, lock après 6h (remplace l'ancien hypridle.conf)
  jq '.idle.screensaver = 14400 | .idle.lock = 21600' ~/.config/omarchy/shell.json >~/.config/omarchy/shell.json.tmp && mv ~/.config/omarchy/shell.json.tmp ~/.config/omarchy/shell.json
}

check() {
  jq -e 'any(.plugins[]?; .id == "vbrosseau.alttab")' ~/.config/omarchy/shell.json >/dev/null 2>&1 \
    || todo "plugin alt-tab pas activé"
  same_tree "$SCRIPT_DIR/configs/hypr" ~/.config/hypr
  has_line '^require("hypr.customisation")' ~/.config/hypr/hyprland.lua 'require("hypr.customisation")'
  jq -e '.idle.screensaver == 14400 and .idle.lock == 21600' ~/.config/omarchy/shell.json >/dev/null 2>&1 \
    || todo "veille : pas 4 h (économiseur) et 6 h (verrouillage)"
}

run "$@"

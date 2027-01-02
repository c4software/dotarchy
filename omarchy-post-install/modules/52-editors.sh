#!/usr/bin/env bash
# Éditeurs : VS Code, JetBrains Toolbox.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  # L'installeur d'Omarchy (trousseau, thème, mises à jour coupées) écrase
  # settings.json et ouvre VS Code : seulement s'il n'est pas déjà installé.
  pacman -Q visual-studio-code-bin &>/dev/null || omarchy-install-editor-vscode

  # AUR
  omarchy-pkg-aur-add jetbrains-toolbox
}

check() {
  has_pkg visual-studio-code-bin jetbrains-toolbox
}

run "$@"

#!/usr/bin/env bash
# Conteneurs : OrbStack (docker et docker compose, sans sudo).
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  need_brew

  brew install --cask orbstack

  # Le premier lancement installe la commande docker et son contexte
  command -v docker >/dev/null 2>&1 || open -a OrbStack
}

check() {
  has_cask orbstack
  command -v docker >/dev/null 2>&1 || todo "commande docker absente : ouvrir OrbStack une fois"
}

run "$@"

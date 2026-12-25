#!/usr/bin/env bash
# Conteneurs : OrbStack (docker et docker compose, sans sudo).
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
need_brew

brew install --cask orbstack

# Le premier lancement installe la commande docker et son contexte
command -v docker >/dev/null 2>&1 || open -a OrbStack

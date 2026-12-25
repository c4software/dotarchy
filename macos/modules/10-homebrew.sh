#!/usr/bin/env bash
# Homebrew : installation, puis paquets, applications et fonts du Brewfile.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

if ! load_brew; then
  # Installe aussi les Command Line Tools d'Apple (git, compilateur)
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew || { echo "Homebrew n'est pas installé." >&2; exit 1; }
fi

brew bundle --file="$MACOS_DIR/Brewfile"

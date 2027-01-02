#!/usr/bin/env bash
# Point d'entrée : lance le setup du système détecté, Omarchy ou macOS.
#
#   ./setup.sh                    menu : choisir les modules
#   ./setup.sh --all              tous les modules actifs par défaut, sans menu
#   ./setup.sh shell keyboard     seulement ceux-là
#   ./setup.sh --list             liste les modules
#   ./setup.sh --check            ce qui est en place et ce qui manque, sans rien modifier

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(uname -s)" = Darwin ]; then
  exec "$ROOT/macos/setup.sh" "$@"
elif command -v omarchy >/dev/null 2>&1 || [ -d /usr/share/omarchy ] || [ -d "$HOME/.local/share/omarchy" ]; then
  exec "$ROOT/omarchy-post-install/setup.sh" "$@"
fi

echo "Ni Omarchy ni macOS : aucun setup pour ce système." >&2
exit 1

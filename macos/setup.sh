#!/usr/bin/env bash
# Post-install macOS : lance les modules de modules/ dans l'ordre de leur numéro.
#
#   ./setup.sh                    menu : choisir les modules (gum, installé d'abord)
#   ./setup.sh --all              tous les modules actifs par défaut, sans menu
#   ./setup.sh apps ai-agents     seulement ceux-là (nom sans numéro ni .sh)
#   ./setup.sh --list             liste les modules
#   ./setup.sh --check [apps …]   ce qui est en place et ce qui manque, sans rien modifier
#
# Un module peut aussi se lancer seul : ./modules/50-apps.sh, ou
# ./modules/50-apps.sh check. Contrat des modules (setup, check) :
# common-no-omarchy/contrat.sh. Dans le menu, un module déjà en place est décoché.
# « # Désactivé par défaut » en 3e ligne d'un module : décoché dans le menu,
# ignoré par --all ; à cocher ou à nommer pour le lancer.
# Une commande en échec n'arrête pas la suite. Relançable.

MACOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

modules=("$MACOS_DIR"/modules/[0-9]*.sh)

[ "${1:-}" = --list ] || [ "$(uname -s)" = Darwin ] || { echo "Ce setup est pour macOS." >&2; exit 1; }

# Le menu a besoin de gum, et gum de Homebrew : les deux d'abord
prepare_menu() {
  source "$MACOS_DIR/lib.sh"
  install_brew && need_brew gum
}

source "$MACOS_DIR/../common-no-omarchy/lanceur.sh"

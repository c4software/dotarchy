#!/usr/bin/env bash
# Post-install macOS : lance les modules de modules/ dans l'ordre de leur numéro.
#
#   ./setup.sh                    menu : choisir les modules (gum, installé d'abord)
#   ./setup.sh --all              tous les modules, sans menu
#   ./setup.sh apps ai-agents     seulement ceux-là (nom sans numéro ni .sh)
#   ./setup.sh --list             liste les modules
#
# Un module peut aussi se lancer seul : ./modules/50-apps.sh
# Une commande en échec n'arrête pas la suite. Relançable.

MACOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

name_of() { local n=${1##*/}; n=${n%.sh}; echo "${n#[0-9]*-}"; }

modules=("$MACOS_DIR"/modules/[0-9]*.sh)

if [ "${1:-}" = --list ]; then
  for m in "${modules[@]}"; do
    printf '%-12s %s\n' "$(name_of "$m")" "$(sed -n '2s/^# //p' "$m")"
  done
  exit 0
fi

[ "$(uname -s)" = Darwin ] || { echo "Ce setup est pour macOS." >&2; exit 1; }

selected=()
if [ "${1:-}" = --all ]; then
  selected=("${modules[@]}")
elif [ $# -eq 0 ]; then
  # Le menu a besoin de gum, et gum de Homebrew : les deux d'abord
  source "$MACOS_DIR/lib.sh"
  install_brew || exit 1
  need_brew gum
  choice="$(for m in "${modules[@]}"; do
    printf '%-12s %s\n' "$(name_of "$m")" "$(sed -n '2s/^# //p' "$m")"
  done | gum choose --no-limit --selected='*' --height=15 \
    --header='Modules à installer (Tab ou x : cocher, Ctrl+A : tout, Entrée : valider)')" || { echo "Annulé."; exit 1; }
  for m in "${modules[@]}"; do
    if printf '%s\n' "$choice" | grep -q "^$(name_of "$m") "; then selected+=("$m"); fi
  done
  [ ${#selected[@]} -gt 0 ] || { echo "Aucun module choisi."; exit 0; }
else
  for want in "$@"; do
    found=
    for m in "${modules[@]}"; do
      if [ "$(name_of "$m")" = "$want" ]; then selected+=("$m"); found=1; fi
    done
    [ -n "$found" ] || { echo "Module inconnu : $want (./setup.sh --list)" >&2; exit 1; }
  done
fi

for m in "${selected[@]}"; do
  name="$(name_of "$m")"
  printf '\n\033[1;34m==> %s\033[0m\n' "$name"
  bash "$m" || echo "⚠ module $name : code de sortie $?" >&2
done

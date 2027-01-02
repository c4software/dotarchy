#!/usr/bin/env bash
# Post-install Omarchy : lance les modules de modules/ dans l'ordre de leur numéro.
#
#   ./setup.sh                    menu : choisir les modules (gum, installé d'abord)
#   ./setup.sh --all              tous les modules actifs par défaut, sans menu
#   ./setup.sh apps ai-agents     seulement ceux-là (nom sans numéro ni .sh)
#   ./setup.sh --list             liste les modules
#   ./setup.sh --check [apps …]   ce qui est en place et ce qui manque, sans rien modifier
#
# Un module peut aussi se lancer seul : ./modules/50-apps.sh, ou
# ./modules/50-apps.sh check. Contrat des modules (setup, check) : lib.sh.
# Dans le menu, un module déjà en place est signalé et décoché.
# « # Désactivé par défaut » en 3e ligne d'un module : décoché dans le menu,
# ignoré par --all ; à cocher ou à nommer pour le lancer.
# Comme avant le découpage, une commande en échec n'arrête pas la suite.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export SCRIPT_DIR

name_of() { local n=${1##*/}; n=${n%.sh}; echo "${n#[0-9]*-}"; }

label_of() { printf '%-12s %s\n' "$(name_of "$1")" "$(sed -n '2s/^# //p' "$1")"; }

enabled() { [ "$(sed -n 3p "$1")" != "# Désactivé par défaut" ]; }

modules=("$SCRIPT_DIR"/modules/[0-9]*.sh)

if [ "$1" = --list ]; then
  for m in "${modules[@]}"; do
    if enabled "$m"; then label_of "$m"; else echo "$(label_of "$m") (désactivé par défaut)"; fi
  done
  exit 0
fi

# find_modules <nom…> : remplit selected
find_modules() {
  local want m found
  for want in "$@"; do
    found=
    for m in "${modules[@]}"; do
      [ "$(name_of "$m")" = "$want" ] && { selected+=("$m"); found=1; }
    done
    [ -n "$found" ] || { echo "Module inconnu : $want (./setup.sh --list)" >&2; exit 1; }
  done
}

# run_checks <module…> : tous les check en parallèle. Dans $checks, par module :
# le fichier <nom> (ce qui manque), et <nom>.ok si tout est en place.
run_checks() {
  local m name
  checks="$(mktemp -d)" || exit 1
  trap 'rm -rf "$checks"' EXIT
  for m in "$@"; do
    name="$(name_of "$m")"
    { bash "$m" check >"$checks/$name" 2>&1 </dev/null && touch "$checks/$name.ok"; } &
  done
  wait
}

is_done() { [ -e "$checks/$(name_of "$1").ok" ]; }

selected=()
if [ "$1" = --check ]; then
  shift
  named=$#
  if [ "$named" -gt 0 ]; then find_modules "$@"; else selected=("${modules[@]}"); fi
  run_checks "${selected[@]}"
  missing=0
  for m in "${selected[@]}"; do
    name="$(name_of "$m")"
    if is_done "$m"; then
      printf '\033[32m✓\033[0m %-12s en place\n' "$name"
    elif [ "$named" -eq 0 ] && ! enabled "$m"; then
      printf -- '- %-12s pas installé (désactivé par défaut)\n' "$name"
      continue
    else
      printf '\033[33m✗\033[0m %-12s à faire\n' "$name"
      missing=1
    fi
    sed 's/^/    /' "$checks/$name"
  done
  exit "$missing"
elif [ "$1" = --all ]; then
  for m in "${modules[@]}"; do
    if enabled "$m"; then selected+=("$m"); fi
  done
elif [ $# -eq 0 ]; then
  command -v gum >/dev/null 2>&1 || sudo pacman -S --needed --noconfirm gum || exit 1
  run_checks "${modules[@]}"
  menu_label() { if is_done "$1"; then echo "$(label_of "$1") (en place)"; else label_of "$1"; fi; }
  # --selected sépare sur les virgules : celles des descriptions sont échappées
  checked=()
  for m in "${modules[@]}"; do
    if enabled "$m" && ! is_done "$m"; then checked+=("--selected=$(menu_label "$m" | sed 's/,/\\,/g')"); fi
  done
  choice="$(for m in "${modules[@]}"; do menu_label "$m"; done |
    gum choose --no-limit "${checked[@]}" --height=20 \
    --header='Modules à installer (Tab ou x : cocher, Ctrl+A : tout, Entrée : valider)')" || { echo "Annulé."; exit 1; }
  for m in "${modules[@]}"; do
    if printf '%s\n' "$choice" | grep -q "^$(name_of "$m") "; then selected+=("$m"); fi
  done
  [ ${#selected[@]} -gt 0 ] || { echo "Aucun module choisi."; exit 0; }
else
  find_modules "$@"
fi

for m in "${selected[@]}"; do
  name="$(name_of "$m")"
  printf '\n\033[1;34m==> %s\033[0m\n' "$name"
  bash "$m" || echo "⚠ module $name : code de sortie $?" >&2
done

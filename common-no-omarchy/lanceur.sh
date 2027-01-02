# Menu, options et lancement des modules, communs aux setup.sh d'Omarchy et de
# macOS. Compatible bash 3.2, le seul présent sur un Mac neuf.
#
# À définir avant de charger ce fichier :
#   modules        les fichiers des modules, dans l'ordre
#   prepare_menu   fonction qui installe gum s'il manque

name_of() { local n=${1##*/}; n=${n%.sh}; echo "${n#[0-9]*-}"; }

label_of() { printf '%-15s %s\n' "$(name_of "$1")" "$(sed -n '2s/^# //p' "$1")"; }

enabled() { [ "$(sed -n 3p "$1")" != "# Désactivé par défaut" ]; }

if [ "${1:-}" = --list ]; then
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
if [ "${1:-}" = --check ]; then
  shift
  named=$#
  if [ "$named" -gt 0 ]; then find_modules "$@"; else selected=("${modules[@]}"); fi
  run_checks "${selected[@]}"
  missing=0
  for m in "${selected[@]}"; do
    name="$(name_of "$m")"
    if is_done "$m"; then
      printf '\033[32m✓\033[0m %-15s en place\n' "$name"
    elif [ "$named" -eq 0 ] && ! enabled "$m"; then
      printf -- '- %-15s pas installé (facultatif)\n' "$name"
      continue
    else
      printf '\033[33m✗\033[0m %-15s à faire\n' "$name"
      missing=1
    fi
    sed 's/^/    /' "$checks/$name"
  done
  exit "$missing"
elif [ "${1:-}" = --all ]; then
  for m in "${modules[@]}"; do
    if enabled "$m"; then selected+=("$m"); fi
  done
elif [ $# -eq 0 ]; then
  prepare_menu || exit 1
  run_checks "${modules[@]}"
  # --selected sépare sur les virgules : celles des descriptions sont échappées
  checked=()
  for m in "${modules[@]}"; do
    if enabled "$m" && ! is_done "$m"; then checked+=("--selected=$(label_of "$m" | sed 's/,/\\,/g')"); fi
  done
  choice="$(for m in "${modules[@]}"; do label_of "$m"; done |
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

# Commun aux modules : chemins, contrat setup / check, aides de check.
# Compatible bash 3.2 : macos/modules/70-ai-agents.sh lance le module d'ici.
#
# Un module définit deux fonctions et finit par « run "$@" » :
#   setup   fait le travail (module lancé sans argument)
#   check   dit ce qui manque, avec todo et les aides plus bas (argument « check »)
#
# check ne modifie rien : ni sudo, ni réseau, ni question. Code de sortie :
# 0 tout est en place, 1 il reste quelque chose, 2 argument inconnu.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export SCRIPT_DIR
COMMON="$SCRIPT_DIR/../common-no-omarchy"

todos=0
tilde='~'
todo() { local t="$*"; echo "${t//$HOME/$tilde}"; todos=$((todos + 1)); } # reste à faire
note() { echo "note : $*"; } # à savoir, sans compter comme à faire

run() {
  case "${1:-}" in
    "") setup ;;
    check) check; [ "$todos" -eq 0 ] ;;
    *) echo "Argument inconnu : $1 (rien, ou check)" >&2; return 2 ;;
  esac
}

has_pkg() { local p; for p in "$@"; do pacman -Q "$p" >/dev/null 2>&1 || todo "paquet manquant : $p"; done; }

# Nom exact : pacman -Q répond aussi pour un paquet qui en fournit un autre
no_pkg() { local p; for p in "$@"; do ! pacman -Qq "$p" 2>/dev/null | grep -qx "$p" || todo "paquet à retirer : $p"; done; }

# Présent et non vide : pour ce qui est téléchargé, sans dire si c'est à jour
has_file() { local f; for f in "$@"; do [ -s "$f" ] || todo "manque : $f"; done; }

# same_file <source> <destination>
same_file() {
  if [ ! -e "$2" ]; then todo "manque : $2"
  elif ! cmp -s "$1" "$2"; then todo "diffère du dépôt : $2"; fi
}

# same_tree <dossier source> <dossier destination> : les fichiers en plus sont ignorés
same_tree() {
  local f
  [ -d "$2" ] || { todo "manque : $2/"; return 0; }
  while IFS= read -r f; do same_file "$1/$f" "$2/$f"; done < <(cd "$1" && find . -type f | sed 's|^\./||')
}

# has_line <regex> <fichier> <ce qui manque>
has_line() { grep -q -- "$1" "$2" 2>/dev/null || todo "$3 absent de $2"; }

# is_link <cible> <lien>
is_link() { [ "$(readlink "$2")" = "$1" ] || todo "lien à faire : $2 → $1"; }

# unit_is <enabled|masked> <unité> [--user]
unit_is() { [ "$(systemctl ${3:+"$3"} is-enabled "$2" 2>/dev/null)" = "$1" ] || todo "unité $2 : pas « $1 »"; }

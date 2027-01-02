# Contrat setup / check des modules, et aides de check, communs à Omarchy et
# macOS. Compatible bash 3.2, le seul présent sur un Mac neuf.
#
# Un module définit deux fonctions et finit par « run "$@" » :
#   setup   fait le travail (module lancé sans argument)
#   check   dit ce qui manque, avec todo et les aides (argument « check »)
#
# check ne modifie rien : ni sudo, ni réseau, ni question. Code de sortie :
# 0 tout est en place, 1 il reste quelque chose, 2 argument inconnu.

todos=0
tilde='~'
todo() { local t="$*"; echo "${t//$HOME/$tilde}"; todos=$((todos + 1)); } # reste à faire
note() { echo "note : $*"; } # à savoir, sans compter comme à faire

run() {
  case "${1:-}" in
    "") mkdir -p ~/.local/bin ~/.config; setup ;;
    check) check; [ "$todos" -eq 0 ] ;;
    *) echo "Argument inconnu : $1 (rien, ou check)" >&2; return 2 ;;
  esac
}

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
  while IFS= read -r f; do same_file "$1/$f" "$2/$f"; done < <(cd "$1" && find . -type f ! -name .DS_Store | sed 's|^\./||')
}

# has_line <regex> <fichier> <ce qui manque>
has_line() { grep -q -- "$1" "$2" 2>/dev/null || todo "$3 absent de $2"; }

# is_link <cible> <lien>
is_link() { [ "$(readlink "$2")" = "$1" ] || todo "lien à faire : $2 → $1"; }

# has_mise <outil ou outil@version…> : dans la config globale de mise, et
# installés. La version est un début : java@temurin-21 accepte temurin-21.0.13.
has_mise() {
  local t version tools
  tools="$(mise ls --global --installed 2>/dev/null)"
  for t in "$@"; do
    version=; case "$t" in *@*) version="${t##*@}" ;; esac
    # Options éventuelles après le nom : scrcpy[filter_bins=scrcpy]
    grep -q "^${t%@*}\(\[[^]]*\]\)\{0,1\}  *$version" <<<"$tools" || todo "outil mise manquant : $t"
  done
}

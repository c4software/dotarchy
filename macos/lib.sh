# Commun aux modules : chemins, Homebrew dans le PATH, copie avec sauvegarde,
# aides de check propres à macOS. Le contrat setup / check et les autres
# aides : common-no-omarchy/contrat.sh.
# Compatible bash 3.2, le seul présent sur un Mac neuf.
[ "$(uname -s)" = Darwin ] || { echo "Ces modules sont pour macOS." >&2; exit 1; }

MACOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON="$MACOS_DIR/../common-no-omarchy"
source "$COMMON/contrat.sh"

# /opt/homebrew sur Apple Silicon, /usr/local sur Intel
load_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && { eval "$("$b" shellenv)"; return 0; }
  done
  return 1
}

install_brew() {
  load_brew && return 0
  # Installe aussi les Command Line Tools d'Apple (git, compilateur)
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew || { echo "Homebrew n'est pas installé." >&2; return 1; }
}

# need_brew [formule…] : Homebrew, et ces formules si leur commande manque
# (module homebrew non choisi)
need_brew() {
  local f
  load_brew || { echo "Homebrew manque : ./setup.sh homebrew d'abord." >&2; exit 1; }
  for f in "$@"; do
    command -v "$f" >/dev/null 2>&1 || brew install "$f" || exit 1
  done
}

# put <source> <destination> : copie ; un fichier différent déjà en place est
# gardé une fois en .bak
put() {
  mkdir -p "$(dirname "$2")"
  if [ -f "$2" ] && [ ! -e "$2.bak" ] && ! cmp -s "$1" "$2"; then
    cp "$2" "$2.bak"
    echo "Ancien fichier gardé : $2.bak"
  fi
  cp "$1" "$2"
}

# has_brew <formule…>, has_cask <application…> : lus dans les dossiers de
# Homebrew, bien plus rapides que « brew list »
has_brew() {
  local f
  load_brew || { todo "Homebrew manque"; return 0; }
  for f in "$@"; do [ -e "$HOMEBREW_PREFIX/opt/$f" ] || todo "formule manquante : $f"; done
}
has_cask() {
  local c
  load_brew || { todo "Homebrew manque"; return 0; }
  for c in "$@"; do [ -d "$HOMEBREW_PREFIX/Caskroom/$c" ] || todo "application Homebrew manquante : $c"; done
}

# Réglages « defaults », une ligne chacun : <domaine> <clé> <type> <valeur>
write_defaults() {
  local domain key type value
  while read -r domain key type value; do
    defaults write "$domain" "$key" "-$type" "$value"
  done <<<"$1"
}
has_defaults() {
  local domain key type value now
  while read -r domain key type value; do
    case "$value" in true) value=1 ;; false) value=0 ;; esac
    now="$(defaults read "$domain" "$key" 2>/dev/null)"
    # Comparés comme des nombres : un float se relit parfois 0.2000000029
    awk -v a="$now" -v b="$value" 'BEGIN { d = a - b; exit !(a ~ /^-?[0-9.]+$/ && d < 0.001 && d > -0.001) }' \
      || todo "réglage à faire : $domain $key = $value"
  done <<<"$1"
}

# Homebrew déjà installé : ses commandes (mise, gum…) trouvées même si le
# terminal ne charge pas encore la config zsh
load_brew || true
export PATH="$HOME/.local/bin:$PATH"

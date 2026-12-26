# Commun aux modules : chemins, Homebrew dans le PATH, copie avec sauvegarde.
# Compatible bash 3.2, le seul présent sur un Mac neuf.
[ "$(uname -s)" = Darwin ] || { echo "Ces modules sont pour macOS." >&2; exit 1; }

MACOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMMON="$MACOS_DIR/../common-no-omarchy"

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

mkdir -p ~/.local/bin ~/.config
export PATH="$HOME/.local/bin:$PATH"

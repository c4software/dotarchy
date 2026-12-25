#!/usr/bin/env bash
# Shell : zsh (config partagée et surcharge macOS), commandes de ~/.local/bin, tmux.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"
need_brew

# Config partagée telle quelle, plus les deux fichiers macOS. Sans « / » final :
# le cp de macOS copierait le contenu du dossier au lieu du dossier.
cp -R "$COMMON/config/zsh" ~/.config/
cp "$MACOS_DIR/configs/zsh/macos-env" "$MACOS_DIR/configs/zsh/macos" ~/.config/zsh/

# ~/.zshrc : celui de common-no-omarchy, encadré par les fichiers macOS
zshrc="$(mktemp)"
{
  echo 'source ~/.config/zsh/macos-env'
  echo
  cat "$COMMON/default/zshrc"
  echo
  echo 'source ~/.config/zsh/macos'
} > "$zshrc"
put "$zshrc" ~/.zshrc
rm -f "$zshrc"

[ -f ~/.config/starship.toml ] || cp "$COMMON/config/starship.toml" ~/.config/starship.toml

# compinit refuse les dossiers de complétion ouverts en écriture au groupe
chmod go-w "$(brew --prefix)/share" "$(brew --prefix)/share/zsh" "$(brew --prefix)/share/zsh/site-functions" 2>/dev/null || true

# L'ancien script passait le shell de connexion à bash
login_shell="$(dscl . -read "/Users/$(id -un)" UserShell | awk '{ print $2 }')"
case "$login_shell" in
  */zsh) ;;
  *) chsh -s /bin/zsh ;;
esac

# try et proj
for cmd in try:try.sh proj:prj.sh; do
  bin=~/.local/bin/${cmd%%:*} repo=${cmd#*:}
  if curl -fsSL "https://raw.githubusercontent.com/c4software/$repo/main/$repo" -o "$bin.tmp"; then
    mv -f "$bin.tmp" "$bin"
    chmod +x "$bin"
  else
    rm -f "$bin.tmp"
    echo "⚠ $repo : téléchargement impossible" >&2
  fi
done

# Équivalents macOS de wl-copy, setsid et notify-send, appelés par les scripts partagés
cp "$MACOS_DIR"/bin/* ~/.local/bin/

# Tmux : la même config que sous Linux
for f in tmux.conf herdr.conf herdr; do
  put "$COMMON/config/tmux/$f" ~/.config/tmux/$f
done
chmod +x ~/.config/tmux/herdr

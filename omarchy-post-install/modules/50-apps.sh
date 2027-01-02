#!/usr/bin/env bash
# Applications : Ghostty, Neovim, OnlyOffice, Spotify.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

oo_conf=~/.config/onlyoffice/DesktopEditors.conf
oo_desktop=onlyoffice-desktopeditors.desktop

# Lanceur du paquet, qui passe par onlyoffice-scaled
oo_launcher() {
  sed "s|^Exec=/usr/bin/onlyoffice-desktopeditors|Exec=$HOME/.local/bin/onlyoffice-scaled|" \
    "/usr/share/applications/$oo_desktop"
}

setup() {
  # Ghostty : Ctrl+Shift+T va à tmux (sa palette, comme Ctrl+K), pas un nouvel onglet
  grep -q '^keybind = ctrl+shift+t=' ~/.config/ghostty/config 2>/dev/null \
    || printf '\n# Ctrl+Shift+T to tmux (its palette, like Ctrl+K), not a new Ghostty tab\nkeybind = ctrl+shift+t=csi:116;6u\n' >> ~/.config/ghostty/config

  # Install nvim configuration
  cp "$COMMON/config/nvim/lua/config/keymaps.lua" ~/.config/nvim/lua/config/keymaps.lua
  # Fichiers cachés (.env, .gitignore, …) visibles par défaut dans Neo-tree et le picker Snacks
  cp "$COMMON/config/nvim/lua/plugins/neo-tree-dotfiles.lua" "$COMMON/config/nvim/lua/plugins/snacks-picker-hidden.lua" ~/.config/nvim/lua/plugins/

  # OnlyOffice (AUR) et Spotify, réglés plus bas
  omarchy-pkg-aur-add onlyoffice-bin
  omarchy-pkg-add spotify

  # OnlyOffice : barre de titre système. Avec la sienne (titlebar=custom), il se
  # croit en fenêtre restaurée sous Hyprland (XWayland, maximize ignoré) et garde
  # son cadre (marge, ombre, boutons) au lieu de remplir sa tuile. Il réécrit ce
  # fichier en quittant : à poser OnlyOffice fermé.
  mkdir -p "${oo_conf%/*}"
  if [ ! -f "$oo_conf" ]; then
    printf '[General]\ntitlebar=system\n' > "$oo_conf"
  elif grep -q '^titlebar=' "$oo_conf"; then
    sed -i 's/^titlebar=.*/titlebar=system/' "$oo_conf"
  elif grep -q '^\[General\]' "$oo_conf"; then
    sed -i '/^\[General\]/a titlebar=system' "$oo_conf"
  else
    printf '[General]\ntitlebar=system\n' | cat - "$oo_conf" > "$oo_conf.new" && mv "$oo_conf.new" "$oo_conf"
  fi

  # OnlyOffice à l'échelle de l'écran actif : le lanceur de l'utilisateur, tiré de
  # celui du paquet, passe par onlyoffice-scaled.
  if [ -f "/usr/share/applications/$oo_desktop" ]; then
    mkdir -p ~/.local/bin ~/.local/share/applications
    cp "$SCRIPT_DIR/bin/onlyoffice-scaled" ~/.local/bin/
    oo_launcher > ~/.local/share/applications/"$oo_desktop"
  fi

  # Spotify en Wayland natif (lu par /usr/bin/spotify). En XWayland, avec
  # force_zero_scaling, il se dimensionne sur GDK_SCALE : l'environnement systemd
  # peut garder 2 (valeur pour l'écran du portable) et tout s'affiche en double
  # sur un écran à l'échelle 1. En Wayland, l'échelle suit chaque écran.
  cp "$SCRIPT_DIR/configs/spotify-flags.conf" ~/.config/spotify-flags.conf
}

check() {
  has_line '^keybind = ctrl+shift+t=' ~/.config/ghostty/config "raccourci ctrl+shift+t"
  same_file "$COMMON/config/nvim/lua/config/keymaps.lua" ~/.config/nvim/lua/config/keymaps.lua
  for f in neo-tree-dotfiles snacks-picker-hidden; do
    same_file "$COMMON/config/nvim/lua/plugins/$f.lua" ~/.config/nvim/lua/plugins/"$f.lua"
  done
  has_pkg onlyoffice-bin spotify
  has_line '^titlebar=system$' "$oo_conf" "titlebar=system"
  same_file "$SCRIPT_DIR/bin/onlyoffice-scaled" ~/.local/bin/onlyoffice-scaled
  [ ! -f "/usr/share/applications/$oo_desktop" ] \
    || same_file <(oo_launcher) ~/.local/share/applications/"$oo_desktop"
  same_file "$SCRIPT_DIR/configs/spotify-flags.conf" ~/.config/spotify-flags.conf
}

run "$@"

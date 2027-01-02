#!/usr/bin/env bash
# Applications : Ghostty, Neovim (LazyVim), alias git, Node.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

# Ghostty : config partagée, plus macos.conf chargé après elle
ghostty_config() {
  cat "$COMMON/config/ghostty/config"
  printf '\n# Réglages propres à macOS\nconfig-file = macos.conf\n'
}

setup() {
  need_brew mise

  ghostty="$(mktemp)"
  ghostty_config > "$ghostty"
  put "$ghostty" ~/.config/ghostty/config
  rm -f "$ghostty"
  cp "$MACOS_DIR/configs/ghostty/macos.conf" ~/.config/ghostty/macos.conf

  # Neovim : LazyVim seulement s'il n'y a pas encore de config
  if [ ! -d ~/.config/nvim ]; then
    git clone --depth 1 https://github.com/LazyVim/starter ~/.config/nvim && rm -rf ~/.config/nvim/.git
  fi
  mkdir -p ~/.config/nvim/lua/config ~/.config/nvim/lua/plugins
  cp "$COMMON/config/nvim/lua/config/keymaps.lua" ~/.config/nvim/lua/config/keymaps.lua
  # Fichiers cachés visibles par défaut dans Neo-tree et le picker Snacks
  cp "$COMMON/config/nvim/lua/plugins/neo-tree-dotfiles.lua" "$COMMON/config/nvim/lua/plugins/snacks-picker-hidden.lua" ~/.config/nvim/lua/plugins/
  grep -q 'relativenumber = false' ~/.config/nvim/lua/config/options.lua 2>/dev/null \
    || echo 'vim.opt.relativenumber = false' >> ~/.config/nvim/lua/config/options.lua

  # Alias git (co, br, ci, st, s), pull en rebase
  ( source "$COMMON/install/git.sh" && setup )

  mise use -g node@lts
}

check() {
  same_file <(ghostty_config) ~/.config/ghostty/config
  same_file "$MACOS_DIR/configs/ghostty/macos.conf" ~/.config/ghostty/macos.conf
  same_file "$COMMON/config/nvim/lua/config/keymaps.lua" ~/.config/nvim/lua/config/keymaps.lua
  for f in neo-tree-dotfiles snacks-picker-hidden; do
    same_file "$COMMON/config/nvim/lua/plugins/$f.lua" ~/.config/nvim/lua/plugins/"$f.lua"
  done
  has_line 'relativenumber = false' ~/.config/nvim/lua/config/options.lua 'relativenumber = false'
  # Les réglages posés par install/git.sh
  while read -r key value; do
    [ "$(git config --global "$key")" = "$value" ] || todo "réglage git à faire : $key = $value"
  done < <(sed -n 's/^ *git config --global //p' "$COMMON/install/git.sh")
  has_mise node
}

run "$@"

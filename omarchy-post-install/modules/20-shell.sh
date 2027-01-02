#!/usr/bin/env bash
# Shell : zsh, ssh-agent, commandes de ~/.local/bin, tmux, Herdr.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

agent_conf=~/.config/systemd/user/ssh-agent.service.d/charger-cles.conf

setup() {
  # Copy zsh configuration to the HOME config folder
  cp -R "$COMMON/config/zsh/" ~/.config/
  cp "$COMMON/default/zshrc" ~/.zshrc

  # Install zsh and zsh-completions
  sudo pacman -Sy --noconfirm zsh zsh-completions

  # Force zsh startup (inspired by omarchy-zsh)
  cp "$SCRIPT_DIR/configs/bashrc" ~/.bashrc

  # ssh-agent : la config zsh (envs) pointe SSH_AUTH_SOCK sur $XDG_RUNTIME_DIR/ssh-agent.socket (sauf agent transmis en SSH),
  # il faut donc activer l'unite socket d'OpenSSH (sinon aucun agent, et ForwardAgent est inutile)
  systemctl --user enable --now ssh-agent.socket

  # Clés chargées au démarrage de l'agent : choisies ici, parmi les clés privées
  # de ~/.ssh. Déjà choisies : gardées (supprimer le fichier pour rechoisir).
  keys="$(grep -l -- '-----BEGIN .*PRIVATE KEY-----' ~/.ssh/* 2>/dev/null | sed 's|.*/||')"
  if [ ! -f "$agent_conf" ] && [ -n "$keys" ]; then
    chosen="$(gum choose --no-limit --ordered --height=15 \
      --header="Clés SSH à charger au démarrage, dans l'ordre (Tab ou x : cocher, Entrée : valider)" <<<"$keys")"
    if [ -n "$chosen" ]; then
      mkdir -p "${agent_conf%/*}"
      {
        printf '[Service]\nEnvironment=SSH_AUTH_SOCK=%%t/ssh-agent.socket\nExecStartPost=-/usr/bin/ssh-add -q'
        while read -r key; do printf ' "%%h/.ssh/%s"' "$key"; done <<<"$chosen"
        echo
      } > "$agent_conf"
      systemctl --user daemon-reload
    fi
  fi

  mkdir -p ~/.local/bin

  # Install try.sh command
  curl -sL https://raw.githubusercontent.com/c4software/try.sh/main/try.sh -o ~/.local/bin/try
  chmod +x ~/.local/bin/try

  # Installation proj command
  curl -sL https://raw.githubusercontent.com/c4software/prj.sh/main/prj.sh -o ~/.local/bin/proj
  chmod +x ~/.local/bin/proj

  # Cp the bin/* contents to ~/.local/bin/
  cp "$SCRIPT_DIR"/bin/* ~/.local/bin/

  # Herdr : Activate zsh in herdr configuration
  if grep -q '^default_shell' ~/.config/herdr/config.toml 2>/dev/null; then
    sed -i 's/^default_shell *=.*/default_shell = "zsh"/' ~/.config/herdr/config.toml
  elif [ -f ~/.config/herdr/config.toml ]; then
    sed -i '/^\[terminal\]/a default_shell = "zsh"' ~/.config/herdr/config.toml
  fi

  # Tmux : la config de dotarchy remplace celle d'Omarchy (zsh, Ctrl+T, boutons
  # + et agents de la barre, barre latérale et palette des agents Herdr)
  mkdir -p ~/.config/tmux
  cp "$COMMON/config/tmux/tmux.conf" \
    "$COMMON/config/tmux/herdr.conf" \
    "$COMMON/config/tmux/herdr" ~/.config/tmux/
}

check() {
  same_tree "$COMMON/config/zsh" ~/.config/zsh
  same_file "$COMMON/default/zshrc" ~/.zshrc
  has_pkg zsh zsh-completions
  same_file "$SCRIPT_DIR/configs/bashrc" ~/.bashrc
  unit_is enabled ssh-agent.socket --user
  # Un choix vide est permis : pas compté comme à faire
  [ -f "$agent_conf" ] || note "aucune clé SSH choisie pour le démarrage de l'agent"
  has_file ~/.local/bin/try ~/.local/bin/proj
  same_tree "$SCRIPT_DIR/bin" ~/.local/bin
  [ ! -f ~/.config/herdr/config.toml ] || has_line '^default_shell *= *"zsh"' ~/.config/herdr/config.toml 'default_shell = "zsh"'
  for f in tmux.conf herdr.conf herdr; do same_file "$COMMON/config/tmux/$f" ~/.config/tmux/"$f"; done
}

run "$@"

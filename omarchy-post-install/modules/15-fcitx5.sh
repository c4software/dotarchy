#!/usr/bin/env bash
# Désactive fcitx5 (méthode de saisie d'Omarchy).
#
# Quand la machine est chargée (compilations), toutes les frappes passant par
# fcitx5 (clavier virtuel Wayland) arrivent en retard et certaines touches se
# répètent. Sans fcitx5, Hyprland reçoit le clavier directement. Bépo et touches
# mortes viennent de xkb ; seul Super+I (changement de méthode) ne sert plus.
#
# - service utilisateur masqué : une mise à jour d'Omarchy ne le relance pas ;
# - variables IM retirées : un lien du même nom vers /dev/null masque
#   /usr/lib/environment.d/10-omarchy-fcitx.conf (effectif à la prochaine session).
#   Les vider (« INPUT_METHOD= ») ne marche pas : systemd ignore ces lignes.
#
# Réactiver :
#   systemctl --user unmask --now omarchy-fcitx5.service
#   rm ~/.config/environment.d/10-omarchy-fcitx.conf
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  set -euo pipefail

  systemctl --user mask --now omarchy-fcitx5.service

  mkdir -p ~/.config/environment.d
  ln -sfn /dev/null ~/.config/environment.d/10-omarchy-fcitx.conf
  rm -f ~/.config/environment.d/90-no-fcitx.conf # ancienne version de ce module, sans effet

  systemctl --user unset-environment INPUT_METHOD QT_IM_MODULE XMODIFIERS SDL_IM_MODULE
}

check() {
  unit_is masked omarchy-fcitx5.service --user
  is_link /dev/null ~/.config/environment.d/10-omarchy-fcitx.conf
  [ ! -e ~/.config/environment.d/90-no-fcitx.conf ] || todo "à retirer : ~/.config/environment.d/90-no-fcitx.conf"
}

run "$@"

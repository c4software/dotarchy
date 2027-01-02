#!/usr/bin/env bash
# Docker : service au démarrage, commande docker sans sudo (groupe docker).
#
# Le groupe docker équivaut à root sans mot de passe : la commande d'Omarchy
# l'explique et demande confirmation. Revenir en arrière :
#   omarchy-remove-security-sudoless-docker
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

pkgs=(docker docker-compose docker-buildx)

setup() {
  omarchy-pkg-add "${pkgs[@]}"
  sudo systemctl enable --now docker.service

  # Déjà dans le groupe : ne fait rien. Le redémarrage, nécessaire pour que le
  # groupe compte, n'est pas proposé ici : il couperait les modules suivants.
  OMARCHY_DEFER_REBOOT=1 omarchy-setup-security-sudoless-docker
}

check() {
  has_pkg "${pkgs[@]}"
  unit_is enabled docker.service
  # Groupes du compte, pas de la session
  if ! id -nG "$USER" | grep -qw docker; then
    todo "$USER n'est pas dans le groupe docker"
  elif ! id -nG | grep -qw docker; then
    note "groupe docker actif après un redémarrage"
  fi
}

run "$@"

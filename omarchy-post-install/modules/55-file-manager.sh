#!/usr/bin/env bash
# Gestionnaire de fichiers : Strata à la place de Folio.
# Les raccourcis Super+Shift+F et Super+Alt+Shift+F sont repris dans
# configs/hypr/customisation.lua (posé par le module desktop).
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

setup() {
  pacman -Q strata &>/dev/null || sudo pacman -S --needed --noconfirm strata

  # Dossiers (et corbeille) ouverts par Strata, plus par folio.desktop
  xdg-mime default io.github.lgse.Strata.desktop inode/directory x-scheme-handler/trash

  # Fenêtres Ouvrir / Enregistrer des applis (portail FileChooser) : Strata passe
  # avant folio dans ~/.config/xdg-desktop-portal/hyprland-portals.conf, avec son
  # strata.portal et son service D-Bus dans ~/.local/share. Relance le portail.
  strata --install-portal
}

check() {
  has_pkg strata
  for m in inode/directory x-scheme-handler/trash; do
    [ "$(xdg-mime query default "$m" 2>/dev/null)" = io.github.lgse.Strata.desktop ] || todo "pas ouvert par Strata : $m"
  done
  has_line '^org.freedesktop.impl.portal.FileChooser=strata' ~/.config/xdg-desktop-portal/hyprland-portals.conf "portail Strata"
  has_file ~/.local/share/xdg-desktop-portal/portals/strata.portal
}

run "$@"

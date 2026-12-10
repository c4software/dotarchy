#!/usr/bin/env bash
# Gestionnaire de fichiers : Strata à la place de Folio.
# Les raccourcis Super+Shift+F et Super+Alt+Shift+F sont repris dans
# configs/hypr/customisation.lua (posé par le module desktop).

pacman -Q strata &>/dev/null || sudo pacman -S --needed --noconfirm strata

# Dossiers (et corbeille) ouverts par Strata, plus par folio.desktop
xdg-mime default io.github.lgse.Strata.desktop inode/directory x-scheme-handler/trash

# Fenêtres Ouvrir / Enregistrer des applis (portail FileChooser) : Strata passe
# avant folio dans ~/.config/xdg-desktop-portal/hyprland-portals.conf, avec son
# strata.portal et son service D-Bus dans ~/.local/share. Relance le portail.
strata --install-portal

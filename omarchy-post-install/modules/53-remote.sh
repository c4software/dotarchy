#!/usr/bin/env bash
# Réseau et accès distant : Tailscale, Seafile, Remmina (RDP et VNC).

# L'installeur d'Omarchy active tailscaled, demande la connexion au compte,
# autorise l'utilisateur et pose le widget de la barre. Déjà installé : rien.
pacman -Q tailscale &>/dev/null || omarchy-install-service-tailscale

# freerdp et libvncserver : greffons RDP et VNC de Remmina
omarchy-pkg-add remmina freerdp libvncserver

# AUR
omarchy-pkg-aur-add seafile-client-appimage

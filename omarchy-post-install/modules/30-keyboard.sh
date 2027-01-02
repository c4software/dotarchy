#!/usr/bin/env bash
# Clavier : Bépo Dev (session), Bépo (TTY et SDDM), NuPhy, clavier Apple.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

hid_apple='options hid_apple swap_opt_cmd=1 swap_fn_leftctrl=1'

setup() {
  # Installation bepoDev pour l'utilisateur
  echo "Installing Bépo Dev keyboard layout (Utilisateur)..."
  mkdir -p ~/.config/xkb/symbols ~/.config/xkb/rules || true
  wget https://raw.githubusercontent.com/c4software/bepo_developpeur/master/linux/bepoDev -O ~/.config/xkb/symbols/bepoDev || true
  wget https://raw.githubusercontent.com/c4software/bepo_developpeur/master/linux/evdev.lst -O ~/.config/xkb/rules/evdev.lst || true
  wget https://raw.githubusercontent.com/c4software/bepo_developpeur/master/linux/evdev.xml -O ~/.config/xkb/rules/evdev.xml || true
  [ -L ~/.config/xkb/rules/base.lst ] || ln -s ~/.config/xkb/rules/evdev.lst ~/.config/xkb/rules/base.lst || true
  [ -L ~/.config/xkb/rules/base.xml ] || ln -s ~/.config/xkb/rules/evdev.xml ~/.config/xkb/rules/base.xml || true

  # Bépo standard hors session (TTY et login SDDM) ; bepoDev reste pour la session.
  # --no-convert : sinon chaque commande localectl écrase le réglage de l'autre.
  # Hyprland hérite de XKBVARIANT : customisation.lua le remet à vide pour bepoDev.
  sudo localectl --no-convert set-keymap fr-bepo
  sudo localectl --no-convert set-x11-keymap fr pc105 bepo terminate:ctrl_alt_bksp

  # NuPhy (accès udev) et clavier Apple (Alt/Super et Fn/Ctrl inversés)
  echo "Creating /etc/udev/rules.d/50-nuphy.rules..."
  sudo cp "$SCRIPT_DIR/configs/50-nuphy.rules" /etc/udev/rules.d/50-nuphy.rules

  # Reload udev rules
  echo "Reloading udev rules..."
  sudo udevadm control --reload-rules
  sudo udevadm trigger

  # Apple keyboard key swapping
  echo "Swapping left alt and left super keys..."
  echo "$hid_apple" | sudo tee /etc/modprobe.d/hid_apple.conf
  limine-update
}

check() {
  has_file ~/.config/xkb/symbols/bepoDev ~/.config/xkb/rules/evdev.lst ~/.config/xkb/rules/evdev.xml
  is_link ~/.config/xkb/rules/evdev.lst ~/.config/xkb/rules/base.lst
  is_link ~/.config/xkb/rules/evdev.xml ~/.config/xkb/rules/base.xml
  locale="$(localectl status 2>/dev/null)"
  grep -q 'VC Keymap: fr-bepo$' <<<"$locale" || todo "clavier des TTY : pas fr-bepo"
  grep -q 'X11 Variant: bepo$' <<<"$locale" || todo "clavier X11 (SDDM) : pas fr bepo"
  same_file "$SCRIPT_DIR/configs/50-nuphy.rules" /etc/udev/rules.d/50-nuphy.rules
  same_file <(echo "$hid_apple") /etc/modprobe.d/hid_apple.conf
}

run "$@"

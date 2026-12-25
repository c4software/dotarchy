#!/usr/bin/env bash
# Clavier : Bépo Dev, Verr. Maj. en AltGr (Option droite).
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

layouts=~/Library/"Keyboard Layouts"
mkdir -p "$layouts"
if curl -fsSL https://raw.githubusercontent.com/c4software/bepo_developpeur/master/osx/bepoDev11.keylayout -o "$layouts/bepoDev11.keylayout.tmp"; then
  mv -f "$layouts/bepoDev11.keylayout.tmp" "$layouts/bepoDev11.keylayout"
  echo "Bépo Dev 1.1 installé. Fermer puis rouvrir la session, et l'ajouter dans"
  echo "Réglages Système → Clavier → Méthodes de saisie."
else
  rm -f "$layouts/bepoDev11.keylayout.tmp"
  echo "⚠ Bépo Dev : téléchargement impossible" >&2
fi

# Verr. Maj. → Option droite, l'équivalent de lv3:caps_switch sous Hyprland.
# hidutil oublie le réglage au redémarrage : un LaunchAgent le repose à
# l'ouverture de session. Retirer : launchctl bootout gui/$UID/<label>, puis
# supprimer le .plist et rouvrir la session.
label=fr.dotarchy.caps-altgr
plist=~/Library/LaunchAgents/$label.plist
mkdir -p ~/Library/LaunchAgents
cp "$MACOS_DIR/configs/$label.plist" "$plist"
launchctl bootout "gui/$UID/$label" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$plist"

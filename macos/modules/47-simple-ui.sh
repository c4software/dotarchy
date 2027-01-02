#!/usr/bin/env bash
# Interface sobre : Liquid Glass opaque, moins d'arrondis et d'animations.
# Désactivé par défaut
#
# Revenir aux réglages de macOS : ./modules/47-simple-ui.sh undo
#
# com.apple.SwiftUI.DisableSolarium, qui coupait tout Liquid Glass, a été
# retiré en 26.1. L'ombre des fenêtres à l'écran n'a pas de réglage connu
# (yabai le fait, mais en désactivant une partie de SIP).
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

undo=
if [ "${1:-}" = undo ]; then undo=undo; shift; fi

setup() {
  # set_bool <domaine> <clé> <true|false> ; avec undo : retour à la valeur de macOS
  set_bool() {
    if [ "$undo" = undo ]; then
      # Une clé absente n'est pas une erreur
      defaults read "$1" "$2" >/dev/null 2>&1 || return 0
      defaults delete "$1" "$2"
    else
      defaults write "$1" "$2" -bool "$3"
    fi
  }

  # Barres latérales collées au bord, au lieu de flotter (macOS 26)
  set_bool NSGlobalDomain NSSplitViewItemSidebarDefaultsToFloatingAppearance false
  # Arrondi des fenêtres : 10 comme sous Sequoia, 26 sous Tahoe (macOS 26.4)
  if [ "$undo" = undo ]; then
    defaults delete NSGlobalDomain NSConvolutionOverride1 2>/dev/null || true
  else
    defaults write NSGlobalDomain NSConvolutionOverride1 -float 10
  fi
  # Ouverture des fenêtres sans animation
  set_bool NSGlobalDomain NSAutomaticWindowAnimationsEnabled false
  # Captures de fenêtre sans ombre
  set_bool com.apple.screencapture disable-shadow true

  # Réduire la transparence et les animations. macOS protège ces réglages : le
  # terminal doit avoir l'accès complet au disque, sinon c'est à faire à la main.
  if set_bool com.apple.universalaccess reduceTransparency true 2>/dev/null &&
    set_bool com.apple.universalaccess reduceMotion true 2>/dev/null; then
    :
  else
    if [ "$undo" = undo ]; then verb=Décocher; else verb=Cocher; fi
    echo "⚠ Réglage protégé par macOS. $verb à la main, dans Réglages Système →"
    echo "  Accessibilité : « Réduire la transparence » (Affichage) et"
    echo "  « Réduire les animations » (Animations ou Affichage selon la version)."
    open "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?Seeing_Display" || true
  fi >&2

  killall Dock Finder SystemUIServer 2>/dev/null || true
  echo "Fermer puis rouvrir la session pour l'appliquer à toutes les applications."
}

check() {
  has_defaults 'NSGlobalDomain NSSplitViewItemSidebarDefaultsToFloatingAppearance bool false
  NSGlobalDomain NSConvolutionOverride1 float 10
  NSGlobalDomain NSAutomaticWindowAnimationsEnabled bool false
  com.apple.screencapture disable-shadow bool true'
  # Illisibles si le terminal n'a pas l'accès complet au disque
  if defaults read com.apple.universalaccess >/dev/null 2>&1; then
    has_defaults 'com.apple.universalaccess reduceTransparency bool true
    com.apple.universalaccess reduceMotion bool true'
  else
    note "transparence et animations réduites : à vérifier dans Réglages Système → Accessibilité"
  fi
}

run "$@"

# macOS

Équivalent de `omarchy-post-install` pour un Mac.

```bash
./macos/setup.sh                    # menu : choisir les modules
./macos/setup.sh --all              # tous les modules actifs par défaut, sans menu
./macos/setup.sh shell keyboard     # seulement ceux-là
./macos/setup.sh --list             # liste les modules
./macos/setup.sh --check            # ce qui est en place et ce qui manque, sans rien modifier
```

Sur un Mac neuf, le script installe Homebrew et `gum` avant d'afficher le menu. Le `setup.sh` à la racine lance celui-ci. `git clone` propose d'installer les Command Line Tools d'Apple s'ils manquent.

Les modules se relancent sans risque. Un `~/.zshrc`, ou une config Ghostty, tmux, Hammerspoon ou AeroSpace différente déjà en place, est gardé une fois en `.bak`.

## À faire à la main

- **Bépo Dev** : rouvrir la session, puis Réglages Système → Clavier → Méthodes de saisie.
- **Ghostty** (console Quake), et **AeroSpace** si installé : les autoriser dans Réglages Système → Confidentialité et sécurité → Accessibilité.
- **Tailscale** : l'ouvrir et autoriser son extension système et sa configuration VPN. Avec Headscale : `tailscale login --login-server=https://<serveur>`.
- **Slack** et **Seafile** : se connecter, choisir les bibliothèques Seafile à synchroniser.
- **Android** : installer Android Studio depuis JetBrains Toolbox, pour le SDK.

## Raccourcis

Super (Hyprland) devient Cmd + Ctrl. Module `shortcuts` (Hammerspoon, sans gestion des fenêtres) et Ghostty :

| Raccourci | Action |
| --- | --- |
| Cmd + Ctrl + Entrée | Ghostty |
| Cmd + Ctrl + B | Nouvelle fenêtre Chrome |
| Cmd + Ctrl + Maj + F | Finder |
| Cmd + $ | Console Quake |

### AeroSpace (désactivé par défaut)

Tuiles et bureaux comme sous Hyprland. Décoché dans le menu et ignoré par `--all` : le cocher, ou lancer `./macos/setup.sh aerospace`. S'il est déjà installé, décocher le module ne l'arrête pas : `brew uninstall --cask aerospace`.

| Raccourci | Action |
| --- | --- |
| Alt + ←/→ | Bureau précédent / suivant |
| Alt + ↑/↓ | Pleine largeur |
| Alt + Maj + flèches | Redimensionner |
| Cmd + Ctrl + Alt + ←/→ | Envoyer la fenêtre au bureau précédent / suivant |
| Cmd + Ctrl + flèches | Changer de fenêtre (avec Maj : la déplacer) |
| Cmd + Ctrl + 1 à 9 | Bureau N (avec Maj : y envoyer la fenêtre) |
| Cmd + Ctrl + T | Flottant / en tuile |
| Cmd + Ctrl + J | Sens du partage |

## Interface sobre (désactivé par défaut)

Module `simple-ui`, à cocher dans le menu ou avec `./macos/setup.sh simple-ui` : transparence et animations réduites, barres latérales non flottantes, fenêtres moins arrondies, captures de fenêtre sans ombre. Pour revenir en arrière : `./macos/modules/47-simple-ui.sh undo`.

- **Transparence et animations** : macOS protège ces deux réglages. Si le terminal n'a pas l'accès complet au disque, le module ouvre Réglages Système → Accessibilité pour les cocher à la main.
- **Liquid Glass** devient opaque, il ne disparaît pas : Apple a retiré le réglage qui le coupait en 26.1.
- **Ombre des fenêtres** : pas de réglage connu sans désactiver une partie de SIP, donc laissée en place.
- Les arrondis et les barres latérales passent par des réglages non documentés, ignorés par certaines applications.

## Config partagée

zsh, tmux et Neovim viennent de `common-no-omarchy`, sans modification. `configs/zsh/macos-env` est chargé avant la config zsh partagée, `configs/zsh/macos` après, pour redéfinir ce qui dépend de Linux. `bin/` fournit `wl-copy`, `setsid` et `notify-send`, appelés par les scripts partagés.

# macOS

Équivalent de `omarchy-post-install` pour un Mac.

```bash
./macos/setup.sh                    # menu : choisir les modules
./macos/setup.sh --all              # tous les modules, sans menu
./macos/setup.sh shell keyboard     # seulement ceux-là
./macos/setup.sh --list             # liste les modules
```

Sur un Mac neuf, lancer ce script directement : le `setup.sh` à la racine demande `gum`, alors que celui-ci installe Homebrew et `gum` avant d'afficher le menu. `git clone` propose d'installer les Command Line Tools d'Apple s'ils manquent.

Les modules se relancent sans risque. Un `~/.zshrc`, ou une config Ghostty, tmux ou AeroSpace différente déjà en place, est gardé une fois en `.bak`.

## À faire à la main

- **Bépo Dev** : rouvrir la session, puis Réglages Système → Clavier → Méthodes de saisie.
- **AeroSpace** et **Ghostty** (console Quake) : les autoriser dans Réglages Système → Confidentialité et sécurité → Accessibilité.
- **Tailscale** : l'ouvrir et autoriser son extension système et sa configuration VPN. Avec Headscale : `tailscale login --login-server=https://<serveur>`.
- **Slack** et **Seafile** : se connecter, choisir les bibliothèques Seafile à synchroniser.
- **Android** : installer Android Studio depuis JetBrains Toolbox, pour le SDK.

## Raccourcis

Super (Hyprland) devient Cmd + Ctrl.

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
| Cmd + Ctrl + Entrée | Ghostty |
| Cmd + $ | Console Quake |

## Config partagée

zsh, tmux et Neovim viennent de `common-no-omarchy`, sans modification. `configs/zsh/macos-env` est chargé avant la config zsh partagée, `configs/zsh/macos` après, pour redéfinir ce qui dépend de Linux. `bin/` fournit `wl-copy`, `setsid` et `notify-send`, appelés par les scripts partagés.

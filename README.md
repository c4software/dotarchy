# Dotarchy

Post-installation d'[Omarchy](https://omarchy.org/) et de macOS, par modules.

Modules, raccourcis et commandes : **[c4software.github.io/dotarchy](https://c4software.github.io/dotarchy/)**

## Installer

Les scripts remplacent des fichiers de configuration, sans toujours garder de copie sous Omarchy : à lire avant de les lancer sur une machine déjà réglée.

```bash
git clone https://github.com/c4software/dotarchy.git ~/dotarchy

~/dotarchy/omarchy-post-install/setup.sh    # Omarchy
~/dotarchy/macos/setup.sh                   # macOS
```

Les deux scripts acceptent les mêmes options :

```bash
setup.sh                   # menu : choisir les modules
setup.sh shell keyboard    # seulement ceux-là
setup.sh --all             # tous ceux cochés par défaut
setup.sh --list            # la liste, sans rien installer
```

## Dossiers

- `omarchy-post-install/` : modules pour Omarchy.
- `macos/` : modules pour macOS, avec [ce qui reste à faire à la main](./macos/README.md#à-faire-à-la-main).
- `common-no-omarchy/` : config partagée par les deux (zsh, tmux, Neovim, agents IA).
- `docs/` : le site, généré par `python3 docs/build.py`.

Les autres dossiers (`archlinux/`, `minimal/`, `minimal-app/`) et `setup.sh`, `update.sh`, `dotarchy-doctor.sh` à la racine viennent de l'ancienne installation Arch et Niri. Ils ne sont plus suivis.

## Ajouter un module

Un fichier `modules/NN-nom.sh` : le numéro donne l'ordre, la 2e ligne (`# …`) la description affichée dans le menu et sur le site. `# Désactivé par défaut` en 3e ligne le décoche et le retire de `--all`.

Les raccourcis et commandes du site sont dans `docs/contenu.json`. Chaque ligne cite un texte de son fichier source : s'il disparaît, la génération échoue.

## AMD AI 9 HX 370

Paramètres à ajouter à la ligne de commande du noyau :

- `module_blacklist=amdxdna` : le NPU peut redémarrer la machine pendant la mise en veille.
- `amd_pstate=active pcie_aspm=force` : réduit la consommation (facultatif).

# Dotarchy

Post-installation d'[Omarchy](https://omarchy.org/) et de macOS, par modules.

Modules, raccourcis et commandes : **[c4software.github.io/dotarchy](https://c4software.github.io/dotarchy/)**

## Installer

Les scripts remplacent des fichiers de configuration, sans toujours garder de copie sous Omarchy : à lire avant de les lancer sur une machine déjà réglée.

```bash
git clone https://github.com/c4software/dotarchy.git ~/dotarchy

~/dotarchy/setup.sh
```

Le script reconnaît Omarchy ou macOS et ouvre le menu de ses modules. Options :

```bash
setup.sh                   # menu : choisir les modules
setup.sh shell keyboard    # seulement ceux-là
setup.sh --all             # tous ceux cochés par défaut
setup.sh --list            # la liste, sans rien installer
setup.sh --check [shell]   # ce qui est en place et ce qui manque
```

## Dossiers

- `omarchy-post-install/` : modules pour Omarchy.
- `macos/` : modules pour macOS, avec [ce qui reste à faire à la main](./macos/README.md#à-faire-à-la-main).
- `common-no-omarchy/` : partagé par les deux : config (zsh, tmux, Neovim), menu et contrat des modules. [dev-box](https://github.com/c4software/dev-box) copie aussi `config/`, `default/` et `install/` : ses configs bash, btop, lazygit et une partie de celle de Neovim ne servent qu'à lui.
- `minisforum-ms-s1-max/` : correctif pour la carte réseau de cette machine.
- `docs/` : le site, généré et publié par la CI à chaque push sur `main` (aperçu local : `python3 docs/build.py`).

## Ajouter un module

Un fichier `modules/NN-nom.sh` : le numéro donne l'ordre, la 2e ligne (`# …`) la description affichée dans le menu et sur le site. `# Désactivé par défaut` en 3e ligne le décoche et le retire de `--all`.

Un module définit deux fonctions et finit par `run "$@"` : `setup` fait le travail, `check` dit ce qui manque sans rien modifier (ni `sudo`, ni réseau). Les aides de `check` sont dans `common-no-omarchy/contrat.sh` et le `lib.sh` de chaque système.

Les raccourcis et commandes du site sont dans `docs/contenu.json`. Chaque ligne cite un texte de son fichier source : s'il disparaît, la génération échoue.

## AMD AI 9 HX 370

Paramètres à ajouter à la ligne de commande du noyau :

- `module_blacklist=amdxdna` : le NPU peut redémarrer la machine pendant la mise en veille.
- `amd_pstate=active pcie_aspm=force` : réduit la consommation (facultatif).

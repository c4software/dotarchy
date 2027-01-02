# Commun aux modules : chemins, aides de check propres à Omarchy. Le contrat
# setup / check et les autres aides : common-no-omarchy/contrat.sh.
# Compatible bash 3.2 : macos/modules/70-ai-agents.sh lance le module d'ici.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export SCRIPT_DIR
COMMON="$SCRIPT_DIR/../common-no-omarchy"
source "$COMMON/contrat.sh"

has_pkg() { local p; for p in "$@"; do pacman -Q "$p" >/dev/null 2>&1 || todo "paquet manquant : $p"; done; }

# Nom exact : pacman -Q répond aussi pour un paquet qui en fournit un autre
no_pkg() { local p; for p in "$@"; do ! pacman -Qq "$p" 2>/dev/null | grep -qx "$p" || todo "paquet à retirer : $p"; done; }

# unit_is <enabled|masked> <unité> [--user]
unit_is() { [ "$(systemctl ${3:+"$3"} is-enabled "$2" 2>/dev/null)" = "$1" ] || todo "unité $2 : pas « $1 »"; }

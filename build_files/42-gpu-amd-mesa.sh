#!/bin/bash
# =============================================================================
# 42-gpu-amd-mesa : garde-fou de la variante chalex-amd (RX 550 = Polaris).
# N'installe rien : fait échouer le build si Mesa est en 26.3 ou plus.
# Désactivable : commenter l'appel dans build_files/build.sh.
#
# Pourquoi : sur Polaris, depuis Bazzite 45.20261123, des jeux et émulateurs
# s'affichent en Game Mode découpés en blocs décalés (ublue-os/bazzite#6429,
# encore signalé le 2026-12-21 avec 45.20261221).
# Dernière version saine selon deux utilisateurs : 45.20261117.1. Entre les
# deux (bases rpm comparées le 2026-12-21), même gamescope, noyau 7.3.4-ogc8
# -> ogc10, et surtout Mesa 26.2.7 -> 26.3.1. Mesa 26.3.0 active les
# « DRM format modifiers » sur GFX6-8 (Polaris = GFX8), dont gamescope se sert.
# Mesa est donc le suspect principal : DÉDUCTION, pas confirmée par Mesa.
#
# D'où l'image de base épinglée dans build.yml (matrice, chalex-amd).
# À retirer (ce script ET l'épinglage) quand le ticket est corrigé.
# =============================================================================

set -ouex pipefail

# La variante NVIDIA n'est pas concernée (la 970 n'affiche pas avec Mesa).
[[ "${CHALEX_NVIDIA}" == 0 ]] || exit 0

MESA=$(rpm -q --qf '%{VERSION}\n' mesa-vulkan-drivers | sort -V | tail -n1)
if [[ "$(printf '%s\n' 26.3 "${MESA}" | sort -V | head -n1)" == 26.3 ]]; then
    echo "ERREUR : Mesa ${MESA} (26.3+) : affichage corrompu sur Polaris en Game Mode, voir ce script" >&2
    exit 1
fi
echo "Mesa ${MESA} : avant 26.3, OK pour Polaris"

#!/bin/bash
# =============================================================================
# 31-services : désactive les services inutiles sur une console de salon.
# Désactivable : commenter l'appel dans build_files/build.sh.
# Réactiver un service sur la console : systemctl enable --now <service>
# Choix limité aux services qui tournent vraiment sur ce matériel. Les agents
# de machine virtuelle (qemu, vmware, virtualbox), mdmonitor ou sssd ne
# démarrent déjà pas hors VM / sans configuration : inutile d'y toucher.
# =============================================================================

set -ouex pipefail

systemctl disable \
    ModemManager.service \
    cups.socket \
    cups.path \
    input-remapper.service \
    intel_lpmd.service

# Absent de la variante chalex-amd (pas de pilote NVIDIA) : systemctl disable
# échouerait sur une unité inexistante.
if [[ "${CHALEX_NVIDIA}" == 1 ]]; then
    systemctl disable nvidia-powerd.service
fi

# Pourquoi chacun :
#   - ModemManager : modems 4G/5G, absents ici.
#   - cups (socket + path) : impression, aucune imprimante sur la console.
#     OPTIONNEL : à réactiver si tu imprimes un jour depuis le bureau.
#   - input-remapper : remappage clavier/souris ; Steam Input gère la manette.
#     Bazzite Deck le désactive aussi.
#   - nvidia-powerd : Dynamic Boost des PC portables NVIDIA (Ampere et plus
#     récents), sans effet sur une GTX 970 de bureau.
#   - intel_lpmd : économie d'énergie des portables Intel (regroupe les tâches
#     sur peu de cœurs au repos). Contraire au but d'une console sur secteur.
# Gardés volontairement : thermald (protection thermique), bluetooth
# (manettes), avahi (découverte réseau, Steam Remote Play), ds-inhibit
# (manettes PlayStation).

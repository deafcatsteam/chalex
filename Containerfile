# =============================================================================
# Chalex — image bootc dérivée de Bazzite pour la console de salon « HTMC Prime » (le boîtier)
# (i7-7700 + GTX 970 Maxwell, sortie TV 4K, usage manette)
# =============================================================================

# Image de base, surchargeable au build (--build-arg BASE_IMAGE=...).
# Défaut : la console HTMC Prime (GTX 970). La CI construit aussi la variante
# chalex-amd sur ghcr.io/ublue-os/bazzite (tag épinglé) pour l'Optiplex 7050
# (i7-7700 + RX 550), voir .github/workflows/build.yml (matrice).
# Global (avant le premier FROM) pour être lisible par le FROM plus bas.
ARG BASE_IMAGE="ghcr.io/ublue-os/bazzite-nvidia:stable"

# Étape « ctx » : les scripts de build et les fichiers système sont montés
# pendant le build sans être copiés dans l'image finale (pratique du template
# ublue-os/image-template).
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files
# Clé publique cosign, installée par build_files/70-signature.sh.
COPY cosign.pub /cosign.pub
# Fichiers du Game Mode, copiés seulement par build_files/20-gamemode.sh.
COPY system_files_gamemode /system_files_gamemode

# -----------------------------------------------------------------------------
# Image de base
# -----------------------------------------------------------------------------
# Choix : bazzite-nvidia (KDE, canal stable).
# Vérifié le 2026-12-17 dans ublue-os/bazzite (build.py, table IMAGES) :
#   - bazzite-nvidia        -> nvidia_flavor "nvidia-lts" = dépôt negativo17
#                              « fedora-nvidia-580 » (cf. ublue-os/akmods,
#                              build_files/nvidia/build-ublue-os-nvidia-addons.sh).
#                              Pilote 580 = dernière branche qui gère Maxwell
#                              (GTX 9xx). Noyau LTS 6.18.x-ogc.
#   - bazzite-deck-nvidia   -> nvidia_flavor "nvidia-open" : modules ouverts,
#                              Turing+ uniquement. NE DÉMARRE PAS sur une GTX 970.
# Conséquence : aucune image officielle ne combine « Game Mode au boot » et
# « pilote 580 ». La couche Game Mode (gamescope-session) est donc recréée
# dans ce dépôt, voir build_files/ (étape dédiée, optionnelle).
#
# Tag « stable » : Fedora 45 au 2026-12-17 (pilote 580.196.11, noyau
# 6.18.68-ogc, vérifiés dans l'image). Suit Bazzite automatiquement.
# Alternative GNOME : ghcr.io/ublue-os/bazzite-gnome-nvidia:stable
#
# Variante chalex-amd (OPTIONNELLE, machine temporaire) : BASE_IMAGE =
# ghcr.io/ublue-os/bazzite, tag épinglé dans build.yml. Vérifié le 2026-12-19 dans build.py de
# ublue-os/bazzite (commit 90e2611) : « bazzite » = Kinoite (KDE),
# install_nvidia False, donc AMD/Intel via Mesa. build.sh détecte l'absence
# du pilote NVIDIA et saute les étapes propres à NVIDIA.
FROM ${BASE_IMAGE}

### MODIFICATIONS
## Toutes les modifications passent par build_files/build.sh, qui appelle des
## scripts numérotés (un par fonctionnalité, désactivables individuellement).
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
## Vérifie que l'image finale respecte les conventions bootc
## (pas de contenu dans /var, un seul noyau, etc.).
RUN bootc container lint

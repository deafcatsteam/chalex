#!/bin/bash
# =============================================================================
# 41-gpu-bench : vkmark, bench GPU Vulkan utilisé par « ujust chalex-bench »
# (partie GPU) pour mesurer chaque phase d'optimisation de la GTX 970
# (docs/tuto-gpu-970.md). Désactivable : commenter l'appel dans
# build_files/build.sh ; chalex-bench saute alors la partie GPU.
#
# Pourquoi vkmark : Vulkan est la voie des jeux sous Proton (DXVK/VKD3D), et
# vkmark a un mode « headless » (rendu hors écran, sans fenêtre ni vsync) :
# le score ne dépend ni de la TV ni du Game Mode. Testé dans l'image le
# 2026-12-18 (mode headless, score « vkmark Score: N »).
# =============================================================================

set -ouex pipefail

# Paquet vkmark du dépôt Fedora (vérifié le 2026-12-18 : 2025.01, dépôt fedora).
dnf5 -y install vkmark

# Garde-fous : binaire et module headless présents.
test -x /usr/bin/vkmark
test -f /usr/lib64/vkmark/headless.so

#!/bin/bash
# =============================================================================
# 40-gpu-lact : LACT, réglage du GPU (ventilateurs, limite de puissance,
# fréquences) avec une interface graphique et un service système.
# Désactivable : commenter l'appel dans build_files/build.sh.
#
# Installé mais ÉTEINT par défaut : la carte garde ses réglages d'usine tant
# que l'utilisateur n'active pas le service (ujust chalex-toggle-lact).
# Exemple de config : /etc/lact/config.yaml.exemple (copié depuis system_files).
# =============================================================================

set -ouex pipefail

# Paquet lact (Terra, vérifié le 2026-12-17 : 0.10.1). Contient le démon
# lactd, la CLI et l'appli GTK. Le support NVIDIA passe par le pilote
# propriétaire (NVML), déjà présent dans l'image ; LACT annonce Maxwell (GTX 900) compatible.
dnf5 -y install --enable-repo=terra lact

# Éteint par défaut : on le force même si une règle preset l'activait.
systemctl disable lactd.service

# /run est un tmpfs vide au boot (voir 20-gamemode.sh).
rm -rf /run/dnf

# Garde-fous.
test -x /usr/bin/lact
test "$(systemctl is-enabled lactd.service)" = disabled
test -f /etc/lact/config.yaml.exemple
test ! -e /etc/lact/config.yaml

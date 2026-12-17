#!/bin/bash
# =============================================================================
# 60-emulation : RetroDECK installé au premier démarrage (service systemd).
# Désactivable : commenter l'appel dans build_files/build.sh (ou, sur la
# console, systemctl disable chalex-retrodeck.service).
#
# Choix RetroDECK plutôt qu'émulateurs séparés : un seul Flatpak, une
# interface pensée pour la manette (ES-DE), une config commune. Il embarque
# Steam ROM Manager (composant « steam-rom-manager » de son manifeste
# Flathub, vérifié le 2026-12-17) : le Flatpak SRM séparé ferait doublon.
# =============================================================================

set -ouex pipefail

systemctl enable chalex-retrodeck.service

# Garde-fou.
test "$(systemctl is-enabled chalex-retrodeck.service)" = enabled

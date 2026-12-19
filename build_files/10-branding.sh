#!/bin/bash
# =============================================================================
# 10-branding : nom affiché « Chalex » et logo dans le système.
# Désactivable : commenter l'appel dans build_files/build.sh.
# Les logos sont copiés par build.sh depuis system_files/ (hicolor + pixmaps).
# =============================================================================

set -ouex pipefail

# os-release : on ne change QUE l'affichage (PRETTY_NAME, logo, couleur).
# ID=bazzite, NAME, VARIANT_ID et image-info.json restent ceux de Bazzite :
# les outils Bazzite (ujust, mises à jour) s'en servent pour reconnaître la base.
# BOOTLOADER_NAME n'est pas touché : on laisse GRUB tel quel.
sed -i \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Chalex"/' \
    -e 's/^LOGO=.*/LOGO=chalex-logo/' \
    -e 's/^ANSI_COLOR=.*/ANSI_COLOR="0;38;2;127;163;122"/' \
    -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="chalex"/' \
    /usr/lib/os-release
# Garde-fou : échoue au build si un sed n'a rien trouvé (format amont changé).
grep -qx 'PRETTY_NAME="Chalex"' /usr/lib/os-release
grep -qx 'LOGO=chalex-logo' /usr/lib/os-release
# DEFAULT_HOSTNAME : nom réseau de repli de systemd quand /etc/hostname
# n'existe pas (os-release(5)). L'installateur n'en écrit pas : sans ça la
# console s'appelle « bazzite » (constaté en VM). Un nom choisi à la main
# (hostnamectl set-hostname) écrit /etc/hostname et reste prioritaire.
grep -qx 'DEFAULT_HOSTNAME="chalex"' /usr/lib/os-release

# Page « À propos » de KDE (Paramètres système). LogoPath en PNG, comme Bazzite.
# Variant : base réelle (CHALEX_NVIDIA posé par build.sh).
if [[ "${CHALEX_NVIDIA}" == 1 ]]; then VARIANT="Bazzite NVIDIA 580"; else VARIANT="Bazzite AMD"; fi
sed -i \
    -e 's|^LogoPath=.*|LogoPath=/usr/share/pixmaps/chalex-logo-white.png|' \
    -e 's|^Name=.*|Name=Chalex|' \
    -e "s|^Variant=.*|Variant=${VARIANT}|" \
    /etc/xdg/kcm-about-distrorc
grep -qx 'Name=Chalex' /etc/xdg/kcm-about-distrorc

# Nouvelles icônes dans hicolor : régénérer le cache, sinon elles sont ignorées.
gtk-update-icon-cache -f /usr/share/icons/hicolor

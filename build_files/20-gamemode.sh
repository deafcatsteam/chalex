#!/bin/bash
# =============================================================================
# 20-gamemode : Game Mode au démarrage (Steam en mode console dans gamescope),
# avec bascule vers le bureau KDE et retour, comme sur Bazzite Deck.
# Désactivable : commenter l'appel dans build_files/build.sh.
#
# RISQUÉ : bazzite-deck-nvidia n'existe qu'en pilote nvidia-open (Turing+).
# Personne ne teste donc gamescope-session sur Maxwell + pilote 580. Filet de
# sécurité intégré à gamescope-session-plus : après 5 plantages de moins de
# 60 s, il bascule tout seul sur le bureau (short_session_recover).
#
# Porté depuis la couche deck de Bazzite (commit 98f2c15,
# build_files/bazzite-deck/, Apache-2.0), réduit au strict nécessaire pour
# une console de salon : pas d'OpenGamepadUI, pas d'InputPlumber, pas des
# réglages de consoles portables (TDP, ventilateurs, écrans tournés).
# =============================================================================

set -ouex pipefail

# Paquets (vérifiés le 2026-12-17) :
#   - sddm                 (Fedora) : gestionnaire de connexion. steamos-manager
#                            ne sait basculer de session qu'avec SDDM.
#   - sddm-breeze          (Fedora) : thème de l'écran de connexion, visible
#                            seulement si l'autologin échoue. OPTIONNEL.
#   - gamescope-session-steam (Terra) : la session Steam + steamos-session-select.
#                            Tire gamescope-session (gamescope-session-plus).
#   - steamos-manager      (Terra) : service D-Bus utilisé par Steam et
#                            steamosctl pour basculer Game Mode <-> bureau.
# Bazzite Deck prend steamos-manager-powerstation + la session ogui-steam
# (OpenGamepadUI, utile surtout pour les portables) : non retenu ici.
# Terra est désactivé par défaut dans Bazzite : on l'active pour cette commande seulement.
dnf5 -y install --enable-repo=terra \
    sddm \
    sddm-breeze \
    gamescope-session-steam \
    steamos-manager

# Bazzite desktop utilise plasma-login-manager, incompatible avec SDDM
# (un seul display-manager). Bazzite Deck le retire aussi.
dnf5 -y remove plasma-login-manager

# Fichiers du Game Mode (session, bascule, autologin, menu) : rangés à part
# dans system_files_gamemode/ et copiés ICI, pas par build.sh. Désactiver ce
# script ne laisse donc aucun fichier orphelin dans l'image. Copiés après dnf
# pour qu'aucun paquet ne les écrase (aucun ne les fournit, vérifié rpm -qf).
cp -avf /ctx/system_files_gamemode/. /

# Services (comme 04-finalize.sh de Bazzite Deck) :
#   - sddm : gestionnaire de connexion par défaut ;
#   - steamos-manager : démon système + démon de session (--global) ;
#   - session-cleanup : efface la bascule ponctuelle au login suivant ;
#   - chalex-autologin : écrit l'utilisateur de l'autologin avant SDDM.
systemctl enable sddm.service
systemctl enable steamos-manager.service
systemctl enable --global steamos-manager.service
systemctl enable --global steamos-manager-session-cleanup.service
systemctl enable chalex-autologin.service

# /run est un tmpfs vide au boot : ce que dnf et le paquet sddm y laissent
# pendant le build ne sert à rien (et bootc container lint le signale).
rm -rf /run/dnf /run/sddm

# Garde-fous : échoue au build si un élément manque.
test -x /usr/bin/gamescope-session-plus
test -x /usr/bin/steamos-session-select
test -x /usr/bin/steamosctl
test -f /usr/lib/sddm/sddm.conf.d/holo.conf
test -f /usr/share/wayland-sessions/gamescope-wayland.desktop
test "$(readlink -f /etc/systemd/system/display-manager.service)" = /usr/lib/systemd/system/sddm.service

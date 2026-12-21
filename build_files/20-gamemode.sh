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
#   - steamos-manager-powerstation (Terra) : service D-Bus utilisé par Steam
#                            et steamosctl pour basculer Game Mode <-> bureau.
#                            Fork OpenGamingCollective, celui de Bazzite Deck
#                            (build_files/bazzite-deck/02-install-packages.sh,
#                            commit 90e2611). PAS le paquet « steamos-manager »
#                            de Terra : il n'a pas de module SELinux, le démon
#                            tourne en init_t, se voit refuser tracefs et
#                            plante au démarrage. Le filet de sécurité
#                            (bascule vers le bureau) restait alors bloqué
#                            sur un écran figé (constaté en VM le 2026-12-18).
# Bazzite Deck prend aussi la session ogui-steam (OpenGamepadUI, utile surtout
# pour les portables) : non retenue ici.
# Terra est désactivé par défaut dans Bazzite : on l'active pour cette commande seulement.
dnf5 -y install --enable-repo=terra \
    sddm \
    sddm-breeze \
    gamescope-session-steam \
    steamos-manager-powerstation

# Bazzite desktop utilise plasma-login-manager, incompatible avec SDDM
# (un seul display-manager). Bazzite Deck le retire aussi.
dnf5 -y remove plasma-login-manager

# Fichiers du Game Mode (session, bascule, autologin, menu) : rangés à part
# dans system_files_gamemode/ et copiés ICI, pas par build.sh. Désactiver ce
# script ne laisse donc aucun fichier orphelin dans l'image. Copiés après dnf
# pour qu'aucun paquet ne les écrase (aucun ne les fournit, vérifié rpm -qf).
cp -avf /ctx/system_files_gamemode/. /

# Configuration de steamos-manager, comme 04-finalize.sh de Bazzite Deck
# (commit 90e2611) :
#   - chemins Fedora : les scripts hwsupport sont dans /usr/libexec ;
#   - [session] desktop : la session ouverte par switch-to-desktop-mode.
#     Sans elle, steamosctl ne sait pas vers quel bureau basculer.
# Non repris : [scx] (ordonnanceur sched_ext, pas utilisé par Chalex).
sed -i 's|/usr/lib/|/usr/libexec/|g' /usr/share/steamos-manager/platform.toml
printf '\n[session]\ndesktop = "plasma.desktop"\n' >> /usr/share/steamos-manager/platform.toml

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

# bazzite-hardware-setup efface à CHAQUE démarrage zz-holo-autologin.conf sur
# les images sans « deck » dans le nom (reste d'une bascule deck -> bureau).
# Or steamos-manager y écrit le mode de démarrage choisi : sans ce correctif,
# « ujust chalex-toggle-gamemode » (démarrer sur le bureau) est oublié au
# redémarrage. On retire ce seul fichier de la liste, les autres restent.
# Constaté le 2026-12-21 dans 45.20261117.1 et la branche main de Bazzite.
# Si Bazzite change ce passage, le build échoue ici : relire le script.
HWS=/usr/libexec/bazzite-hardware-setup
grep -q 'zz-bazzite-autologin.conf \\$' "${HWS}"
sed -i -e '\|/etc/sddm.conf.d/zz-holo-autologin.conf$|d' \
    -e 's|\(zz-bazzite-autologin.conf\) \\$|\1|' "${HWS}"
bash -n "${HWS}"
if grep -q 'zz-holo-autologin.conf' "${HWS}"; then exit 1; fi

# Garde-fous : échoue au build si un élément manque.
test -x /usr/bin/gamescope-session-plus
test -x /usr/bin/steamos-session-select
test -x /usr/bin/steamosctl
test -f /usr/lib/sddm/sddm.conf.d/holo.conf
# Le scriptlet du paquet ignore l'échec de semodule (« || : ») : on vérifie.
semodule -l | grep -qx steamos_manager
grep -q '^desktop = "plasma.desktop"' /usr/share/steamos-manager/platform.toml
# Une seule section [session] : si le paquet en apporte un jour une, notre
# ajout la doublerait, TOML refuse ce fichier et steamos-manager ne démarre
# plus (Game Mode cassé). Le build échoue ici plutôt que sur la console.
test "$(grep -c '^\[session\]' /usr/share/steamos-manager/platform.toml)" -eq 1
test -f /usr/share/wayland-sessions/gamescope-wayland.desktop
test "$(readlink -f /etc/systemd/system/display-manager.service)" = /usr/lib/systemd/system/sddm.service

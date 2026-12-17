#!/bin/bash
# =============================================================================
# 30-cpu-tuned : réglage CPU par défaut (profil tuned balanced-chalex).
# Désactivable : commenter l'appel dans build_files/build.sh.
# Le profil est dans system_files/usr/lib/tuned/profiles/balanced-chalex/.
# =============================================================================

set -ouex pipefail

# tuned-ppd (Bazzite) fait correspondre les modes d'énergie de KDE à des
# profils tuned via /etc/tuned/ppd.conf. On remplace seulement le mode
# « équilibré » (celui par défaut) ; « performance » et « économie » restent
# ceux de Bazzite et se choisissent dans KDE (icône batterie/énergie).
# Fichier dans /etc : une modification locale de l'utilisateur reste prioritaire.
sed -i 's/^balanced=balanced-bazzite$/balanced=balanced-chalex/' /etc/tuned/ppd.conf

# Garde-fous : échoue au build si le format amont a changé.
grep -qx 'balanced=balanced-chalex' /etc/tuned/ppd.conf
grep -qx 'default=balanced' /etc/tuned/ppd.conf
test -f /usr/lib/tuned/profiles/balanced-bazzite/tuned.conf

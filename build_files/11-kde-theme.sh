#!/bin/bash
# =============================================================================
# 11-kde-theme : fond d'écran et couleurs « Chalex » du mode bureau KDE.
# Désactivable : commenter l'appel dans build_files/build.sh (on retrouve
# alors exactement l'apparence Vapor de Bazzite).
# Fichiers copiés par build.sh depuis system_files/ :
#   /usr/share/wallpapers/chalex.png          fond 3840x2160
#   /usr/share/color-schemes/Chalex.colors    schéma dérivé de Vapor
#
# LIMITE : ces réglages sont des valeurs PAR DÉFAUT. Ils s'appliquent à un
# compte qui ouvre le bureau pour la première fois. Un compte existant garde
# ses réglages (Paramètres système > Couleurs / Fond d'écran pour changer).
# =============================================================================

set -ouex pipefail

VAPOR=/usr/share/plasma/look-and-feel/com.valve.vapor.desktop/contents

# Fond d'écran : Bazzite le fixe dans le script de mise en place du bureau du
# thème Vapor, et dans la config de l'écran de verrouillage.
sed -i 's|/usr/share/wallpapers/convergence.jxl|/usr/share/wallpapers/chalex.png|' \
    "$VAPOR/plasmoidsetupscripts/org.kde.plasma.folder.js" \
    /etc/xdg/kscreenlockerrc

# Couleurs : le thème global Vapor reste (style, icônes, sons Steam Deck), on
# remplace seulement son schéma de couleurs par Chalex.
sed -i 's/^ColorScheme=Vapor$/ColorScheme=Chalex/' "$VAPOR/defaults"

# Garde-fous : échoue au build si Bazzite a changé ces fichiers en amont.
grep -q 'chalex.png' "$VAPOR/plasmoidsetupscripts/org.kde.plasma.folder.js"
grep -q 'chalex.png' /etc/xdg/kscreenlockerrc
grep -qx 'ColorScheme=Chalex' "$VAPOR/defaults"

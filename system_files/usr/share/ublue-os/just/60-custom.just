# Chalex — recettes ujust. Ce fichier est importé par le justfile de
# Bazzite (ligne « import? .../60-custom.just », emplacement prévu pour les
# images dérivées). À lancer en utilisateur normal, PAS en root : steamosctl
# parle au steamos-manager de la session de l'utilisateur.

# Choisir le mode au démarrage : Game Mode (console) ou bureau KDE
chalex-toggle-gamemode:
    #!/usr/bin/bash
    set -euo pipefail
    if [[ "$(steamosctl get-default-login-mode)" == "game" ]]; then
        steamosctl set-default-login-mode desktop
        echo "Démarrage sur le bureau KDE."
    else
        steamosctl set-default-login-mode game
        echo "Démarrage sur le Game Mode."
    fi

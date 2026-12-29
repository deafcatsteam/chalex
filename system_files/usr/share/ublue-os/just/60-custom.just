# Chalex — recettes ujust. Ce fichier est importé par le justfile de
# Bazzite (ligne « import? .../60-custom.just », emplacement prévu pour les
# images dérivées). À lancer en utilisateur normal, PAS en root : steamosctl
# parle au steamos-manager de la session de l'utilisateur.

# Choisir le mode au démarrage : Game Mode (console) ou bureau KDE
chalex-toggle-gamemode:
    #!/usr/bin/bash
    set -euo pipefail
    # Le Game Mode peut être retiré de l'image (20-gamemode.sh désactivé).
    if ! command -v steamosctl >/dev/null; then
        echo "Game Mode absent de cette image."
        exit 1
    fi
    if [[ "$(steamosctl get-default-login-mode)" == "game" ]]; then
        steamosctl set-default-login-mode desktop
        echo "Démarrage sur le bureau KDE."
    else
        steamosctl set-default-login-mode game
        echo "Démarrage sur le Game Mode."
    fi

# Activer/désactiver mitigations=off (protections CPU Spectre/Meltdown). Redémarrage requis.
chalex-toggle-mitigations:
    #!/usr/bin/bash
    set -euo pipefail
    # RISQUÉ : mitigations=off retire les protections contre les failles CPU
    # (Spectre, Meltdown, MDS...). Gain mesurable sur un Kaby Lake (quelques %
    # en jeu, plus en compilation), au prix de la sécurité : à réserver à une
    # machine qui ne fait que jouer. Passe par rpm-ostree kargs et non par
    # kargs.d : retirer localement un karg de kargs.d n'est pas défini par bootc.
    # rpm-ostree demande le mot de passe administrateur (polkit).
    # On lit les kargs du PROCHAIN démarrage (pas /proc/cmdline) : relancer la
    # recette avant de redémarrer annule donc bien le changement en attente.
    if rpm-ostree kargs | grep -qw 'mitigations=off'; then
        rpm-ostree kargs --delete-if-present=mitigations=off
        echo "Protections CPU réactivées au prochain démarrage."
    else
        rpm-ostree kargs --append-if-missing=mitigations=off
        echo "mitigations=off actif au prochain démarrage (protections CPU retirées)."
    fi
    echo "Redémarre pour appliquer : systemctl reboot"

# Activer/désactiver LACT (réglage du GPU : ventilateurs, puissance, fréquences)
chalex-toggle-lact:
    #!/usr/bin/bash
    set -euo pipefail
    # systemctl demande le mot de passe administrateur si besoin (polkit).
    if systemctl is-enabled --quiet lactd.service; then
        systemctl disable --now lactd.service
        echo "LACT désactivé : la carte reprend ses réglages d'usine au prochain démarrage."
    else
        systemctl enable --now lactd.service
        echo "LACT activé. Réglages : appli LACT sur le bureau KDE."
        if [[ ! -f /etc/lact/config.yaml ]]; then
            echo "Exemple commenté pour la GTX 970 : /etc/lact/config.yaml.exemple"
        fi
    fi

# Tester si le CPU accepte l'undervolt (verrou Plundervolt / BIOS). En root.
chalex-undervolt-test:
    /usr/libexec/chalex-undervolt-test

# Home Assistant : extinction par SSH (activer "<clé>" | desactiver | statut). En root.
chalex-homeassistant ACTION="statut" CLE="":
    /usr/libexec/chalex-homeassistant "{{ ACTION }}" "{{ CLE }}"

# Bench de référence (cpu | gpu | tout) avec étiquette d'étape, ex. : ujust chalex-bench gpu phase1-entretien. En utilisateur.
chalex-bench PARTIE="tout" ETIQUETTE="":
    /usr/libexec/chalex-bench "{{ PARTIE }}" "{{ ETIQUETTE }}"

# Comparer des bench : les deux derniers, deux fichiers, ou « tous » (chacun face au premier). En utilisateur.
chalex-compare AVANT="" APRES="":
    /usr/libexec/chalex-compare {{ if AVANT == "" { "" } else { quote(AVANT) + " " + quote(APRES) } }}

# État de la console : image, CPU (cœurs, iGPU HD/UHD 630), mitigations, undervolt, dernier bench
chalex-status:
    /usr/libexec/chalex-status

# Undervolt par profil de CPU (activer | desactiver | statut). OPTIONNEL, RISQUÉ. En root.
chalex-undervolt ACTION="statut":
    /usr/libexec/chalex-undervolt "{{ ACTION }}"

# Profil LACT de la GTX 970 (defaut | phase2-oc | phase2-undervolt | statut), active lactd. RISQUÉ. En root.
chalex-lact-profil PROFIL="statut":
    /usr/libexec/chalex-lact-profil "{{ PROFIL }}"

# Tuiles Steam pour le Game Mode : Jellyfin, Moonlight, YouTube, RetroDECK. Une fois, sur le bureau, Steam ouvert. En utilisateur.
chalex-tuiles:
    /usr/libexec/chalex-tuiles

# Écran de veille Chalex pour le Game Mode (à choisir ensuite dans Steam). En utilisateur.
chalex-ecran-veille:
    #!/usr/bin/bash
    set -euo pipefail
    # Dossier lu par Steam, un sous-dossier par écran de veille (mécanisme non
    # documenté par Valve, constaté dans plusieurs projets le 2026-12-29).
    STEAM="$HOME/.steam/root"
    if [[ $EUID -eq 0 || ! -d "$STEAM" ]]; then
        echo "À lancer avec ton compte normal, après avoir ouvert Steam une fois."
        exit 1
    fi
    DEST="$STEAM/config/uioverrides/screensavers/chalex"
    mkdir -p "$DEST"
    cp /usr/share/chalex/ecran-de-veille/index.html "$DEST/"
    echo "Copié. Repasse en Game Mode, puis Paramètres > Personnalisation > Écran de veille > chalex."
    echo "Pour le retirer : rm -r $DEST"

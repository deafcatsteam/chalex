#!/bin/bash
# =============================================================================
# Point d'entrée du build Chalex.
# Exécuté dans le Containerfile avec /ctx = contenu de build_files/ + system_files/.
# (system_files_gamemode/ est aussi dans /ctx, mais copié par 20-gamemode.sh.)
# =============================================================================

set -ouex pipefail

# Copie l'arborescence system_files/ du dépôt à la racine de l'image.
# /usr pour ce qui est géré par l'image (immuable), /etc pour les valeurs par
# défaut que l'utilisateur peut surcharger localement (fusion 3 voies ostree).
cp -avf "/ctx/system_files"/. /

# Variante GPU, déduite de l'image de base (aucun paramètre à tenir à jour) :
# 1 si le module NVIDIA est dans l'image (bazzite-nvidia, console HTMC Prime),
# 0 sinon (bazzite, variante chalex-amd). Lu par 10, 12 et 31.
if compgen -G "/usr/lib/modules/*/extra/nvidia/nvidia.ko*" > /dev/null; then
    export CHALEX_NVIDIA=1
else
    export CHALEX_NVIDIA=0
fi

# Les étapes fonctionnelles seront ajoutées ici sous forme de scripts
# numérotés (/ctx/NN-nom.sh), un par fonctionnalité, pour pouvoir en
# désactiver une en commentant une seule ligne.

/ctx/10-branding.sh   # nom affiché et logo Chalex
/ctx/11-kde-theme.sh  # fond d'écran et couleurs du bureau KDE
/ctx/12-plymouth.sh   # écran de boot (RISQUÉ : reconstruit l'initramfs)
/ctx/20-gamemode.sh   # Game Mode au démarrage (RISQUÉ : non testé sur Maxwell)
/ctx/30-cpu-tuned.sh  # CPU : profil tuned équilibré avec EPP performance
/ctx/31-services.sh   # désactive les services inutiles (modem, impression...)
/ctx/40-gpu-lact.sh   # GPU : LACT installé, éteint par défaut
/ctx/41-gpu-bench.sh  # GPU : vkmark pour ujust chalex-bench (partie GPU)
/ctx/42-gpu-amd-mesa.sh  # variante AMD : refuse Mesa 26.3+ (affichage corrompu sur Polaris)
/ctx/50-cpu-undervolt.sh  # CPU : intel-undervolt installé, éteint (OPTIONNEL, RISQUÉ)
/ctx/60-emulation.sh      # émulation : RetroDECK au premier démarrage
/ctx/70-signature.sh      # n'accepter que des images Chalex signées (RISQUÉ, voir le script)

# Nettoyage commun, une seule fois pour toutes les étapes : /run est un tmpfs
# vide au boot, ce que dnf (/run/dnf) et le paquet sddm (/run/sddm) y laissent
# pendant le build ne sert à rien, et bootc container lint le signale.
rm -rf /run/dnf /run/sddm

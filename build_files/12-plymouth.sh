#!/bin/bash
# =============================================================================
# 12-plymouth : écran de boot Chalex (thème Plymouth) + reconstruction de
# l'initramfs. Désactivable : commenter l'appel dans build_files/build.sh
# (on garde alors le thème « bgrt » et l'initramfs d'origine de Bazzite).
#
# RISQUÉ : on remplace l'initramfs fournie par Bazzite. On reprend à
# l'identique sa commande (build_files/build-initramfs.sh, Bazzite 98f2c15) et
# on vérifie ensuite que le pilote NVIDIA et le thème sont bien dedans.
# En cas d'échec au démarrage : choisir l'entrée précédente dans GRUB (rollback).
# =============================================================================

set -ouex pipefail

THEME_DIR=/usr/share/plymouth/themes/chalex

# Icônes du dialogue de mot de passe que l'on ne redessine pas (indicateur
# majuscules, clavier, nom de disposition) : reprises du thème Fedora.
cp -v /usr/share/plymouth/themes/spinner/{capslock,keyboard,keymap-render}.png "${THEME_DIR}/"

# Thème par défaut : fixé dans /usr (géré par l'image), comme le fait Bazzite.
# /etc/plymouth/plymouthd.conf ne doit pas le surcharger.
sed -i 's/^Theme=.*/Theme=chalex/' /usr/share/plymouth/plymouthd.defaults
grep -qx 'Theme=chalex' /usr/share/plymouth/plymouthd.defaults
if grep -q '^Theme=' /etc/plymouth/plymouthd.conf; then
    echo "ERREUR : /etc/plymouth/plymouthd.conf fixe un thème et masquerait Chalex" >&2
    exit 1
fi

# --- Reconstruction de l'initramfs (copie de la logique Bazzite) ------------
# Un seul noyau dans l'image : on le vérifie plutôt que de le supposer.
mapfile -t KERNELS < <(ls /usr/lib/modules)
if [[ ${#KERNELS[@]} -ne 1 ]]; then
    echo "ERREUR : ${#KERNELS[@]} noyaux trouvés, 1 attendu : ${KERNELS[*]}" >&2
    exit 1
fi
KVER="${KERNELS[0]}"
INITRAMFS="/usr/lib/modules/${KVER}/initramfs.img"

# Comme Bazzite : retirer de os-release les champs propres à chaque build,
# pour que l'initramfs soit reproductible, puis remettre le fichier d'origine.
OS_RELEASE=/usr/lib/os-release
TMP_OS_RELEASE=$(mktemp)
cp "${OS_RELEASE}" "${TMP_OS_RELEASE}"
sed -Ei '/^((OSTREE_)?(IMAGE_)?VERSION|PRETTY_NAME|BUILD_ID|BOOTLOADER_NAME|IMAGE_ID)=/d' "${OS_RELEASE}"

# /root pointe vers /var/roothome, absent de l'image (bootc le crée au boot).
# Sans lui, dracut n'embarque pas le dossier de root (shell de secours).
# On le crée le temps de dracut, puis on le retire pour laisser /var vide.
mkdir -p /var/roothome

# Mêmes options que Bazzite. Les modules NVIDIA/i915 viennent de la config
# dracut de Bazzite (/usr/lib/dracut/dracut.conf.d/99-nvidia.conf, force_drivers).
DRACUT_NO_XATTR=1 /usr/bin/dracut \
    --no-hostonly \
    --kver "${KVER}" \
    --reproducible \
    --add fido2 \
    -f "${INITRAMFS}"

rmdir /var/roothome
cp "${TMP_OS_RELEASE}" "${OS_RELEASE}"
rm "${TMP_OS_RELEASE}"
chmod 0600 "${INITRAMFS}"

# --- Garde-fous : le build échoue si l'initramfs n'est pas complète --------
# set +x : sinon le listing complet (~5000 lignes) inonde le log du build.
set +x
CONTENU=$(lsinitrd "${INITRAMFS}")
# Modules NVIDIA attendus seulement si l'image les contient (CHALEX_NVIDIA,
# build.sh) : la variante chalex-amd n'en a pas.
ATTENDUS=(
    "var/roothome"
    "plymouth/themes/chalex/chalex.plymouth"
    "plymouth/themes/chalex/watermark.png"
    "plymouth/themes/chalex/throbber-0030.png"
)
if [[ "${CHALEX_NVIDIA}" == 1 ]]; then
    ATTENDUS+=(
        "extra/nvidia/nvidia.ko"
        "extra/nvidia/nvidia-drm.ko"
        "extra/nvidia/nvidia-modeset.ko"
    )
fi
for attendu in "${ATTENDUS[@]}"; do
    if ! grep -q "${attendu}" <<<"${CONTENU}"; then
        echo "ERREUR : ${attendu} absent de l'initramfs" >&2
        exit 1
    fi
done
lsinitrd -f usr/share/plymouth/plymouthd.defaults "${INITRAMFS}" | grep -qx 'Theme=chalex'
echo "initramfs OK : thème chalex, /root (et NVIDIA si CHALEX_NVIDIA=1) présents"

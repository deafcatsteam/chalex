#!/bin/bash
# =============================================================================
# 50-cpu-undervolt : intel-undervolt, OPTIONNEL et RISQUÉ.
# Désactivable : commenter l'appel dans build_files/build.sh.
#
# Installé mais ÉTEINT : /etc/intel-undervolt.conf du paquet ne contient que
# des décalages à 0 et le service n'est pas activé. Rien n'est appliqué tant
# que l'utilisateur ne l'a pas décidé (voir docs/bios-msi-b250.md).
# Test du verrou (Plundervolt, BIOS) : ujust chalex-undervolt-test.
#
# Pourquoi c'est risqué : l'outil écrit dans un registre CPU non documenté
# (MSR 0x150, méthode issue de rétro-ingénierie, avertissement de l'auteur).
# Trop de décalage = plantages ou corruption de données en charge.
# =============================================================================

set -ouex pipefail

# Paquet intel-undervolt (Fedora, vérifié le 2026-12-17 : 1.7).
# Le pilote msr est intégré au noyau Bazzite (CONFIG_X86_MSR=y) : pas de
# module à charger. Le noyau n'active pas le verrouillage « lockdown » avec
# Secure Boot (CONFIG_LOCK_DOWN_KERNEL_FORCE_NONE=y, pas d'option
# LOCK_DOWN_IN_EFI_SECURE_BOOT) : l'écriture MSR reste possible avec Secure Boot.
dnf5 -y install intel-undervolt

# Éteints par défaut (le paquet ne les active pas, on le garantit).
systemctl disable intel-undervolt.service intel-undervolt-loop.service

# /run est un tmpfs vide au boot (voir 20-gamemode.sh).
rm -rf /run/dnf

# Garde-fous.
test -x /usr/bin/intel-undervolt
test "$(systemctl is-enabled intel-undervolt.service)" = disabled
grep -qx "undervolt 0 'CPU' 0" /etc/intel-undervolt.conf

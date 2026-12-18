#!/usr/bin/bash
# Test de chalex-undervolt (sans root) : un undervolt calibré pour un CPU ne
# doit jamais s'appliquer à un autre (changement i7-7700 -> i7-9700).
# Faux systemctl en tête du PATH, conf et profils dans un dossier temporaire.
set -euo pipefail
cd "$(dirname "$0")/.."
SCRIPT=$PWD/system_files/usr/libexec/chalex-undervolt
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
printf '#!/bin/sh\necho "systemctl $*" >> "%s/appels"\n' "$tmp" > "$tmp/bin/systemctl"
chmod +x "$tmp/bin/systemctl"
export PATH="$tmp/bin:$PATH"
export CHALEX_UNDERVOLT_CONF=$tmp/intel-undervolt.conf
export CHALEX_UNDERVOLT_PROFILS=$PWD/system_files/usr/share/chalex/undervolt
echo "undervolt 0 'CPU' 0" > "$CHALEX_UNDERVOLT_CONF"   # conf du paquet, sans profil
echec() { echo "chalex-undervolt : $*" >&2; exit 1; }

# Conf du paquet (sans profil) : rien n'est appliqué.
CHALEX_CPU=i7-7700 "$SCRIPT" verifier 2>/dev/null && echec "conf sans profil acceptée"
# Activation sur le 7700 : profil copié, ancienne conf sauvegardée.
CHALEX_CPU=i7-7700 "$SCRIPT" activer > /dev/null
grep -qx '# chalex-profil: i7-7700' "$CHALEX_UNDERVOLT_CONF" || echec "profil 7700 non copié"
[[ -f "$CHALEX_UNDERVOLT_CONF.sans-profil.bak" ]] || echec "pas de sauvegarde"
grep -q 'enable --now intel-undervolt.service' "$tmp/appels" || echec "service non activé"
CHALEX_CPU=i7-7700 "$SCRIPT" verifier || echec "profil 7700 refusé sur 7700"
# Valeurs calibrées gardées si on relance sur le même CPU.
sed -i "s/'CPU' 0/'CPU' -50/" "$CHALEX_UNDERVOLT_CONF"
CHALEX_CPU=i7-7700 "$SCRIPT" activer > /dev/null
grep -q "'CPU' -50" "$CHALEX_UNDERVOLT_CONF" || echec "valeurs calibrées écrasées"
# Changement de CPU : le profil 7700 est refusé au démarrage.
CHALEX_CPU=i7-9700 "$SCRIPT" verifier 2>/dev/null && echec "profil 7700 accepté sur 9700"
# Activation sur le 9700 : nouveau profil à 0, réglages 7700 sauvegardés.
CHALEX_CPU=i7-9700 "$SCRIPT" activer > /dev/null
grep -qx '# chalex-profil: i7-9700' "$CHALEX_UNDERVOLT_CONF" || echec "profil 9700 non copié"
grep -q "'CPU' -50" "$CHALEX_UNDERVOLT_CONF.i7-7700.bak" || echec "réglages 7700 perdus"
grep -q "'CPU' -50" "$CHALEX_UNDERVOLT_CONF" && echec "valeurs 7700 sur le 9700"
# CPU sans profil : refus.
CHALEX_CPU=i5-6500 "$SCRIPT" activer 2>/dev/null && echec "activé sans profil"
echo "chalex-undervolt : OK"

#!/usr/bin/bash
# Test de chalex-lact-profil (sans root) : faux sysfs PCI (iGPU Intel + GTX
# 970), faux systemctl, config dans un dossier temporaire.
set -euo pipefail
cd "$(dirname "$0")/.."
SCRIPT=$PWD/system_files/usr/libexec/chalex-lact-profil
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/pci/0000:00:02.0" "$tmp/pci/0000:01:00.0" "$tmp/pci/0000:01:00.1"
# Faux systemctl : lactd « pas encore activé » (is-enabled échoue), le reste réussit.
# shellcheck disable=SC2016  # $* et $1 doivent rester tels quels dans le faux script
printf '#!/bin/sh\necho "systemctl $*" >> "%s/appels"\n[ "$1" != is-enabled ]\n' "$tmp" > "$tmp/bin/systemctl"
chmod +x "$tmp/bin/systemctl"
export PATH="$tmp/bin:$PATH"
# iGPU Intel, puis la 970 et sa fonction audio HDMI (même vendeur, autre classe).
printf '0x8086\n' > "$tmp/pci/0000:00:02.0/vendor"; printf '0x030000\n' > "$tmp/pci/0000:00:02.0/class"
printf '0x10de\n' > "$tmp/pci/0000:01:00.0/vendor"; printf '0x030000\n' > "$tmp/pci/0000:01:00.0/class"
printf 'DRIVER=nvidia\nPCI_CLASS=30000\nPCI_ID=10DE:13C2\nPCI_SUBSYS_ID=19DA:1366\nPCI_SLOT_NAME=0000:01:00.0\n' \
  > "$tmp/pci/0000:01:00.0/uevent"
printf '0x10de\n' > "$tmp/pci/0000:01:00.1/vendor"; printf '0x040300\n' > "$tmp/pci/0000:01:00.1/class"
export CHALEX_PCI=$tmp/pci CHALEX_LACT_CONF=$tmp/config.yaml
export CHALEX_LACT_EXEMPLE=$PWD/system_files/etc/lact/config.yaml.exemple
echec() { echo "chalex-lact-profil : $*" >&2; exit 1; }
ID='10DE:13C2-19DA:1366-0000:01:00.0'

"$SCRIPT" phase2-oc > /dev/null
grep -q 'REMPLACER-PAR-ID-GPU' "$CHALEX_LACT_CONF" && echec "identifiant non remplacé"
[[ $(grep -c "^ *$ID:$" "$CHALEX_LACT_CONF") -eq 3 ]] || echec "identifiant absent d'un bloc"
grep -qx 'current_profile: phase2-oc' "$CHALEX_LACT_CONF" || echec "profil non choisi"
grep -q 'enable --now lactd.service' "$tmp/appels" || echec "lactd non activé"
"$SCRIPT" phase2-undervolt > /dev/null
[[ $(grep -c '^current_profile:' "$CHALEX_LACT_CONF") -eq 1 ]] || echec "current_profile en double"
grep -qx 'current_profile: phase2-undervolt' "$CHALEX_LACT_CONF" || echec "changement de profil"
"$SCRIPT" inexistant 2>/dev/null && echec "profil inconnu accepté"
"$SCRIPT" defaut > /dev/null
grep -q '^current_profile:' "$CHALEX_LACT_CONF" && echec "defaut garde current_profile"
out=$("$SCRIPT" statut); grep -qF "Carte  : $ID" <<< "$out" || echec "statut : $out"
# La config produite doit rester du YAML valide (yamllint, déjà requis par just lint).
yamllint -d '{extends: relaxed, rules: {line-length: disable, empty-lines: disable}}' "$CHALEX_LACT_CONF" \
  || echec "YAML invalide"
echo "chalex-lact-profil : OK"

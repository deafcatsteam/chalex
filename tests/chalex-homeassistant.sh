#!/usr/bin/env bash
# Test de system_files/usr/libexec/chalex-homeassistant, lancé par `just lint`
# (donc aussi en CI). Ce script modifie les clés SSH de root : une erreur
# pourrait ouvrir un shell root à Home Assistant ou effacer les clés de
# l'utilisateur. On le teste hors du système :
#   - CHALEX_RACINE : racine temporaire, rien n'est écrit dans le vrai /root ;
#   - systemctl, restorecon, nmcli, ethtool : remplacés par des faux
#     (stubs) placés en tête du PATH, qui ne font que noter leur appel.
# Pas besoin d'être root (le script saute sa vérification root en test).
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/system_files/usr/libexec/chalex-homeassistant"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin" "$TMP/racine/root/.ssh"
for cmd in systemctl restorecon nmcli ethtool; do
  printf '#!/bin/sh\necho "%s $*" >> "%s/appels"\n' "$cmd" "$TMP" > "$TMP/bin/$cmd"
  chmod +x "$TMP/bin/$cmd"
done

KEYS=$TMP/racine/root/.ssh/authorized_keys
DROPIN=$TMP/racine/etc/ssh/sshd_config.d/20-chalex-sans-mot-de-passe.conf
CLE_HA="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHA homeassistant"
CLE_PERSO="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPERSO moi@laptop"

ha() { PATH="$TMP/bin:$PATH" CHALEX_RACINE="$TMP/racine" bash "$SCRIPT" "$@" > "$TMP/sortie" 2>&1; }
echec() { echo "ÉCHEC : $*"; cat "$TMP/sortie"; exit 1; }
nb_ha() { grep -c ' chalex-homeassistant$' "$KEYS" || true; }

# 1. Clés invalides refusées, fichier non créé : type inconnu, puis
#    caractère interdit dans la valeur (tentative d'injecter une option).
ha activer "pas-une-cle" && echec "clé invalide acceptée"
ha activer 'ssh-ed25519 AAAA",command="/bin/sh' && echec "clé avec guillemet acceptée"
[[ ! -e $KEYS ]] || echec "authorized_keys écrit malgré une clé invalide"

# 2. Activation : la clé perso et une ancienne clé HA existent déjà.
echo "$CLE_PERSO" > "$KEYS"
echo 'command="/usr/bin/systemctl poweroff",restrict ssh-ed25519 VIEILLE chalex-homeassistant' >> "$KEYS"
ha activer "$CLE_HA" || echec "activer a échoué"
grep -qxF "$CLE_PERSO" "$KEYS" || echec "clé perso perdue"
[[ $(nb_ha) -eq 1 ]] || echec "il doit rester une seule ligne HA"
grep -q VIEILLE "$KEYS" && echec "ancienne clé HA non remplacée"
# La clé HA ne doit pouvoir QUE éteindre (command= + restrict en tête de ligne).
grep -qx 'command="/usr/bin/systemctl poweroff",restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHA chalex-homeassistant' "$KEYS" \
  || echec "ligne HA sans restriction"
[[ $(stat -c %a "$KEYS") == 600 ]] || echec "droits de authorized_keys"
grep -qx 'PasswordAuthentication no' "$DROPIN" || echec "mot de passe SSH non coupé"
grep -q 'systemctl enable --now sshd.service' "$TMP/appels" || echec "sshd non activé"
grep -q 'systemctl reload sshd.service' "$TMP/appels" || echec "sshd non rechargé"

# 3. Réactiver ne duplique pas la ligne.
ha activer "$CLE_HA" || echec "2e activer a échoué"
[[ $(nb_ha) -eq 1 ]] || echec "ligne HA dupliquée"

# 4. Désactivation : retire la clé HA seulement.
ha desactiver || echec "desactiver a échoué"
[[ $(nb_ha) -eq 0 ]] || echec "clé HA encore présente"
grep -qxF "$CLE_PERSO" "$KEYS" || echec "clé perso supprimée par desactiver"

# 5. Action inconnue refusée.
ha nimportequoi && echec "action inconnue acceptée"

echo "chalex-homeassistant : OK"

#!/usr/bin/env bash
# Test de system_files/usr/libexec/chalex-tuiles, lancé par `just lint` : ni
# doublon, ni tuile perdue après un échec. Faux flatpak, pgrep et Steam.
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/system_files/usr/libexec/chalex-tuiles"
MODELE="$(dirname "$SCRIPT")/../share/chalex/jellyfin-manette.json"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin" "$TMP/home"
# Rien n'est installé au départ ; `flatpak info` lit la liste des installés.
cat > "$TMP/bin/flatpak" <<EOS
#!/bin/sh
case \$1 in
  info) grep -qx "\$2" "$TMP/installes" ;;
  install) echo "\$5" >> "$TMP/installes" ;;
esac
EOS
# shellcheck disable=SC2016  # $1 est pour le faux script
printf '#!/bin/sh\n[ ! -e "%s/panne" ] && basename "$1" .desktop >> "%s/ajouts"\n' "$TMP" "$TMP" > "$TMP/bin/steamos-add-to-steam"
printf '#!/bin/sh\n[ -e "%s/steam" ]\n' "$TMP" > "$TMP/bin/pgrep"
chmod +x "$TMP"/bin/*
touch "$TMP/installes" "$TMP/ajouts"

lancer() { PATH="$TMP/bin:$PATH" HOME="$TMP/home" CHALEX_TEST=1 CHALEX_PAUSE=0 CHALEX_MODELE="$MODELE" CHALEX_JAQUETTES=true bash "$SCRIPT" > "$TMP/sortie" 2>&1; }
echec() { echo "ÉCHEC : $*"; cat "$TMP/sortie"; exit 1; }
D="$TMP/home/.local/share/chalex/tuiles"

# 1. Steam fermé : refus, rien d'installé.
if lancer; then echec "accepté sans Steam"; fi
[[ ! -s "$TMP/installes" ]] || echec "installation sans Steam"
touch "$TMP/steam"

# 2. Ajout à Steam en panne : aucun lanceur gardé, donc nouvel essai possible.
touch "$TMP/panne"
if lancer; then echec "panne de Steam ignorée"; fi
[[ -z "$(ls "$D")" ]] || echec "lanceur gardé après une panne"
rm "$TMP/panne"

# 3. RetroDECK absent : les trois autres passent, code d'erreur, pas d'install.
if lancer; then echec "RetroDECK absent non signalé"; fi
[[ "$(paste -sd' ' "$TMP/ajouts")" == "Jellyfin Moonlight YouTube" ]] || echec "mauvaises tuiles"
if grep -q retrodeck "$TMP/installes"; then echec "RetroDECK installé en double"; fi
grep -qx 'Exec=flatpak run org.jellyfin.JellyfinDesktop --tv --fullscreen' "$D/Jellyfin.desktop" || echec "options Jellyfin"

# 4. RetroDECK arrivé : lui seul est ajouté ; relancer n'ajoute plus rien.
echo net.retrodeck.retrodeck >> "$TMP/installes"
lancer || echec "deuxième passage"
lancer || echec "troisième passage"
[[ "$(paste -sd' ' "$TMP/ajouts")" == "Jellyfin Moonlight YouTube RetroDECK" ]] || echec "doublon"

# 5. Modèle de manette Jellyfin : copié dès que le profil existe, JSON valide
# une fois les commentaires retirés, et noms de manettes bien triés.
P="$TMP/home/.var/app/org.jellyfin.JellyfinDesktop/data/jellyfin-desktop/profiles/abc"
mkdir -p "$P"
lancer || echec "passage manette"
cmp -s "$MODELE" "$P/inputmaps/chalex-manette.json" || echec "modèle non copié"
motif=$(grep -vE '^[[:space:]]*//' "$MODELE" | jq -er .idmatcher) || echec "JSON invalide"
for nom in "Microsoft X-Box 360 pad 0" "Steam Virtual Gamepad" "Xbox Series X Controller" "Wireless Controller"; do
  grep -qP "$motif" <<< "$nom" || echec "manette ignorée : $nom"
done
for nom in Keyboard "CEC" "Xbox One S Controller" "Xbox 360 Controller" "PS4 Controller"; do
  if grep -qP "$motif" <<< "$nom"; then echec "double appui : $nom"; fi
done

echo "chalex-tuiles : OK"

#!/usr/bin/bash
# Test de chalex-compare (sans root) : deux faux résultats de bench dans un
# dossier temporaire, on vérifie les écarts en % et l'avertissement d'outil.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
d="$tmp/chalex/bench"; mkdir -p "$d"
base='cpu=i7-7700
mitigations=defaut
version.7z=26.06
version.stress-ng=0.22.02
score.7z-all-mips=20000
score.stressng-1t-bogops=2000'
echo "$base" > "$d/20261218-100000_i7-7700_mitigations-defaut.txt"
sed -e 's/i7-7700/i7-9700/; s/20000/31000/; s/=2000$/=1900/; s/0.22.02/0.22.03/' \
  <<< "$base" > "$d/20261219-100000_i7-9700_mitigations-defaut.txt"
out=$(XDG_DATA_HOME="$tmp" system_files/usr/libexec/chalex-compare)
grep -qE '^7z-all-mips +20000 +31000 +\+55\.0%$' <<< "$out"
grep -qE '^stressng-1t-bogops +2000 +1900 +-5\.0%$' <<< "$out"
grep -q 'ATTENTION : version.stress-ng a changé' <<< "$out"
# Mode « tous » : chaque bench comparé au premier, mesures GPU comprises.
printf 'etiquette=phase1-entretien\ngpu.vbios=84.04.36.00.F1\nscore.vkmark=5000\nmesure.gpu-temp-max-c=68\n' \
  > "$d/20261220-100000_i7-9700_mitigations-defaut_phase1-entretien.txt"
sed -i 's/^score.7z-all-mips=.*/&\nscore.vkmark=4000\nmesure.gpu-temp-max-c=80/' "$d/20261218-100000_i7-7700_mitigations-defaut.txt"
out=$(XDG_DATA_HOME="$tmp" system_files/usr/libexec/chalex-compare tous)
grep -q '^Référence : 20261218-100000_i7-7700' <<< "$out"
grep -qE '^  vkmark +5000 +\+25\.0%$' <<< "$out"
grep -qE '^  gpu-temp-max-c +68 +-15\.0%$' <<< "$out"
grep -q '^  étape : phase1-entretien$' <<< "$out"
rm "$d"/20261220-*
# Un seul bench : erreur explicite, pas de comparaison bancale.
rm "$d"/20261219-*
if XDG_DATA_HOME="$tmp" system_files/usr/libexec/chalex-compare 2>/dev/null; then
  echo "chalex-compare : aurait dû échouer avec un seul bench" >&2; exit 1
fi
echo "chalex-compare : OK"

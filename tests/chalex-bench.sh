#!/usr/bin/bash
# Test de chalex-bench (sans matériel) : faux 7z, stress-ng, vkmark,
# nvidia-smi et systemctl en tête du PATH, sorties fixes. Vérifie la lecture
# des notes et des mesures GPU, et qu'un vkmark en échec ne laisse pas le
# relevé nvidia-smi tourner.
# Corps des faux outils entre apostrophes : évalués par le faux outil, pas ici.
# shellcheck disable=SC2016
set -euo pipefail
cd "$(dirname "$0")/.."
SCRIPT=$PWD/system_files/usr/libexec/chalex-bench
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
faux() { printf '#!/usr/bin/bash\n%s\n' "$2" > "$tmp/bin/$1"; chmod +x "$tmp/bin/$1"; }
faux 7z '[[ "${1:-}" == b ]] && echo "Tot:  100  2000  4321" || echo "7-Zip 23.01"'
faux stress-ng 'if [[ "$1" == --version ]]; then echo "stress-ng, version 0.18.0"; exit; fi
while [[ $# -gt 0 ]]; do [[ "$1" == --yaml ]] && echo "  bogo-ops-per-second-real-time: 1234.6" > "$2"; shift; done'
faux vkmark 'if [[ " $* " == *" -L "* ]]; then printf "    Vendor ID:  0x10de\n    Device UUID:  abc123\n"; exit; fi
[[ -n "${FAUX_VKMARK_ECHEC:-}" ]] && exit 1
sleep 0.5; echo "vkmark Score: 2500"'
faux nvidia-smi 'case " $* " in
  *" -L "*) echo "GPU 0: GeForce GTX 970" ;;
  *" -lms "*) echo $$ > "$FAUX_SMI_PID"; for f in 300 1300 1200 1250; do echo "60, $f, 150.5"; done; echo "72, 1280, 160.2"; exec sleep 30 ;;
  *) echo "GeForce GTX 970, 580.196.11, 84.04.36.00.F1, 200.00, 1500, 3505" ;;
esac'
faux systemctl 'echo inactive; exit 3'
export PATH="$tmp/bin:$PATH" XDG_DATA_HOME=$tmp/data CHALEX_CPU=i7-7700 FAUX_SMI_PID=$tmp/smi.pid
echec() { echo "chalex-bench : $*" >&2; exit 1; }

"$SCRIPT" tout test1 > /dev/null
res=$(find "$tmp/data/chalex/bench" -name '*_i7-7700_*_test1.txt')
[[ -n "$res" ]] || echec "fichier de résultat absent"
for attendu in score.7z-1t-mips=4321 score.7z-all-mips=4321 score.stressng-1t-bogops=1235 \
    score.stressng-all-bogops=1235 score.vkmark=2500 gpu.vbios=84.04.36.00.F1 gpu.lact=inactive \
    mesure.gpu-temp-max-c=72 mesure.gpu-conso-max-w=160; do
  grep -qx "$attendu" "$res" || echec "ligne « $attendu » absente"
done
# Fréquence tenue : moyenne des relevés >= 80 % du max (300 MHz écarté).
grep -qx 'mesure.gpu-freq-tenue-mhz=1257' "$res" || echec "fréquence tenue fausse"

# vkmark en échec : le script échoue et le faux relevé nvidia-smi est arrêté.
FAUX_VKMARK_ECHEC=1 "$SCRIPT" gpu test2 > /dev/null 2>&1 && echec "échec de vkmark ignoré"
sleep 0.2
pid=$(< "$tmp/smi.pid")
kill -0 "$pid" 2>/dev/null && { kill "$pid"; echec "nvidia-smi laissé en marche"; }
echo "chalex-bench : OK"

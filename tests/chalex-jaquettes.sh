#!/usr/bin/env bash
# Test de system_files/usr/libexec/chalex-jaquettes, lancé par `just lint` :
# lecture de shortcuts.vdf (une erreur donnerait des images au mauvais nom).
# Pillow est dans l'image Chalex, pas forcément ici : remplacé par un faux.
set -euo pipefail

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/system_files/usr/libexec/chalex-jaquettes"
PYTHONDONTWRITEBYTECODE=1 python3 - "$SCRIPT" <<'EOP'
import runpy
import struct
import sys
from unittest import mock

sys.modules["PIL"] = mock.MagicMock()
lire = runpy.run_path(sys.argv[1])["lire_vdf"]

jeu = (b"\0" + b"0\0" + b"\x02appid\0" + struct.pack("<I", 0xF1234567)
       + b"\x01AppName\0Jellyfin\0" + b"\0tags\0\x08" + b"\x08")
res, _ = lire(b"\0shortcuts\0" + jeu + b"\x08\x08")
assert res["shortcuts"]["0"] == {"appid": 0xF1234567, "appname": "Jellyfin", "tags": {}}, res
try:
    lire(b"\0shortcuts\0" + jeu[:-6])
except (ValueError, IndexError, struct.error):
    pass
else:
    raise AssertionError("fichier tronqué accepté")
EOP
echo "chalex-jaquettes : OK"

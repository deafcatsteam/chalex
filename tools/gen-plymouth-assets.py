#!/usr/bin/env python3
"""Génère les images du thème Plymouth « chalex » (écran de boot).

Usage : python3 tools/gen-plymouth-assets.py
Nécessite vectorcraft-cli (rendu SVG -> PNG). Écrit dans
system_files/usr/share/plymouth/themes/chalex/. Les PNG produits sont commités :
le build de l'image n'a pas besoin de ce script.

Tailles pensées pour une TV 4K affichée à l'échelle 1 (le cas d'une grande TV,
faible densité de pixels) ; elles restent correctes en 1080p.
"""
import math
import pathlib
import subprocess
import tempfile

OUT = pathlib.Path(__file__).resolve().parent.parent / "system_files/usr/share/plymouth/themes/chalex"
LIN, SAUGE, BOIS_NUIT = "#EDE3D2", "#7FA37A", "#261D16"
LEAF = "M 0 0 C 25 -42 80 -58 118 -44 C 104 -6 52 18 0 0 Z"


def render(name, w, h, body):
    """Rend un fragment SVG (fond transparent) en PNG w x h."""
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{body}</svg>'
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as f:
        f.write(svg)
    subprocess.run(["vectorcraft-cli", "convert", f.name, str(OUT / name), "--width", str(w)],
                   check=True, stdout=subprocess.DEVNULL)
    pathlib.Path(f.name).unlink()


OUT.mkdir(parents=True, exist_ok=True)

# Logo monochrome lin (même tracé que chalex-logo-white.svg), 300 px de large.
render("watermark.png", 300, 284, f'''<g transform="translate(141.6,142) scale(1.04)">
  <path d="M 84 -76 A 113 113 0 1 0 84 76" fill="none" stroke="{LIN}" stroke-width="34" stroke-linecap="round"/>
  <path transform="translate(22,-2)" d="{LEAF}" fill="{LIN}"/>
  <path transform="translate(22,2) scale(1,-1)" d="{LEAF}" fill="none" stroke="{LIN}" stroke-width="7"/></g>''')

# Spinner : 12 points sauge, une « tête » opaque suivie d'une traîne qui s'efface.
# 30 images bouclées (préfixe throbber-, lu par le moteur two-step).
FRAMES, DOTS, S = 30, 12, 64
for f in range(FRAMES):
    head = f * DOTS / FRAMES
    dots = ""
    for i in range(DOTS):
        a = 2 * math.pi * i / DOTS - math.pi / 2
        behind = (head - i) % DOTS          # distance derrière la tête, en points
        op = max(0.15, 1 - behind / 8)
        dots += (f'<circle cx="{S/2 + 24*math.cos(a):.2f}" cy="{S/2 + 24*math.sin(a):.2f}" '
                 f'r="4.5" fill="{SAUGE}" opacity="{op:.3f}"/>')
    render(f"throbber-{f+1:04d}.png", S, S, dots)

# Champ de mot de passe (disque chiffré), point de saisie et cadenas.
render("entry.png", 420, 48, f'<rect x="1.5" y="1.5" width="417" height="45" rx="8" fill="{BOIS_NUIT}" stroke="{SAUGE}" stroke-width="2"/>')
render("bullet.png", 14, 14, f'<circle cx="7" cy="7" r="6" fill="{LIN}"/>')
render("lock.png", 40, 48, f'''<path d="M 10 22 V 14 A 10 10 0 0 1 30 14 V 22" fill="none" stroke="{LIN}" stroke-width="4"/>
  <rect x="4" y="21" width="32" height="25" rx="4" fill="{LIN}"/><circle cx="20" cy="32" r="3.5" fill="{BOIS_NUIT}"/>''')
print("OK :", OUT)

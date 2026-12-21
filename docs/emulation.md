# Émulation : RetroDECK

Étape de build : `build_files/60-emulation.sh`. Service :
`chalex-retrodeck.service`, qui installe le Flatpak `net.retrodeck.retrodeck`
depuis Flathub au premier démarrage avec réseau (plusieurs Go : patienter).

RetroDECK regroupe les émulateurs (RetroArch, Dolphin, PCSX2, DuckStation,
PPSSPP, Cemu, RPCS3, xemu, etc.), l'interface ES-DE et Steam ROM Manager.
Liste vérifiée dans son manifeste Flathub le 2026-12-17.

## Mise en route (une fois, sur le bureau KDE)

1. Lancer **RetroDECK** depuis le menu : l'assistant crée le dossier
   `~/retrodeck` (ROMs, BIOS, sauvegardes).
2. Copier les jeux dans `~/retrodeck/roms/<console>/` et les BIOS dans
   `~/retrodeck/bios/`.
3. Pour le Game Mode, deux choix :
   - ajouter **RetroDECK** comme jeu non-Steam : un seul raccourci, puis
     l'interface ES-DE à la manette ;
   - ou utiliser **Steam ROM Manager**, intégré à RetroDECK (Configurateur
     RetroDECK) : chaque jeu apparaît dans Steam avec sa jaquette.
4. Revenir au Game Mode (menu KDE → « Retour au Game Mode »).

## Si l'installation n'a pas eu lieu

```bash
systemctl status chalex-retrodeck.service
```

Le service réessaie toutes les 5 minutes tant qu'il n'a pas réussi. Il ne
réinstalle jamais RetroDECK après un succès, même si tu le désinstalles.

Pour forcer une réinstallation :

```bash
rm /var/lib/chalex/retrodeck-installe && systemctl start chalex-retrodeck.service
```

## GTX 970 et émulateurs lourds

RPCS3 (PS3), xemu (Xbox) et Cemu (Wii U) sont gourmands. Avec une GTX 970 et
un i7-7700, beaucoup de jeux tournent, mais pas tous à pleine vitesse. Les
consoles jusqu'à la PS2 et la GameCube/Wii ne posent pas de souci de puissance.

## RX 550 (variante `chalex-amd`)

Consoles réalistes, réglages, et pourquoi éviter les émulateurs Flatpak
séparés sur cette carte : `docs/tuto-rx-550.md`, phase 4.

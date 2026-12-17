# Identité visuelle Chalex

Thème « salon » : bois sombre (boîtier HTMC Prime, meubles en chêne foncé) et vert.

## Palette

| Nom          | Hex       | Usage                                   |
|--------------|-----------|-----------------------------------------|
| Noyer nuit   | `#1E1712` | fonds (boot, bureau)                    |
| Chêne foncé  | `#4A3426` | surfaces                                |
| Bois         | `#8A6240` | détails, dégradé du logo                |
| Vert forêt   | `#2F4A3A` | panneaux, feuille foncée du logo        |
| Vert sauge   | `#7FA37A` | accent (sélection, focus manette)       |
| Lin          | `#EDE3D2` | texte, logo monochrome                  |

## Logos (sources SVG)

Dans `system_files/usr/share/icons/hicolor/scalable/places/` :

- `chalex-logo.svg` : logo couleur (« C » en bois, deux feuilles).
- `chalex-logo-white.svg` : monochrome lin, pour fonds sombres et écran de boot.
- `chalex-icon.svg` : version simplifiée pour 64 px et moins.

`system_files/usr/share/pixmaps/chalex-logo-white.png` (256 px) est un rendu de
`chalex-logo-white.svg`, utilisé par la page « À propos » de KDE. Le régénérer
après modification du SVG :

```bash
vectorcraft-cli convert system_files/usr/share/icons/hicolor/scalable/places/chalex-logo-white.svg system_files/usr/share/pixmaps/chalex-logo-white.png --width 256
```

## Ce qui est changé dans le système

`build_files/10-branding.sh` : `PRETTY_NAME`, `LOGO` et `ANSI_COLOR` d'os-release,
et la page « À propos » de KDE. `ID=bazzite` est conservé volontairement.

`build_files/11-kde-theme.sh` : fond d'écran (`/usr/share/wallpapers/chalex.png`,
3840x2160) et schéma de couleurs `Chalex.colors`, dérivé de Vapor :

| Vapor (bleu)                  | Chalex                     |
|-------------------------------|----------------------------|
| fonds `36,39,44` / `21,28,35` | bois `38,29,22` / `30,23,18` |
| fonds secondaires `77,77,77`  | chêne foncé `74,52,38`     |
| accent `85,161,205` etc.      | vert sauge `127,163,122`   |
| focus `52,108,146`            | vert `79,122,87`           |
| texte `239,240,241`           | lin `237,227,210`          |

Ce sont des valeurs par défaut : elles s'appliquent aux comptes qui ouvrent
le bureau pour la première fois.

## Écran de boot (Plymouth)

`build_files/12-plymouth.sh` (**risqué**) : thème `chalex` (moteur two-step,
comme le `bgrt` de Bazzite) puis reconstruction de l'initramfs avec la même
commande dracut que Bazzite. Le build échoue si l'initramfs ne contient pas les
modules NVIDIA, le thème ou le dossier de root.

- Thème : `system_files/usr/share/plymouth/themes/chalex/chalex.plymouth`
  (fond dégradé noyer, logo lin, spinner sauge, textes de mise à jour en français).
- Images : générées par `python3 tools/gen-plymouth-assets.py` (vectorcraft-cli).
- Affiché seulement en démarrage UEFI (CSM désactivé) : en mode legacy, Plymouth
  n'a pas d'affichage graphique et montre un écran texte.
- Si la console ne démarre plus : choisir l'entrée précédente dans GRUB.
- Tester le thème sur la machine, sans redémarrer (depuis une console texte) :

```bash
plymouthd --debug; plymouth show-splash; sleep 8; plymouth quit
```

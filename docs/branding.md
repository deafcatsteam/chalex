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

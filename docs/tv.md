# Usage TV : YouTube, Disney+, Netflix, Plex…

Rien n'est ajouté à l'image pour ça : Bazzite le fournit déjà avec la recette
`ujust get-media-app` (fichier `88-bazzite-webapps.just` du dépôt
ublue-os/bazzite, groupe « gaming », lu le 2026-12-19). Chalex ne fait que
documenter. Choix délibéré : pas de doublon à maintenir.

## Mise en route (une fois, sur le bureau KDE)

1. Vérifier que la recette est là (lue sur la branche `main` de Bazzite,
   pas encore vérifiée sur l'image installée) :

   ```bash
   ujust --list | grep get-media-app
   ```

2. Lancer la recette en utilisateur normal (pas en root : les raccourcis
   vont dans la bibliothèque Steam de l'utilisateur) et choisir les services :

   ```bash
   ujust get-media-app
   ```

3. Revenir au Game Mode : chaque service est une tuile de la bibliothèque
   Steam (section « Non-Steam »), lançable à la manette.

**Si la tuile n'apparaît pas** : dans l'image du 2026-12-28, l'outil d'ajout
à Steam refuse les lanceurs de cette recette (« Unsupported file type ») alors
qu'elle annonce un succès. Constaté en conteneur, à confirmer sur la machine.
Pour Jellyfin et YouTube, utiliser `ujust chalex-tuiles` (`docs/manette.md`).
Pour les autres : Steam → *Ajouter un jeu non-Steam* → *Parcourir* →
`~/Applications/streaming_scripts/`.

## Ce qu'installe chaque choix

| Service | Paquet installé par Bazzite | Remarque |
|---|---|---|
| YouTube | Flatpak `rocks.shy.VacuumTube` (Flathub) | Interface TV officielle de YouTube, bloqueur de pub intégré, manette |
| Disney+, Netflix, Prime Video, HBO Max, Apple TV… | AppImage StreamingServiceLauncher (aarron-lee) | Electron castlabs avec Widevine — **RISQUÉ**, voir plus bas |
| Plex | Flatpak `tv.plex.PlexHTPC` | Interface TV |
| Jellyfin | Flatpak `org.jellyfin.JellyfinDesktop` | Pour ses propres films |
| Crunchyroll | AppImage crunchyroll-linux (aarron-lee) | Même risque que ci-dessous |

Autre client YouTube possible, non installé par Bazzite : Red
(`com.ktechpit.red`, Flathub), mode TV et SponsorBlock. **OPTIONNEL.**

## Limites (aucun projet ne les lève légalement)

- **Pas de 4K ni de HDR sur Disney+, Netflix, Prime.** Sous Linux, le DRM
  Widevine n'existe qu'en niveau logiciel (L3) : ces services plafonnent à
  720p ou 1080p selon le service. La 4K demande le niveau matériel (L1), qui
  n'existe pas sur PC Linux. Pour la 4K HDR : clé Google TV ou Shield sur
  une autre entrée HDMI de la TV.
- **YouTube 4K est décodé par le CPU.** La GTX 970 (GM204) n'a pas de
  décodeur matériel VP9, et son HEVC est hybride (CPU + GPU) d'après
  Wikipédia « PureVideo » ; la matrice NVIDIA officielle n'a pas été lue
  ligne par ligne. Charge CPU non mesurée : si l'image saccade, baisser en
  1440p dans le lecteur.

## Manette Bluetooth

En Game Mode : bouton Steam → Paramètres → Bluetooth → appairer la manette.
Une fois appairée, elle se reconnecte seule. Le réveil de la console par la
manette Bluetooth n'est **pas vérifié** sur cette carte mère (dépend du BIOS
et du dongle) : garder le Wake-on-LAN (`docs/homeassistant.md`) ou le bouton.

## Risque : StreamingServiceLauncher et Crunchyroll

**RISQUÉ.** La recette Bazzite télécharge la dernière version de l'AppImage
depuis GitHub **sans somme de contrôle ni signature**, et le script de
lancement la démarre avec `--no-sandbox`. Concrètement : un compte GitHub
tiers compromis = code exécuté avec tes droits utilisateur. VacuumTube,
Plex et Jellyfin passent par Flathub (bac à sable Flatpak) : risque moindre.

Pour limiter : n'installer que les services utilisés, et relancer la
recette (mise à jour) seulement quand un service ne marche plus.

## Sources

- https://github.com/ublue-os/bazzite/blob/main/system_files/desktop/shared/usr/share/ublue-os/just/88-bazzite-webapps.just
- https://github.com/shy1132/VacuumTube
- https://github.com/aarron-lee/StreamingServiceLauncher
- https://en.wikipedia.org/wiki/Nvidia_PureVideo

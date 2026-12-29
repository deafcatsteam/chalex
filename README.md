# Chalex

Système de la console de salon **« HTMC Prime »** : une image
[bootc](https://github.com/bootc-dev/bootc) dérivée de
[Bazzite](https://github.com/ublue-os/bazzite) (pas un fork), construite avec
[ublue-os/image-template](https://github.com/ublue-os/image-template).

Image : `ghcr.io/deafcatsteam/chalex:latest`, reconstruite chaque semaine
(dimanche) et à chaque modification du dépôt.

**Matériel visé** : MSI B250M PRO-VDH, Intel i7-7700, Zotac GTX 970, 32 Go,
TV 4K, manette. La GTX 970 (Maxwell) impose le pilote NVIDIA **580** :
la base est donc `bazzite-nvidia:stable`, seule image Bazzite sur cette branche.

## Ce que Chalex ajoute à Bazzite

Chaque point est un script séparé de `build_files/`, désactivable en
commentant sa ligne dans `build_files/build.sh`.

| Fonction | Script | Doc |
|---|---|---|
| Nom, logo, fond d'écran et couleurs bois/vert | `10-branding.sh`, `11-kde-theme.sh` | `docs/branding.md` |
| Écran de démarrage Chalex (Plymouth) — RISQUÉ | `12-plymouth.sh` | `docs/branding.md` |
| Démarrage direct dans Steam (Game Mode) — RISQUÉ | `20-gamemode.sh` | `docs/gamemode.md` |
| Profil CPU équilibré réactif (EPP performance) | `30-cpu-tuned.sh` | — |
| Services inutiles coupés (modem, impression…) | `31-services.sh` | — |
| LACT, réglage du GPU (éteint par défaut, profils par phase) | `40-gpu-lact.sh` | `docs/gpu-970.md`, `docs/tuto-gpu-970.md` (pas à pas) |
| vkmark, bench GPU pour `ujust chalex-bench gpu` | `41-gpu-bench.sh` | `docs/tuto-gpu-970.md` |
| intel-undervolt (éteint, profils par CPU) — OPTIONNEL, RISQUÉ | `50-cpu-undervolt.sh` | `docs/bios-msi-b250.md` |
| Bench, comparaison, état CPU/iGPU (passage i7-9700) | (fichiers dans `system_files/`) | `docs/tuto-i7-9700.md` (pas à pas), `docs/cpu-coffee-lake-mod.md` |
| RetroDECK au premier démarrage | `60-emulation.sh` | `docs/emulation.md` |
| Wake-on-LAN + extinction depuis Home Assistant | (fichiers dans `system_files/`) | `docs/homeassistant.md` |
| Écran de veille Chalex pour le Game Mode (`ujust chalex-ecran-veille`) — OPTIONNEL | (fichiers dans `system_files/`) | `docs/manette.md` |
| Tuiles Steam pour la manette : Jellyfin, Moonlight, YouTube, RetroDECK (`ujust chalex-tuiles`) — OPTIONNEL | (fichiers dans `system_files/`) | `docs/manette.md` |
| YouTube, Disney+, Plex… en Game Mode (rien dans l'image : `ujust get-media-app` de Bazzite) | — | `docs/tv.md` |
| Streamer un PC de jeu vers la console, OPTIONNEL (rien dans l'image : Flatpak Moonlight) | — | `docs/streaming.md` |

## Ordre de mise en place (CPU, OS, GPU)

L'i7-9700 est monté **avant** d'installer Chalex : pas de passage par le
7700. Le mod du BIOS se fait au programmeur CH341A depuis le portable et
CoffeeTime sous Windows, sans système sur la console. Ensuite, une seule
chose change à la fois : chaque bench se compare au précédent, et une
panne pointe vers le dernier changement.

| # | Étape | Où | Pourquoi à ce moment |
|---|---|---|---|
| 1 | Mod du BIOS et montage du 9700 : phases A (sauf A3 à A7), B, C, D | `docs/tuto-i7-9700.md` (encadré « Chemin direct ») | Le flash efface le BIOS et la MOK : autant le faire avant l'installation. |
| 2 | BIOS, **CSM activé**, Secure Boot coupé | [Installation §1](#1-bios) | Le GOP de la 970 n'est pas encore vérifié : sans lui, écran noir en UEFI pur. |
| 3 | Installer Chalex, puis enrôler la clé MOK (Secure Boot reste coupé) | [Installation §2 et §3](#2-installer-chalex) | Tout le reste (bench, LACT, outils VBIOS) tourne dans Chalex. |
| 4 | Vérifier : Steam en Game Mode sur la TV, `ujust chalex-status` affiche `i7-9700 : 8 cœurs` et la 970 | console | Point de départ sain avant la suite. |
| 5 | Phase F du 9700 : bench de référence (F2, sans comparaison), jeu 30 min et températures (F3) ; F4 et F5 **optionnels** | `docs/tuto-i7-9700.md` | Valide le CPU avant de toucher au GPU. |
| 6 | GPU phase 0 : bench **0.1**, sauvegarde VBIOS et test du GOP **0.3** | `docs/tuto-gpu-970.md` | Référence GPU, déjà avec le 9700 : toutes les phases GPU se comparent à elle. |
| 7 | GPU phases 1 à 3, puis **CSM coupé** et **Secure Boot activé** | `docs/tuto-gpu-970.md`, `docs/bios-msi-b250.md` | La phase 3 confirme ou ajoute le GOP ; s'il est déjà là (0.3), couper le CSM dès la fin de la phase 0. |
| 8 | **Optionnel** : GPU phase 4 (mod 8 Go, RISQUE ÉLEVÉ) ; phase 5 (nvdriver) plus tard | `docs/tuto-gpu-970.md` | Rien n'en dépend. |

Si le 9700 ne démarre pas à l'étape 1 : phase G du tuto 9700 (BIOS
d'origine et 7700), puis reprendre à l'étape 2.

Ce que ce chemin coûte :
- pas de comparaison 7700 / 9700 : le premier bench CPU est celui du 9700 ;
- **RISQUÉ** : Chalex démarre pour la première fois sur du vrai matériel en
  même temps que le BIOS modifié. Si quelque chose cloche à l'étape 3 ou 4,
  on ne sait pas d'emblée qui est en cause. Test simple : l'ISO officielle
  de Bazzite en live sur clé USB ; si elle a le même souci, c'est le
  matériel ou le BIOS, pas Chalex.

## Installation

Toutes les commandes de la console se tapent **en root**, dans un terminal
du bureau KDE (Konsole) ou sur une console texte (Ctrl+Alt+F3).

### 1. BIOS

Suivre `docs/bios-msi-b250.md` : GTX 970 en carte principale, logo plein
écran désactivé. Laisser le **CSM activé** pour l'instant : on ne le coupe
qu'après avoir vérifié le GOP de la carte (`docs/gpu-970.md`).

### 2. Installer Chalex

**Prérequis** : le paquet `chalex` doit être **public** sur GitHub (Packages →
chalex → Package settings → Change visibility). Sinon la console ne peut
pas télécharger l'image, ni pour l'installer ni pour ses mises à jour.

Deux méthodes. La A est la plus directe pour une console vierge, la B
passe par l'ISO officielle de Bazzite.

#### A. ISO Chalex (console vierge) — pas encore testée

ISO « live » : elle démarre sur un bureau Bazzite (pilote libre, sans
NVIDIA) et lance l'installeur, qui installe **Chalex** (embarquée dans l'ISO).
Ensuite les mises à jour viennent de `ghcr.io/deafcatsteam/chalex:latest`.
Fabriquée avec l'installeur de Bazzite et titanoboa
(`.github/workflows/build-disk.yml`, explications en tête du fichier).
L'installeur installe aussi les applications Flatpak par défaut de Bazzite.

1. GitHub → Actions → *Build disk images* → *Run workflow*.
2. Télécharger l'artefact `chalex-live-amd64` du run (gardé 3 jours), le
   décompresser : fichier `chalex-live-amd64.iso`.
3. L'écrire sur une clé USB (Fedora Media Writer, ou en root avec `dd`).
   **RISQUÉ** : `dd` efface le disque visé sans confirmation, repérer d'abord
   la clé avec `lsblk` (ici `/dev/sdX`) :
   ```bash
   dd if=chalex-live-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
   ```
4. Démarrer la console sur la clé et installer. Créer ton compte : ce sera
   le compte du Game Mode (connexion automatique du premier compte créé).

#### B. ISO Bazzite, puis bascule sur Chalex

Télécharger l'ISO sur [download.bazzite.gg](https://download.bazzite.gg)
(guide officiel : [docs.bazzite.gg](https://docs.bazzite.gg/General/Installation_Guide/)).
Choisir le **bureau KDE** (pas l'édition Steam Deck / Handheld) et une carte
**NVIDIA**. Prendre l'option qui correspond aux cartes anciennes (GTX 900),
c'est-à-dire l'image `bazzite-nvidia` : **[à vérifier]** sur le site, dont les
intitulés n'ont pas pu être lus d'ici. L'édition Deck pour NVIDIA utilise
les pilotes ouverts : **elle n'affiche rien sur une GTX 970**.

Faire l'installation normalement et créer ton compte (compte du Game Mode,
comme en A). Puis basculer sur Chalex :

```bash
bootc switch ghcr.io/deafcatsteam/chalex:latest
```
```bash
systemctl reboot
```

#### Après l'installation (A ou B)

Au démarrage : écran de boot Chalex, puis Steam en Game Mode. Au premier
démarrage avec réseau, RetroDECK s'installe tout seul en arrière-plan
(plusieurs Go).

#### Variante `chalex-amd` (Optiplex 7050, temporaire) — OPTIONNELLE

Même Chalex, construite sur `ghcr.io/ublue-os/bazzite` (AMD/Intel) pour
l'Optiplex 7050 (i7-7700 + RX 550) en attendant HTMC Prime. Publiée en
`ghcr.io/deafcatsteam/chalex-amd` (paquet public) par le même build (matrice
de `build.yml`), signée avec la même clé.

> **Base épinglée au 2026-11-17** (`stable-45.20261117.1`). Les Bazzite plus
> récents ont Mesa 26.3 et affichent des jeux découpés en blocs décalés en
> Game Mode sur Polaris, la famille de la RX 550
> ([ublue-os/bazzite#6429](https://github.com/ublue-os/bazzite/issues/6429)).
> **RISQUÉ à la longue** : pas de correctifs de sécurité Bazzite tant que
> c'est épinglé. Pour revenir à `:stable` une fois le ticket corrigé : changer
> `base_image` dans `build.yml` et retirer `42-gpu-amd-mesa.sh`.

1. BIOS Dell (F2) : démarrage **UEFI**, Secure Boot coupé, et
   *SATA Operation* sur **AHCI** [à vérifier sur la machine] : en « RAID On »,
   l'installeur peut ne pas voir un disque NVMe. **RISQUÉ** : un Windows
   installé en « RAID On » ne démarre plus après ce changement.
2. Brancher la TV sur la sortie HDMI de la **RX 550**, pas sur la carte mère,
   et sans adaptateur DisplayPort → HDMI si possible.
3. *Build disk images* → *Run workflow* → « Image à installer » : `chalex-amd`.
   Artefact et ISO : `chalex-amd-live-amd64`. Puis étapes 3 et 4 de la méthode A.
   **L'installation efface le disque choisi.**
4. Enrôler la clé MOK comme au §3, nécessaire seulement pour Secure Boot.
5. Vérifier : `ujust chalex-status` doit afficher la carte AMD, le pilote
   `amdgpu` et Mesa **26.2**. Puis lancer un jeu en Game Mode.

Différences : pas de pilote NVIDIA (la RX 550 utilise Mesa). Les tutos GPU
970 et i7-9700 ne s'appliquent pas, ni `ujust chalex-lact-profil` (NVIDIA
seulement). `ujust chalex-bench` vise la carte AMD tout seul, sans relevé de
température ni de fréquence. Optimiser la carte et émulation :
`docs/tuto-rx-550.md` (pas à pas).
Pour arrêter de la construire : retirer sa ligne dans la matrice de `build.yml`.

> **Signature** : l'image est signée avec cosign par GitHub Actions, et la
> console refuse toute image `ghcr.io/deafcatsteam/chalex` non signée par la
> clé `cosign.pub` du dépôt (`build_files/70-signature.sh`). Si un build
> échoue à l'étape de signature, `bootc upgrade` refuse la nouvelle image et la
> console reste sur l'ancienne. **Ne pas perdre `cosign.key`** : sans elle,
> plus de mise à jour possible sans éditer `/etc/containers/policy.json` à la main.

### 3. Secure Boot : enrôler la clé du pilote NVIDIA

Le noyau et le pilote NVIDIA de Bazzite (repris tels quels dans Chalex) sont
signés avec la clé de Universal Blue, pas avec celle de Microsoft. Le BIOS ne
la connaît pas : il faut l'enrôler une fois (MOK, *Machine Owner Key*).

- **Installation par l'ISO Chalex (A)** : l'installateur prépare déjà la
  demande d'enrôlement (script `secureboot-enroll-key` de l'ISO Bazzite).
  Rien à taper avant le premier redémarrage.
- **Bascule depuis Bazzite (B)**, ou si l'écran bleu n'est jamais apparu :
  ```bash
  ujust enroll-secure-boot-key
  ```

Au redémarrage suivant, un écran bleu (MOK) s'affiche, **clavier en QWERTY**,
et il n'attend que quelques secondes : *Enroll MOK* → *Continue* → *Yes* →
mot de passe `universalblue` → *Reboot*.
Secure Boot ne s'active dans le BIOS qu'une fois le CSM coupé, donc après
la vérification du GOP de la 970 (voir « Ordre de mise en place », étape 7,
et `docs/bios-msi-b250.md`). L'enrôlement fait maintenant reste valable.

> **Symptôme si la clé manque** : GRUB affiche `bad shim signature` puis
> `Failed to boot both default and fallback entries`. Deux sorties : couper
> Secure Boot dans le BIOS le temps de démarrer, puis lancer
> `ujust enroll-secure-boot-key` et refaire l'écran bleu ; ou laisser Secure
> Boot coupé (**optionnel**, moins sûr mais tout fonctionne).
> Constaté en VM le 2026-12-18 : libvirt (`virt-install --boot uefi`) active
> Secure Boot avec les clés Microsoft par défaut. Pour un test rapide en VM :
> `--boot uefi,firmware.feature0.name=secure-boot,firmware.feature0.enabled=no`.

## Au quotidien

| Action | Comment |
|---|---|
| Aller sur le bureau | Steam → Alimentation → Passer au bureau |
| Revenir au Game Mode | Menu KDE → Jeux → Retour au Game Mode |
| Mises à jour | Automatiques (service `uupd` de Bazzite), appliquées au redémarrage |
| Voir l'image en cours | `bootc status` |

Commandes `ujust` de Chalex (`ujust --list` pour tout voir) :

| Commande | Rôle |
|---|---|
| `ujust chalex-toggle-gamemode` | Démarrer sur le Game Mode ou sur le bureau (en utilisateur, pas en root) |
| `ujust chalex-toggle-mitigations` | Retirer/remettre les protections CPU Spectre/Meltdown — RISQUÉ |
| `ujust chalex-toggle-lact` | Activer/couper LACT (GPU) |
| `ujust chalex-lact-profil` | Profil LACT de la 970 (`defaut`, `phase2-oc`, `phase2-undervolt`, `statut`) — RISQUÉ |
| `ujust chalex-status` | État : image, CPU (cœurs, iGPU HD/UHD 630), mitigations, undervolt |
| `ujust chalex-bench` | Bench (`cpu`, `gpu` ou `tout`) avec étiquette d'étape, ex. `ujust chalex-bench gpu phase1-entretien` |
| `ujust chalex-compare` | Écarts en % : deux derniers bench, deux fichiers, ou `tous` (chaque bench face au premier) |
| `ujust chalex-undervolt-test` | Tester si l'undervolt CPU est possible |
| `ujust chalex-undervolt` | Undervolt par profil de CPU (`activer`, `desactiver`, `statut`) — RISQUÉ |
| `ujust chalex-homeassistant` | Extinction depuis Home Assistant (`activer`, `desactiver`, `statut`) |

## Retour arrière (rollback)

Chaque mise à jour garde la version précédente.

- **La console ne démarre plus** : dans le menu GRUB au démarrage, choisir
  l'entrée précédente. S'il ne s'affiche pas, maintenir Maj ou appuyer sur
  Échap au démarrage **[à vérifier]** (Fedora cache ce menu après un démarrage réussi).
- **Elle démarre mais quelque chose cloche** :
  ```bash
  bootc rollback
  ```
  ```bash
  systemctl reboot
  ```
- **Revenir à Bazzite d'origine** :
  ```bash
  bootc switch ghcr.io/ublue-os/bazzite-nvidia:stable
  ```
  ```bash
  systemctl reboot
  ```

Les dépannages propres à chaque fonction (écran noir en Game Mode, carte
graphique, LACT, etc.) sont dans les fichiers de `docs/`.

## Développement

- `build_files/build.sh` : point d'entrée, appelle les scripts numérotés.
- `system_files/` : fichiers copiés tels quels à la racine de l'image.
- `system_files_gamemode/` : fichiers du Game Mode, copiés par
  `20-gamemode.sh` seulement (rien ne reste si ce script est désactivé).
- `just lint` : vérifie le dépôt (actionlint, hadolint, shellcheck, yamllint)
  et lance les tests de `tests/`.
- Build local :
  ```bash
  podman build -t localhost/chalex:test .
  ```
- Tester un build local sur la console :
  `bootc switch --transport containers-storage localhost/chalex:test`
  (l'image doit être dans le stockage de root).

Reste du fonctionnement (workflows, ISO, machines virtuelles) : voir le
[README d'image-template](https://github.com/ublue-os/image-template).

### Mise en place de la signature (une fois)

1. Sur une machine de confiance :
   `COSIGN_PASSWORD="" cosign generate-key-pair` (hors du dépôt).
2. Secret GitHub `SIGNING_SECRET` = contenu de `cosign.key`
   (Settings → Secrets and variables → Actions).
3. Commiter `cosign.pub` à la racine. **Ne jamais commiter `cosign.key`.**

Sans ce secret, le build GitHub apparaît en échec à l'étape de signature :
l'image est quand même publiée (l'envoi vers GHCR passe avant), mais non signée.

## Licence et crédits

Apache-2.0. Plusieurs fichiers du Game Mode sont repris de Bazzite
(Apache-2.0, commit 98f2c15). L'origine est indiquée en tête de chaque fichier.

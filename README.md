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
| YouTube, Disney+, Plex… en Game Mode (rien dans l'image : `ujust get-media-app` de Bazzite) | — | `docs/tv.md` |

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
Ensuite, activer Secure Boot dans le BIOS (CSM coupé, voir `docs/bios-msi-b250.md`).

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

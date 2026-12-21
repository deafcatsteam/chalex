# Chalex — consignes pour Claude

Image bootc dérivée de Bazzite pour la console de salon « HTMC Prime » (nom du boîtier ;
le système s'appelle Chalex, image `ghcr.io/deafcatsteam/chalex`)
(Game Mode Steam, émulation, Secure Boot, mises à jour atomiques).
Pas un fork : une image dérivée construite avec `ublue-os/image-template`.

## Matériel cible

- CM MSI B250M PRO-VDH (B250 : pas d'OC CPU, RAM max 2400 MHz)
- Intel i7-7700 (Kaby Lake, iGPU HD 630)
- Zotac GTX 970 (Maxwell) : pilote NVIDIA **branche 580 obligatoire** (590+ ne gère plus Maxwell)
- 32 Go DDR4, sortie TV 4K, usage manette

## Règles du projet

- Vérifier sur les sources officielles (dépôts ublue-os, docs Bazzite, docs bootc)
  avant d'écrire du code. Ne jamais deviner un nom d'image, un tag ou un paquet.
- Information introuvable ou ambiguë : s'arrêter et demander.
- Commenter chaque choix dans les fichiers ; marquer clairement ce qui est
  **optionnel** ou **risqué**. Commentaires et docs en français.
- Une fonctionnalité = un fichier séparé, désactivable.
- Petits commits, un par étape. Lancer `just lint` avant chaque commit.
- Commandes destinées à l'utilisateur : il travaille en root, écrire sans `sudo`
  (exception : workflows GitHub Actions, où le runner n'est pas root).

## Skills ponytail

Les skills `ponytail*` (`.claude/skills/`, voir `PONYTAIL-UPSTREAM.md`) servent
surtout pour `/ponytail-review` et `/ponytail-audit`. En mode écriture, utiliser
le niveau `lite`. **Les règles du projet ci-dessus priment** sur ponytail, en
particulier : commenter chaque choix (pas seulement le « pourquoi » en une ligne).

## Faits vérifiés (2026-12-17)

- Base : `ghcr.io/ublue-os/bazzite-nvidia:stable`, seule image Bazzite en
  `nvidia-lts` (= negativo17 `fedora-nvidia-580`). Contient : pilote 580.196.11,
  noyau 6.18.68-ogc (LTS), Fedora 45, `terra-gamescope` 3.17.
- `bazzite-deck-nvidia` utilise `nvidia-open` (Turing+) : inutilisable sur GTX 970.
  Le Game Mode est donc porté dans ce dépôt depuis la couche deck de Bazzite.
- Le modeset NVIDIA est fourni par `modprobe.d` (`nvidia-drm modeset=1`) : aucun karg NVIDIA requis.
- Kargs : `/usr/lib/bootc/kargs.d/*.toml`. Retirer localement un karg fourni par
  kargs.d est un comportement indéfini (doc bootc) : `mitigations=off` passe donc
  par `rpm-ostree kargs` (toggle runtime), pas par kargs.d.
- Bazzite supprime gamemode et utilise tuned (`tuned-ppd`) + scx. zram est déjà
  configuré (zstd, min(RAM/2, 16 Go)).
- Gestionnaire de connexion de la base : `plasma-login-manager` (`plasmalogin.service`).
  Le Game Mode le retire et installe `sddm`, `gamescope-session-steam` et
  `steamos-manager-powerstation` (dépôt Terra, désactivé par défaut : activé le
  temps du dnf). `holo.conf` laisse steamos-manager piloter SDDM ; bascule via `steamosctl`.
- steamos-manager : prendre `steamos-manager-powerstation` (fork OGC, celui de
  Bazzite Deck), pas `steamos-manager` de Terra. Ce dernier n'a pas de module
  SELinux : le démon tourne en `init_t`, se voit refuser tracefs et plante.
  Constaté en VM (QEMU) le 2026-12-18 : le filet de sécurité du Game Mode
  restait figé. `platform.toml` doit avoir `[session] desktop = "plasma.desktop"`.
- Premier démarrage après installation : `bazzite-hardware-setup` ajoute
  `bluetooth.disable_ertm=1` puis redémarre (normal, derrière le logo Plymouth).
- `ujust` : le justfile Bazzite importe `/usr/share/ublue-os/just/60-custom.just`.
- `/root` est un lien vers `var/roothome` ; `/etc` est fusionné à 3 voies aux mises à jour.
- sshd de la base : `sshd_config.d/*.conf` lus en premier (première valeur lue
  gagne) ; par défaut `PasswordAuthentication yes`, `PermitRootLogin prohibit-password`.
- `bootc container lint` sain = « Checks passed: 14 ».
- Signature : `build.yml` pousse sur GHCR **avant** de signer (sans `SIGNING_SECRET`,
  image publiée non signée, job en échec). La console vérifie la signature via
  `70-signature.sh` (entrée `sigstoreSigned` dans `policy.json`, modèle de l'entrée
  `ghcr.io/ublue-os` de Bazzite). bootc applique `policy.json` même sans
  `--enforce-container-sigpolicy` (code ostree-ext : `ContainerPolicyAllowInsecure`).
  Testé avec skopeo : image signée (build a1121ad) acceptée, image non signée
  ou mauvaise clé refusées.
- ISO : bootc-image-builder refuse les dérivées de Bazzite (« bazzite-45 »
  inconnu). `build-disk.yml` reprend `installer/` de ublue-os/bazzite (commit
  épinglé) + titanoboa. Build CI réussi (run 50195424741, ISO ~8,8 Go, image
  installée : `ghcr.io/deafcatsteam/chalex:latest`). Recettes ISO du modèle
  (`iso.toml`, `just build-iso`) supprimées : elles ne marchaient pas.
- Test ISO complet (2026-12-18, image 4477aff) : installation par l'ISO puis
  démarrage en VM KVM (libvirt, Ubuntu) OK. Bureau Plasma, `steamos-manager`
  actif, filet de sécurité Game Mode → bureau validé (`short_session_recover`
  → `steamosctl switch-to-desktop-mode`), `rpm-ostree status` sur
  `ostree-image-signed:docker://ghcr.io/deafcatsteam/chalex:latest`. Seules
  unités en échec : `nvidia-cdi-refresh` (normal sans carte NVIDIA).
- Installation produite par l'ISO : Btrfs (sous-volumes root/home/var), `/boot`
  en ext4, ESP en vfat, menu GRUB masqué (timeout 0). Anaconda recopie les
  kargs du live dans le système installé. L'ISO met en file l'enrôlement MOK
  (`mokutil --import /usr/share/ublue-os/sb_pubkey.der`, mot de passe `universalblue`).
- Secure Boot : noyau signé Universal Blue. Sans MOK enrôlée, GRUB affiche
  « bad shim signature ». libvirt active Secure Boot (clés Microsoft) avec
  `--boot uefi` : couper via `firmware.feature0.name=secure-boot,firmware.feature0.enabled=no`.
- Émulation QEMU sans KVM (TCG) inutilisable pour tester l'installé : udev met
  plus de 90 s à voir les disques → mode urgence (root verrouillé : écran figé).
  Le déploiement bootc par Anaconda y prend ~3 h. Tester en KVM.
- Nom réseau : `DEFAULT_HOSTNAME` d'os-release (repli systemd, Anaconda
  n'écrit pas `/etc/hostname`) ; Chalex le passe à `chalex`.
- Passage prévu à l'i7-9700 (mod Coffee Lake, `docs/cpu-coffee-lake-mod.md`).
  Rien dans l'image ne doit figer le modèle de CPU : `chalex-cpu-id` (nom court
  lu dans /proc/cpuinfo) nomme les bench et choisit le profil d'undervolt ;
  un profil d'un autre CPU est refusé au démarrage (drop-in ExecStartPre).
  CoffeeTime sur BIOS MSI : 8 threads max (fil Win-Raid). i7-9700 sur
  B250M PRO-VDH : aucun résultat publié trouvé (2026-12-18).
- Bench GPU : vkmark (dépôt Fedora, `41-gpu-bench.sh`) en `--winsys headless`
  (hors écran, sans vsync), carte choisie par UUID Vulkan (vendeur 0x10de).
  Testé dans l'image avec llvmpipe, pas encore sur la 970.
- LACT 0.10.1 : identifiant de carte = `PCI_ID-PCI_SUBSYS_ID-PCI_SLOT_NAME`
  du `uevent` (code `GpuController::build_id`) ; profils dans `profiles:`,
  choix par `current_profile` (LACT relit le fichier). TechPowerUp (nvflash,
  BIOS Tweaker, base VBIOS) refuse les accès automatisés : rien vérifié là.
- nvdriver (pilote noyau NVIDIA libre en Rust, `github.com/nvdriver/nvdriver`,
  ex-QuixiAI) : matrice du README au 2026-12-19, GTX 900 = cœur 50 %, CUDA
  25 %, graphique et affichage non commencés. Phase 5 du tuto 970, hors image.
- Échéance 580 (sources secondaires, page NVIDIA injoignable) : sécurité seule
  depuis le 2026-08-04, fin mi-2028 ; noyau 6.18 LTS jusqu'à fin 2028 ;
  Bazzite `nvidia-lts` sans date de fin.
- Ubuntu 26.04 (runner CI) utilise uutils coreutils : `join -t=` n'y sort
  rien. Préférer awk dans les scripts testés en CI.
- Mises à jour des actions GitHub : Renovate (`.github/renovate.json5`), pas Dependabot.
- CI : `build.yml` vérifie la signature de l'image de base avec
  `.github/bazzite-cosign.pub` (copie de `cosign.pub` de ublue-os/bazzite,
  clé qui signe leurs images). Testé le 2026-12-19 : bazzite-nvidia:stable OK.
- Variante `chalex-amd` (2026-12-19, OPTIONNELLE, temporaire) : Optiplex 7050
  (i7-7700 + RX 550). Base `ghcr.io/ublue-os/bazzite` (build.py :
  Kinoite, `install_nvidia` False), ÉPINGLÉE à `stable-45.20261117.1`. Matrice dans `build.yml`, `ARG BASE_IMAGE`
  dans le Containerfile ; `build.sh` pose `CHALEX_NVIDIA` (module
  `extra/nvidia/nvidia.ko*` présent ou non). `policy.json` couvre les deux dépôts.
- Polaris (RX 550) : affichage corrompu en Game Mode depuis Bazzite 45.20261123
  (ublue-os/bazzite#6429, ouvert au 2026-12-21). Bases rpm comparées : seul gros
  changement graphique, Mesa 26.2.7 -> 26.3.1 (gamescope identique) ; Mesa 26.3.0
  active les modifiers DRM sur GFX6-8. Déduction, non confirmée par Mesa.
  `42-gpu-amd-mesa.sh` fait échouer le build AMD si Mesa >= 26.3.
- Mesa des Flatpak (freedesktop-sdk, lu le 2026-12-21) : branche 25.08 = 26.2.8
  (RetroDECK, runtime KDE 6.11), 26.08 = 26.3.2 depuis le 2026-12-15. L'épinglage
  de l'image n'y change rien. Tuto carte + émulation : `docs/tuto-rx-550.md`.

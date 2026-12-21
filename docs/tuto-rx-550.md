# Tuto : optimiser la RX 550, et l'émulation dessus

Pour la variante `chalex-amd` : Optiplex 7050, i7-7700, RX 550 low profile.
À faire **après** une installation qui marche (Game Mode et un jeu testés),
une phase à la fois : sinon, en cas de souci, impossible de savoir d'où il vient.

Légende :
- **[vérifié]** = lu sur une source citée ou contrôlé dans l'image Chalex ;
- **[à vérifier]** = estimation ou connaissance générale, pas testée sur ta
  carte. Rien ici n'a encore tourné sur une vraie RX 550.

| Phase | Risque | Gain attendu (indicatif, **[à vérifier]**) |
|---|---|---|
| 0. Identifier et mesurer | nul | point de comparaison |
| 1. Résolution, FSR, limite d'images | nul | **le plus gros gain** |
| 2. Overclocking de la VRAM — OPTIONNEL, RISQUÉ | faible, réversible | quelques % |
| 3. Undervolt du GPU — OPTIONNEL, RISQUÉ | faible, réversible | moins de chauffe, fréquence mieux tenue |
| 4. Émulation | nul | voir le tableau |

Commandes : Konsole sur le bureau KDE, avec **ton compte normal** sauf « en root ».

---

## Phase 0 — Identifier la carte et mesurer

- [ ] **0.1** Carte, pilote et version de Mesa :
  ```bash
  ujust chalex-status
  ```
  Attendu : `pilote amdgpu, Mesa 26.2.x`. Si c'est **26.3 ou plus**, s'arrêter
  là : affichage corrompu possible en Game Mode (voir « Dépannage »).
- [ ] **0.2** Quantité de VRAM, en octets (2 Go ≈ 2147483648, 4 Go ≈ 4294967296) :
  ```bash
  cat /sys/class/drm/card*/device/mem_info_vram_total
  ```
  La noter : avec 2 Go, rester en textures basses et en résolution d'origine
  dans les émulateurs lourds.
- [ ] **0.3** Bench de référence, Steam et jeux fermés :
  ```bash
  ujust chalex-bench gpu rx550-origine
  ```
  Score vkmark seulement : le relevé de température et de fréquence du bench
  n'existe que pour NVIDIA.
- [ ] **0.4** Température et fréquence pendant un jeu : overlay Performances de
  Steam en Game Mode, ou `nvtop` sur le bureau (déjà dans l'image **[vérifié]**).

## Phase 1 — Résolution, FSR et limite d'images (sans risque)

La TV est en 4K, la carte n'en est pas capable en jeu. Le jeu est calculé
plus petit, puis gamescope l'agrandit.

- [ ] **1.1** Steam → le jeu → Propriétés → Général → *Résolution du jeu* :
  **1280x720**, puis 1600x900 si ça tient. Indispensable aussi pour les
  émulateurs : sans ça, ils peuvent sortir en 4K.
- [ ] **1.2** Menu rapide (bouton « … ») → Performances → *Filtre de mise à
  l'échelle* : **FSR**, netteté moyenne. Pour les jeux rétro en pixels :
  *Entier* ou *Pixel*.
- [ ] **1.3** Même menu, *Limite d'images* : **30** ou **40**. Une cadence
  régulière est plus agréable qu'un 45–60 qui saute, et la carte chauffe moins.
- [ ] **1.4** Dans les jeux, baisser d'abord : ombres, occlusion ambiante,
  anticrénelage. Textures selon la VRAM (0.2).

## Phase 2 — Overclocking de la VRAM — OPTIONNEL, RISQUÉ

**[vérifié]** (doc LACT, `Hardware-Support.md` et `Overclocking-(AMD).md`) :
sur RX 400/500, fréquences, tension et limite de puissance se règlent, après
avoir débloqué l'« overdrive » du pilote. Rien n'est écrit dans la carte.

- [ ] **2.1** Débloquer l'overdrive (demande le mot de passe administrateur) :
  ```bash
  rpm-ostree kargs --append-if-missing=$(printf 'amdgpu.ppfeaturemask=0x%x' "$(($(cat /sys/module/amdgpu/parameters/ppfeaturemask) | 0x4000))")
  ```
  ```bash
  systemctl reboot
  ```
- [ ] **2.2** Allumer LACT, puis ouvrir son appli :
  ```bash
  ujust chalex-toggle-lact
  ```
  - Ne pas copier `/etc/lact/config.yaml.exemple` ni utiliser
    `ujust chalex-lact-profil` : ils sont faits pour la GTX 970.
  - **Ne pas toucher à la courbe du ventilateur [vérifié]** : sur Polaris,
    revenir en automatique dérègle le ventilateur (bug du pilote signalé par LACT).
- [ ] **2.3** Noter les valeurs d'origine (capture d'écran de l'onglet OC).
- [ ] **2.4** Monter la fréquence **VRAM** max de **25 MHz** à la fois
  **[à vérifier]**. À chaque palier : 15 min de jeu, puis
  ```bash
  ujust chalex-bench gpu rx550-vram25
  ```
  ```bash
  ujust chalex-compare tous
  ```
  (remplacer 25 par le palier). S'arrêter au premier artefact (points, carrés,
  écran noir) **ou si le score n'augmente plus**, et redescendre de 50 MHz.
- Certaines RX 550 low profile ont des limites bloquées par leur VBIOS : si
  LACT ne propose aucune marge, passer à la phase 3.

## Phase 3 — Undervolt du GPU — OPTIONNEL, RISQUÉ

Moins de tension = moins de chaleur, donc une fréquence mieux tenue avec un
petit ventilateur.

- [ ] **3.1** Dans LACT, baisser la tension GPU max de **10 mV** à la fois
  **[à vérifier]**, sans changer la fréquence. 30 min de jeu entre deux paliers.
- [ ] **3.2** Au premier plantage : revenir 20 mV au-dessus.
- [ ] **3.3** Dernier bench, étiquette `rx550-final`, et noter les valeurs.

**Tout annuler** (rendre la carte à ses réglages d'origine) :
```bash
ujust chalex-toggle-lact
```
```bash
systemctl reboot
```

**La carte plante au démarrage** : dans GRUB, touche `e`, ajouter `lact-reset`
à la fin de la ligne `linux` **[vérifié, doc LACT]**.

**Pas de flash du VBIOS** : le gain ne vaut pas le risque sur une machine temporaire.

---

## Phase 4 — Émulation

Installation et mise en route de RetroDECK : `docs/emulation.md`.

### Ce qui devrait tourner

Estimations **[à vérifier]**, sauf la ligne PS2. « 1x » = résolution
d'origine de la console.

| Consoles | Émulateur (dans RetroDECK) | Avec i7-7700 + RX 550 | Réglage de départ |
|---|---|---|---|
| NES, SNES, Mega Drive, GBA, arcade 2D | RetroArch, MAME | facile | shaders légers |
| PS1, N64, Dreamcast, DS, PSP | DuckStation, RetroArch, melonDS, PPSSPP | facile | 2x à 4x |
| GameCube, Wii | Dolphin | bien | Vulkan, 2x, puis 1x si besoin |
| 3DS | Azahar | bien | 2x |
| PS2 | PCSX2 | bien pour la plupart, à baisser sur les jeux lourds | Vulkan, 1x à 2x |
| Wii U | Cemu | jeux légers ; gros jeux vers 30 images/s ou moins | Vulkan, 720p |
| Xbox | xemu | variable selon le jeu | 1x |
| PS3 | RPCS3 | quelques jeux légers ou 2D seulement | Vulkan, 720p, pas plus |

- **PS2 [vérifié]** ([PCSX2, configuration requise](https://pcsx2.net/docs/setup/requirements/)) :
  - CPU : le niveau « modéré » cite l'i7-4790, le niveau « lourd »
    l'i7-8700K. L'i7-7700 est entre les deux.
  - GPU : le niveau « modéré » cite la RX 570 et 4 Go de VRAM. La RX 550 est
    en dessous, d'où 1x à 2x.
- Du plus léger au plus lourd pour la **carte** : baisser la résolution interne.
  Si ça rame encore à 1x, c'est le **CPU** : l'overclocking de la carte n'y fera rien.

### Réglages communs

- [ ] **4.1** Moteur graphique : **Vulkan** partout où il est proposé.
- [ ] **4.2** Résolution du raccourci Steam sur **1920x1080** au plus (1.1).
- [ ] **4.3** Saccades au premier passage d'une zone : compilation des shaders,
  normal, ça disparaît ensuite. Dans Dolphin : *Ubershaders hybrides* ; dans
  Cemu : compilation asynchrone.
- [ ] **4.4** Formats compressés, sans perte de vitesse notable : CHD (PS1,
  PS2, Dreamcast), RVZ (GameCube, Wii).
- [ ] **4.5** Tester sur le bureau d'abord, puis en Game Mode : un bug présent
  seulement en Game Mode vient de l'affichage, pas de l'émulateur.
- BIOS et jeux : à extraire de tes propres consoles et disques. Aucun n'est
  fourni par RetroDECK ni par Chalex.

### Passer par RetroDECK, pas par des Flatpak séparés

Chaque Flatpak embarque **son propre Mesa**, indépendant de celui de l'image.
**[vérifié]** le 2026-12-21 dans freedesktop-sdk et le manifeste de RetroDECK :

| Base Flatpak | Mesa | Qui |
|---|---|---|
| 25.08 | 26.2.8 | RetroDECK |
| 26.08 | **26.3.2** depuis le 2026-12-15 | Flatpak récents, dont Cemu séparé |

Mesa 26.3 est le suspect du bug Polaris. Épingler l'image protège gamescope,
mais pas forcément un émulateur qui apporte Mesa 26.3 : personne ne l'a testé.
RetroDECK reste donc le choix le plus sûr pour l'instant.

## Dépannage

**Image découpée en blocs décalés en Game Mode** (bug Polaris,
[ublue-os/bazzite#6429](https://github.com/ublue-os/bazzite/issues/6429)) :
1. Même jeu sur le bureau : si l'image y est propre, c'est bien ce bug.
2. Mesa de l'image : `ujust chalex-status` doit dire 26.2.x.
3. Mesa des Flatpak :
   ```bash
   flatpak list --columns=application,branch,version | grep GL.default
   ```
   Un émulateur sur la branche 26.08 est suspect : prendre celui de RetroDECK.
4. En attendant, jouer depuis le bureau KDE.

# Tuto : optimiser la GTX 970, phase par phase

Liste à cocher, dans l'ordre. Chaque phase se termine par un bench GPU, puis
une comparaison avec toutes les phases d'avant. Détail des outils (sauvegarde,
GOP, nvflash, secours) : `docs/gpu-970.md` (abrégé **[970 §N]**).

Légende :
- **[vérifié]** = lu sur une source citée ou testé dans l'image Chalex ;
- **[à vérifier]** = non confirmé pour ta carte (Zotac), ou source illisible
  d'ici. TechPowerUp, qui distribue nvflash et Maxwell II BIOS Tweaker,
  refuse les accès automatisés : options et versions de ces outils non vérifiées.

| Phase | Coût | Risque | Gain attendu (indicatif) |
|---|---|---|---|
| 0. Préparation | 0 € | nul | filet de sécurité |
| 1. Entretien | ~15 € | nul | −5 à 15 °C, moins de bruit |
| 2. OC / undervolt (LACT) | 0 € | faible (réversible) | +10–15 % |
| 3. VBIOS modifiée + GOP | 0 € | moyen (flash) | +3–5 %, démarrage UEFI pur |
| 4. Mod 8 Go | 40–70 € + outillage | **élevé** | jusqu'à +40 % dans les jeux limités par la VRAM |

Les gains sont ceux du plan d'origine : **[à vérifier]**, c'est le bench qui
tranche. Où taper les commandes : 🎮 console (Konsole sur le bureau de Chalex,
en utilisateur sauf « en root ») ; 🪟 Windows (outils de VBIOS).

### Le bench GPU en deux commandes

Après chaque phase, depuis le bureau, Steam et jeux fermés :

```bash
ujust chalex-bench gpu phaseN-nom
```
```bash
ujust chalex-compare tous
```

- `chalex-bench gpu` lance vkmark (Vulkan, hors écran, 1920x1080) sur la
  970, même si l'iGPU est activé.
- Il note le score, la température max, la fréquence tenue en charge, la
  conso max, la version de VBIOS, la limite de puissance et l'état de LACT.
  Le tout est enregistré dans `~/.local/share/chalex/bench/`.
- `chalex-compare tous` compare chaque bench au premier (phase 0), en %.
- **[vérifié]** testé dans l'image avec un rendu logiciel. Pas encore avec
  la 970.

---

## Phase 0 — Préparation (0 €)

- [ ] **0.1** 🎮 Référence d'origine :
  ```bash
  ujust chalex-bench gpu phase0-origine
  ```
  ```bash
  ujust chalex-status
  ```
  Noter la VBIOS et la VRAM (`4096 MiB`).
- [ ] **0.2** iGPU HD 630 comme **sortie de secours** : TV sur une sortie de
  la carte mère, à connaître avant de flasher. **[970 §5]**
  - Le plan d'origine dit d'activer « Integrated Graphics Multi-Monitor »
    dans le BIOS.
  - Chalex conseille de le laisser **coupé** en temps normal : le Game Mode
    pourrait choisir l'iGPU (`docs/bios-msi-b250.md`, `docs/gamemode.md`).
  - Le basculer pendant les phases 3 et 4 seulement, puis le recouper.
- [ ] **0.3** Sauvegarder la VBIOS, **deux méthodes** :
  - Chalex, sans outil externe **[vérifié]** **[970 §1]** :
    ```bash
    lspci -D -d 10de: | grep -i vga
    ```
    puis, en root, dans `/sys/bus/pci/devices/<adresse>` :
    ```bash
    echo 1 > rom; cat rom > /root/970-origine.rom; echo 0 > rom
    ```
  - nvflash **[à vérifier]** **[970 §3]** : `nvflash --save 970-origine-nvflash.rom`.
  - Vérifier les deux :
    ```bash
    /usr/libexec/chalex-vbios-gop /root/970-origine.rom
    ```
  - Garder **deux copies** hors de la console (NAS + clé USB).
- [ ] **0.4** 🪟 Ouvrir la ROM dans **Maxwell II BIOS Tweaker** **[à vérifier]**
  et noter :
  - **GOP UEFI** : présent ou non, et sa version. `chalex-vbios-gop` le dit
    aussi.
  - **Table des straps mémoire** : un profil 8 Go en **entrée 7** ?
    - Condition de la phase 4.
    - D'après le mod publié (une ASUS Strix), les VBIOS de GTX 970 sorties
      après 2015 l'auraient déjà. **[à vérifier sur ta Zotac]**

## Phase 1 — Entretien (~10–15 €)

- [ ] **1.1** Pâte thermique neuve (Arctic MX-4/MX-6 ou équivalent).
- [ ] **1.2** Pads VRAM et VRM :
  - **mesurer l'épaisseur des anciens avant de commander** (pied à coulisse) ;
  - un pad trop épais décolle le radiateur du GPU.
- [ ] **1.3** Dépoussiérer, vérifier le jeu des ventilateurs (axe qui bouge =
  ventilateur à changer).
- [ ] **1.4** 🎮 Test en jeu, 20 min. Avant de lancer le jeu, enregistrer
  température, fréquence et conso toutes les 5 s, puis arrêter avec Ctrl+C
  après le jeu :
  ```bash
  nvidia-smi --query-gpu=timestamp,temperature.gpu,clocks.gr,power.draw --format=csv -l 5 > ~/phase1-jeu.csv
  ```
- [ ] **1.5** 🎮 Bench :
  ```bash
  ujust chalex-bench gpu phase1-entretien
  ```
  ```bash
  ujust chalex-compare tous
  ```
  Attendu : `gpu-temp-max-c` en baisse, `gpu-freq-tenue-mhz` égal ou en hausse.

## Phase 2 — OC et undervolt logiciel avec LACT (0 €)

Rien n'est écrit dans la carte : tout s'annule en coupant LACT.

- [ ] **2.1** 🎮 (en root) Activer le profil d'OC (décalages à 0 au départ) :
  ```bash
  ujust chalex-lact-profil phase2-oc
  ```
  - Crée `/etc/lact/config.yaml` et y met l'identifiant de la 970.
  - Active le service LACT.
- [ ] **2.2** Monter par paliers, dans l'appli LACT (bureau KDE) ou dans
  `/etc/lact/config.yaml` (profil `phase2-oc`) :
  - **GPU** : +25 MHz par palier (cible indicative +150 à +200) ;
  - **VRAM** : +100 par palier (cible indicative +400).
    **[à vérifier]** Sous Linux, le décalage mémoire NVIDIA peut être compté
    en débit effectif (le double de la valeur Windows). Comparer avec la
    fréquence affichée par LACT.
  - Entre deux paliers : **30 min de jeu** sans artefact ni plantage, puis :
    ```bash
    ujust chalex-bench gpu phase2-gpu150-mem400
    ```
    (remplacer les nombres par le palier testé).
  - Instable : revenir au palier précédent.
- [ ] **2.3** Undervolt (profil `phase2-undervolt`, en root) :
  ```bash
  ujust chalex-lact-profil phase2-undervolt
  ```
  - Sur NVIDIA, la tension ne se règle pas directement sous Linux
    **[à vérifier pour Maxwell]**.
  - Méthode : plafonner la fréquence (`max_core_clock`, avec
    `min_core_clock`) au palier stable, et garder un décalage. La carte
    atteint alors ce plafond à une tension plus basse.
  - Valeurs à mettre dans le profil (exemple commenté dans
    `/etc/lact/config.yaml`).
  - Même validation : 30 min de jeu, puis
    `ujust chalex-bench gpu phase2-undervolt`.
- [ ] **2.4** 🎮 Comparer, et **noter les valeurs stables retenues**
  (fréquences, décalages, limite de puissance) : elles servent à la phase 3.
  ```bash
  ujust chalex-compare tous
  ```
- [ ] **Secours** : la carte plante au démarrage à cause d'un réglage LACT →
  dans GRUB, touche `e`, ajouter `lact-reset` à la ligne `linux`. **[970 §5]**

## Phase 3 — VBIOS modifiée et GOP (0 €) — RISQUÉ

But : les réglages de la phase 2 deviennent ceux de la carte, sans LACT, et le
GOP UEFI permet de couper le CSM (Secure Boot, écran de boot Chalex).

- [ ] **3.1** 🪟 Dans Maxwell II BIOS Tweaker **[à vérifier]**, sur une
  **copie** de `970-origine.rom`, reporter les valeurs stables de la phase 2 :
  - table de boost et tensions ;
  - **power limit** : le plan vise 180–200 W au maximum. **[à vérifier]** :
    - ce que permettent les connecteurs d'alimentation de ta Zotac (à lire
      sur la carte) ;
    - la marge de l'alimentation de la console ;
    - la tenue des VRM après la phase 1.
  - courbe des ventilateurs.
- [ ] **3.2** 🪟 GOP : injecter ou mettre à jour avec **GOPupd**, sur **la
  même ROM** (Maxwell 2 / GM2xx). **[970 §4]**
- [ ] **3.3** 🎮 Vérifier le fichier avant de flasher. Il doit afficher
  `UEFI GOP` :
  ```bash
  /usr/libexec/chalex-vbios-gop 970-mod.rom
  ```
- [ ] **3.4** iGPU de secours prêt (0.2). Un **seul** flash, avec nvflash :
  - commande du plan : `nvflash --overridesub -6 970-mod.rom` ;
  - **[à vérifier]** :
    - lire `nvflash --help` de **ta** version d'abord ;
    - `-6` sert habituellement à accepter un ID de carte différent ;
    - le pilote NVIDIA doit souvent être arrêté pour flasher sous Linux.
    **[970 §3]**
- [ ] **3.5** Redémarrer, puis vérifier (VBIOS changée, VRAM 4096 MiB) :
  ```bash
  ujust chalex-status
  ```
- [ ] **3.6** BIOS carte mère : couper le CSM (« Windows 10 WHQL Support » chez
  MSI), puis réactiver Secure Boot (`docs/bios-msi-b250.md`). La clé MOK n'est
  pas touchée par un flash de la carte graphique.
- [ ] **3.7** 🎮 (en root) Couper LACT : les réglages sont maintenant dans la
  carte. Puis bench et comparaison :
  ```bash
  ujust chalex-toggle-lact
  ```
  ```bash
  ujust chalex-bench gpu phase3-vbios
  ```
  ```bash
  ujust chalex-compare tous
  ```
- [ ] **Écran noir** : TV sur l'iGPU (0.2), reflasher `970-origine.rom` avec
  nvflash. **[970 §5]**

## Phase 4 — Mod 8 Go (optionnelle, ~40–70 € + outillage) — RISQUE ÉLEVÉ

**STOP** si la phase 0.4 n'a pas trouvé le profil 8 Go dans la VBIOS.

Ce qui est publié (un seul mod, sur une **ASUS Strix** GTX 970, déc. 2026,
relayé par la presse ; **[à vérifier]** sur le message d'origine) :
- huit puces 512 Mo remplacées par huit **Samsung K4G80325FC-HC25** (8 Gb =
  1 Go chacune) ;
- résistance de strap d'environ **45 kΩ** (deux 22 kΩ en série) pour
  sélectionner l'entrée 7 ;
- VBIOS d'origine gardée, sans flash ;
- le découpage de la 970 reste : environ **7 Go rapides + 1 Go lent**. On
  gagne de la capacité, pas de la vitesse.

Sources : [VideoCardz](https://videocardz.com/newz/modder-upgrades-the-infamous-geforce-gtx-970-to-8gb-with-the-help-of-a-clothes-iron),
[HotHardware](https://hothardware.com/news/geforce-gtx-970-8gb-clothes-iron-mod).

- [ ] **4.1** S'entraîner sur une **carte morte** (5–10 € d'occasion) :
  dessoudage et ressoudage de puces BGA.
- [ ] **4.2** Commander 8 × K4G80325FC-HC25 chez un vendeur sérieux. Méfiance :
  puces de récupération ou refaites.
- [ ] **4.3** Outillage :
  - station à air chaud, flux, tresse à dessouder ;
  - préchauffage de la carte (plaque chauffante, ou fer à repasser vers
    120 °C comme dans le mod publié).
- [ ] **4.4** Résistance de strap sur **ta Zotac** : **[à vérifier]**.
  - Son emplacement n'est documenté que pour la Strix.
  - Comparer les deux schémas et **mesurer** avant de souder.
- [ ] **4.5** Après le mod, la VRAM doit afficher `8192 MiB` :
  ```bash
  ujust chalex-status
  ```
- [ ] **4.6** Test mémoire **[à vérifier]** :
  - le mod publié a utilisé les outils NVIDIA MODS/MATS ;
  - sous Linux, un test de VRAM Vulkan (ex. memtest_vulkan) ou gpu-burn ;
  - **aucun des deux n'est dans l'image** : à installer à part ;
  - puis une longue session de jeu gourmand en VRAM.
- [ ] **4.7** 🎮 Bench :
  ```bash
  ujust chalex-bench gpu phase4-8go
  ```
  ```bash
  ujust chalex-compare tous
  ```
  - Le score vkmark bouge peu : il ne sature pas 4 Go.
  - Le gain se voit dans les jeux limités par la VRAM (textures hautes, 4K).

## Phase 5 (plus tard) — nvdriver

**nvdriver** (`nvidia_rs.ko`) : pilote noyau NVIDIA libre écrit en Rust, qui
remplace seulement le module noyau et garde les bibliothèques NVIDIA
d'origine (`nvidia-smi`, Vulkan, NVENC…). Dépôt :
<https://github.com/nvdriver/nvdriver> (anciennement QuixiAI/nvdriver).
Intérêt pour la 970 : la **durée de vie**, quand la branche 580 ne compilera
plus avec les noyaux récents. Pas la vitesse.

**Échéance (recherche du 19/12/2026, page NVIDIA officielle non lisible
d'ici : à vérifier)** :

| Quoi | Jusqu'à | Source |
|---|---|---|
| Pilote 580 : correctifs de sécurité seulement (support actif fini le 04/08/2026) | mi-2028 (août selon endoflife.date, juin selon le wiki Debian) | <https://endoflife.date/nvidia>, <https://wiki.debian.org/NvidiaGraphicsDrivers> |
| Noyau 6.18 LTS (celui de l'image `nvidia-lts`) | fin 2028 (prolongé en 02/2026) | <https://endoflife.date/linux-kernel> |
| Image Bazzite `nvidia-lts` | « aussi longtemps que possible », pas de date | annonce Bazzite Deck 44 (forum Universal Blue) |

En clair : rien ne presse avant **mi-2028**. Après, la console garde une
image figée (plus de mises à jour) ou passe à nvdriver s'il est prêt.

État pour la GTX 900, d'après la « GPU Support Matrix » du README (lu le
19/12/2026, à revérifier avant de commencer) :

| Partie | État |
|---|---|
| Cœur (chargement, `nvidia-smi`) | 50 % : mise en route communautaire en cours sur GM204 / GTX 970 (#615, #617) |
| CUDA | 25 % : câblé, pas testé sur la puce |
| Graphique (Vulkan/OpenGL) | pas commencé |
| Affichage (HDMI/DP) | pas commencé |

Donc **pas d'image ni de jeu sur la 970 avec nvdriver aujourd'hui**. Le seul
matériel validé à fond reste la Tesla V100.

- [ ] Relire la matrice du README ; ne rien tester tant que Graphique et
      Affichage sont vides.
- [ ] 💻 Test sur un **SSD Debian à part**, écran sur l'iGPU, jamais sur la
      console. Suivre `docs/INSTALL.md` et `docs/GPU_BRINGUP_GUIDE.md` du dépôt.
- [ ] Ordre de vérification : module chargé → `nvidia-smi` → NVENC → Vulkan
      (vkmark) → affichage sur la 970 → un jeu.
- [ ] Comparer au pilote 580 avec le même bench (`vkmark --winsys headless`,
      comme `chalex-bench gpu`).
- [ ] Si tu es parmi les premiers sur 970, un rapport sur leur GitHub aide le
      projet.

**Ne concerne pas Chalex** tant que tout n'est pas validé : rien n'est
préparé dans l'image. Ensuite seulement, une image bootc qui intègre le
module (à concevoir, signature MOK comprise).

## Revenir en arrière

| Situation | Retour |
|---|---|
| Réglage LACT instable | `ujust chalex-lact-profil defaut` (ventilateurs seuls) ou `ujust chalex-toggle-lact` (coupe LACT) ; au démarrage : karg `lact-reset` |
| VBIOS modifiée instable | reflasher `970-origine.rom` (nvflash), écran sur l'iGPU si besoin **[970 §5]** |
| CSM coupé, écran noir | TV sur l'iGPU, remettre « Windows 10 WHQL Support » sur Disabled |
| Mod 8 Go raté | pas de retour simple : remettre les puces d'origine ou une autre carte |

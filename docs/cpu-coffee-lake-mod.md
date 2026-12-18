# Passage à l'i7-9700 sur la B250M PRO-VDH (mod Coffee Lake)

> Version liste à cocher, dans l'ordre : **`docs/tuto-i7-9700.md`**.
> Ce fichier-ci donne le détail et les sources de chaque étape.

**RISQUÉ, non officiel, non testé sur cette console.** Intel ne prend pas en
charge les CPU Coffee Lake (8e/9e gén.) sur les chipsets 100/200 comme le B250.
Le mod passe par un BIOS modifié (outil CoffeeTime), parfois une modification
des broches du CPU (« pin mod »), et un programmeur SPI CH341A en secours.
Mauvais flash = carte qui ne démarre plus tant qu'on n'a pas reflashé au CH341A.

Légende :
- **[vérifié]** = lu sur la source citée ou testé dans l'image Chalex ;
- **[à vérifier]** = dépend des retours de la communauté, ou non confirmé pour
  cette carte précise. À lire sur le fil Win-Raid avant d'agir.

## 0. Ce que l'on sait (et ce que l'on ne sait pas)

| Point | État |
|---|---|
| i7-9700 (SRG13) sur **cette** carte (MSI B250M PRO-VDH) | **[à vérifier]** Un seul fil trouvé (Win-Raid, déc. 2020, CoffeeTime 0.92 + pin mod) : demande de relecture, **aucun résultat publié**. |
| Cartes proches | **[à vérifier]** Un i7-9700K signalé fonctionnel sur MSI B250M Mortar (CoffeeTime + CH341A) ; un i7-9700 signalé en échec sur ASRock B250M HDV. Retours de forum, non vérifiables. |
| Nombre de threads sur BIOS MSI | **[vérifié, fil CoffeeTime]** « MSI board bios can support up 8 threads ». L'i7-9700 est un 8 cœurs / 8 threads : dans la limite. Un i7-9700K/F aussi ; un i9 (16 threads) non. |
| Pin mod pour l'i7-9700 | **[à vérifier]** Dépend du *stepping* du CPU. Le fil CoffeeTime donne une image (CFLMOD.jpg) qui n'a pas pu être lue d'ici. **Ne rien isoler ni ponter sans ce tableau.** |
| Version ME, microcode à garder | **[à vérifier]** CoffeeTime rétrograde le ME (11.7.0.1229/1261) et remplace le microcode. Garder ou non celui du Kaby Lake : voir le fil. |
| iGPU | **[vérifié, fil CoffeeTime]** CoffeeTime met à jour le GOP Intel et le VBT. Sans eux, l'UHD 630 n'affiche rien en UEFI. Chalex utilise la GTX 970, l'iGPU reste coupé. |

Sources :
- [Outil CoffeeTime (revlaay, Win-Raid)](https://winraid.level1techs.com/t/tool-easy-automated-mod-tool-for-coffee-lake-bios/32795) : premier message, version, téléchargement, limites.
- [i7-9700 SRG13 sur MSI PRO B250-VDH (Win-Raid)](https://winraid.level1techs.com/t/request-review-coffeetime-i7-9700-srg13-on-msi-pro-b250-vdh/36136)
- [Guide Coffee Lake sur cartes Skylake/Kaby Lake (Win-Raid)](https://winraid.level1techs.com/t/guide-coffeelake-cpus-on-skylake-kabylake-mbs/32344)
- [BIOS déjà modifié pour MSI B250M PRO-**VH** (Win-Raid, 2026)](https://winraid.level1techs.com/t/offer-msi-b250m-pro-vh/115760) : autre carte (VH ≠ VDH), ne pas le flasher tel quel.

## 1. Mesures de référence sur l'i7-7700 (avant de toucher à quoi que ce soit)

Sur la console, en utilisateur, Steam fermé :

```bash
ujust chalex-status
```
```bash
ujust chalex-bench
```

Le résultat est enregistré dans `~/.local/share/chalex/bench/`, avec le nom du
CPU dans le nom du fichier et dans le contenu (`cpu=i7-7700`). Ce dossier est
dans `/var/home` : il survit au changement de CPU et aux mises à jour.

**Optionnel** : mesurer aussi l'effet de `mitigations=off` sur le 7700, pour le
comparer plus tard à celui du 9700 :

```bash
ujust chalex-toggle-mitigations
```
```bash
systemctl reboot
```
```bash
ujust chalex-bench
```
```bash
ujust chalex-compare
```

Relancer `ujust chalex-toggle-mitigations` et redémarrer pour revenir aux protections.

Si l'undervolt est activé, le couper (en root) :

```bash
ujust chalex-undervolt desactiver
```

De toute façon, Chalex refuse d'appliquer un profil 7700 sur un autre CPU.

## 2. Sauvegarde complète du BIOS au CH341A

À faire depuis un autre PC Linux (le portable). Matériel : CH341A + pince
SOIC8.

- **[à vérifier]** La tension de la puce. Lire la référence gravée sur la
  puce BIOS de la carte (un utilisateur cite une Winbond 25Q128FV, 3,3 V, sur
  une MSI B250M).
- **RISQUÉ** : certains CH341A (versions noires anciennes) envoient 5 V sur
  les lignes de données. Utiliser un modèle corrigé 3,3 V, ou un adaptateur.

1. Console **débranchée du secteur** (pas seulement éteinte), pince sur la puce,
   point rouge de la pince sur la broche 1 (repère rond sur la puce).
2. Lire la puce **trois fois** et comparer :
   ```bash
   apt install flashrom
   ```
   ```bash
   flashrom -p ch341a_spi -r bios-origine-1.bin
   ```
   ```bash
   flashrom -p ch341a_spi -r bios-origine-2.bin
   ```
   ```bash
   flashrom -p ch341a_spi -r bios-origine-3.bin
   ```
   ```bash
   sha256sum bios-origine-*.bin
   ```
   Les trois sommes doivent être identiques. Sinon : repositionner la pince
   et recommencer.
   - Si flashrom demande la puce (plusieurs candidats), ajouter
     `-c <nom affiché>`.
   - Le portable est sous Ubuntu en utilisateur `skitzo` : préfixer ces
     commandes par `sudo`.
3. Garder `bios-origine-1.bin` en **deux endroits** (portable + clé USB). Ce
   dump contient aussi l'adresse MAC et les données propres à la carte : c'est
   le seul vrai retour arrière.

## 3. Préparer le BIOS modifié avec CoffeeTime

- CoffeeTime tourne sous **Windows** (scripts batch + AutoIt).
  **[vérifié, fil CoffeeTime]** Certains antivirus le signalent. L'auteur dit :
  si vous n'avez pas confiance, n'utilisez pas l'outil.
- Partir du **dump `bios-origine-1.bin`**, pas d'un fichier du site MSI. Le
  dump garde le ME, la MAC et les réglages de la carte.
- Options : choisir le microcode **Coffee Lake Refresh** (9e génération),
  laisser l'outil rétrograder le ME et mettre à jour GOP/VBT. Les intitulés
  exacts du menu et la version de CoffeeTime : **[à vérifier]** sur le
  premier message du fil (pas de mise à jour automatique dans l'outil).
- **[à vérifier]** Le BIOS modifié démarre-t-il encore avec l'i7-7700 ? Ça
  dépend du microcode Kaby Lake gardé ou non. Si oui, c'est un bon test
  intermédiaire (étape 5).

## 4. Pin mod (si le stepping l'exige)

**[à vérifier]** Uniquement d'après le tableau du fil CoffeeTime pour le stepping
exact du CPU (gravé sur le capot : `SRG13` pour l'i7-9700 de l'autre fil).
Méthode habituelle : isoler certaines broches (vernis/kapton), en relier
d'autres. Une erreur peut abîmer CPU ou carte. Ne rien faire de mémoire.

## 5. Flash et premier démarrage

1. Console débranchée, pince en place :
   ```bash
   flashrom -p ch341a_spi -w bios-coffeetime.bin
   ```
   flashrom relit et vérifie après écriture (« VERIFIED »). Sans ce mot : ne
   pas démarrer, reflasher.
2. **Clear CMOS** (cavalier JBAT1 **[à vérifier]** sur la carte, ou pile retirée
   une minute).
3. **Optionnel** : démarrer d'abord avec l'i7-7700 si le BIOS modifié le
   permet (étape 3). Cela isole les problèmes de flash de ceux du CPU.
4. Monter l'i7-9700 (pin mod fait si nécessaire), pâte thermique neuve.
5. Premier démarrage : le POST peut être long (apprentissage mémoire). Écran
   noir plus de 2 min, ou ventilateur qui démarre puis s'arrête (cas signalé
   sur ASRock) : couper, et voir **7. Retour arrière**.
6. Dans le BIOS (**Suppr**) : refaire tous les réglages de
   `docs/bios-msi-b250.md`, effacés par le flash (GTX 970 en PEG, iGPU coupé,
   UEFI pur, RAM 2400 MHz, ventilateurs). **Laisser Secure Boot coupé** pour
   l'instant.

## 6. Secure Boot et MOK après le flash

Le flash efface la mémoire NVRAM de la carte : la clé MOK enrôlée pour Chalex
est perdue, et les clés Secure Boot reviennent à celles du BIOS modifié.

1. Démarrer Chalex **Secure Boot coupé**. Ça doit marcher comme avant.
2. Réenrôler la clé Universal Blue :
   ```bash
   ujust enroll-secure-boot-key
   ```
3. Redémarrer : écran bleu MOK, **clavier QWERTY**, *Enroll MOK* →
   *Continue* → *Yes* → `universalblue` → *Reboot* (même procédure que le
   README, étape « 3. Secure Boot »).
4. Activer Secure Boot dans le BIOS, redémarrer.
5. Si GRUB affiche `bad shim signature` malgré la MOK : la liste de clés du
   BIOS modifié ne reconnaît pas le shim.
   - **[à vérifier]** C'est peut-être le passage des clés Microsoft 2011 à
     2023 (le BIOS PRO-VH modifié de 2026 annonce « Updated Secure Boot
     (2023) »).
   - Remettre les clés d'usine dans le menu Secure Boot du BIOS
     (**[à vérifier]**, « Restore Factory Keys » ou équivalent).
   - Sinon, rester Secure Boot coupé (**optionnel**, moins sûr, tout
     fonctionne).

## 7. Vérifications dans Chalex

Chalex lui-même ne change pas : même image, aucun réglage propre au 7700 à
retirer (rien n'est figé sur le modèle de CPU).

```bash
ujust chalex-status
```

Attendu : `i7-9700 : 8 cœurs, 8 threads`, la GTX 970 avec son pilote 580.
L'iGPU affiche « aucun » si l'iGPU est coupé dans le BIOS (réglage conseillé),
sinon `UHD Graphics 630`.

```bash
ujust chalex-bench
```
```bash
ujust chalex-compare
```

`chalex-compare` sans argument compare les deux derniers bench, ici le 7700
d'avant et le 9700. Pour choisir deux fichiers précis :

```bash
ujust chalex-compare ~/.local/share/chalex/bench/<avant>.txt ~/.local/share/chalex/bench/<après>.txt
```

**mitigations=off sur le 9700** : même méthode qu'à l'étape 1 (toggle,
redémarrage, bench, compare). **[à vérifier]** Le gain devrait être plus faible
que sur le 7700. Le Coffee Lake Refresh corrige une partie des failles
(Meltdown, L1TF) dans le matériel. `chalex-status` liste les failles laissées
sans protection.

**Undervolt sur le 9700** (OPTIONNEL, RISQUÉ), en root :

```bash
ujust chalex-undervolt-test
```

- **[à vérifier]** L'undervolt est souvent verrouillé (microcode
  « Plundervolt ») ; le test le dit sans rien laisser derrière lui.
- S'il répond POSSIBLE :
  ```bash
  ujust chalex-undervolt activer
  ```
- Le profil `i7-9700` est copié avec des décalages à 0 ; les réglages du 7700
  sont gardés dans `/etc/intel-undervolt.conf.i7-7700.bak`.

## 8. Retour au BIOS d'origine (en cas d'échec)

1. Remonter l'**i7-7700** (et défaire le pin mod s'il y en a un).
2. Console débranchée, pince en place, réécrire le dump d'origine :
   ```bash
   flashrom -p ch341a_spi -w bios-origine-1.bin
   ```
   Attendre « VERIFIED ».
3. Clear CMOS, démarrer, refaire les réglages de `docs/bios-msi-b250.md`.
4. Secure Boot : refaire l'étape 6 (la MOK est perdue à chaque flash).
5. `ujust chalex-status` doit revenir à `i7-7700 : 4 cœurs, 8 threads`.
6. Undervolt : `ujust chalex-undervolt activer` remet un profil 7700 **à 0**.
   Tes anciennes valeurs calibrées sont dans
   `/etc/intel-undervolt.conf.i7-7700.bak`, à recopier à la main (en gardant
   la ligne `# chalex-profil: i7-7700`).

# BIOS MSI B250M PRO-VDH : réglages pour Chalex

Légende : **[vérifié]** = confirmé sur une source officielle ou dans l'image.
**[à vérifier]** = le site MSI refuse les accès automatisés, donc le manuel n'a
pas pu être lu. Les noms et emplacements viennent du BIOS MSI habituel
(Click BIOS 5) : corrige ce fichier si ton BIOS diffère.

Accès au BIOS : touche **Suppr** au démarrage. **[à vérifier]**
Mode avancé : **F7**. **[à vérifier]**

## Ordre conseillé

1. Mettre à jour le BIOS (optionnel, voir la section Undervolt avant).
2. Régler la carte graphique principale sur la GTX 970.
3. Écran de démarrage propre : logo plein écran désactivé.
4. Vérifier le GOP de la 970 (`docs/gpu-970.md`), **puis seulement** couper le CSM.
5. Secure Boot (une fois le CSM coupé).

## Carte graphique principale

| Réglage | Valeur | Pourquoi |
|---|---|---|
| Initiate Graphic Adapter **[à vérifier]** | **PEG** | La GTX 970 (port PCIe) affiche le BIOS et le démarrage. |
| Integrated Graphics Multi-Monitor **[à vérifier]** | **Disabled** | Coupe l'iGPU HD 630 : gamescope ne risque pas de le choisir à la place de la 970 (voir `docs/gamemode.md`). |

**Secours** (970 en panne ou mal flashée) : TV sur une sortie de la carte
mère, Initiate Graphic Adapter sur **IGD**, puis voir `docs/gpu-970.md`
section 5. Le pilote Intel `i915` est bien dans l'initramfs de Chalex **[vérifié]**.

## Démarrage

| Réglage | Valeur | Pourquoi |
|---|---|---|
| Full Screen Logo Display **[à vérifier]** | **Disabled** | Plus de logo MSI : on passe directement à l'écran de boot Chalex. |
| Windows 10 WHQL Support **[à vérifier]** | **Enabled** | Chez MSI, c'est ce réglage qui coupe le CSM (UEFI pur). **Seulement après avoir vérifié le GOP de la 970**, sinon écran noir : remettre Disabled avec la TV sur l'iGPU. |
| Fast Boot **[à vérifier]** | Disabled (conseillé) | Gain de temps faible et risque de ne plus pouvoir entrer dans le BIOS avec une manette ou un clavier USB. |

Pourquoi l'UEFI pur : l'écran de boot Chalex (Plymouth) ne s'affiche
proprement qu'en UEFI, et Secure Boot l'exige (voir `docs/branding.md`).

## Secure Boot

| Réglage | Valeur |
|---|---|
| Secure Boot **[à vérifier]** (sous Windows OS Configuration) | **Enabled**, mode Standard |

- Prérequis : CSM coupé (ligne « Windows 10 WHQL Support » ci-dessus).
- Le pilote NVIDIA de Bazzite est signé avec une clé Universal Blue. Il faut
  l'enrôler une fois (MOK), sinon le pilote ne se charge pas avec Secure Boot.
  La procédure sera dans le README (étape d'installation).

## Mémoire

| Réglage | Valeur | Pourquoi |
|---|---|---|
| DRAM Frequency / A-XMP **[à vérifier]** | **2400 MHz** au plus | Le chipset B250 plafonne la RAM à 2400 MHz (donnée du cahier des charges, non revérifiée chez Intel). Un profil XMP plus rapide sera bridé : régler 2400 à la main si besoin. |

## CPU et refroidissement

| Réglage | Valeur | Pourquoi |
|---|---|---|
| Intel Turbo Boost **[à vérifier]** | Enabled | Fréquence turbo du i7-7700. |
| Intel Speed Shift / EIST **[à vérifier]** | Enabled | Nécessaire au profil CPU de Chalex (EPP, `build_files/30-cpu-tuned.sh`). |
| C-States **[à vérifier]** | Enabled (Auto) | Le CPU dort au repos : moins de chaleur dans le boîtier. |
| Courbe ventilateur CPU (Hardware Monitor) **[à vérifier]** | Mode PWM, courbe douce | L'AXP90-X36 est un ventirad bas : viser le silence au repos, plein régime au-delà de 80 °C. |

## Undervolt — OPTIONNEL, RISQUÉ

1. Tester d'abord depuis Chalex, en root : `ujust chalex-undervolt-test`.
   Le test applique -5 mV (sans danger), relit la valeur, puis remet tout à 0.
2. Si le résultat est **VERROUILLÉ** : le microcode Intel de fin 2019
   (correctif Plundervolt) ou le BIOS bloque l'undervolt.
   - Un éventuel réglage MSI « CPU Core Voltage Offset » ou « Overclocking
     Lock » dans le menu OC **[à vérifier]** peut changer la donne. Une B250
     ne permet pas l'overclocking du CPU, mais un décalage de tension négatif
     peut rester accessible.
   - Mettre à jour le BIOS ramène presque toujours le verrou : **à ne faire
     qu'en connaissance de cause** si l'undervolt marche aujourd'hui.
   - Sinon : rien à faire, le profil CPU de Chalex suffit.
3. Si le résultat est **POSSIBLE** : régler `/etc/intel-undervolt.conf`
   (exemple : `undervolt 0 'CPU' -50`), tester avec `intel-undervolt apply`
   puis un long test de charge et des jeux. Descendre par paliers de 10 mV.
   Une fois stable : `systemctl enable --now intel-undervolt.service`.
   - Le domaine « GPU » est l'iGPU HD 630, inutile si elle est coupée.
   - Instabilité = plantages, voire corruption de fichiers : en cas de
     doute, remonter de 10 à 20 mV.
   - Retour arrière : `systemctl disable intel-undervolt.service` puis
     redémarrer (le décalage disparaît à l'extinction).

## Réveil réseau (Home Assistant) — OPTIONNEL

Pour allumer la console à distance (voir `docs/homeassistant.md`).

| Réglage | Valeur | Pourquoi |
|---|---|---|
| ErP Ready **[à vérifier]** | **Disabled** | Activé, il coupe l'alimentation de la carte réseau quand le PC est éteint : plus de réveil possible. |
| Resume By Onboard Intel LAN / PCI-E PME **[à vérifier]** | **Enabled** | Autorise le réveil par la carte réseau. |

## Mise à jour du BIOS — OPTIONNEL

- Outil intégré M-Flash **[à vérifier]** : fichier BIOS sur une clé USB en FAT32.
- Ne jamais couper le courant pendant la mise à jour.
- Les réglages reviennent aux valeurs d'usine : refaire cette liste après.
- Voir la section Undervolt avant de mettre à jour.

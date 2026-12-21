# Streamer le PC sur l'Optiplex (Sunshine + Moonlight)

**OPTIONNEL.** Le PC de jeu calcule, l'Optiplex affiche : la RX 550 ne fait que
décoder une vidéo. C'est la solution pour les jeux trop lourds pour elle.

- **Sunshine** : à installer sur le **PC de jeu** (il envoie l'image).
- **Moonlight** : à installer sur l'**Optiplex** (il la reçoit).

Rien n'est ajouté à l'image Chalex : Moonlight est un Flatpak, il s'installe et
se retire sans reconstruire l'image. Marche aussi sur la future HTMC Prime.

**[vérifié]** = lu le 2026-12-21 dans les sources en bas de page.
**[à tester]** = pas encore essayé sur la machine.

## 1. Sunshine sur le PC de jeu

Il faut une carte graphique qui encode en matériel (AMD, NVIDIA ou Intel) et
Windows 11 ou un Linux récent **[vérifié]**.

- **Windows** (PowerShell en administrateur) :
  ```powershell
  winget install LizardByte.Sunshine
  ```
  Puis redémarrer : l'émulation de manette peut en avoir besoin.
- **Bazzite** (en utilisateur normal, session de bureau) :
  ```bash
  ujust setup-sunshine
  ```
- **Autre Linux** : paquets sur https://github.com/LizardByte/Sunshine/releases

Ouvrir ensuite https://localhost:47990 sur ce PC. L'avertissement de certificat
est normal. Créer le compte avec un **vrai mot de passe** : qui entre dans cette
page peut appairer un appareil et contrôler le PC.

## 2. Moonlight sur l'Optiplex

Sur le bureau KDE :

```bash
flatpak install flathub com.moonlight_stream.Moonlight
```

Puis le mettre dans la bibliothèque du Game Mode : Steam (sur le bureau) →
*Ajouter un jeu* → *Ajouter un jeu non-Steam* → cocher Moonlight.

## 3. Appairer (une fois)

1. Les deux machines sur le même réseau, PC allumé et session ouverte.
2. Ouvrir Moonlight : le PC apparaît seul. Sinon, l'ajouter par son adresse IP.
3. Cliquer dessus : un code PIN s'affiche.
4. Sur le PC, le saisir dans la page de Sunshine, onglet *PIN*.
5. Lancer **Steam** ou **Desktop**, déjà proposés par Sunshine.

## 4. Réglages conseillés (Moonlight)

| Réglage | Valeur de départ | Pourquoi |
|---|---|---|
| Résolution | 1080p | La plus sûre pour commencer ; monter ensuite |
| Images/s | 60 | |
| Débit | celui proposé | À baisser si l'image se fige, à monter si elle est floue |
| Décodeur vidéo | automatique | Le forcer en logiciel chargerait le CPU |
| Codec | automatique | La RX 550 décode H.264 et HEVC, pas AV1 **[à tester]** |

**Réseau : câble des deux côtés de préférence.** Sunshine demande au minimum du
Wi-Fi 5 GHz, et conseille l'Ethernet CAT5e pour la 4K et le HDR **[vérifié]**.

## 5. Contrôler que le décodage est matériel

Pendant un stream, `Ctrl+Alt+Maj+S` (manette :
Select + L1 + R1 + X) affiche les statistiques (décodeur, pertes
réseau, latence). Si le décodage est logiciel, regarder les codecs du Flatpak :

```bash
flatpak list --columns=application,branch | grep GL.default
```

Il doit y avoir une ligne finissant par `-extra` : elle apporte les codecs vidéo
pour les cartes AMD. Moonlight utilise le runtime KDE 6.11, donc la branche
attendue est `25.08-extra` (déduit, **[à tester]**). Si elle manque :

```bash
flatpak install flathub org.freedesktop.Platform.GL.default//25.08-extra
```

## Quitter et dépanner

- **Quitter au clavier** : `Ctrl+Alt+Maj+Q`. Le jeu continue de tourner sur le PC.
- **Quitter à la manette** : Start + Select + L1 + R1 ensemble **[vérifié]**.
- **PC introuvable** : l'ajouter par IP, puis vérifier le pare-feu du PC.
- **Image saccadée** : passer en câble, puis baisser le débit.
- **Pas de son en Game Mode** : utiliser le port HDMI de la RX 550, sans
  adaptateur DisplayPort.

## Sécurité

**Ne pas ouvrir les ports de Sunshine sur Internet.** À la maison, rien à
ouvrir sur la box. Depuis l'extérieur, passer par un VPN.

## Retirer

```bash
flatpak uninstall com.moonlight_stream.Moonlight
```

## Sources

- https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide
- https://github.com/moonlight-stream/moonlight-docs/wiki/Fixing-Hardware-Decoding-Problems
- https://github.com/LizardByte/Sunshine
- https://github.com/flathub/com.moonlight_stream.Moonlight
- `ujust setup-sunshine` : `82-bazzite-sunshine.just`, lu dans l'image chalex-amd

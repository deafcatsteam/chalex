# Tout à la manette, depuis le Game Mode

Objectif : le bureau KDE ne sert qu'à la mise en route, ensuite tout se lance
depuis la bibliothèque Steam. **[à tester]** sur la machine.

## Mise en route (une fois, avec clavier)

1. Sur le bureau KDE, ouvrir Steam et se connecter.
2. En utilisateur normal :
   ```bash
   ujust chalex-tuiles
   ```
   Installe (Flathub) et ajoute à Steam : **Jellyfin** (interface TV),
   **Moonlight**, **YouTube** (VacuumTube) et **RetroDECK**. Si RetroDECK
   s'installe encore, relancer plus tard : pas de doublon.
3. Ouvrir chaque application une fois sur le bureau (puis relancer
   `ujust chalex-tuiles` pour la manette de Jellyfin), pour ce qui se tape :
   adresse du serveur Jellyfin et compte, code PIN de Moonlight
   (`docs/streaming.md`), assistant RetroDECK (`docs/emulation.md`).
4. Appairer la manette : bouton Steam → Paramètres → Bluetooth.
5. Revenir au Game Mode et mettre les tuiles en favoris.

Netflix, Disney+... : `ujust get-media-app`, avec ses risques (`docs/tv.md`).

Les tuiles ont une jaquette, dessinée par `chalex-jaquettes` à partir de
l'icône de chaque application. Elle s'affiche après un redémarrage de Steam
(repasser en Game Mode suffit). Pour une autre image : sur la tuile, *Gérer* →
*Définir une illustration personnalisée* ; Chalex ne l'écrase pas.

## Au quotidien

| Besoin | À la manette |
|---|---|
| Menu Steam, changer d'application | bouton **Steam / Guide** |
| Réglages rapides (son, luminosité, performances) | **Guide + A** |
| Clavier à l'écran | **Guide + X** |
| Quitter une tuile | Guide → *Quitter le jeu* |
| Quitter un stream Moonlight | Start + Select + L1 + R1 |
| Éteindre, mettre en veille | Guide → *Marche/Arrêt* |

Les raccourcis Guide + A et Guide + X viennent de connaissances générales sur
Steam, **[à tester]** avec ta manette.

**Manette dans Jellyfin :** Jellyfin ne connaît pas la manette virtuelle de
Steam. `ujust chalex-tuiles` lui ajoute un modèle, à condition que Jellyfin ait
déjà été ouvert une fois : sinon, l'ouvrir puis relancer la commande.
A = valider, B = retour (appui long : accueil), LB / RB = reculer / avancer,
Start = lecture / pause, X = piste audio, Y = sous-titres.
**[vérifié]** sur l'Optiplex le 2027-01-01 : la manette répond dans Jellyfin (les
boutons n'ont pas été testés un par un).

**Une tuile ne réagit pas à la manette :** sur la tuile, icône manette →
modèle *Gamepad* ; pour une application de bureau, modèle *Souris et clavier*.

## Refaire ou retirer une tuile

La retirer dans Steam, puis effacer son lanceur dans
`~/.local/share/chalex/tuiles/`. Relancer `ujust chalex-tuiles` pour la refaire.

## Écran de veille

```bash
ujust chalex-ecran-veille
```

Puis, en Game Mode : *Paramètres → Personnalisation → Écran de veille → chalex*
(noms des menus **[à vérifier]** en français). Feuilles, bois et heure, sans accès
réseau. Demande un client Steam d'octobre 2026 ou plus récent.

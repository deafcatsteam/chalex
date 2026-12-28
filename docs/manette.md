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
3. Ouvrir chaque application une fois sur le bureau, pour ce qui se tape :
   adresse du serveur Jellyfin et compte, code PIN de Moonlight
   (`docs/streaming.md`), assistant RetroDECK (`docs/emulation.md`).
4. Appairer la manette : bouton Steam → Paramètres → Bluetooth.
5. Revenir au Game Mode et mettre les tuiles en favoris.

Netflix, Disney+... : `ujust get-media-app`, avec ses risques (`docs/tv.md`).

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

**Une tuile ne réagit pas à la manette :** sur la tuile, icône manette →
modèle *Gamepad* ; pour une application de bureau, modèle *Souris et clavier*.

## Refaire ou retirer une tuile

La retirer dans Steam, puis effacer son lanceur dans
`~/.local/share/chalex/tuiles/`. Relancer `ujust chalex-tuiles` pour la refaire.

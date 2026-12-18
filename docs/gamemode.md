# Game Mode (Steam en mode console)

Chalex démarre directement dans Steam en mode console (gamescope), comme un
Steam Deck. Le bureau KDE reste accessible et on en revient d'un clic.

Étape de build : `build_files/20-gamemode.sh` (désactivable : commenter sa
ligne dans `build_files/build.sh`). Porté de la couche deck de Bazzite
(commit 98f2c15, Apache-2.0), réduit aux pièces utiles sur une console de salon.

## Utilisation

| Action | Comment |
|---|---|
| Aller au bureau | Steam → Alimentation → **Passer au bureau** |
| Revenir au Game Mode | Menu KDE → Jeux → **Retour au Game Mode** |
| Démarrer sur le bureau par défaut (ou l'inverse) | `ujust chalex-toggle-gamemode` (en utilisateur, pas en root) |

## Comment ça marche

- **SDDM** connecte automatiquement le premier compte (UID 1000).
  - L'utilisateur est écrit au boot par `chalex-autologin.service`.
  - La session par défaut vient de `/usr/lib/sddm/sddm.conf.d/holo.conf`.
- **steamos-manager** (paquet `steamos-manager-powerstation`, comme Bazzite
  Deck) fait la bascule : il écrit la session voulue dans
  `/etc/sddm.conf.d/` puis ferme la session. SDDM rouvre alors l'autre mode.
- **Session Game Mode** : `gamescope-wayland.desktop`. C'est le nom que
  steamos-manager attend ; il lance `gamescope-session-plus steam`.

## Risques et dépannage

- **RISQUÉ, non testé sur ce matériel** : Bazzite ne propose le Game Mode
  qu'avec les pilotes NVIDIA ouverts (Turing et plus récent). gamescope sur
  GTX 970 avec le pilote 580 n'est testé par personne.
- **Filet de sécurité** : après 5 plantages rapides (moins de 60 s), la
  session bascule toute seule sur le bureau.
- **Écran noir au démarrage** : passer sur une console texte
  (Ctrl+Alt+F3), se connecter, puis :
  ```bash
  echo -e '[Autologin]\nSession=plasma.desktop' > /etc/sddm.conf.d/zz-holo-autologin.conf
  systemctl restart sddm
  ```
  Ou choisir l'image précédente dans GRUB (rollback).
- **Deux GPU** : si l'iGPU HD 630 est actif dans le BIOS, gamescope peut le
  choisir. Mettre la sortie vidéo principale sur la carte PCIe (PEG) dans le
  BIOS, voir `docs/bios-msi-b250.md`.
- **Premier lancement de Steam** : sans archive de démarrage intégrée (Bazzite
  Deck en embarque une d'environ 600 Mo), Steam se télécharge au premier
  lancement : il faut le réseau. Pas un souci si Steam a déjà tourné sur le
  bureau Bazzite.

## Non repris de Bazzite Deck (volontairement)

- OpenGamepadUI, InputPlumber, réglages TDP, ventilateurs ou écrans des consoles portables.
- Mise à jour du système depuis Steam (`/usr/libexec/ogc/os-update`).
  - Steam affiche donc « à jour ».
  - Les mises à jour passent par uupd, comme sur Bazzite desktop.
- Vidéos de démarrage Bazzite dans Steam.
- Contrôle de la TV par HDMI-CEC (télécommande). C'est un ajout possible plus tard.

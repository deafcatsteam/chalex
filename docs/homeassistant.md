# Allumer et éteindre la console depuis Home Assistant

- **Allumer** : Wake-on-LAN (paquet magique), intégration officielle `wake_on_lan`.
- **Éteindre** : commande SSH lancée par Home Assistant, comme le propose la
  doc officielle de l'intégration (option `turn_off` + `shell_command`).

Prérequis : console branchée en **Ethernet** (pas de Wake-on-LAN en Wi-Fi ici).

## 1. BIOS (une fois)

Voir `docs/bios-msi-b250.md`, section Réveil réseau : ErP désactivé et réveil
par la carte réseau autorisé. Sans ça, la carte réseau est coupée quand le PC
est éteint et le paquet magique n'arrive à rien.

## 2. Côté Chalex

Le Wake-on-LAN est déjà activé par défaut sur les connexions Ethernet
(`/usr/lib/NetworkManager/conf.d/50-chalex-wol.conf`).

Sur Home Assistant, dans l'app **Terminal & SSH**, créer une clé réservée à la
console (commande de la doc Home Assistant) :

```bash
ssh-keygen -t ed25519 -f /config/.ssh/id_ed25519 -C "homeassistant"
```
```bash
cat /config/.ssh/id_ed25519.pub
```

Sur la console, en root, autoriser cette clé (coller la ligne affichée) :

```bash
ujust chalex-homeassistant activer "ssh-ed25519 AAAA... homeassistant"
```

Cette commande active SSH (le pare-feu de Bazzite l'autorise déjà) et
affiche l'**adresse MAC** et l'**IP** à reporter dans Home Assistant.
Sécurité : la clé ajoutée ne peut **que** lancer `systemctl poweroff`. Elle
ne donne ni shell, ni transfert de fichiers, quelle que soit la commande envoyée.
La commande coupe aussi la connexion SSH par mot de passe
(`/etc/ssh/sshd_config.d/20-chalex-sans-mot-de-passe.conf`) : sans ça, Fedora
l'accepte par défaut pour les autres comptes. Elle reste coupée après
`desactiver` ; supprimer ce fichier pour revenir au comportement de Fedora.

Vérifier à tout moment : `ujust chalex-homeassistant statut`
(ligne `Wake-on-LAN : g` = actif). Retirer la clé :
`ujust chalex-homeassistant desactiver`.

**Conseil** : donner à la console une IP fixe (réservation DHCP sur la box ou
le routeur). Home Assistant s'en sert pour savoir si elle est allumée.

## 3. Côté Home Assistant

Enregistrer la clé de la console comme hôte connu (dans Terminal & SSH,
remplacer l'IP) :

```bash
ssh-keyscan -H 192.168.1.50 >> /config/.ssh/known_hosts
```

Puis dans `configuration.yaml` (remplacer MAC et IP) :

```yaml
switch:
  - platform: wake_on_lan
    name: Console Chalex
    mac: "AA:BB:CC:DD:EE:FF"
    # Sert à afficher l'état allumé/éteint (ping).
    host: 192.168.1.50
    turn_off:
      action: shell_command.eteindre_chalex

shell_command:
  # La clé est limitée côté console à « systemctl poweroff » : pas besoin
  # de préciser de commande.
  eteindre_chalex: >-
    ssh -i /config/.ssh/id_ed25519
    -o UserKnownHostsFile=/config/.ssh/known_hosts
    root@192.168.1.50
```

Redémarrer Home Assistant. L'interrupteur « Console Chalex » allume et éteint la console.

## Dépannage

- **Ne s'allume pas** : vérifier le BIOS (ErP), `Wake-on-LAN : g` dans le
  statut, et que Home Assistant est sur le même réseau local (le paquet
  magique ne traverse pas les routeurs).
- **Ne s'éteint pas** : tester depuis Terminal & SSH la commande de
  `shell_command` ci-dessus. Erreur `Host key verification failed` :
  refaire `ssh-keyscan`, par exemple après une réinstallation de la console.
- L'extinction coupe la console sans prévenir Steam. Les jeux en cours ne
  sont pas sauvegardés.

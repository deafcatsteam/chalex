#!/bin/bash
# =============================================================================
# 70-signature : la console n'accepte que des images Chalex signées.
# Désactivable : commenter l'appel dans build_files/build.sh (la console
# accepte alors l'image sans vérifier sa signature, comme avant).
#
# Modèle : copie exacte de ce que Bazzite fait pour ses propres images
# (entrée « ghcr.io/ublue-os » de /etc/containers/policy.json,
# /etc/containers/registries.d/ublue-os.yaml, /etc/pki/containers/ublue-os.pub).
#
# Vérifié dans le code de bootc (crates/ostree-ext/src/container/mod.rs) :
# même sans --enforce-container-sigpolicy, bootc applique policy.json à chaque
# switch / upgrade. L'entrée ajoutée ici, plus précise que la règle par défaut
# (« accepter tout »), s'applique donc à ghcr.io/deafcatsteam/chalex.
#
# RISQUÉ : si un build publie une image non signée (signature en échec dans
# GitHub Actions), `bootc upgrade` la refuse. C'est le but, mais la console
# reste alors sur l'ancienne image jusqu'au build suivant réussi.
# Si la clé change un jour : publier d'abord une image signée par
# l'ANCIENNE clé qui contient la NOUVELLE cosign.pub, sinon la console refuse
# tout (rattrapage à la main : éditer /etc/containers/policy.json).
# =============================================================================

set -ouex pipefail

IMAGE="ghcr.io/deafcatsteam/chalex"
KEY="/etc/pki/containers/chalex.pub"

# Clé publique : cosign.pub de la racine du dépôt (copiée dans ctx par le
# Containerfile), une seule source pour la CI et la console.
install -Dm0644 /ctx/cosign.pub "${KEY}"

# Va chercher la signature cosign stockée à côté de l'image sur GHCR
# (format « sigstore attachments », celui que build.yml produit avec
# --new-bundle-format=false).
cat > /etc/containers/registries.d/chalex.yaml <<YAML
docker:
  ${IMAGE}:
    use-sigstore-attachments: true
YAML

# Ajoute l'entrée Chalex à la politique de Bazzite sans toucher au reste.
# matchRepository : la signature doit porter ce dépôt, quel que soit le tag.
jq --arg img "${IMAGE}" --arg key "${KEY}" \
    '.transports.docker[$img] = [{
        "type": "sigstoreSigned",
        "keyPath": $key,
        "signedIdentity": { "type": "matchRepository" }
    }]' /etc/containers/policy.json > /tmp/policy.json
mv /tmp/policy.json /etc/containers/policy.json
chmod 0644 /etc/containers/policy.json

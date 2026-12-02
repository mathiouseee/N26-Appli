#!/usr/bin/env bash
# Met en place ou met à jour les services. À lancer depuis la racine du dépôt, sur le serveur.
# Ne touche ni à Minecraft, ni au bot, ni au pare-feu.
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker n'est pas installé. Installe-le d'abord (https://docs.docker.com/engine/install/), puis relance ce script."
  exit 1
fi

if [ ! -f .env ]; then
  echo "Fichier .env absent. Copie .env.example en .env et remplis-le."
  exit 1
fi

# shellcheck disable=SC1091
set -a; . ./.env; set +a
for v in DOMAIN SITE_USER SITE_PASSWORD_HASH; do
  if [ -z "${!v:-}" ]; then
    echo "Variable $v vide dans .env."
    exit 1
  fi
done

for port in 80 443; do
  if ss -tln 2>/dev/null | grep -qE ":${port}\s" && ! docker compose ps --status running 2>/dev/null | grep -q proxy; then
    echo "Le port $port est déjà utilisé par un autre programme. Arrêt, pour ne rien casser."
    exit 1
  fi
done

docker compose pull
docker compose up -d
docker compose ps

echo
echo "Sites attendus : https://cours.${DOMAIN} et https://studio.${DOMAIN}"
echo "Pense à ouvrir les ports 80 et 443 dans le pare-feu Hetzner si ce n'est pas déjà fait."

#!/usr/bin/env bash
# Met en place ou met à jour la démo. À lancer depuis la racine du dépôt, sur le serveur.
# Ne touche ni à Minecraft, ni au bot, ni au pare-feu.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker n'est pas installé. Installe-le d'abord (https://docs.docker.com/engine/install/), puis relance ce script."
  exit 1
fi
if ss -tln 2>/dev/null | grep -qE ":8080\s" && ! docker compose ps --status running 2>/dev/null | grep -q demo; then
  echo "Le port 8080 est déjà utilisé par un autre programme. Arrêt, pour ne rien casser."
  exit 1
fi
docker compose pull
docker compose up -d
docker compose ps
echo
echo "Démo servie sur le port 8080 de ce serveur."

#!/usr/bin/env bash
# Diagnostic en lecture seule : ne modifie rien sur le serveur.
set -u

echo "== Système =="
uname -srm
[ -f /etc/os-release ] && . /etc/os-release && echo "${PRETTY_NAME:-}"

echo
echo "== Processeur et mémoire =="
echo "Cœurs : $(nproc)"
free -h

echo
echo "== Disque =="
df -h / | sed 1d
[ -d /srv ] && df -h /srv | sed 1d

echo
echo "== Ports 80, 443 et 25565 =="
if command -v ss >/dev/null 2>&1; then
  ss -tlnp 2>/dev/null | grep -E ':(80|443|25565)\s' || echo "Aucun de ces ports n'est en écoute."
else
  echo "Commande ss absente."
fi

echo
echo "== Docker =="
if command -v docker >/dev/null 2>&1; then
  docker --version
  docker compose version 2>/dev/null || echo "Extension compose absente."
  docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}' 2>/dev/null
else
  echo "Docker n'est pas installé."
fi

echo
echo "== Processus les plus gourmands en mémoire =="
ps -eo pid,comm,%mem,rss --sort=-rss | head -8

echo
echo "== Pare-feu =="
if command -v ufw >/dev/null 2>&1; then
  ufw status 2>/dev/null || echo "ufw présent, statut illisible sans droits root."
else
  echo "ufw absent."
fi

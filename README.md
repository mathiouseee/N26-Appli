# campus-studio

Site de cours et AI studio auto-hébergés sur le VPS Hetzner, à côté du serveur Minecraft et du bot de trading.

## Ce que contient le dépôt

| Dossier | Rôle |
|---|---|
| `docker-compose.yml` | Les trois services : reverse proxy, site de cours, studio |
| `Caddyfile` | Routage par sous-domaine, HTTPS automatique, mot de passe |
| `site/` | Le site de cours (fichiers statiques) |
| `studio/` | L'AI studio. Pour l'instant une page d'attente : le contenu reste à définir |
| `scripts/check-server.sh` | Diagnostic du serveur, en lecture seule |
| `scripts/deploy.sh` | Mise en place et mise à jour sur le serveur |

## Principes

- Rien ne touche à Minecraft (port 25565) ni au bot. Les services tournent dans des conteneurs séparés, avec une limite de mémoire chacun.
- Seuls les ports 80 et 443 sont ouverts vers l'extérieur, par le reverse proxy.
- Le site de cours est protégé par un mot de passe : les supports des enseignants ne sont pas à diffuser publiquement.
- Les secrets (mot de passe, clés d'API) vivent dans `.env` sur le serveur, jamais dans le dépôt.

## Mise en place

1. Créer deux enregistrements DNS de type A vers l'adresse publique du VPS : `cours.<domaine>` et `studio.<domaine>`.
2. Sur le serveur, lancer le diagnostic : `bash scripts/check-server.sh`. Il ne modifie rien.
3. Copier `.env.example` en `.env` et le remplir.
4. Lancer `bash scripts/deploy.sh`.

## À décider

- Le nom de domaine.
- Ce que fait le studio : interface branchée sur des API de modèles (léger), ou modèles exécutés sur le serveur (déconseillé sans carte graphique).
- La mémoire réellement disponible une fois Minecraft lancé : voir la sortie de `check-server.sh`.

# Contexte pour Claude Code

Passation depuis une session Claude du 2 décembre 2026. Ce fichier résume où en est le projet et ce qu'il reste à faire.

## Le projet

Prototype web pour l'Open Innovation Challenge 2026 de l'INSEEC (équipe sur N26, secteur banque). L'innovation présentée réunit trois briques :

- **Copilote** : assistant qui répond aux questions, range le revenu en poches et alerte avant un découvert.
- **Flow** : versement fixe chaque mois, financé par une réserve qui appartient au client, retirable à tout moment et rémunérée à 1,50 % brut par an.
- **Flex** : prêt jusqu'à 6 000 € dont la mensualité vaut un pourcentage des encaissements du mois, entre un plancher et un plafond. Taux fixe de 8 %, sans frais fixes (TAEG de 8,30 %). Prêt porté par un établissement de crédit partenaire.

Soutenance devant le jury le vendredi 4 décembre 2026, 14h-19h30. La démo doit pouvoir être présentée sur tablette.

## État du dépôt

- `site/index.html` : l'application, en un seul fichier, sans dépendance. Logique de calcul en haut du script (`simulateYear`, `simulateLoan`, `fixedLoan`, `flexPayment`, `answer`), interface en dessous. Cinq écrans : Accueil, Copilote, Flow, Flex, Projets.
- `site/manifest.webmanifest`, `site/sw.js`, `site/icon-*.png` : installation sur écran d'accueil et cache hors connexion (le service worker ne s'enregistre qu'en HTTPS).
- `Caddyfile`, `docker-compose.yml` : service statique sur le port 8080, conteneur `caddy:2` limité à 96 Mo.
- `scripts/check-server.sh` : diagnostic en lecture seule. `scripts/deploy.sh` : `docker compose up -d`, s'arrête si le port est pris.

Testé avec Chrome sans interface en formats tablette (1180 × 820) et téléphone (390 × 780) : aucun message d'erreur. Pas testé sur un vrai iPad. Les fichiers Docker et les scripts n'ont pas été exécutés, seule leur syntaxe a été vérifiée.

Le copilote donne des réponses préenregistrées (tableau `FAQ`), il n'y a pas de modèle derrière.

## Ce qu'il reste à faire : le déploiement

Rien n'est déployé. Serveur cible : VPS Hetzner `ubuntu-4gb-fsn1-v2`, accessible en SSH root par Tailscale (`ssh root@100.110.173.94`) depuis le PC de Mathieu.

Contraintes :

- Le même serveur héberge un serveur Minecraft (port 25565) et un bot de trading. Ne pas y toucher, ne pas les redémarrer, garder une limite de mémoire sur tout nouveau conteneur.
- Le serveur de jeu ne doit pas passer par Tailscale.
- Commencer par `scripts/check-server.sh` : la mémoire libre, l'état de Docker et les ports déjà pris ne sont pas connus.
- Demander à Mathieu avant d'ouvrir des ports ou de modifier le pare-feu.

Pour une installation sur tablette et le mode hors connexion, il faut du HTTPS, donc les ports 80 et 443 et un nom de domaine. Mathieu n'a pas encore dit quel domaine utiliser : lui poser la question. Avec un domaine, remplacer `:8080` dans le `Caddyfile` par le nom de domaine et publier 80 et 443 dans `docker-compose.yml` ; Caddy obtient le certificat tout seul.

Le dépôt est privé : pour le cloner sur le serveur, il faut une clé de déploiement ou copier le dossier `site/` depuis le PC.

## Règles à garder

- Ne pas reproduire l'interface, le logo ou la marque de N26. L'application reste dans un registre de néobanque (blanc, noir, vert sarcelle) sans être une copie, et la mention « Prototype étudiant, non affilié à N26. Données fictives. » doit rester visible.
- Pas de formulaire de connexion ni de collecte de données.
- Les chiffres de l'application doivent rester cohérents avec le deck de l'équipe : réserve à 1,50 %, prêt plafonné à 6 000 €, 25 % de charges provisionnées, exemple de Camille (500 € encaissés en février, mensualité Flex de 100 €, 294 € avec un prêt classique de même durée).

## Autres livrables de l'équipe (hors dépôt)

Dans le dossier OneDrive `OIC/J3 - Business model et océan` de Mathieu : le deck du jour 3 (`N26 Copilote Flow & Flex - J3 (fusion).pptx`), à envoyer avant minuit le 2 décembre, et une étude de faisabilité. Points de fond utiles pour la démo : le taux d'usure plafonne Flex à 6 000 €, les mesures de la BaFin empêchent N26 de prêter sur son bilan, d'où le prêteur partenaire.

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
- `site/manifest.json`, `site/sw.js`, `site/icon-*.png` : installation sur écran d'accueil et cache hors connexion (le service worker ne s'enregistre qu'en HTTPS).
- `server/relay.py` : relais entre le Copilote et Gemini (Python, bibliothèque standard), qui garde la clé API côté serveur. `python3 server/relay.py --check` lance sa vérification. `server/n26-relay.service` : son unité systemd, limitée à 64 Mo.
- `scripts/check-server.sh` : diagnostic en lecture seule.
- `Caddyfile`, `docker-compose.yml`, `scripts/deploy.sh` : ancien plan Docker, **non utilisé** (Docker n'est pas installé sur le serveur et le port 8080 y est pris par une autre application).

Testé avec Chrome sans interface en formats tablette (1180 × 820) et téléphone (390 × 780) : aucun message d'erreur. Pas testé sur un vrai iPad. Les fichiers Docker n'ont jamais été exécutés.

Le copilote est vocal : bouton micro (reconnaissance vocale du navigateur) et lecture à voix haute de la réponse quand la question a été dictée. Les questions libres passent par le relais vers Gemini (`api/ask`), accompagnées des montants affichés à l'écran (fonction `context`) et des six derniers messages ; si le relais ne répond pas (hors connexion, quota, délai de 9 s), la fonction `answer` et le tableau `FAQ` prennent le relais. Les questions proposées (boutons) gardent toujours leurs réponses préparées, pour que les chiffres montrés au jury soient sûrs. La voix n'a été testée qu'avec un micro simulé : à essayer avec une vraie voix sur la tablette, la lecture à voix haute sur iPad étant le point le plus fragile.

## Déploiement (fait le 2 décembre 2026)

La démo est en ligne : https://labo.taile30f0d.ts.net:8443

Serveur : VPS Hetzner `ubuntu-4gb-fsn1-v2`, renommé `labo` dans Tailscale le 2 décembre (les adresses Funnel suivent ce nom ; l'ancienne configuration est sauvegardée dans `/root/serve-backup-2026-12-02.json`), SSH root par Tailscale (`ssh root@100.110.173.94`) depuis le PC de Mathieu. La clé SSH du PC a une phrase secrète, chargée dans l'agent SSH de Windows : utiliser `C:\Windows\System32\OpenSSH\ssh.exe` et `scp.exe`, pas le ssh de Git Bash.

Ce qui est en place sur le serveur :

- `/opt/n26-demo/site` : copie de `site/`, servie directement par Tailscale Funnel sur le port 8443 (HTTPS, sans nom de domaine, sans ouverture du pare-feu).
- `/opt/n26-demo/server/relay.py` : lancé par le service systemd `n26-relay`, écoute sur `127.0.0.1:8090` ; Funnel lui transmet `/api`.
- `/etc/n26-demo.env` (droits 600, hors dépôt) : `GEMINI_API_KEY`, et `GEMINI_MODEL` si l'on veut changer de modèle. Modèle par défaut : `gemini-3.5-flash-lite`.

Mettre à jour : recopier `site/` (et `server/relay.py`, puis `systemctl restart n26-relay`) avec `scp`. Les fichiers copiés depuis Windows peuvent arriver avec des fins de ligne CRLF : passer `sed -i 's/\r$//'` sur `relay.py` et l'unité systemd.

Retirer la démo : `tailscale funnel --https=8443 off`, puis `systemctl disable --now n26-relay`.

Contraintes :

- Le même serveur héberge un serveur Minecraft (port 25565), un bot de trading et une autre application publiée par Funnel sur le port 443 (proxy vers 8080). Ne pas y toucher, ne pas les redémarrer, garder une limite de mémoire sur tout nouveau service. Environ 1,3 Go de mémoire disponible, pas de swap.
- Le serveur de jeu ne doit pas passer par Tailscale.
- Demander à Mathieu avant d'ouvrir des ports ou de modifier le pare-feu.

Limites connues : l'installation sur écran d'accueil n'a pas été testée sur tablette (le manifeste s'appelle `manifest.json` parce que Funnel servait `.webmanifest` en `text/plain`) ; le relais plafonne à 20 questions par minute tous visiteurs confondus et 300 caractères par question.

## Règles à garder

- Ne pas reproduire l'interface, le logo ou la marque de N26. L'application reste dans un registre de néobanque (blanc, noir, vert sarcelle) sans être une copie, et la mention « Prototype étudiant, non affilié à N26. Données fictives. » doit rester visible.
- Pas de formulaire de connexion ni de collecte de données. Les questions libres partent chez Google (Gemini) : c'est indiqué dans la fenêtre « À propos », et le relais ne journalise aucune question.
- Les chiffres de l'application doivent rester cohérents avec le deck de l'équipe : réserve à 1,50 %, prêt plafonné à 6 000 €, 25 % de charges provisionnées, exemple de Camille (500 € encaissés en février, mensualité Flex de 100 €, 294 € avec un prêt classique de même durée).

## Autres livrables de l'équipe (hors dépôt)

Dans le dossier OneDrive `OIC/J3 - Business model et océan` de Mathieu : le deck du jour 3 (`N26 Copilote Flow & Flex - J3 (fusion).pptx`), à envoyer avant minuit le 2 décembre, et une étude de faisabilité. Points de fond utiles pour la démo : le taux d'usure plafonne Flex à 6 000 €, les mesures de la BaFin empêchent N26 de prêter sur son bilan, d'où le prêteur partenaire.

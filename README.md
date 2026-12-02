# N26-Appli

Prototype web du projet « Copilote, Flow & Flex », réalisé pour l'Open Innovation Challenge 2026 (INSEEC). Projet étudiant, non affilié à N26. Données fictives, aucun service réel.

## Contenu

| Élément | Rôle |
|---|---|
| `site/index.html` | L'application web, en un seul fichier, sans dépendance |
| `site/manifest.json`, `site/sw.js`, icônes | Installation sur l'écran d'accueil d'une tablette et fonctionnement hors connexion (en HTTPS) |
| `server/relay.py`, `server/n26-relay.service` | Relais entre le Copilote et Gemini, qui garde la clé API sur le serveur |
| `scripts/check-server.sh` | Diagnostic du serveur, en lecture seule |

## Ce que montre le prototype

- **Accueil** : la répartition de chaque encaissement de Camille, mois par mois.
- **Copilote** : un assistant qui répond aux questions sur Flow et Flex. On peut lui parler au micro. Les questions libres sont envoyées à un modèle d'IA (Gemini) ; les questions proposées et le mode hors connexion utilisent des réponses préparées.
- **Flow** : le versement fixe, la réserve rémunérée à 1,50 % et le test de soutenabilité sur douze mois.
- **Flex** : le simulateur de prêt, avec la comparaison à un prêt classique.
- **Projets** : l'attestation pour un dossier de location (maquette) et le prévisionnel de l'année.

## L'ouvrir

En local : ouvrir `site/index.html` dans un navigateur. L'affichage s'adapte : barre de navigation latérale et deux colonnes sur tablette, onglets en bas sur téléphone.

En ligne : https://labo.taile30f0d.ts.net:8443. Le déploiement (Tailscale Funnel, sans Docker) est décrit dans `CLAUDE.md`.

## Hypothèses

25 % de charges provisionnées, réserve à 1,50 % brut par an, prêt à 8 % sans frais fixes (TAEG de 8,30 %), plafonné à 6 000 €, mensualité égale à 10 % des encaissements entre un plancher et un plafond.

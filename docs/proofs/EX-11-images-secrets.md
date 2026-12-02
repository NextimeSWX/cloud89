# Preuve EX-11 — Durcissement des Conteneurs et Gestion des Secrets

- **Exigence :** Les conteneurs applicatifs s'exécutent sans privilèges `root` (principe du moindre privilège) et aucun secret (mot de passe de base de données, clé S3) n'est écrit en dur dans le code source ou le dépôt Git.
- **Commande :**
  ```bash
  docker exec app-tenant1-1 id && grep -rn "DB_PASSWORD" ~/cloud89/app ~/cloud89/socle ~/cloud89/control-plane/cloud89
- **Sortie :** `uid=1000(node) gid=1000(node)` et aucun mot de passe en dur dans le code versionné (les secrets sont générés dynamiquement dans `control-plane/.secrets/`, exclu par `.gitignore`).
- **Mécanisme :** Build multi-stage `node:22-alpine` exécuté sous utilisateur non-privilégié `USER node`, avec injection des secrets au runtime via variables d'environnement Docker (`-e`).
- **Limite :** Les variables d'environnement d'un conteneur restent lisibles via `docker inspect` par un administrateur disposant d'un accès root sur l'hôte.
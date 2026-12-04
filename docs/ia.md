# Déclaration d'utilisation de l'IA

Conformément aux consignes du projet Cloud89, l'ensemble de ce livrable — code, configuration et documentation — a été produit avec l'assistance majeure d'une intelligence artificielle générative (Google Gemini), sous ma direction et ma supervision constante.

## 1. Périmètre produit avec l'assistance de l'IA

La génération brute des fichiers du projet a été réalisée en grande partie via l'IA à partir de mes directives techniques :

- **Application cliente** ([`app/index.js`](../app/index.js), [`app/package.json`](../app/package.json)) :  
  Écriture du serveur HTTP Node.js / Express implémentant les endpoints attendus (`GET /`, `GET /health`, `GET /db`, `GET /stats`, `GET /kill`) et la gestion du pool de connexions PostgreSQL (`pg`).

- **Configuration et déploiement** :  
  Aide à la rédaction et à la mise au point des fichiers d'infrastructure Docker, Caddy et des variables d'environnement.

- **Documentation** ([`README.md`](../README.md), [`docs/`](./)) :  
  Rédaction et structuration des fiches de preuves techniques `EX-01` à `EX-11` et de la matrice des flux réseau à partir des résultats obtenus sur mon environnement.

## 2. Supervision, tests et validation humaine

Bien que l'IA ait assuré une majeure partie de la production, chaque élément a été piloté, relu et validé par mes soins afin de garantir sa conformité à mes attentes.

- **Pilotage et tests fonctionnels** :  
  J'ai défini les besoins, supervisé chaque étape de création et exécuté manuellement l'ensemble des tests sur l'infrastructure afin de vérifier le bon fonctionnement réel de chaque composant.

- **Revue de code et sécurité** :  
  J'ai contrôlé et ajusté le code produit dans [`app/`](../app/) pour m'assurer du respect des bonnes pratiques :
  - aucun secret ou identifiant codé en dur ;
  - passage exclusif par les variables d'environnement `DB_HOST`, `DB_NAME`, `DB_USER` et `DB_PASSWORD` ;
  - gestion fiable des erreurs de connexion et du pool PostgreSQL ;
  - exécution sécurisée sans privilèges sous l'utilisateur non-root `node` (`uid=1000`) dans l'image `cloud89-app:v1`.

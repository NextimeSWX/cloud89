# Déclaration d'Utilisation de l'IA

Conformément aux consignes du projet Cloud89, une assistance par intelligence artificielle générative (**Google Gemini**) a été utilisée pour accélérer le développement de l'application de démonstration ainsi que la rédaction de la documentation technique.

## 1. Périmètre généré et vérifié
- **Application cliente (`app/index.js`, `app/package.json`) :** Génération de la structure du serveur HTTP Node.js / Express implémentant le contrat d'interface attendu (`GET /`, `GET /health`, `GET /db`, `GET /stats`, `GET /kill`) et la connexion PostgreSQL via le pilote `pg`.
- **Documentation et formalisation (`README.md`, `docs/`) :** Aide à la structuration des fiches de preuves techniques (`EX-01` à `EX-11`) et de la matrice des flux réseau à partir des sorties réelles exécutées sur l'infrastructure.

## 2. Contrôle humain et conformité
- **Architecture et plan de contrôle :** L'ensemble de l'infrastructure (`socle/docker-compose.yml`), la logique d'isolation réseau (`--internal`), la configuration IAM Garage S3 et l'orchestrateur Bash (`control-plane/cloud89` et `client`) ont été conçus, testés et validés manuellement mais avec assistance de l'IA.
- **Revue de code et durcissement :** Le code généré dans `/app` a fait l'objet d'une relecture complète pour garantir :
  - l'absence totale de secrets ou d'identifiants codés en dur (injection exclusive via variables d'environnement `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) ;
  - la gestion propre des erreurs de connexion et de pool PostgreSQL (`pg.Pool`) ;
  - l'exécution sans privilèges sous l'utilisateur non-root `node` (`uid=1000`) dans l'image `cloud89-app:v1`.
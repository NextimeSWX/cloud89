# L3 — Compte-Rendu d'Incident (Modèle Post-Mortem)

- **Date et heure de détection :** [À compléter lors de l'exercice en soutenance]
- **Tenant(s) impacté(s) :** `tenant1` (service applicatif / base de données)
- **Symptôme observé :** Indisponibilité d'une instance applicative (`app-tenant1-1`) ou perte/corruption simulée de la base `postgres-tenant1`.
- **Chronologie :**
  - `T+0s` : Déclenchement de l'incident (`/kill` ou suppression du conteneur `postgres-tenant1`).
  - `T+0s à T+2s` : Bascule automatique du trafic HTTP sur l'instance saine `app-tenant1-2` par Caddy (`health_uri /health`).
  - `T+7.27s` : Exécution de `./control-plane/cloud89 restore-db tenant1` et rétablissement complet de la base de données.
- **Cause racine :** Arrêt brutal du processus Node.js (`process.exit(1)`) ou suppression accidentelle du conteneur/volume de base de données.
- **Actions correctives et préventives :** Redémarrage automatique Docker (`--restart always`), healthcheck actif Caddy (`2s`) et sauvegarde `pg_dump` externalisée permettant un RTO inférieur à 10 secondes.
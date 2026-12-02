# Preuve EX-02 — Base de Données Managée PostgreSQL (Persistance, Isolation & Quotas)

- **Exigence :** Une base est créée à la demande pour un tenant, avec un mot de passe que personne n'a choisi. Ses données survivent à la suppression de son conteneur. Sa consommation de CPU et de mémoire est bornée.
- **Commande :**
  ```bash
  ./control-plane/cloud89 backup-db tenant1 && ./control-plane/cloud89 restore-db tenant1 && \
  docker inspect postgres-tenant1 --format 'Volume={{range .Mounts}}{{.Name}}{{end}} CPU={{.HostConfig.NanoCpus}} RAM={{.HostConfig.Memory}}'
- **Sortie :** `Sauvegarde effectuée : /home/user/cloud89/backups/tenant1_latest.sql` puis `Restauration de 'tenant1' terminée en 7.27 secondes (endpoint inchangé).`
- **Mécanisme :** Instance `postgres:17-alpine` dédiée par tenant avec mot de passe généré aléatoirement (`openssl rand -hex 16`), volume persistant `vol-db-tenant1` et restauration automatisée via `pg_dump` / `psql`.
- **Limite :** Sauvegarde logique à froid entraînant un RPO égal à l'intervalle entre deux exécutions de `backup-db` (pas de réplication streaming WAL en continu).
# Preuve EX-10 — Redimensionnement Vertical à la Demande (Scaling CPU / RAM)

- **Exigence :** Un tenant peut augmenter les ressources CPU et mémoire allouées à sa base de données managée sans perte de données ni changement de point d'accès, et l'augmentation de capacité produit un gain de performance mesurable.
- **Commande :**
  ```bash
  source control-plane/.secrets/tenant1.env && \
  docker exec postgres-tenant1 pgbench -i -s 1 -U "$DB_USER" "$DB_NAME" >/dev/null 2>&1 && \
  echo "=== AVANT (0.5 CPU / 256m) ===" && \
  docker exec postgres-tenant1 pgbench -c 4 -j 2 -T 10 -U "$DB_USER" "$DB_NAME" | grep -E "latency average|tps =" && \
  ./control-plane/cloud89 scale-db tenant1 1.0 512m && sleep 2 && \
  echo "=== APRES (1.0 CPU / 512m) ===" && \
  docker exec postgres-tenant1 pgbench -c 4 -j 2 -T 10 -U "$DB_USER" "$DB_NAME" | grep -E "latency average|tps ="
- **Sortie :** A=== AVANT (0.5 CPU / 256m) ===
starting vacuum...end.
latency average = 24.113 ms
tps = 165.887558 (without initial connection time)
Base 'postgres-tenant1' redimensionnée (CPU=1.0, RAM=512m) sans changement d'endpoint.
=== APRES (1.0 CPU / 512m) ===
starting vacuum...end.
latency average = 13.424 ms
tps = 297.968058 (without initial connection time)
- **Mécanisme :** `scale-db` recrée le conteneur `postgres-tenant1` avec les nouveaux quotas cgroups (`--cpus`, `--memory`) en rattachant le volume persistant `vol-db-tenant1` et le même alias DNS.
- **Limite :** Le redimensionnement vertical nécessite un redémarrage du conteneur PostgreSQL (coupure brève de ~1 à 2 secondes pendant l'initialisation du moteur).
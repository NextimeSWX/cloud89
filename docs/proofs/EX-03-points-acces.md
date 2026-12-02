# Preuve EX-03 — Points d'Accès Fixes et Stabilité des Endpoints

- **Exigence :** Un service managé s'utilise par un point d'accès fixe, jamais par l'adresse ou le nom d'un conteneur. Le point d'accès ne change pas lorsque Cloud89 remplace ce qu'il y a derrière (restauration ou redimensionnement de base, remplacement d'instance applicative).
- **Commande :**
  ```bash
  ./control-plane/cloud89 restore-db tenant1 && curl -s http://tenant1.cloud89.localhost/db && echo ""
- **Sortie :** `Restauration de 'tenant1' terminée en 7.27 secondes (endpoint inchangé).` suivi de `{"message":"Écriture et lecture réussies dans Postgres !","total_db_entries":"1","instance":"app-tenant1-2"}`.
- **Mécanisme :** Le reverse proxy Caddy (`socle/conf.d/tenant1.conf`) expose un FQDN fixe (`http://tenant1.cloud89.localhost`) et l'application résout la base via le nom DNS interne stable `postgres-tenant1` sur `net-tenant1`.
- **Limite :** En l'absence de TLS interne (ACME désactivé en environnement `.localhost`), les échanges HTTP transitent en clair entre le client et Caddy.
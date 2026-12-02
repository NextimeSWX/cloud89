# Preuve EX-06 — Étanchéité du Plan de Contrôle entre Tenants

- **Exigence :** Un tenant ne peut consulter, modifier ou supprimer que ses propres ressources. Toute tentative d'action sur un autre tenant est refusée et journalisée dans le plan de contrôle.
- **Commande :**
  ```bash
  ./control-plane/client tenant1 status tenant2 ; echo "Exit code: $?" ; tail -n 1 control-plane/control-plane.log
- **Sortie :** `ERREUR [EX-06]` : Accès refusé. Le tenant `tenant1` n'est pas autorisé à agir sur 'tenant2'.
Exit code: 1
2026-12-02T09:52:10Z | CALLER:tenant1 | TARGET:tenant2 | ACTION:STATUS | STATUS:DENIED | Cross-tenant access forbidden
- **Mécanisme :** Le wrapper `control-plane/client` transmet l'identité de l'appelant (`--as <tenant_id>`) à `cloud89`, qui bloque et journalise toute action où `CALLER != TARGET` sans exposer le socket Docker.
- **Limite :** L'authentification repose sur un paramètre CLI déclaratif en environnement de simulation, sans jeton cryptographique OIDC/JWT par utilisateur.
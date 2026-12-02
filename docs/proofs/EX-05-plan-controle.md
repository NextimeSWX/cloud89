# Preuve EX-05 — Provisionnement Automatisé par le Plan de Contrôle et Journalisation

- **Exigence :** Un tenant demande, Cloud89 exécute : toutes les ressources des tenants (réseaux, bases, identités, instances, routes) sont créées par le script de plan de contrôle, jamais à la main et jamais dans le fichier Compose du socle. Un tenant n'accède jamais au moteur Docker. Chaque action du plan de contrôle est journalisée : qui, quoi, quand, accepté ou refusé.
- **Commande :**
  ```bash
  ./control-plane/cloud89 create tenant2 && docker ps --filter "name=tenant2" --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" && tail -n 2 control-plane/control-plane.log
- **Sortie :** `Tenant 'tenant2' déployé -> http://tenant2.cloud89.localhost` et affichage des 3 conteneurs actifs (`app-tenant2-2`, `app-tenant2-1`, `postgres-tenant2`).
- **Mécanisme :** Le script `control-plane/cloud89` orchestre la création du réseau `--internal`, de PostgreSQL, des 2 instances Node.js, du vhost Caddy (`caddy reload`) et trace chaque action dans `control-plane.log`.
- **Limite :** Plan de contrôle en Bash mono-processus sans verrou distribué (risque de concurrence si deux créations sont lancées exactement au même instant).
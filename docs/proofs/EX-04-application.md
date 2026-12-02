### Preuve EX-04 — Hébergement Applicatif Multi-Instances et Répartition de Charge
- **Exigence :** L'application d'un tenant tourne en plusieurs instances bornées en CPU et en mémoire, entre lesquelles Caddy répartit les requêtes. Elles sont joignables uniquement par Caddy, sous leur point d'accès.
- **Commande :**
  ```bash
  for i in 1 2 3 4; do curl -s http://tenant1.cloud89.localhost/; echo ""; done
  ```
- **Sortie :**
  ```text
  <h1>Cloud89 App</h1><p>Instance qui répond : <strong>app-tenant1-2</strong></p>
  <h1>Cloud89 App</h1><p>Instance qui répond : <strong>app-tenant1-2</strong></p>
  <h1>Cloud89 App</h1><p>Instance qui répond : <strong>app-tenant1-2</strong></p>
  <h1>Cloud89 App</h1><p>Instance qui répond : <strong>app-tenant1-1</strong></p>
  ```
- **Mécanisme :** Déploiement de 2 conteneurs `cloud89-app:v1` (`--cpus="0.25"`, `--memory="128m"`) attachés uniquement au réseau interne `net-tenant1` et configurés par variables d'environnement (`DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) derrière le load balancer Caddy.
- **Limite :** Le compteur `/stats` en mémoire vive (`visitCount`) est local à chaque conteneur et n'est pas partagé entre les deux réplicas.
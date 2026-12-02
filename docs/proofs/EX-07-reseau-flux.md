# Preuve EX-07 — Isolation Réseau Multi-Tenant et Matrice des Flux

- **Exigence :** Les réseaux des tenants sont étanches : aucun flux réseau n'est possible entre deux tenants (ni vers les bases, ni entre applications) ni directement vers Internet depuis les conteneurs applicatifs ; seul le reverse proxy Caddy assure le point d'entrée L7.
- **Commande :**
  ```bash
  ./tests/test-matrix.sh
- **Sortie :** === TEST DE LA MATRICE DE FLUX CLOUD89 (EX-07) ===
[OK] Client -> Caddy -> App Tenant 1 (HTTP 80) -> Attendu: ALLOW | Obtenu: ALLOW
[OK] Client -> Caddy -> App Tenant 2 (HTTP 80) -> Attendu: ALLOW | Obtenu: ALLOW
[OK] App Tenant 1 -> Postgres Tenant 1 (TCP 5432) -> Attendu: ALLOW | Obtenu: ALLOW
[OK] App Tenant 2 -> Postgres Tenant 2 (TCP 5432) -> Attendu: ALLOW | Obtenu: ALLOW
[OK] App Tenant 1 -> Postgres Tenant 2 (Inter-tenant DB) -> Attendu: DENY | Obtenu: DENY
[OK] App Tenant 1 -> App Tenant 2 (Inter-tenant App) -> Attendu: DENY | Obtenu: DENY
[OK] App Tenant 1 -> Internet (8.8.8.8:53) -> Attendu: DENY | Obtenu: DENY
[OK] App Tenant 1 -> Garage S3 interne direct (3900) -> Attendu: DENY | Obtenu: DENY
Mécanisme : Chaque tenant est isolé dans un réseau bridge Docker dédié créé avec l'option --internal (net-tenant1, net-tenant2), supprimant toute passerelle par défaut vers l'extérieur et empêchant tout routage inter-tenant ; seul cloud89-caddy est rattaché simultanément au réseau d'entrée net-ingress et aux réseaux internes des tenants pour assurer le pont HTTP L7.

Limite : L'isolation repose sur les namespaces réseau Linux et les règles iptables/netfilter gérées par le démon Docker sur un hôte unique : une élévation de privilèges ou une compromission du noyau hôte casserait le cloisonnement entre tenants.
EOF


Tu peux passer à **EX-08** (ou **EX-10** / **EX-11**) quand tu es prêt.
- **Mécanisme :** Chaque tenant est isolé dans un réseau bridge dédié créé avec `--internal` (`net-tenant1`, `net-tenant2`), sans passerelle externe ni routage inter-tenant ; seul `cloud89-caddy` fait pont L7.
- **Limite :** L'isolation repose sur les règles iptables/netfilter de l'hôte Linux ; une compromission du noyau hôte casserait le cloisonnement des namespaces réseau.
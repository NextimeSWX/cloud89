# Matrice des Flux Réseau — Cloud89 (EX-07)

| Source | Destination | Protocole / Port | Décision | Mécanisme d'application |
| :--- | :--- | :--- | :---: | :--- |
| Client externe / Hôte | `cloud89-caddy` (`:80`) | TCP / HTTP (`80`) | **AUTORISÉ** | Port mapping Docker publié sur l'hôte (`0.0.0.0:80->80`). |
| Client externe / Hôte | Conteneurs internes (`app-*`, `postgres-*`, `garage`) | Tous ports (`3000`, `5432`, `3900`) | **INTERDIT** | Aucun port publié (`ports:`) en dehors du frontal Caddy (`:80`). |
| `cloud89-caddy` | `app-tenant1-1` / `app-tenant1-2` | TCP / HTTP (`3000`) | **AUTORISÉ** | `cloud89-caddy` est attaché au réseau `net-tenant1`. |
| `cloud89-caddy` | `app-tenant2-1` / `app-tenant2-2` | TCP / HTTP (`3000`) | **AUTORISÉ** | `cloud89-caddy` est attaché au réseau `net-tenant2`. |
| `cloud89-caddy` | `cloud89-garage` (`s3.cloud89.localhost`) | TCP / HTTP (`3900`) | **AUTORISÉ** | Communication interne sur le réseau mutualisé `cloud89-socle`. |
| `app-tenant1-*` | `postgres-tenant1` | TCP (`5432`) | **AUTORISÉ** | Résolution DNS interne au réseau isolé `net-tenant1`. |
| `app-tenant2-*` | `postgres-tenant2` | TCP (`5432`) | **AUTORISÉ** | Résolution DNS interne au réseau isolé `net-tenant2`. |
| `app-tenant1-*` | `postgres-tenant2` | TCP (`5432`) | **INTERDIT** | Aucun routage ni DNS partagé entre `net-tenant1` et `net-tenant2`. |
| `app-tenant1-*` | `app-tenant2-*` | TCP (`3000`) | **INTERDIT** | Réseaux bridge distincts et isolés au niveau noyau Linux. |
| `app-tenant1-*` / `postgres-tenant1` | Internet (`8.8.8.8`, WAN) | Tous ports | **INTERDIT** | Réseau créé avec l'option `docker network create --internal`. |
| `app-tenant1-*` | `cloud89-garage` (accès direct) | TCP (`3900`, `3901`, `3903`) | **INTERDIT** | Les conteneurs tenants ne sont pas attachés à `cloud89-socle`. |
EOF
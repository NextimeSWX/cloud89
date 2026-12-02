# L1 — Offre de Service Managée Cloud89

## 1. Catalogue et Quotas par Tenant
Chaque client (tenant) souscrit à un environnement isolé comprenant :
- **Calcul Applicatif (CaaS) :** 2 instances redondantes `node:22-alpine` (`0.25 vCPU` et `128 Mo RAM` bornés par cgroups par instance, soit `0.5 vCPU` / `256 Mo` au total).
- **Base de Données Managée (PaaS) :** 1 instance dédiée `postgres:17-alpine` (`0.5 vCPU` et `256 Mo RAM` par défaut, redimensionnable à la demande jusqu'à `1.0 vCPU` / `512 Mo RAM` via `scale-db` avec coupure brève de ~1 à 2 s) avec volume persistant dédié (`vol-db-<tenant>`).
- **Stockage Objet S3 :** 1 bucket exclusif (`bucket-<tenant>`) sur Garage S3 (`4,7 GiB` utilisables sur la zone `dc1`) avec paire de clés IAM dédiée (`Access Key` / `Secret Key`).
- **Points d'accès fixes :** `http://<tenant>.cloud89.localhost` (application) et `http://s3.cloud89.localhost` (API S3).

## 2. Engagements de Service (SLA, RPO, RTO)
- **Disponibilité applicative :** Continuité de service assurée en cas de panne d'une instance grâce au double déploiement (`app-<tenant>-1` et `app-<tenant>-2`) et au healthcheck actif Caddy (`/health` toutes les `2s`).
- **RPO (Recovery Point Objective — Perte de données maximale) :** **24 heures** (sauvegarde logique quotidienne automatisée par `pg_dump` dans `backups/`).
- **RTO (Recovery Time Objective — Temps de reprise après sinistre DB) :** **moins de 15 secondes** (*valeur réelle mesurée lors des tests de validation EX-03 : **8,83 secondes** pour la recréation complète du conteneur PostgreSQL 17 et la réinjection du dump SQL, sans modification de l'endpoint interne ni de l'URL publique*).
- **Escalier de redimensionnement vertical DB (EX-10) :** Passage mesuré sous charge `pgbench` de **165,89 TPS** (`0.5 CPU / 256 Mo`, latence moyenne `24,11 ms`) à **297,97 TPS** (`1.0 CPU / 512 Mo`, latence moyenne `13,42 ms`), soit +79,6 % de débit transactionnel sans changement d'endpoint.

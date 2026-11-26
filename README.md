# Cloud89 — Plateforme Cloud Multi-Tenant Auto-Hébergée

Simulation d'un fournisseur Cloud multi-tenant (CaaS Node.js 22 + PaaS PostgreSQL 17 + Object Storage Garage S3) déployé sur un nœud unique Ubuntu 26.04 LTS avec isolation réseau et plan de contrôle dédié.

## Architecture du dépôt
- `socle/` : Infrastructure mutualisée (`Caddyfile`, `garage.toml`, `docker-compose.yml`, routes dynamiques `conf.d/`).
- `app/` : Application cliente Node.js 22 (`Dockerfile` multi-stage non-root, `index.js`, `package.json`).
- `control-plane/` : Orchestrateur administrateur (`cloud89`) et interface client cloisonnée (`client`).
- `tests/` : Validation automatisée de la matrice de flux réseau (`test-matrix.sh`).
- `docs/` : Architecture, matrice des flux, livrables contractuels (`L1` à `L3`), usage IA (`ia.md`) et preuves techniques (`proofs/EX-01` à `EX-11`).

## Démarrage rapide

### 1. Lancer le socle et construire l'image applicative
```bash
docker build -t cloud89-app:v1 ./app
docker compose -f ./socle/docker-compose.yml up -d
```

### 2. Déployer et gérer un tenant via le plan de contrôle
```bash
# Création d'un tenant complet (réseau --internal, PostgreSQL 17, 2x Node.js, vhost Caddy)
./control-plane/cloud89 create tenant1

# Consultation côté client (cloisonné à son propre périmètre)
./control-plane/client tenant1 status tenant1

# Sauvegarde, restauration chronométrée et redimensionnement vertical DB
./control-plane/cloud89 backup-db tenant1
./control-plane/cloud89 restore-db tenant1
./control-plane/cloud89 scale-db tenant1 1.0 512m
```

### 3. Exécuter les tests de conformité
```bash
./tests/test-matrix.sh
```
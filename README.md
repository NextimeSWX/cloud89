# Cloud89

Cloud89 est une plateforme Cloud multi-tenant auto-hébergée simulant trois services :

- **CaaS** : applications Node.js 22 réparties sur deux instances ;
- **PaaS** : bases PostgreSQL 17 dédiées à chaque tenant ;
- **Object Storage** : stockage compatible S3 via Garage.

Le socle fonctionne sur un seul nœud Ubuntu. Caddy sert de point d'entrée HTTP, les applications et bases de données sont cloisonnées dans des réseaux Docker internes, et un plan de contrôle administre le cycle de vie des tenants.

> Projet de démonstration technique : les données et les identifiants sont stockés dans l'environnement Docker local.

## Architecture

```text
Client
  |
  | HTTP :80
  v
cloud89-caddy
  |
  +--> net-tenant1 --> app-tenant1-1
  |                     app-tenant1-2
  |                     postgres-tenant1
  |
  +--> net-tenant2 --> app-tenant2-1
                        app-tenant2-2
                        postgres-tenant2

cloud89-garage --> stockage S3
```

- Un seul port HTTP est publié sur l'hôte : `80`.
- Chaque tenant dispose de son propre réseau Docker créé avec `--internal`.
- Les réseaux tenants n'ont aucun accès Internet ni accès direct aux autres tenants.
- Caddy est le seul proxy reliant les clients aux applications.
- Les ressources PostgreSQL utilisent des volumes Docker dédiés.

Documentation détaillée :

- [Architecture technique](docs/architecture.md)
- [Matrice des flux réseau](docs/flux-matrix.md)
- [Offre de service](docs/L1-offre-de-service.md)
- [Matrice des responsabilités](docs/L2-matrice-responsabilite.md)
- [Compte rendu d'incident](docs/L3-compte-rendu-incident.md)

## Prérequis

- Docker Engine avec le plugin Compose ;
- Bash ;
- OpenSSL ;
- `curl` ;
- `awk` ;
- accès administrateur Docker.

Vérifiez Docker :

```bash
docker --version
docker compose version
docker ps
```

## Installation

Depuis la racine du dépôt :

```bash
# Construire l'image applicative
docker build -t cloud89-app:v1 ./app

# Démarrer Caddy et Garage
docker compose -f ./socle/docker-compose.yml up -d
```

## Déploiement d'un tenant

Créer un tenant avec le plan de contrôle :

```bash
./control-plane/cloud89 create tenant1
./control-plane/cloud89 create tenant2
```

Cette opération crée :

- le réseau interne `net-<tenant>` ;
- la base `postgres-<tenant>` ;
- deux applications `app-<tenant>-1` et `app-<tenant>-2` ;
- le volume PostgreSQL `vol-db-<tenant>` ;
- la configuration Caddy du sous-domaine `<tenant>.cloud89.localhost`.

Les applications sont disponibles à ces adresses :

- <http://tenant1.cloud89.localhost>
- <http://tenant2.cloud89.localhost>

## Utilisation des services

### Application

```bash
curl http://tenant1.cloud89.localhost/
curl http://tenant1.cloud89.localhost/health
curl http://tenant1.cloud89.localhost/db
curl http://tenant1.cloud89.localhost/stats
```

Routes disponibles :

| Route     | Description                                   |
| --------- | --------------------------------------------- |
| `/`       | Affiche l'instance applicative ayant répondu  |
| `/health` | Vérifie l'état de l'application               |
| `/db`     | Insère puis compte une ligne dans PostgreSQL  |
| `/stats`  | Affiche le compteur de visites de l'instance  |
| `/kill`   | Arrête volontairement le processus applicatif |

### PostgreSQL

Sauvegarder une base :

```bash
./control-plane/cloud89 backup-db tenant1
```

Le dump est écrit dans `backups/tenant1_latest.sql`.

Restauration :

```bash
./control-plane/cloud89 restore-db tenant1
```

La restauration recrée le volume PostgreSQL puis importe le dernier dump.

Redimensionnement vertical :

```bash
./control-plane/cloud89 scale-db tenant1 1.0 512m
```

## Interface du tenant

Les commandes tenant sont exécutées avec une identité qui ne peut pas agir sur un autre tenant :

```bash
./control-plane/client tenant1 status tenant1
./control-plane/client tenant1 backup-db tenant1
./control-plane/client tenant1 restore-db tenant1
./control-plane/client tenant1 scale-db tenant1 1.0 512m
```

Une tentative entre tenants est refusée :

```bash
./control-plane/client tenant1 status tenant2
```

Toutes les opérations sont consignées dans `control-plane/control-plane.log`.

## Tests

Exécuter la matrice de flux réseau :

```bash
./tests/test-matrix.sh
```

La matrice vérifie notamment :

- l'accès HTTP vers les deux tenants ;
- l'accès applicatif à sa propre base PostgreSQL ;
- le blocage des connexions entre tenants ;
- le blocage de l'accès Internet ;
- le blocage de l'accès direct à Garage depuis les applications.

## Vérifications essentielles

Afficher les conteneurs et leurs réseaux :

```bash
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Networks}}"
```

Vérifier les ports publiés :

```bash
ss -tulpn | grep -E ':80\b|:5432\b|:3900\b'
```

Tester l'isolation réseau :

```bash
docker exec app-tenant1-1 ip route
docker exec app-tenant1-1 nc -zv -w 2 postgres-tenant2 5432
```

La seconde commande doit échouer.

## Haute disponibilité

Les deux instances de chaque tenant sont déclarées dans Caddy avec des contrôles de santé. Pour simuler une panne :

```bash
curl http://tenant1.cloud89.localhost/kill
curl http://tenant1.cloud89.localhost/health
```

Le conteneur arrêté doit être redémarré automatiquement grâce à sa politique `restart`.

Pour chronometrer le RTO :
```bash
START=$(date +%s.%N); curl -s http://tenant1.cloud89.localhost/kill > /dev/null; until curl -sf http://tenant1.cloud89.localhost/health > /dev/null; do sleep 0.1; done; END=$(date +%s.%N); echo "RTO bascule applicative : $(awk "BEGIN {printf \"%.2f\", $END - $START}") s" && docker ps --filter "name=app-tenant1" --format "table {{.Names}}\t{{.Status}}"
```

## Accès depuis Windows

Depuis un terminal Windows, un tunnel SSH peut publier le port HTTP de la VM sur le poste local :

```powershell
ssh -L 8080:127.0.0.1:80 utilisateur@127.0.0.1 -p 2222
```

Puis ouvrir :

- <http://tenant1.cloud89.localhost:8080>
- <http://tenant2.cloud89.localhost:8080>

Adaptez l'utilisateur, l'adresse SSH et le port selon votre connexion.

## Diagnostic

```bash
# Script de diagnostique du Cloud
./diag-cloud89.sh

# Test status des conteneurs
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Test santé et la répartition de charge
for i in 1 2 3 4; do curl -s http://tenant1.cloud89.localhost/health; echo ""; done

# Test PostgreSQL accepte les connexions
docker exec postgres-tenant1 pg_isready -U appuser -d appdb

# Test écriture/lecture de bout en bout via l'application
curl -s http://tenant1.cloud89.localhost/db

# Test Garage status
docker exec cloud89-garage /garage status

# Test Vérifier l'accès S3 via Caddy et les droits IAM
source control-plane/.secrets/s3-tenant1.env 2>/dev/null || source control-plane/.secrets/tenant1.env
aws --endpoint-url http://s3.cloud89.localhost --region garage s3 ls s3://bucket-tenant1/

# Test Inspecter qui est branché sur quel réseau
docker network inspect cloud89-socle net-tenant1 net-tenant2 --format '{{.Name}} : {{range .Containers}}{{.Name}} {{end}}'





#Checkup complet : 
date && \
docker ps -a --format "table {{.Names}}\t{{.Status}}" && \
echo "--- HTTP & DB ---" && \
curl -s -o /dev/null -w "Tenant1 Health: %{http_code}\n" http://tenant1.cloud89.localhost/health && \
curl -s -o /dev/null -w "Tenant1 DB: %{http_code}\n" http://tenant1.cloud89.localhost/db && \
curl -s -o /dev/null -w "Tenant2 Health: %{http_code}\n" http://tenant2.cloud89.localhost/health && \
curl -s -o /dev/null -w "Tenant2 DB: %{http_code}\n" http://tenant2.cloud89.localhost/db && \
echo "--- GARAGE S3 ---" && \
docker exec cloud89-garage /garage status 2>&1 | tail -n 3
```



Lister les conteneurs arrêtés ou redémarrant :

```bash
docker ps -a --format "table {{.Names}}\t{{.Status}}"
```

Vérifier la chaîne HTTP :

```bash
curl -i http://tenant1.cloud89.localhost/health
curl -i http://tenant1.cloud89.localhost/db
```

Consulter les journaux :

```bash
docker logs --tail 20 cloud89-caddy
docker logs --tail 20 app-tenant1-1
docker logs --tail 20 postgres-tenant1
tail -n 20 control-plane/control-plane.log
```

## Suppression

Supprimer les ressources d'un tenant :

```bash
./control-plane/cloud89 delete tenant1
```

Le volume de données PostgreSQL est conservé par ce script.

Arrêter entièrement le socle :

```bash
docker compose -f ./socle/docker-compose.yml down
```

## Preuves techniques

Les rapports de validation sont disponibles dans [docs/proofs](docs/proofs) :

- [EX-01 Stockage](docs/proofs/EX-01-stockage.md)
- [EX-02 Base de données](docs/proofs/EX-02-base-de-donnees.md)
- [EX-03 Points d'accès](docs/proofs/EX-03-points-acces.md)
- [EX-04 Application](docs/proofs/EX-04-application.md)
- [EX-05 Plan de contrôle](docs/proofs/EX-05-plan-controle.md)
- [EX-06 Étanchéité du plan de contrôle](docs/proofs/EX-06-etancheite-controle.md)
- [EX-07 Réseau et flux](docs/proofs/EX-07-reseau-flux.md)
- [EX-08 Disponibilité](docs/proofs/EX-08-disponibilite.md)
- [EX-10 Redimensionnement](docs/proofs/EX-10-redimensionnement.md)
- [EX-11 Images et secrets](docs/proofs/EX-11-images-secrets.md)

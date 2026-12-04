## Diagnostic

```bash
# Script de diagnostique du Cloud
./diag-cloud89.sh



# Temps de restauration de la DB
docker rm -f postgres-tenant1 && time ./control-plane/cloud89 restore-db tenant1

# Refus d'accès à un tenant
./control-plane/cloud89 delete tenant2 --as tenant1

# Perte d'une instance sans interruption
http://tenant1.cloud89.localhost/kill
http://tenant1.cloud89.localhost/health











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

```
#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

ERRORS=0

ok() { echo -e "  [${GREEN}OK${NC}] $1"; }
ko() { echo -e "  [${RED}KO${NC}] $1\n       ${YELLOW}-> Action : $2${NC}"; ERRORS=$((ERRORS+1)); }

echo -e "${CYAN}=====================================================${NC}"
echo -e "${CYAN}   DIAGNOSTIC COMPLET CLOUD89 - $(date '+%H:%M:%S')${NC}"
echo -e "${CYAN}=====================================================${NC}"

# 1. CONTENEURS DOCKER
echo -e "\n${CYAN}[1/5] État des conteneurs Docker${NC}"
CONTAINERS=(
  "cloud89-caddy:docker compose up -d caddy"
  "cloud89-garage:docker compose up -d garage"
  "postgres-tenant1:./control-plane/cloud89 restore-db tenant1"
  "postgres-tenant2:./control-plane/cloud89 restore-db tenant2"
  "app-tenant1-1:docker start app-tenant1-1 (ou redeploy tenant1)"
  "app-tenant1-2:docker start app-tenant1-2 (ou redeploy tenant1)"
  "app-tenant2-1:docker start app-tenant2-1 (ou redeploy tenant2)"
  "app-tenant2-2:docker start app-tenant2-2 (ou redeploy tenant2)"
)

for entry in "${CONTAINERS[@]}"; do
  NAME="${entry%%:*}"
  FIX="${entry#*:}"
  STATUS=$(docker inspect -f '{{.State.Status}}' "$NAME" 2>/dev/null)
  if [ "$STATUS" == "running" ]; then
    ok "$NAME est UP (running)"
  elif [ -z "$STATUS" ]; then
    ko "$NAME est ABSENT (supprimé)" "$FIX"
  else
    ko "$NAME est arrêté (état: $STATUS) -> logs: docker logs --tail 10 $NAME" "$FIX"
  fi
done

# 2. RÉSEAUX DOCKER & BRANCHEMENTS
echo -e "\n${CYAN}[2/5] Réseaux Docker & Attachements${NC}"
check_net() {
  local NET=$1
  local CONT=$2
  if ! docker network inspect "$NET" >/dev/null 2>&1; then
    ko "Réseau $NET manquant" "Recréer le réseau ou relancer le provisionnement"
    return
  fi
  ATTACHED=$(docker network inspect "$NET" -f '{{range .Containers}}{{.Name}} {{end}}' 2>/dev/null)
  if [[ " $ATTACHED " == *" $CONT "* ]]; then
    ok "$CONT est bien branché sur $NET"
  else
    ko "$CONT est DÉCONNECTÉ du réseau $NET" "docker network connect $NET $CONT"
  fi
}

check_net "cloud89-socle" "cloud89-caddy"
check_net "cloud89-socle" "cloud89-garage"
check_net "net-tenant1" "cloud89-caddy"
check_net "net-tenant1" "app-tenant1-1"
check_net "net-tenant1" "app-tenant1-2"
check_net "net-tenant1" "postgres-tenant1"
check_net "net-tenant2" "cloud89-caddy"
check_net "net-tenant2" "app-tenant2-1"
check_net "net-tenant2" "app-tenant2-2"
check_net "net-tenant2" "postgres-tenant2"

# 3. ENTRYPOINT CADDY & APPLICATIONS WEB
echo -e "\n${CYAN}[3/5] Reverse Proxy Caddy & Endpoints Web (/health)${NC}"
for T in tenant1 tenant2; do
  CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://${T}.cloud89.localhost/health")
  if [ "$CODE" == "200" ]; then
    # Vérifie que les 2 instances répondent (Load Balancing)
    INSTANCES=$(for i in 1 2 3 4; do curl -s "http://${T}.cloud89.localhost/health"; done | grep -o "${T}-[12]" | sort -u | wc -l)
    if [ "$INSTANCES" -ge 2 ]; then
      ok "http://${T}.cloud89.localhost/health -> HTTP 200 (Load Balancing actif sur 2 instances)"
    else
      ko "http://${T}.cloud89.localhost/health -> HTTP 200 mais UNE SEULE instance répond" "Vérifier docker ps et docker logs app-${T}-1 / app-${T}-2"
    fi
  else
    ko "http://${T}.cloud89.localhost/health -> ÉCHEC (HTTP $CODE)" "Vérifier cloud89-caddy (docker logs cloud89-caddy) et les apps ${T}"
  fi
done

# 4. BASES DE DONNÉES POSTGRESQL
echo -e "\n${CYAN}[4/5] Bases de données PostgreSQL & Route /db${NC}"
for T in tenant1 tenant2; do
  if docker exec "postgres-${T}" pg_isready -U appuser -d appdb >/dev/null 2>&1; then
    ok "postgres-${T} accepte les connexions SQL (port 5432)"
  else
    ko "postgres-${T} ne répond pas à pg_isready" "./control-plane/cloud89 restore-db ${T}"
  fi

  DB_RESP=$(curl -s --max-time 3 "http://${T}.cloud89.localhost/db")
  if echo "$DB_RESP" | grep -q "total_db_entries"; then
    ok "Lecture/Écriture App -> Postgres (${T}) OK"
  else
    ko "Échec App -> Postgres sur /db (${T}) : $DB_RESP" "Vérifier mot de passe dans control-plane/.secrets/${T}.env ou lancer restore-db ${T}"
  fi
done

# 5. STOCKAGE OBJET GARAGE S3
echo -e "\n${CYAN}[5/5] Stockage Objet Garage S3${NC}"
if docker exec cloud89-garage /garage status 2>/dev/null | grep -q "HEALTHY"; then
  ok "Nœud Garage S3 interne est HEALTHY"
else
  ko "Nœud Garage S3 non sain ou arrêté" "docker restart cloud89-garage && docker exec cloud89-garage /garage status"
fi

S3_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://s3.cloud89.localhost/")
if [ "$S3_CODE" == "403" ] || [ "$S3_CODE" == "200" ]; then
  ok "Endpoint public http://s3.cloud89.localhost joignable via Caddy (HTTP $S3_CODE)"
else
  ko "Endpoint public http://s3.cloud89.localhost injoignable (HTTP $S3_CODE)" "Vérifier le routage S3 dans Caddyfile et le réseau cloud89-socle"
fi

# RÉSUMÉ FINAL
echo -e "\n${CYAN}=====================================================${NC}"
if [ "$ERRORS" -eq 0 ]; then
  echo -e "${GREEN}   BILAN : 100% OPÉRATIONNEL (0 anomalie détectée)${NC}"
else
  echo -e "${RED}   BILAN : $ERRORS ANOMALIE(S) DÉTECTÉE(S) — Voir [KO] ci-dessus${NC}"
fi
echo -e "${CYAN}=====================================================${NC}"

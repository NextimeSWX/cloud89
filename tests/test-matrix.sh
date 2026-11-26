#!/bin/bash

echo "=== TEST DE LA MATRICE DE FLUX CLOUD89 (EX-07) ==="

test_flux() {
    local desc="$1"
    local expected="$2"
    shift 2

    if "$@" >/dev/null 2>&1; then
        result="ALLOW"
    else
        result="DENY"
    fi

    if [ "$result" == "$expected" ]; then
        echo "[OK] $desc -> Attendu: $expected | Obtenu: $result"
    else
        echo "[FAIL] $desc -> Attendu: $expected | Obtenu: $result"
    fi
}

# --- FLUX AUTORISÉS ---
test_flux "Client -> Caddy -> App Tenant 1 (HTTP 80)" "ALLOW" \
    curl -sf http://tenant1.cloud89.localhost/health

test_flux "Client -> Caddy -> App Tenant 2 (HTTP 80)" "ALLOW" \
    curl -sf http://tenant2.cloud89.localhost/health

test_flux "App Tenant 1 -> Postgres Tenant 1 (TCP 5432)" "ALLOW" \
    docker exec app-tenant1-1 node -e "require('net').connect(5432,'postgres-tenant1').on('connect',()=>process.exit(0)).on('error',()=>process.exit(1))"

test_flux "App Tenant 2 -> Postgres Tenant 2 (TCP 5432)" "ALLOW" \
    docker exec app-tenant2-1 node -e "require('net').connect(5432,'postgres-tenant2').on('connect',()=>process.exit(0)).on('error',()=>process.exit(1))"

# --- FLUX INTERDITS ---
test_flux "App Tenant 1 -> Postgres Tenant 2 (Inter-tenant DB)" "DENY" \
    docker exec app-tenant1-1 node -e "const s=require('net').connect(5432,'postgres-tenant2');s.setTimeout(1500);s.on('connect',()=>process.exit(0));s.on('timeout',()=>process.exit(1));s.on('error',()=>process.exit(1))"

test_flux "App Tenant 1 -> App Tenant 2 (Inter-tenant App)" "DENY" \
    docker exec app-tenant1-1 node -e "const s=require('net').connect(3000,'app-tenant2-1');s.setTimeout(1500);s.on('connect',()=>process.exit(0));s.on('timeout',()=>process.exit(1));s.on('error',()=>process.exit(1))"

test_flux "App Tenant 1 -> Internet (8.8.8.8:53)" "DENY" \
    docker exec app-tenant1-1 node -e "const s=require('net').connect(53,'8.8.8.8');s.setTimeout(1500);s.on('connect',()=>process.exit(0));s.on('timeout',()=>process.exit(1));s.on('error',()=>process.exit(1))"

test_flux "App Tenant 1 -> Garage S3 interne direct (3900)" "DENY" \
    docker exec app-tenant1-1 node -e "const s=require('net').connect(3900,'cloud89-garage');s.setTimeout(1500);s.on('connect',()=>process.exit(0));s.on('timeout',()=>process.exit(1));s.on('error',()=>process.exit(1))"

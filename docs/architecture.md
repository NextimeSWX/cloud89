# Architecture Technique — Plateforme Cloud89

## 1. Vue d'ensemble (Single-Node Multi-Tenant)
La plateforme Cloud89 simule un fournisseur Cloud multi-tenant (CaaS + PaaS + Object Storage) sur un nœud unique Ubuntu 26.04 LTS hébergé sous VirtualBox.

```text
                        [ Client / Utilisateur ]
                                   │ (HTTP :80 uniquement)
                                   ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ RÉSEAU SOCLE : cloud89-socle (Mutualisé Provider)                       │
│                                                                         │
│   ┌───────────────────────────┐       ┌─────────────────────────────┐   │
│   │      cloud89-caddy        │──────▶│       cloud89-garage        │   │
│   │  (Caddy 2 - Reverse Proxy │ :3900 │ (Garage v2.5.0 - Stockage   │   │
│   │   L7 + Load Balancer)     │       │  Objet S3 + IAM par tenant) │   │
│   └──────┬─────────────┬──────┘       └─────────────────────────────┘   │
└──────────┼─────────────┼────────────────────────────────────────────────┘
           │             │ (Ponts L7 dédiés par réseau interne)
           ▼             ▼
┌─────────────────────┐ ┌─────────────────────┐
│ RÉSEAU net-tenant1  │ │ RÉSEAU net-tenant2  │   (--internal : sans
│                     │ │                     │    accès Internet direct)
│ ┌─────────────────┐ │ │ ┌─────────────────┐ │
│ │  app-tenant1-1  │ │ │ │  app-tenant2-1  │ │   CaaS Node.js 22
│ │  app-tenant1-2  │ │ │ │  app-tenant2-2  │ │   (0.25 CPU / 128 Mo)
│ └────────┬────────┘ │ │ └────────┬────────┘ │
│          │ :5432    │ │          │ :5432    │
│ ┌────────▼────────┐ │ │ ┌────────▼────────┐ │
│ │postgres-tenant1 │ │ │ │postgres-tenant2 │ │   PaaS PostgreSQL 17
│ │ (vol-db-tenant1)│ │ │ │ (vol-db-tenant2)│ │   (0.5 CPU / 256 Mo)
│ └─────────────────┘ │ │ └─────────────────┘ │
└─────────────────────┘ └─────────────────────┘
```

## 2. Choix technologiques et séparation des couches
- **Socle mutualisé (`socle/docker-compose.yml`) :** Ne contient que les services d'infrastructure communs (`caddy:2` et `dxflrs/garage:v2.5.0`) reliés au bridge `cloud89-socle`. Seul le port TCP `80` est publié sur l'hôte.
- **Isolation réseau (`--internal`) :** Chaque tenant dispose de son propre réseau bridge isolé (`net-tenant1`, `net-tenant2`), coupé d'Internet et des autres tenants. Caddy est rattaché à chaque réseau tenant pour assurer le routage par sous-domaine (`http://<tenant>.cloud89.localhost`).
- **Plan de contrôle (`control-plane/cloud89` & `client`) :** Pilote le cycle de vie des tenants sans exposer le socket Docker aux clients, applique les cgroups (`--cpus`, `--memory`), contrôle l'appartenance des ressources et journalise chaque opération dans `control-plane.log`.
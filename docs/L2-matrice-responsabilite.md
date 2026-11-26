# L2 — Matrice de Responsabilité Partagée (Cloud89 vs Client)

| Composant / Périmètre | Fournisseur (Cloud89) | Client (Tenant) |
| :--- | :---: | :---: |
| **VM Hôte, OS Ubuntu, Docker Engine & Réseaux virtuels** | **Responsable** | — |
| **Socle mutualisé (Caddy 2, Garage S3, port 80)** | **Responsable** | — |
| **Isolation réseau (`--internal`) et pare-feu inter-tenant** | **Responsable** | — |
| **Plan de contrôle (`cloud89`, `client`) et journal d'audit** | **Responsable** | — |
| **Moteur PostgreSQL 17, volume persistant, backup & restore** | **Responsable** | — |
| **Schéma SQL, requêtes applicatives et données stockées** | — | **Responsable** |
| **Code source de l'application (`app/index.js`) et dépendances** | — | **Responsable** |
| **Respect du contrat d'exécution (`/health`, variables d'env, non-root)** | **Contrôle / Valide** | **Responsable** |
| **Secrets d'infrastructure (mots de passe DB, clés IAM Garage)** | **Génère & Injecte** | **Protège dans son code** |
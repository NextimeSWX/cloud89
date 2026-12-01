# L2 — Matrice de Responsabilité Partagée (Service : Base de Données Managée PostgreSQL)

## 1. Justification du choix du service
Le service **Base de Données Managée PostgreSQL 17 (PaaS)** est retenu car il concentre la criticité maximale des données métier des tenants (persistance, intégrité transactionnelle, sauvegardes et confidentialité) et illustre le déplacement de la frontière de responsabilité entre l'hébergeur et le client.

## 2. Matrice de responsabilité couche par couche (Cloud89 vs Client)

| Couche / Périmètre | Fournisseur (Cloud89) | Client (Tenant) | Qui répond en cas d'incident ? |
| :--- | :---: | :---: | :--- |
| **Hôte physique / VM & OS Ubuntu** | **Assure** (maintenance, ressources) | — | **Cloud89** (panne matérielle ou saturation hôte). |
| **Réseau & Isolation (`net-<tenant>`)** | **Assure** (`--internal`, DNS interne) | — | **Cloud89** (fuite inter-tenant ou perte de routage). |
| **Logiciel du service (`postgres:17`)** | **Assure** (déploiement, quotas CPU/RAM) | — | **Cloud89** (crash du conteneur ou indisponibilité moteur). |
| **Mises à jour moteur & images** | **Assure** (montée de version de l'image) | — | **Cloud89** (vulnérabilité critique de l'image de base). |
| **Sauvegardes & Restauration** | **Assure** (`pg_dump` quotidien, `restore-db`) | **Vérifie** l'intégrité métier | **Cloud89** sur le respect du RTO (`7,27 s`) et RPO (`24 h`). |
| **Données, schéma SQL & requêtes** | — | **Assure** (tables, index, données) | **Client** (suppression logique `DROP TABLE`, requête lente). |
| **Accès & Secrets (`DB_PASSWORD`)** | **Génère** aléatoirement à la création | **Protège** dans son code/env | **Client** si fuite dans son code ; **Cloud89** si fuite socle. |

## 3. Comparaison avec l'équivalent AWS : Amazon RDS (PostgreSQL)

| Critère | Cloud89 (PostgreSQL Managé) | Amazon RDS for PostgreSQL |
| :--- | :--- | :--- |
| **Isolation réseau** | Réseau Docker bridge dédié (`--internal`) sans sortie Internet. | Subnet privé dédié au sein d'un VPC, filtré par Security Groups (`TCP 5432`). |
| **Gestion des accès** | Mot de passe généré (`openssl`), injecté par variables d'environnement. | Authentification par mot de passe géré (Secrets Manager) ou IAM Database Auth. |
| **Sauvegarde & Reprise** | Export logique à froid (`pg_dump`) sur l'hôte (`RTO 7,27 s`, `RPO 24 h`). | Snapshots automatisés sur S3 + archivage continu des WAL (*Point-In-Time Recovery*, `RPO ~5 min`). |
| **Haute disponibilité** | Instance unique redémarrée (`--restart always`) ou restaurée manuellement. | Option **Multi-AZ** avec réplique synchrone et bascule DNS automatique en 60–120 s. |
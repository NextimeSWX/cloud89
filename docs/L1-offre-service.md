1. # L1 — Offre de Service Cloud89

## 1. Catalogue des services

Le catalogue décrit les prestations disponibles à la souscription.

| Service | Type | Description | Capacité |
| :--- | :--- | :--- | :--- |
| **Hébergement applicatif** | CaaS — *Container as a Service* | Déploiement de l'application conteneurisée en haute disponibilité avec 2 instances actives. | 0,5 vCPU et 256 Mo de RAM au total, avec répartition automatique de la charge. |
| **Base de données managée** | PaaS — *Platform as a Service* | Base PostgreSQL dédiée, prête à l'emploi, sauvegardée et supervisée par Cloud89. | 0,5 vCPU / 256 Mo de RAM, extensible à 1 vCPU / 512 Mo de RAM à la demande. |
| **Stockage objet S3** | PaaS — stockage | Espace de stockage isolé (bucket), compatible avec l'API S3 et sécurisé par des clés d'accès. | Selon les besoins du tenant. |

## 2. Engagements de service

Les engagements ci-dessous constituent le SLA (*Service Level Agreement*) proposé aux clients.

| Indicateur | Engagement |
| :--- | :--- |
| **Haute disponibilité** | Zéro coupure en cas de crash d'un conteneur applicatif ; bascule automatique en moins de 3 secondes. |
| **RPO — perte maximale de données** | 24 heures, grâce à une sauvegarde quotidienne automatisée. |
| **RTO — remise en service de la base de données** | Moins de 15 secondes garanties ; 2,83 secondes constatées lors des mesures. |
| **Isolation garantie** | Chaque client dispose de son propre réseau privé étanche, sans accès aux ressources des autres clients. |

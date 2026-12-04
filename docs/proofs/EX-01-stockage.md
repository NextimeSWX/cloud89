# Preuve EX-01 — Isolation du Stockage Objet S3 Multi-Tenant

- **Exigence :** Chaque tenant dispose d'un espace de stockage et de sa propre identité. Avec l'identité du `tenant1`, il est impossible de lire ou d'écrire dans l'espace du `tenant2`.
- **Commande :**
  ```bash
  echo "Donnee confidentielle tenant1" > /tmp/secret-t1.txt && \
  AWS_ACCESS_KEY_ID="GK72b3cae94c2e2c81e1e4dadd" \
  AWS_SECRET_ACCESS_KEY="96a86ddb218968edfecc95718765556c650e3176ecffcb6e4c6d31999cc50b0b" \
  aws --endpoint-url http://s3.cloud89.localhost --region garage s3 cp /tmp/secret-t1.txt s3://bucket-tenant1/secret.txt && \
  AWS_ACCESS_KEY_ID="GK72b3cae94c2e2c81e1e4dadd" \
  AWS_SECRET_ACCESS_KEY="96a86ddb218968edfecc95718765556c650e3176ecffcb6e4c6d31999cc50b0b" \
  aws --endpoint-url http://s3.cloud89.localhost --region garage s3 ls s3://bucket-tenant2/
  ```
- **Sortie :** `upload: ../../../tmp/secret-t1.txt to s3://bucket-tenant1/secret.txt` puis `An error occurred (AccessDenied) when calling the ListObjectsV2 operation: Forbidden: Operation is not allowed for this key.`
- **Mécanisme :** Garage v2.5.0 isole chaque bucket (`bucket-tenant1`, `bucket-tenant2`) via des clés IAM dédiées (`key-tenant1` autorisée uniquement en `RWO` sur `bucket-tenant1` via `garage bucket allow`).
- **Limite :** Déploiement mono-nœud (`replication_factor = 1` sur un disque local) sans réplication multi-disques ni chiffrement KMS côté serveur.
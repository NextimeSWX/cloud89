# Preuve EX-08 — Haute Disponibilité Applicative et Bascule Automatique

- **Exigence :** La perte brutale d'une instance applicative n'interrompt pas le service du tenant : le reverse proxy bascule le trafic vers l'instance saine et l'orchestrateur redémarre automatiquement le conteneur défaillant.
- **Commande :**
  ```bash
  curl -s http://tenant1.cloud89.localhost/killhttp://tenant1.cloud89.localhost/kill && for i in 1 2 3 4; do curl -s http://tenant1.cloud89.localhost/health http://tenant1.cloud89.localhost/health; echo ""; done
- **Sortie :** `RTO bascule applicative : 1.69 s
NAMES           STATUS
app-tenant1-2   Up 1 second
app-tenant1-1   Up 3 seconds
- **Mécanisme :** Caddy vérifie `/health` toutes les `2s` (`health_interval 2s`) et bascule instantanément sur l'instance survivante pendant que Docker (`--restart always`) relance automatiquement le conteneur arrêté.
- **Limite :** Les requêtes HTTP déjà en cours de traitement sur l'instance tuée au moment précis du `process.exit(1)` sont interrompues.
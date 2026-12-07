# Politiques RLS : darts

> État au 2026-12-07.

## Résumé

**Aucune politique RLS n'existe**, parce qu'il n'y a aucune table dans le projet Supabase. Les données de l'application sont locales (SQLite) et ne quittent l'appareil que par le partage en direct.

## Partage en direct (Realtime)

Le partage passe par des canaux de diffusion nommés `darts-share:<code>`, sans connexion utilisateur ni stockage.

| Contrôle | État |
|---|---|
| Authentification | Aucune : le client utilise la clé publique (publishable) |
| Autorisation par canal | Non vérifiée dans le dépôt : aucune politique sur `realtime.messages` n'est versionnée |
| Confidentialité du code | Le code de partage est court : quiconque le connaît peut rejoindre le canal |

**Risque :** une personne qui connaît le code peut lire les messages de la session et en envoyer. Les données sont des scores de fléchettes : sensibilité faible, mais le risque existe.

**À faire :**
1. Vérifier dans le tableau de bord Supabase si les canaux privés (*private channels*) sont exigés.
2. Si oui, versionner la politique correspondante et allonger le code de partage.
3. Si non, décider si le risque est accepté et le noter ici.

## Clé publique

La clé publiée dans le client est prévue pour être publique. Elle ne protège rien : la protection repose sur les politiques RLS, et ici sur l'absence totale de données serveur.

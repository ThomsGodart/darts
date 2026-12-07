# Schéma : darts

> État au 2026-12-07, d'après le dépôt. Source de vérité : `lib/storage/app_database.dart` (Drift) et `supabase/config.toml`.

## Vue d'ensemble

Deux endroits touchent aux données, et ils ne se ressemblent pas :

| Où | Technologie | Contenu | Persistant |
|---|---|---|---|
| Appareil (fichier `darts`) | SQLite via Drift, `schemaVersion = 4` | Sessions, journal d'événements, joueurs, réglages | Oui |
| Supabase (projet `darts_points_counter`) | Realtime, diffusion (*broadcast*) | Messages de partage d'une session en direct | Non : rien n'est stocké |

**Supabase ne contient aucune table.** Le dossier `supabase/` ne comporte que `config.toml` : pas de dossier `migrations/`, et `config.toml` renvoie à un `./seed.sql` absent du dépôt.

## Base locale (Drift)

| Table | Clé | Rôle |
|---|---|---|
| `sessions` | `id` (auto-incrément) | Une session de jeu, créée à l'ouverture |
| `session_events` | `(session_id, seq)` | Journal de la session : un événement par ligne, dans l'ordre |
| `players` | `id` (auto-incrément) | Catalogue des joueurs, avec archivage et indicateur « a déjà joué » |
| `settings` | `key` | Réglages, une ligne par clé |

Le fichier SQLite s'appelle `darts`. Sur le web, il passe par un worker WebAssembly placé dans `web/` (voir README).

## Diffusion Realtime (Supabase)

| Élément | Valeur |
|---|---|
| Canal | `darts-share:<code>` (code de partage) |
| Évènement | `share` |
| Persistance | Aucune : message relayé, pas écrit |
| Authentification | Aucune : pas de connexion utilisateur |

Source : `lib/share/supabase_share_transport.dart`.

## Points d'attention

- Le schéma local évolue par migrations Drift : voir [MIGRATIONS.md](MIGRATIONS.md).
- Le modèle de données détaillé est dans [DATA-MODEL.md](DATA-MODEL.md).
- Aucune règle d'accès côté serveur n'existe, puisqu'il n'y a pas de table Supabase : voir [RLS-POLICIES.md](RLS-POLICIES.md).

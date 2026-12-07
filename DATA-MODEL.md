# Modèle de données : darts

> État au 2026-12-07. Les types exacts sont dans `lib/storage/app_database.dart` et `supabase/migrations/` ; le contenu JSON des événements est défini dans `lib/session/`.

## Entités locales

### Session (`sessions` → `StoredSession`)

| Champ | Type | Contrainte |
|---|---|---|
| `id` | entier | clé primaire, auto-incrément |
| `createdAt` | date-heure | défaut : instant de création |
| `uid` | texte (UUID) | unique ; même valeur sur tous les appareils d'un compte |
| `dirty` | booléen | défaut `true` : modifiée depuis le dernier envoi au compte |
| `inAccount` | booléen | défaut `false` : session du compte connecté (envoyée ou reçue) ; une partie jouée avant la connexion reste sur l'appareil |

Une session est une coquille : son contenu est entièrement porté par son journal.

### Événement de session (`session_events` → `StoredEvent`)

| Champ | Type | Contrainte |
|---|---|---|
| `sessionId` | entier | référence `sessions.id` |
| `seq` | entier | position dans le journal, à partir de 0 |
| `type` | texte | type d'événement (ex. `session_ended`) |
| `payload` | texte | champs de l'événement, en JSON |
| `recordedAt` | date-heure | défaut : instant d'enregistrement |

Clé primaire : `(sessionId, seq)`. Le journal est en **ajout seul** : on n'édite pas un événement passé, on ajoute le suivant. L'état d'une session se reconstruit en rejouant son journal (`lib/session/journal.dart`).

### Joueur (`players` → `StoredPlayer`)

| Champ | Type | Contrainte |
|---|---|---|
| `id` | entier | clé primaire, auto-incrément |
| `name` | texte | obligatoire |
| `archived` | booléen | défaut `false` |
| `hasPlayed` | booléen | défaut `false` |
| `uid` | texte (UUID) | unique ; c'est l'id du joueur dans les journaux |
| `dirty` | booléen | défaut `true` |

### Réglage (`settings` → `StoredSetting`)

| Champ | Type | Contrainte |
|---|---|---|
| `key` | texte | clé primaire |
| `value` | texte | obligatoire |

### Suppression à synchroniser (`sync_deletions` → `StoredDeletion`)

| Champ | Type | Contrainte |
|---|---|---|
| `uid` | texte | clé primaire : le `uid` de la session ou du joueur supprimé |
| `kind` | texte | `session` ou `player` |

## Entités du compte (Supabase)

Un **compte** (Supabase Auth, facultatif) possède ses **joueurs** et ses **sessions**. Une ligne serveur reprend une ligne locale sous le même `uid` ; une session y est son journal entier (`events`, JSON). Détail des colonnes : [SCHEMA.md](SCHEMA.md).

## Relations

```
sessions 1 ──── n session_events   (session_id, seq)
players            (indépendante ; nommés dans les journaux par uid)
settings           (indépendante)
sync_deletions     (indépendante)

auth.users 1 ──── n public.players    (owner_id)
auth.users 1 ──── n public.sessions   (owner_id)
```

## Données personnelles

| Donnée | Où | Pourquoi | Durée |
|---|---|---|---|
| Noms des joueurs, scores | Appareil ; compte s'il existe | Le jeu, l'historique, les stats | Jusqu'à suppression (session, joueur, compte) |
| Email, identifiant Google | Supabase Auth | Se connecter | Tant que le compte existe |

## Vocabulaire

- Le domaine s'appelait « soirée » avant la migration 3 : les noms `soirees` et `soiree_events` ont disparu, voir [MIGRATIONS.md](MIGRATIONS.md).
- Un événement de fin de session s'appelle `session_ended` (anciennement `soiree_ended`).

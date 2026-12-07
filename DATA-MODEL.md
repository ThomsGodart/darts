# Modèle de données : darts

> État au 2026-12-07. Les types exacts sont dans `lib/storage/app_database.dart` ; le contenu JSON des événements est défini dans `lib/session/`.

## Entités locales

### Session (`sessions` → `StoredSession`)

| Champ | Type | Contrainte |
|---|---|---|
| `id` | entier | clé primaire, auto-incrément |
| `createdAt` | date-heure | défaut : instant de création |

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

### Réglage (`settings` → `StoredSetting`)

| Champ | Type | Contrainte |
|---|---|---|
| `key` | texte | clé primaire |
| `value` | texte | obligatoire |

## Relations

```
sessions 1 ──── n session_events   (session_id, seq)
players            (indépendante)
settings           (indépendante)
```

## Vocabulaire

- Le domaine s'appelait « soirée » avant la migration 3 : les noms `soirees` et `soiree_events` ont disparu, voir [MIGRATIONS.md](MIGRATIONS.md).
- Un événement de fin de session s'appelle `session_ended` (anciennement `soiree_ended`).

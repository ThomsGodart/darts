# Modèle de données : darts

> État au commit `cde9629` (branche v1.6). Les types exacts sont dans `lib/storage/app_database.dart` et `supabase/migrations/` ; le contenu JSON des événements est défini dans `lib/session/`.

## Entités locales

### Session (`sessions` → `StoredSession`)

| Champ | Type | Contrainte |
|---|---|---|
| `id` | entier | clé primaire, auto-incrément |
| `createdAt` | date-heure | défaut : instant de création |
| `uid` | texte (UUID) | unique ; même valeur sur tous les appareils d'un compte |
| `dirty` | booléen | défaut `true` : modifiée depuis le dernier envoi au compte |
| `inAccount` | booléen | défaut `false` : session du compte connecté (envoyée ou reçue) ; une partie jouée avant la connexion reste sur l'appareil |
| `fromFriend`, `hidden` | booléens | défaut `false` : session d'un ami (lecture seule) ; masquée par moi. Posés par la synchronisation (ticket 19) : un ami ne la modifie ni ne la reprend, il la masque |
| `ownerAccount` | texte, nul | compte de l'ami qui l'a enregistrée ; nul pour mes sessions |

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
| `avatarIcon`, `avatarColor` | texte, nuls | ids d'icône et de couleur ; nul : tirés de l'id du joueur. Synchronisés ; jamais dans un journal (ADR 0013) |
| `friendAccount`, `linkedTo` | texte, nuls | `friendAccount` : ami, posé par la liste d'amis du serveur et effacé quand l'ami en sort (le joueur reste, local) ; `linkedTo` : lien « Lier à un ami », posé avec l'archivage du joueur local |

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

## Amis et sessions partagées (v1.6)

> Le **serveur** est écrit (`supabase/migrations/20261215000000_friends.sql`, relu, **pas encore appliqué au projet distant**, ticket 17) et le serveur en mémoire des tests l'imite (`lib/sync/in_memory_server.dart`). Le client est fait : joueur propre lié au serveur (`claim_own_player`, id jamais changé par une fusion), écran Amis, synchro des sessions d'amis, « Lier à un ami », retrait d'un ami. Les colonnes locales sont dans la base v7. Décisions : [ADR 0012](docs/adr/0012-friends-read-the-sessions-they-played-in.md) (amis), [ADR 0013](docs/adr/0013-avatars-are-ids-on-players.md) (avatars). Colonnes : [SCHEMA.md](SCHEMA.md), section « Avatars, amis, sessions partagées (v1.6) ».

### Entités nouvelles ou changées

- **Joueur** : gagne un **avatar** (`avatarIcon`, `avatarColor`, ids ; nul = tiré de l'id). Un joueur peut être un **ami** (`friendAccount` posé) : son id est le joueur propre de l'ami, son nom et son avatar viennent du compte de l'ami. Un joueur local **lié** à un ami (`linkedTo`) est archivé ; ses anciennes parties s'affichent sous l'ami, sur mes appareils seulement.
- **Session** : peut venir d'un ami (`fromFriend` vrai ; `ownerAccount` = son compte, nul une fois ce compte supprimé) : enregistrée par lui, lue ici, jamais modifiée ni envoyée d'ici ; je peux la **masquer** (`hidden`), pour moi seul. Côté serveur, une session partagée dont le propriétaire supprime son compte reste, **sans propriétaire** (`owner_id` nul), en lecture seule pour tous, lisible par les amis qui la lisaient.
- **Profil** (serveur) : lie un compte à son joueur propre, une fois. C'est lui, pas la métadonnée `player_id`, qui décide qui lit quoi.
- **Code d'ami** (serveur) : un par compte, permanent ; « Changer de code » le remplace (code divulgué), l'ancien ne marche plus.
- **Demande d'amitié** (serveur) : B a saisi le code de A ; A accepte ou refuse.
- **Amitié** (serveur) : une ligne par paire de comptes ; l'un ou l'autre la retire.
- **Partage de session** (serveur) : la session S de A est lisible par B. Posé par le serveur quand le joueur propre de B est dans le journal de S et que A et B sont amis à l'écriture de S. Survit au retrait de l'ami.

### Relations (serveur)

```
auth.users 1 ──── 0..1 profiles          (user_id)
profiles   n ──── 1 players               (user_id, player_id) → (owner_id, id)
auth.users 1 ──── 0..1 friend_codes      (user_id)
auth.users n ──── n auth.users            friend_requests (from_user → to_user)
auth.users n ──── n auth.users            friendships (user_low, user_high)
sessions   1 ──── n session_shares ──── 1 auth.users   (l'ami qui lit)
auth.users 0..1 ── n sessions            (owner_id ; nul : propriétaire supprimé, session gardée pour ses amis)
players    clé (owner_id, id) : le même id peut exister chez plusieurs comptes (un ami)
```

### Invariants

1. Un id de joueur est le joueur propre d'au plus un compte (`profiles.player_id` unique), et ce lien ne change plus.
2. Seul le propriétaire écrit une session ; une session sans propriétaire n'est écrite par personne ; un ami ne change que `hidden` sur sa propre ligne de partage.
3. Le journal n'est jamais réécrit pour un ami ni pour « Lier à un ami » (alias `linkedTo`), et plus pour une fusion de même nom : deux joueurs de même nom restent deux (ADR 0008 et 0012, amendés le 2026-12-08).
4. Une session d'ami n'est jamais envoyée par l'appareil qui la reçoit.
5. Une session sans propriétaire existe tant qu'au moins un ami la lit (une ligne `session_shares`) ; la dernière partie, elle est supprimée.

### Données personnelles (ajouts v1.6)

| Donnée | Où | Qui la voit | Pourquoi | Base légale | Durée |
|---|---|---|---|---|---|
| Liens d'amitié et demandes | Supabase | Les deux comptes concernés | Partager les sessions jouées ensemble | Exécution du service demandé (ajout d'un ami) | Jusqu'au retrait de l'ami ou à la suppression d'un des comptes |
| Nom et avatar du joueur propre | Supabase (`players`) | Mes amis ; celui à qui j'envoie une demande | Me reconnaître dans leurs joueurs | Exécution du service | Tant que le compte existe |
| Sessions jouées ensemble (noms tels que tapés par celui qui a enregistré, dont le sien ; scores) | Supabase ; appareils de l'ami | Chaque ami qui y joue | Son historique et ses stats | Exécution du service (pour l'ami) ; garder l'historique de l'ami après la suppression du compte de celui qui a enregistré : intérêt légitime de l'ami (ses propres parties), à confirmer par la revue juridique | Jusqu'à suppression de la session par celui qui l'a enregistrée. Reste chez l'ami après un retrait d'amitié **et après la suppression du compte de celui qui l'a enregistrée** (son nom tel que tapé et ses scores y restent) ; disparaît quand plus aucun ami ne la lit |
| Code d'ami | Supabase | Qui reçoit le code | Ajouter un ami | Exécution du service | Tant que le compte existe, ou jusqu'à « Changer de code » |
| Essais de code d'ami : un enregistrement (compte, instant) par code faux saisi et par demande envoyée (`friend_code_attempts`) | Supabase | Personne (serveur) | Freiner la recherche de codes (10 par heure) | Intérêt légitime (sécurité) | Les lignes de plus d'un jour sont supprimées à chaque appel de `request_friend` par ce compte (pas de purge planifiée : sans nouvel appel, elles restent jusqu'à la suppression du compte, qui les efface par cascade) |

L'email n'est jamais montré à un ami. Une personne sans compte jouée par un ami (nom tapé sur son téléphone) apparaît chez les autres amis de la session : c'est déjà le cas sur les écrans pendant la partie ; la politique de confidentialité doit le dire.

Supprimer son compte efface ses joueurs, son profil, son code, ses demandes, ses amitiés et ses sessions que personne d'autre ne lit. Une session jouée avec un ami reste dans l'historique de cet ami, avec le nom tel qu'il a été tapé : la politique de confidentialité et la confirmation de suppression doivent le dire.

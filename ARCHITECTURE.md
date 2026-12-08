# Architecture : darts

> État au commit `cde9629` (branche v1.6, étape 15 du cycle), d'après le code. Le serveur des amis (`supabase/migrations/20261215000000_friends.sql`) est écrit mais **pas appliqué** au projet Supabase hébergé (ticket 17) ; tout ce qui suit sur les amis décrit le client et la migration, pas un serveur en service. Décisions : ADR 0011 à 0014. Données : [SCHEMA.md](SCHEMA.md), [DATA-MODEL.md](DATA-MODEL.md), [MIGRATIONS.md](MIGRATIONS.md), [RLS-POLICIES.md](RLS-POLICIES.md). Glossaire : [CONTEXT.md](CONTEXT.md).

## Contexte

Une app Flutter (Android, iOS, web, desktop) qui compte les points aux fléchettes, d'abord hors ligne. Un compte facultatif garde l'historique sur plusieurs appareils ; à partir de la v1.6, des amis reçoivent les sessions jouées ensemble (côté serveur : migration écrite, pas appliquée).

```mermaid
flowchart LR
  P[Joueurs autour de la cible] --> App[App darts<br/>Flutter + SQLite]
  App -- "Auth, PostgREST (RLS)" --> SB[(Supabase<br/>Auth, Postgres)]
  App -- "Realtime broadcast<br/>(partage en direct)" --> RT[Supabase Realtime]
  App -- "connexion Google" --> G[Google]
  App -- "plantages" --> FC[Firebase Crashlytics]
  App2[App d'un ami] -- "ses sessions partagées<br/>(migration non appliquée)" --> SB
```

## Composants

```mermaid
flowchart TB
  subgraph UI[Écrans]
    shell[shell/ : MainShell, barre du bas]
    home[home/] --- setup[setup/] --- game[game/]
    history[history/] --- stats[stats/]
    account[account/ : Mon compte, accueil]
    friendsUI[friends/ : Amis]
    settingsUI[settings/]
  end
  subgraph Domain[Domaine, sans Flutter]
    session[session/ : journal, fold, règles, stats]
  end
  subgraph Infra
    storage[storage/ : Drift]
    sync[sync/ : SyncEngine, CloudStore]
    share[share/ : diffusion]
    l10n[l10n/ : ARB]
  end
  UI --> session
  UI --> l10n
  session --> storage
  account --> sync
  friendsUI --> sync
  sync --> storage
  sync --> SB[(Supabase)]
  share --> RT[Realtime]
```

| Module | Rôle | Interface vers les autres | Dépend de |
|---|---|---|---|
| `lib/session/` | Domaine : journal d'événements, fold en état, règles des jeux, stats, catalogue de joueurs (interface) | `Session`, `SessionRepository`, `PlayerCatalog`, `GameConfig` | rien (Dart pur) |
| `lib/storage/` | SQLite par Drift : sessions, journal, joueurs, réglages, côté appareil de la synchro | `DriftSessionRepository`, `DriftPlayerCatalog`, `DriftSettingsStore`, `DriftSyncStore implements SyncLocal` | `session/`, `sync/cloud.dart` |
| `lib/sync/` | Synchro compte ↔ appareil : pousser les lignes sales, tirer les changements (ADR 0008) | `SyncEngine.run(accountId)`, `CloudStore` (Supabase ou mémoire) | `supabase_flutter` |
| `lib/account/` | Connexion, joueur propre, état de la synchro, écrans de compte | `AccountGateway`, `AccountController` | `sync/`, `session/` |
| `lib/friends/` | Code d'ami (`friend_code.dart`), demandes, liste d'amis, écran Amis ; « Lier à un ami » est dans Réglages > Joueurs (`settings/players_screen.dart`) | `FriendsGateway` (Supabase ou mémoire), `FriendsScreen` | `account/`, `sync/`, `qr_flutter` (affichage du QR) |
| `lib/shell/` | Barre du bas Jouer, Historique, Stats, chaque onglet gardant son défilement (ADR 0014) | `MainShell` | écrans |
| `lib/share/` | Session en direct sur un canal de diffusion (ADR 0006) | `ShareTransport`, `SessionShare` | Realtime |
| `lib/settings/` | Réglages de l'appareil | `AppSettings` (ChangeNotifier) sur `SettingsStore` | `storage/` |
| `lib/l10n/` | Textes fr et en, générés par `flutter gen-l10n` (ADR 0011) | `context.l10n` | `flutter_localizations`, `intl` |
| `lib/home/`, `setup/`, `game/`, `history/`, `stats/`, `ui/`, `theme/` | Écrans et thème | widgets | `session/`, `settings/`, `l10n/` |

## Flux de données

- **Une partie.** Une saisie devient un événement ajouté au journal (`session/`) ; l'état est le fold du journal ; `storage/` écrit l'événement et marque la session sale.
- **Synchro (ADR 0008).** Au démarrage connecté, après connexion, en arrière-plan, à la demande. `SyncEngine.run` : pousse joueurs, sessions jouées connecté, suppressions ; tire ce qui a changé depuis le curseur (horodatage serveur). Une session est une ligne JSON.
- **Amis (ADR 0012).** Ordre d'une synchro (`SyncEngine.run`, `lib/sync/sync_engine.dart`) : pousser (dont les drapeaux « masquée ») ; lire les changements depuis le curseur (les siens et, par la RLS, les sessions des amis), la liste d'amis (`my_friends()`) et la liste des partages (`session_shares`) **avant** de rien appliquer, pour qu'un échec laisse l'appareil intact ; puis appliquer les amis, les joueurs, les sessions et enfin les partages (ce qui n'y est plus quitte l'appareil). Le serveur décide seul du partage : un trigger lit les joueurs du journal et les amitiés.

```mermaid
sequenceDiagram
  participant A as Téléphone d'Ana
  participant S as Supabase
  participant B as Téléphone de Bob
  A->>S: upsert sessions (journal avec l'id du joueur propre de Bob)
  S->>S: trigger share_session : Bob est ami et dans le journal
  S-->>S: session_shares (session, Bob)
  B->>S: my_friends(), puis sessions changées depuis le curseur
  S-->>B: la session d'Ana (RLS : partagée avec Bob)
  B->>B: stockée avec from_friend, owner_account = Ana, lecture seule
  B->>S: update session_shares set hidden = true (s'il la masque)
```

## Navigation (ADR 0014)

`Navigator` gardé ; `MainShell` (`lib/shell/main_shell.dart`) = `NavigationBar` + onglets Jouer, Historique, Stats, masquée pendant une partie. Nouvelle session en trois étapes (`SetupScreen`). Lien d'ami `https://thomsgodart.github.io/darts/?friend=CODE` (aussi dans le QR ; `?ami=CODE` est lu aussi : `lib/friends/friend_code.dart`) : en v1.6 il ouvre l'**app web**, qui lit le code au démarrage et le propose une fois connecté ; dans l'app mobile on tape le code. Pas de scanner dans l'app, pas de feuille de partage (le lien se copie).

## Réglages

Sur l'appareil seulement, table `settings`, par `AppSettings` (`lib/settings/app_settings.dart`). Clés listées dans [SCHEMA.md](SCHEMA.md) ; une clé stockée n'est jamais renommée. Le choix de saisie fait pendant une partie va dans la config de la partie (ADR 0003), pas dans le réglage.

## Langues (ADR 0011)

Textes dans `lib/l10n/app_fr.arb` (modèle) et `app_en.arb`. Le domaine ne produit pas de phrases. Les données stockées (tags de jeux, noms dans les journaux) ne sont pas traduites. Réglage `locale` : système, fr, en ; une langue d'appareil autre donne l'anglais.

## Secrets et configuration

| Valeur | Où | Par environnement |
|---|---|---|
| URL Supabase, clé publiable | `lib/backend.dart`, surchargeables par `--dart-define=SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY` | Publiques par conception ; la protection est la RLS |
| Ids clients OAuth Google | `--dart-define=GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID` | Au build ; pas des secrets |
| Secret client Google, clé `service_role` | Console Supabase uniquement | Jamais dans le dépôt ni l'app |
| Firebase | `lib/firebase_options.dart` (identifiants publics) | — |
| Fichiers de liens d'app (`assetlinks.json`, `apple-app-site-association`) **plus tard** | Racine du domaine personnalisé (`.scratch/infra-migration/spec.md`), pas en v1.6 | Empreinte SHA-256 de la clé de signature Play |

Aucun secret serveur n'est nécessaire à la v1.6 : toute la logique d'amis est en SQL (fonctions `security definer`), sans Edge Function.

## Risques connus

- Curseur de synchro par horodatage : une transaction longue peut écrire une ligne datée avant un curseur déjà avancé. Décidé : tirer depuis le curseur moins une minute (ADR 0012).
- Une session partagée survit à la suppression du compte de celui qui l'a enregistrée (sans propriétaire, lecture seule) : son nom tel que tapé reste chez ses amis (ADR 0012, DATA-MODEL.md).
- Le partage en direct reste public pour qui connaît le code (ADR 0006).
- La copie gardée d'une session en direct et la même session reçue d'un ami font deux entrées ; la statistique évite de compter les deux par une comparaison de forme et de scores, qui reste une heuristique pour le Cricket et les jeux sans score final (`.scratch/v1.6-comptes-amis/issues/25-follow-ups.md`).
- **La migration des amis n'est pas appliquée** au projet hébergé (ticket 17) : jusqu'à son application, les envois de joueurs échouent en « serveur pas prêt » et les chemins Supabase des amis n'ont jamais été essayés contre un vrai serveur.

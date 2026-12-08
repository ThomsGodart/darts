# Architecture : darts

> Brouillon, 2026-12-08 (étape 5 du cycle v1.6). Décrit l'état actuel et, marqué **prévu (v1.6)**, ce que les ADR 0011 à 0014 ajoutent. Données : [SCHEMA.md](SCHEMA.md), [DATA-MODEL.md](DATA-MODEL.md), [MIGRATIONS.md](MIGRATIONS.md), [RLS-POLICIES.md](RLS-POLICIES.md). Glossaire : [CONTEXT.md](CONTEXT.md).

## Contexte

Une app Flutter (Android, iOS, web, desktop) qui compte les points aux fléchettes, d'abord hors ligne. Un compte facultatif garde l'historique sur plusieurs appareils ; à partir de la v1.6, des amis reçoivent les sessions jouées ensemble.

```mermaid
flowchart LR
  P[Joueurs autour de la cible] --> App[App darts<br/>Flutter + SQLite]
  App -- "Auth, PostgREST (RLS)" --> SB[(Supabase<br/>Auth, Postgres)]
  App -- "Realtime broadcast<br/>(partage en direct)" --> RT[Supabase Realtime]
  App -- "connexion Google" --> G[Google]
  App -- "plantages" --> FC[Firebase Crashlytics]
  App2[App d'un ami] -- "ses sessions partagées<br/>(prévu v1.6)" --> SB
```

## Composants

```mermaid
flowchart TB
  subgraph UI[Écrans]
    shell[MainShell : barre du bas<br/>prévu v1.6]
    home[home/] --- setup[setup/] --- game[game/]
    history[history/] --- stats[stats/]
    account[account/ : Mon compte, accueil]
    friendsUI[friends/ : Amis, prévu v1.6]
    settingsUI[settings/]
  end
  subgraph Domain[Domaine, sans Flutter]
    session[session/ : journal, fold, règles, stats]
  end
  subgraph Infra
    storage[storage/ : Drift]
    sync[sync/ : SyncEngine, CloudStore]
    share[share/ : diffusion]
    l10n[l10n/ : ARB, prévu v1.6]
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
| `lib/friends/` **prévu (v1.6)** | Code d'ami, demandes, liste d'amis, « Lier à un ami » | `FriendsGateway` (Supabase ou mémoire), `FriendsController` | `account/`, `sync/`, `qr_flutter` (affichage du QR, approuvé) |
| `lib/share/` | Session en direct sur un canal de diffusion (ADR 0006) | `ShareTransport`, `SessionShare` | Realtime |
| `lib/settings/` | Réglages de l'appareil | `AppSettings` (ChangeNotifier) sur `SettingsStore` | `storage/` |
| `lib/l10n/` **prévu (v1.6)** | Textes fr et en, générés par `flutter gen-l10n` (ADR 0011) | `context.l10n` | `flutter_localizations`, `intl` |
| `lib/home/`, `setup/`, `game/`, `history/`, `stats/`, `ui/`, `theme/` | Écrans et thème | widgets | `session/`, `settings/`, `l10n/` |

## Flux de données

- **Une partie.** Une saisie devient un événement ajouté au journal (`session/`) ; l'état est le fold du journal ; `storage/` écrit l'événement et marque la session sale.
- **Synchro (ADR 0008).** Au démarrage connecté, après connexion, en arrière-plan, à la demande. `SyncEngine.run` : pousse joueurs, sessions jouées connecté, suppressions ; tire ce qui a changé depuis le curseur (horodatage serveur). Une session est une ligne JSON.
- **Amis (prévu, ADR 0012).** Ordre d'une synchro : pousser (dont les drapeaux « masquée ») ; tirer la liste d'amis (`my_friends()`), puis les joueurs, puis les sessions (les siennes et, par la RLS, celles des amis), puis la liste des partages (`session_shares`) pour retirer ce qui n'est plus partagé. Le serveur décide seul du partage : un trigger lit les joueurs du journal et les amitiés.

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

## Navigation (prévu, ADR 0014)

`Navigator` gardé ; `MainShell` = `NavigationBar` + `IndexedStack` (Jouer, Historique, Stats). Nouvelle session en trois routes poussées. Lien d'ami `…/darts/?ami=CODE` (aussi dans le QR) : en v1.6 il ouvre l'**app web**, qui lit le code au démarrage ; dans l'app mobile on tape le code. Pas de scanner dans l'app.

## Réglages

Sur l'appareil seulement, table `settings`, par `AppSettings` (`lib/settings/app_settings.dart`). Clés listées dans [SCHEMA.md](SCHEMA.md) ; une clé stockée n'est jamais renommée. Le choix de saisie fait pendant une partie va dans la config de la partie (ADR 0003), pas dans le réglage.

## Langues (prévu, ADR 0011)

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
- La copie gardée d'une session en direct et la même session reçue d'un ami font deux entrées.

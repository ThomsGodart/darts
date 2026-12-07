# Play Console — Data safety (aligné privacy in-app)

Answer the questionnaire to match `assets/privacy_fr.txt`, Crashlytics crashes-only, session sharing, and optional accounts (docs/adr/0008).

## Data collected

| Type | Collected? | Notes |
|---|---|---|
| Personal info: email address | **Yes, optional** | Only when the user creates an account (or signs in with Google). Purpose: account management, app functionality. Linked to the user |
| App activity: other user-generated content (game history, player names) | **Yes, optional** | Only with an account: sessions and players are synced to it. Purpose: app functionality. Linked to the user |
| App activity without an account | No | Sessions stay on device. A shared session is relayed live (Supabase Realtime broadcast), never stored: ephemeral processing |
| Financial info | No | No IAP / ads |
| Location | No | |
| Crash logs | **Yes** (when Crashlytics configured) | Technical crash reports only |
| Diagnostics / performance | No beyond crash reports | No Analytics SDK events |
| Device ids | Possibly via Crashlytics | As required by Firebase Crashlytics |

## Purposes

- **Account data**: account management, app functionality (history and stats on every device).
- **Crashlytics**: app functionality / stability.
- **Not used for**: advertising, marketing, personalisation, analytics.

## Sharing

- Account data and synced games are hosted by Supabase (processor), not shared with third parties.
- Google sign-in is processed by Google.
- Crash data processed by Google Firebase when Crashlytics is enabled.
- No sale of data. No ads SDK.

## Security practices

- Data encrypted in transit (TLS to Supabase and Firebase).
- Users can delete their account in the app (Réglages > Compte > Supprimer mon compte), which erases its server data at once.
- **Account deletion URL** (required): `https://thomsgodart.github.io/darts/privacy.html#delete-account`.
- Local data is erased by uninstalling the app.

## Declarations to tick carefully

- App does **not** require an account: data collection is optional.
- Collect crash logs: yes (production with Firebase wired).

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

## Planned for v1.6: friends (docs/adr/0012)

Not live yet. When friends ship, update the form and `web/privacy.html` (both languages) as follows.

| Type | Change |
|---|---|
| Personal info: name | The account's own player name, and its avatar (icon and colour ids), become visible to the account's friends and to anyone the user sends a friend request to. Optional, linked to the user |
| App activity: other user-generated content | A session recorded by a friend in which the user's own player appears is stored in the friend's account and read by the user. A session the user records is readable by each friend who played in it, including the names the user typed for the others in it. Optional, linked to the user |
| Social: friend list | New: who the user's friends are, and pending requests. Purpose: app functionality |
| Security: wrong friend codes entered | Account id and time, kept 1 day, to slow down guessing. Not shown to anyone |

- **Sharing.** Still none with third parties. Data goes from one user to another only between accounts that both agreed to be friends (one sent a request with the other's code, the other accepted).
- **Deletion.** Deleting the account removes its players, profile, friend code, requests, friendships, and the sessions it recorded that no friend reads. **A session played with a friend stays in that friend's history** (on the server, without an owner, read-only), including the deleted user's name as they typed it and their scores; it is erased once no friend reads it any more. Sessions recorded by a friend stay in the friend's account. The privacy page (both languages) and the delete-account confirmation must say so.
- **Unfriending** keeps already shared sessions readable by the former friend; the privacy page must say so.
- The email address is never shown to friends.

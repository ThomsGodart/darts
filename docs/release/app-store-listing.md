# App Store (iOS) listing — draft

Bundle id: `com.godart.darts` (iOS project aligned with Android). Privacy manifest: `ios/Runner/PrivacyInfo.xcprivacy`.

## FR

- Nom (30) : Darts — compteur fléchettes
- Sous-titre (30) : X01, Cricket et 8 autres jeux
- Mots-clés (100) : fléchettes,darts,501,x01,cricket,score,compteur,killer,shanghai,checkout,scoreboard
- Texte promotionnel : Gratuit, sans pub, sans compte. Tout fonctionne hors ligne.
- Description : reprendre `play-listing-fr.md` (description complète).

## EN

- Name: Darts — dart scorekeeper
- Subtitle: X01, Cricket and 8 more games
- Keywords: darts,scorekeeper,501,x01,cricket,score,counter,killer,shanghai,checkout,scoreboard
- Description: reuse `play-listing-en.md`.

## App Privacy ("nutrition label")

- Tracking: no.
- Data collected, only when the user creates an optional account: **Contact Info > Email Address** and **User Content > Gameplay Content** (session history, player names), both linked to the user, used for App Functionality, not for tracking. Matches `ios/Runner/PrivacyInfo.xcprivacy`. Account deletion is in the app (Réglages > Compte).
- Without an account: nothing collected by the app itself. Crash reports (Crashlytics) would be "Diagnostics > Crash data, not linked to identity, not used for tracking" **only once Firebase is configured for iOS** (it is not today: `lib/firebase_options.dart` has `isConfigured = false`).
- A session shared with another device is relayed (Supabase Realtime) and not stored.
- Privacy policy URL: `https://thomsgodart.github.io/darts/privacy.html`.
- Age rating: 4+ (no objectionable content, no user-generated public content).

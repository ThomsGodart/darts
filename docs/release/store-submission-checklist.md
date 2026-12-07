# Store submission checklist (what only a human can do)

Nothing here has been done by the automated review. Each line needs the owner.

## Accounts and legal

- [ ] Google Play Console developer account (one-time fee; identity verification; a personal account created after Nov 2023 must run a closed test with 12 testers for 14 days before production access).
- [ ] Apple Developer Program account (annual fee) if the iOS app is to be published.
- [ ] A public **contact email** for the store listings and the privacy policy. Today the policy points to GitHub Issues (`https://github.com/ThomsGodart/darts/issues`). Stores accept it, but an email is expected. Add it to `web/privacy.html`, `assets/privacy_fr.txt` and the listings.
- [ ] Legal review of `web/privacy.html` and `assets/privacy_fr.txt` (GDPR frame; the publisher's identity, hosting and legal notice, "mentions légales", are required in France for a public service run by an individual: name or pseudonym, hosting provider, contact). Not legal advice.
- [ ] Decide on a licence for the repository (none today: all rights reserved).
- [ ] Declare the app as non-commercial / the right trader status in Play (a free app without ads can still be asked).

## Signing and secrets (never commit)

- [ ] Create the Android upload keystore outside the repo; copy `android/key.properties.example` to `android/key.properties` (gitignored). Back up the keystore and its passwords.
- [ ] Enable Play App Signing; build with `flutter build appbundle --release` and upload the AAB. Keep `applicationId` `com.godart.darts`.
- [ ] iOS: create the App ID `com.godart.darts`, a signing certificate and a provisioning profile; set the Team in Xcode. Add `ios/Runner/PrivacyInfo.xcprivacy` to the Runner target if Xcode shows it missing (it is referenced in the project already).
- [ ] Firebase Crashlytics (optional): create the project, add `android/app/google-services.json` (gitignored), run `flutterfire configure`, set `DefaultFirebaseOptions.isConfigured = true`. If skipped, the Data safety form must say "no data collected" instead of "crash logs".
- [ ] Supabase: the project behind `lib/backend.dart` is the maintainer's. Check that its plan limits (Realtime concurrent connections and messages per second) fit the expected use, and that no table or storage is exposed with the publishable key. The channel is public by design (ADR 0006): a guessable six-digit code is an accepted risk.

## Accounts backend (docs/adr/0008)

- [ ] Do every step of `.scratch/accounts/issues/05-console-setup.md`: apply `supabase/migrations/` to the project (`supabase db push`), create the Google OAuth clients (web, Android with the upload **and** Play App Signing SHA-1, iOS), configure Supabase's Google provider and URL settings, and build with `--dart-define=GOOGLE_WEB_CLIENT_ID=...` (and `GOOGLE_IOS_CLIENT_ID` for iOS, plus its reversed id as a URL scheme in `ios/Runner/Info.plist`).
- [ ] Run the three RLS checks at the end of `RLS-POLICIES.md` against the real project.
- [ ] Supabase sends confirmation and reset emails with a low hourly limit on its default mailer: set a custom SMTP sender before launch.
- [ ] App Store guideline 4.8: an app that offers Google sign-in must also offer an equivalent privacy-focused login, such as Sign in with Apple. Email and password may not be enough for review. Decide before submitting to Apple; not built.
- [ ] Give App Review and the Play pre-launch report a test account (email and password) in the review notes.

## Store content

- [ ] Take 4 to 8 phone screenshots (portrait and landscape; no real names) and, for iOS, 6.9" and 6.5" sets; optionally tablet.
- [ ] Paste the listings from `docs/release/play-listing-fr.md` / `play-listing-en.md` / `app-store-listing.md`.
- [ ] Fill the Play Data safety form from `docs/release/play-data-safety.md` and the App Privacy answers from `app-store-listing.md`.
- [ ] Enter the privacy policy URL `https://thomsgodart.github.io/darts/privacy.html` (deploys with the web build from `main`).
- [ ] Content rating questionnaire (expected: everyone / 4+).
- [ ] Run the manual smoke test at the end of `docs/release/android-1.0.0.md` on a real phone, and the two-phone share validation in `.scratch/shared-session/issues/02-device-validation.md`.

## Before pressing publish

- [ ] CI green on the release branch (`.github/workflows/ci.yml`), then merge to `main` yourself.
- [ ] Bump `version:` in `pubspec.yaml` (build number must grow for each upload) and `lib/app_version.dart`.
- [ ] Rehearse the rollback: keep the previous AAB; Play lets you halt a staged rollout. Use a staged rollout (for example 10 %).
- [ ] Optional: a custom domain for the web version (today `thomsgodart.github.io/darts/`); `robots.txt` and `sitemap.xml` in `web/` only take effect at a domain root, so with a project page they are inert.

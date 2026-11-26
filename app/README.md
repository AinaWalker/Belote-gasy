# Belote Gasy — app

Flutter app (Android first, iOS-ready) built on the rules engine in [`packages/engine`](../packages/engine).

```bash
flutter pub get
flutter test
flutter run
```

## Languages

The interface is in **French** and **Malagasy** (FR / MG button at the top right, or in Settings).
Texts live in `lib/l10n/app_fr.arb` and `lib/l10n/app_mg.arb`. `flutter gen-l10n` (or `flutter pub get`)
regenerates the matching Dart code in `lib/l10n/gen/`.

Flutter ships no built-in translations for Malagasy, so the widgets' internal texts (accessibility labels,
system buttons) fall back to French (`lib/l10n/malagasy_fallback.dart`).

## Installing the APK on an Android phone

The easiest way, from the phone: the repository's **Releases** page (also visible in the GitHub mobile app).

- Latest `staging` build: release **staging-latest**, file `belote-gasy-staging.apk`.
- Latest `main` build: release **main-latest**, file `belote-gasy-main.apk`.

Direct link (signed in to GitHub):
`https://github.com/AinaWalker/Belote-gasy/releases/download/staging-latest/belote-gasy-staging.apk`

Open the downloaded APK and allow installs from this source if Android asks.

Every PR also produces an APK under **Actions** → **android** workflow → **Artifacts** (a zip file, only visible in
a browser).

This APK is signed with the debug key: fine for testing, not for the Play Store. Publishing will need a dedicated
signing key.

## Regenerating the launcher icon

```bash
python3 tool/generate_icons.py
```

# Belote Gasy — application

Application Flutter (Android d'abord, iOS prêt) qui s'appuie sur le moteur de règles
[`packages/engine`](../packages/engine).

```bash
flutter pub get
flutter test
flutter run
```

## Langues

L'interface est en **français** et en **malgache** (bouton FR / MG en haut à droite).
Les textes sont dans `lib/l10n/app_fr.arb` et `lib/l10n/app_mg.arb` ; le code Dart
correspondant (`lib/l10n/gen/`) est régénéré par `flutter gen-l10n` (ou `flutter pub get`).

Flutter ne fournit pas de traductions intégrées pour le malgache : les textes internes
des widgets (accessibilité, boutons système) utilisent alors le français
(`lib/l10n/malagasy_fallback.dart`).

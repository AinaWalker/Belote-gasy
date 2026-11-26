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

## Installer l'APK sur un téléphone Android

Le plus simple, depuis le téléphone : page **Releases** du dépôt (visible aussi dans
l'application mobile GitHub).

- Dernière version de `staging` : release **staging-latest**, fichier `belote-gasy-staging.apk`.
- Dernière version de `main` : release **main-latest**, fichier `belote-gasy-main.apk`.

Lien direct (connecté à GitHub) :
`https://github.com/AinaWalker/Belote-gasy/releases/download/staging-latest/belote-gasy-staging.apk`

Ouvrir l'APK téléchargé et autoriser l'installation depuis cette source si Android le demande.

Chaque PR produit aussi un APK dans l'onglet **Actions** → workflow **android** → section
**Artifacts** (fichier zip, visible seulement dans un navigateur).

Cet APK est signé avec la clé de débogage : il convient pour tester, pas pour le Play Store
(une clé de signature dédiée sera nécessaire pour la publication).

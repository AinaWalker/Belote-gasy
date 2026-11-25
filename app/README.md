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

Chaque PR et chaque merge sur `staging` ou `main` qui touche l'app construit un APK
(workflow `android`).

1. Sur GitHub, onglet **Actions** → workflow **android** → dernière exécution réussie.
2. En bas de la page, section **Artifacts** : télécharger `belote-gasy-apk` (un fichier zip).
3. Décompresser, ouvrir `belote-gasy-<commit>.apk` et autoriser l'installation
   depuis cette source si Android le demande.

Cet APK est signé avec la clé de débogage : il convient pour tester, pas pour le Play Store
(une clé de signature dédiée sera nécessaire pour la publication).

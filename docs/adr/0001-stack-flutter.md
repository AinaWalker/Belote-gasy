# ADR 0001 — Stack: Flutter + pure Dart engine

- **Status**: accepted
- **Date**: 2026-11-25

## Context

- Mobile app for Giretra (Malagasy belote), **Android first**, iOS possibly later.
- **Bilingual French / Malagasy** interface.
- **SDD + TDD** method: the rules engine must be quick to test, with no UI.
- Likely target: entry-level Android phones.

## Options compared

| Criterion | Flutter (Dart) | React Native + Expo (TS) | Kotlin Multiplatform |
|---|---|---|---|
| Android + iOS, one codebase | ✅ | ✅ | ⚠️ separate iOS UI or Compose MP |
| Card animations | ✅ own rendering engine | ✅ with Reanimated | ✅ Compose |
| TDD of the engine | ✅ `dart test`, pure package | ✅ Vitest / Jest | ✅ JVM tests |
| Low-end phones | ✅ (APK ~15–20 MB) | ⚠️ depends on the libraries | ✅ the lightest |
| Malagasy (`mg`) | ⚠️ not in the built-in localisations, so a delegate falls back to `fr` | ✅ i18next | ✅ Android resources |
| Future multiplayer server | ✅ shared Dart | ✅ shared Node | ✅ shared Ktor |

## Decision

**Flutter**, with the rules engine in a **pure Dart package** (`packages/engine`) that does not depend on Flutter.

## Consequences

- The engine is fully tested test-first with `dart test`, independently of the UI.
- The same engine can run on a server (multiplayer) without a rewrite.
- A `LocalizationsDelegate` falls back to `fr` for the Material widgets when the language is `mg`.
- The app's texts go through ARB files (`app_fr.arb`, `app_mg.arb`).

## Layout

```
specs/            # game spec (source of truth)
packages/engine/  # pure Dart engine + tests
app/              # Flutter app (Android first, iOS-ready)
docs/adr/         # architecture decisions
```

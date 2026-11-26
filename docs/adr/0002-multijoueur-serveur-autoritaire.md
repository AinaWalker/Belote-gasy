# ADR 0002 — Multijoueur : serveur autoritaire en Dart

- **Statut** : proposé (à valider)
- **Date** : 2026-11-26
- **Plan détaillé** : [`docs/plans/multijoueur.md`](../plans/multijoueur.md)

## Contexte

- Aujourd'hui, on joue seul contre 3 robots. Toute la partie tourne sur le téléphone (`TableGame`).
- Objectif : jouer à 2, 3 ou 4 humains, sur des téléphones différents (les places vides sont prises par des robots).
- Public : surtout à Madagascar. Téléphones Android d'entrée de gamme, données mobiles parfois lentes, chères ou
  coupées.
- Aux cartes, **chacun ne doit voir que sa main**. Si un téléphone reçoit les mains des autres, une application
  modifiée peut tricher.

## Options comparées

| Critère | A. Pair à pair (Wi-Fi local / Bluetooth) | B. Base temps réel (Firebase, Supabase) | C. Serveur de jeu Dart (retenu) |
|---|---|---|---|
| Jouer à distance | ❌ même pièce seulement | ✅ | ✅ |
| Mains cachées (anti-triche) | ❌ un téléphone fait l'hôte et voit tout | ⚠️ seulement avec des fonctions serveur | ✅ le serveur ne donne à chacun que sa main |
| Réutiliser le moteur `giretra_engine` | ✅ | ❌ règles à réécrire en JS/SQL | ✅ le même code Dart, déjà testé (163 tests) |
| Coût | Gratuit | Gratuit au début, puis à l'usage | Petit serveur (~5–10 €/mois au début) |
| Réseau faible | ✅ pas d'internet | ⚠️ SDK lourds | ✅ messages minuscules (WebSocket) |
| Travail | Moyen (découverte, hôte) | Moyen | Moyen à élevé (serveur à héberger) |

## Décision proposée

**Option C : un serveur de jeu autoritaire écrit en Dart**, qui réutilise `packages/engine` tel quel.

- Le **serveur est la seule source de vérité** :
  - il mélange, coupe et distribue ;
  - il vérifie chaque action ;
  - il calcule les points.
- Chaque téléphone reçoit **seulement sa vue** : sa main, les cartes posées, les annonces, le score, le nombre de cartes
  des autres.
- Les échanges passent par **WebSocket chiffré (`wss://`)**, en JSON compact.
- L'application garde **le même écran de table**. Elle parle à une « session de jeu » : locale (robots, comme
  aujourd'hui) ou distante (serveur).

## Conséquences

- Le moteur doit savoir **se sérialiser** (JSON) et produire une **vue par joueur**.
- Il faut un nouveau dossier `server/` et un package partagé `packages/protocol` (types des messages).
- Il faut héberger, surveiller et payer un petit serveur, avec un environnement de **staging** et un de **prod**.
- La coupe interactive (R-DEAL-02) devient nécessaire : un humain coupe pour les autres.
- Le mode solo hors ligne reste disponible sans réseau.

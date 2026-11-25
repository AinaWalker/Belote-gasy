# Spécifications — Giretra (Belote malgache)

Ce dossier est la **source de vérité** du projet (Spec-Driven Development).

## Méthode : SDD + TDD

1. **Spec** — chaque règle est écrite ici avec un identifiant stable (`R-DEAL-02`, `R-SCORE-05`…).
   Aucun code n'est écrit pour une règle qui n'existe pas dans la spec.
2. **Exemples** — chaque règle importante a des exemples concrets (`EX-…`) au format
   *Étant donné / Quand / Alors*, validés par l'expert du jeu.
3. **Tests (rouge)** — chaque exemple devient un test automatisé qui cite l'ID de la règle
   et échoue d'abord.
4. **Code (vert)** — le minimum de code pour faire passer le test, puis refactor.
5. **Source de vérité** — en cas de doute, le code du moteur de référence `giretra/giretra` fait foi
   (voir [`decisions.md`](decisions.md)).

## Fichiers

| Fichier | Rôle |
|---|---|
| [`giretra-rules.md`](giretra-rules.md) | Règles du jeu numérotées + exemples (spec du moteur) |
| [`decisions.md`](decisions.md) | Source de vérité (code de référence giretra), écarts doc/code, choix propres à l'app |
| [`vocabulary.md`](vocabulary.md) | Termes de jeu en français et en malgache |
| [`source/giretra-regles-synthese.md`](source/giretra-regles-synthese.md) | Synthèse d'origine (giretra.com/fr/learn) |

## Statut

| Version | Statut |
|---|---|
| v0.1 | Brouillon initial |
| v0.2 | Réponses de l'expert intégrées (Q-01, 07, 08, 12, 13, 17) — reste Q-06, Q-10, Q-18, Q-19 |
| v0.3 | Q-06, Q-18, Q-19 tranchées — reste Q-10 |
| v1.0 | Toutes les questions tranchées |
| v2.0 | Réécrite à partir du code de référence giretra |
| **v2.1** | R-BID-06 alignée sur le code de référence, EX-BID-16 remis dans l'ordre de parole, EX-BID-18 ajouté |

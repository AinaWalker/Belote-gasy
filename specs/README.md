# Specifications — Malagasy belote

This folder is the project's **source of truth** (Spec-Driven Development).

## Method: SDD + TDD

1. **Spec**: every rule is written here with a stable id (`R-DEAL-02`, `R-SCORE-05`…). No code is written for a
   rule that is not in the spec.
2. **Examples**: every important rule has concrete examples (`EX-…`) in *Given / When / Then* form, validated
   by the game expert.
3. **Tests (red)**: every example becomes an automated test that cites the rule id and fails first.
4. **Code (green)**: the minimum code to make the test pass, then refactor.
5. **Source of truth**: when in doubt, the code of the reference implementation wins
   (see [`decisions.md`](decisions.md) and [`CREDITS.md`](../CREDITS.md)).

## Files

| File | Role |
|---|---|
| [`rules.md`](rules.md) | Numbered game rules + examples (engine spec) |
| [`decisions.md`](decisions.md) | Source of truth (reference implementation), doc/code gaps, app-specific choices |
| [`vocabulary.md`](vocabulary.md) | Game terms in French and Malagasy |
| [`multiplayer.md`](multiplayer.md) | Local multiplayer rules (`R-MP-…`): room, dice teams, turn timer, views, connection |
| [`protocol.md`](protocol.md) | Phone ↔ host messages (`P-…`), the same over every transport |

## Status

| Version | Status |
|---|---|
| v0.1 | First draft |
| v0.2 | Expert answers included (Q-01, 07, 08, 12, 13, 17); Q-06, Q-10, Q-18, Q-19 still open |
| v0.3 | Q-06, Q-18, Q-19 settled; Q-10 still open |
| v1.0 | All questions settled |
| v2.0 | Rewritten from the reference implementation's code |
| v2.1 | R-BID-06 aligned with the reference code, EX-BID-16 put back in speaking order, EX-BID-18 added |
| **v2.2** | Play turns counter-clockwise (R-SETUP-03), examples mirrored East ↔ West; spec written in English |

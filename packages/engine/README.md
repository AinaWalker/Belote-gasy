# belote_engine

Giretra rules engine in **pure Dart** (no Flutter dependency). Every implemented rule maps to an id in
[`specs/giretra-rules.md`](../../specs/giretra-rules.md).

```bash
dart pub get
dart test
```

| Area | Rules | Status |
|---|---|---|
| Players, cards, deck, cut, dealing, gathering | `R-SETUP`, `R-DEAL` | ✅ |
| Modes, card order and values | `R-MODE`, `R-CARD` | ✅ |
| Negotiation | `R-BID` | ✅ |
| Trick play, card points | `R-PLAY`, `R-SCORE-01` | ✅ |
| Scoring, capot, end of match | `R-SCORE`, `R-CAPOT`, `R-GAME` | ✅ |

## Bots

| Level | Behaviour |
|---|---|
| Easy | Random legal move |
| Medium | Evaluates its hand to bid; wins tricks as cheaply as possible, gives points to a partner who is winning, keeps its points when it cannot win, leads its master cards |
| Hard | Like Medium, and also remembers the cards played and each player's void suits: only takes a trick when sure to keep it, draws out trumps |

Measure the levels (1,000 games per pairing):

```bash
dart run tool/bot_ladder.dart
```

# Spec decisions

## Source of truth

**The code of the reference open-source implementation** credited in [`CREDITS.md`](../CREDITS.md) (its core
library, commit `61119b7`), as decided by the maintainer ("take the code's answer").
That code replaces the answers given during the v0.x versions of the spec.
We read it to understand the rules. No code was copied.

Reference files read:

| Area | Reference file |
|---|---|
| Cut, deck | `Cards/Deck.cs`, `State/DealState.cs`, `GameManager.cs` |
| Gathering | `State/HandState.cs` (`CollectDeck`) |
| Negotiation | `Negotiation/NegotiationEngine.cs`, `State/NegotiationState.cs`, `GameModes/GameMode.cs` |
| Trick play | `Play/PlayValidator.cs`, `Play/CardComparer.cs` |
| Scoring, capot | `Scoring/ScoringCalculator.cs`, `GameModes/GameMode.cs` |
| End of match | `State/MatchState.cs` |

## Gaps between the reference docs (`docs/RULES.md`) and its code

We follow the **code**.

| Topic | `docs/RULES.md` says | The code does (chosen) | Rule |
|---|---|---|---|
| An opponent accepts Clubs / No Trumps | Counts as an automatic Double (×2) | **Locks** announcements, ×1. Clubs is worth 32 as its base | R-BID-08, R-SCORE-02 |
| Redouble on Clubs | Forbidden | **Allowed** (only No Trumps forbids it) | R-BID-10 |
| Accepting your own team's Clubs / No Trumps bid | Forbidden | **Allowed** | R-BID-06 |
| All Trumps split | Rounded up, 132/126 → 14-12 | **Rounded to nearest**, 132/126 → 13-13 → 0-0, cap 20-6, defence < 6 → 26-0 | R-SCORE-09 |
| All Trumps doubled | (not stated) | **No split**: the winner gets 26 × multiplier | R-SCORE-07 |
| Announcing after saying Bonne | Forbidden for the whole deal | Forbidden **until the next announcement**: the list of "Bonne" is cleared on every announcement (`NegotiationState.ApplyAnnouncement`) | R-BID-06 |

## App-specific choices

| Topic | Decision |
|---|---|
| Turn order | **Counter-clockwise** (player feedback). The next player is on the right: South → East → North → West. The spec examples were mirrored (East ↔ West). R-SETUP-03 |
| First shuffle | Random, once, when the table is created (R-DEAL-01) |
| First dealer | Drawn at random (R-DEAL-08) |
| On-screen cut | To be designed with the UI. The engine accepts any valid cut (6 to 26, from the top or the bottom) |
| Random cut offset (±1 card, done by the reference server) | Not in the engine: it is a server-side anti-cheat option, to be decided later |
| Colour capot in points (reference option `colourSweepMatchPoints`) | Out of scope: we keep the normal rule (immediate win) |
| Saved solo game | The game against the bots is saved on the phone after every move, and restored when the app reopens. What is saved: the dealer, the deck as dealt for the current deal (after the cut), the scores of the match's earlier deals, and every bid and card of the current deal. Restoring replays them. A saved game that cannot be replayed is dropped and a new game starts. The home screen offers "Continue" while a match is under way and the player has already acted in it, and "New game" to start over (after confirmation). |
| Playing a card | A playable card is played by tapping it, or by dragging it from the hand and dropping it anywhere on the table. A card dropped elsewhere, or a card that cannot be played, goes back to the hand. |
| Court card letters | A setting chooses the letters on the court cards: R D V (French, the default) or K Q J (English). It changes only the display, never the protocol, which always uses `K Q J`. |

## Vocabulary

The interface terms (FR / MG) are listed in [vocabulary.md](vocabulary.md).

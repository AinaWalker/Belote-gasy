# Engine spec — Giretra rules

> Version: **v2.2** (counter-clockwise turn order)
> **Source of truth: the code of the reference engine** [`giretra/giretra`](https://github.com/giretra/giretra)
> (`src/Giretra.Core`, commit `61119b7`, Apache-2.0 licence). When its docs (`docs/RULES.md`) contradict its code,
> **the code wins**. The gaps are listed in [decisions.md](decisions.md).
> We do not copy that code: we write our own engine in Dart, test-first, from this spec (see [CREDITS.md](../CREDITS.md)).

## Conventions

- **Seats** (counter-clockwise): `South → East → North → West → South…`
- **Teams**: `NS` (North + South) and `EW` (East + West). Partners sit opposite each other.
- **"Right of X"** = the player after X in counter-clockwise order.
- **Suits**: `♣ Clubs`, `♦ Diamonds`, `♥ Hearts`, `♠ Spades`. **Ranks**: `A, K, Q, J, 10, 9, 8, 7`.
- **Card points**: points counted in the tricks during a deal.
- **Match points**: points added to the match score at the end of a deal.
- **Announcer**: the team whose bid is played. **Defence**: the other team.

---

## 1. Equipment and players — `R-SETUP`

| ID | Rule |
|---|---|
| R-SETUP-01 | 4 players, 2 teams of 2 (NS against EW). |
| R-SETUP-02 | 32 cards: 4 suits × 8 ranks, each card unique. |
| R-SETUP-03 | Play goes counter-clockwise (dealing, bidding, tricks). |

## 2. Deck, cut and dealing — `R-DEAL`

| ID | Rule |
|---|---|
| R-DEAL-01 | The deck is shuffled **only once**, before the table's very first deal. After that it is **never** shuffled, neither between deals nor between matches. |
| R-DEAL-02 | Before each deal, the player **to the right of the dealer** cuts. |
| R-DEAL-03 | The cut takes **6 to 26 cards**, counted **from the top or from the bottom**, as the player chooses. |
| R-DEAL-04 | The deck is split at the cut point, then the bottom part goes on top. |
| R-DEAL-05 | First dealing round: starting with the player to the right of the dealer, counter-clockwise, **3 cards** each, then **2 cards** each. Each player has 5 cards; 12 remain. |
| R-DEAL-06 | After the negotiation, **3 cards** at once to each player, in the same order. Each player has 8 cards. |
| R-DEAL-07 | Cards are dealt from the top of the deck. |
| R-DEAL-08 | The first dealer is drawn at random. After that, the dealer moves counter-clockwise. |
| R-DEAL-09 | **Gathering**: at the end of the deal, the deck is rebuilt with **the dealer's team's tricks on top**, then the other team's. In each pile, tricks are in the order they were won, and the cards of a trick in the order they were played. |

**EX-DEAL-01** — Deck `c1…c32` (c1 on top). Cut of 10 cards **from the top** → `c11…c32, c1…c10`.

**EX-DEAL-02** — Deck `c1…c32`. Cut of 10 cards **from the bottom** (cut point after `c22`) → `c23…c32, c1…c22`.

**EX-DEAL-03** — A cut of 5 or 27 cards is **rejected**.

**EX-DEAL-04** — West deals. After the cut, deck `p1…p32`. First round: South `p1-p3, p13-p14`;
East `p4-p6, p15-p16`; North `p7-p9, p17-p18`; West `p10-p12, p19-p20`.
Second round: South `p21-p23`; East `p24-p26`; North `p27-p29`; West `p30-p32`.

**EX-DEAL-05** — West deals (team EW). EW won tricks 2, 3, 5, 6, 7; NS won tricks 1, 4, 8.
→ New deck, top to bottom: trick 2, trick 3, trick 5, trick 6, trick 7, trick 1, trick 4, trick 8
(the 4 cards of each trick in the order they were played).

## 3. Game modes — `R-MODE`

| ID | Rule |
|---|---|
| R-MODE-01 | 6 modes: `Clubs`, `Diamonds`, `Hearts`, `Spades` (**Colour** modes), `No Trumps` and `All Trumps`. |
| R-MODE-02 | Ranking, lowest to highest: **Clubs < Diamonds < Hearts < Spades < No Trumps < All Trumps**. |
| R-MODE-03 | In a Colour mode, one suit is trump. In No Trumps there is no trump. In All Trumps every suit uses the "trump" order and values, but **no suit trumps another**. |

## 4. Card order and values — `R-CARD`

| ID | Rule |
|---|---|
| R-CARD-01 | **Trump** order (the trump suit in Colour, every suit in All Trumps): **J > 9 > A > 10 > K > Q > 8 > 7**. |
| R-CARD-02 | **Normal** order (non-trump suits in Colour, every suit in No Trumps): **A > 10 > K > Q > J > 9 > 8 > 7**. |
| R-CARD-03 | **Trump** values: J=20, 9=14, A=11, 10=10, K=4, Q=3, 8=0, 7=0 (62 per suit). |
| R-CARD-04 | **Normal** values: A=11, 10=10, K=4, Q=3, J=2, 9=0, 8=0, 7=0 (30 per suit). |
| R-CARD-05 | **Last trick bonus** ("dix de der"): +10 card points for the team that wins the 8th trick. |
| R-CARD-06 | Total card points in a deal: Colour **162**, No Trumps **130**, All Trumps **258**. |

**EX-CARD-01** — All Trumps: `4 × 62 + 10 = 258`. **EX-CARD-02** — Hearts: `62 + 3 × 30 + 10 = 162`.
**EX-CARD-03** — No Trumps: `4 × 30 + 10 = 130`.

## 5. Negotiation (bidding) — `R-BID`

Possible actions: **Announce** a mode, **Bonne** (accept), **Double** (*Contré*), **Redouble** (*Surcontré*).
There is no silent "pass": saying "Bonne" is how a player accepts.

| ID | Rule |
|---|---|
| R-BID-01 | The negotiation happens after the first dealing round (5 cards in hand). |
| R-BID-02 | The player to the right of the dealer speaks first and **must announce** a mode. |
| R-BID-03 | Players then speak in turn, counter-clockwise. |
| R-BID-04 | **Announce**: the mode must be **strictly higher** than the current bid. |
| R-BID-05 | Each team may make **only one Colour announcement** per deal (it may still announce No Trumps or All Trumps afterwards). |
| R-BID-06 | A player who said **Bonne** may not **announce** until a new announcement has been made. Each new announcement gives everyone the right to announce again (subject to the other rules). |
| R-BID-07 | **After a Double**, nobody may announce any more. |
| R-BID-08 | **Clubs / No Trumps lock**: if the current bid is Clubs or No Trumps and an **opponent** of the announcer says Bonne, nobody may announce any more. The multiplier does not change (×1). |
| R-BID-09 | **Double**: a player may double an **opponent's** bid that is not yet doubled. It need not be the current bid; it can be an earlier one, with two limits: (a) if the player has already spoken (announcement or Bonne), they may only double bids made **after their first turn to speak**; (b) once a bid is doubled, no bid announced **after** it may be doubled. |
| R-BID-10 | **Redouble**: only the **announcer's team** of the doubled bid may redouble, and only the **priority** doubled bid (R-BID-12). Not allowed in **No Trumps**. A mode may be redoubled only once. |
| R-BID-11 | **End**: the negotiation ends after **3 consecutive Bonne**. An announcement, a Double or a Redouble resets the count. |
| R-BID-12 | **Bid played**: if at least one bid was doubled, the **first doubled bid in announcement order** is played, at ×2 (×4 if redoubled). Otherwise, the last (highest) bid is played, at ×1. The announcer is the team that announced that mode. |

In the examples: West deals, so South speaks first.

**EX-BID-01** — South "Hearts"; East, North and West: Bonne → **Hearts ×1**, announcer **NS**.

**EX-BID-02** — South "Clubs", East "Spades"; North, West and South: Bonne → **Spades ×1**, announcer **EW**.

**EX-BID-03** — South "Diamonds", East Bonne, North wants to announce "Spades" → **rejected** (R-BID-05). North may announce No Trumps or All Trumps.

**EX-BID-04** — South "Hearts", East wants to announce "Diamonds" → **rejected** (R-BID-04).

**EX-BID-05** — South wants to say Bonne → **rejected** (R-BID-02).

**EX-BID-06** — South "Spades", East Double; North, West and South: Bonne → **Spades ×2**, announcer **NS**.

**EX-BID-07** (reference example 4) — South "Spades", East Double, North Bonne, West Bonne, South Redouble;
East, North and West: Bonne → **Spades ×4**, announcer **NS**.

**EX-BID-08** — South "No Trumps", East Double, North wants to redouble → **rejected** (R-BID-10).

**EX-BID-09** — South "Hearts", East Double, North wants to announce "All Trumps" → **rejected** (R-BID-07).

**EX-BID-10** — South "Hearts", East Bonne, North wants to double → **rejected** (R-BID-09): you cannot double your partner.

**EX-BID-11** — South "Clubs", East Bonne (R-BID-08 lock), North wants to announce "All Trumps" → **rejected**.
North Bonne, West Bonne → **Clubs ×1**, announcer **NS** (reminder: Clubs has a base of 32, R-SCORE-02).

**EX-BID-12** — South "Clubs", East Bonne, North Bonne, West Double, South Redouble, then 3 Bonne → **Clubs ×4**, announcer **NS**.

**EX-BID-13** — South "Clubs", East "Hearts", North Bonne → no lock (the current bid is Hearts): West may still announce.

**EX-BID-14** (reference example 3) — South "Clubs", East "Hearts", North Double (on Hearts), West Double (on Clubs), then 3 Bonne
→ **Clubs ×2**, announcer **NS**: Clubs was announced before Hearts, so it has priority (R-BID-12).

**EX-BID-15** — South "Clubs", East "Hearts", North Double (on Hearts). West wants to double Clubs → **allowed**:
Clubs was announced before Hearts (R-BID-09 b). Clubs becomes the priority bid.

**EX-BID-16** — Continuing EX-BID-14 (Clubs and Hearts doubled, South to speak). South redoubles Clubs → **allowed**.
East then wants to redouble Hearts → **rejected**: only the priority bid (Clubs) may be redoubled.
East, North and West: Bonne → **Clubs ×4**, announcer NS.

**EX-BID-17** — South "Diamonds", East Bonne, North "No Trumps", West Bonne (R-BID-08 lock), South Bonne.
East to speak. East wants to double Diamonds → **rejected**: East already spoke after Diamonds (R-BID-09 a).
East may however double **No Trumps** (announced after East's first turn to speak).

**EX-BID-18** — South "Diamonds", East Bonne, North Bonne, West "Hearts", South "No Trumps". East wants to announce
"All Trumps" → **allowed**: East said Bonne on Diamonds, but there have been new announcements since (R-BID-06).

## 6. Trick play — `R-PLAY`

| ID | Rule |
|---|---|
| R-PLAY-01 | 8 tricks per deal. Each player plays one card per trick, counter-clockwise. |
| R-PLAY-02 | The player **to the right of the dealer** leads the first trick, whoever the announcer is. Any card may be led. |
| R-PLAY-03 | The winner of a trick leads the next one. |
| R-PLAY-04 | **Follow suit**: a player who holds a card of the suit led must play one. |
| R-PLAY-05 | **Go higher**: when following suit, the player must beat the strongest card in the trick if they can (even their partner's), **in All Trumps** and **in Colour when trump is led**. In No Trumps, and in Colour when a non-trump suit is led, there is no obligation to go higher. |
| R-PLAY-06 | **Trump (Colour)**: a player who cannot follow suit and holds a trump must play a trump. |
| R-PLAY-07 | **Exception**: if their **partner is winning** the trick with a **non-trump** card (and no trump has been played), the player may play any card. |
| R-PLAY-08 | **Overtrump (Colour)**: if a trump has already been played in the trick, the player must play a higher trump if they hold one, **even if their partner is winning**. |
| R-PLAY-09 | **Undertrump (Colour)**: a player who cannot overtrump must still play a (lower) trump if they hold one. |
| R-PLAY-10 | **Discard**: a player who cannot follow suit and holds no trump (or in No Trumps / All Trumps) may play any card. |
| R-PLAY-11 | **Winning the trick**: if there is a trump in the trick (Colour), the highest trump wins. Otherwise the highest card of the suit led wins, in the mode's order (R-CARD-01 / 02). |

**EX-PLAY-01** — Hearts trump. South leads ♠A. East has no ♠, holds ♥7 and ♦K → **must** play ♥7.

**EX-PLAY-02** — Hearts trump. South ♠A, East ♠7. North has no ♠, holds ♥J and ♦7 → partner winning with a non-trump: **may** play ♦7.

**EX-PLAY-03** — Hearts trump. South ♠7, East trumps with ♥9. North has no ♠, holds ♥J and ♥8 → **must** play ♥J.

**EX-PLAY-04** — Hearts trump. South ♠7, East ♠A, North trumps with ♥10. West has no ♠, holds ♥9 and ♣A → **must** play ♥9.

**EX-PLAY-05** — Hearts trump. South ♠7, East trumps with ♥J. North has no ♠, holds ♥8 and ♦A → **must** play ♥8 (undertrump).

**EX-PLAY-06** — Hearts trump. South ♠A, East trumps with ♥8, North (no ♠, no ♥) discards ♦7. West (East's partner) has no ♠, holds ♥J and ♣7
→ **must** play ♥J (overtrumping their partner).

**EX-PLAY-07** — Hearts trump. South leads ♥10. East holds ♥A, ♥7 → **must** play ♥A (go higher in trump: A > 10).

**EX-PLAY-08** — Hearts trump. South leads ♠10. East holds ♠A and ♠7 → **may** play either.

**EX-PLAY-09** — All Trumps. South ♣A. East holds ♣J, ♣7 and ♦A → **must** play ♣J.

**EX-PLAY-10** — All Trumps. South ♣J. East holds ♣9 and ♣7 → cannot go higher: ♣9 or ♣7, as East chooses.

**EX-PLAY-11** — No Trumps. South ♠10. East holds ♠7 and ♠A → ♠7 or ♠A, as East chooses.

**EX-PLAY-12** — Spades trump. Trick: South ♦10, East ♦A, North ♠7, West ♦K → **North** wins.

**EX-PLAY-13** — No Trumps. Trick: South ♦9, East ♠A, North ♦J, West ♦7 → **North** wins.

**EX-PLAY-14** — All Trumps. Trick: South ♥A, East ♥9, North ♣J, West ♥K → **East** wins.

## 7. Scoring a deal — `R-SCORE`

| ID | Rule |
|---|---|
| R-SCORE-01 | After the 8 tricks, each team counts its card points, last trick bonus included. |
| R-SCORE-02 | **Base points**: Clubs **32**, Diamonds / Hearts / Spades **16**, No Trumps **52**, All Trumps **26**. |
| R-SCORE-03 | **Multiplier**: ×1 normal, ×2 doubled, ×4 redoubled. It applies to all match points of the deal, capot included. |
| R-SCORE-04 | **Tie**: if both teams have exactly the same card points, nobody scores (81-81, 65-65, 129-129). |
| R-SCORE-05 | **Colour**: the announcer wins with **at least 82**. The winner scores the base (32 or 16) × multiplier, the loser 0. |
| R-SCORE-06 | **No Trumps**: the announcer wins with **at least 65** (65-65 is a tie, R-SCORE-04). The winner scores 52 × multiplier. |
| R-SCORE-07 | **All Trumps doubled or redoubled**: no split. If the announcer has at least 129 (and it is not a tie), they score 26 × multiplier. Otherwise the defence scores 26 × multiplier. |
| R-SCORE-08 | **All Trumps ×1, failure**: if the announcer has **less than 129**, they score 0 and the defence scores 26. |
| R-SCORE-09 | **All Trumps ×1, split**: otherwise each team divides its card points by 10 and **rounds to the nearest** (5 rounds up). Then, in order: (a) if both rounded values are equal, the result is 0-0; (b) if the defence has less than 6, the announcer scores 26 and the defence 0; (c) otherwise the announcer scores at most 20, the defence at least 6, and if the total exceeds 26, the defence scores 26 minus the announcer's points. |
| R-SCORE-10 | Match points are added to each team's score. |

**EX-SCORE-01** — Hearts, announcer NS: NS 90, EW 72 → **NS +16**.
**EX-SCORE-02** — Hearts, announcer NS: NS 80, EW 82 → **EW +16**.
**EX-SCORE-03** — Hearts: 81-81 → **0-0**.
**EX-SCORE-04** — Hearts doubled, announcer NS: NS 100, EW 62 → **NS +32**.
**EX-SCORE-05** — Spades redoubled, announcer NS: NS 70, EW 92 → **EW +64**.
**EX-SCORE-06** — Clubs ×1, announcer NS: NS 100, EW 62 → **NS +32**.
**EX-SCORE-07** — Clubs doubled, announcer NS: NS 70, EW 92 → **EW +64**.
**EX-SCORE-08** — No Trumps, announcer EW: EW 80, NS 50 → **EW +52**.
**EX-SCORE-09** — No Trumps: 65-65 → **0-0**.
**EX-SCORE-10** — No Trumps doubled, announcer NS: NS 64, EW 66 → **EW +104**.

All Trumps ×1, announcer NS (reference examples + edge cases):

| NS (announcer) | EW (defence) | Rounded | Result |
|---|---|---|---|
| 199 | 59 | 20 / 6 | **NS +20, EW +6** |
| 150 | 108 | 15 / 11 | **NS +15, EW +11** |
| 145 | 113 | 15 / 11 | **NS +15, EW +11** |
| 134 | 124 | 13 / 12 | **NS +13, EW +12** (total 25) |
| 132 | 126 | 13 / 13 | **0-0** |
| 131 | 127 | 13 / 13 | **0-0** |
| 129 | 129 | — | **0-0** |
| 205 | 53 | 21 / 5 | **NS +26, EW +0** (defence < 6) |
| 120 | 138 | — | **NS +0, EW +26** |

**EX-SCORE-11** — All Trumps doubled, announcer NS: NS 150, EW 108 → **NS +52, EW +0**.
**EX-SCORE-12** — All Trumps redoubled, announcer NS: NS 120, EW 138 → **EW +104**.

## 8. Capot — `R-CAPOT`

| ID | Rule |
|---|---|
| R-CAPOT-01 | A team makes **capot** when it wins all 8 tricks, whether it is the announcer or the defence. Capot replaces the normal scoring. |
| R-CAPOT-02 | Capot in **All Trumps**: **35** for the announcer, **45** for the defence. |
| R-CAPOT-03 | Capot in **No Trumps**: **90**. |
| R-CAPOT-04 | Capot in **Colour**: **the match is won immediately** by the team that made capot, whatever the score. |
| R-CAPOT-05 | All Trumps and No Trumps capots are multiplied by ×2 / ×4. |

**EX-CAPOT-01** — All Trumps, announcer NS, NS makes capot → **NS +35**.
**EX-CAPOT-02** — All Trumps, announcer NS, EW makes capot → **EW +45**.
**EX-CAPOT-03** — No Trumps doubled, the announcer makes capot → **+180**.
**EX-CAPOT-04** — Hearts, the defence makes capot → the defence **wins the match**.

## 9. End of match — `R-GAME`

| ID | Rule |
|---|---|
| R-GAME-01 | The target is **150** match points. |
| R-GAME-02 | After each deal: if **only one** team has reached the target (≥) and it has more points than the other, it wins. |
| R-GAME-03 | If **both** teams have reached the target, the target goes up by 100 (250, then 350…) and the match goes on. |
| R-GAME-04 | A Colour capot ends the match immediately (R-CAPOT-04). |

**EX-GAME-01** — 140-100, NS +16 → 156-100 → **NS wins**.
**EX-GAME-02** — 140-145, All Trumps NS +15 / EW +11 → 155-156 → **target 250**, the match goes on.
**EX-GAME-03** — 150-150 after a deal → **target 250**, the match goes on.

## 10. Out of scope

There is no belote-rebelote, no announcements of combinations (tierce, fifty, hundred, four of a kind), and no
points held in reserve ("dedans" / dispute).

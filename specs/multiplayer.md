# Multiplayer spec — local play

> Version: **v1.0** (2026-11-26). Decisions: [ADR 0002](../docs/adr/0002-multiplayer-authoritative-server.md),
> plan: [`docs/plans/multiplayer.md`](../docs/plans/multiplayer.md). Message format: [`protocol.md`](protocol.md).
> The game rules themselves are unchanged: see [`rules.md`](rules.md).

## Conventions

- **Host**: the authoritative component that runs the game (`packages/host`). In local play it runs on the phone of
  the player who created the room.
- **Player**: a human in the room. The player whose phone runs the host is the **creator**.
- **Guest**: a player connected to the host from another phone. The creator is also connected to the host, in-process.
- **Seat**: `South`, `East`, `North`, `West` (engine seats). Every phone shows its own player at the bottom; this is
  only a display rotation.
- **Bot**: a seat played by the engine's bots, at the difficulty chosen by the creator.

## 1. Room — `R-MP-ROOM`

| ID | Rule |
|---|---|
| R-MP-ROOM-01 | A room has **4 seats** and holds **1 to 4 players**. The creator is the first player. |
| R-MP-ROOM-02 | A player joins with a **nickname** of 1 to 16 characters, after trimming spaces. A nickname already used in the room (ignoring case) is **rejected**. |
| R-MP-ROOM-03 | Players can join only while the room is in the **lobby** (game not started). A fifth player is rejected (room full). |
| R-MP-ROOM-04 | Each guest marks itself **ready** or **not ready**. The creator can start the game when **every guest is ready**. The creator counts as ready. |
| R-MP-ROOM-05 | When the game starts, every seat without a player is taken by a **bot** at the creator's chosen difficulty. |
| R-MP-ROOM-06 | The creator chooses the bot difficulty in the lobby (Easy, Medium, Hard; default Medium). |

**EX-MP-ROOM-01** — Lobby with Aina (creator). "Bema" joins → 2 players. " bema " tries to join → **rejected** (nickname taken).

**EX-MP-ROOM-02** — Lobby with 4 players. A fifth tries to join → **rejected** (room full).

**EX-MP-ROOM-03** — Aina (creator) and Bema (not ready). Aina tries to start → **rejected**. Bema marks ready, Aina starts →
the game starts with 2 bots.

## 2. Teams by dice roll — `R-MP-DICE`

| ID | Rule |
|---|---|
| R-MP-DICE-01 | When the game starts, **each of the 4 seats** (bots included) rolls one six-sided die. |
| R-MP-DICE-02 | Seats are ranked by roll, highest first. **Tied seats roll again among themselves** until the full order is decided. Only rolls that break a tie count for the order inside that group. |
| R-MP-DICE-03 | The **two highest** form one team, the two lowest the other team. In engine seats: 1st → **South**, 2nd → **North**, 3rd → **East**, 4th → **West**. |
| R-MP-DICE-04 | All rolls, re-rolls included, are sent to every player so the dice can be animated. |
| R-MP-DICE-05 | The first dealer is then drawn at random (R-DEAL-08). |
| R-MP-DICE-06 | In the lobby, the creator chooses how teams are made: **by dice** (the default) or **by choosing a partner** among the players in the room. |
| R-MP-DICE-07 | With a chosen partner, no dice are rolled: the creator sits **South**, the partner **North**, and the other players then the bots take **East** and **West** in the order they joined. Every player still sees the teams before the first deal. |
| R-MP-DICE-08 | If the chosen partner leaves the lobby, teams go back to dice. The choice is kept for the next match of the same room. |

**EX-MP-DICE-01** — Rolls: Aina 5, Bema 2, Bot A 6, Bot B 3 → order Bot A, Aina, Bot B, Bema →
Bot A South, Aina North (partners), Bot B East, Bema West.

**EX-MP-DICE-02** — Rolls: Aina 6, Bema 6, Bot A 2, Bot B 1. Aina and Bema re-roll: Aina 3, Bema 5 →
Bema South, Aina North, Bot A East, Bot B West.

**EX-MP-DICE-03** — Rolls: Aina 4, Bema 4, Bot A 4, Bot B 1. The three tied seats re-roll: Aina 2, Bema 6, Bot A 2 →
Bema first; Aina and Bot A are still tied and re-roll again: Aina 5, Bot A 1 → Bema South, Aina North, Bot A East, Bot B West.

**EX-MP-DICE-04** — Aina (creator), Bema and Cela are in the lobby; Aina chooses Cela as partner → no dice:
Aina South, Cela North, Bema East, Bot 1 West.

## 3. Turn timer — `R-MP-TIMER`

| ID | Rule |
|---|---|
| R-MP-TIMER-01 | When it is a **player's** turn (bid or card), the host starts a **60-second** timer and tells every phone the deadline. |
| R-MP-TIMER-02 | If the player has not acted when the timer runs out, the host plays the **automatic action** for them. |
| R-MP-TIMER-03 | **Automatic card**: the **lowest legal card** (R-MP-TIMER-05). |
| R-MP-TIMER-04 | **Automatic bid**: "Bonne" if it is allowed. Otherwise (the first player must announce, R-BID-02) the **lowest mode** that may be announced. |
| R-MP-TIMER-05 | **Lowest legal card**: among the legal cards (R-PLAY-04 to R-PLAY-10), the one with the **fewest card points** in the current mode; on equal points, the **weakest** in the current mode's order; on a further tie, the first suit in the order ♣, ♦, ♥, ♠. |
| R-MP-TIMER-06 | Bots have no timer. They play after the usual short delay. |
| R-MP-TIMER-07 | The timer also runs while a player is disconnected (R-MP-LINK). |

**EX-MP-TIMER-01** — Hearts trump. South leads ♠A. East holds ♠K ♠7 ♥J and lets the timer run out → legal cards ♠K, ♠7 → **♠7** (0 points).

**EX-MP-TIMER-02** — No Trumps. North may play anything: ♦K (4), ♣7 (0), ♥7 (0) → ♣7 and ♥7 have 0 points and the same strength → **♣7** (♣ before ♥).

**EX-MP-TIMER-03** — All Trumps. West must follow ♣: ♣J (20), ♣9 (14) → **♣9**.

**EX-MP-TIMER-04** — Bidding. South is first to speak (must announce) and times out → **announces Clubs**.
Later, East times out where Bonne is allowed → **Bonne**.

## 4. Pace — `R-MP-PACE`

| ID | Rule |
|---|---|
| R-MP-PACE-01 | A finished trick stays on the table for **1.2 s** before the next lead (longer after a master card, as in solo). |
| R-MP-PACE-02 | At the end of a deal, the score summary shows on every phone. The next deal starts when **every player** has tapped "Next deal", or after **20 s**. |
| R-MP-PACE-03 | At the end of the match, the creator may start a **new match** in the same room. Teams stay the same unless the creator asks for a new dice roll. |

## 5. What each phone sees — `R-MP-VIEW`

| ID | Rule |
|---|---|
| R-MP-VIEW-01 | A player receives **only their own hand**. For the other seats they receive only **how many cards** they hold. |
| R-MP-VIEW-02 | Everyone receives: the seats (nicknames or bots), the dealer, whose turn it is and the timer deadline, the bids made, the contract, the cards on the table, the last finished trick, the tricks won per team, the match score and the target. |
| R-MP-VIEW-03 | The deck order, the cut and the shuffle seed are **never** sent to a phone during the game. |
| R-MP-VIEW-04 | A player is told which of their cards or bids are legal, so their phone never has to guess. |

## 6. Connection — `R-MP-LINK`

| ID | Rule |
|---|---|
| R-MP-LINK-01 | Each guest receives a **reconnection token** when it joins. With that token it gets **its own seat** back. |
| R-MP-LINK-02 | A guest that sends nothing for **15 s** (no message, no ping) is **disconnected**. Its seat stays reserved. |
| R-MP-LINK-03 | While a guest is disconnected, its timer keeps running and automatic actions are played (R-MP-TIMER-07). |
| R-MP-LINK-04 | After **2 automatic actions in a row** for a disconnected guest, a **bot plays its seat** until it comes back. |
| R-MP-LINK-05 | On reconnection, the host sends the guest's **full view**, then any newer events. The guest plays again from its next turn. |
| R-MP-LINK-06 | A guest that **leaves** on purpose is replaced by a bot for the rest of the match. Its seat is free in the next lobby. |
| R-MP-LINK-07 | If the **creator leaves** or its phone stops the host, the game **ends for everyone**, with the message "the host left". |
| R-MP-LINK-08 | An action that arrives twice (same sequence number) is applied **only once**. |
| R-MP-LINK-09 | When its link drops, a guest phone **reconnects by itself** with its token, for about a minute (waits of 1, 2, 3, 5, 8, 10, 15, 15 s), showing "reconnecting". If the host said why it closed, or every attempt fails, the game ends on that phone with a clear message. |
| R-MP-LINK-10 | A phone that comes back while its old link still looks open takes the seat over: the old link is closed and gets nothing more. A token from a player who **left** does not get back in. |

**EX-MP-LINK-01** — Bema's phone loses Wi-Fi during the bidding. Bema's timer runs out twice (Bonne, then a lowest card)
→ a bot takes Bema's seat. Bema comes back with its token → receives the full view and plays again from its next turn.

**EX-MP-LINK-02** — Bema taps a card, the network hiccups and the phone resends the same action (same sequence number)
→ the host plays it only once.

## 7. Security — `R-MP-SEC`

| ID | Rule |
|---|---|
| R-MP-SEC-01 | Only the host applies actions. A guest's action is checked with the engine; an illegal or out-of-turn action is rejected and changes nothing. |
| R-MP-SEC-02 | A room code is valid only while the room is in the lobby. |
| R-MP-SEC-03 | The host accepts at most **10 messages per second** per guest and **8 KB** per message; above that the guest is disconnected. |
| R-MP-SEC-04 | No personal data: a nickname and a random device id only. Nothing is stored after the room closes. |

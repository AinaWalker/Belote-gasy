# Plan — Multiplayer

> Status: **proposal**, to be reviewed and corrected.
> Architecture decision: [ADR 0002](../adr/0002-multiplayer-authoritative-server.md) (authoritative Dart server).
> Method unchanged: **SDD + TDD**. Every step starts with a spec, then failing tests, then the code.

## 1. Goal

Play Malagasy belote **with other people, each on their own phone**:

- with friends, in a **private room** joined with a code or a link (WhatsApp, Messenger…);
- **empty seats are taken by bots**, so you can play 2 humans against 2 bots, 3 humans, or 4 humans;
- a game must **survive network drops**: you come back into the game, and a bot plays for you in the meantime.

Single-player against the bots stays available **offline**.

## 2. Target architecture

```
┌────────────┐   wss:// (JSON)   ┌──────────────────────────────┐
│ Flutter app│ ◄───────────────► │ Dart server (server/)        │
│  - Local   │                   │  - rooms, seats, timers      │
│    session │                   │  - belote_engine (rules)     │
│  - Remote  │                   │  - event log                 │
│    session │                   └──────────────┬───────────────┘
└────────────┘                                  │
                                            Database
                                  (accounts, games, event logs)
```

Repository layout:

| Folder | Role | New? |
|---|---|---|
| `packages/engine` | Rules (unchanged) + serialisation + per-player view | changed |
| `packages/protocol` | Client ↔ server messages, shared by the app and the server | new |
| `server/` | Dart server (`shelf` + WebSocket), rooms, timers, persistence | new |
| `app/` | Room screens, remote session, reconnection | changed |

### Principles

1. **The server decides everything.** The phone sends intentions ("I play ♥J"). The server checks them with the
   engine, then broadcasts the result. A rejected move changes nothing.
2. **Each player sees only their own view.** The server never sends another player's hand or the deck order.
3. **Event log.** A game is the sequence of its events: deal, cut, bid, card… The state is rebuilt by replaying
   the log. This gives us:
   - reconnection;
   - after-the-fact verification (anti-cheat, disputes);
   - replays later on.
4. **Same screen, two sessions.** The UI talks to a `GameSession` interface:
   - `LocalSession`: bots, as today;
   - `RemoteSession`: the server.

   The table code barely changes.
5. **Weak networks first.**
   - Messages are tiny, a few hundred bytes.
   - When the connection drops, the phone reconnects on its own, waiting a little longer before each new attempt.
   - An "offline" indicator shows while the connection is down.

## 3. Steps

Each step is one or more PRs to `staging`, tested and shippable.

### Step 0 — Specs (no code)

- [ ] `specs/multiplayer.md`: rooms, seats, ready / not ready, replacement bots, turn timer, leaving, reconnection,
  end of game. Numbered rules `R-MP-…` and examples `EX-MP-…`.
- [ ] `specs/protocol.md`: message list, fields, versions, error codes.
- [ ] Open questions (§ 7) settled.

### Step 1 — Network-ready engine

- [ ] JSON serialisation of the full state: deck, negotiation, tricks, match score. Test: a JSON round trip gives
  back exactly the same state.
- [ ] `PlayerView`: what a player is allowed to see. Test: the view never contains another player's cards.
- [ ] Actions as commands (`Cut`, `Bid`, `PlayCard`), applied by a single `apply(state, seat, action)` function.
- [ ] Event log. Test: replaying a whole game gives back the same state.
- [ ] Server-side shuffle seed, recorded in the log so a game can be verified.

### Step 2 — Interactive cut

- [ ] Cut screen: choose 6 to 26 cards, from the top or the bottom (R-DEAL-02, R-DEAL-03).
- [ ] Single-player: the human cuts on their turn, and the bots cut at random.
- [ ] Useful in single-player right away, required for multiplayer.

### Step 3 — Minimal server (private room, no account)

- [ ] `packages/protocol`: typed, versioned messages.
- [ ] `server/`: `shelf` + WebSocket, rooms in memory.
- [ ] Create a room, which gives a **hard-to-guess 6-character code** and a share link.
- [ ] Join, pick a seat and a team, mark "ready". The creator starts the game, and empty seats become bots.
- [ ] The server runs the bots, with the same code as the app.
- [ ] Temporary identity: a nickname and a device id, no account.
- [ ] **Tests**: 4 simulated clients play hundreds of full games against the server. No inconsistent state, and no
  illegal move accepted.

### Step 4 — App: playing online

- [ ] `GameSession`: extract the interface from `TableController`. `LocalSession` keeps today's behaviour.
- [ ] `RemoteSession`: WebSocket connection, sends actions, displays the views it receives.
- [ ] Screens: "Play online", then create a room or join with a code. Waiting room with the 4 seats.
- [ ] Share an invitation link that opens the app straight into the room.
- [ ] FR / MG texts.

### Step 5 — Network drops and slow connections

- [ ] Automatic reconnection: the server sends the full view, then the missed events.
- [ ] **Turn timer**, for example 30 s, configurable by the creator. When it runs out, a bot plays the move.
- [ ] A player away for more than N minutes is replaced by a bot until they come back.
- [ ] Indicators: who is connected, who is thinking, time left.
- [ ] **Tests**: drops in the middle of a trick, a phone coming back at the wrong moment, duplicate messages.

### Step 6 — Server deployment

- [ ] Docker image of the server. Automatic deployment to a **staging** server on every merge to `staging`, and
  to **prod** on every merge to `main`.
- [ ] Hosting close to Madagascar to limit latency (South Africa or Europe). Compare a small VPS, Fly.io and
  Cloud Run.
- [ ] Persistence (PostgreSQL, or SQLite to start): games in progress and their event logs.
- [ ] Monitoring: logs, uptime, number of games.
- [ ] Secrets (keys, database passwords) in GitHub secrets and at the host, **never in the repository** (see
  `SECURITY.md`).

### Step 7 — Accounts and stats (after a first online release)

- [ ] Optional account (Google, or phone number) to keep your nickname and stats on another phone.
- [ ] Stats: games played, wins, capots.
- [ ] Friends list and invitations by push notification (FCM).

### Step 8 — Later

- Quick play with strangers (matchmaking queue) and rankings.
- Preset quick messages and emojis, in FR / MG. No free chat at first, because it would need moderation.
- Game replays, tournaments.
- Spectators.

## 4. Protocol (sketch)

Client → server:

| Message | Content |
|---|---|
| `hello` | protocol version, device id, nickname, reconnection token |
| `createRoom` | options (timer, bot difficulty) |
| `joinRoom` | code |
| `takeSeat` / `ready` | chosen seat |
| `action` | `cut` / `bid` / `play`, with a **sequence number**: an action sent twice counts once |
| `ping` | presence |

Server → client:

| Message | Content |
|---|---|
| `room` | room state (seats, nicknames, ready flags) |
| `view` | the player's full view (on connection or reconnection) |
| `event` | one numbered game event |
| `error` | code + message (move rejected, room full, outdated version…) |

## 5. Security

- Authoritative server: the phone can neither break the rules nor see the other hands.
- `wss://` only (TLS).
- Unguessable room codes, a limit on join attempts, a limit on messages per second.
- Short-lived signed session tokens. No secrets in the app or in the repository.
- Minimal personal data: a nickname, and no free chat.
- Report / block a player (from step 7).

## 6. Tests

| Level | What |
|---|---|
| Engine | JSON round trip; views leak nothing; replaying a log gives the same state |
| Protocol | Each message encodes and decodes unchanged; an incompatible version is rejected cleanly |
| Server | 4 simulated clients × hundreds of games; illegal moves rejected; timers; reconnections |
| App | `RemoteSession` against a fake server; room screens; offline indicator |
| Load | N rooms in parallel on the staging server before going to prod |

## 7. Open questions (to settle before step 0)

1. **Target audience first**: friends only (private rooms), or strangers too?
2. **Accounts**: is playing without an account (nickname only) fine to start with?
3. **Turn timer**: how long? What happens when it runs out: a bot plays, or the lowest card is played?
4. **Teams**: does the creator seat the players, or does each player pick a seat?
5. **Hosting budget**: is a few euros per month fine to start with?
6. **Local Wi-Fi play without internet** (same room): useful for you, or not a priority?
7. **Cut**: does each human cut on their own turn, as at a real table?

## 8. Suggested order

Steps 0 → 6 give a **first version playable online with friends**. Steps 7 and 8 come after the first player
feedback.

# Plan — Multiplayer

> Status: **accepted**, local play first (2026-11-26).
> Architecture decision: [ADR 0002](../adr/0002-multiplayer-authoritative-server.md) (one authoritative host,
> on a phone first, on an internet server later).
> Method unchanged: **SDD + TDD**. Every step starts with a spec, then failing tests, then the code.

## 1. Goal

Play Malagasy belote **with other people, each on their own phone**:

- **first, in the same room**, with no internet: one phone hosts the game and the others join over **Wi-Fi**
  (the same router or the host's phone hotspot) or **Bluetooth / Wi-Fi Direct**;
- **later, online**, with remote friends (private rooms) and with strangers (quick play), once hosting is decided;
- **empty seats are taken by bots**, so you can play 2 humans against 2 bots, 3 humans, or 4 humans;
- a game must **survive connection drops**: you come back into the game, and a bot plays for you in the meantime.

Single-player against the bots stays available **offline**.

## 2. Product decisions (2026-11-26)

| Question | Decision |
|---|---|
| Audience | Friends **and** strangers. Strangers need online play, so they come with hosting. |
| Accounts | None to start with: a **nickname** is enough. |
| Turn timer | **60 seconds**. When it runs out, the **lowest legal card** is played automatically. During bidding, the player says "Bonne", or announces the lowest allowed mode if they must announce. |
| Teams | **Dice roll**: each player (bots included) rolls a die, and the **two highest** are partners. Ties are rolled again. |
| Hosting | **No internet server for now.** Local play first. |
| Local play | **Wi-Fi and Bluetooth**, both wanted. |
| Cut | **Never by hand**: the cut stays random, as today. |

## 3. Target architecture

```
              local play (now)                       online play (later)
┌──────────────────────────────┐            ┌──────────────────────────────┐
│ Host phone                   │            │ Internet server              │
│  app + Host (belote_engine)  │            │  Host (same code)            │
└──────┬──────────────┬────────┘            └──────────────┬───────────────┘
   Wi-Fi (WebSocket)  Bluetooth / Wi-Fi Direct              wss://
       │              (Nearby Connections)                  │
┌──────┴───────┐  ┌───┴──────────┐                   ┌──────┴───────┐
│ Guest phone  │  │ Guest phone  │                   │ Any phone    │
└──────────────┘  └──────────────┘                   └──────────────┘
          same message protocol (packages/protocol) everywhere
```

Repository layout:

| Folder | Role | New? |
|---|---|---|
| `packages/engine` | Rules (unchanged) + serialisation + per-player view | changed |
| `packages/protocol` | Messages between phones and host, shared by everyone | new |
| `packages/host` | The authoritative host: room, dice, bots, timer, event log. Runs in the app or on a server | new |
| `app/` | "Play with friends" screens, remote session, Wi-Fi and Bluetooth transports | changed |

### Principles

1. **The host decides everything.** A phone sends intentions ("I play ♥J"). The host checks them with the engine,
   then broadcasts the result. A rejected move changes nothing.
2. **Each player sees only their own view.** The host never sends another player's hand or the deck order.
3. **Event log.** A game is the sequence of its events. The state is rebuilt by replaying the log, which gives
   reconnection, verification and replays later.
4. **Same screen, several sessions.** The UI talks to a `GameSession`:
   - `LocalSession`: bots, as today;
   - `RemoteSession`: a host on another phone, or later a server.
5. **One protocol, several transports.** Wi-Fi WebSocket, Nearby Connections (Bluetooth / Wi-Fi Direct) and later
   internet `wss://` all carry the same messages.
6. **Weak networks first.**
   - Messages are tiny.
   - A guest reconnects on its own.
   - An "offline" indicator shows while the connection is down.

## 4. Steps — local play

Each step is one or more PRs to `staging`, tested and shippable. **34 tasks.**

### Step 0 — Specs (no code) · 3 tasks

- [x] `specs/multiplayer.md`: rooms, joining with a nickname, ready / not ready, **dice roll for teams** (ties,
  seating), replacement bots, **60 s turn timer** (lowest legal card; automatic bid), leaving, reconnection, end of
  game. Numbered rules `R-MP-…` and examples `EX-MP-…`.
- [x] `specs/protocol.md`: message list, fields, versions, error codes.
- [x] Definition of "lowest legal card": fewest card points in the current mode, then the weakest.

### Step 1 — Network-ready engine · 6 tasks

- [x] JSON serialisation of the full state: deck, negotiation, tricks, match score. Test: a JSON round trip gives
  back exactly the same state.
- [x] `PlayerView`: what a player is allowed to see. Test: the view never contains another player's cards.
- [x] Actions as commands (`Bid`, `PlayCard`), applied by a single `apply(state, seat, action)` function.
- [x] Event log. Test: replaying a whole game gives back the same state.
- [x] `lowestLegalCard` and `automaticBid`, used when the timer runs out.
- [x] Shuffle seed recorded in the log, so a game can be verified.

### Step 2 — Protocol and host · 6 tasks

- [x] `packages/protocol`: typed, versioned messages.
- [x] `packages/host`: a room in memory. Players join with a nickname and mark "ready", and the creator starts the
  game.
- [x] **Dice roll**: every seat rolls, the two highest are partners, and ties roll again. Testable with a fixed seed.
- [x] Bots in empty seats, using the same code as the app.
- [x] **60 s turn timer**: lowest legal card, or automatic bid. Testable with a fake clock.
- [x] **Tests**: 4 simulated clients play hundreds of full games against the host. No inconsistent state, and no
  illegal move accepted.

### Step 3 — Local Wi-Fi · 5 tasks

- [x] The host runs inside the host player's app, as a WebSocket server on the local network.
- [x] Join through **automatic discovery** of hosts on the same Wi-Fi (UDP beacon), or by typing the host's address.
  Scanning a QR code is left for later: it needs a camera library.
- [x] Works on the host's **phone hotspot**, with no router.
- [x] Android permissions limited to what is needed (local network). Update `SECURITY.md`, because the release app
  currently requests no permission at all.
- [ ] Test on real phones (2 to 4 devices).

### Step 4 — App screens · 6 tasks

- [x] Home: **"Play with friends"** → **Host** or **Join**.
- [x] Lobby: the players' nicknames, ready flags, and the empty seats that will be bots.
- [x] **Dice roll animation** and team reveal.
- [x] The table driven by a `RemoteSession` (the same table screen as solo).
- [x] **60 s timer** ring around the player whose turn it is.
- [x] FR / MG texts.

### Step 5 — Bluetooth / Wi-Fi Direct · 4 tasks

- [x] Google Nearby Connections (Android): host advertises, guests discover and connect, **without Wi-Fi or a
  router**.
- [x] Same protocol over the Nearby channel.
- [x] Bluetooth / nearby-devices permissions, requested only when "Play with friends" is used.
- [ ] Test on real phones.

### Step 6 — Connection drops · 4 tasks

- [x] A guest reconnects automatically: the host sends the full view, then the missed events.
- [x] A guest away too long is replaced by a bot until they come back.
- [x] If the host phone leaves, the game ends cleanly for everyone, with a clear message.
- [x] **Tests**: drops in the middle of a trick, a phone coming back at the wrong moment, duplicate messages.

## 5. Later — online play (once hosting is decided)

These steps reuse the host and the protocol unchanged.

- Run the host on an internet server: Docker image, `wss://`, staging and prod servers, automatic deployment.
  Hosting costs about €5–10/month, or less on a free tier to start.
- Private rooms with remote friends (a code or a WhatsApp / Messenger link).
- **Quick play with strangers** (matchmaking queue), report / block a player.
- Optional account (Google or phone number) and stats: games played, wins, capots.
- Preset quick messages and emojis in FR / MG (no free chat, which would need moderation).
- Replays, spectators, tournaments.

## 6. Protocol (sketch)

Guest → host:

| Message | Content |
|---|---|
| `hello` | protocol version, device id, nickname, reconnection token |
| `ready` | ready / not ready |
| `action` | `bid` / `play`, with a **sequence number**: an action sent twice counts once |
| `ping` | presence |

Host → guest:

| Message | Content |
|---|---|
| `room` | room state (nicknames, ready flags, empty seats) |
| `dice` | each seat's roll, and the resulting teams and seats |
| `view` | the player's full view (on connection or reconnection) |
| `event` | one numbered game event, including the timer deadline |
| `error` | code + message (move rejected, room full, outdated version…) |

## 7. Security

- Authoritative host: a guest phone can neither break the rules nor see the other hands.
- In local play the host phone holds every hand in memory (never on screen). This is accepted between players in
  the same room. Online play with strangers will use an internet host only.
- Room codes and QR codes are short-lived. Limits on join attempts and on messages per second.
- No account and no personal data: a nickname only.

## 8. Tests

| Level | What |
|---|---|
| Engine | JSON round trip; views leak nothing; replaying a log gives the same state; lowest legal card |
| Protocol | Each message encodes and decodes unchanged; an incompatible version is rejected cleanly |
| Host | Simulated clients × hundreds of games; dice and ties; timer with a fake clock; reconnections |
| App | `RemoteSession` against a fake host; lobby and dice screens; offline indicator |
| Devices | Wi-Fi, hotspot and Bluetooth games on 2 to 4 real phones |

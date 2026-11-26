# ADR 0002 — Multiplayer: an authoritative host, local first

- **Status**: accepted (2026-11-26). Local play first; online play later.
- **Detailed plan**: [`docs/plans/multiplayer.md`](../plans/multiplayer.md)

## Context

- Today a single player plays against 3 bots, and the whole game runs on the phone (`TableGame`).
- Goal: 2, 3 or 4 humans playing on different phones, with bots in the empty seats.
- Audience: mostly in Madagascar. That means entry-level Android phones, and mobile data that is sometimes slow,
  expensive or interrupted.
- In a card game **each player must see only their own hand**.
- Product owner decisions (2026-11-26):
  - **Audience**: friends and strangers alike.
  - **Accounts**: none; a nickname is enough.
  - **Turn timer**: 60 s, after which the lowest legal card is played automatically.
  - **Teams**: decided by a dice roll.
  - **Cut**: random, never done by hand.
  - **Hosting**: no internet server for now.
  - **Connections**: local play over Wi-Fi and Bluetooth is wanted.

## Options compared

| Criterion | A. Peer-to-peer, one phone hosts (local) | B. Realtime backend (Firebase, Supabase) | C. Dart game server on the internet |
|---|---|---|---|
| Works without internet / hosting | ✅ Wi-Fi, hotspot, Bluetooth | ❌ | ❌ needs hosting |
| Remote play, strangers | ❌ same room only | ✅ | ✅ |
| Hidden hands (anti-cheat) | ⚠️ the host phone holds all hands in memory (never shown); fine between friends in the same room | ⚠️ only with server functions | ✅ only the server knows the hands |
| Reuse the `belote_engine` package | ✅ | ❌ rules rewritten in JS/SQL | ✅ |
| Cost | Free | Free at first, then pay-as-you-go | ~€5–10/month |

## Decision

**One "host" component, written in Dart, which is the authority for a game.** It reuses `packages/engine` as is:

- it shuffles, cuts and deals, rolls the dice for the teams, validates every action, runs the bots and the turn
  timer, and computes the score;
- it sends each player **only their own view**: their hand, the cards on the table, the bids, the score, and how
  many cards the others hold;
- every exchange goes through one **message protocol** (`packages/protocol`, compact JSON), whatever the transport.

The host runs **on a phone first** (option A). That phone's player creates the room, and the others join over:

1. **Wi-Fi**: the same router or the host's phone hotspot, using WebSocket on the local network;
2. **Bluetooth / Wi-Fi Direct**: Google Nearby Connections, Android, which needs no router at all.

Later, when hosting is decided, **the same host code runs on an internet server** (option C) for remote friends and
strangers. The phones then use the same protocol over `wss://`. Nothing in the app or the protocol changes.

## Consequences

- The engine must **serialise itself** (JSON) and produce a **per-player view**.
- The repo gains a shared `packages/protocol` package and a `packages/host` package. The host can be embedded
  in the app (local play) or run on a server (online play).
- The app talks to a `GameSession`: local (bots, offline, as today) or remote (a host on another phone, later a
  server).
- In local play the host phone could, in theory, be modified to show the other hands. This is accepted between
  players sitting at the same table. Online play with strangers will only use an internet host.
- Single-player against the bots stays available offline.

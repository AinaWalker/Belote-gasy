# ADR 0002 — Multiplayer: authoritative Dart server

- **Status**: proposed (to be validated)
- **Date**: 2026-11-26
- **Detailed plan**: [`docs/plans/multiplayer.md`](../plans/multiplayer.md)

## Context

- Today a single player plays against 3 bots, and the whole game runs on the phone (`TableGame`).
- Goal: 2, 3 or 4 humans playing on different phones, with bots in the empty seats.
- Audience: mostly in Madagascar. That means entry-level Android phones, and mobile data that is sometimes slow,
  expensive or interrupted.
- In a card game **each player must see only their own hand**. If a phone receives the other hands, a modified
  app can cheat.

## Options compared

| Criterion | A. Peer-to-peer (local Wi-Fi / Bluetooth) | B. Realtime backend (Firebase, Supabase) | C. Dart game server (chosen) |
|---|---|---|---|
| Remote play | ❌ same room only | ✅ | ✅ |
| Hidden hands (anti-cheat) | ❌ one phone hosts and sees everything | ⚠️ only with server functions | ✅ the server sends each player only their own hand |
| Reuse the `belote_engine` package | ✅ | ❌ rules rewritten in JS/SQL | ✅ the same Dart code, already tested (163 tests) |
| Cost | Free | Free at first, then pay-as-you-go | Small server (~€5–10/month to start) |
| Weak network | ✅ no internet needed | ⚠️ heavy SDKs | ✅ tiny messages (WebSocket) |
| Effort | Medium (discovery, host) | Medium | Medium to high (a server to host) |

## Proposed decision

**Option C: an authoritative game server written in Dart** that reuses `packages/engine` as is.

- The **server is the single source of truth**. It shuffles, cuts and deals, validates every action, and
  computes the score.
- Each phone receives **only its own view**: its hand, the cards on the table, the bids, the score, and how
  many cards the others hold.
- Messages go over an **encrypted WebSocket (`wss://`)** in compact JSON.
- The app keeps **the same table screen**. It talks to a "game session", which is either local (bots, as
  today) or remote (server).

## Consequences

- The engine must **serialise itself** (JSON) and produce a **per-player view**.
- The repo gains a `server/` folder and a shared `packages/protocol` package for the message types.
- A small server must be hosted, monitored and paid for, with a **staging** and a **prod** environment.
- The interactive cut (R-DEAL-02) becomes necessary, because a human cuts for the others.
- Single-player against the bots stays available offline.

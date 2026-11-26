# Protocol spec — phone ↔ host

> Version: **protocol 1** (2026-11-26). Rules of the room: [`multiplayer.md`](multiplayer.md).
> The protocol is the same over every transport: local Wi-Fi (WebSocket), Bluetooth / Wi-Fi Direct
> (Nearby Connections) and, later, the internet (`wss://`).

## 1. Framing — `P-FRAME`

| ID | Rule |
|---|---|
| P-FRAME-01 | Each message is **one UTF-8 JSON object**: one WebSocket text frame, or one Nearby payload. |
| P-FRAME-02 | A message is at most **8 KB**. |
| P-FRAME-03 | Every message has a type field `"t"`. Unknown fields are ignored, so that older phones keep working. |
| P-FRAME-04 | The first message from a phone is `hello`. The host answers `welcome` or `error`, then closes on error. |
| P-FRAME-05 | The host rejects a `hello` whose protocol version `"v"` it does not support, with error `version`. |

## 2. Encodings — `P-ENC`

| Value | Encoding | Examples |
|---|---|---|
| Card | suit letter `C D H S` + rank `A K Q J T 9 8 7` | `"HJ"` (♥J), `"ST"` (♠10), `"C7"` |
| Seat | `"S"`, `"E"`, `"N"`, `"W"` (engine seats) | |
| Team | `"NS"`, `"EW"` | |
| Mode | `"clubs"`, `"diamonds"`, `"hearts"`, `"spades"`, `"noTrumps"`, `"allTrumps"` | |
| Bid | `{"k":"announce","mode":…}`, `{"k":"accept"}`, `{"k":"double","target":…}`, `{"k":"redouble","target":…}` | |
| Multiplier | `1`, `2`, `4` | |
| Time | milliseconds since the Unix epoch, **host clock**. A phone shows the remaining time as `deadline − hostNow` (it gets `hostNow` with every event) | |

## 3. Phone → host — `P-UP`

| Type | Fields | When |
|---|---|---|
| `hello` | `v` (protocol version), `device` (random id), `nick`, optional `token` (reconnection), optional `lastEvent` | First message |
| `ready` | `ready` (bool) | In the lobby |
| `settings` | `difficulty` (`easy`/`medium`/`hard`) | Lobby, creator only |
| `start` | — | Lobby, creator only |
| `bid` | `seq`, `bid` | Bidding, own turn |
| `play` | `seq`, `card` | Trick play, own turn |
| `next` | — | Deal summary shown: ready for the next deal |
| `newMatch` | `reroll` (bool) | Match over, creator only |
| `leave` | — | Any time |
| `ping` | — | Every 5 s when nothing else is sent |

`seq` is a number that the phone increases by 1 for each action. The host applies an action only if its `seq` is
greater than the last one applied for that phone (R-MP-LINK-08).

## 4. Host → phone — `P-DOWN`

| Type | Fields | When |
|---|---|---|
| `welcome` | `token`, `seat` (null in the lobby), `room` | Answer to `hello` |
| `room` | `players` (nick, ready, connected), `creator`, `difficulty`, `phase` (`lobby`/`playing`/`over`) | Whenever the lobby changes |
| `dice` | `rounds`: list of `{seats or players: roll}`; `seating` (seat per player and bot) | Game start |
| `view` | the player's full view (R-MP-VIEW): hand, hand sizes, dealer, turn, deadline, bids, contract, trick on table, last trick, tricks per team, score, target, legal bids / cards | After `welcome` once seated, and on reconnection |
| `event` | `n` (event number, from 1, increasing by 1), `hostNow`, `e` (event body, below), and the player's updated `hand`, `legal` and `deadline` when they change | Each game event |
| `error` | `code`, `message` | Rejected message |
| `closed` | `reason` (`hostLeft`, `kicked`, `roomClosed`) | The host closes the connection |

Event bodies `e`:

| `e.k` | Fields |
|---|---|
| `deal` | `dealer`, `handSizes` (5 cards each). The player's own cards come in `hand` |
| `bid` | `seat`, `bid`, `auto` (true when the timer played it) |
| `contract` | `mode`, `multiplier`, `announcer` |
| `dealRest` | `handSizes` (8 cards each) |
| `card` | `seat`, `card`, `auto`, `master` (true for a master card, to trigger the effect) |
| `trick` | `winner`, `cards` |
| `dealOver` | `cardPoints` per team, `points` per team, `sweep` |
| `matchOver` | `winner`, `score` |
| `seat` | `seat`, `nick` or `bot`, `connected` (a player left, came back, or a bot took over) |

## 5. Errors — `P-ERR`

| Code | Meaning |
|---|---|
| `version` | Protocol version not supported |
| `full` | Room full |
| `nick` | Nickname invalid or taken |
| `started` | Game already started (and no valid token) |
| `notCreator` | Only the creator may do this |
| `notReady` | Not every guest is ready |
| `turn` | Not your turn |
| `illegal` | Bid or card not allowed by the rules |
| `bad` | Message not understood |
| `rate` | Too many messages (the guest is disconnected) |

## 6. Example

```
phone → {"t":"hello","v":1,"device":"d-7f3a","nick":"Bema"}
host  → {"t":"welcome","token":"r-91c2…","seat":null,"room":{…}}
phone → {"t":"ready","ready":true}
        … creator starts …
host  → {"t":"dice","rounds":[{"Aina":5,"Bema":2,"bot1":6,"bot2":3}],"seating":{"bot1":"S","Aina":"N","bot2":"E","Bema":"W"}}
host  → {"t":"event","n":1,"hostNow":1764190000000,"e":{"k":"deal","dealer":"N","handSizes":{"S":5,"E":5,"N":5,"W":5}},"hand":["HJ","H9","SA","C7","D8"]}
host  → {"t":"event","n":2,"hostNow":1764190000800,"e":{"k":"bid","seat":"W","bid":{"k":"announce","mode":"hearts"},"auto":false}}
phone → {"t":"bid","seq":1,"bid":{"k":"accept"}}
```

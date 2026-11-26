# Credits

## Game rules

Belote Gasy implements **Giretra**, the Malagasy belote. The rules in
[`specs/giretra-rules.md`](specs/giretra-rules.md) were established from these sources:

- The open-source **Giretra** project, <https://github.com/giretra/giretra>, licensed under the
  [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0) (© 2025 The Giretra Contributors).
  When its documentation and its code disagree, we follow the code (see [`specs/decisions.md`](specs/decisions.md)).
- The rules pages of <https://www.giretra.com> (`/learn`, `/coming-from-belote`, `/vocabulary`).

**Belote Gasy does not reuse any source code from the Giretra project.** The engine
(`packages/engine`, package `belote_engine`) is an independent implementation in Dart, written test-first from
our own specification. Game rules as such are not protected by copyright. We credit the project because its
work made a precise specification possible.

The French / Malagasy game vocabulary ([`specs/vocabulary.md`](specs/vocabulary.md)) matches the terms players
already know from Giretra.

"Giretra" is the name of the game. Belote Gasy is not an official Giretra product, and it is not affiliated with
or endorsed by the Giretra project.

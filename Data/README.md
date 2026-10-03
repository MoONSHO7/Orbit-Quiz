# Persistence

## Description

Orbit-Games account state, shared preferences and isolated per-game-type data.

## Purpose

Keep root save validation separate from mode-owned accounting and presentation.

## Implementation

`Store.lua` owns `OrbitGamesDB`. The selected mode, nonempty Host-to audience selection and minimap preferences live at the root; game-owned data lives under `modes[modeId]`. Host audiences normalize to detached `server`, `guild` and `party` booleans before every registered storage owner validates its mode data without side effects. The store binds data only after the entire root validates. The schema-7 Quiz payload is `modes.quiz`.

`Modes/Quiz/Data/PersonalScores.lua` validates Quiz receipts, keeps signed per-pack accounting and projects detached score rows whose totals floor at zero. Compressed host/session/round ranges continue to prevent duplicate credit across reloads and delayed results.

## Gotchas

- Root validation rejects malformed or newer-version data before binding any mode or replacing `OrbitGamesDB`.
- Keep pack IDs, rules keys, scoring versions, receipt identities and archive arithmetic byte-for-byte compatible.
- Only confirmed closed Quiz results affect personal scores. WoW writes on normal logout/reload; crashes can lose recent progress.
- The saved signed Quiz balance may be negative so wrong guesses at zero still offset later gains; public pack summaries and score rows never expose less than zero.
- Shared preferences and mode data must not replace one another during a partial save.
- Data for an unregistered mode is discarded during normalization. A saved selection for a removed mode falls back to the registered default.
- Older roots without Host-to data default to all three audiences. Malformed or empty selections reject atomically rather than producing an undiscoverable host.
- The live minimap table is retained by LibDBIcon; do not copy or replace it after registration.

## References

- [Quiz accounting](../Modes/Quiz/README.md), [network transport](../Network/README.md), [shared UI](../UI/README.md) and [regressions](../Dev/Tests/README.md).

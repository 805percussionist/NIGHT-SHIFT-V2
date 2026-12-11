# C03 native queue fixture

`scripts/wave_queue.gd` accepts a seed, monotonically increasing encounter ID, approved input counts by role, stable lane IDs and a cap. The same seed and input on Godot 4.5.1 produce the same queue across dictionary/array insertion order and different caps. Take a batch only on an authorized simulation tick; report pending and active separately. Resolve by encounter and actor ID; repeated or stale callbacks are rejected. No XP, payout or lane-specific spawning is in this module.

Godot 4.5.1: `--headless --path . --script tests/test_wave_queue.gd` passes; the two fixtures each drain 32 entries, and reduced caps never discard an entry. Lane IDs are test fixtures. C03 still needs W06 and actual runtime mounting before acceptance.

## Mounted on the actual opening (C03)

The startup installs RunController and EncounterDirector against the named north route. Inputs use typed role and lane collections; fixed ticks emit entries from the actual route start, cap active actors, and publish inbound/active separately. The mounted test covers pause/resume, refill, stale IDs on wave rollover, and reaching report only when all emitted actors are resolved. No actor motion or purchase UI is included in this packet.

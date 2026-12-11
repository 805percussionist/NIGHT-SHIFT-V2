# Run state, save and input contracts

## Ownership

- **RunController:** owns phase and tick boundary. Phases are PREP, DEFENDING, REPORT, DEFEAT. Pause is orthogonal and freezes simulation clocks, not camera or modal navigation.
- **Placement:** pad IDs are stable. Preview quotes are ephemeral (pad, role, integer price, revision). Confirm rechecks phase, slot occupancy, price and balance atomically; invalid or stale confirmations debit zero and do not move a route. Cancel, changing selection and deploying clear pending quotes.
- **WaveDirector:** stores wave, encounter identity, queued units, live unit count and public pending/active counters. Spawn order is repeatable for a fixed seed and branch, not promised bitwise identical on every device. Runtime concurrency is bounded; excess units remain queued rather than disappearing.
- **Economy:** credits are integers; only RunController-authorized transactions spend them. Rewards keyed by encounter ID are granted once on normal clear. Defeat cannot replace a last-good preparation checkpoint.
- **SaveService:** versioned checkpoint after wave clear and successful prep transactions. Temporary write, validate, rotate previous fallback, atomic rename where supported. Validate types, ranges and known IDs; distinguish future schema from corrupt data. Never persist an in-flight quote or unfinished-wave rewards.
- **HUD:** subscribes to a read-only view model; input only submits commands. Always expose wave and current credits, keep home/perimeter low center, and provide readiness/affordability without relying solely on color. Keep a visible return affordance if cinema hides the HUD.

## Test order

1. Confirm a valid quote twice: one placement, one debit, a valid after-save snapshot.
2. Close the preview, switch pad, or deploy: old confirm is rejected without debit.
3. Pause mid-encounter: neither time nor spawn queue moves; resume preserves spawn order.
4. Empty queue with one live unit: no reward. Resolve last unit: one report and one reward even on repeated ticks.
5. Fail mid-wave then reload: resume last safe checkpoint and no duplicated payout. A corrupt primary must not clobber a validated backup.

## Scope

This is a contract for the actual Godot implementation, not a claim of runtime checks or code imported from NIGHTFALL.

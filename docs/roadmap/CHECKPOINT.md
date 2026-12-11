# Where to resume

**Phase:** Preproduction. **Active next packet:** F08, Choose a device test matrix.

- F01: Independent V2 repository baseline verified at `d5539e9`.
- F02: [Approved requirements reconciled](../preproduction/BLUEPRINT_RECONCILIATION.md).
- F03: [First native 3D proof and slice written](../preproduction/SLICE_DESIGN.md).
- F04: [Eight candidate files verified by hash](../preproduction/ASSET_INTAKE.md). No V2 import is implied.
- F05: [Native landscape Godot boot proven](../preproduction/GODOT_BOOTSTRAP.md) from an asset-free clean checkout.
- F06: [State and transaction contract written](../preproduction/STATE_CONTRACT.md).

- F07: [Opening builds compared](../preproduction/OPENING_BALANCE_PROBE.md); balance is provisional.

## Next session, exact handoff

Open F08 in [Foundation](01-foundation.md). Define low, middle and high Android device rows with traceable build, player actions, and measured results. Leave unavailable devices untested. F09 remains independently ready; F10 still gates leaving preproduction. The native boot and balance probe are not a playable slice.

Update [progress.json](progress.json) when a result changes, keep this front page and the actual record aligned, and run `python3 tools/roadmap_check.py` before committing. Do not edit completed packets to manufacture completion. A blocker must name what would unblock it.

## Parallel streams: reuse the existing drafts

- **F07:** [Combat math](../COMBAT_MATH.md), [economy draft](../ECONOMY.md), and the [existing model](../../models/balance.py) are inputs to the verified preproduction probe. The actual Godot balance and two viable in-game builds remain unverified.
- **F09:** [The existing risk register](../RISKS.md) is the source. Assign owners and mitigation evidence rather than making a competing register.
- **World, HUD and restoration:** preserve [world design](../WORLD.md), [HUD contract](../HUD_CONTRACT.md), and [settlement design](../SETTLEMENT.md). Use each when its roadmap packet becomes active.
- Before changing a packet or shared file, fetch current `main` and identify concurrent changes. Keep docs and tests isolated to the assigned paths; never force-push or treat a private chat as a shared lock.

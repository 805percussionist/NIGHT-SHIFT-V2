# Where to resume

**Phase:** Preproduction. **Active next packet:** F07, Write the provisional balance model.

- F01: Independent V2 repository baseline verified at `d5539e9`.
- F02: [Approved requirements reconciled](../preproduction/BLUEPRINT_RECONCILIATION.md).
- F03: [First native 3D proof and slice written](../preproduction/SLICE_DESIGN.md).
- F04: [Eight candidate files verified by hash](../preproduction/ASSET_INTAKE.md). No V2 import is implied.
- F05: [Native landscape Godot boot proven](../preproduction/GODOT_BOOTSTRAP.md) from an asset-free clean checkout.
- F06: [State and transaction contract written](../preproduction/STATE_CONTRACT.md).

## Next session, exact handoff

Open F07 in [Foundation](01-foundation.md). Reuse the existing balance model and compare at least two documented opening builds with repeatable inputs and pass conditions. F08 (device matrix) and F09 (risk owners and mitigations) can proceed independently once their owners are clear; F10 still blocks moving beyond preproduction. The native boot is not a playable slice or an Android export.

Update [progress.json](progress.json) when a result changes, keep this front page and the actual record aligned, and run `python3 tools/roadmap_check.py` before committing. Do not edit completed packets to manufacture completion. A blocker must name what would unblock it.

## Parallel streams: reuse the existing drafts

- **F07:** [Combat math](../COMBAT_MATH.md), [economy draft](../ECONOMY.md), and the [existing model](../../models/balance.py) are inputs, not missing files to recreate. Extend or validate them only with a scoped assignment; comparing two opening builds and wave budgets is still owed.
- **F09:** [The existing risk register](../RISKS.md) is the source. Assign owners and mitigation evidence rather than making a competing register.
- **World, HUD and restoration:** preserve [world design](../WORLD.md), [HUD contract](../HUD_CONTRACT.md), and [settlement design](../SETTLEMENT.md). Use each when its roadmap packet becomes active.
- Before changing a packet or shared file, fetch current `main` and identify concurrent changes. Keep docs and tests isolated to the assigned paths; never force-push or treat a private chat as a shared lock.

# Where to resume

**Phase:** Preproduction. **Active next packet:** F05, Bootstrap a clean Godot project.

- F01: Independent V2 repository baseline verified at `d5539e9`.
- F02: [Approved requirements reconciled](../preproduction/BLUEPRINT_RECONCILIATION.md).
- F03: [First native 3D proof and slice written](../preproduction/SLICE_DESIGN.md).
- F04: [Eight candidate files verified by hash](../preproduction/ASSET_INTAKE.md). No V2 import is implied.
- F06: [State and transaction contract written](../preproduction/STATE_CONTRACT.md).

## Next session, exact handoff

Open F05 in [Foundation](01-foundation.md). On this repo only, add a minimal Godot 4.5.1 landscape project, a native Node3D scene and Camera3D, plus a render-independent boot assertion. Reproduce from a clean checkout; record the engine version, exact command and result. Don't bundle third-party assets, export an APK or call it a playable slice. F07 (comparative opening-balance evidence), F08 (device matrix), and F09 (risk owners and mitigations) are still open; F10 blocks moving beyond preproduction.

Update [progress.json](progress.json) when a result changes, keep this front page and the actual record aligned, and run `python3 tools/roadmap_check.py` before committing. Do not edit completed packets to manufacture completion. A blocker must name what would unblock it.

## Parallel streams: reuse the existing drafts

- **F07:** [Combat math](../COMBAT_MATH.md), [economy draft](../ECONOMY.md), and the [existing model](../../models/balance.py) are inputs, not missing files to recreate. Extend or validate them only with a scoped assignment; comparing two opening builds and wave budgets is still owed.
- **F09:** [The existing risk register](../RISKS.md) is the source. Assign owners and mitigation evidence rather than making a competing register.
- **World, HUD and restoration:** preserve [world design](../WORLD.md), [HUD contract](../HUD_CONTRACT.md), and [settlement design](../SETTLEMENT.md). Use each when its roadmap packet becomes active.
- Before changing a packet or shared file, fetch current `main` and identify concurrent changes. Keep docs and tests isolated to the assigned paths; never force-push or treat a private chat as a shared lock.

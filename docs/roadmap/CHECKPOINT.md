# Where to resume

**Phase:** Preproduction. **Active next packet:** F05, Bootstrap a clean Godot project.

- F01: Independent V2 repository baseline verified at `d5539e9`.
- F02: [Approved requirements reconciled](../preproduction/BLUEPRINT_RECONCILIATION.md).
- F03: [First native 3D proof and slice written](../preproduction/SLICE_DESIGN.md).
- F04: [Eight candidate files verified by hash](../preproduction/ASSET_INTAKE.md). No V2 import is implied.
- F06: [State and transaction contract written](../preproduction/STATE_CONTRACT.md).

## Next session, exact handoff

Open F05 in [Foundation](01-foundation.md). On this repo only, add a minimal Godot 4.5.1 landscape project, a native Node3D scene and Camera3D, plus a render-independent boot assertion. Reproduce from a clean checkout; record the engine version, exact command and result. Don't bundle third-party assets, export an APK or call it a playable slice. F07 (balance hypotheses), F08 (device matrix), and F09 (risk register) are still open; F10 blocks moving beyond preproduction.

Update [progress.json](progress.json) when a result changes, keep this front page and the actual record aligned, and run `python3 tools/roadmap_check.py` before committing. Do not edit completed packets to manufacture completion. A blocker must name what would unblock it.

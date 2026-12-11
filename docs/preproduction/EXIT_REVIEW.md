# F10 | Preproduction exit: approved to begin proof construction

## Evidence reviewed
- [Blueprint reconciliation](BLUEPRINT_RECONCILIATION.md) and [slice design](SLICE_DESIGN.md): native 3D, landscape Android, one first lane, zero new spending, no arbitrary campaign cap, no reuse of either legacy project's source or saves.
- [Asset intake](ASSET_INTAKE.md): eight original candidates assessed by exact hash; rights holds remain; project-authored blockout can proceed without copying assets.
- [Godot boot](GODOT_BOOTSTRAP.md) and [state contract](STATE_CONTRACT.md): standalone, native scene verified in clean Godot 4.5.1. Work on prep, combat, recap and save flows remains separate.
- [Balance probe](OPENING_BALANCE_PROBE.md): two affordable opening models reproduced; Precision has not yet earned its extra cost. No in-game balance gate passed.
- [Device matrix](DEVICE_TEST_MATRIX.md) and [risk register](../RISKS.md): reproducible evidence policy, accountable job roles and documented fallbacks; all Android rows are still untested.

## Gate decision
The runnable baseline and the prerequisite evidence allow **vertical slice development**, not acceptance of a vertical slice. W01 owns the world route and four pads; C01 owns the state controller; A01 owns asset provenance. Coordinate path ownership before taking a packet. Q06 plans the Android export only after its listed prerequisites; Q07 requires first-build approval and signature/manifest checks; Q08 requires actual physical devices. No APK is implied by this gate, and no premature promotion to Alpha is allowed.

## Reproducible check
Fresh archive, Godot 4.5.1 headless ordinary launch and native scene proof, four device-matrix checks, four prior roadmap checks, and seven existing model checks passed. The F10 record names the next task without reopening a past packet. Re-run `python3 tools/roadmap_check.py`, `python3 tools/device_matrix_check.py` and each referenced evidence procedure whenever its inputs change.

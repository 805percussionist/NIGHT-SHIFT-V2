# C01 | Fixed-tick run controller

Use the reusable `scenes/run_controller.tscn` in a future gameplay scene. The current Godot bootstrap and world files are intentionally unchanged so the north-lane work can integrate it without a path collision.

- PREP accepts one deployment with a nonnegative encounter seed. DEFENDING emits ordered 20 Hz logical ticks; REPORT follows zero queued and zero living enemies only after the first tick. Zero objective health takes precedence over clear. REPORT advances exactly one wave to PREP; DEFEAT cannot.
- Pause preserves seed, tick and fractional debt. UI handlers remain responsive because the pause flag freezes this controller, not the whole SceneTree. A hitch processes at most eight steps; ignored wall time is observable and does not discard units.
- Wave counting, spawn scheduling, state persistence, ledger grants, rendering, menus and scene placement do not exist in this component. These remain separate roadmap packets.

```sh
godot --headless --path . --script tests/test_run_controller.gd
godot --headless --path . --script tests/test_bootstrap.gd
```

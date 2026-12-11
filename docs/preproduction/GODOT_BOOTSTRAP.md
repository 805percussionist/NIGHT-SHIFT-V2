# F05 | Native Godot boot proof

This is an independent, asset-free Godot foundation for NIGHT SHIFT V2. It opens a native Node3D scene with an active orthographic Camera3D. The game viewport is 1280 × 720 and the handheld orientation is landscape. The renderer is GL Compatibility; these checks do not establish Android GPU performance.

## Reproduce from a fresh checkout

Use Godot 4.5.1. Run from the repository root (replace `godot` with the executable path if needed):

```sh
godot --version
godot --headless --path . --script tests/test_bootstrap.gd
godot --headless --path . --quit-after 3
python3 tools/roadmap_check.py
```

The test first failed against the test-only tree because it had no configured main scene. The staged source was then unpacked with `git archive` into a fresh directory with no `.godot` cache. With the official Linux build `4.5.1.stable.official.f62fdbde1`, the test and ordinary headless main-scene launch both exited 0. The test checks the pinned version, landscape orientation, wider-than-tall viewport, actual launch scene, native Node3D root, and active orthographic Camera3D belonging to the scene. The headless check is not a capture of rendered gameplay.

There are no external assets, dependencies, services, releases, Android exports, gameplay systems, or level geometry in F05. Use F07–F09 to finish preproduction; F10 gates opening W01 for the first actual lane.

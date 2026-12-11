# W03 | Native tactical camera module

**Standalone fixture verified. Integrated W03 acceptance stays open until W01 and W02 provide the actual route and objective.** No lane, pad, objective, bootstrap, or HUD file is changed here.

Instance `scenes/cameras/tactical_camera.tscn` below a stable world root, collect the actual entrance marker, four pad extents, gate bounds and objective silhouette, then pass their **world-space** positions to `calibrate_home(points)`. Use bounds/corners, not only the origin of a tall object. The native orthographic projection is centered on the projected landmarks with a 10% default edge margin for the minimum aspect ratio. Wider landscape viewports grow horizontally without clipping the height. Exact safe-area layout still belongs to U02/Q04.

`restore_home()` restores transform, orthographic mode, projection size, clip planes and zero offsets. It never modifies landmarks, placement, targeting or the authoritative run state. Pan/pinch and cinematic presets remain W04/W05.

```sh
godot --headless --path . --script tests/test_tactical_camera.gd
```

The script directly checks Godot's projected points against the viewport at **960 × 540, 1280 × 720, and 1600 × 720** using only the provisional blueprint entrance, pad and gate points plus a representative 3 m silhouette. It also tests exact restoration after moving/rotating the camera and changing its projection and offsets, and verifies that invalid calibration leaves the previous home intact. None of the test points enter the shipped world. Mount this module and repeat the projection check plus real render after W01/W02 merge; do not mark W03 done based on this fixture alone.

# W03 | Native tactical camera module

**Standalone fixture verified. Integrated W03 acceptance stays open until W01 and W02 provide the actual route and objective.** No lane, pad, objective, bootstrap, or HUD file is changed here.

Instance `scenes/cameras/tactical_camera.tscn` below a stable world root, collect the actual entrance marker, four pad extents, gate bounds and objective silhouette, then pass their **world-space** positions to `calibrate_home(points)`. Use bounds/corners, not only the origin of a tall object. The native orthographic projection is centered on the projected landmarks with a 10% default edge margin for the minimum aspect ratio. Wider landscape viewports grow horizontally without clipping the height. Exact safe-area layout still belongs to U02/Q04.

`restore_home()` restores transform, orthographic mode, projection size, clip planes and zero offsets. It never modifies landmarks, placement, targeting or the authoritative run state. Pan/pinch and cinematic presets remain W04/W05.

```sh
godot --headless --path . --script tests/test_tactical_camera.gd
```

The script directly checks Godot's projected points against the viewport at **960 × 540, 1280 × 720, and 1600 × 720** using only the provisional blueprint entrance, pad and gate points plus a representative 3 m silhouette. It also tests exact restoration after moving/rotating the camera and changing its projection and offsets, and verifies that invalid calibration leaves the previous home intact. None of the test points enter the shipped world. Mount this module and repeat the projection check plus real render after W01/W02 merge; do not mark W03 done based on this fixture alone.

## Mounted opening verification (W03)

The actual startup scene now uses the tactical camera. Its home is fitted from the native road and route, four complete pad bounds, and the ryokan geometry including the gate and roof. It preserves the existing static opening pose only as a fallback for failed calibration. It does not frame the whole expansion terrain.

Godot 4.5.1: `--headless --path . --script tests/test_tactical_world.gd` proves framing of the real geometry at 960×540, 1280×720 and 1600×720, including exact home restore after moving and zooming. The rendered 1280×720 startup was inspected, including both pad columns and the ryokan roof. Standalone touch and cinema fixtures still pass, but their input/UI are separate W04/W05 integrations.

## Mounted touch routing (W04)

The startup scene now binds `BattlefieldTouch` to the calibrated native Camera3D. A single drag pans within the opening bounds and two fingers pinch between 60% and 118% of the home frame height. A GUI consuming input takes precedence; an unclaimed stationary release emits one field-selection intent, not a purchase. Dragging, pinching, a cancelled contact, and suspending input do not emit that intent. The pad hit-test and full build UI remain separate work. The code owns no economy state.

Godot 4.5.1: `--headless --path . --script tests/test_touch_world.gd` sends synthetic screen touches through the actual boot scene's viewport. A menu Control receives its events while the world camera stays put; field drag and pinch change camera position and size without changing a wired placement test fixture's selected pad or credits. A deliberate field tap selects in that fixture and still spends zero. Camera, placement and opening-world regression scripts pass. This verifies Godot routing, not physical touch hardware.

## Mounted cinema (W05)

Cinema now uses a separate perspective Camera3D and two native marker pairs: the low North Approach and a side angle on the ryokan. The permanent Restore Tactical control returns to the exact previous pan and zoom. Normal battlefield gestures suspend while Cinema is active. The simulation continues according to its own phase controller; Cinema issues no tick, selection, or economy commands.

Godot 4.5.1: `--headless --path . --script tests/test_cinematic_world.gd` opens the active scene, uses each scene control, verifies a distinct second angle and restores exact tactical framing without changing a pending selection or credits. A desktop GL Compatibility render of each 1280×720 view was inspected, including the return control and visible gate. These are blockout shots, not finished environment art. Preview-only ambient fill does not alter tactical lighting.

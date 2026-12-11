# W04 | Tactical touch input, standalone fixture

`scripts/camera/tactical_touch.gd` clamps one-finger pan to supplied XZ bounds and two-finger zoom to a supplied size range. It receives events only after the input router has determined UI ownership; captured events cannot start a camera gesture, and modal/cinematic changes call `set_suspended(true)` to clear contacts. No movement uses or changes pad selection, credits, or gameplay actors.

```sh
godot --headless --path . --script tests/test_tactical_touch.gd
```

The fixture passes UI capture, pan clamping without height drift, pinch zoom clamp without pan, and gesture cancellation. W04 remains open until W03 integrates with the actual lane and U02's input surfaces can be observed; there is no live input hookup yet. Validate the router on real menus before claiming phone controls.

# W05 | Separate cinematic preview and exact return

`scripts/camera/cinematic_switch.gd` activates a separate native perspective camera aimed at a world marker using an offset. It does not overwrite the tactical camera's position, orientation, projection or zoom. Binding requires both cameras to be in the same viewport. Use the preview signal to suspend tactical input and show a persistent **Restore Tactical** control when wiring the HUD. No signal is bound to wave start or turret actions.

```sh
godot --headless --path . --script tests/test_cinematic_switch.gd
```

The fixture checks valid/invalid entry, the active Camera3D, and return to the same tactical pose and zoom. W05 stays open until W04 is integrated and the actual control and camera placement are visually verified. There is no first-person/shoulder mode or changes to north-lane geometry here.

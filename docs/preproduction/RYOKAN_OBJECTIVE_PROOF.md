# W02 objective blockout and expansion footprint

The startup scene now places a gabled ryokan and an open, flanked gate at the south end of the north approach. The gate is centered on the Path3D endpoint and clears the road horizontally and visually. The ryokan sits behind the gate and the roof silhouette identifies the objective from the opening camera. This is geometry for layout validation, not finished art, damageable doors or navigation.

The scene reserves a provisional 256 × 256 m footprint. The 29 m starter route and its four pads are unchanged, and the camera still opens on that starting pocket. Extra ground is not playable city content or a scroll bound. Later districts should load in separately from the opening scene instead of instancing the whole city at startup. The older village was not imported.

Godot 4.5.1: `--headless --path . --script tests/test_objective_blockout.gd` checks the gate alignment and clearance, actual startup terrain size, and complete roof/door framing. Run the same script with a window, then append `-- /absolute/preview.png` for a real image. The 1280×720 GL Compatibility frame was inspected: the approach, gate, roof and pads fit after reframing. W01 clearance, bootstrap and queue regression scripts also pass.

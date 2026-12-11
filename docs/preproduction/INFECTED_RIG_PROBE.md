# A03 | Existing human infected rig, motion proof

**Result:** Native Godot 4.5.1 technical motion probe passed at representative tactical framing. The original remains a candidate, not a selected or shipped horde model. No new character was generated.

![Ten real Godot frames of the existing infected rig](evidence/infected-rig-poses.webp)

Panels in reading order: two poses each for Idle, Walk, Run, Hit, and Death, at 20% and 68% of each clip. Rendered at 960 × 540 using an orthographic Camera3D (4 m height, approximately 13 m from focus), on a flat test ground. This is a native test scene, not the W01 world or a playable wave. The model is human-proportioned, with one skinned mesh, 66 skeletal bones, 66 binds, seven material surfaces and a measured rest height of 1.677 m.

| Clip | Sample times | Lowest toe relative to ground at each time |
|---|---|---|
| Idle | 0.80 / 2.72 s | +0.030 / +0.028 m |
| Walk | 0.38 / 1.29 s | +0.047 / +0.036 m |
| Run | 0.14 / 0.49 s | +0.064 / +0.059 m |
| Hit | 0.18 / 0.61 s | +0.049 / +0.040 m |
| Death | 0.60 / 2.04 s | +0.051 / +0.143 m |

The toe bones stayed above the test floor in these samples. This checks pose and root scale, not outsole contact over a full cycle, gait speed against route progress, or slopes; recheck those on the real lane. Keep collision and path speed authoritative, separate from this rig. The official listing reports ~80,407 triangles, so the full-quality model is a reference for small proofs, not a default crowd budget. Use reduced meshes or a neutral proxy until A08 has measured performance.

Tested exact SHA-256 `cc6df718b3a4e9d796a797ea3dde448e73e5fca8a236a160265a481a9cd0b639`. Reproduce from a graphical environment (not headless) using an existing output directory:

```sh
godot --rendering-method gl_compatibility --resolution 960x540 --path . --script tools/inspect_infected.gd -- /path/to/zombie-woman.glb /path/to/existing-directory
```

“Zombie Woman” by [vinish.dev](https://vinish.dev/free-3d-models/zombies), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), from the exact original GLB with embedded credit. The mesh and clip data were not modified; the contact sheet crops Godot captures. No model binary was published.

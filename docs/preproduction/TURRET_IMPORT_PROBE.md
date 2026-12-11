# A02 | First turret import: Arrow Tower

**Result:** Imports and renders in native Godot 4.5.1, but is rejected as a functional aiming tower as supplied. It remains a reference, not a game asset.

![Godot Compatibility render of the existing Arrow Tower](evidence/arrow-tower-import.webp)

- Tested source SHA-256: `7a4efea852207e0f08a9ef9f81398967b5fa5f6ae7f179640b856e3ee7a2f25b` (244,316 bytes). Its embedded asset metadata names the exact creator and CC BY 4.0.
- Godot produced a native `Node3D` named `Arrow Tower` containing one mesh with nine material surfaces. The bounding box is 2.50 m wide, 7.19 m tall and 2.50 m deep, centered on X/Z and grounded at Y=0. Seven JPEG maps are embedded; no external texture files are referenced. The Compatibility render showed the timber, masonry and tile materials.
- One authored GLB mesh node holds the whole roof, tower and crossbow. There is no separable yaw joint, pitch joint or muzzle socket. Rotating the mesh would rotate the building. Godot selected the first scene because the file has no default-scene field; the capture and scale are valid despite that non-fatal warning.
- Keep the original out of gameplay. Use a native aiming proxy with independent base, yaw, pitch and a separate marker until a vetted model has the required parts. Keeping visuals separate from gameplay is preferable to rotating the whole structure or inventing a socket from a baked mesh.

Reproduce in a graphical environment (not headless):
```sh
godot --rendering-method gl_compatibility --path . --script tools/inspect_turret.gd -- /path/to/arrow-tower.glb /path/to/evidence.png
```

Arrow Tower by [vinish.dev](https://vinish.dev/free-3d-models/tower-defense-kit), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The image is a Godot frame of the unmodified model; the GLB is not in this repository.

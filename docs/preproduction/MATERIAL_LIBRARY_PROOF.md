# A04 | Lightweight reusable timber and paving

![Native Godot renders of the original and resized map sets](evidence/material-swatches.webp)

**Left:** existing art library derivatives. **Right:** V2 material pack. **Top:** timber. **Bottom:** paving. Same plane, UV layout, framing and lighting. Plank joints and paving outlines remain legible at the sampled view; the two versions differ in small detail. This is a desktop Compatibility render, not an Android performance or close-up quality sign-off.

The two native materials use shared, repeatable color, normal and roughness textures. Keep world texture repeats separate rather than packing tile edges into an atlas that would bleed; this image is the comparison atlas, not a runtime texture. Use the lighter version for tactical distance. Retain the original artwork outside V2 for future close shots if testing justifies it.

| Family | Map | Source pixels | V2 pixels | Source bytes | V2 bytes |
|---|---|---:|---:|---:|---:|
| Timber | color | 4096² | 512² | 622,014 | 19,184 |
| Timber | normal | 1024² | 512² | 77,408 | 170,372 |
| Timber | rough | 1024² | 256² | 15,644 | 14,534 |
| Paving | color | 2048² | 512² | 1,308,562 | 110,570 |
| Paving | normal | 1024² | 512² | 387,552 | 452,446 |
| Paving | rough | 1024² | 256² | 107,348 | 29,128 |

Total source images were 2,518,528 bytes and V2 images are 796,234 bytes (68.4% smaller). Lossless encoding increases the two normal-map file sizes individually; the footprint reduction is for the set as a whole. These are on-disk source bytes, not VRAM or packaged APK figures. Source credits: [Poly Haven – CC0](../../assets/materials/CREDITS.md).

After a clean checkout, run:

```sh
godot --headless --editor --import --path .
godot --headless --path . --script tests/test_material_library.gd
godot --rendering-method gl_compatibility --resolution 960x540 --path . --script tools/render_material_swatches.gd -- /path/to/source-maps /tmp/swatches.png
```

Original source names use cedar_color/normal/rough and paving_color/normal/rough with WebP extensions. The test requires exactly the six expected map dimensions and enabled normal textures in both materials. Actual application to the battlefield remains W07.

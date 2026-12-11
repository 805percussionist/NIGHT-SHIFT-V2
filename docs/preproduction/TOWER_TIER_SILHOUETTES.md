# A07 | Visible tower upgrade tiers

![Grayscale native Godot render of tier one, two and three; overhead on top and low oblique below](evidence/tower-tiers-grey.webp)

Godot 4.5.1 Compatibility art fixture: **single cap**, **split fork**, **open crown**. Both views use the same neutral material and no labels or hue coding. At all three tiers the root and pad marker remain at local origin and the base retains a 1.45 m footprint. The stepped geometry is a reusable appearance prototype, not a purchasable tower, gameplay turret, cinematic camera implementation, or final shaded asset. No targeting, collision, stats, save identity or prices are assigned here.

The runtime test checks distinct component counts, valid tiers only, a stable root and pad marker, and no collision objects. The screenshots check legibility that component counts alone cannot establish. Later parts apply this visual progression to real combat towers through the presentation boundary.

```sh
godot --headless --path . --script tests/test_tower_tiers.gd
godot --rendering-method gl_compatibility --resolution 960x540 --path . --script tools/render_tower_tiers.gd -- /path/to/existing-output-directory
```

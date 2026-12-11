# A06 | Verified visual fallbacks and stable IDs

![Godot 4.5.1 native fallback fixtures: tower, infected and structure](evidence/visual-fallbacks.webp)

The new `scripts/visual_slot.gd` mounts artwork below a gameplay actor as a **mesh-only child**. If the selected mesh is absent or its required clip set is unavailable, the slot displays a distinct native primitive: tapered tower, humanoid-scale capsule, or structure box. These are QA placeholders, not characters or release art. A replacement removes the previous visual without touching the actor's collision, gameplay class, targeting, transform or save identity. For future save integration, persist gameplay/content IDs independently from cosmetic mesh and clip selection; a missing cosmetic must not invalidate the underlying save.

The Godot test verifies normal mounting, missing model/clip fallback, unchanged caller-supplied visual ID, and preserved collision sibling. No live gameplay scene is wired here. Reproduce in Godot 4.5.1:

```sh
godot --headless --path . --script tests/test_visual_slot.gd
godot --rendering-method gl_compatibility --resolution 960x540 --path . --script tools/render_visual_fallbacks.gd -- /tmp/fallbacks.png
```

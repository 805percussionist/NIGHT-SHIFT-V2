# Opening village environment pass

This batch answers the phone recording's sparse opening. The older APK showed a flat, untextured road, plain blue pad blocks, a largely empty valley and cinematic framing that used a separate dark environment even in daytime. The recording showed an undefended Wave 1 start, but did not show enough to attribute it to a failed touch. That separate gameplay fix is held out of this environment batch.

- Actual V2 startup mounts eight of the user's existing CC0 Mint GLBs: townhouse, residence, ramen shop, tea house, garden, onsen, school and maple. See [asset credits](../../assets/environment/mint/CREDITS.md). These are the new buildings in the scene, not a registry-only import.
- Four lighter native exterior buildings and six connected footpath stretches frame the outskirts. Stone paving, timber, shoji grids and eaves dress the existing ryokan. Small understory clusters add edges without taking build space.
- The tactical and cinema cameras now share one sky and lighting setup. Gold pad inlays make reserved build spots visually distinct. Imported models are scenery, not interactable interiors, NPC routines or a finished city.

Visual previews came from Godot's actual starting scene. Test `test_opening_environment_art.gd` verifies all eight GLBs load, the opening road remains 29 m, the four existing build pads can still be selected, and none of the village footprints overlaps any of the three routes. Desktop Compatibility rendering is not Android performance verification. No new APK.

The garden and storefront follow-up mounts five more of the existing Library files in the same opening scene: the ramen interior as an open visual vignette, one sakura, and three distinct bonsai assets. The 13-model fixture validates remaining route clearances. No vehicles or non-environment source assets are in this pass. The archive originals and adult-sized 3D rigs are untouched.

## Tents first

A fresh run starts with the existing tents, natural trees and the old ryokan/gate as the defense landmark, not a fully restored town. The Timber Shack project reveals only the first residence; town streets, school, market and other buildings stay hidden for the later milestones that actually match them. This batch does not invent those milestones. Developer preview can show all visuals using `godot --path . -- --preview-village` in a debug-capable engine; packaged release playtests ignore the flag.

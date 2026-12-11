# W07 | Opening camp and selective reuse

Night Shift V2's opening remains a tower-defense battlefield beside a small settlement. The camp now adds two canvas shelters, stacked supplies, stones leading from the camp to the gate, a warm lantern pair at the shelters and gate approach, and cedar groups that frame rather than cover the battlefield. All 66 pieces use six native mesh batches; no claim is made about device frame rates. This is camp-scale, not a downtown transplant.

## What we keep from older games

- **NIGHTFALL:** Adapted the per-material transform batching in `scripts/compound_meshes.gd` at `93a04df`, and retained its idea of layered cedars and warm lanterns. The native V2 adaptation uses meters and no legacy coordinate adapter, renderer, scene, textures or balance values.
- **Day Shift:** Its downtown refresh made buildings feel occupied through distinct entrances and warmly lit fronts. Retain purposeful shelter, shop, clinic and storehouse frontages as the village grows, not the third-person map, codes for traversal, or early finished downtown.
- **Further candidates:** Port the event and cooldown behavior from Nightfall's soundscape (V05), and compare its wave curves against the V2 balance baseline (P07) rather than importing their prices and spawn timings. Reuse save validation patterns only after checking C08's new schema and backup behavior. No other ports are included here.

## World cadence

- **Battlefield:** A distinct readable combat space for authored daytime and nighttime encounters. Sunset can introduce a story night without forcing every wave to start at dusk. Normal infected remain grounded melee carriers of pressure, not magic attackers.
- **Settlement:** Daylight is primarily player-paced village construction and upgrades. Preserve physical, persistent upgrade changes and keep them outside the current lane and pad footprints. Authored daytime defense is a discrete phase, not a countdown that interrupts the building screen. After defense, show progress and return to prep where appropriate.
- **Expansion:** The 256 m blockout is room to grow. Later districts are added and tested individually; this pass does not implement district construction or day/night scheduling.

## Verification

Godot 4.5.1 imports the two registered timber/paving materials. `tests/test_camp_dressing.gd` checks the rendered transforms or their native bounds, both material references, six batches, and a clear central strip of 6.4 meters either side of the road center. Rendered a 1280×720 dusk-light fixture and inspected the road, pads, objective and camp for legibility. The lighting override is only a test; W08 and V02 are separate packets. W01, W02 and F05 regression checks pass.

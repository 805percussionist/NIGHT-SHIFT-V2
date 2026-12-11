# Slice design: the mountain approach

## First playable experience

A fortified ryokan stands below a Japanese mountain pass. In preparation the player reads the incoming mix, picks a lane-side pad and turret, and explicitly confirms the amount. The player can decline, move the camera, and repair before deploying. Combat is automated. The wave resolves only after the spawn queue and live enemy roster are both empty, unless the objective falls. The report shows killed, breached, earned, spent and remaining integrity. Repair and new builds are preparation choices, not a timed reflex test.

The first slice uses grounded human infected. Walkers teach the path, runners punish low fire rate, and armored infected reward saving for precision. Starter roles are rapid Ballistic, slow heavy Precision and slowing Frost. Electrical and Ordnance only follow the three-role core proof. Boss specials must visibly warn before hitting; normal infected stay grounded and melee. Each added tier needs a recognizable model, animation or sound change, not just increased damage.

## Native 3D blockout contract

- Ground is the XZ plane, Y is up, one Godot unit equals one meter.
- Use a recognizable center home and mirrored arrival lanes. First art proof may enable only the north route; do not fake multiple live routes with background lines. Prefer unobstructed path and no scenery that hides spawns.
- North slice coordinates (provisional meters): entrance (0, 0, -32), turn (0, 0, -19), approach (0, 0, -9), gate (0, 0, -3). Start with 4 m path width. Build pads at (-4.4,0,-19), (+4.4,0,-19), (-4.4,0,-10), (+4.4,0,-10); their footprint cannot overlap the path.
- Camera3D tactical home framing shows entrance, pads and gate. Camera controls cannot modify selected pad or simulate rewards. Cinematic views are optional overrides with one clear return-to-tactical action. Zoom and pan use camera, not moving gameplay roots.
- Use original/provided legal assets first: neutral placeholder geometry is explicitly a blockout, not released art. The first visual check captures approach and gate at dusk. Same framing in daylight verifies geometry beneath atmosphere.
- No stationary or off-screen enemy may block wave completion without readable status and a clear failure condition.

## Add later, not in the first build ticket

Multilane expansion, research/salvage persistence across runs, restoration appearance variants, accessibility sliders and extra camera presets get separate testable packets. No monetization, networking, live events or polished title sequence before the core loop passes.

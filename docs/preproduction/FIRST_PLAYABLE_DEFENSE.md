# First playable North Lane proof

Start the project in Godot 4.5.1. Select a blue pad in the tactical view. Preview a repeater (60 of 150 starting credits) and confirm or cancel. Buy two if you want the tested opening, then start wave one. Native 3D units follow the authored road to the gate; repeaters fire automatically in range. After the wave, the recap shows stopped, breached and earned; choose Next preparation. With no towers the gate can fall and the run can be restarted without a reward. This is an opening prototype, not the final story, visual art, tower catalogue, balance or save system.

## Integration and what remains

- C02: Native pad selection uses the tactical camera projection. Actual presses go to the confirm/cancel controls; the typed placement transaction owns balance and occupancy. No credit is spent merely by selecting or previewing.
- C03 and C04: Spawn and capped queue share the native path; deterministic tick movement, spawn and gate resolution keep active and inbound counts distinct. Neutral visual slots do not control motion or actor IDs.
- Partial C05–C07/U02: Current targeting is nearest to the gate within planar range, with an ID tiebreak. A first repeater, visible activation, short wave recap, and one payout per cleared wave prove the loop. Full obstruction tests, tower roles, repair, complete recap and saving are not signed off. The UI uses basic Godot controls for proof; no replacement or generated HUD art.
- C08 onward: persistent checkpoints and cross-platform playtest remain open. Android artifact qualification requires a separate export/setup gate.

## Evidence

`godot --headless --path . --script tests/test_first_playable.gd` drives actual startup mouse events through both pad clicks and GUI controls. It verifies quote/cancel, two purchases, visible actors progressing on the real road, two wave clears with once-only reward, and an unprotected gate defeat. The compact 960×540 GL frame shows the field, two installed repeaters, moving fallback enemies and live counts, without obscuring the gate.

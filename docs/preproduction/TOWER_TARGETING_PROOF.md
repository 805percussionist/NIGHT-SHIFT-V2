# C05 | Reach, obstruction, and fixed cooldown

Tower selection ranks reachable targets by distance remaining to the gate, not distance traveled on paths of unequal lengths. Equal threats resolve by stable actor ID. Eligibility checks planar range and a ray against explicitly declared native blocker volumes. The gateposts, house and wing walls block shots; the open gate remains clear and small decorative scenery does not silently block fire.

Each tower decrements one cooldown per run tick and resets that cooldown only after firing. A stopped enemy is removed from the active roster before another tower can select it on the same tick. The ledger verifies that each wave's stopped plus breached equals its seeded route roster.

Godot 4.5.1 `tests/test_tower_targeting.gd` checks the actual mounted gate geometry, out-of-range targets and ties. `tests/test_first_playable.gd` continues to clear all three proof waves with one resolution per actor, and loses correctly with no defenders. Tower-specific counterplay and other roles are still C06.

# Night Shift V2 | First village projects

Daytime preparation opens the Village panel. Settlement materials are separate from defense credits: the camp starts with one material, and each newly cleared wave earns one. A replay of a previously cleared wave earns no duplicate materials.

| Project | Cost | First available | Physical result | Survivor milestone |
|---|---:|---|---|---|
| Lantern path | 1 | Starting camp | Two working lanterns beside the settlement paths | Carpenter arrives |
| Stone stoop | 2 | After wave 2 | Paving, step and rails at the east shelter | No artificial recruit for a small decoration |
| Timber shack | 3 | After wave 5 | West canvas roof is replaced by timber walls, pitched roof and an occupied warm window | Mender arrives |

The Innkeeper starts on the roster. Arrival means persistent roster membership and an occupancy cue, not an animated character or a generated model. Higher settlement stages remain separate milestones; no jump to mansion or city within this slice. The additions use existing camp geometry and registered timber/paving materials and keep the roadway and build pads open.

Village restoration writes a versioned local save with a checked last-good backup. Defeat does not remove buildings, award materials, or evict survivors. The combat run's wave, tower purchases and gate state are not persisted by this system. P08 remains dependent on the full prep-checkpoint integration.

`tests/test_settlement_state.gd` verifies unlocks, duplicate protection, reload and corrupt-primary recovery. `tests/test_settlement_world.gd` verifies mounted controls, physical changes and recruited residents surviving a real defeat.

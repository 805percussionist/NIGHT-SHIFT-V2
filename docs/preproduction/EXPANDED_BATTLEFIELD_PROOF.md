# Expanded battlefield: three live fronts

Night Shift V2 retains the compact 29 m north approach for waves 1 and 2. At wave 3 prep, east and west routes and two flank tower pads become available. Each side path is about 82 m to the gate and merges into the existing central approach between the forward and rear pads. The camera fits all three entrances and adopts appropriate touch bounds only on unlock. The tracked terrain still reserves 256 × 256 m; the whole footprint is not enabled for combat or settlement building.

The encounter director chooses among the active named routes using the seeded deck. Native enemies follow their assigned paths. Towers rank enemies by remaining distance to the gate rather than comparing absolute distance traveled on roads of unequal lengths. This builds on the previous legacy horde import without bringing in Day Shift's map or player controller.

## Godot 4.5.1 verification

- `tests/test_battlefield_expansion.gd`: checks delayed unlock, mirrored routes, both side pads in range, clearance for all six pads, widened tactical framing and live enemies on every entrance. A real 1280×720 render was inspected; it shows the widened playable layout and 82 m signs. The first render exposed an overlapping junction around rear pads, corrected and retested.
- `tests/test_first_playable.gd`: actual viewport clicks purchase two starter towers, clear the original two waves, buy an unlocked flank tower, and clear wave three. A separate no-build run still loses with no reward.
- `tests/test_native_horde.gd`: 96 active actors in the accelerated stress fixture; this is not a claim about device performance or normal wave-three count.

The geometry remains a blockout. Full targeting obstruction coverage, art, later wave balance and Android qualification remain open.

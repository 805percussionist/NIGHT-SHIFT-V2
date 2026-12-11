# First ten waves | Balance evidence

The two original opening waves retain their counts, routes and spacing. From wave 3, the first reinforcing set covers north, east and west, with North Lane leading so combat starts while the longer approaches are still filling. Each set rotates its starting front and still uses the same seeded role shuffle. Breaks between sets are shorter; no enemy is removed by the pacing change.

Two distinct affordable builds were simulated against the actual boot scene and combat code, not a standalone economy model. Both cleared all ten waves with 100 gate HP and built the lantern path, stone stoop and milestone shack. Both finished with three survivor roster entries. One run opened with two repeaters, while the other opened with Precision and Frost. By wave 10 both had six towers; remaining credits differed (40 vs 80), showing that the openings are not identical or fully balanced for every player.

Baseline wave 10 took 56 seconds in each run with the first stopped enemy at 10 seconds. The revised seeded schedule completes that wave in 48.8 seconds in both fixtures, with the first resolved enemy at 1.4 seconds (repeaters) and 1.0 seconds (Precision and Frost). These are simulation timings for two specific builds, not a claim of final balance or hardware performance.

Run Godot 4.5.1 with `--headless --path . --script tests/test_ten_wave_settlement.gd`. The test also checks that every expanded wave exposes all three fronts in its first set. Full C10 and P10 acceptance remains separate.

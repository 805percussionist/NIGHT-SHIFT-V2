# Nightfall pacing in the ten-wave playtest

Nightfall reference: [wave progression](https://github.com/805percussionist/NIGHTFALL/blob/20711689b388efdb28426871672c54d47f37aa3b/scripts/wave_progression.gd) spaces rapid packs with breathing room; [homestead combat](https://github.com/805percussionist/NIGHTFALL/blob/20711689b388efdb28426871672c54d47f37aa3b/scripts/homestead.gd#L386-L398) places a heavy enemy at the end of every tenth wave. This port adapts the rhythm to longer native 3D lanes. It does not reuse the older 2D range, actor stats, economy, wave cap, or 7.5-second tutorial pauses.

| V2 wave | Existing roster, refined arrival timing |
| --- | --- |
| 1–2 | Keep the tested single-front tutorial exactly as-is. |
| 3–4 | Existing staggered groups of three across all three fronts. |
| 5–6 | Tight packs of four with a short break between them. |
| 7–8 | Quick pairs. More brief breaks, not an increase in count. |
| 9–10 | Denser packs of five. Wave ten holds one existing brute back until the last release. |
| 11+ | Existing seeded pacing, counts and caps unchanged. |

The prep forecast names the rhythm or warns of the wave-ten closing brute. Total enemies and per-front counts stay unchanged. No new bosses, magic, towers, unlocks, currency or save schema.

```sh
godot --headless --path . --script tests/test_playtest_wave_cadence.gd
godot --headless --path . --script tests/test_wave_queue.gd
godot --headless --path . --script tests/test_ten_wave_settlement.gd
```

Both mounted-game builds (two Repeaters, Precision/Frost) cleared all ten waves at 100 gate HP. Wave ten resolved all 26 enemies, verified the forecasted role mix, and released a brute last. W10 first resolution took 1.0–1.3 seconds; the two scripted runs finished W10 at 31.6 seconds. Timing is for these reproducible fixtures, not a universal difficulty rating or Android result.

# Selective legacy wave port

Night Shift V2 now uses Nightfall's tested idea of distinct intra-pack and reinforcement delays and the original `6 + 2 × wave` growth baseline, adapted to fixed ticks and the native director. Source: `805percussionist/NIGHTFALL@93a04df201ab968be08a9b15d38d654054c92420:scripts/wave_progression.gd`. We did not copy the 50-wave cap, infinite opening range, or completion handler.

Day Shift's roster rules distinguished a durable slow brute, a fast runner and a baseline walker, and its inlet used staggered columns to avoid stacking. The port adapts `_infected_class` and `_front_spawn_point` from the extended-infected `godot/main.gd` (checked against `805percussionist/Dead-Shift@af66d7b44d339e677bb0522bad1682ae663bd3cf` source family) as role counts and five lateral slots within the 4 m native lane. V2 still owns deterministic shuffle, health, damage, attack timing and model choice. All three current classes are melee. Bosses, armor counters, spitters, and other special behaviors remain out. Opening waves are preserved exactly.

## Verified, not implied

- `tests/test_horde_rules.gd`: preserves both opening rosters, checks distinct runner/brute profiles and exact reinforcement timing, then accounts for all 768 queue entries under a 96-active cap.
- `tests/test_native_horde.gd`: uses a stress fixture with intentionally accelerated intake into the real North Lane. Mounts and moves 96 actual fallback actors while 672 remain inbound and verifies that lateral spread stays inside the route. Inspected a 1280×720 Godot render with matching counts. Not representative campaign pacing, a phone performance target, or finished zombie art.
- `tests/test_first_playable.gd`: both opening waves, payout, and no-tower defeat remain reproducible.

The startup footprint is 256 × 256 m, but currently fights run on one 29 m approach. Expanding into the terrain needs authored additional entrances, longer paths, safe tower placement and measured crowd performance on the wider view. A larger numeric roster does not substitute for the larger battlefield. P02/P03 and P07 retain their full acceptance checks; this port does not mark them complete.

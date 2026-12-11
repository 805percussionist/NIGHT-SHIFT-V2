# F07 | Opening balance probe

**Preproduction model only.** Not an in-engine balance pass, a device result, or evidence that two openings are equally viable.

```sh
python3 models/opening_probe.py --seed 42
python3 -m unittest discover -s models -p 'test_*.py' -v
```

## Inputs and rules

- Both openings receive 150 starting credits. Two Repeaters cost 120; one Precision tower upstream plus one Repeater costs 145. Forward and rear pad use the same native north-lane coordinates for both layouts.
- Existing CSV values supply meters, seconds, hit points, armor, integer credit prices/rewards and expected accuracy. The lane is 29 m long from entry to gate; range is measured to the lane center using the actual lateral pad offsets.
- Ten enemies enter about 1.30 s apart with deterministic 0–0.20 s spawn jitter from seed 42. The mixed wave has four walkers, four runners and two armored infected. Stress increases all move speeds by 20%.
- At 50 ms intervals, ready towers aim at the furthest-progressed enemy in range. Expected hit damage uses the existing armor/accuracy formula; there is no physical projectile, cover, reward bonus, health regeneration, repair or splash. A leak is reaching the gate, not an automatic house loss. Rewards derive from kills only. Closing credits = budget − purchase spend + rewards.
- Probe acceptance: both builds must have affordable layouts, deterministic fully resolved waves, and balanced ledgers. Zero leaks in the walker profile is an opening sanity check. If one build costs more without producing an observed benefit, do not treat the balance gate as passed.

| Wave | Speed | Opening | Spend | Killed | Leaks | Reward | Closing | Seconds |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| walkers | 1.0 | double_repeater | 120 | 10 | 0 | 80 | 110 | 20.2 |
| walkers | 1.0 | mixed | 145 | 10 | 0 | 80 | 85 | 22.2 |
| walkers | 1.2 | double_repeater | 120 | 10 | 0 | 80 | 110 | 19.25 |
| walkers | 1.2 | mixed | 145 | 10 | 0 | 80 | 85 | 22.2 |
| mixed | 1.0 | double_repeater | 120 | 10 | 0 | 100 | 130 | 24.85 |
| mixed | 1.0 | mixed | 145 | 10 | 0 | 100 | 105 | 25.35 |
| mixed | 1.2 | double_repeater | 120 | 10 | 0 | 100 | 130 | 23.7 |
| mixed | 1.2 | mixed | 145 | 10 | 0 | 100 | 105 | 24.25 |

## What the model suggests

Both openings cleared every test profile. Two Repeaters cleared faster and retained 25 more credits in each case; the mixed wave paid 20 more than the walker wave because of the composition, not a finish bonus. The current parameters did not demonstrate a reason to pay for Precision on this short lane. Do not bake these figures into gameplay. In the core proof, test a longer exposure layout or a readable Precision advantage against a priority enemy and recheck that the cheaper opener is still useful. The Godot version must measure actual contact, misses, target selection, leaks and credit rewards before any gameplay balance claim.

Seven model tests passed, including the original DPS suite. The seed and all outputs can be independently reproduced with the commands above.

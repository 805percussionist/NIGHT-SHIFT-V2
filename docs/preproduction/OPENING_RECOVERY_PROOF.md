# C09 | Opening choices and recovery

Godot 4.5.1; actual startup battlefield and existing tower purchase flow. No prices, enemy stats, waves or unlocks changed.

- [Ten-wave proof](TEN_WAVE_VILLAGE_BALANCE.md): two Repeaters and Precision/Frost each clear all ten scripted waves using different opening purchases.
- A single 65-credit Frost on NorthWestForward loses wave one and earns no payout. The original opening still has 85 credits in prep. The forecast now warns that Frost needs a damage tower, and the purchase preview describes Frost as support.
- Keep Frost and spend 60 of those 85 credits on a Repeater on NorthEastRear before deploying. No restart, sale, extra reward or compensation is needed. The warning clears when the second tower is installed.

| Wave | Outcome | Gate HP | Closing credits |
| --- | --- | ---: | ---: |
| 1 | All 8 resolved | 100 | 60 |
| 2 | All 10 resolved | 100 | 95 |
| 3 | All 12 resolved | 100 | 130 |

Reproduce from a clean imported project using isolated save data:

```sh
godot --headless --path . --script tests/test_opening_recovery.gd
godot --headless --path . --script tests/test_ten_wave_settlement.gd
```

This covers recovery before deployment, not a refund, post-defeat rescue, full balancing or Android runtime proof. Feature and progression additions are on hold; improve existing gameplay, readability and reliability.

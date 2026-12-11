# Repeater upgrades: gameplay proof

The first existing role now has two buyable upgrade tiers instead of hitting an economy dead end as soon as all pads are occupied. Tap an installed repeater, open its upgrade quote, then confirm or cancel. The next tier adds visible geometry using the existing native A07 split-fork and open-crown previews; it raises output, targeting radius, and fire rate without hidden penalties.

| Tier | Credit cost | Output per shot | Radius | Fire interval |
|---|---:|---:|---:|---:|
| 1 | 60 to install | 20 | 9 m | 10 ticks |
| 2 | 70 to upgrade | 31 | 10 m | 9 ticks |
| 3 | 115 to upgrade | 44 | 11 m | 8 ticks |

This is prototype tuning, not a full progression pass. Upgrades require the same prepare/quote/confirm boundary as a new purchase; unaffordable confirmations are disabled. Repeated and stale requests cannot spend. Only the repeater receives these upgrades; other tower roles and save persistence remain pending.

`tests/test_repeater_upgrades.gd` checks exact debits, maximum tier, stale and cancelled quotes, and a live upgrade that adds the split-fork model without adding a second tower to the pad. Prior purchases, original three-wave clear, and loss regressions pass.

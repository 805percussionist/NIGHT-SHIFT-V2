# C02 | Tower purchase transaction, standalone proof

The new `scripts/placement_transaction.gd` is a Godot module using the existing run phases and typed HUD quote. It accepts a caller-owned list of stable pad IDs and an authoritative role price table. It has no scene coordinates and does not alter lane geometry.

- Preview returns a copy of the displayed pad, role, integer price and revision; it never spends credits or occupies a pad.
- Confirm requires the current pad and quote revision, preparation phase, unchanged authoritative price, sufficient credits and an empty registered slot. It commits the debit and occupied slot before notifying listeners so duplicate confirmations cannot charge twice.
- Cancel, a new pad, changing the quote's price, pause, or deployment clears pending quotes. An unaffordable confirmation leaves both currency and occupancy unchanged.
- This is not a persistent save, gameplay placement renderer, wired menu or a release build. Link to actual W01 pad IDs and repeat the purchase rejection/confirmation tests on the live lane before marking C02 complete.

```sh
godot --headless --path . --script tests/test_placement_transaction.gd
```

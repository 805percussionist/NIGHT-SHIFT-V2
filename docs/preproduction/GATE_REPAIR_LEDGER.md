# Gate repair and wave ledger

A damaged gate gets a one-tap repair action during preparation. It restores up to 25 HP for one credit per restored point and never charges a full repair for a small chip or spends on an already healthy gate. The displayed amount is capped by missing health and the balance. There is no repair during combat, report or defeat.

Each report snapshots stopped and breached enemies, clear earnings, prep spending (including tower installs and upgrades), HP repaired, and remaining gate condition. A defeat earns nothing; a reported clear can pay once. Recap data is a copy, not a reference that can modify the run.

`tests/test_gate_repair_ledger.gd` starts a native one-actor breach, rejects repair outside prep, triggers repair through the mounted controls, and verifies that repaired HP and spent credits reconcile on the following wave. The prior three-wave and defeat checks still pass.

This covers the repair and recap portions of C07. The last-good disk checkpoint and defeat/reload protection have not been verified; C07 is not signed off yet.

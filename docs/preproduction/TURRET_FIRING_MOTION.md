# V2 existing-tower visual pass

The Repeater has a compact cylindrical head with a short warm flash and kick. Precision has a longer head, narrower bright cue and longer recoil. Frost raises a lens and expands a cool ring. Heads point at the selected target when a real simulated shot occurs. Existing tower tiers still change the base silhouette; the firing head also scales with the tier.

This does not change targeting, range, time between hits, damage, economy, unlocks, save schema or tower placement. Combat feedback returns to rest on report or defeat. The implementation uses native primitives, no external art or generated assets.

Godot 4.5.1: test_turret_firing_motion mounts all three roles and tiers from a real checkpoint, observes actual firing, clears all eight infected, then checks that no firing pose remains. A desktop Compatibility render also captured the firing cue on the battlefield. 45 engine scripts and 15 validators passed. This change is after Playtest 002 and has not been exported or checked on a handset.

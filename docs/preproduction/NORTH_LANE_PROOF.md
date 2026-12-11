# W01 North Lane blockout

The native startup scene instances an editable `scenes/world/north_lane.tscn`. Its Path3D reaches from the north entrance at z=-32 to the future gate position at z=-3. Four fixed-named 2.4 m square pads flank a 4 m road with 1.2 m of edge-to-edge clearance; the corridor contains no above-ground obstruction. The ground, road and pads are neutral mesh blockouts, not final art. This does not lock the full battlefield layout.

Godot 4.5.1: `--headless --path . --script tests/test_north_lane.gd` loads actual startup, measures route and road, checks four named pad footprints and projects the route and all pad centers inside the startup camera frame. The home model and gate are not installed. Tactical camera integration, enemy movement, and mounted tower purchases are not proven here.

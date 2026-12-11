# Main-scene river, vertical slice

The river is mounted in the same `scenes/bootstrap.tscn` startup scene used for the V2 Android playtest source. It reuses the animated shader concept from the user's experimental valley branch and the existing licensed stone material. A curved ribbon carries the water behind the ryokan, with two sloped banks and an instanced rock scatter. No new external assets are required.

The integration leaves the tactical framing, both cinematic cameras, sunlight, terrain, enemy paths, tower pads, settlement gates and saves unchanged. The river is scenery, not a new route or collision surface. The experimental branch is not merged; its waterfall and later district work are separate.

Verification: Godot 4.5.1 Compatibility rendered the tactical opening and both existing cinematic shots. The river is clearly visible behind the ryokan in both cinematic shots and only at the lower edge of the tight startup tactical frame. Desktop suite: 47 Godot tests and 15 Python tests. The new test checks water, route and pad clearance, building footprints, and no gameplay collision. Phone performance and capture are not verified. This change is not in Playtest 002 and no APK was exported.

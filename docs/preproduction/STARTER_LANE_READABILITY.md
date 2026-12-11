# Starter lane readability proof

- **W08 / lighting:** On the actual opening camera, inspected day (10:00) and dusk (18:12) before and after the wet-stone and gate-light change in `7647883`. Both views retain the gate and the blue pad edges. Dusk gate lanterns are limited to two non-shadow-casting point lights; daylight turns them off.
- **W09 / pressure and A05 / scale:** Placed one real Repeater on the northwest rear pad and advanced the native Wave 1 simulation to 7.2 seconds. At 1280 × 720, the standard view and maximum pinch zoom retained the closest live walker, gate and occupied pad. The actual rendered frame includes the ryokan, tower and moving textured walkers. The screenshot contains six active and two stopped enemies after real tower fire.
- **U02 / HUD:** Active-wave stats now use a narrow centered bottom strip instead of the tall construction panel. The active HUD geometry and clear gate/pads were tested at 1280 × 720, 960 × 540 and 854 × 480. Prep retains the existing purchase and confirmation controls. Cinema still hides the HUD.
- **U03 / build controls:** Rendered the real West Rear Repeater quote at 960 × 540. The selected pad, 60-credit confirmation and 90-credit remaining balance are visible. Automated tests cover cancellation, repeat-click protection, affordability and explicit confirmation before an undefended start.
- Desktop Godot Compatibility verification only. No handset performance claim and no new APK.

Reproduce the live view with an existing absolute output directory:

```sh
godot --path . --script tools/render_live_lane_pressure.gd -- /absolute/output/directory
```

The replay buys a single tower, captures the pending-order ring, then captures normal and maximum zoom through the touch rig.

# Native world & camera

These packets are execution instructions and acceptance checks, not a claim of completion.

### W01 | Lay out the north lane
- **Depends:** F05,F10
- **Owner:** Environment and camera
- **Deliverable:** Author a native road and pads at the blueprint coordinates with clearance around the home.
- **Accept when:** Measure path-to-pad overlap in Godot; no geometry intersects the attack path.

### W02 | Create the objective blockout
- **Depends:** W01
- **Owner:** Environment and camera
- **Deliverable:** Build a ryokan silhouette with barrier, gate and protected home readable at game distance.
- **Accept when:** A gameplay frame identifies objective, open approach and gate without a text walkthrough.

### W03 | Add calibrated tactical camera
- **Depends:** W01,W02
- **Owner:** Environment and camera
- **Deliverable:** Install an orthographic Camera3D home pose fitting entry, all proof pads and objective.
- **Accept when:** Home resets exactly; all required landmarks are visible at 960×540 and tested wider ratios.

### W04 | Bind touch pan and zoom
- **Depends:** W03
- **Owner:** Environment and camera
- **Deliverable:** Constrain pan and pinch to the safe volume; reserve menus from camera input.
- **Accept when:** Tap a menu without moving the camera; pan and pinch do not select a pad or change economy.

### W05 | Add a cinematic preset and return
- **Depends:** W03,W04
- **Owner:** Environment and camera
- **Deliverable:** Add one low or orbit preview with a persistent Restore Tactical control.
- **Accept when:** Restoring lands on the last tactical framing; simulation and selection are not mutated.

### W06 | Mark ingress and route lengths
- **Depends:** W01,W03
- **Owner:** Environment and camera
- **Deliverable:** Expose entry markers and verified route lengths from navigation data.
- **Accept when:** A player can infer the lane before spawning; markers line up with native world points and do not rely on hue alone.

### W07 | Apply registered terrain and architecture
- **Depends:** F04,W01,W02
- **Owner:** Environment and camera
- **Deliverable:** Apply vetted timber/stone and modular roofs; hold missing asset slots on neutral primitives.
- **Accept when:** No unverified file exported; visible materials hold up in a dusk render without hiding path bounds.

### W08 | Place wet road and lighting cues
- **Depends:** W07
- **Owner:** Environment and camera
- **Deliverable:** Build daylight and dusk profiles with plausible surface specular and controlled shadow budgets.
- **Accept when:** Same-camera before/after shows visible gate and pad edges under both profiles.

### W09 | Test the lane under pressure
- **Depends:** W03,W06,W08
- **Owner:** Environment and camera
- **Deliverable:** Capture north approach at normal and maximum zoom with actors and one equipped tower.
- **Accept when:** No clipping or oversaturated labels; reviewer can identify nearest threats, gate and pad.

### W10 | Lock the art-proof scene
- **Depends:** W05,W09,A05
- **Owner:** Environment and camera
- **Deliverable:** Record approved camera, level dimensions and representative native assets.
- **Accept when:** Producer and QA can rerender the same scene from its commit; rest of world remains separately scoped.

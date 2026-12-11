# W10 | Reproducible art-proof scene

**Art baseline:** Night Shift V2 `930c16556f24eac072774c9167723f0d36311bb2`.
**Scene:** `res://scenes/bootstrap.tscn`. **Engine:** Godot 4.5.1 stable,
desktop Compatibility renderer (Mesa llvmpipe), 960×540 landscape. The
changeset adding this proof does not modify startup art, simulation or saves.

![Six actual Godot framebuffer captures: tactical, panorama and Riverside in daylight and night](evidence/w10-native-contact-sheet.jpg)

- **Tactical:** authored startup transform resolves to eye
  `(0, 27.84933, 9.141462)`, overhead orthographic size `35.92377` at
  the reference viewport. The real Repeater, outer gate and the active lane
  remain inside the frame. The night frame has six active walkers with the
  same camera, after advancing the real dusk transition.
- **Named cinematic views:** `ValleyPanorama` and `Riverside` use their
  authored scene markers. Restoring from either returns the exact tactical
  transform and zoom after each capture. The river, crossing, and grove
  were captured in the native scene, not mocked.
- **Dimensions:** 256×256 m playable floor scaffold, 360 m terrain span
  (decorative), 29 m starter route to the gate and four opening pads.
- **Representative visible assets:** native Repeater, lane, ryokan and
  gate; the opening walkers and original Hollow; existing river, bridge,
  mounted grove and 2,270 instanced horizon cedars. The scene retains the
  existing construction parcel art; the [native camp and its milestones](SURVIVOR_CAMP_DETAILS_PROOF.md)
  are tested separately, not all visible on day one.
- **Review:** the lane, pads and walkers remain identifiable at desktop
  tactical size. The pale cherry-tree base is conspicuous, and readability
  on a handset remains unverified. Future curvature, extended districts,
  full audio, performance budgets and Android validation stay with their
  assigned packets. This fixes a reproducibility checkpoint, not the
  final art approval or a completed vertical slice.

## Reproduce

From the proof revision with Godot 4.5.1 on a graphical desktop, using an
isolated Godot user-data directory so fixture purchases never affect saves:

```sh
mkdir -p /tmp/night-shift-w10-frames /tmp/night-shift-w10-user
XDG_DATA_HOME=/tmp/night-shift-w10-user godot --headless --path . --editor --import
XDG_DATA_HOME=/tmp/night-shift-w10-user godot --path . --resolution 960x540 \
  --rendering-method gl_compatibility --audio-driver Dummy \
  -s tools/render_w10_art_proof.gd -- /tmp/night-shift-w10-frames
```

Without the destination argument the same script provides a structural
headless check but does not claim that pixels were rendered. The rendered
check, eight related native suites, 15 Python unit checks, and the roadmap
and asset-ledger validators passed. No APK, device result, new asset, or
generation credit is implied.

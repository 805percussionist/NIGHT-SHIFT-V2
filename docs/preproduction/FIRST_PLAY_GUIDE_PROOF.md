# U04 | First-play guide implementation evidence

The existing prep control bar now supplies contextual guidance only on the
first run: tap a pad, preview the cost, confirm using the existing exact-price
button, then launch the wave. It never adds a separate screen or lock. A clear
**Hide tips** control is available without selecting a pad. Dismissal and a
successful first deploy store a tiny UI preference, separate from all gameplay
and checkpoint data. Returning players can proceed without the introductory cues.

Verified using Godot 4.5.1: one mounted-scene guide test uses the actual pad and
UI button signals, then checks successful deploy, no-spend dismissal, and
persistence after a restart. Six additional suites passed: compact wave prep,
first playable, pad selection art, active combat bar, undefended wave prompt,
and HUD port. Actual 960×540 opening captures were visually reviewed; the lane
and all four starter pads remain clear. No Android build in this batch.

**Still open:** a new player doing the flow unaided on a physical device.
Batch that acceptance check with the next approved phone playtest. U04 stays
the current packet until this criterion is observed.

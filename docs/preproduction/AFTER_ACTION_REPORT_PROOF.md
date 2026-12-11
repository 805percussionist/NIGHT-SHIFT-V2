# U05 | After-action report

V2 combines Nightfall's time and damage reporting with Day Shift's optional report reopening. All numbers are from the native simulation. Damage is actual enemy HP removed, excluding overkill. Gate loss is measured from deployment, so prior damage and prep repairs are not attributed to the wave. A loss records unresolved infected but pays nothing.

The existing wave report shows elapsed time, stopped and breached enemies, tower damage, gate damage, earnings, spending and net credits. After choosing Next preparation, Last wave report reopens those same results during the current run. It does not spend, pay out, change the selected pad, modify the saved checkpoint, or start the next wave. Back to prep and Cinema return to the normal forecast. Reports are not added to the disk save format.

At 960 × 540, native Godot rendered both the end-of-wave report and its reopened view. In the Precision fixture, all eight opening walkers resolved, actual tower damage was 320, and the gate took no damage. The existing undefended-wave warning and compact defending HUD remain in place.

Verification: `tests/test_wave_recap_metrics.gd`, `tests/test_wave_recap_controls.gd`, the full desktop suite and the layout render. This is not in Android Playtest 004 and has not been tested on a handset.

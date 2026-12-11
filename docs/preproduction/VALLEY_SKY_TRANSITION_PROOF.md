# Mountain valley and 60-second atmospheric transition proof

Date: 2026-12-11. Scope: W10 art proof and V02 lighting integration; implementation evidence only. V2 remains independent; no legacy project or save migration.

## Mounted implementation
- Three continuous, overlapping, seeded mountain bands from 126 to 775 m around the battlefield, with asymmetrical valley cuts, colored slopes and atmospheric depth.
- 1,200 near-slope cedars, 650 middle-distance cedars, 420 valley flank cedars (2,270 deterministic instances across three MultiMesh batches). Approx. 68,100 tree triangles total, no extra collision or cast shadows. Procedural concept geometry is a starting point for rendered art review, not a finished art asset.
- Existing river, route, pads and tactical camera untouched. Optional ValleyPanorama, Sunrise (east) and Sunset (west) camera angles supplement the three existing shots. Restoring tactical returns to the prior exact pose.
- Authoritative RunController phase events drive a separate **60-second** visual transition in either direction; no gameplay timing, rewards, checkpoint schema or construction availability changes. Continuous complementary day/night weights expose a shared art contract. The moon fill, fog, clouds and lanterns gradually adapt; future residents, particles, Living Ink HUD and audio can consume the same weights.
- Short wave clears queue dawn after dusk completes, while preparation remains available. Redeploying mid-dawn starts a new 60-second fade from the current state; repeated deployment during an active dusk does not reset dusk. Pause stops these transition timers; defeat stops advancement. No forced 120-second down-time.

## Source provenance
| Source | Inspected / adapted | Not carried over |
|---|---|---|
| 805percussionist/NIGHTFALL @ 20711689b388efdb28426871672c54d47f37aa3b | `scripts/dawn_timing.gd` copied unchanged (plus provenance header); `scripts/battle_atmosphere.gd` staged dusk and weather progression; reviewed `scripts/atmosphere_art.gd` and `scripts/soundscape.gd`. | Old 22/24-second dusk and 52-second dawn durations superseded by owner instruction (60s each); no 2D overlay, duplicate encounter clock, legacy gameplay, or uncleared audio/music imported. |
| 805percussionist/Dead-Shift @ c2b9c8b6ed428f391509fbe8839cbc30f7398ce0 | `godot/main.gd` gate/lantern flicker harmonics and `godot/modules/visuals/village_art_direction.gd` moon and fog palette. | Visibility-adapted fog density and existing native sun retained. No authored timed night/day controller located in these files. No legacy save or full program imported. |

The original Nightfall dawn cue landmarks are stretched proportionally: sunrise at 16.15s, birds eligible at 31.15s, full day at 60s. Callable mix/envelope values only; no sound playback or new audio assets. No separate Day Shift repository was located in the available connector search; Dead-Shift was the accessible second source.

## Reproducible evidence
Local Godot 4.7.2 headless/dummy renderer, isolated test data directories; desired project runtime remains Godot 4.5.1. All 13 selected native script suites passed on the revised 60-second implementation:
- `test_mountain_forests.gd`: finite terrain, exact 2,270 placement bounds, no collisions; panorama, east/west camera directions and tactical restoration.
- `test_village_daynight.gd`: both 59-to-60s completion boundaries, gradual weights, scaled dawn landmarks, weather, early wave completion, pause, redeploy and defeat; credits and tactical pose unchanged.
- `test_cinematic_world.gd`, `test_first_playable.gd`, `test_integrated_valley.gd`, `test_opening_road_finish.gd`, `test_tactical_world.gd`, `test_ten_wave_settlement.gd`, `test_checkpoint_autosave.gd`, `test_prep_checkpoint_restore.gd`, `test_battlefield_expansion.gd`, `test_active_combat_bar.gd`, `test_undefended_wave_prompt.gd`.
- `python3 tools/roadmap_check.py`: 41/100 evidence-backed packets, W10 remains next.
- `python3 -m unittest discover -s tests -p 'test_*.py'`: 15 passing tests.

Headless renderer cannot prove actual pixels, GPU instance transforms, appearance or device frame times. This environment lacks usable graphical display, so rendered beauty/readability, engine 4.5.1 compatibility and field/device performance are open. Review the mountain/river panorama and both solar views at multiple times, then test on physical Android hardware when APK work is approved. Do not close W10/V02 or claim visual approval on structural tests alone. No APK export, new spending, or imported concept images.

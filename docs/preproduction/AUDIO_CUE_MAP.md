# V01 | Sound events and buses

The six V2 buses load from `default_bus_layout.tres`. They are a tested routing foundation, not a mixed or audible scene. The values are initial trims, not listening or phone results. No audio files from the two older projects were imported.

| Event | Cue candidate and exact provenance | Bus / policy |
|---|---|---|
| `day_ambience` | Fg2, [Nara Japanese bush warbler recording](https://commons.wikimedia.org/wiki/File:SND_4458a.ogg), public-domain dedication. Field recording, not music. | DayAmbience; single scheduled bed plus spaced calls. Fade out before combat and do not restart on pause. |
| `night_ambience` | Original V2 pulse/wind loop still missing. Prior generated night music and rejected vocal samples are excluded. | NightAmbience; one seamless low pulse, no repeated shrieks. Keep optional distant moans on a separate short voice; require listen approval. |
| `wave_alarm` | Purpose-made alarm still missing; faxcorp `powerdown.wav` is a CC0 fallback audition, not a selected alarm. | Alerts; fire once on the first sunset-to-combat crossing per encounter; never use a wave timer as an audio trigger. |
| `tower_power` | `powerup.wav`; [faxcorp, Electricity Game Sound Pack](https://opengameart.org/content/electricity-game-sound-pack), CC0. | Combat; one cue on successful placement or tier activation, not per projectile. Provisional two concurrent voices for noncritical cues. |
| `purchase_confirmed` | `recharge.wav`; same faxcorp CC0 pack. | Interface; only after the authoritative purchase result, not preview or cancel. Dedupe on quote/transaction identity. |
| `objective_defeated` | `deathboom.wav`; same faxcorp CC0 pack. | Alerts; one cue per defeat, with brief attenuation of ambience. No result cue on menu navigation. |
| `dawn_music` | No shipping track. The previously discussed Suno audition is not authorized for release. | Music; optional. Start softly before sunrise only with cleared reuse rights. Silence is the fallback. |

## Rhythm and readability for V02/V07

Daytime is readable, player-paced construction. The day palette should have rose and amber highlights, clear daylight and a warm edge on restored buildings. Upon confirmed deployment, sunset layers warm copper, coral and violet over cool mountain silhouettes; the first alarm marks the change into foggy night. Keep tactical lane edges, approaching enemy silhouettes, pad readability and warning tells visible through the strongest grade. Use a lower-cost visible light-shaft treatment for constrained mobile settings, with an off option if it obscures the game. At dawn, a lavender horizon becomes gold as shafts reach into the village. The camera can linger only when it does not block input; make the repaired building easy to see.

Ambience continuity owns pause/resume behavior. Alerts outrank combat; combat outranks the ambience bed. Do not let a low bass bed mask alarms or use event spam to imply intensity. Assign actual cues, volume envelopes and release rights in V02/V05/V09, and test the same camera during day, sunset, night and dawn before claiming quality.

## Shared atmosphere envelope (2026-12-11)

SolarSky exposes complementary day/night weights and the legacy Nightfall dawn mix curves, scaled from 52 to 60 seconds (sunrise about 16.15s, bird entry about 31.15s). The 60-second sunset gently reduces the day ambience envelope. These are callable values only; no playback wiring, audio files, clip rights or listening results are claimed. Living Ink and village FX can bind to the same atmospheric state.

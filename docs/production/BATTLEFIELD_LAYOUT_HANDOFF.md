# Battlefield Layout integration

Source: [Battlefield Layout branch snapshot](https://github.com/805percussionist/NIGHT-SHIFT-V2/tree/a0f26f70a7a5dd02d223dbb7ff334c75f561320c).
[Source backlog](battlefield-layout-source-backlog.md) is retained as a snapshot; its IDs are local to that document, not replacements for main roadmap packet IDs. The [roadmap and its checkpoint](../roadmap/CHECKPOINT.md) remain the record of verified main progress.

| Content | Main integration and next acceptance |
| --- | --- |
| Valley scenery, three mountain layers, solar sky | Reused in the existing scene. Preserve all combat geometry and pad clearance. Lighting is manually settable; no auto-start or new simulation clock in this batch. |
| Large three-approach arena and sector expansion | Still in the source branch. Retain main's proven first two waves and six build pads when adapting larger dimensions to expansion sectors. Do not replace the startup scene. |
| One clock and New Wave | Keep normal passage of time and daytime fast-forward tied to the same next scheduled alarm. Late combat requests can start another wave without restarting light/audio or deleting the prior roster. Integrate with existing combat accounting; test repeated requests and capped spawning. |
| Alarm, day/night audio, and civilians | Connect the existing routines to actual residents and shelters, day-only birds, audible alarm, shutters, and all-clear. One alarm per siege, no duplicate music or dawn cue, retain licensed sources only. |
| Visible village growth | Preserve existing saves, lanterns and shack. Add development-only show-all; in player mode reveal purchased improvements physically, in stages from camp to town/city. |
| River, waterfall, vegetation and districts | Source materials and registry are not proof of scene use. Place and render at tactical and low camera angles; verify drops, spray and crossings do not obscure lanes or pads. |
| Prototype combat director | Not enabled. The source branch replaces the working startup and has Godot errors in horde simulation and positioning. Its synthetic damage button is not the existing build and upgrade system. Rework as part of the existing first-defense loop. |

No APK, signing, release, spending, or external workflows are enabled by this integration.

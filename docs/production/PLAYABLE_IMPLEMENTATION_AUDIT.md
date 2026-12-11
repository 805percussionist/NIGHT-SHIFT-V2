# Night Shift V2 | What is actually playable

**Decision:** Finish and prove the existing slice before expanding it. [W10 desktop art proof](../preproduction/W10_ART_PROOF.md) is recorded; 42 of 100 roadmap packets have accepted evidence. This is not a claim that the slice or game is complete.

## Evidence boundary

- **Android Playtest 005:** source `944a13b`, package `com.nightshiftv2.playtest`, version code 5. Verified the signed APK contents and ran the opening checks using files extracted from it. This is not proof of installing or playing 005 on a phone. The older 004 phone recording did show the opening wave played and cleared.
- **Playable source before this audit:** `02e7779`, including `436a82a`. Verified actual Godot startup, rendered gameplay cameras, and a ten-wave run, not the offline camp-geometry review alone. Features on main do not retroactively change 005.
- **Design only:** an image, markdown design, model file, or branch prototype is not evidence of implementation. It becomes playable only after its real scene, action, or milestone has been exercised in Godot.

## Feature reconciliation

| Work we already started | In Playtest 005 | Current native scene evidence | Remaining work / completion check |
|---|---|---|---|
| Opening tower defense | Yes | Real pad selection, price preview, deploy, defeat and reward; Repeater, Frost and Precision; repairs, forecast and recap; ten scripted waves. Three opening waves also checked from 005's packaged files. | Install the next approved exact build over 005 and complete tap → preview → place → clear → recap on a phone. Inspect controls, pacing and readability, not just whether it boots. |
| Save / Continue | Yes | Restores existing prep checkpoint; defeat does not overwrite it. | In the next phone session, save a known state, relaunch, Continue and compare the same wave, tower state and village milestones. No save schema change in this pass. |
| Native valley / atmosphere | Yes, at 944a13b | Textured road and terrain, river and footbridge, grove, layered mountains and instanced cedars. The 60-second day/night transitions are mounted and tested. | Keep this scene. Take matched day/night captures from the next candidate and review the nearest enemy, pads and gate at normal combat zoom. The paused curved/graded lane isn't on main. |
| Survivor camp progression | Basic projects present; **not** the newer visual parcels | Water supplies, rain shelter/gutter after Lantern Path, drying rack and bonsai after Stone Stoop, finished shack and bridgekeeper shelter after the Timber Shack. Actual captures before and after wave five. Six wind-driven cloth pieces, milestone lamps and one-shot construction dust are mounted. | Confirm those unlocks are visible in the next package and preserved after relaunch. More community stages, vegetation effects and the bulk of props are still asset/design work. |
| Actual camera access | Tactical touch pan/pinch and earlier cinematic shots | Main adds Camp, Bridgekeeper and live Tower View with tower cycling and exact tactical return. Verified controls and rendered gameplay. | Next phone test: enter a tower view, cycle, and restore without accidentally changing the selected pad. Free inspection camera was stopped before implementation. |
| Enemy visuals | Existing walking rigs and one Hollow in Wave 1 | The Hollow and stock walking rigs are live; a shared night readability pass is integrated without changing enemy stats or launch rules. | Verify night readability on device; additional creature sheets, unique rigs/animations and model polish are not in the build. |
| Production HUD and effects | Functional controls and basic forecast/recap | Same functional HUD on main; updated concepts show Living Ink day/night accents, build tray, recap and contrast variants. | Concepts aren't implemented. Keep the existing controls for this proof; only port agreed art/accessibility work if the phone test identifies it as a gate. Runtime weather-edge animation and the larger effects list are not complete. |
| Core versus release | Prototype/playtest, not release | Three native tower roles and ten waves verified; implementation does not meet every vertical-slice or launch requirement. | Do not mark the five-role, distinct-boss, device budget, broader campaign, or release gates as complete. |

## Order of operations

1. W10 has pinned opening day/night, live enemies, a built tower, camera restore and separate camp evidence. Continue with U04: short contextual build/deploy cues that returning players can skip.
2. Ask for approval to export **one** new Android candidate. Identify its exact commit, compare its package manifest/resources to 005, verify upgrade signature, and name the differences. No APK build is authorized by the roadmap itself.
3. Test that candidate on the phone. Run Wave 1 start-to-recap and the tower/camera controls, then load existing settlement progress or reach Wave 5 and prove the visible unlock path plus Continue. Only fix what blocks that loop before starting additional variants.
4. Return to the remaining approved slice requirements once the proof is accepted. Keep other artwork, deeper camera modes and new content in the backlog, not the feature count.

**Reporting rule:** Use “concept only,” “mounted on main and verified in Godot,” “included in APK version N,” and “verified on phone” separately. A visual outcome needs an actual game screenshot, not an image mockup. No tracker or roadmap metric turns one state into another.

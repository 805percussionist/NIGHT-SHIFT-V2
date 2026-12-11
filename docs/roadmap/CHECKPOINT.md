# Where to resume

**Phase:** Vertical slice development. **Active next packet:** U04, Design the first-play flow.

**Playtest focus:** Finish the current slice before adding scope. Use the [playable implementation audit](../production/PLAYABLE_IMPLEMENTATION_AUDIT.md) to reconcile main, Playtest 005, and concept-only work. The W10 desktop proof is recorded. Finish the first-play cues and batch the related improvements before constructing an approved Android candidate and checking it on a phone.

- F01: Independent V2 repository baseline verified at `d5539e9`.
- F02: [Approved requirements reconciled](../preproduction/BLUEPRINT_RECONCILIATION.md).
- F03: [First native 3D proof and slice written](../preproduction/SLICE_DESIGN.md).
- F04: [Eight candidate files verified by hash](../preproduction/ASSET_INTAKE.md). No V2 import is implied.
- F05: [Native landscape Godot boot proven](../preproduction/GODOT_BOOTSTRAP.md) from an asset-free clean checkout.
- F06: [State and transaction contract written](../preproduction/STATE_CONTRACT.md).
- F07: [Opening builds compared](../preproduction/OPENING_BALANCE_PROBE.md); balance is provisional.

- F08: [Physical device matrix defined](../preproduction/DEVICE_TEST_MATRIX.md); no handset tests claimed.
- F09: [Risks have owners and fallbacks](../RISKS.md); open risks remain.
- F10: [Preproduction exit reviewed](../preproduction/EXIT_REVIEW.md); proof construction may begin.

## Next session, exact handoff

[W08, W09, A05, and U02 desktop evidence](../preproduction/STARTER_LANE_READABILITY.md) is verified. [W10 is verified on the desktop](../preproduction/W10_ART_PROOF.md): named camera angles and six day/night native frames can be rerendered from the proof commit. [U04 implementation and desktop checks](../preproduction/FIRST_PLAY_GUIDE_PROOF.md) are recorded; its unaided first-player check is still open. W10 acceptance is not final art approval or Android sign-off.

[W01 is verified in the startup scene](../preproduction/NORTH_LANE_PROOF.md). [W02 placed and rendered the objective](../preproduction/RYOKAN_OBJECTIVE_PROOF.md). [W03 is mounted and verified](../preproduction/TACTICAL_CAMERA_PROOF.md). [W04 touch routing](../preproduction/TACTICAL_CAMERA_PROOF.md) is verified on the opening scene. [W05 cinematic shots](../preproduction/TACTICAL_CAMERA_PROOF.md) are mounted and rendered. [W06 ingress and measured lane length](../preproduction/NORTH_INGRESS_PROOF.md) are verified. [C03 is mounted on the opening lane](../preproduction/WAVE_QUEUE_PROOF.md). [C02 and C04 are mounted and playtested](../preproduction/FIRST_PLAYABLE_DEFENSE.md). [C05 targeting](../preproduction/TOWER_TARGETING_PROOF.md) is verified. [C06 now offers Repeater, Precision, and Frost](../preproduction/TOWER_ROLES_PROOF.md). C07 and C08 are verified. [C09 recovery and two distinct opening paths](../preproduction/OPENING_RECOVERY_PROOF.md) are verified. [A01 asset ledger](../preproduction/ASSET_LEDGER.md) is verified; [A02 turret probe](../preproduction/TURRET_IMPORT_PROBE.md) is verified; the baked Arrow Tower is not approved for aiming. [C01 phase controller](../preproduction/RUN_CONTROLLER_PROOF.md) is verified off-scene; [C02](../preproduction/PLACEMENT_TRANSACTION_PROOF.md) now operates on the four real pads. The [C03 queue fixture](../preproduction/WAVE_QUEUE_PROOF.md) is verified on the native north route. [A03 infected motion proof](../preproduction/INFECTED_RIG_PROBE.md) is recorded separately from runtime crowd limits. [V01 audio routing and cue rights](../preproduction/AUDIO_CUE_MAP.md) are verified; V02 waits for W08. [U01 HUD boundary](../preproduction/HUD_PORT_PROOF.md) is verified without touching the visual HUD; U02 waits for W03. [A04 reusable materials](../preproduction/MATERIAL_LIBRARY_PROOF.md) and [A06 model fallbacks](../preproduction/VISUAL_FALLBACK_PROOF.md) have native render evidence. [W03 camera](../preproduction/TACTICAL_CAMERA_PROOF.md) is verified on the actual startup battlefield. [A07 grayscale tower tiers](../preproduction/TOWER_TIER_SILHOUETTES.md) and the [A09 resource-only export audit](../preproduction/ASSET_EXPORT_AUDIT.md) are verified. Respect parallel work and keep the approved boundary: no APK, no imported legacy project, no called-complete slice.

Update [progress.json](progress.json) when a result changes, keep this front page and the actual record aligned, and run `python3 tools/roadmap_check.py` before committing. Do not edit completed packets to manufacture completion. A blocker must name what would unblock it.

## Parallel streams: reuse the existing drafts

- **F07:** [Combat math](../COMBAT_MATH.md), [economy draft](../ECONOMY.md), and the [existing model](../../models/balance.py) are inputs to the verified preproduction probe. The actual Godot balance and two viable in-game builds remain unverified.
- **F09:** [The existing risk register](../RISKS.md) names owners and fallbacks. Record actual mitigation evidence at the later named packets.
- **World, HUD and restoration:** preserve [world design](../WORLD.md), [HUD contract](../HUD_CONTRACT.md), and [settlement design](../SETTLEMENT.md). Use each when its roadmap packet becomes active.
- Before changing a packet or shared file, fetch current `main` and identify concurrent changes. Keep docs and tests isolated to the assigned paths; never force-push or treat a private chat as a shared lock.

- **W07:** [Opening camp surfaces and cleared pad strip](../preproduction/CAMP_WORLD_PROOF.md) are verified. Retain the separate day/night battlefield and player-paced daytime village work. The W08/V02 lighting and phase integration are separate.

- [Legacy horde pacing and three melee profiles](../preproduction/HORDE_RULES_PROOF.md) are mounted and stress-tested. Full P02/P03/P07 remain open. The [expanded battlefield](../preproduction/EXPANDED_BATTLEFIELD_PROOF.md) adds real east and west routes and has a verified wave-three clear.

- [Crowd resource sharing](../preproduction/CROWD_RESOURCE_PROOF.md) is verified on 96 fallback actors. Android tooling is present; export and on-device measurements have not been done.

- Defeat clears the pending and active roster without awarding credits. [Repeater upgrades](../preproduction/REPEATER_UPGRADE_PROOF.md) are now usable; all three C06 roles now share the verified upgrade system. APK work requires explicit owner approval after the final tests.

- [Gate repair and spend/earn recap](../preproduction/GATE_REPAIR_LEDGER.md) are verified in the mounted game. The [last-good checkpoint](../preproduction/LEGACY_NIGHTFALL_REUSE.md) now survives defeat and restores exact prep.

- [First village projects and survivor milestones](../preproduction/FIRST_VILLAGE_PROJECTS.md) are playable and have independent village persistence. Combat checkpoint integration remains open; P08 is not marked complete.

- [Two ten-wave builds](../preproduction/TEN_WAVE_VILLAGE_BALANCE.md) clear with the new village milestones; the expanded fronts now begin with north pressure and shorter gaps. Full balance acceptance is still open.

- [Wave-prep forecast and per-front counts](../preproduction/WAVE_PREP_PROOF.md) now agree with the deployed roster; compact Godot viewport and live spawn tests passed. This does not replace the final HUD and device-review gates.

- [Mountain horizon and minute-long atmospheric transitions](../preproduction/VALLEY_SKY_TRANSITION_PROOF.md) extend the native scene and V02 contract. W10 remains the next art-proof packet: capture and review the actual mountain/forest/river views in both lighting states, with readable lanes and device performance. The headless checks do not close the visual or Android gate.

- [Survivor camp details](../preproduction/SURVIVOR_CAMP_DETAILS_PROOF.md): five native, stage-gated parcels, registered bonsai unlocks, weather-reactive cloth and lighting, construction dust; structural/regression and offline geometry review passed. Live rendered scene, target-engine compatibility and Android proof still needed before closing W10/V02/P08.

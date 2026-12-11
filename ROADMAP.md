# NIGHT SHIFT V2 | Build roadmap

**Start here whenever someone says “continue the roadmap.”** NIGHT SHIFT V2 is a clean-slate, native 3D tower-defense game. This roadmap turns the approved blueprint into numbered work; it doesn't replace or republish the blueprint.

1. Open [the live checkpoint](docs/roadmap/CHECKPOINT.md) or run `python3 tools/roadmap_check.py` at repository root.
   Review the [Playable implementation audit](docs/production/PLAYABLE_IMPLEMENTATION_AUDIT.md) for what is in the APK, playable on main, or still design-only.
   See [Battlefield Layout handoff](docs/production/BATTLEFIELD_LAYOUT_HANDOFF.md) for cross-branch work and acceptance checks.
2. Read the active packet and its prerequisites. Verify the actual V2 branch tip before touching anything. Do not restart completed work.
3. Deliver one bounded change, verify its acceptance criteria, and update the checkpoint before committing. Batch parallel work only when paths and dependencies do not conflict.
4. Open the next ready packet only after its dependencies have verified evidence. Never mark a gate passed from a plan, a render mockup, or a scheduled agent run.

## Chapters

1. [Foundation & preproduction](docs/roadmap/01-foundation.md)
2. [Native world & camera](docs/roadmap/02-world.md)
3. [Asset intake, rigs & mobile budgets](docs/roadmap/03-assets.md)
4. [Authoritative gameplay core](docs/roadmap/04-core.md)
5. [Waves, economy & replayability](docs/roadmap/05-progression.md)
6. [HUD, tutorial & between-wave menus](docs/roadmap/06-interface.md)
7. [Audio, effects & cinematic presentation](docs/roadmap/07-atmosphere.md)
8. [Regression, proof build & device testing](docs/roadmap/08-qa.md)
9. [Content complete, alpha & beta](docs/roadmap/09-alpha-beta.md)
10. [Release candidate, launch & maintenance](docs/roadmap/10-release.md)

[Blueprint decisions](docs/preproduction/BLUEPRINT_RECONCILIATION.md) · [Slice design](docs/preproduction/SLICE_DESIGN.md) · [State contract](docs/preproduction/STATE_CONTRACT.md) · [Asset intake](docs/preproduction/ASSET_INTAKE.md)

## What V2 carries over from Nightfall and Day Shift

Use the older games as references, not as replacement projects. The status below is for **V2 main**, not either older game, an experimental branch, or your installed APK. A later APK must be built from a verified revision after explicit approval.

### Already in V2

| Carryover | What actually runs in V2 |
| --- | --- |
| Nightfall's Continue and last-good-save behavior | V2 restores credits, gate damage, towers, upgrades and unlocked flanks in its own save format. Defeat does not overwrite the good checkpoint. The [reuse notes](docs/preproduction/LEGACY_NIGHTFALL_REUSE.md) document C07/C08; no old save is imported. |
| Nightfall wave rhythm and Day Shift enemy roles | Walker, runner and brute roles, capped active hordes, staggered ranks and pressure from multiple fronts. The [ten-wave cadence pass](docs/preproduction/NIGHTFALL_WAVE_CADENCE.md) adapts the old pack rhythm and keeps a brute for the wave-ten finish without inflating the roster. |
| Familiar field and prep loop | Explicit tower quote/confirm, upgrade tiers, gate repair, and the basic stopped/breached and earned/spent recap. These are the base V2 features, not the richer U05 report. |
| Day Shift's vetted walker art | The licensed Zombie Woman rig is active on opening walkers; an eight-rig visual cap protects the larger horde path. This changes appearance only, not enemy roles, stats or attacks. |
| Visible settlement upgrades | Tents first. The lantern path and timber-shack milestone change the scene and bring in residents. Later district models are not unlocked at launch. |

### Next to bring over, within the existing slice

1. **U05 · After-action report.** Adapt Nightfall's elapsed time and actual damage totals, plus Day Shift's reopen-during-prep behavior. Keep existing earned/spent, breaches and repairs. Reopening must not start another wave, change the save or pay twice. Local proof or older-game code is not a V2 shipping claim.
2. **U06 / V03 · Upgrade explanation and feedback.** Keep V2's current tower roles and tiers. Show real current → next damage, range and fire interval (or slow duration), exact cost, and remaining credits. Reuse the older games' clear recoil, pulse and tier silhouettes where they fit. Keep cosmetic variants stat-neutral.
3. **V02 / V05 · Light, alarm and ambience.** Adapt Nightfall's change in mood at dusk and dawn, with day-only birds and a readable siege alarm. Keep the existing V2 clock and wave flow authoritative; do not import the old countdown or uncleared audio. Atmosphere must not hide roads, threats or pads.
4. **P08 · Settlement restoration.** Carry forward the older games' physical construction milestones and resident arrivals. Prove one persistent, visibly changed building at a time after the current slice is stable. No prebuilt town on day one.

### Parked until the slice is stable

| Idea or legacy feature | Disposition |
| --- | --- |
| Nightfall Twin Spark, Mortar Aftershock, Frost Cold Snap, Prism / Spectrum Crossing; cosmetic turret finishes | Useful references for the relevant tower packet, not installed V2 upgrades. Test each separately before adoption. Do not count larger effects or cosmetic changes as new mechanics. |
| Switchyard, Ghost Orchestra, Tollbooth, Grudge Engine, Echo Thunker and Last Orders | Keep the design ideas, not a shipping promise. Switchyard changes routing; Ghost Orchestra echoes volleys; Tollbooth marks enemies for a team reward; Grudge Engine banks gate hits; Echo Thunker repeats a strike; Last Orders is for destructible towers only. These are not required for the current slice. |
| Overlapping waves / calling the next alarm early | Experimental. Keep the [battlefield handoff](docs/production/BATTLEFIELD_LAYOUT_HANDOFF.md) as the reference. Integrate with V2 accounting, caps and defeat/reset only once it can be tested on main. Do not replace the startup scene. |
| Later monster abilities, extra districts, and long campaigns | Backlog. Ordinary infected stay melee; special attacks belong to higher-tier monsters. Preserve existing ten-wave playtest scope and camp-to-city progression. |

This index does not mark roadmap packets complete, add content to the current APK, change the active checkpoint, or count toward player-visible game changes.

## Backend and backups

[Backend and recovery](docs/production/BACKEND_AND_RECOVERY.md) defines the order: protect local saves, verify portable backups, then add optional account sync when needed. Offline play remains the baseline.

## Rules for every handoff

Return the packet ID, exact base/result revision, changed paths, command and result, what remains untested, and who owns the next check. A done packet has durable evidence, not just a claim. Preserve prior decisions when they still apply. Put unrelated ideas in a later backlog. No new charges, no silent engine swap, no wholesale import of either older game; small, owner-authorized ports must document origin and pass native V2 tests, and no unapproved public release or upload. Distinguish local authored scope from artifact, signature, Android installation, and actual play.

A checkpoint date is for reviewing progress; an unpassed milestone doesn't become accepted because a date arrives. The roadmap deliberately sets no campaign wave cap and promises no calendar release.

## Android playtest approval

After the planned 100-commit checkpoint, run the final validation pass. Do not start creating, building, signing, or exporting an Android APK, even a private test APK, until Gabe explicitly approves the APK step. A commit-count target or a successful test is not approval.

## Approved environmental development direction (2026-12-11)

The village is a persistent, evolving survivor-built Japanese mountain community, not a static map. Preserve the river, terrain, routes, camera continuity and saves. Broad visual stages: survival, establishment, prosperity, civilization; these are not level caps. Buildings, roads, defenses, gardens and infrastructure evolve independently through modular meshes, materials, attachments, damage and repair states. Small upgrades include flowers, wind chimes, laundry, ornaments, occupied windows and resident activity. Environmental Development branches: Terrain, Nature, Atmosphere, Architecture, Lighting, Community. Unlock contextual dust kickup, footprints, gravel displacement, mud splashes, ripples, waterfall mist, wind-reactive vegetation, petals, fireflies, smoke, sparks, runoff and other world effects as relevant upgrades are built. Baseline visuals must already be attractive; graphics quality settings remain independent of progression, with mobile particle/LOD budgets and graceful fallback. Original monochrome psychological-horror inkwork, ambiguous spirals and organic motifs appear subtly on posters, murals, carvings and collectible decor; no copied artwork. Keep inhabited areas welcoming and outskirts unsettling. Use stable asset IDs and persistent upgrade states; no gameplay stat changes from cosmetic variants unless separately specified. Concept art is not runtime proof. Zero new spending.

### Environmental execution sequence (extends P08, A04, V02/V03)
1. Inventory existing assets and define modular upgrade families, attachment points, provenance and mobile budgets.
2. Generate and review original village progression concepts and horror decal atlases using free allowances only; register actual files and hashes.
3. Implement one persistent building upgrade and one contextual terrain effect (dust kickup), with independent graphics controls.
4. Extend to nature, atmosphere, architecture, lighting and community branches after native visual proof.
5. Verify before/after views of the same world, save/reload, damage/repair, camera continuity, path readability and Android performance. Keep current slice gate intact; no APK export without explicit approval.

## Living Ink — approved atmospheric interface direction (2026-12-11)
Original finely crosshatched Japanese psychological-horror ink clouds and mist animate along the HUD and screen perimeter, responding to authoritative world weather, time of day and siege state. Use layered transparent artwork, slow parallax, shader-driven movement and crossfades; extend motifs to menus and transitions. Clear morning, sunset, rain, storm, fog, snow and night variants; danger accents remain subordinate to gameplay signals. Keep central battlefield, text, touch targets and accessibility unobstructed; decorative layers ignore input. Independent intensity/off and reduced-motion settings, scalable mobile overdraw budget, no expensive video dependency. First proof: two weather states and smooth transition in native Godot, with touch, readability and frame-time checks. Concept job 63aaed32-c861-4fc1-8951-15f840a1e990 submitted; art intake and runtime proof pending. No copied artwork or new charges. Do not advance existing slice gate on concept art alone.

## Mountain vista and one-minute atmospheric transitions (2026-12-11)

The native 3D Japanese mountain valley should be a destination in its own right: layered distant peaks, broad sweeping valleys, forested slopes, dark cedar silhouettes, a preserved river and changing mountain light. The village remains the focal point. Aim sunrise and sunset cinematic views along the solar path. Preserve combat geometry, simulation, checkpoints and tactical camera state. Use instanced vegetation, low-cost distance geometry and reserved mobile budgets; visual polish requires actual render review.

Each uninterrupted transition (day to night and night to day) runs for 60 seconds of unpaused atmosphere time. Day features fade while night features build, and reverse at dawn. Reuse Nightfall's staged dawn timing and weather sequence, and Dead-Shift's moonlight, fog and lantern behavior, adapted to native Godot 3D. Use complementary day/night feature weights for future Living Ink HUD, ambience, residents, particles and environmental upgrades. Wave phases start the atmospheric change but do not constitute a countdown or block building. Short-wave clears finish the dusk before dawn; redeploying during dawn starts a smooth new 60-second dusk from the current state. No new charges, imported legacy save, uncleared audio, or APK export. [Implementation and verification](docs/preproduction/VALLEY_SKY_TRANSITION_PROOF.md).

## Survivor camp production refinement (2026-12-11)

Reference-led native village dressing begins with essential day-one water supplies, then reveals a rainwater shelter, drying rack and licensed potted plants, weathered storehouse details and a staffed-looking bridgekeeper shelter as the existing projects are purchased. Maintain the visual narrative of salvaged materials and humble human occupation; upgrade details rather than spawning a completed town. Curved clay roof courses, textured timber, restrained original inked fabric, dusk lantern fade and small construction-dust feedback are integrated. The effect does not replay on load or change gameplay currency. Preserve river, lanes, pads, save format and existing settlement milestones. [Implementation and evidence](docs/preproduction/SURVIVOR_CAMP_DETAILS_PROOF.md). Final live visual and Android proof remain open.

## Integration-first execution queue — 2026-12-11

This queue governs batching without changing packet acceptance or deleting approved features. The audit records 42/100 accepted packets; U04 is mounted but unaided first-play acceptance remains open. Playtest 005 is not current main. Preserve existing saves, river, three-view world continuity and 60-second atmospheric transitions.

| Batch | Work and dependencies | Exit evidence |
| --- | --- | --- |
| I1 | Reconcile main, unpublished branches, asset ledger and APK 005; classify each existing feature as concept, asset, mounted, native-verified, packaged or phone-verified. | Exact revisions, scene/resource paths, missing dependencies and explicit merge dispositions. |
| I2 | World: integrate vetted buildings and props, curved/graded lanes only after route validation, mountain/river/vegetation coherence, camp milestones, contextual dust and mist. | Matched native day/night and before/after milestone frames; route, camera, save and performance checks. |
| I3 | Combat art: existing infected assets and animation, articulated turret components or documented fallback, muzzle/recoil/impact feedback; preserve combat math. | Actual live actors and towers in startup scene; targeting, animation, crowd and resource-budget checks. |
| I4 | U04/U05/U06 and V02/V03/V05: first-play cues, after-action report, real upgrade deltas, readable HUD, Living Ink weather edges and cleared ambience. | Native interaction and accounting checks; no duplicate reward, blocked touch or unreadable combat. |
| I5 | Remaining slice requirements: five eligible tower roles, distinct boss, ten representative waves, two viable builds and persistent settlement progression. | Native end-to-end regression and recorded build strategies; unresolved gates stay open. |
| I6 | Consolidated candidate validation, then explicit owner approval for APK export and physical-device test. | Exact source/package revision, upgrade signature, phone captures, save/Continue and performance evidence. |

Batch independent work when safe; run lightweight source/native checks during implementation, consolidate runtime and device checks after meaningful feature batches. Do not require an APK or phone test after each minor change. Commit counts are not acceptance criteria. Existing approved ideas remain in their packets/backlog; this queue prioritizes integration rather than imposing a new feature ban. Other repositories are reference/code/asset sources subject to provenance and compatibility, never replacement projects. No new spending.

Session ledger entry (roadmap-only): reviewed ROADMAP, CHECKPOINT, PLAYABLE_IMPLEMENTATION_AUDIT and BLUEPRINT_RECONCILIATION; one documentation update, zero gameplay changes, assets, bug fixes or tests. AGENTS.md unavailable at main path; local working tree and unpublished branches not inspected in this session. Next critical action: I1 reconciliation, then I2 native world integration. No packet status advanced.

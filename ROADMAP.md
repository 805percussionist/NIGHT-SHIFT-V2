# NIGHT SHIFT V2 | Build roadmap

**Start here whenever someone says “continue the roadmap.”** NIGHT SHIFT V2 is a clean-slate, native 3D tower-defense game. This roadmap turns the approved blueprint into numbered work; it doesn't replace or republish the blueprint.

1. Open [the live checkpoint](docs/roadmap/CHECKPOINT.md) or run `python3 tools/roadmap_check.py` at repository root.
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

## Rules for every handoff

Return the packet ID, exact base/result revision, changed paths, command and result, what remains untested, and who owns the next check. A done packet has durable evidence, not just a claim. Preserve prior decisions when they still apply. Put unrelated ideas in a later backlog. No new charges, no silent engine swap, no wholesale import of either older game; small, owner-authorized ports must document origin and pass native V2 tests, and no unapproved public release or upload. Distinguish local authored scope from artifact, signature, Android installation, and actual play.

A checkpoint date is for reviewing progress; an unpassed milestone doesn't become accepted because a date arrives. The roadmap deliberately sets no campaign wave cap and promises no calendar release.

## Android playtest approval

After the planned 100-commit checkpoint, run the final validation pass. Do not start creating, building, signing, or exporting an Android APK, even a private test APK, until Gabe explicitly approves the APK step. A commit-count target or a successful test is not approval.

# Nightfall reuse | older tower-defense game

Reviewed `805percussionist/NIGHTFALL@20711689b388efdb28426871672c54d47f37aa3b` (older tower-defense repository, not Day Shift). The source audit and the actual checkpoint and recap scripts are references, not permission to transplant the renderer, binary assets, or old saves.

| Existing older Nightfall feature | V2 disposition |
|---|---|
| Continue / Retry retained cash, damage and towers; `scripts/homestead.gd` guarded saves during active waves or after loss | Adapted now with a V2-only validated checkpoint. Keep the familiar behavior without old fields, a 50-wave clamp or accidental migration. |
| `scripts/after_action.gd` tracks elapsed time, damage dealt/received and earnings; completed wave can lead to deliberate preparation | Bring run time and damage breakdown to V2's recap next. The old UI is not needed to reuse the useful numbers. |
| `scripts/tower_defenses.gd` already had role variety, visible tiers and cosmetic finishes | Keep meaningful power changes and cosmetic finishes distinct. Expand V2 only after the new three-role balance pass. |
| `scripts/homestead.gd` had timed building jobs and several visible tiers | Use staged work on the permanent settlement after the current lanterns, stoop and shack are proven. Avoid restoring a forced countdown between waves. |
| `scripts/battle_atmosphere.gd` and `scripts/soundscape.gd` already layer day/night cues | Reuse timing and bus ideas as W08/V02/V05 become ready. Do not bring in debug or uncleared tracks. |

## V2 checkpoint proof

Continue restores the full next preparation: exact credits, gate damage, installed roles, upgrades and unlocked flanks. It does not resume live enemies or re-pay the prior wave. Confirmed prep spending, repairs, and a successful clear save; active defense and terminal defeat do not write a new checkpoint. A deliberate New run does not overwrite the prior file until a later safe action. Corrupt primary data falls back to the validated backup; a newer primary format is preserved without overwriting it. Village persistence remains independent.

Godot 4.5.1 tests: `test_prep_checkpoint_store.gd`, `test_prep_checkpoint_restore.gd`, `test_checkpoint_autosave.gd`, and `test_checkpoint_choice.gd`. The autosave fixture clears a real breach on the active lane, confirms a purchase, loses a later defense, and reopens the exact damaged preparation in a new scene. File behavior was tested on the development system, not Android.

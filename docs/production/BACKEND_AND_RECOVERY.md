# Backend and recovery

## What's running today

Night Shift V2 plays offline. Godot stores two separate versioned JSON records: the last safe combat prep (towers, credits and gate) and persistent village restoration (projects and highest clear). Defeat must never replace the last safe combat checkpoint or erase earned village progress. Writes are staged and validated; each store retains a previous valid version. Older builds can read a supported backup without replacing a newer primary. There is no hosted database in the gameplay path.

## Order of work

1. **Local recovery (C08 / Q03):** keep saves offline and test interrupted writes, corrupt primary files, and opening newer data with an older client. Preserve the supported schema rather than silently resetting progress. Next, surface a clear read-only state in the UI instead of letting a failed save look like a successful action.
2. **Portable player backup:** add an explicit export and restore of both records. Validate each independently, preview which saves will change, and back up current files before restore. A rejected or interrupted import must not leave half a profile restored. Verify cross-install recovery on Android with non-production test data.
3. **Optional cloud saves:** only add accounts and a server when cross-device sync is selected. Preserve guest/offline play. Use one authenticated owner per save slot, schema and revision numbers, and an explicit conflict choice when devices diverge. Replayed requests must not duplicate rewards. A managed relational store is a candidate, not a dependency or vendor commitment. Verify isolation between accounts and a clean restore before using real player data. Never include database admin credentials in the app.
4. **Separate analytics and online features:** define what questions justify collection before adding events. Do not route combat through a database. Treat leaderboards and purchase fulfillment as separate features with their own authority, privacy and validation requirements.

## Source backup is different from player backup

Keep a full Git bundle offline or in private storage; a clone from the bundle plus `git fsck --full` tests recovery without depending on the original remote. Record expected refs and hashes. Player saves, ignored editor files, build signing keys, and account data do not belong in the source bundle. Keep signing-key recovery separate and access-controlled.

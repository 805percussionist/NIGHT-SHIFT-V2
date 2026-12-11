# Live production backlog
Current gate: vertical slice. Update after each batch with commit and test evidence. No spending; no character generation. Keep unlockable scenery visible in development.
| ID | Priority | Task | State | Acceptance |
|---|---|---|---|---|
| Q01 | P0 | Diagnose native CI failure | Open | Headless import and tests pass |
| W01 | P0 | Connect terrain and defense zone to main scene | Code exists | Playable 3D scene, collision and clear lanes |
| W02 | P0 | Connect horde controller and three routes | Open | Enemies spawn, move, damage and resolve waves |
| W03 | P0 | Connect HUD New Wave to siege transition | Code exists | One request, sunset, alarm, wave, recovery |
| W04 | P0 | Port legacy soundscape and dawn cues | Open | Audio assets licensed and imported; 14/27/52s cues verified |
| W05 | P1 | Civilian navigation, shelter and recovery | State machine exists | NPCs reach doors safely and resume routines |
| W06 | P1 | Village buildings and district placement | Registry exists | 16 models imported, scaled and visually reviewed |
| A01 | P0 | Reconcile asset hashes, licenses and archives | Open | Cross-library duplicates checked; originals preserved |
| W07 | P1 | Cedar/bamboo, maple, sakura, gardens | Open | Seeded placement outside combat lanes |
| W08 | P1 | River, waterfall, pool, spray, bridges | Shader exists | Continuous water geometry and safe crossings |
| W09 | P1 | Torii, lanterns, poles, signs, clutter | Open | Cohesive village dressing |
| W10 | P1 | Weather, petals, leaves, smoke, fire, sparks | Open | Mobile-budget effects and visibility |
| W11 | P1 | Spatial audio | Open | Water, wind, birds, alarm and infected cues |
| W12 | P1 | Restoration unlocks and persistence | Open | Debug show-all; release gates persist |
| C01 | P0 | Turret placement and targeting | Partial | Build, upgrade, hit and kill on all routes |
| P01 | P0 | Ten-wave playable slice | Open | Economy, rewards, loss/retry, no hard cap |
| U01 | P1 | Tactical camera and touch HUD | Open | Landscape controls, readable combat |
| Q02 | P0 | Test scene and four lighting phases | Open | Actual engine screenshots and clean logs |
| Q03 | P1 | Android performance and save/load | Open | Device frame pacing, memory, persistence |
| R01 | P2 | Signed APK and release readiness | Blocked | Prior gates pass and owner authorizes build |
## Evidence
- defense zone c5f69cd; terrain 4866489; asset registry 9ece46b; civilian schedule 7114251; siege transition 10f9e95. Source commits only, not runtime verified.
- Legacy dawn 14/27/52 seconds; provisional sunset fast-forward 12 seconds. Alarm at sunset; no old 50-wave cap.
- Preserve other game repositories. Update status only on evidence; never count registry entries as imported assets.

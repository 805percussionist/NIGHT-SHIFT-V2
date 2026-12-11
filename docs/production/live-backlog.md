# Live production backlog
Current gate: vertical slice. Update after each batch with commit and test evidence. No spending; no character generation. Keep unlockable scenery visible in development.
| ID | Priority | Task | State | Acceptance |
|---|---|---|---|---|
| Q01 | P0 | Diagnose native CI failure | Passed at build #64; latest pending | Headless import and tests pass |
| W01 | P0 | Connect terrain and defense zone to main scene | Code exists | Playable 3D scene, collision and clear lanes |
| W02 | P0 | Connect horde controller and three routes | Open | Enemies spawn, move, damage and resolve waves |
| W03 | P0 | Connect HUD New Wave to siege transition | Needs revision | Daytime fast-forward to scheduled alarm; active siege permits additional waves |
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
| W13 | P0 | Authoritative simulation clock | Open | Natural sunset alarm or fast-forward to same event; no independent solar interpolation |
| C02 | P0 | Overlapping waves | Open | New Wave during siege queues next wave without removing living enemies; separate wave accounting and rewards |
| C03 | P0 | Spawn backpressure and stress tests | Open | Repeated requests preserve enemies and pending spawns; bounded per-frame work; no silent loss |
| W14 | P1 | Civilian daily routines and population growth | Partial | Shops, deliveries, farming, socializing, repairs; restored buildings increase population |
| W15 | P1 | Shelter doors and business closures | Open | Alarm routes civilians to shelter; shutters close; all-clear reopens |
| W16 | P1 | Defender mobilization and emergency lights | Open | Alarm activates defenses and lighting once per siege |
| W17 | P1 | Continuous audio transitions | Open | No alarm/music restart on overlapping waves; dawn cues and crossfades |
| W18 | P1 | Cinematic environment cohesion | Partial | Painterly Japanese valley, noir lighting, horror readability; wet surfaces, mist, layered clouds, moon and lanterns |
| W19 | P1 | Large defense zone tactical infrastructure | Partial | 180x220m provisional zone; 3 routes, 24 pads, elevated positions, barricades and expandable sectors |
| A02 | P0 | Permanent asset archive and inventory | Open | Reconcile five acquired archives before expiry; verify licenses, hashes and durable storage |
| A03 | P1 | Legacy asset and gameplay reuse | Partial | Inspect quarantined older tower defense modules; port compatible systems and verify |
| Q04 | P0 | Cross-system integration tests | Open | Clock, civilians, wave overlap, audio, economy and restoration share consistent state |
| Q05 | P1 | Visual and mobile performance budget | Open | Actual engine renders and stress tests; LOD, instancing, particles and audio budgets |
| M01 | P1 | Backlog and database reconciliation | Partial | GitHub canonical; Airtable mirror; update evidence each batch; no duplicate records |
## Feature freeze — owner directive
No new systems or scope expansion. Finish approved existing systems only. Priority: native validation, combat integration, clock consistency, existing asset placement, audio, camera, HUD, then playtest. New ideas go to post-playtest backlog. Do not mark source integration as runtime verified.
## Evidence
- Shared clock c49c82c; main environment dc390d6; combat director a66ee8f; bootstrap integration a0f26f7. Runtime verification pending.
- defense zone c5f69cd; terrain 4866489; asset registry 9ece46b; civilian schedule 7114251; siege transition 10f9e95. Source commits only, not runtime verified.
- Legacy dawn 14/27/52 seconds; fixed 12-second sunset interpolation superseded by authoritative clock fast-forward. New Wave can launch additional waves during active combat; no old 50-wave cap. Recovery only after all active and queued waves resolve.
- Preserve other game repositories. Update status only on evidence; never count registry entries as imported assets.

- Environmental batch evidence: riverbank and cascade geometry d756121; terrain materials 86c10d9; camera d48b26d; mountain relief 50a7444; lighting 969f5d7; refuge buildings a1faa11; courtyard 038195c; understory 3e6c05a; gate 415eb35; gardens d8b1d41; approved material integration 0b5833a. W06–W09, W18 and U01 remain partial pending actual renders, asset imports and runtime checks. No gate advanced.

- Native validation run 48740793782 (#64) passed import/parse, infected regression and bootstrap smoke test at 3e6c05a. Latest run 48741224720 (#68) pending; no visual or Android acceptance implied.

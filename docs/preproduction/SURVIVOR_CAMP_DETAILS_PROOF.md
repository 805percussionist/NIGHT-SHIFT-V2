# Survivor-built camp details — native world implementation

2026-12-11. W10/P08/V02 supporting work; existing vertical-slice acceptance is unchanged.

## Reference review

Four existing owner-approved concept images were inspected at their actual pixels. The images remain private; the native geometry is newly authored and does not copy their image pixels.

| Existing private concept | Native adaptation | SHA-256 |
|---|---|---|
| Survivor Rainwater Station | Two stave barrels, steel hoops, exposed water surfaces, timber shelter, gutter, lamp, hanging cloth | `1c43a17f2cb56ae08a87cffaeb2870c5c2f06364041648f7e525f7b07211e041` |
| Raised Camp Storehouse | Existing persistent shack retains structure, now with additional trim, curved roof tile courses, sacks, crate and lamp | `53b2d95bbf6276320ad9b7bb09e005aa4eb698229b7d6a4ac6a9cefb3e17febc` |
| Bridgekeepers Waystation | Dry-bank raised timber shelter oriented toward existing decorative crossing; tiled roof, pantry, work surface and light | `dd143abd8fae6114684d9190a967770310782a6de632aca2c6b3c6fcf1103908` |
| Camp Cloth and Utility Props | Six small hanging fabric meshes; three original broken-ring/ink-hatch markings | `b89205fbedd7541721724a4d77b4bc3f72a0fbf2a2fe2b2a83c4cf08a369fe2d` |

No paid image or model generations. The already registered Mint bonsai GLBs and existing timber/stone materials are reused; no raw concept art or proprietary new kit uploaded.

## Mounted progression

| Existing state | Visible environment |
|---|---|
| New camp | Water supplies and crates on a small stone foundation |
| Lantern path purchased | Rainwater roof, gutter, lantern and draped cloth |
| Stone stoop purchased | Drying rack and three registered bonsai placements |
| Timber shack purchased | Storehouse trim, roof courses, supplies and completed bridgekeeper station; the existing residence unlock is preserved |

No change to the settlement catalog, currency, milestone prerequisites, checkpoint state or combat mechanics. All five parcels use the existing settlement state; restoration is idempotent and no effect replays on load. Parts are mounted on the startup world, not an empty preview map. Original water, bridge, mountain backdrop, lanes, pad interaction and camera remain intact.

505 native part instances across 26 material/mesh batches when all stages are visible. The curved kawara-like roof courses use a 12-triangle half-cylinder profile and variable instance tint. Six separate subdivided cloth meshes use one spatial shader with coherent wind phase; three have original marks. Three non-shadow-casting local lights and shared emissive material fade with the 60-second atmospheric state. Continuous weather wind strength comes from SolarSky. A successful real project purchase triggers one small 14-particle 0.7-second dust burst, independent of save restoration; it can be disabled and pauses with the run. This is environmental feedback, not a new resource or stat. Device-budget/performance and readability still require device review.

## Evidence

Godot 4.7.2 headless, isolated user data; target 4.5.1 remains unchanged. 17 native regression suites passed: survivor camp details, opening environment art, camp dressing, river crossing, river dressing, riverside grove, settlement forward save, settlement state, settlement world, ten-wave settlement, village day/night, integrated valley, checkpoint autosave, prep checkpoint restore, first playable, battlefield expansion and mountain forests. The dedicated test covers all 505 actual authored part bounding boxes against routes/water; excludes reserved GLB footprints, ensures three lamp fades, six cloth meshes and exactly three ink sheets, existing-asset unlocks, restoration, and one-shot dust. 15 Python unit tests and roadmap validator pass.

Offline model review in Blender 4.3.2 used exact authored transforms reconstructed from the native scene with simplified shape/material/shader representation. The first review identified flat roof ribs; the revised rounded courses were rendered and visually inspected. Reproduce without importing private references:
```bash
godot --headless --path . --script tools/export_survivor_camp_review.gd -- /tmp/camp.json
blender -b -t 4 --python tools/render_survivor_camp_review.py -- /tmp/camp.json /tmp/camp.png
```
The result is a geometry inspection, not a live Godot or Android image and not final material approval. Native GPU shader behavior, physical-device performance, and the full rendered valley art gate remain outstanding. W10 remains next, 41/100 accepted roadmap packets. No APK export or source repo changes.

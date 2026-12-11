# Asset intake, rigs & mobile budgets

These packets are execution instructions and acceptance checks, not a claim of completion.

### A01 | Create the asset-source ledger
- **Depends:** F04
- **Owner:** Asset engineer and art director
- **Deliverable:** List per-file credit, license, hash, dependency, use, import state and fallback.
- **Accept when:** Every candidate is direct-file verified or explicitly metadata-only; missing rights do not imply permission.

### A02 | Validate the first turret GLB
- **Depends:** A01,F05
- **Owner:** Asset engineer and art director
- **Deliverable:** Inspect bounds, intended unit scale, materials, root, distinct yaw/pitch parts and muzzle socket.
- **Accept when:** Report actual import and screenshot; reject models with unfixable pivots or dependent missing textures.

### A03 | Validate one human infected rig
- **Depends:** A01,F05
- **Owner:** Asset engineer and art director
- **Deliverable:** Check human proportions, skeleton, skin, walk/run/hit/death clips and foot alignment.
- **Accept when:** Render animation in-game at a playable distance; do not reuse a nonrigged model for a motion gate.

### A04 | Build reusable materials and atlases
- **Depends:** A01,F05
- **Owner:** Asset engineer and art director
- **Deliverable:** Create project-specific material/texture targets and safe compression; prefer existing licensed art.
- **Accept when:** Report texture dimensions, color/normal maps and before/after size and visual result.

### A05 | Prove turret, infected and architecture together
- **Depends:** A02,A03,A04,W02
- **Owner:** Asset engineer and art director
- **Deliverable:** Capture one native gameplay-distance scene with a representative tower, infected and structure.
- **Accept when:** Same shot validates scale and silhouettes and is not a stock render, generated image or 2D imitation.

### A06 | Define import fallback and IDs
- **Depends:** A02,A03
- **Owner:** Asset engineer and art director
- **Deliverable:** Keep visual mesh ID independent from class, targeting, hitbox and save ID.
- **Accept when:** Missing model or clip renders a verified fallback without altering gameplay or losing data.

### A07 | Validate tier silhouettes
- **Depends:** A02,A06
- **Owner:** Asset engineer and art director
- **Deliverable:** Apply clearly distinct tower tier elements without changing stats or model origin.
- **Accept when:** Three tiers are distinguishable in overhead and cinematic views even without hue.

### A08 | Profile scene and asset load
- **Depends:** A05,A07,F08
- **Owner:** Asset engineer and art director
- **Deliverable:** Measure low/mid target frame time and peak asset residency on a representative build.
- **Accept when:** Report real scene/object counts and profiler conditions; if no device, label it unmeasured.

### A09 | Review exclusions and attribution
- **Depends:** A01,A04,A07
- **Owner:** Asset engineer and art director
- **Deliverable:** Create release-safe notice list and verify export exclusion of source masters or unresolved files.
- **Accept when:** No standalone pack, original ZIP, restricted audio, keys or unidentified asset reaches the exported set.

### A10 | Approve first asset pack for use
- **Depends:** A05,A08,A09
- **Owner:** Asset engineer and art director
- **Deliverable:** Collect hashes, actual runtime evidence and rights for approved candidates.
- **Accept when:** Only assets with evidence move to release registry. Keep backup originals unmodified.

## Approved environmental asset extension (2026-12-11)

- Target planning inventory: 106 environmental assets (6 village concepts, 12 architecture, 24 original horror illustrations, 16 signage, 12 carvings, 16 props, 12 materials, 8 lighting studies). Counts are planning targets, not completed files or a cap.
- Organize source concepts, architecture, horror illustrations, decals, materials, props and lighting under an environmental asset manifest; record source, generation ID, rights, hash, intended placement, runtime derivative and review status. Keep private source masters out of public exports.
- Each applicable asset family needs stable IDs, consistent footprint/pivot, modular attachments, upgrade and damage/repair variants, materials, lighting compatibility, LOD and fallback. Preserve existing save compatibility and continuous world geography.
- Original monochrome psychological-horror artwork remains subtle and contextual; no copied artwork. Survivor craftsmanship and natural beauty dominate inhabited areas.
- Environmental Development branches: Terrain, Nature, Atmosphere, Architecture, Lighting, Community. Contextual VFX unlock with relevant world upgrades; baseline rendering quality and graphics settings remain independent. Profile particle density, overdraw and mobile frame time.
- First proof: same camera and location before/after one persistent building upgrade and contextual dust effect; verify reload, path readability and device performance. No concept image counts as runtime proof.
- Generated source jobs reported complete, pending visual inspection and file intake: village master 825c7771-d5d8-4696-a58b-8cf88a826e30; horror atlas 7191ceec-0240-4a8e-90bb-f5820b3ebd07. Progression sheet fa1f123e-dfc4-45f4-90dd-f1d0c02e3680 submitted, completion not verified here.

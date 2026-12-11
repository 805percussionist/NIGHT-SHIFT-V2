# Content complete, alpha & beta

These packets are execution instructions and acceptance checks, not a claim of completion.

### B01 | Plan content expansion from measured slice
- **Depends:** Q10
- **Owner:** Producer and QA
- **Deliverable:** Lock approved environment, waves, tower and role variety for alpha; defer optional systems.
- **Accept when:** No new game scope sneaks in. Track player-facing content and dependencies.

### B02 | Implement village upgrades and routes
- **Depends:** B01,P08,W10
- **Owner:** Producer and QA
- **Deliverable:** Extend visual and functional restoration toward the [camp-to-city growth direction](../preproduction/SETTLEMENT_GROWTH_DIRECTION.md), with coherent paths and vegetation without breaking lanes.
- **Accept when:** Playable routes, checkpoint compatibility and useful upgrade effects each have evidence.

### B03 | Build campaign onboarding and milestones
- **Depends:** B01,P10,U09
- **Owner:** Producer and QA
- **Deliverable:** Gradually introduce enemy types and mechanics beyond the slice, without fixed campaign cap.
- **Accept when:** Milestone tests and UI visibility show what unlocks, why and when.

### B04 | Balance longer sessions and progression
- **Depends:** B02,B03,P07
- **Owner:** Producer and QA
- **Deliverable:** Replay representative early/mid/late sequences and economy choices with measured pacing.
- **Accept when:** Report costs, earnings, deaths and viable counterplay; no early flattening or hidden grind.

### B05 | Run asset complete audit
- **Depends:** B02,A10,V09
- **Owner:** Producer and QA
- **Deliverable:** Replace ship-target placeholders or document approved fallback with provenance.
- **Accept when:** No raw archives, unsupported voices or unreachable files in export.

### B06 | Run usability and accessibility pass
- **Depends:** B03,U10,Q08
- **Owner:** Producer and QA
- **Deliverable:** Test contrast, touch sizing, settings persistence, audio controls and legibility in motion.
- **Accept when:** Issues reproduced across actual intended display sizes and implemented where needed.

### B07 | Qualify alpha
- **Depends:** B04,B05,B06
- **Owner:** Producer and QA
- **Deliverable:** Review authored content, save compatibility and playthrough evidence against release scope.
- **Accept when:** Unlock beta only with actual playable build and no unresolved foundational systems.

### B08 | Verify beta device performance
- **Depends:** B07,Q08
- **Owner:** Producer and QA
- **Deliverable:** Measure 20-minute sessions, p95 frame time, memory and thermal on supported devices.
- **Accept when:** Declare lowest supported tier with data; distinguish 30 FPS goal from 60 FPS option.

### B09 | Run feedback and regression fixes
- **Depends:** B07,B08
- **Owner:** Producer and QA
- **Deliverable:** Prioritize actionable beta evidence before optional features; use exact versions and severity.
- **Accept when:** Each bug has repro, fix SHA and retest result; preserve rollback and player saves.

### B10 | Pass release-candidate entry
- **Depends:** B09
- **Owner:** Producer and QA
- **Deliverable:** Freeze feature scope and close qualifying technical, art, rights and accessibility issues.
- **Accept when:** Review against release checklist. Record sign-off and keep cosmetic wishlist off the critical path.

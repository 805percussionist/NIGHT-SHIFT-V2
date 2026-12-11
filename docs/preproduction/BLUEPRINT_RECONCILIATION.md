# NIGHT SHIFT V2 | Blueprint reconciliation

Status: preproduction, no playability claimed. Applies only to this independent repository.

## Authority and conflicts

| Item | Controlling direction | Consequence |
|---|---|---|
| Project boundary | Owner's clean-slate NIGHT SHIFT V2 decision | No NIGHTFALL or Dead Shift code, branches, packages or saves imported. Vetted artwork may be shared separately. |
| Production | Latest two-game master commission plus owner's execution direction | Budget is zero new charges. Work in blueprint order and distinguish outputs from release evidence. |
| Gameplay | Blueprint v1.1 systems and owner's V2 direction | Offline-first native 3D automated tower defense; landscape Android, Godot 4.5.1. |
| Campaign length | Latest direction supersedes old fixed 50-wave target | No hard wave limit. Ten-wave slice is an acceptance sample, not an end state. Enemy/concurrency caps remain independent. |
| Assets | Existing approved assets first, source/rights checked | No new generated art for this batch. A public source repo must not expose private archive contents or standalone proprietary kit files. |
| UI | HUD developed separately; preserve cinematic battlefield focus | Specify live signals and interaction guarantees, not an approved visual skin or old HUD migration. |
| Monetization | Deferred | No upsells, paid RNG, infrastructure, mandatory network, or ads in the slice. |

## Gate order

0. **Baseline:** verified V2 repository, reviewed source decisions, reference inventory, a documented build/test workflow. The engine shell itself is pending.
1. **Art proof:** a meter-scale homestead, one representative enemy and one turret rendered together in a native 3D scene, with recognizable scale/silhouette and clear path.
2. **Core proof:** prepare, preview, confirm, deploy, auto-combat, reward and repair; three turret roles and three enemy profiles; checkpoint resume. Confirm two different strategies with recorded inputs.
3. **Vertical slice:** one map, ten representative waves, five eligible roles including electrical/ordnance, one distinct boss, two viable builds, signed installable test package and physical-device evidence.
4. **Alpha → RC:** content expansion, progression, camera/audio/accessibility, device budgets and release gates. Don't skip upstream checks.

## Baseline truth

The initial five commits describe production, core loop, architecture and tests; they do not contain a Godot project. The build/visual gate is still open. This document records derived requirements without republishing the private commission, visual reference library, or historical working notes.

## Approved environmental development direction (2026-12-11)

The village is a persistent, evolving survivor-built Japanese mountain community, not a static map. Preserve the river, terrain, routes, camera continuity and saves. Broad visual stages: survival, establishment, prosperity, civilization; these are not level caps. Buildings, roads, defenses, gardens and infrastructure evolve independently through modular meshes, materials, attachments, damage and repair states. Small upgrades include flowers, wind chimes, laundry, ornaments, occupied windows and resident activity. Environmental Development branches: Terrain, Nature, Atmosphere, Architecture, Lighting, Community. Unlock contextual dust kickup, footprints, gravel displacement, mud splashes, ripples, waterfall mist, wind-reactive vegetation, petals, fireflies, smoke, sparks, runoff and other world effects as relevant upgrades are built. Baseline visuals must already be attractive; graphics quality settings remain independent of progression, with mobile particle/LOD budgets and graceful fallback. Original monochrome psychological-horror inkwork, ambiguous spirals and organic motifs appear subtly on posters, murals, carvings and collectible decor; no copied artwork. Keep inhabited areas welcoming and outskirts unsettling. Use stable asset IDs and persistent upgrade states; no gameplay stat changes from cosmetic variants unless separately specified. Concept art is not runtime proof. Zero new spending.

## Living Ink — approved atmospheric interface direction (2026-12-11)
Original finely crosshatched Japanese psychological-horror ink clouds and mist animate along the HUD and screen perimeter, responding to authoritative world weather, time of day and siege state. Use layered transparent artwork, slow parallax, shader-driven movement and crossfades; extend motifs to menus and transitions. Clear morning, sunset, rain, storm, fog, snow and night variants; danger accents remain subordinate to gameplay signals. Keep central battlefield, text, touch targets and accessibility unobstructed; decorative layers ignore input. Independent intensity/off and reduced-motion settings, scalable mobile overdraw budget, no expensive video dependency. First proof: two weather states and smooth transition in native Godot, with touch, readability and frame-time checks. Concept job 63aaed32-c861-4fc1-8951-15f840a1e990 submitted; art intake and runtime proof pending. No copied artwork or new charges. Do not advance existing slice gate on concept art alone.

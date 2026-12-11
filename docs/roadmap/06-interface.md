# HUD, tutorial & between-wave menus

These packets are execution instructions and acceptance checks, not a claim of completion.

### U01 | Define UI's typed read model
- **Depends:** C01,F06
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Expose phase, wave, inbound/active, credits, quote, vitality, report and named actions.
- **Accept when:** Screens cannot mutate state directly; test signal/command mapping.

### U02 | Build a sparse combat HUD
- **Depends:** U01,W03
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Place bottom-centered objective status and edge readouts with clear tactical center.
- **Accept when:** Verify no covered primary route or pad at landscape safe-area sizes.

### U03 | Build compact pad controls
- **Depends:** C02,U02
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Make pad selection, role preview, affordability and a deliberate confirm legible at phone scale.
- **Accept when:** Fitting never double-charges; cancel and stale quote behavior match the state contract.

### U04 | Design the first-play flow
- **Depends:** U02,U03,C07
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Teach build and deploy with short contextual cues; no tutorial lock on an experienced player.
- **Accept when:** A first player can place and start unaided, and a returning player can skip prompts.

### U05 | Build the after-action flow
- **Depends:** C07,U01
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Show earned/spent, damage, breached/inbound context and next options in the report.
- **Accept when:** Report can be reopened and does not start the next wave; confirm/start remains explicit.

### U06 | Add upgrade and economy explanations
- **Depends:** C06,U03,U05
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Show before/after cost, payoff and lock reason; identify income source.
- **Accept when:** Actual affordability and debits match preview; no placeholders or stray debug numbers in release view.

### U07 | Add active wave threat cues
- **Depends:** C03,W06,U02
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Surface approaching and on-field counts and readable last targets.
- **Accept when:** Wave completion cannot look stalled because remaining queued enemies are visible in the HUD.

### U08 | Implement settings and accessibility basics
- **Depends:** U02,U05
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Provide HUD scale, reduced flashes and audio categories, and visible focus/shape cues.
- **Accept when:** Controls remain reachable at supported scaling; text contrast and touch targets are reviewed.

### U09 | Test pause, defeat and continue flows
- **Depends:** C08,U04,U05,U08
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Cover lifecycle transitions and touch actions with correct saves and focus.
- **Accept when:** Defeat cannot overwrite safe checkpoint; no hidden input through menus or pause.

### U10 | Approve HUD in tactical and cinematic views
- **Depends:** W05,U07,U09
- **Owner:** UI designer and gameplay engineer
- **Deliverable:** Capture both camera views, HUD restored, compact controls and cold start flow.
- **Accept when:** Compare same revision at phone size; visual and input gates are distinct from mockups.

## Living Ink — approved atmospheric interface direction (2026-12-11)
Original finely crosshatched Japanese psychological-horror ink clouds and mist animate along the HUD and screen perimeter, responding to authoritative world weather, time of day and siege state. Use layered transparent artwork, slow parallax, shader-driven movement and crossfades; extend motifs to menus and transitions. Clear morning, sunset, rain, storm, fog, snow and night variants; danger accents remain subordinate to gameplay signals. Keep central battlefield, text, touch targets and accessibility unobstructed; decorative layers ignore input. Independent intensity/off and reduced-motion settings, scalable mobile overdraw budget, no expensive video dependency. First proof: two weather states and smooth transition in native Godot, with touch, readability and frame-time checks. Concept job 63aaed32-c861-4fc1-8951-15f840a1e990 submitted; art intake and runtime proof pending. No copied artwork or new charges. Do not advance existing slice gate on concept art alone.

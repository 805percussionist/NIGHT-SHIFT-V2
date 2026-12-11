# Waves, economy & replayability

These packets are execution instructions and acceptance checks, not a claim of completion.

### P01 | Measure the first two waves
- **Depends:** C10
- **Owner:** Balance engineer
- **Deliverable:** Record time to contact, gaps, kill count, net income and house damage for fixed starting loadouts.
- **Accept when:** Metrics have units and repeatable conditions; no runaway empty combat or forced damage in the intended opening.

### P02 | Introduce the runner and armor profiles
- **Depends:** C04,P01
- **Owner:** Balance engineer
- **Deliverable:** Stage new threats with distinct speed, resistance and readable silhouettes.
- **Accept when:** Each profile changes defense choice and has valid counterplay without needing stronger graphics.

### P03 | Design first reinforcement budgets
- **Depends:** P01,P02
- **Owner:** Balance engineer
- **Deliverable:** Model spaced packs, status clarity and time spent threatening home at higher pressure.
- **Accept when:** Budget changes pacing without overflow or hiding queued counts from the player.

### P04 | Introduce an Electrical tower role
- **Depends:** C06,P02
- **Owner:** Balance engineer
- **Deliverable:** Add one placement-dependent ability with a readable interaction, not just a DPS multiplier.
- **Accept when:** A scripted fixture shows when the interaction does and does not trigger and gives clear feedback.

### P05 | Introduce an Ordnance role
- **Depends:** C06,P02
- **Owner:** Balance engineer
- **Deliverable:** Add clear area effect timing and coverage tied to enemy shape.
- **Accept when:** Players can differentiate area role from rapid hits; visual effects do not obscure danger cues.

### P06 | Build a readable milestone boss
- **Depends:** P02,P03
- **Owner:** Balance engineer
- **Deliverable:** Give it one signaled ability and a usable counter, without putting magic on normal infected.
- **Accept when:** Cue precedes attack; timed alternative avoids or mitigates it, and the report accounts for the result.

### P07 | Model long-run scaling
- **Depends:** P03,P04,P05,P06
- **Owner:** Balance engineer
- **Deliverable:** Scale enemy mixes, economics and tier milestones beyond the slice with bounded live counts.
- **Accept when:** Sample milestone fixtures differ in meaningful threats and rewards; no hard wave cap or flat repeated plateau.

### P08 | Add restoration progression
- **Depends:** C08,P01
- **Owner:** Balance engineer
- **Deliverable:** Gate practical home improvements by quests and visible conditions, with useful changes, not hidden costs. Prove one line of the [camp-to-city growth direction](../preproduction/SETTLEMENT_GROWTH_DIRECTION.md).
- **Accept when:** One improvement affects an actual play decision and persists with a compatible save.

### P09 | Add replayable challenges and research hooks
- **Depends:** P07,P08
- **Owner:** Balance engineer
- **Deliverable:** Validate one opt-in challenge with distinct reward and progress; no compulsive grind or paid RNG.
- **Accept when:** Challenge is clear before starting, skippable and cannot block ordinary progression.

### P10 | Review balance for the ten-wave slice
- **Depends:** P04,P05,P06,P08,P09
- **Owner:** Balance engineer
- **Deliverable:** Run the selected ten-wave sample across at least two viable strategies.
- **Accept when:** Record timings/rewards/weak cases; sign-off is on the sample, not an artificial 10- or 50-wave end.

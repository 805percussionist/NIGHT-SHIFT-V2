# Authoritative gameplay core

These packets are execution instructions and acceptance checks, not a claim of completion.

### C01 | Implement phase and tick controller
- **Depends:** F05,F06
- **Owner:** Gameplay engineer
- **Deliverable:** Drive PREP, DEFENDING, REPORT and DEFEAT through bounded fixed ticks; freeze simulation while paused.
- **Accept when:** Transitions and pause/resume are deterministic under a seeded test run.

### C02 | Implement quote and placement transaction
- **Depends:** C01,W01
- **Owner:** Gameplay engineer
- **Deliverable:** Preview pad, price and role. Confirm debits once after validation; decline is free.
- **Accept when:** Invalid pad, insufficient funds, stale quote and duplicate confirm cannot debit or occupy a pad.

### C03 | Implement seeded encounters
- **Depends:** C01,W06
- **Owner:** Gameplay engineer
- **Deliverable:** Spawn finite per-wave queues with explicit active and inbound counts.
- **Accept when:** Same seed/version yields same order; concurrency cap delays a spawn instead of dropping it.

### C04 | Implement native enemy motion and breaches
- **Depends:** C03,W01
- **Owner:** Gameplay engineer
- **Deliverable:** Move actors through shared lane points toward gate and objective; handle contact, death and defeat.
- **Accept when:** Movement is native XZ; a support model cannot alter route or health. No surviving enemy silently blocks resolution.

### C05 | Implement targeting and cooldowns
- **Depends:** C01,C04
- **Owner:** Gameplay engineer
- **Deliverable:** Pick reachable targets by threat to home with stable tie-break; tick cooldown once.
- **Accept when:** No target outside range or behind invalid blocker; multiple same-tick deaths cannot be counted twice.

### C06 | Implement Ballistic, Precision and Frost
- **Depends:** C02,C05
- **Owner:** Gameplay engineer
- **Deliverable:** Give each tower a distinct combat role and understandable tier progression.
- **Accept when:** Seeded tests demonstrate rapid hits, armor counterplay and slows without hidden tier downgrades.

### C07 | Implement kill, clear, spend and repair ledger
- **Depends:** C02,C04,C06
- **Owner:** Gameplay engineer
- **Deliverable:** Track spend, repair, earned, breached and resolved. Only valid clear grants payout.
- **Accept when:** Repeated ticks after clear produce one report and one payout; loss cannot overwrite a healthy checkpoint.

### C08 | Implement versioned local save and restore
- **Depends:** C01,C07
- **Owner:** Gameplay engineer
- **Deliverable:** Persist validated prep state, atomic replacement when supported and backup recovery.
- **Accept when:** Reject corrupt/future schemas cleanly; preserve last good checkpoint and stable slot IDs.

### C09 | Test two genuinely different openings
- **Depends:** C06,C07,C08
- **Owner:** Gameplay engineer
- **Deliverable:** Run two viable build choices through the first proof waves; record commands and outcomes.
- **Accept when:** No forced repetition; one path can recover from a suboptimal spend. Distinguish coverage from tuning.

### C10 | Accept the core proof
- **Depends:** C08,C09,W10
- **Owner:** Gameplay engineer
- **Deliverable:** Run native world, build, deploy, report and reload at exact revision.
- **Accept when:** QA independently repeats the sequence; no release or device readiness implied.

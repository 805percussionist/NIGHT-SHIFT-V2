# Foundation & preproduction

These packets are execution instructions and acceptance checks, not a claim of completion.

### F01 | Verify the independent repository
- **Depends:** -
- **Owner:** Producer
- **Deliverable:** Record V2 repo, branch, baseline SHA, visibility and exclusions.
- **Accept when:** V2 exists independently; NIGHTFALL and Day Shift branches are not used as write targets.

### F02 | Reconcile approved requirements
- **Depends:** F01
- **Owner:** Producer
- **Deliverable:** Publish source hierarchy and decisions on the wave cap, engine, genre, art sourcing and budget.
- **Accept when:** Every superseded requirement is explicit; later drafts cannot quietly reintroduce a fixed campaign cap.

### F03 | Lock the first proof and playable slice
- **Depends:** F02
- **Owner:** Producer
- **Deliverable:** Write the player loop, first-lane boundaries, temporary geometry rules and measurable exit gates.
- **Accept when:** One representative approach has known meter-scale coordinates and a preparation-to-report flow; proof is not called a release.

### F04 | Inventory candidate source assets
- **Depends:** F02,F03
- **Owner:** Producer
- **Deliverable:** Record a turret, infected rig, architecture and HUD candidates by origin and license.
- **Accept when:** Know which files can be public, which may only be integrated, and which are held pending rights. No art assets are published by this packet.

### F05 | Bootstrap a clean Godot project
- **Depends:** F03
- **Owner:** Producer
- **Deliverable:** Create native Godot 4.5.1 landscape project and scene, ignore secrets/generated imports, record repeatable commands.
- **Accept when:** Clean checkout opens a real Node3D scene with a Camera3D and passes an automated boot; no legacy code or remote service.

### F06 | Specify run-state and transaction rules
- **Depends:** F03
- **Owner:** Producer
- **Deliverable:** Document phase, quote, reward, save and camera ownership and failure modes.
- **Accept when:** A testable contract distinguishes UI from authoritative state and rejects duplicate charges and rewards.

### F07 | Write the provisional balance model
- **Depends:** F03,F06
- **Owner:** Producer
- **Deliverable:** Make a small offline calculator for wave count, burst, cost, rewards and representative build options.
- **Accept when:** Inputs, units and seeds are named; at least two openings can be compared. Outputs are hypotheses, not phone results.

### F08 | Choose a device test matrix
- **Depends:** F03
- **Owner:** Producer
- **Deliverable:** Record actual low/mid/high test devices when available, build variant and target settings.
- **Accept when:** A device row cannot be marked tested without model, build SHA, player actions and results.

### F09 | Make a production risk register
- **Depends:** F04,F06
- **Owner:** Producer
- **Deliverable:** Rank art rights, camera, toolchain/export, data loss and performance risks with owners and mitigation gates.
- **Accept when:** Each risk points to an owner, next check and explicit fallback; deadline does not override a gate.

### F10 | Review preproduction exit
- **Depends:** F04,F05,F06,F07,F08,F09
- **Owner:** Producer
- **Deliverable:** Review written decisions, installability plan and runnable baseline.
- **Accept when:** Proceed only with known owners and evidence; unfinished risks stay on the tracker.

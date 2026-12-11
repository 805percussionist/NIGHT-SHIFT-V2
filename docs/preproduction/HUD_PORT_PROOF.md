# U01 | HUD read and command boundary

`scripts/hud_port.gd` is a reusable Node interface, not a visual HUD. The authoritative scene publishes a typed snapshot. Screens read independent copies and listen for `display_changed(revision)`; receiving or mutating a copy cannot change the published state. Named UI intents emit commands; only the future game-system owner can accept a purchase or start a wave. The snapshot includes phase, wave, queued and active enemies, credits, objective integrity, threat summary, selection, current camera, quote, report and result.

Confirm includes both pad ID and observed quote revision. Payload validation rejects missing or unknown commands; authoritative validation of funds, price, phase and occupancy still belongs to C02. No current Godot scene automatically attaches the port and no HUD art or legacy gameplay is imported.

Run `godot --headless --path . --script tests/test_hud_port.gd`. It proves isolation of both producer and consumer copies (including quote/report), notification count, payload guards, and that UI intent cannot debit credits.

For the later mounted HUD, use the [Godot 4.5 multiple-resolution example](https://docs.godotengine.org/en/4.5/tutorials/rendering/multiple_resolutions.html) as a reference for responsive anchors, not as a drop-in HUD. The official [Godot demo repository](https://github.com/godotengine/godot-demo-projects) declares MIT for its demos; pin a Godot-4.5-compatible revision, preserve notices, and audit the precise files and any third-party art before copying. No external source code was copied for U01.

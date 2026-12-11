# C06 | Three tower roles in the live build menu

The build picker offers Repeater (60 credits), Precision (85), and Frost (65). Precision fires slower at long range and retains its damage against brute armor. Frost can slow movement to 62% for a measured duration; repeated hits refresh its duration instead of stacking slower movement. Repeater retains its original quick baseline, and the first three waves remain reachable with that original choice.

All three use the same pad, price preview, and atomic confirm controls. Their two upgrades increase damage and range and shorten fire intervals; Frost also gains duration. The screen uses native placeholder controls and adapts the existing V2 visual-slot and tier geometry. No external art or generated visual assets were added.

Godot 4.5.1 `tests/test_tower_roles_world.gd` selects both new roles through the real picker, verifies both debits, drops an armored fixture on the native path, and checks simultaneous Precision penetration, Frost chip damage, reduced movement and distinct cooldowns. It also checks all three tier tracks for positive stat progression. Three-wave play, defeat, and existing repeater upgrades still pass.

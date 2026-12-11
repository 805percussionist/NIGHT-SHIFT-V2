# Native crowd resource reuse and Android preflight

Fallback enemy geometry and material are now shared per visual kind. Each actor still owns its node, transform, request ID, health and path state. Custom mesh/material overrides are assigned to the individual instance. The shared handles must not be mutated to recolor one actor.

In Godot 4.5.1 a 96-enemy fixture allocated 96 meshes and 96 materials before this change and one of each afterward. The mounted North Lane crowd and the three-front playthrough still pass. This verifies resource reuse, not draw-call reduction, frame-rate targets, or physical Android performance.

The Android tooling preflight found the Godot 4.5.1 Android template, Java and Android SDK 35. The template metadata has a minimum API of 24, target API 35 and the ARM64 library. Those are toolchain facts, not an Android export, installation, or APK qualification. User-specific signing material is not stored in the V2 repository. See the Q06/Q07 release packets for the exact package checks.

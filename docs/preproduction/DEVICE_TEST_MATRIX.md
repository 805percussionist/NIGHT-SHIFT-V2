# F08 | Android device test matrix

The internal package is a later Q07 deliverable. The [machine-readable matrix](device_matrix.json) gives QA low, mid and high physical-device tiers plus the concrete actions for Q08. **All three are untested.** No handset model, install, APK, signature or on-device measurements are claimed at F08.

Use Godot 4.5.1, landscape GL Compatibility, a verified ARM64 internal build, the agreed test wave and an offline launch. Check clean install, camera/HUD fit at the actual aspect ratio and safe area, purchase confirmation, a wave through recap, audio focus, resume, and ten minutes of representative combat. Capture frame time (median/p95 and long spikes), observation duration, thermal change, any degradation, and exact repro for failures. The working targets are stable 30 fps for low/mid and an optional 60 fps stretch for high; these are test targets, not minimum device support claims. At a later gate, adjust the effect quality in response to measured performance, not by concealing an unreadable lane or replacing 3D geometry.

Run `python3 tools/device_matrix_check.py`. A passed/failed row needs the model, OS build, full game revision, actions actually performed, date, result and thermal evidence. A pass needs measured frame timing. An early failure can record why timing was not obtained. Desktop, emulators and unsigned builds do not satisfy Q08.

# Testing report — AKAI 0.1.0

## Environment

- Authoring filesystem: Linux container
- Godot executable: not installed / not found
- Android SDK: not installed / not found
- Physical Android device: unavailable

## Checks performed

- [x] Project directory and required source/config/workflow files created.
- [x] Main scene references the game controller script.
- [x] Resource paths in the authored scene and preload statements use the repository's `res://` structure.
- [x] Debug workflow includes headless editor import, Android export, APK non-empty verification and artifact upload.
- [x] Release workflow includes signing-secret inputs and APK/AAB artifact upload steps.
- [ ] Godot headless import and GDScript parse (requires Godot 4.3.0).
- [ ] Runtime menu and gameplay smoke test.
- [ ] Android export and APK installation.
- [ ] Persian shaping / RTL verification on device.
- [ ] Japanese font fallback verification on device.
- [ ] Touch multi-input behavior on physical Android hardware.
- [ ] Performance profiling on a mid-range Android device.

## Known limitations

1. No actual APK was generated in the authoring environment.
2. The current environment is procedurally drawn and intentionally compact; it is not a final hand-painted asset library.
3. Character animation is represented by procedural pose drawing, not a complete multi-directional sprite animation atlas.
4. Horse travel is a functional state/movement toggle with a drawn horse, not a finished skeletal animation system.
5. Combat is a minimal non-graphic action feedback mechanic, not a complete enemy AI/combat encounter.
6. World map and character selection are functional UI screens with limited content; region unlock logic and multiple playable characters are not complete.
7. Three languages are present in the localization table. Full-screen RTL flow, font embedding and glyph QA remain to be completed.
8. Audio settings are persisted, but no music or sound assets are bundled in this milestone.
9. Low/Medium/High graphics selection is persisted but does not yet change renderer settings.
10. Release signing is configured in CI using repository secrets, but the workflow has not been run with a real keystore; a store release should not be considered verified until signature validation and device testing are completed.
11. CI has not yet been executed. GitHub Actions is the intended first environment for engine/import/export validation.

## Acceptance recommendation

Treat this delivery as an editable vertical-slice foundation. Before calling it a finished Android game, run the debug workflow, fix any Godot import/export errors, test the APK on at least one Android 9+ ARM64 device, and complete the outstanding items above.

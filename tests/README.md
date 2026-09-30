# Tests

The suite protects player-facing behavior according to `docs/CONTRACTS.md`. Prefer
traversal, interaction and world-coherence assertions over incidental node counts or
private implementation shape. Existing brittle assertions may be migrated gradually;
do not rewrite the whole suite at once.

Use the bundled Godot 4.7.1 executable in `.tools/godot/`, or an equivalent installed build.

| Test | Coverage |
| :--- | :--- |
| `unit/test_progression.gd` | Monotonic, clamped proximity. |
| `unit/test_resource_catalog.gd` | One-load resource and mesh caching. |
| `unit/test_horror_direction.gd` | Continuous bow, rigid crown proportions and minimum distance from observer. |
| `unit/test_atmosphere.gd` | Nine-second opening, bounded night pulse and immediate rain. |
| `integration/smoke_test.gd` | Real scene, grounded player, live fracture geometry, resource batching, rain, trees and audio limiter. |
| `integration/collision_sequence_test.gd` | Ten road samples and a centreline traversal to z=130. |
| `integration/coastal_walk_test.gd` | Real controller input through the shore access in both directions, then approach/retreat at the fracture; graphical runs capture seven walking-height views. |
| `integration/time_sequence_test.gd` | 22 seconds of actual startup: continuous rain, light-to-dark transition and the first siren; optional screenshots. |
| `integration/atmosphere_acceptance.gd` | Twenty lip floor positions, sixteen shoulder rays, deep shaft, offshore ocean extent, controller fall/reset and rain playback. Graphical runs verify beam attachment/scanning and capture standing-height views. |
| `integration/descent_walk_test.gd` | Actual controller traversal down the 112-metre gallery and back up, with support checks and optional depth captures. |
| `integration/refinement_visual_test.gd` | Indicator on/off states, car alarm entry/stop/rearming and optional forest, shore and gallery captures. |
| `integration/swim_exploration_test.gd` | Actual input from road to green signal, boat/amber signal and back; duplicate prevention, water clearance, current and howl reset. |
| `integration/scene_coherence_test.gd` | Paired rain timing/positions, boat flotation, attached car lights, sheltered galleries, beam attachment and thirteen graphical captures. |
| `integration/audio_mix_test.gd` | Records the actual rain/surf/siren/water/pickup mix; verifies peak, water gain cap and exit stop. |
| `integration/horror_visual_test.gd` | Fog banks, rear road coverage, relic silhouettes, both vehicle ends, synchronized storm/bow, stairs, rust, basin and shaft scale. |
| `integration/horror_audio_test.gd` | Six surface banks/no immediate repeats, real 60-second swimming across the 49-second audio loop, gain cap, exit, chasm, footsteps and both pickups; records an 84-second mix. |

Run the static validator first. It also validates the machine-readable world-design
topology and clean-clone repository structure:

```powershell
python tools/qa/validate_project.py
```

Run each ordinary test with this pattern:

```powershell
godot.exe --headless --audio-driver Dummy --path . -s tests/unit/test_horror_direction.gd
```

Graphical and audio acceptance:

```powershell
godot.exe --path . --audio-driver Dummy -s tests/integration/atmosphere_acceptance.gd
godot.exe --headless --audio-driver Dummy --path . -s tests/integration/audio_mix_test.gd
godot.exe --path . --fullscreen --resolution 1920x1080 -- --performance-test --capture-day --capture-rain-gust
godot.exe --path . -- --performance-test --capture-abyss-lip
godot.exe --path . -- --performance-test --capture-lighthouse-watch
godot.exe --path . -- --performance-test --capture-descent
```

Generated images and the headphone review mix are written under `artifacts/qa/`. Graphical modes need a real renderer. The audio test records through the mixer even with the Dummy output driver; measured sample peaks are not a substitute for listening on the intended headphones.

Performance uses wall-clock timing, 240 warmup frames and 1,440 measured frames. It reports the internal and display resolutions, the 144 fps target, and fails if the 95th-percentile frame time exceeds 16.67 ms. Use separate runs for benchmarks to avoid contention from other QA processes.

Run `descent_walk_test.gd -- --lane=1.1` and `-- --lane=-1.1` as well as its default centre lane. These exercise both exposed and wall-side traversal through the entrance turn, flights, landings and return. The fall acceptance test now uses an exposed rim segment west of the guarded entrance.

A Windows certificate-store error can occur in the restricted test environment. Final capture shutdown should not report resource leaks or freed-lambda errors.

For deterministic controller checks, add `--fixed-fps 60`. Omit that switch for sound recordings and performance measurements. Use an absolute `--log-file` inside `artifacts/qa/` when the user data directory is restricted. MultiMesh instance-buffer readback is checked in graphical coherence runs because the headless Dummy renderer does not retain those buffers.

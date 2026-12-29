# Tests

R1 focused closure: `test_lighthouse_precision.gd` compares all default mesh
arrays and all 2,525 authored poses against `5e5f032`, and checks strict optical
attachment plus default/seven independent-control ring joins. Use
`tools/qa/r1_closure.py` with a fresh run name; it prepares the historical scripts
in isolated evidence without editing them. `road_profile.gd` observes the existing
performance flags and reports CPU/GPU indicators; run graphically, serially,
without fixed FPS. See `docs/R1_FOCUSED_REPAIR_2026_10_11.md` for actual results
and the distinction between 60 fps minimum and 144 fps nonblocking stretch debt.

Use `docs/CONTRACTS.md` for player-facing acceptance and `docs/ROADMAP.md` for the current phase gate. Prefer traversal, coherence and fresh renderer/audio evidence over incidental node counts or private implementation shape.

Use the bundled Godot 4.7.1 executable in `.tools/godot/`, or an equivalent installed build.
Verify `--version` before use. The R0 baseline explicitly selects `Jolt Physics`
with Compatibility, 60 physics ticks/second, interpolation off and physics on the
main thread. `unit/test_runtime_baseline.gd` checks the version, configured backend
and actual direct-space implementation. Run it before the ordinary unit/smoke tests.
The controlled migration and clean-checkout evidence are in
`docs/R0_EXECUTION_2026_09_30.md`; they do not establish visual or audio acceptance.

Current bounded R1 silhouette gate: prepare with
`python tools/qa/r1_taper_evidence.py prepare --silhouette`, then run
`unit/test_lighthouse_heavy_taper.gd`. See `../docs/R1_HEAVY_TAPER_2026_10_11.md`.
The older `test_lighthouse_taper.gd` preserves the seam-only candidate's historical
radius contract and is superseded for this new silhouette; its recorded results
apply only to that earlier revision. Do not run exhaustive R1 QA before visual review.

| Test | Coverage |
| :--- | :--- |
| `unit/test_progression.gd` | Monotonic, clamped proximity. |
| `unit/test_resource_catalog.gd` | One-load resource and mesh caching. |
| `unit/test_horror_direction.gd` | 2,525 rigid poses, optical alignment, independent dimensions, 22-degree joint limits, foundation/nonlocal body/room clearance and whole-foundation envelope and nonfoundation height clearance. |
| `unit/test_atmosphere.gd` | Nine-second opening, bounded night pulse and immediate rain. |
| `integration/lighthouse_r1_render_test.gd` | Nine revised R1 review captures and 24 CPU triangle raster / actual GPU silhouette comparisons, including the beam. Requires Compatibility renderer. |
| `integration/smoke_test.gd` | Real scene, grounded player, live fracture geometry, resource batching, rain, trees and audio limiter. |
| `integration/mouse_focus_test.gd` | Native window focus loss, background capture rejection, focus return, minimize, close and ordinary play recapture. Scripted/QA launches leave the OS cursor free. Run graphically, without fixed FPS. |
| `integration/collision_sequence_test.gd` | Ten road samples and a centreline traversal to z=130. |
| `integration/coastal_walk_test.gd` | Real controller input through the shore access in both directions, then approach/retreat at the fracture; graphical runs capture seven walking-height views. |
| `integration/time_sequence_test.gd` | 22 seconds of actual startup: continuous rain, light-to-dark transition and the first siren; optional screenshots. |
| `integration/atmosphere_acceptance.gd` | Twenty lip floor positions, sixteen shoulder rays, deep shaft, offshore ocean extent, controller fall/reset and rain playback. Graphical runs verify beam attachment/scanning and capture standing-height views. |
| `integration/descent_walk_test.gd` | Actual controller traversal down the 112-metre gallery and back up, with support checks and optional depth captures. |
| `integration/refinement_visual_test.gd` | Indicator on/off states, car alarm entry/stop/rearming and optional forest, shore and gallery captures. |
| `integration/swim_exploration_test.gd` | Actual input from road to green signal, boat/amber signal and back; duplicate prevention, water clearance, current and howl reset. |
| `integration/scene_coherence_test.gd` | Paired rain timing/positions, boat flotation, attached car lights, sheltered galleries, beam attachment and thirteen graphical captures. |
| `integration/audio_mix_test.gd` | Records the actual rain/surf/siren/water/pickup mix; verifies peak, all four resumed source tails, natural completion and separate score/environment stems. |
| `integration/horror_visual_test.gd` | Fog banks, rear road coverage, relic silhouettes, both vehicle ends, synchronized storm/bow, stairs, rust, basin and shaft scale. |
| `integration/horror_audio_test.gd` | Six surface banks/no immediate repeats, real 60-second swimming through a full piece and repeat gap, bounded gain, exit context, chasm, footsteps and both pickups; records an 84-second mix. |

Run the static validator first:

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

The September refinement adds `integration/red_sea_test.gd` for real input down
the swim ramp and back, wave clearance, absence of ocean current, chasm-fall
interception and physical R reset during recovery. `attention_tracking_test.gd`
uses real sprint/strafe input and measures moving-camera beam alignment; graphical
runs also save five bow states. `audio_mix_test.gd` takes about 200 seconds of real
time and saves both `coastal-mix.wav` and `score-isolated.wav`, plus score events.
Natural completion and sampled playback position establish full-tail delivery;
render frame time is not the audio clock. Do not accelerate audio QA with fixed FPS.

`score_transitions_test.gd` separately exercises boundary chatter, latest-context
selection, the repeat cooldown and explicit reset. Its simulated finished
callbacks test scheduling only; the real-time mix test establishes full playback.

After recording, run `python tools/qa/verify_score_recording.py` with a Python
that has NumPy (the desktop bundled runtime does). This checks the isolated
recording against all four original WAVs, including later passages, measures
resampler drift and gain, and verifies master headroom. The latest completed
refinement evidence is summarized in `docs/REFINEMENT_QA_2026_09_29.md`.

The second refinement changes the swimming contract: surface tests hold Space;
`dive_relic_test.gd` separately requires sinking on release, resurfacing in both
waters, a landed jump, real E collection of the third item and a single response.
`second_visual_test.gd` requires a graphical renderer and captures fourteen views.
`score_transitions_test.gd` now checks real crossfade/resume playheads and the
six-second Counterweight entry. Run audio tests without fixed FPS.
`verify_score_recording.py` matches eight recorded source segments and their late
passages, and measures the score against the environment during active passages.

`forest_witness_test.gd` checks ordinary road gaze, deliberate nearby observation,
out-of-view withdrawal and no repeat. `fullscreen_launch_test.gd` is run through
the BAT to assert actual fullscreen mode, live camera and all three items.

The current polish adds:

- `polish_sequence_test.gd`: 301 dry-route water exclusions, real E release,
  preserved monument, water lift, shake, exactly-once recovery and red aftermath.
  `-- --cancel` injects R during the rise; `-- --look-up` turns the test player's
  view toward the opening for graphical climax captures. Use fixed FPS here.
- `polish_contracts_test.gd`: paired coastal/hill rain at the same weather time,
  ray-tested asphalt, gravel, grass, metal and boat wood, water foley and F8.
- `polish_visual_test.gd`: graphical comparison at 270p/360p, grounded hill
  motion, boat, foam, moon, wreck, crown, embedded fork and final shaft opening.
- `polish_audio_test.gd`: real-time 62-second post-limiter sequence and a separate
  passenger stereo recording with opposite listener headings. No fixed FPS.

Use `--capture-finale` for the full-pressure lighting benchmark. F8 changes detail
live; `--raster=360` selects the higher detail for reproducible capture/benchmark
runs. Results and source references: `docs/POLISH_QA_2026_09_29.md`.

The earlier `verify_polish_audio.py` covers archived 27-second recordings only.
For the current ritual use `tools/qa/verify_refinement_audio.py` as below.

## Coherence acceptance

- `hill_route_test.gd`: actual spawn-to-lookout-and-return input, no jump required,
  witness discovery/withdrawal and graphical route captures.
- `ritual_journey_test.gd`: actual spawn-to-gallery-to-submerged-stairs movement, swimming,
  dry stair return, reachable relic binding, repeated E, 24 m flood, at least
  18 m player lift, rendered crown intrusion, destruction, recovery and aftermath.
  Set `SHORE_R2_OUT` to a fresh output directory. `-- --cancel-at=0.5`, `3.5`,
  `10`, `17.5` exercise the current 18.5-second ritual; physical R must clean
  fragments, particles, voices/buses, HUD/optics and temporary forces.
  `r2_closure_performance.gd` separately benchmarks the live staged climax with
  240 render warmup frames and no fixed FPS; set the same fresh-output variable.
- `refinement_geometry_test.gd`: jump-spam against visible rear rockfall, inland
  face collision, offshore return current and exact grounding of 819 pine roots.
  Root instance readback requires a graphical renderer.
- `polish_audio_test.gd` now records the full 42-second ritual. Run without fixed
  FPS, with `--audio-driver WASAPI` on this Windows machine. The Dummy audio
  driver sleeps after each mix and drifts under DSP load. Both recording tests
  silence physical output with an effect after the Master recorder; the recorded
  production signal is unchanged. They cap rendering at 60 fps.
  `tools/qa/verify_refinement_audio.py` checks the recorded low-frequency bands,
  hush contrast, headroom and listener-relative passenger panning.
- `--capture-aftermath` benchmarks the authored revealed horizon ensemble. Run
  benchmarks separately from other renderer or audio tests.

Approved contract changes are explicit: the shaft now has a visible chamber
floor, the relic has an accessible binding, rain is louder, and the tower is
farther away at fixed body dimensions. Tests retain their physical checks while
using those new destinations and dimensions. Score matching/full-tail checks
remain unchanged; outdoor weather audibility replaces the old requirement for
music to exceed the environment by at least 6 dB.

`motion_capture_test.gd` captures 120 frames per view at 30 fps from the actual
renderer (run with `--fixed-fps 60`): passenger tremor, ocean highlights, maximum
red flood and crown while moving. Output is `artifacts/qa/refinement/motion/`.
It isolates visual motion; it does not replace ordinary-input journey tests.

Historical R1 reports remain in `docs/R1_REVISION_2026_10_01.md` and
`docs/R1_EXTREME_REVIEW_2026_10_01.md`; all three earlier candidates failed human
review. Current evidence is described in `docs/R1_FOURTH_PASS_2026_10_01.md`.

Before `lighthouse_scale_comparison.gd`, run
`python tools/qa/r1_fourth_evidence.py prepare`. It extracts the historical E8/E16
control owner/material from Git checkpoint 4728c775 into ignored evidence paths.
No old images are reused. The harness captures E11/E12/E13/E14 at 1.05/1.10
historical distance and E8/E16 historical controls, with eight fixed cameras and
view-specific FOV fixed across candidates (69 degrees coast, 55 degrees watch). Mask occupancy is diagnostic, not an artistic acceptance test.

The fourth-pass evidence was written to `artifacts/qa/r1-fourth/`:
- `lighthouse_r1_render_test.gd`: 12 playable/diagnostic views and 24 GPU probes.
- `lighthouse_beam_test.gd`: nine outside/inside/opaque-occluder cases.
- `lighthouse_presentation_test.gd`: 27 proportion views, paired acquisition
  frames, and a 40-second controlled production-ritual clock with rising camera.
  Ordinary input is independently verified by `ritual_journey_test.gd`.
- `lighthouse_temporal_test.gd -- --label=fourth --diagnose`: stationary,
  isolated/time-frozen, detail and subpixel motion controls.
- `lighthouse_joint_probe.gd`: identical camera trajectories with normal/near-10
  precision and sockets hidden. Near-10 is a diagnostic, not a gameplay change.

Use the actual Compatibility renderer, without headless, for those captures.
`r1_fourth_evidence.py assemble` uses QA-only Pillow/numpy to build contact sheets,
GIFs and temporal measurements; `seal` records source/evidence hashes and Git HEAD.
These packages require Pillow and NumPy when running optional visual-assembly scripts. The pure-stdlib `prepare`
and `seal` modes do not need them. All outputs remain human-review evidence.
The rig unit additionally checks full upper-spine/neck frame continuity, live body
and crown response through finale, and pose invariance under E11-E14/compression.
The ordinary-input attention test measures gross body/crown motion as well as beam dot.

## R1 fifth-pass focused review

`lighthouse_visual_loop.gd -- --stage=c-final` captures the selected eight states,
including production ritual ages, separate crown/whole masks and gross/optical
metrics. Stages `a` and `b` are small exploratory comparisons using the current
builder; retained draft images are historical iterations, not current goldens.
`lighthouse_motion_test.gd` captures an eight-second acquisition sweep and a
40-second production-clock ritual with paired playable/diagnostic views.
`attention_tracking_test.gd` follows the road over 168 m with ordinary input,
holding acquisition fixed to isolate live gaze; add `-- --finale` for full pressure.
The geometric unit now checks nominal pose invariance under distance as well as
both visual scales, independent applied crown rotation and actual -Z gaze.

Use the bundled Godot console with an absolute workspace `--log-file`. Headless
input tests use `--headless --fixed-fps 60`; graphical harnesses use
`--rendering-method gl_compatibility`. Run benchmarks serially without fixed FPS.
`python tools/qa/r1_fifth_evidence.py assemble` needs the available Pillow/NumPy
runtime; `seal` uses only the standard library and records final HEAD/source hashes.
See `docs/R1_FIFTH_PASS_2026_10_01.md` for executed checks and the human gate.

## R1 sixth-pass recovery

Fourth/fifth reports and captures are historical rejected candidates. Current
render, beam, joint and motion harnesses write to `artifacts/qa/r1-sixth/`.
Run `python tools/qa/r1_sixth_evidence.py prepare`, then the real-renderer
`lighthouse_recovery_test.gd`. It compares six identical playable cameras against
the historical E16 source, including untouched spawn and deep-chasm free look
within the normal pitch limit. `assemble` produces `final-review/review.png` and
the three-pair `key-review.png`; `motion` produces playable GIFs and measurements
after the motion/joint harnesses; `seal` records final HEAD and source/evidence hashes.
Assembly needs the available QA Pillow/NumPy runtime; prepare/seal are stdlib-only.

The rig unit checks rigid geometry, continuity, actual live gaze, reset and scale
independence. Triangle/slab checks exclude the main shaft from the excavation;
an explicit positive check requires the user-authorized crown entry below the rim
at full pressure. The previous universal above-ground guard no longer describes
this authored connected-structure approach. See the sixth-pass report for limits.
Ordinary moving-player attention checks measure actual camera rays and crown
translation as well as orientation. `mouse_focus_test.gd` uses native windows to
verify focus, minimization, close and no background recapture; scripted launches
otherwise leave the pointer visible. Benchmark runs remain serial, without fixed FPS.

## R2 technical closure

`r2_free_look_test.gd` requires a real focused Compatibility window and an absolute
`SHORE_R2_RESULT` JSON path. It dispatches real mouse input at four staged ritual
ages and checks viewport-scaled yaw/pitch response, including angle wrapping.
It is a focused input test, not ordinary journey evidence.
`tools/qa/r2_closure_audit.py` uses the bundled QA NumPy to verify exact producing
Git blobs and retained GPU/optical/audio/skyline records. No production dependency.
The dated closure report records actual commands, outcomes and evidence limitations.

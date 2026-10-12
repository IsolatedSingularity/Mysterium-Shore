# R2 technical closure, 2026-10-12

**PASS to next phase. R3 next-authorized, NOT OPEN.** User explicitly accepts
the revised skyline and complete R2 chamber, water, climax, destruction, audio
presentation and aftermath. No artistic iteration or runtime change in this pass.
Browser coordinator must independently verify the published successor and
coordinate a normal canonical fast-forward before R3 opens.

## Scope and provenance

Deterministic technical closure for C2/C5/C9, covering road, chasm/gallery,
drowned chamber and aftermath. Start: `c9f9ad2b01a884e456ce13c523fce2cce4453a78`.
Canonical: `938ab18311e022e41d515f27e45b22e002ea0081`; initially 23 ahead, zero
behind. Successor: `codex/r2-technical-close`, in the existing sole project root.
Runtime remains the accepted skyline implementation
`9df28eb096932b8dae91e595d79ae633db4bbb34`. Updated journey/polish/benchmark
harness checkpoint: `43d8af7fbfc4f6b2445e80627b515a2a6763309d`.
Final publication HEAD and remote equality are reported in the chat handoff.

The scoped decision is
`visual_baselines/r2-integrated-approved-20261012/decision.json`. It records the
user's acceptance and media hashes without inventing a new clean-capture manifest.
Accepted R1 geometry, gaze/motion, eight sparse proxies and pointwise emergence,
chamber, destruction/audio, 18.5 seconds, 24 m rise, 69-degree FOV and 480x270
remain frozen. No agent subjective listening is claimed.

## Fresh verification

- Ordinary journey PASS in headless Jolt and actual Compatibility: normal spawn,
  road, gallery, submerged stairs, swimming, held-Space dry stair return, descent,
  reachable physical E, ascent, crown intrusion, destruction, recovery and walk.
  No player-position assignment/teleport between journey stages. One interaction
  and one completion at 18.5000000000002 s; repeated E does not duplicate ownership.
  Graphical run: player lift 32.7417 m, water rise 24 m, immersion depth 7.7432 m,
  rendered lantern minimum y -19.96875 m, 33 events, 12 released pieces.
- Physical R cancellation PASS at requested 0.5/3.5/10/17.5 s windows. Observed
  dispatch ages were 0.65/3.65/10.1333/17.6333 s because capture stabilization
  advances physics. Each restores water, fragments, particles, voices/buses,
  HUD/optics and movement, without persistent aftermath or completion.
- Focused graphical mouse-input PASS at four staged ritual ages. Uses captured,
  focused native window and `Input.parse_input_event`; expected rotation derives
  from viewport affine inverse and wrapped yaw. Separate from route evidence.
- Updated polish completion and cancellation PASS. Existing lift assertion now
  runs at the authored water-rise endpoint instead of unreachable frame 1200.
- Real journey timeline captures onset, rise, contact, fracture, transition and
  aftermath. `reviews/r2-technical-close/journey-timeline.png` was inspected;
  original frames and state traces are archived. FOV remains 69 degrees and all
  eight proxies finish revealing. Art acceptance comes from the user.

## Retained evidence, independently audited

`tools/qa/r2_closure_audit.py` compares current clean-filtered Git blobs to their
producing commits. Water/optical sources match `696f2e3` exactly, including GPU
test, shaders, boundary, player, main, weather and project configuration. Reuse
9,600 probes on each face over 15 states, zero failed vertices, original **0.001 m**
tolerance. Dry ocean/red-water controls, undersides and depth optics are retained.
The earlier pre-wave GPU campaign is not used as current proof.

Audio sources/assets match `3509deae4c5cabfaa3006c23b187b77aaa63b2fc`; final ledger
has 33/33 voices started. Published `Master-review.wav` decodes to finite samples,
zero full-scale samples, peak -3.710 dBFS. Fresh reset tests cover cleanup.
Skyline sources match `9df28eb`; seven accepted fixed-view masks retain zero
principal overlap. Principal lighthouse/monolith/beam sources match canonical R1.
The audit JSON includes exact source blobs and evidence hashes.

## Real-clock performance

Serial runs on Godot 4.7.1, OpenGL3 Compatibility, AMD Radeon 860M, Jolt, internal
480x270, fullscreen **1920x1200** (native size overrides requested 1920x1080).
WASAPI supplies the real audio clock. No fixed FPS or competing renderer workload;
240-frame warmup. Climax Master attenuation is post-mix, preserving DSP work.

| Run | Samples | Mean ms | p95 ms | Max ms |
| --- | ---: | ---: | ---: | ---: |
| Climax | 3157 | 5.854 | 8.058 | 21.323 |
| Onset 0-4 s | 529 | 7.535 | 8.935 | 21.323 |
| Rise 4-12 s | 1305 | 6.114 | 7.605 | 11.930 |
| Contact 12-18.6 s | 1323 | 4.925 | 6.190 | 11.446 |
| Aftermath | 1440 | 4.02 | 5.16 | 12.25 |

All measured p95 gates meet the 60-fps requirement. A maximum-frame spike remains
visible; this is not a claim that every frame meets 16.67 ms. The historical
144-fps stretch debt stays nonblocking. No settings or tolerance were relaxed.

## Failures, limits and reproduction

Initial journey harness treated the relic socket as a stair waypoint and failed
dry return. Corrected its approach indices and used the actual nearby interaction
position. Initial crown metric sampled a mathematical centerline instead of the
rendered prism; final graphical run tests actual lantern corners. Initial mouse
expectations omitted viewport scaling/angle wrapping; an intermediate inverse
assumed an orthonormal basis. Affine inverse fixes the harness calculation.
These were test defects, not runtime repairs. Failed logs/results are retained.
Cancellation runs predate the crown metric correction, which does not affect their
reset assertions. Early static validation ran before this report existed and
correctly rejected its missing reference; final validation follows report creation.

Use `.tools/godot/Godot_v4.7.1-stable_win64_console.exe --path .`:

- Journey: `--fixed-fps 60 --audio-driver Dummy --rendering-method gl_compatibility
  --script res://tests/integration/ritual_journey_test.gd`; set unique `SHORE_R2_OUT`.
  Headless variants add `--headless`; cancellations append `-- --cancel-at=0.5`
  (also 3.5, 10, 17.5). See test argument parser for exact supported values.
- Free look: `--audio-driver Dummy --rendering-method gl_compatibility --script
  res://tests/integration/r2_free_look_test.gd`; set absolute `SHORE_R2_RESULT`.
- Climax benchmark: `--fullscreen --resolution 1920x1080 --rendering-method
  gl_compatibility --audio-driver WASAPI --script
  res://tests/integration/r2_closure_performance.gd`; set `SHORE_R2_OUT`.
- Aftermath: `--fullscreen --resolution 1920x1080 --rendering-method gl_compatibility
  --audio-driver WASAPI -- --performance-test --capture-aftermath --capture-night`.

Use bundled QA Python for `tools/qa/r2_closure_audit.py` and
`tools/qa/validate_project.py`. Evidence archive preserves logs, results, images
and failed attempts; `provenance.json` hashes its members and test sources.
Godot viewport transform reference:
https://docs.godotengine.org/en/4.7/classes/class_viewport.html#class-viewport-method-get-final-transform

## Handoff

Gallery architecture, supports, rails and cable coherence transfer explicitly to
R3. Fracture readability, blackened proxy visibility, relic detail, lighthouse
sound and optional artistic refinement remain nonblocking. No mechanical failure
is transferred. User-owned files and historical packets are preserved.

**Browser / coordinator review / SAME CHAT**, then **Codex / Astra Medium /
NEW CHAT** for R3 after independently verified canonical fast-forward. R2 is
closed; R3 is authorized but NOT OPEN and no R3 implementation occurred here.

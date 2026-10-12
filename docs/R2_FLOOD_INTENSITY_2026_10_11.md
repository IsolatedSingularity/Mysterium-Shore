# R2 flood intensity candidate, 2026-10-11

**R2 FLOOD-INTENSITY CANDIDATE / USER VISUAL REVIEW. REVISE current phase.**
This candidate is not eligible for canonical promotion: the unchanged sampled
wall-seal test fails. R0/R1 remain PASS, R2 remains IN_PROGRESS, R3 is not open.

Codex / Astra High requested / NEW CHAT. Actual model selection is not
independently exposed. Continue in the SAME CHAT only after user direction.

Starting commit: `9c3e5b18ea97680ceca56b88c04ecb5fdf44615b` on
`codex/r2-chasm-water-boundary`. Fresh remote canonical was
`938ab18311e022e41d515f27e45b22e002ea0081`, three commits behind, zero ahead.
Created `codex/r2-flood-intensity` exactly at that reviewed commit in the sole
Shore root. No duplicate game directory, reset, force push or canonical edit.

The scoped user decision and bounded card are recorded separately in
[boundary acceptance](R2_BOUNDARY_ACCEPTANCE_2026_10_11.md).

## Implementation

- Red-only six-wave gain: 0.68 -> proposed 1.12 -> final 1.02 (1.50x).
  Basin binds the CPU owner's gain into a shared shader uniform used by both
  surface displacement/normals and displaced boundary solving. Ripple signed
  squares, fixed mesh, wall texture and four-iteration solver remain unchanged.
  Crest sheen is bounded at 1.1 before its fifth power to avoid blown highlights.
- Red-only immersion adds per-channel exponential absorption and restrained
  multiplicative moving suspension to the existing refraction/blur treatment.
  It preserves geometry detail rather than adding an opaque screen overlay.
  Ordinary ocean treatment and the ordered dither block/intensity are unchanged.
- Carrier ramps over 1.762 s from flood onset, then increases toward 6.2 m/s.
  Red-flood swimming can actually reach that cap instead of being clamped back
  to 3 m/s every tick. Acceleration grows from 5.5 toward 9.53 m/s². Surface
  tracking, collision, held swim and ordinary ocean behavior retain their owners.
  Small pressure pitch follows actual vertical speed, with a slow bounded roll;
  existing tremor amplitude is unchanged. No FOV, aiming or camera-position edit.
- Duration 42 -> 37 s; all authored phase/envelope timing uses 37/42.
  Silence/flood onset 4 -> 3.524; lift 12 -> 10.571; overwhelm 31 -> 27.310;
  full 24 m rise 34 -> 29.952; finale/recovery trigger 42 -> 37.
  Lighthouse pressure at equivalent normalized progress is unchanged.
  Existing 42.0013 s climax audio plays at 42/37 pitch/speed, approximately
  37.0012 s. This also raises pitch; subjective listening remains deferred.

The implementation follows Godot 4.7's existing
[screen-reading shader path](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html).
The [advanced postprocessing documentation](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html)
was checked; no new depth-buffer pass, SSR or volumetric fog was introduced.
Immersion depth drives absorption, not reconstructed per-pixel object distance.

## Bounded failure and stop

The first 1.12 bracket failed containment by 2.688 mm at 24 m rise. Its real
renderer stills and runtime capture were retained locally. The sole correction
reduced gain to the requested conservative 1.50x bracket, 1.02. This still fails
the original zero-gap criterion by 1.264 mm at 6 m rise. It is a chord/triangle
seal residual between perimeter vertices, not CPU/GPU disagreement or a NaN.
No tolerance, mesh, seal offset or accepted geometry was altered to obtain PASS.

Further amplitude searches or boundary changes are outside this bounded attempt.
The candidate is supplied for inspection with this mechanical blocker explicit.
Full technical closure and canonical integration must wait.

## Evidence completion

Runtime implementation/capture source: `3c32a24` (full SHA in receipts). Subsequent
changes are evidence packaging, documentation and the supplemental fixed-camera
capture mode. Final branch SHA and fresh remote equality are in the closing chat
receipt. [Exact changed paths](reviews/r2-flood-intensity/files-changed.txt) list
every production, test, documentation and evidence file.

Packet: [contact sheet](reviews/r2-flood-intensity/comparison.png),
[R1 finale pair](reviews/r2-flood-intensity/finale-comparison.png),
[wave motion](reviews/r2-flood-intensity/waves.mp4),
[actual player lift](reviews/r2-flood-intensity/player-lift.mp4),
[surface crossing](reviews/r2-flood-intensity/surface-crossing.mp4),
[complete 37-second ritual plus recovery](reviews/r2-flood-intensity/ritual-complete.mp4).
The packet also includes a lossless animated WebP, native PNGs, full baseline and
candidate manifests, per-frame hashes, commands, source hashes and check logs.

Actual 4.7.1 official `a13da4feb`, Compatibility/OpenGL3, Radeon 860M, Jolt, 480x270.
Twelve fixed pairs have identical numerical camera transforms/FOV. Nine active
ritual views compare equal normalized progress; the 19 s pair deliberately compares
absolute time. Rest uses the idle sentinel rather than a normalized negative age.
Seven views reuse the previous R2 packet's exact transforms. Wave/weather clocks
are explicit; shader TIME is frozen after warmup for stills. Moving evidence uses
actual simulation, exactly four physics ticks between frames (15 fps at 60 Hz).
The relocated interaction is real input; the camera is not translated by a script.
The separate submerged-start sample is declared, not an ordinary-input journey.
The first baseline harness incorrectly used response age zero for idle stills.
Its raw run is retained; all twelve comparison stills were recaptured from the
exact baseline runtime with the corrected idle sentinel in `baseline-stills`.
Reference captures temporarily loaded only this task's changed runtime files from
the reviewed Git blobs, serially in Shore, with exact byte restoration in `finally`.

The inherited main QA finale at feet (60,-98,245) is submerged and too dark to
prove lighthouse preservation. It remains in the packet. A separate pair uses the
existing R1 `after-05-finale` transform verbatim, eye (60,-85.36,245), without
replacing/reframing the dark view. At old age 37 / new age 32.595, the baseline and
candidate R1 view are pixel-identical; both interleaved repeats are identical.

Minimum results:
- Import/parser and real shader execution completed. Environmental `user://`
  cache-directory warnings remain; no shader/parser failure in the final runs.
- GPU PASS: 9,600 production-vertex probes at 0/6/12/18/24 m and clocks 0/6.3/19,
  original 1 mm radius/height tolerance. No NaNs or duplicated rise at these probes.
- Boundary FAIL: 148,825 checks, one failing seal condition. Final solve residual
  <=0.055 mm; sampled overlap spans -1.264 to 138.984 mm. Fixed mesh remains
  25,281 vertices / 49,920 triangles, closed 640-edge perimeter, positive areas.
- Startup PASS: held flotation, released-swim immersion, actual ritual interaction;
  eye clearance 0.505 m. Final runtime preview PASS for its limited assertions:
  recovery trigger at 37.000 simulation seconds, rise exactly 24 m, physical player
  lift 23.347 m, completion exactly once, recovery and repeated cancel/reset clear
  upflow/shake/water/tint/audio and restore active controller at spawn.
- Submerged start resurfaces around 6 s, then meets existing overhead geometry and
  is submerged again as water rises. This is retained collision-limited evidence,
  not an assertion of unobstructed escape. Free-look pitch storage stays unchanged;
  no manual focused-window mouse test or full escape route was performed.
- Static validator 8/8; Python 41 tests, 40 passed / one Windows symlink skip;
  diff hygiene passes. Runtime audio metadata confirms pitch 1.135135 and retimed
  length 37.001 s; bus/playback state is recorded. No subjective listening or
  rendered audio-signal/localization acceptance is claimed.

Native stills and motion keyframes were inspected: stronger crests remain legible,
deep immersion is darker while nearby relic contours survive, and the separate
R1 finale composition is preserved. Human intensity/horror judgment remains open.
The millimetric seal defect is not resolved by its inconspicuousness at 480x270.

All 12 original user-owned files retain their entry hashes. Protected wall/mesh,
gallery, lighthouse, aftermath towers, ocean and project settings match baseline;
the exact ordered-dither block and prior accepted packets are unchanged. Import
metadata was restored and newly generated unrelated UIDs archived locally.

Omitted deliberately: full ordinary-input red-sea/ritual journeys, cancellation
matrix, temporal sweep, audio listening/signal campaign and performance benchmarks.
The updated historical boundary preview and journey harness were not rerun in full.
No asset admission, backlog implementation, R2 PASS, R3 or canonical integration.

**STOP: R2 FLOOD-INTENSITY CANDIDATE / USER VISUAL REVIEW, with a mechanical
REVISE blocker.** Further wave/boundary adjustment requires a new bounded direction;
the permitted correction is exhausted. Codex / Astra High requested / SAME CHAT.

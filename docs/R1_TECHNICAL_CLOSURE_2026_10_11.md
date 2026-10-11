# R1 technical closure: REVISE

Visuals are approved and frozen. R1 has not passed its technical gate; R2 is not
open. Canonical remains `6cd7be2819d70d71cb41b259d3d5b328e9b539ab`.
The closure branch `codex/r1-technical-close` started directly at approved
`caa10e0be8c306ff9ae781afbc6d9074b20f2a8c`. Fresh remote admission verified both
heads and canonical ancestry. The 0.65 and 0.80 checkpoint branches are preserved.
The final closure hash is the commit containing this report, not the capture hash.

**Production delta from approved caa10e0: none.** Only documentation, QA tooling
and evidence were added. The inherited production delta from canonical is still
the one Bayer threshold amplitude change, 0.42 to 0.80. No geometry, motion,
camera, materials, shader behavior beyond that inherited amplitude, or R2 work.

This is hybrid technical verification of frozen visuals. Relevant contracts are
C4 articulation/attachment and C9 performance, with ordinary-input ritual/state
checks through the coastal spine, lighthouse landmark, chasm descent and red
chamber. The existing authored builder remains unchanged. All work used Shore;
no Test checkout or additional game directory was created.

## Accepted baseline

User decision: [scoped acceptance](R1_VISUAL_ACCEPTANCE_2026_10_11.md), including
"yes looks good" after 0.80 gameplay review. Heavy taper and dither are approved;
motion is provisional, preserved and not reopened.

The [v1 record](visual_baselines/r1-heavy-080-approved-20261011/record.json) contains
fresh native images and numeric cameras/states, captured at clean tracked commit
`2106d07b5bd0d1c849dc3b3be59342a1cb3f4eb9`. Its receipt records observed manifest
write time at capture completion, not later sealing time. Four approved 0.80
frames have identical decoded pixels and states to the original packet; eight
interleaved repeats are identical. `visual_review.py check` passes. Source hashes
freeze production owners and all authored lighthouse controls. `cheap_pass`
means minimum visual-baseline safety only, not full technical PASS. Original
capture manifests were not edited, including their historical unreviewed flags.

## Verification

Versioned compact evidence is in [reviews/r1-technical-close](reviews/r1-technical-close/).
Complete raw evidence is in `artifacts/qa/r1-close-20261011/`; approved still
recapture is in `artifacts/qa/r1-dither/closure-approved-20261011/`.
Run receipts contain exact commands, timestamps, source commits and test hashes.
The runner rewrites only output/history paths in disposable test copies.
Historical baselines were extracted from Git into those isolated evidence paths:
rest `94af7e8`, heavy taper `a8f221f`. Assertions and production settings were not
changed. The obsolete seam-only test and historical visual-loop variants were
not used as production baselines.

| Check | Result |
| --- | --- |
| Static validator | 8/8 |
| Python QA tests | 77 run, 75 pass, 2 skips |
| Runtime/resource sanity | Godot 4.7.1 official a13da4feb; Compatibility/OpenGL3; effective Jolt; resource catalog PASS |
| Rest-awareness | 29,524 checks pass; max attachment 0.00293223 m; minimum acquired beam dot 0.9999999404 |
| Heavy taper | 23,830 checks pass; joint gap 0; max normal difference 0.0000987636; 19 unrelated meshes and nine sampled poses preserved |
| Broader horror-direction rig | FAIL across 2,525 poses; details below |
| Real renderer | 12 reference frames; all 24 CPU/GPU projection probes pass |
| Beam volume | Nine outside/inside/occlusion cases pass |
| Ordinary-input attention | Normal and full-pressure runs pass; finale route 168.273 m, beam dot 0.9999998212, max gross residual 0.000203339 degrees |
| Ritual journey | Graphical ordinary-input route PASS; lift 23.533 m, flood 24 m, recovery/reset/persistent-red aftermath pass |
| Cancellation | PASS at ritual ages 1, 10, 24 and 37 seconds |
| Production motion capture | 120 acquisition frames and 100 ritual frames, each with paired playable/diagnostic views |

Parser/resource and shader sanity were exercised by these actual unit and
graphical loads. No cold import/recovery campaign or broad audio suite was run.
The normal graphical attention harness prints displacement after reframing;
its final 2.5298 m number is not the walked route length. Its earlier ordinary
walk assertion passed. The finale run reports the unreframed 168.273 m route.

## Unresolved findings and minimal next work

1. **Nominal/renderer optical precision:** maximum 0.00342789967544 m exceeds the
   unchanged 0.003 m bound by 0.00042790 m. Reproduced at eye `(-80,-2,40)`,
   influence 0.76, pressure 0. The beam pivot and WatchOrigin coincide (0 error
   in this diagnostic). The nominal head-to-neck-to-head composition shows
   float32 residual `(-0.001465,-0.03125,0.015625)` in nominal coordinates.
   This is an unresolved transform-precision discrepancy, not evidence of an
   observed beam detachment or a dither-induced regression. Next: isolate the
   arithmetic/transform composition and satisfy the existing bound without
   changing authored pose or attachment semantics; repeat strict rig and matched
   renderer checks. No tolerance was relaxed or test redefined here.
2. **Off-default normal lookup:** building a `body_radius_scale=1.05` test variant
   raises an exact floating-point dictionary-key error in
   `_match_foundation_join_normals`, key `(26420.91,5255.446)`. The other six
   independent controls build. Frozen production defaults pass join checks.
   Next: a bounded robust correspondence for the same mating ring, with exact
   default mesh preservation, rather than any radius or geometry redesign.
3. **Obsolete bearing assumption:** the broader test requires identical bearing
   before/after full pressure even at road z=114, acquisition 0.8923247412.
   Production awakening uses `max(acquisition, pressure)` and legitimately
   finishes the rest-to-live blend. Measured difference is 0.0000140437 against
   0.00001; fully acquired rim/deep cases differ only about 1e-8. This assertion
   should compare the intended awareness-dependent live bearing. It remains
   unchanged and failing in the retained original log; do not change motion to
   satisfy it.
4. **Road performance target:** the 60 fps minimum passes, but road p95 9.39 ms
   does not meet the recorded 144 fps stretch target. Next: narrow road profiling
   on the same machine/view with preserved rendering settings. No benchmark
   reroll, target relaxation or broad optimization was attempted.

These findings occur with the accepted production source unchanged. They are
not claimed to be regressions introduced by this closure. R1 remains REVISE
until the necessary gate is reconciled; many passing tests do not override it.

## Performance

AMD Ryzen AI 7 350, Radeon 860M, driver 32.0.22032.3003, 33,413,779,456 bytes RAM.
Six serial graphical runs, no fixed FPS, 240 warmup and 1,440 measured frames
each. VSync disabled by existing project configuration. Internal viewport
480x270 throughout. Requested fullscreen 1920x1080 resolved to the native
1920x1200 panel, reported by every run; these are not 1920x1080 measurements.

| Scene | Average ms | p95 ms | Max ms | 60 fps <=16.67 ms | 144 fps <=6.94 ms |
| --- | ---: | ---: | ---: | --- | --- |
| Road/night | 5.63 | 9.39 | 18.11 | PASS | MISS |
| Shore | 3.51 | 4.53 | 5.66 | PASS | PASS |
| Lighthouse watch | 2.89 | 3.64 | 9.98 | PASS | PASS |
| Chasm/descent | 4.11 | 5.12 | 12.20 | PASS | PASS |
| Full-pressure flood | 4.44 | 5.83 | 12.75 | PASS | PASS |
| Aftermath | 4.35 | 6.10 | 85.84 | PASS | PASS |

These are fixed representative views, not an exhaustive traversal benchmark.
The aftermath max spike is retained rather than hidden by the p95 result.
Graphical runs emit the nonfatal shader-cache-folder warning (`user://`); no
cache/environment migration was attempted. Python launcher location and Pillow
deprecation warnings did not prevent successful QA output.

## Rendered and temporal evidence

[Renderer sheet](reviews/r1-technical-close/render-contact.png),
[ordinary journey](reviews/r1-technical-close/journey-contact.png),
[acquisition sequence](reviews/r1-technical-close/acquisition-playable-keys.png),
[ritual sequence](reviews/r1-technical-close/ritual-playable-keys.png).
Native-size samples from all four motion sequences and actual journey/renderer
images were inspected. All 440 raw motion frames and lossless APNGs remain in
`artifacts/qa/r1-close-20261011/motion/output/r1-sixth/motion/`.
The acquisition sweep is an eight-second QA influence sweep, not a walking-speed
measurement; ritual is a 40-second production clock sampled every 0.4 seconds.
Diagnostic oblique cameras are labelled separately and do not replace playable
views. Frame-sequence inspection is not a claim of exhaustive real-time playback
or new subjective motion approval.

## Preservation and handoff

The 12 pre-existing user-owned untracked files were hash checked and preserved.
Historical captures and the retired Test archive remain in place. Source-diff
and evidence hashes accompany this packet. Only the closure branch is pushed;
canonical is not promoted. No merge, rebase, force-push or destructive reset.

Next work is a focused R1 technical repair/reconciliation with approved visuals
frozen: **Codex / Astra Medium / SAME CHAT** (requested model/effort; runtime
selection is not independently exposed). Only after R1 PASS should R2 architecture
start in **Codex / Astra High / NEW CHAT**. Do not open or implement R2 here.
Beam appearance and bespoke groaning/pressure/dread sound remain deferred until
after R2; attachment/aim are not deferred. Advanced HRTF remains R8.

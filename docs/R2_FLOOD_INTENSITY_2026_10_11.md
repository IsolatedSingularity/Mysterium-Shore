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

Final capture receipt, exact files, preservation checks and packet links are
appended after the bounded run. Existing accepted evidence remains immutable.

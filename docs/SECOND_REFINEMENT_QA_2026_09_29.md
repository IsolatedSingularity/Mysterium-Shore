# Second refinement QA, 2026-09-29

Implemented on `main` above `f026416`, preserving the preceding refinement and
leaving all changes unstaged and uncommitted. Godot 4.7.1, GL Compatibility,
AMD Radeon 860M. The existing fog-bank renderer, dithering and forest population
remain. No runtime dependency was added.

## Result

Proximity now selects each Horror Audio performance with a 1.6-second crossfade.
Returning resumes its playhead; completion leaves an 18-second quiet gap.
Counterweight starts at 00:06. The environmental bed ducks, particularly for
Listening Membrane; siren starts are approximately 54–78 seconds apart.
The four original WAV hashes still match their provenance manifest.

Space jumps on land and supplies upward swimming in either water. Releasing it
sinks slowly. Underwater tint, restrained refraction/blur and depth darkening keep
nearby navigation readable. Long falls now dissipate speed on water entry.

The shaft uses scanned rock with continuous triplanar mapping, recessed fracture
relief, three substantial concrete collars, closed mitered treads and cantilever
brackets terminating at wall plates. The route and terrain mouth are preserved.
The ocean has stronger shared swell and wash tied to actual beach height. The red
sea uses the same stronger wave family, moving surface detail and red illumination
of the lower chamber. A submerged shelf holds the third ritual fork. Collection
causes a broad wave, lamp dimming and a 14-second bass response. R clears active
response effects while retaining pickups.

The lighthouse is 130 km tall at an artistic distance of about 71 km, with a wider
apparent crown, intact continuous bend, camera-aimed red beam and brief tremor/dim.
The approach sky darkens. A single elongated forest figure withdraws outside the
gaze after deliberate nearby observation. Buoy paint/beacon and relic materials
are separate from the shaft material. BAT launch defaults to fullscreen.

## Reference decisions

- [Doka shaft platform construction](https://www.doka.com/web/media/files/doka_ShaftPlatform_en.pdf)
  and [Canterbury shaft lining](https://www.doka.com/uk/news/press/SL1_Volto_Canterbury_Road_HS2):
  connected support members and substantial lining informed the gallery brackets
  and collars. The manufacturer photograph was inspected locally in
  `artifacts/qa/shaft-reference.png`; this is an artistic excavation, not an
  engineering-certified replica.
- [Poly Haven Rock Face 03](https://polyhaven.com/a/rock_face_03): inspected the
  scanned fracture pattern, then used its CC0 diffuse/normal maps at large scale
  with world-space projection. Credit and source metadata are retained.
- [GPU Gems wave models](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models)
  and [displaced water](https://developer.nvidia.com/gpugems/gpugems2/part-ii-shading-lighting-and-shadows/chapter-18-using-vertex-texture-displacement):
  geometric swell remains coupled to buoyancy; finer moving detail and shoreline
  wash are evaluated separately. The published wave image was inspected.
- [Godot AudioStreamPlayer](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html)
  supplies playhead/seek semantics. Horror Audio's `lacuna-relay.scd` was also
  inspected for its source-derived cavity and delayed-response approach. The new
  response has a reproducible offline generator and source hashes.

## Verified evidence

All paths below are under `artifacts/qa/` unless stated otherwise.

- `second-visual.log` and fourteen `second-*.png` captures: real OpenGL rendering
  reviewed for shore wash, underwater view, buoy, concealed figure, rock scale,
  stair joins, red sea motion, third relic and lighthouse views. These captures
  establish the rendered result, not an objective measure of scariness.
- `second-bat-launch.log`: actual BAT launch, fullscreen, 1920×1080, active camera
  and all three items. The internal raster remains 480×270.
- Performance: 1,440 frames per view after 240 warmup frames, no fixed FPS.
  P95 beach 2.80 ms, lighthouse 2.60 ms, final descent 3.03 ms, red sea 2.91 ms.
  Logs: `second-perf-*.log`. These are measured on this GPU, not a hardware guarantee.
- Four unit checks passed. Integration checks passed for startup, road collision,
  shore traversal, scene coherence, atmosphere/fall/reset, sustained water,
  both original pickups, jump/dive/third pickup, gaze encounter, score transitions
  and moving beam aim (dot product above 0.9999999).
- Descent passed down and back at center and both 1.1 m offset lanes; center was
  rerun after the final collar/bracket edits (`second-final-descent.log`).
- `second-mix.log`: 165.14 seconds of actual mixer output with separate Score and
  Environment stems; all four interrupted/resumed pieces reach natural EOF.
  Master peak −2.59 dBFS, with no clipped samples. `second-horror-audio.log` also
  passes an 84-second real-time run including 60 seconds of swimming and six
  nonrepeating footstep banks.
- `score-waveform-verification.json`: all eight source segments correlate above
  0.987, including later passages. Listening Membrane's active passages measure
  11.5–11.9 dB above the environmental bed. The other pieces also exceed the
  required 6 dB margin. This is signal analysis, not subjective headphone listening.
- `python tools/qa/validate_project.py` and `git diff --check` passed. No final
  script/shader errors. Windows certificate-store warnings remain environment-only.

Failures found and corrected included water-entry overshoot, open-looking tread
sides, over-obscured figure placement, insufficient ocean-score separation and
an environmental transient exceeding the isolated recorder's headroom. Earlier
iteration logs are retained. Tests were updated explicitly for approved diving,
quieter rain, larger camera range and the third relic's bounded halo.

The next useful review is the mix on the user's usual headphones, especially bass
translation and the new response's perceived weight. No monster reveal, rising
water, distant island, drowning timer or forced camera turn was added.

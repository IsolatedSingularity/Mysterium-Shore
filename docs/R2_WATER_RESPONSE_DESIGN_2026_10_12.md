# R2 water response preview contract

Hybrid work, Codex / Astra High requested / SAME CHAT. Current disposition is
REVISE; this document records a candidate, not artistic acceptance.

BASELINE: `2f4a25af612a0df2ed44df11e7d9c490ad87e5f4`, published drowned chamber.
The user's new decision provisionally preserves its stairs, sediment and relic.
PRESERVE: geometry/materials, lighthouse geometry/gaze/staging, waves/boundary,
37-second ritual, 24 m rise, normal inputs/collision, audio and coastal rendering.
MODIFY: camera water presentation sampling, flood envelope/carrier coupling,
constant 69-degree FOV, smooth camera-height-dependent ordered-dither amplitude.
FORBID: rebuilding structures, compensating lighthouse scale, new audio or water
solver, renderer migration, destruction or aftermath implementation.
ACCEPTANCE VIEWS: matched relocated mid/deep gallery and lighthouse diagnostics;
ordinary jump crossing, 3/7 m immersion, binding and first 18 seconds of ascent.
STOP CONDITION: one playable candidate and at most one bounded visual correction;
user visual review before broad QA, R2 PASS or any further delivery.

Zones: `chasm_rim`, `descent_gallery`, `red_chamber`; FOV also applies to existing
coast/aftermath cameras without any landmark compensation. Contracts C2/C3/C5/C6
and preserved C4. Continuous water/optical functions remain in their current owners.

## Source findings and reference-informed decisions

- The baseline controller samples before its final head update and exponentially
  filters camera depth at 12/s; canvas and spatial fog then smooth over 0.3 m.
  Baseline render-time measurements must distinguish body water contact from
  actual eye submersion, and stale state from a deliberately partial blend.
- [Godot 4.7 RenderingServer](https://docs.godotengine.org/en/4.7/classes/class_renderingserver.html#signals)
  exposes pre-draw before viewport updates and post-draw afterward. Sample the
  final eye and shared water owner at pre-draw; update both optical consumers
  together. Evidence records that same state, then captures post-draw pixels.
- [Godot 4.7 Compatibility depth reconstruction](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html)
  uses OpenGL NDC in [-1,1]. Preserve the already exercised spatial reconstruction,
  extinction/refraction and render order. No new fullscreen color overlay.
- [Godot 4.7 Camera3D](https://docs.godotengine.org/en/4.7/classes/class_camera3d.html#class-camera3d-property-fov)
  makes FOV the unlocked perspective axis, vertical with current keep-height.
  Remove the influence-driven 69-to-55 zoom. A wider view necessarily reduces
  apparent lighthouse occupancy; show this coupling, never compensate geometry.
- [Godot 4.7 CharacterBody3D](https://docs.godotengine.org/en/4.7/classes/class_characterbody3d.html)
  separates requested velocity from real displacement after collision. Measure
  both and ceiling contact. Keep move-and-slide; no transform-driven transport.
- Preserve the stationary Bayer matrix and tonal quantization. Map actual eye Y
  from the rim to the existing sediment bed, with a bounded smooth spatial mask.
  Initial deep amplitude is 1.08 versus 0.80 outside; no elapsed-time accumulation.
- For smoothstep rise, maximum mean-surface speed is 1.5 times total rise divided
  by interval. The old 26.43-second interval gives only 1.362 m/s. Preview a shorter
  envelope after a short pause and feed its analytic velocity into the existing
  bounded carrier/clearance response. Keep the original dramatic pressure/wave
  progression separate so this does not silently retime lighthouse staging/audio.

No new assets or dependencies. Existing drowned-chamber references and provenance
remain intact. Broader water realism/mix, upstream architecture, authored break-off,
aftermath composition and integrated closure remain OPEN/BLOCKING R2 deliveries.

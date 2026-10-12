# R2 integrated climax candidate design

Codex / Astra High requested / NEW CHAT. Actual model selection is not independently verified.
Hybrid work, explicitly expanded to the five components in the user's pasted request.

BASELINE: 10ce9accebdda0a17d76dbcf43e56cb51d9d51c8, successor codex/r2-climax.
Canonical 938ab18311e022e41d515f27e45b22e002ea0081 is frozen. R1 reference is
visual_baselines/r1-heavy-080-approved-20261011, including the actual acquisition frame.
The latest R2 water-response and drowned-chamber reports are candidate evidence.

PRESERVE: R1 principal geometry/articulation; drowned basin, stairs and relic;
water boundary and wave equations/0.001 m GPU tolerance; 69 degree FOV;
480x270, stationary 0.80 to 1.08 dither; input/session/recovery ownership.

MODIFY: ritual beat schedule and audio envelopes; water underside transmission;
three authored rim sections with deterministic contact-driven release; twelve
aftermath proxies with independent placement, height, radius and visibility.
Zones: nearshore_exploration, red_chamber, chasm_rim, lighthouse_landmark and
coastal_spine aftermath views. Contracts C0/C2/C3/C4/C5/C6/C8.

FORBID: principal lighthouse rescale/repose, camera compensation, general fracture
simulation, renderer/audio backend migration, unrelated gallery or terrain rebuild.

ACCEPTANCE VIEWS: matched ocean/red water at -0.5 (above), 0.5, 3 and 7 m depth;
real-clock quick-jump/E/ascent/contact/recovery with audio; aftermath pan and
accepted R1 comparison. Diagnostic relocations are labelled separately.

STOP CONDITION: one integrated candidate and at most one bounded artistic
correction. Minimum safety and recording checks only. User visual AND audio
review, REVISE R2. Upstream gallery coherence and full integrated QA remain blocking.

## References and implementation decisions

Read Godot 4.7 [spatial shaders](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html)
and [screen-reading shaders](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html).
The opaque screen copy precedes transparent geometry. A transmission material
must not expect transparent beams/fog in that copy. Compatibility depth uses
OpenGL NDC, mapping both UV and depth from [0,1] to [-1,1]. No normal-roughness
buffer is available in Compatibility. Use the existing displaced boundary,
back-face-aware normals and a limited underside transmission window; retain
substantial top material. Water draws before spatial fog, with canvas optics last.

Authored break-off is part of the excavated wall mesh, with its original face
removed from the visual shell, a recessed fracture bed and unchanged physical
collision shell. Contact is evaluated against rendered crown geometry, not a
fictional kilometre-space position. Released blocks follow authored trajectories.
No new third-party assets or production dependencies are required; existing
project-authored audio supplies pressure and impacts. Per-bus WAVs use WASAPI's
real clock and Master is captured after the existing limiter.

## Early preview repairs

The first screen-reading material moved the entire ocean into the transparent
pass. The downward control exposed lost water depth in the opaque fog copy.
The deterministic repair uses Godot 4.7
[Material.next_pass](https://docs.godotengine.org/en/4.7/classes/class_material.html):
one source compiled with/without WATER_UNDERSIDE, opaque cull_back top and
screen-reading cull_front underside at priority -110 before fog -100. Shared
uniforms are synchronized; both variants receive the original 0.001 m GPU test.
Final above-water controls are pixel-identical to the original shader. This
repairs preservation rather than making a second artistic composition attempt.

One bounded audio correction aligns the existing recording's source offset/pitch
with recovery instead of speeding its entire fade into the climax, and layers
admitted gravel into the three impacts. Early raw evidence is retained locally.
Final audio taps sit downstream of each bus fader; Ritual also has an IEEE float
capture because 16-bit files truncate pre-limiter transient headroom. The
production Master limiter and bus/source configuration are not changed for QA.
